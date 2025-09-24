import UIKit
import Combine

class SetupViewController: UIViewController {
    
    // MARK: - UI Components
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let logoImageView = UIImageView()
    
    private let createWalletButton = UIButton(type: .system)
    private let importWalletButton = UIButton(type: .system)
    
    // Import wallet UI
    private let importContainer = UIView()
    private let seedPhraseTextView = UITextView()
    private let confirmImportButton = UIButton(type: .system)
    private let cancelImportButton = UIButton(type: .system)
    
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    private let errorLabel = UILabel()
    
    // MARK: - Properties
    private let viewModel = SetupViewModel()
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        bindViewModel()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // Configure scroll view
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        // Configure logo
        logoImageView.translatesAutoresizingMaskIntoConstraints = false
        logoImageView.image = UIImage(systemName: "bitcoinsign.circle.fill")
        logoImageView.tintColor = .systemOrange
        logoImageView.contentMode = .scaleAspectFit
        contentView.addSubview(logoImageView)
        
        // Configure title
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "Welcome to STOK Wallet"
        titleLabel.font = .systemFont(ofSize: 28, weight: .bold)
        titleLabel.textAlignment = .center
        titleLabel.textColor = .label
        contentView.addSubview(titleLabel)
        
        // Configure subtitle
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.text = "Your secure gateway to the crypto world"
        subtitleLabel.font = .systemFont(ofSize: 16, weight: .regular)
        subtitleLabel.textAlignment = .center
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.numberOfLines = 0
        contentView.addSubview(subtitleLabel)
        
        // Configure create wallet button
        createWalletButton.translatesAutoresizingMaskIntoConstraints = false
        createWalletButton.setTitle("Create New Wallet", for: .normal)
        createWalletButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        createWalletButton.backgroundColor = .systemBlue
        createWalletButton.setTitleColor(.white, for: .normal)
        createWalletButton.layer.cornerRadius = 12
        createWalletButton.addTarget(self, action: #selector(createWalletTapped), for: .touchUpInside)
        contentView.addSubview(createWalletButton)
        
        // Configure import wallet button
        importWalletButton.translatesAutoresizingMaskIntoConstraints = false
        importWalletButton.setTitle("Import Existing Wallet", for: .normal)
        importWalletButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .medium)
        importWalletButton.backgroundColor = .clear
        importWalletButton.setTitleColor(.systemBlue, for: .normal)
        importWalletButton.layer.cornerRadius = 12
        importWalletButton.layer.borderWidth = 2
        importWalletButton.layer.borderColor = UIColor.systemBlue.cgColor
        importWalletButton.addTarget(self, action: #selector(importWalletTapped), for: .touchUpInside)
        contentView.addSubview(importWalletButton)
        
        // Configure import container (initially hidden)
        importContainer.translatesAutoresizingMaskIntoConstraints = false
        importContainer.backgroundColor = .secondarySystemBackground
        importContainer.layer.cornerRadius = 12
        importContainer.isHidden = true
        contentView.addSubview(importContainer)
        
        // Configure seed phrase text view
        seedPhraseTextView.translatesAutoresizingMaskIntoConstraints = false
        seedPhraseTextView.font = .systemFont(ofSize: 16)
        seedPhraseTextView.backgroundColor = .systemBackground
        seedPhraseTextView.layer.cornerRadius = 8
        seedPhraseTextView.layer.borderWidth = 1
        seedPhraseTextView.layer.borderColor = UIColor.separator.cgColor
        seedPhraseTextView.textContainerInset = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
        seedPhraseTextView.text = "Enter your 12 or 24-word seed phrase..."
        seedPhraseTextView.textColor = .placeholderText
        seedPhraseTextView.delegate = self
        importContainer.addSubview(seedPhraseTextView)
        
        // Configure import buttons
        confirmImportButton.translatesAutoresizingMaskIntoConstraints = false
        confirmImportButton.setTitle("Import Wallet", for: .normal)
        confirmImportButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        confirmImportButton.backgroundColor = .systemGreen
        confirmImportButton.setTitleColor(.white, for: .normal)
        confirmImportButton.layer.cornerRadius = 8
        confirmImportButton.addTarget(self, action: #selector(confirmImportTapped), for: .touchUpInside)
        importContainer.addSubview(confirmImportButton)
        
        cancelImportButton.translatesAutoresizingMaskIntoConstraints = false
        cancelImportButton.setTitle("Cancel", for: .normal)
        cancelImportButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        cancelImportButton.backgroundColor = .clear
        cancelImportButton.setTitleColor(.systemRed, for: .normal)
        cancelImportButton.layer.cornerRadius = 8
        cancelImportButton.addTarget(self, action: #selector(cancelImportTapped), for: .touchUpInside)
        importContainer.addSubview(cancelImportButton)
        
        // Configure loading indicator
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        loadingIndicator.hidesWhenStopped = true
        contentView.addSubview(loadingIndicator)
        
        // Configure error label
        errorLabel.translatesAutoresizingMaskIntoConstraints = false
        errorLabel.font = .systemFont(ofSize: 14, weight: .medium)
        errorLabel.textColor = .systemRed
        errorLabel.textAlignment = .center
        errorLabel.numberOfLines = 0
        errorLabel.isHidden = true
        contentView.addSubview(errorLabel)
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Scroll view
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // Content view
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Logo
            logoImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 60),
            logoImageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            logoImageView.widthAnchor.constraint(equalToConstant: 120),
            logoImageView.heightAnchor.constraint(equalToConstant: 120),
            
            // Title
            titleLabel.topAnchor.constraint(equalTo: logoImageView.bottomAnchor, constant: 30),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            // Subtitle
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            subtitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            subtitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            // Create wallet button
            createWalletButton.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 60),
            createWalletButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            createWalletButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            createWalletButton.heightAnchor.constraint(equalToConstant: 56),
            
            // Import wallet button
            importWalletButton.topAnchor.constraint(equalTo: createWalletButton.bottomAnchor, constant: 16),
            importWalletButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            importWalletButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            importWalletButton.heightAnchor.constraint(equalToConstant: 56),
            
            // Import container
            importContainer.topAnchor.constraint(equalTo: importWalletButton.bottomAnchor, constant: 24),
            importContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            importContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            importContainer.heightAnchor.constraint(equalToConstant: 200),
            
            // Seed phrase text view
            seedPhraseTextView.topAnchor.constraint(equalTo: importContainer.topAnchor, constant: 16),
            seedPhraseTextView.leadingAnchor.constraint(equalTo: importContainer.leadingAnchor, constant: 16),
            seedPhraseTextView.trailingAnchor.constraint(equalTo: importContainer.trailingAnchor, constant: -16),
            seedPhraseTextView.heightAnchor.constraint(equalToConstant: 100),
            
            // Import buttons
            confirmImportButton.topAnchor.constraint(equalTo: seedPhraseTextView.bottomAnchor, constant: 16),
            confirmImportButton.leadingAnchor.constraint(equalTo: importContainer.leadingAnchor, constant: 16),
            confirmImportButton.widthAnchor.constraint(equalTo: importContainer.widthAnchor, multiplier: 0.4),
            confirmImportButton.heightAnchor.constraint(equalToConstant: 44),
            
            cancelImportButton.topAnchor.constraint(equalTo: seedPhraseTextView.bottomAnchor, constant: 16),
            cancelImportButton.trailingAnchor.constraint(equalTo: importContainer.trailingAnchor, constant: -16),
            cancelImportButton.widthAnchor.constraint(equalTo: importContainer.widthAnchor, multiplier: 0.4),
            cancelImportButton.heightAnchor.constraint(equalToConstant: 44),
            
            // Loading indicator
            loadingIndicator.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            loadingIndicator.topAnchor.constraint(equalTo: importContainer.bottomAnchor, constant: 24),
            
            // Error label
            errorLabel.topAnchor.constraint(equalTo: loadingIndicator.bottomAnchor, constant: 16),
            errorLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            errorLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            errorLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -24)
        ])
    }
    
    // MARK: - View Model Binding
    private func bindViewModel() {
        viewModel.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                if isLoading {
                    self?.loadingIndicator.startAnimating()
                    self?.createWalletButton.isEnabled = false
                    self?.confirmImportButton.isEnabled = false
                } else {
                    self?.loadingIndicator.stopAnimating()
                    self?.createWalletButton.isEnabled = true
                    self?.confirmImportButton.isEnabled = true
                }
            }
            .store(in: &cancellables)
        
        viewModel.$errorMessage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] error in
                if let error = error {
                    self?.showError(error)
                } else {
                    self?.hideError()
                }
            }
            .store(in: &cancellables)
        
        viewModel.$isWalletCreated
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isCreated in
                if isCreated {
                    self?.navigateToLoader()
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Actions
    @objc private func createWalletTapped() {
        viewModel.createNewWallet()
    }
    
    @objc private func importWalletTapped() {
        UIView.animate(withDuration: 0.3) {
            self.importContainer.isHidden = false
            self.importWalletButton.isHidden = true
        }
        seedPhraseTextView.becomeFirstResponder()
    }
    
    @objc private func confirmImportTapped() {
        let seedPhrase = seedPhraseTextView.text == "Enter your 12 or 24-word seed phrase..." ? "" : seedPhraseTextView.text ?? ""
        viewModel.importWallet(seedPhrase: seedPhrase)
    }
    
    @objc private func cancelImportTapped() {
        UIView.animate(withDuration: 0.3) {
            self.importContainer.isHidden = true
            self.importWalletButton.isHidden = false
        }
        seedPhraseTextView.resignFirstResponder()
        resetSeedPhraseTextView()
    }
    
    // MARK: - Helper Methods
    private func showError(_ message: String) {
        errorLabel.text = message
        errorLabel.isHidden = false
    }
    
    private func hideError() {
        errorLabel.isHidden = true
    }
    
    private func resetSeedPhraseTextView() {
        seedPhraseTextView.text = "Enter your 12 or 24-word seed phrase..."
        seedPhraseTextView.textColor = .placeholderText
    }
    
    private func navigateToLoader() {
        let loaderVC = LoaderViewController()
        loaderVC.modalPresentationStyle = .fullScreen
        present(loaderVC, animated: true)
    }
}

// MARK: - UITextViewDelegate
extension SetupViewController: UITextViewDelegate {
    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.text == "Enter your 12 or 24-word seed phrase..." {
            textView.text = ""
            textView.textColor = .label
        }
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.isEmpty {
            resetSeedPhraseTextView()
        }
    }
    
    func textViewDidChange(_ textView: UITextView) {
        viewModel.clearError()
    }
}