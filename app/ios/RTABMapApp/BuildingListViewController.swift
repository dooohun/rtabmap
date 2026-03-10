// BuildingListViewController.swift
// RTABMapApp

import UIKit

class BuildingListViewController: UIViewController {

    private var buildings: [BuildingModel] = []
    private let tableView = UITableView()
    private let emptyLabel = UILabel()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Buildings"
        view.backgroundColor = UIColor(red: 0.051, green: 0.106, blue: 0.165, alpha: 1.0)
        setupNavigationBar()
        setupTableView()
        setupEmptyLabel()
        loadLocalBuildings()
    }

    // MARK: - Setup

    private func setupNavigationBar() {
        navigationController?.navigationBar.barTintColor = UIColor(red: 0.051, green: 0.106, blue: 0.165, alpha: 1.0)
        navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: UIColor.white]
        navigationController?.navigationBar.tintColor = UIColor(red: 0.129, green: 0.588, blue: 0.953, alpha: 1.0)

        let addButton = UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(addBuilding))
        navigationItem.rightBarButtonItem = addButton
    }

    private func setupTableView() {
        tableView.backgroundColor = .clear
        tableView.separatorColor = UIColor.white.withAlphaComponent(0.1)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(BuildingCell.self, forCellReuseIdentifier: "BuildingCell")
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 72
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupEmptyLabel() {
        emptyLabel.text = "등록된 건물이 없습니다.\n+ 버튼을 눌러 건물을 추가하세요."
        emptyLabel.textColor = .lightGray
        emptyLabel.font = .systemFont(ofSize: 15)
        emptyLabel.textAlignment = .center
        emptyLabel.numberOfLines = 0
        emptyLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emptyLabel)
        NSLayoutConstraint.activate([
            emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    // MARK: - Data (UserDefaults 로컬 저장)

    private let storageKey = "saved_buildings"

    private func loadLocalBuildings() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let saved = try? JSONDecoder().decode([BuildingModel].self, from: data) else {
            updateEmptyState()
            return
        }
        buildings = saved
        updateEmptyState()
        tableView.reloadData()
    }

    private func saveLocalBuildings() {
        if let data = try? JSONEncoder().encode(buildings) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func updateEmptyState() {
        emptyLabel.isHidden = !buildings.isEmpty
        tableView.isHidden = buildings.isEmpty
    }

    // MARK: - Actions

    @objc private func addBuilding() {
        let alert = UIAlertController(title: "새 건물 등록", message: nil, preferredStyle: .alert)

        alert.addTextField { tf in tf.placeholder = "건물 이름 *"; tf.textColor = .black }
        alert.addTextField { tf in tf.placeholder = "설명 (선택)"; tf.textColor = .black }
        alert.addTextField { tf in tf.placeholder = "위도 (예: 37.5665)"; tf.keyboardType = .decimalPad; tf.textColor = .black }
        alert.addTextField { tf in tf.placeholder = "경도 (예: 126.9780)"; tf.keyboardType = .decimalPad; tf.textColor = .black }

        let create = UIAlertAction(title: "생성", style: .default) { [weak self, weak alert] _ in
            guard let fields = alert?.textFields,
                  let name = fields[0].text, !name.trimmingCharacters(in: .whitespaces).isEmpty else {
                self?.showAlert("오류", "건물 이름을 입력하세요.")
                return
            }
            let desc = fields[1].text ?? ""
            let lat = Double(fields[2].text ?? "") ?? 0.0
            let lng = Double(fields[3].text ?? "") ?? 0.0
            self?.createBuilding(name: name, description: desc, latitude: lat, longitude: lng)
        }
        alert.addAction(create)
        alert.addAction(UIAlertAction(title: "취소", style: .cancel))
        present(alert, animated: true)
    }

    private func createBuilding(name: String, description: String, latitude: Double, longitude: Double) {
        let hud = showLoading("건물 생성 중...")

        BuildingAPIService.shared.createBuilding(
            name: name, description: description,
            latitude: latitude, longitude: longitude
        ) { [weak self] result in
            DispatchQueue.main.async {
                hud.dismiss(animated: true)
                guard let self = self else { return }
                switch result {
                case .success(let building):
                    self.buildings.insert(building, at: 0)
                    self.saveLocalBuildings()
                    self.updateEmptyState()
                    self.tableView.reloadData()
                case .failure(let error):
                    self.showAlert("생성 실패", error.localizedDescription)
                }
            }
        }
    }

    // MARK: - Helpers

    private func showLoading(_ message: String) -> UIAlertController {
        let hud = UIAlertController(title: message, message: nil, preferredStyle: .alert)
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.startAnimating()
        indicator.translatesAutoresizingMaskIntoConstraints = false
        hud.view.addSubview(indicator)
        NSLayoutConstraint.activate([
            indicator.centerXAnchor.constraint(equalTo: hud.view.centerXAnchor),
            indicator.bottomAnchor.constraint(equalTo: hud.view.bottomAnchor, constant: -16)
        ])
        present(hud, animated: true)
        return hud
    }

    private func showAlert(_ title: String, _ message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "확인", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UITableView

extension BuildingListViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        buildings.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "BuildingCell", for: indexPath) as! BuildingCell
        cell.configure(with: buildings[indexPath.row])
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let detail = BuildingDetailViewController()
        detail.building = buildings[indexPath.row]
        navigationController?.pushViewController(detail, animated: true)
    }

    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            buildings.remove(at: indexPath.row)
            saveLocalBuildings()
            tableView.deleteRows(at: [indexPath], with: .automatic)
            updateEmptyState()
        }
    }
}

// MARK: - BuildingCell

class BuildingCell: UITableViewCell {

    private let nameLabel = UILabel()
    private let descLabel = UILabel()
    private let statusBadge = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        selectionStyle = .none

        let selected = UIView()
        selected.backgroundColor = UIColor.white.withAlphaComponent(0.05)
        selectedBackgroundView = selected

        nameLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        nameLabel.textColor = .white

        descLabel.font = .systemFont(ofSize: 13)
        descLabel.textColor = .lightGray
        descLabel.numberOfLines = 1

        statusBadge.font = .systemFont(ofSize: 11, weight: .semibold)
        statusBadge.textColor = .white
        statusBadge.backgroundColor = UIColor(red: 0.129, green: 0.588, blue: 0.953, alpha: 0.8)
        statusBadge.layer.cornerRadius = 5
        statusBadge.layer.masksToBounds = true
        statusBadge.textAlignment = .center

        let textStack = UIStackView(arrangedSubviews: [nameLabel, descLabel])
        textStack.axis = .vertical
        textStack.spacing = 4

        let row = UIStackView(arrangedSubviews: [textStack, statusBadge])
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 8
        row.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 14),
            row.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            row.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            row.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -14),
            statusBadge.widthAnchor.constraint(greaterThanOrEqualToConstant: 60)
        ])

        // 구분선
        let separator = UIView()
        separator.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        separator.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(separator)
        NSLayoutConstraint.activate([
            separator.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            separator.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            separator.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            separator.heightAnchor.constraint(equalToConstant: 0.5)
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    func configure(with building: BuildingModel) {
        nameLabel.text = building.name
        descLabel.text = building.description.isEmpty ? "설명 없음" : building.description
        statusBadge.text = "  \(building.status)  "
    }
}
