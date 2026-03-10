// BuildingAPIService.swift
// RTABMapApp

import Foundation

// MARK: - Models

struct BuildingModel: Codable {
    let id: String
    let name: String
    let description: String
    let latitude: Double
    let longitude: Double
    let status: String
    let floorCount: Int
    let passageCount: Int
    let createdAt: String?
    let updatedAt: String?
}

struct ScanModel: Codable {
    let id: String
    let buildingId: String
    let fileName: String
    let fileSize: Int64
    let status: String
    let errorMessage: String?
    let createdAt: String?
    let updatedAt: String?
}

// MARK: - API Service

class BuildingAPIService {
    static let shared = BuildingAPIService()
    private let baseURL = "http://218.150.183.198:8080/api/v1"

    private func log(_ label: String, _ message: String) {
        print("[API] \(label): \(message)")
    }

    private func handleResponse(tag: String, data: Data?, response: URLResponse?, error: Error?) -> Result<Data, Error>? {
        if let error = error {
            log(tag, "❌ 네트워크 오류: \(error.localizedDescription)")
            return .failure(error)
        }
        if let http = response as? HTTPURLResponse {
            log(tag, "HTTP \(http.statusCode)")
            if !(200..<300).contains(http.statusCode) {
                let body = data.flatMap { String(data: $0, encoding: .utf8) } ?? "(응답 없음)"
                log(tag, "❌ 서버 오류 응답: \(body)")
                let err = NSError(domain: "API", code: http.statusCode,
                                  userInfo: [NSLocalizedDescriptionKey: "HTTP \(http.statusCode): \(body)"])
                return .failure(err)
            }
        }
        guard let data = data else {
            log(tag, "❌ 응답 데이터 없음")
            return nil
        }
        log(tag, "✅ 응답: \(String(data: data, encoding: .utf8) ?? "(decode 불가)")")
        return .success(data)
    }

    // MARK: GET /buildings

    enum BuildingStatus: String {
        case draft = "DRAFT"
        case processing = "PROCESSING"
        case active = "ACTIVE"
    }

    func getBuildings(
        status: BuildingStatus? = nil,
        completion: @escaping (Result<[BuildingModel], Error>) -> Void
    ) {
        var urlString = "\(baseURL)/buildings"
        if let status = status {
            urlString += "?status=\(status.rawValue)"
        }
        guard let url = URL(string: urlString) else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        log("GET /buildings", "요청 → \(urlString)")

        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self else { return }
            guard let result = self.handleResponse(tag: "GET /buildings", data: data, response: response, error: error) else { return }
            switch result {
            case .failure(let e): completion(.failure(e))
            case .success(let d):
                do {
                    let buildings = try JSONDecoder().decode([BuildingModel].self, from: d)
                    completion(.success(buildings))
                } catch {
                    self.log("GET /buildings", "❌ 디코딩 오류: \(error)")
                    completion(.failure(error))
                }
            }
        }.resume()
    }

    // MARK: POST /buildings

    func createBuilding(
        name: String,
        description: String,
        latitude: Double,
        longitude: Double,
        completion: @escaping (Result<BuildingModel, Error>) -> Void
    ) {
        guard let url = URL(string: "\(baseURL)/buildings") else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "name": name,
            "description": description,
            "latitude": latitude,
            "longitude": longitude
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        log("POST /buildings", "요청 → \(url) body=\(body)")

        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self else { return }
            guard let result = self.handleResponse(tag: "POST /buildings", data: data, response: response, error: error) else { return }
            switch result {
            case .failure(let e): completion(.failure(e))
            case .success(let d):
                do {
                    let building = try JSONDecoder().decode(BuildingModel.self, from: d)
                    completion(.success(building))
                } catch {
                    self.log("POST /buildings", "❌ 디코딩 오류: \(error)")
                    completion(.failure(error))
                }
            }
        }.resume()
    }

    // MARK: POST /buildings/{buildingId}/scans

    func uploadScan(
        buildingId: String,
        fileURL: URL,
        completion: @escaping (Result<ScanModel, Error>) -> Void
    ) {
        guard let url = URL(string: "\(baseURL)/buildings/\(buildingId)/scans") else { return }
        let boundary = "Boundary-\(UUID().uuidString)"
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        log("POST /scans", "요청 → \(url) file=\(fileURL.lastPathComponent)")

        var body = Data()
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(fileURL.lastPathComponent)\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: application/octet-stream\r\n\r\n".data(using: .utf8)!)
        if let fileData = try? Data(contentsOf: fileURL) {
            body.append(fileData)
        }
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body

        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self else { return }
            guard let result = self.handleResponse(tag: "POST /scans", data: data, response: response, error: error) else { return }
            switch result {
            case .failure(let e): completion(.failure(e))
            case .success(let d):
                do {
                    let scan = try JSONDecoder().decode(ScanModel.self, from: d)
                    completion(.success(scan))
                } catch {
                    self.log("POST /scans", "❌ 디코딩 오류: \(error)")
                    completion(.failure(error))
                }
            }
        }.resume()
    }

    // MARK: POST /buildings/{buildingId}/process

    func processBuilding(
        buildingId: String,
        sessionId: String,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        guard let url = URL(string: "\(baseURL)/buildings/\(buildingId)/process") else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = ["sessionId": sessionId]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        log("POST /process", "요청 → \(url) sessionId=\(sessionId)")

        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self else { return }
            if let result = self.handleResponse(tag: "POST /process", data: data, response: response, error: error),
               case .failure(let e) = result {
                completion(.failure(e))
                return
            }
            completion(.success(()))
        }.resume()
    }
}
