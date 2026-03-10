// BuildingDetailViewController.swift
// RTABMapApp

import UIKit

class BuildingDetailViewController: UIViewController {

    var building: BuildingModel!

    // 업로드 완료 후 저장되는 스캔 정보
    private var uploadedScan: ScanModel?

    // MARK: - UI

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    private let infoCard = UIView()
    private let nameLabel = UILabel()
    private let descLabel = UILabel()
    private let coordLabel = UILabel()
    private let statusLabel = UILabel()

    private let scanCard = UIView()
    private let scanTitleLabel = UILabel()
    private let scanStatusLabel = UILabel()
    private let uploadButton = UIButton(type: .system)
    private let processButton = UIButton(type: .system)
    private let activityIndicator = UIActivityIndicatorView(style: .large)

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = building.name
        view.backgroundColor = UIColor(red: 0.051, green: 0.106, blue: 0.165, alpha: 1.0)
        setupUI()
        updateScanUI()
    }

    // MARK: - Setup

    private func setupUI() {
        // ScrollView
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        // Content stack
        contentStack.axis = .vertical
        contentStack.spacing = 16
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)
        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 20),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -16),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -20),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -32)
        ])

        contentStack.addArrangedSubview(makeBuildingInfoCard())
        contentStack.addArrangedSubview(makeScanCard())
    }

    private func makeBuildingInfoCard() -> UIView {
        let card = makeCard()

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
        ])

        let header = makeLabel("건물 정보", size: 15, weight: .semibold, color: .lightGray)
        stack.addArrangedSubview(header)

        let name = makeLabel(building.name, size: 20, weight: .bold, color: .white)
        stack.addArrangedSubview(name)

        if !building.description.isEmpty {
            let desc = makeLabel(building.description, size: 15, weight: .regular, color: .lightGray)
            desc.numberOfLines = 0
            stack.addArrangedSubview(desc)
        }

        let coord = makeLabel("위도: \(building.latitude)  경도: \(building.longitude)", size: 13, weight: .regular, color: .lightGray)
        stack.addArrangedSubview(coord)

        let statusBadge = makeBadge(building.status)
        let badgeWrapper = UIView()
        badgeWrapper.addSubview(statusBadge)
        statusBadge.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            statusBadge.topAnchor.constraint(equalTo: badgeWrapper.topAnchor),
            statusBadge.leadingAnchor.constraint(equalTo: badgeWrapper.leadingAnchor),
            statusBadge.bottomAnchor.constraint(equalTo: badgeWrapper.bottomAnchor)
        ])
        stack.addArrangedSubview(badgeWrapper)

        return card
    }

    private func makeScanCard() -> UIView {
        let card = makeCard()

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
        ])

        scanTitleLabel.text = "스캔 업로드"
        scanTitleLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        scanTitleLabel.textColor = .lightGray
        stack.addArrangedSubview(scanTitleLabel)

        scanStatusLabel.text = "업로드된 스캔 없음"
        scanStatusLabel.font = .systemFont(ofSize: 14, weight: .regular)
        scanStatusLabel.textColor = .white
        scanStatusLabel.numberOfLines = 0
        stack.addArrangedSubview(scanStatusLabel)

        // 로딩 인디케이터
        activityIndicator.color = .white
        activityIndicator.hidesWhenStopped = true
        stack.addArrangedSubview(activityIndicator)

        // Upload button
        uploadButton.setTitle("DB 파일 업로드", for: .normal)
        uploadButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        uploadButton.backgroundColor = UIColor(red: 0.129, green: 0.588, blue: 0.953, alpha: 1.0)
        uploadButton.setTitleColor(.white, for: .normal)
        uploadButton.layer.cornerRadius = 10
        uploadButton.heightAnchor.constraint(equalToConstant: 48).isActive = true
        uploadButton.addTarget(self, action: #selector(uploadTapped), for: .touchUpInside)
        stack.addArrangedSubview(uploadButton)

        // Process button
        processButton.setTitle("경로 처리 시작", for: .normal)
        processButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        processButton.backgroundColor = UIColor(red: 0.2, green: 0.7, blue: 0.4, alpha: 1.0)
        processButton.setTitleColor(.white, for: .normal)
        processButton.layer.cornerRadius = 10
        processButton.heightAnchor.constraint(equalToConstant: 48).isActive = true
        processButton.addTarget(self, action: #selector(processTapped), for: .touchUpInside)
        processButton.isHidden = true
        stack.addArrangedSubview(processButton)

        return card
    }

    // MARK: - Actions

    @objc private func uploadTapped() {
        // 로컬 Documents 디렉토리에서 .db 파일 목록 표시
        let docsDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let dbFiles: [URL]
        do {
            dbFiles = try FileManager.default.contentsOfDirectory(
                at: docsDir,
                includingPropertiesForKeys: nil
            ).filter { $0.pathExtension == "db" }
        } catch {
            showAlert("오류", "DB 파일 목록을 불러올 수 없습니다: \(error.localizedDescription)")
            return
        }

        guard !dbFiles.isEmpty else {
            showAlert("DB 파일 없음", "Documents 폴더에 스캔한 .db 파일이 없습니다.\n먼저 Scan 탭에서 스캔을 완료하세요.")
            return
        }

        let sheet = UIAlertController(title: "DB 파일 선택", message: "업로드할 스캔 파일을 선택하세요", preferredStyle: .actionSheet)
        for fileURL in dbFiles {
            let size = ByteCountFormatter.string(fromByteCount: Int64(fileURL.fileSize), countStyle: .file)
            sheet.addAction(UIAlertAction(title: "\(fileURL.lastPathComponent)  (\(size))", style: .default) { [weak self] _ in
                self?.uploadFile(fileURL)
            })
        }
        sheet.addAction(UIAlertAction(title: "취소", style: .cancel))
        present(sheet, animated: true)
    }

    private func uploadFile(_ fileURL: URL) {
        uploadButton.isEnabled = false
        activityIndicator.startAnimating()
        scanStatusLabel.text = "업로드 중..."

        BuildingAPIService.shared.uploadScan(buildingId: building.id, fileURL: fileURL) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.activityIndicator.stopAnimating()
                self.uploadButton.isEnabled = true

                switch result {
                case .success(let scan):
                    self.uploadedScan = scan
                    self.updateScanUI()
                case .failure(let error):
                    self.scanStatusLabel.text = "업로드 실패"
                    self.showAlert("업로드 실패", error.localizedDescription)
                }
            }
        }
    }

    @objc private func processTapped() {
        guard let scan = uploadedScan else { return }

        processButton.isEnabled = false
        activityIndicator.startAnimating()
        scanStatusLabel.text = "경로 처리 중..."

        BuildingAPIService.shared.processBuilding(buildingId: building.id, sessionId: scan.id) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.activityIndicator.stopAnimating()
                self.processButton.isEnabled = true

                switch result {
                case .success:
                    self.scanStatusLabel.text = "경로 처리 요청 완료!\n서버에서 처리 중입니다."
                    self.showAlert("완료", "경로 처리 요청이 성공적으로 전송되었습니다.")
                case .failure(let error):
                    self.scanStatusLabel.text = "처리 요청 실패"
                    self.showAlert("처리 실패", error.localizedDescription)
                }
            }
        }
    }

    // MARK: - Helpers

    private func updateScanUI() {
        if let scan = uploadedScan {
            let size = ByteCountFormatter.string(fromByteCount: scan.fileSize, countStyle: .file)
            scanStatusLabel.text = "파일: \(scan.fileName)\n크기: \(size)\n상태: \(scan.status)"
            processButton.isHidden = false
            uploadButton.setTitle("다시 업로드", for: .normal)
        } else {
            scanStatusLabel.text = "업로드된 스캔 없음"
            processButton.isHidden = true
        }
    }

    private func makeCard() -> UIView {
        let card = UIView()
        card.backgroundColor = UIColor(red: 0.1, green: 0.18, blue: 0.27, alpha: 1.0)
        card.layer.cornerRadius = 12
        card.layer.shadowColor = UIColor.black.cgColor
        card.layer.shadowOpacity = 0.3
        card.layer.shadowOffset = CGSize(width: 0, height: 2)
        return card
    }

    private func makeLabel(_ text: String, size: CGFloat, weight: UIFont.Weight, color: UIColor) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: size, weight: weight)
        label.textColor = color
        return label
    }

    private func makeBadge(_ text: String) -> UIView {
        let badge = UILabel()
        badge.text = " \(text) "
        badge.font = .systemFont(ofSize: 12, weight: .semibold)
        badge.textColor = .white
        badge.backgroundColor = UIColor(red: 0.129, green: 0.588, blue: 0.953, alpha: 0.8)
        badge.layer.cornerRadius = 6
        badge.layer.masksToBounds = true
        badge.textAlignment = .center
        return badge
    }

    private func showAlert(_ title: String, _ message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "확인", style: .default))
        present(alert, animated: true)
    }
}
