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
    let createdAt: String
    let updatedAt: String
}

struct ScanModel: Codable {
    let id: String
    let buildingId: String
    let fileName: String
    let fileSize: Int64
    let status: String
    let errorMessage: String?
    let createdAt: String
    let updatedAt: String
}

// MARK: - API Service

class BuildingAPIService {
    static let shared = BuildingAPIService()
    private let baseURL = "http://218.150.183.198:8080/api/v1"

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

        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error { completion(.failure(error)); return }
            guard let data = data else { return }
            do {
                let buildings = try JSONDecoder().decode([BuildingModel].self, from: data)
                completion(.success(buildings))
            } catch {
                completion(.failure(error))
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

        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error { completion(.failure(error)); return }
            guard let data = data else { return }
            do {
                let building = try JSONDecoder().decode(BuildingModel.self, from: data)
                completion(.success(building))
            } catch {
                completion(.failure(error))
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

        var body = Data()
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(fileURL.lastPathComponent)\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: application/octet-stream\r\n\r\n".data(using: .utf8)!)
        if let fileData = try? Data(contentsOf: fileURL) {
            body.append(fileData)
        }
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body

        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error { completion(.failure(error)); return }
            guard let data = data else { return }
            do {
                let scan = try JSONDecoder().decode(ScanModel.self, from: data)
                completion(.success(scan))
            } catch {
                completion(.failure(error))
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

        URLSession.shared.dataTask(with: request) { _, response, error in
            if let error = error { completion(.failure(error)); return }
            completion(.success(()))
        }.resume()
    }
}
