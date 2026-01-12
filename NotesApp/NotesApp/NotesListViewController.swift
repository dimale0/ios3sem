//
//  NotesListViewController.swift
//  NotesApp
//
//  Created by Дмитрий Леонтьев on 10.01.2026.
//

import UIKit
import Combine
import NotesCore
import NotesAPI

#if canImport(FirebaseCrashlytics)
import FirebaseCrashlytics
#endif

class NotesListViewController: UIViewController {
    private var viewModel: NotesViewModel!
    private let diContainer = DIContainer.shared
    private var cancellables = Set<AnyCancellable>()
    
    private let tableView = UITableView()
    private let searchBar = UISearchBar()
    private let addButton = UIButton(type: .system)
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    private let emptyStateLabel = UILabel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupViewModel()
        setupUI()
        setupConstraints()
        
        Task {
            await viewModel.loadBDUIConfig()
            await viewModel.loadNotes()
        }
    }
    
    private func setupViewModel() {
        viewModel = NotesViewModel(
            repository: diContainer.resolve(NotesRepositoryProtocol.self),
            analytics: diContainer.resolve(AnalyticsServiceProtocol.self),
            bduiConfigService: diContainer.resolve(BDUIConfigServiceProtocol.self)
        )
        
        viewModel.$notes
            .receive(on: DispatchQueue.main)
            .sink { [weak self] notes in
                self?.tableView.reloadData()
                self?.updateEmptyState(notes.isEmpty)
            }
            .store(in: &cancellables)
        
        viewModel.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                guard let self = self else { return }
                if isLoading {
                    self.loadingIndicator.startAnimating()
                    self.emptyStateLabel.isHidden = true
                } else {
                    self.loadingIndicator.stopAnimating()
                    self.updateEmptyState(self.viewModel.notes.isEmpty)
                }
            }
            .store(in: &cancellables)
        
        viewModel.$errorMessage
            .receive(on: DispatchQueue.main)
            .compactMap { $0 }
            .sink { [weak self] error in
                self?.showError(error)
            }
            .store(in: &cancellables)
        
        viewModel.$bduiConfig
            .receive(on: DispatchQueue.main)
            .compactMap { $0 }
            .sink { [weak self] config in
                self?.updateUIWithBDUIConfig(config)
            }
            .store(in: &cancellables)
    }
    
    private func setupUI() {
        title = "Notes"
        view.backgroundColor = .systemBackground
        
        #if DEBUG
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "💥",
            style: .plain,
            target: self,
            action: #selector(testCrashTapped)
        )
        #endif
        
        searchBar.delegate = self
        searchBar.placeholder = "Search notes..."
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(searchBar)
        
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(NoteCell.self, forCellReuseIdentifier: "NoteCell")
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        
        addButton.setTitle("+", for: .normal)
        addButton.titleLabel?.font = .systemFont(ofSize: 32, weight: .light)
        addButton.addTarget(self, action: #selector(addButtonTapped), for: .touchUpInside)
        addButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(addButton)
        
        loadingIndicator.hidesWhenStopped = true
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(loadingIndicator)
        
        emptyStateLabel.text = "Нет заметок\nНажмите + чтобы создать первую"
        emptyStateLabel.textAlignment = .center
        emptyStateLabel.numberOfLines = 0
        emptyStateLabel.font = .systemFont(ofSize: 17, weight: .medium)
        emptyStateLabel.textColor = .secondaryLabel
        emptyStateLabel.isHidden = true
        emptyStateLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emptyStateLabel)
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            tableView.topAnchor.constraint(equalTo: searchBar.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            addButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            addButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            addButton.widthAnchor.constraint(equalToConstant: 60),
            addButton.heightAnchor.constraint(equalToConstant: 60),
            
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            emptyStateLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyStateLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 40),
            emptyStateLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -40)
        ])
    }
    
    private func updateEmptyState(_ isEmpty: Bool) {
        emptyStateLabel.isHidden = !isEmpty
        tableView.isHidden = isEmpty
    }
    
    private func updateUIWithBDUIConfig(_ config: BDUIConfig?) {
        guard let config = config else { return }
        
        searchBar.isHidden = !config.showSearch
        
        if let colorHex = config.primaryColor,
           let color = UIColor(hex: colorHex) {
            addButton.tintColor = color
        }
        
        tableView.reloadData()
    }
    
    @objc private func addButtonTapped() {
        let editVC = NoteEditViewController()
        editVC.onSave = { [weak self] title, content in
            Task {
                await self?.viewModel.createNote(title: title, content: content)
            }
        }
        let navController = UINavigationController(rootViewController: editVC)
        present(navController, animated: true)
    }
    
    #if DEBUG
    @objc private func testCrashTapped() {
        #if canImport(FirebaseCrashlytics)
        print("Preparing to crash for Crashlytics testing...")
        
        Crashlytics.crashlytics().log("Test crash triggered by user")
        
        Crashlytics.crashlytics().setCustomValue("test_crash", forKey: "crash_type")
        Crashlytics.crashlytics().setCustomValue(Date(), forKey: "crash_time")
        Crashlytics.crashlytics().setCustomValue("NotesListViewController", forKey: "crash_location")
        
        print("Custom keys set. Crashing now...")
        print("IMPORTANT: After crash, restart the app to send crash report to Firebase!")
        #endif
        
        fatalError("Test crash for Crashlytics - This is intentional!")
    }
    #endif
    
    private func showError(_ message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

extension NotesListViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.notes.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "NoteCell", for: indexPath) as! NoteCell
        let note = viewModel.notes[indexPath.row]
        let showDate = viewModel.bduiConfig?.showCreationDate ?? true
        cell.configure(with: note, showDate: showDate)
        return cell
    }
}

extension NotesListViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let note = viewModel.notes[indexPath.row]
        
        let editVC = NoteEditViewController(note: note)
        editVC.onSave = { [weak self] title, content in
            var updatedNote = note
            updatedNote.title = title
            updatedNote.content = content
            Task {
                await self?.viewModel.updateNote(updatedNote)
            }
        }
        let navController = UINavigationController(rootViewController: editVC)
        present(navController, animated: true)
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            let note = viewModel.notes[indexPath.row]
            Task {
                await viewModel.deleteNote(note)
            }
        }
    }
}

extension NotesListViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        viewModel.searchText = searchText
        viewModel.onSearchTextChanged()
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}

class NoteCell: UITableViewCell {
    private let titleLabel = UILabel()
    private let contentLabel = UILabel()
    private let dateLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        titleLabel.font = .boldSystemFont(ofSize: 16)
        titleLabel.numberOfLines = 1
        contentLabel.font = .systemFont(ofSize: 14)
        contentLabel.textColor = .secondaryLabel
        contentLabel.numberOfLines = 2
        dateLabel.font = .systemFont(ofSize: 12)
        dateLabel.textColor = .tertiaryLabel
        
        let stackView = UIStackView(arrangedSubviews: [titleLabel, contentLabel, dateLabel])
        stackView.axis = .vertical
        stackView.spacing = 4
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(stackView)
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }
    
    func configure(with note: Note, showDate: Bool) {
        titleLabel.text = note.title
        contentLabel.text = note.content
        dateLabel.isHidden = !showDate
        if showDate {
            let formatter = DateFormatter()
            formatter.dateStyle = .short
            formatter.timeStyle = .short
            dateLabel.text = formatter.string(from: note.updatedAt)
        }
    }
}

extension UIColor {
    convenience init?(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            return nil
        }
        self.init(
            red: CGFloat(r) / 255,
            green: CGFloat(g) / 255,
            blue: CGFloat(b) / 255,
            alpha: CGFloat(a) / 255
        )
    }
}
