import UIKit
import Combine

class SendViewController: UIViewController {
    
    // MARK: - UI Components
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    // Header
    private let headerLabel = UILabel()
    private let balanceLabel = UILabel()
    
    // Recipient Section
    private let recipientSectionView = UIView()
    private let recipientLabel = UILabel()
    private let recipientTextField = UITextField()
    private let pasteButton = UIButton(type: .system)
    
    // Amount Section
    private let amountSectionView = UIView()
    private let amountLabel = UILabel()
    private let amountTextField = UITextField()
    private let maxButton = UIButton(type: .system)
    
    // Fee Section
    private let feeSectionView = UIView()
    private let feeLabel = UILabel()
    private let feeValueLabel = UILabel()
    
    // Send Button
    private let sendButton = UIButton(type: .system)
    
    // Loading and Messages
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    private let messageLabel = UILabel()
    
    // MARK: - Properties
    private let viewModel = SendViewModel()
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        setupNavigationBar()
        bindViewModel()
        setupTextFields()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // Configure scroll view
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.keyboardDismissMode = .onDrag
        contentView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        setupHeader()
        setupRecipientSection()
        setupAmountSection()
        setupFeeSection()
        setupSendButton()
        setupLoadingAndMessages()
    }
    
    private func setupHeader() {
        headerLabel.translatesAutoresizingMaskIntoConstraints = false
        headerLabel.text = "Send STOK"
        headerLabel.font = .systemFont(ofSize: 28, weight: .bold)
        headerLabel.textColor = .label
        headerLabel.textAlignment = .center
        contentView.addSubview(headerLabel)
        
        balanceLabel.translatesAutoresizingMaskIntoConstraints = false
        balanceLabel.text = "Available: 0.00 STOK"
        balanceLabel.font = .systemFont(ofSize: 16, weight: .medium)
        balanceLabel.textColor = .secondaryLabel
        balanceLabel.textAlignment = .center
        contentView.addSubview(balanceLabel)
    }
    
    private func setupRecipientSection() {
        recipientSectionView.translatesAutoresizingMaskIntoConstraints = false
        recipientSectionView.backgroundColor = .secondarySystemBackground
        recipientSectionView.layer.cornerRadius = 12
        contentView.addSubview(recipientSectionView)
        
        recipientLabel.translatesAutoresizingMaskIntoConstraints = false
        recipientLabel.text = "Recipient Address"
        recipientLabel.font = .systemFont(ofSize: 16, weight: .medium)
        recipientLabel.textColor = .label
        recipientSectionView.addSubview(recipientLabel)
        
        recipientTextField.translatesAutoresizingMaskIntoConstraints = false
        recipientTextField.placeholder = "Enter wallet address (0x...)"
        recipientTextField.font = .systemFont(ofSize: 16)
        recipientTextField.backgroundColor = .systemBackground
        recipientTextField.layer.cornerRadius = 8
        recipientTextField.layer.borderWidth = 1
        recipientTextField.layer.borderColor = UIColor.separator.cgColor
        recipientTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 0))
        recipientTextField.rightView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 0))
        recipientTextField.leftViewMode = .always
        recipientTextField.rightViewMode = .always
        recipientSectionView.addSubview(recipientTextField)
        
        pasteButton.translatesAutoresizingMaskIntoConstraints = false
        pasteButton.setTitle("Paste", for: .normal)
        pasteButton.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        pasteButton.setTitleColor(.systemBlue, for: .normal)
        pasteButton.addTarget(self, action: #selector(pasteButtonTapped), for: .touchUpInside)
        recipientSectionView.addSubview(pasteButton)
    }
    
    private func setupAmountSection() {
        amountSectionView.translatesAutoresizingMaskIntoConstraints = false
        amountSectionView.backgroundColor = .secondarySystemBackground
        amountSectionView.layer.cornerRadius = 12
        contentView.addSubview(amountSectionView)
        
        amountLabel.translatesAutoresizingMaskIntoConstraints = false
        amountLabel.text = "Amount"
        amountLabel.font = .systemFont(ofSize: 16, weight: .medium)
        amountLabel.textColor = .label
        amountSectionView.addSubview(amountLabel)
        
        amountTextField.translatesAutoresizingMaskIntoConstraints = false
        amountTextField.placeholder = "0.00"
        amountTextField.font = .systemFont(ofSize: 24, weight: .medium)
        amountTextField.backgroundColor = .systemBackground
        amountTextField.layer.cornerRadius = 8
        amountTextField.layer.borderWidth = 1
        amountTextField.layer.borderColor = UIColor.separator.cgColor
        amountTextField.keyboardType = .decimalPad
        amountTextField.textAlignment = .center
        amountSectionView.addSubview(amountTextField)
        
        maxButton.translatesAutoresizingMaskIntoConstraints = false
        maxButton.setTitle("MAX", for: .normal)
        maxButton.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
        maxButton.setTitleColor(.systemBlue, for: .normal)
        maxButton.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.1)
        maxButton.layer.cornerRadius = 6
        maxButton.addTarget(self, action: #selector(maxButtonTapped), for: .touchUpInside)
        amountSectionView.addSubview(maxButton)
    }
    
    private func setupFeeSection() {
        feeSectionView.translatesAutoresizingMaskIntoConstraints = false
        feeSectionView.backgroundColor = .secondarySystemBackground
        feeSectionView.layer.cornerRadius = 12
        contentView.addSubview(feeSectionView)
        
        feeLabel.translatesAutoresizingMaskIntoConstraints = false
        feeLabel.text = "Network Fee"
        feeLabel.font = .systemFont(ofSize: 16, weight: .medium)
        feeLabel.textColor = .label
        feeSectionView.addSubview(feeLabel)
        
        feeValueLabel.translatesAutoresizingMaskIntoConstraints = false
        feeValueLabel.text = "~0.01 STOK"
        feeValueLabel.font = .systemFont(ofSize: 16, weight: .medium)
        feeValueLabel.textColor = .secondaryLabel
        feeValueLabel.textAlignment = .right
        feeSectionView.addSubview(feeValueLabel)
    }
    
    private func setupSendButton() {
        sendButton.translatesAutoresizingMaskIntoConstraints = false
        sendButton.setTitle("Send Transaction", for: .normal)
        sendButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        sendButton.backgroundColor = .systemBlue
        sendButton.setTitleColor(.white, for: .normal)
        sendButton.layer.cornerRadius = 12
        sendButton.addTarget(self, action: #selector(sendButtonTapped), for: .touchUpInside)
        contentView.addSubview(sendButton)
    }
    
    private func setupLoadingAndMessages() {
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        loadingIndicator.hidesWhenStopped = true
        contentView.addSubview(loadingIndicator)
        
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.font = .systemFont(ofSize: 14, weight: .medium)
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        messageLabel.isHidden = true
        contentView.addSubview(messageLabel)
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
            
            // Header
            headerLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            headerLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            headerLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            balanceLabel.topAnchor.constraint(equalTo: headerLabel.bottomAnchor, constant: 8),
            balanceLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            balanceLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            // Recipient section
            recipientSectionView.topAnchor.constraint(equalTo: balanceLabel.bottomAnchor, constant: 32),
            recipientSectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            recipientSectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            recipientSectionView.heightAnchor.constraint(equalToConstant: 120),
            
            recipientLabel.topAnchor.constraint(equalTo: recipientSectionView.topAnchor, constant: 16),
            recipientLabel.leadingAnchor.constraint(equalTo: recipientSectionView.leadingAnchor, constant: 16),
            
            pasteButton.topAnchor.constraint(equalTo: recipientSectionView.topAnchor, constant: 16),
            pasteButton.trailingAnchor.constraint(equalTo: recipientSectionView.trailingAnchor, constant: -16),
            
            recipientTextField.topAnchor.constraint(equalTo: recipientLabel.bottomAnchor, constant: 12),
            recipientTextField.leadingAnchor.constraint(equalTo: recipientSectionView.leadingAnchor, constant: 16),
            recipientTextField.trailingAnchor.constraint(equalTo: recipientSectionView.trailingAnchor, constant: -16),
            recipientTextField.heightAnchor.constraint(equalToConstant: 44),
            
            // Amount section
            amountSectionView.topAnchor.constraint(equalTo: recipientSectionView.bottomAnchor, constant: 20),
            amountSectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            amountSectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            amountSectionView.heightAnchor.constraint(equalToConstant: 140),
            
            amountLabel.topAnchor.constraint(equalTo: amountSectionView.topAnchor, constant: 16),
            amountLabel.leadingAnchor.constraint(equalTo: amountSectionView.leadingAnchor, constant: 16),
            
            maxButton.topAnchor.constraint(equalTo: amountSectionView.topAnchor, constant: 16),
            maxButton.trailingAnchor.constraint(equalTo: amountSectionView.trailingAnchor, constant: -16),
            maxButton.widthAnchor.constraint(equalToConstant: 50),
            maxButton.heightAnchor.constraint(equalToConstant: 28),
            
            amountTextField.topAnchor.constraint(equalTo: amountLabel.bottomAnchor, constant: 12),
            amountTextField.leadingAnchor.constraint(equalTo: amountSectionView.leadingAnchor, constant: 16),
            amountTextField.trailingAnchor.constraint(equalTo: amountSectionView.trailingAnchor, constant: -16),
            amountTextField.heightAnchor.constraint(equalToConstant: 60),
            
            // Fee section
            feeSectionView.topAnchor.constraint(equalTo: amountSectionView.bottomAnchor, constant: 20),
            feeSectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            feeSectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            feeSectionView.heightAnchor.constraint(equalToConstant: 60),
            
            feeLabel.leadingAnchor.constraint(equalTo: feeSectionView.leadingAnchor, constant: 16),
            feeLabel.centerYAnchor.constraint(equalTo: feeSectionView.centerYAnchor),
            
            feeValueLabel.trailingAnchor.constraint(equalTo: feeSectionView.trailingAnchor, constant: -16),
            feeValueLabel.centerYAnchor.constraint(equalTo: feeSectionView.centerYAnchor),
            
            // Send button
            sendButton.topAnchor.constraint(equalTo: feeSectionView.bottomAnchor, constant: 32),
            sendButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            sendButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            sendButton.heightAnchor.constraint(equalToConstant: 56),
            
            // Loading and messages
            loadingIndicator.topAnchor.constraint(equalTo: sendButton.bottomAnchor, constant: 24),
            loadingIndicator.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            messageLabel.topAnchor.constraint(equalTo: loadingIndicator.bottomAnchor, constant: 16),
            messageLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            messageLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            messageLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    private func setupNavigationBar() {
        title = ""
        navigationController?.navigationBar.prefersLargeTitles = false
        
        let closeButton = UIBarButtonItem(
            image: UIImage(systemName: "xmark"),
            style: .plain,
            target: self,
            action: #selector(closeButtonTapped)
        )
        navigationItem.leftBarButtonItem = closeButton
    }
    
    private func setupTextFields() {
        recipientTextField.delegate = self
        amountTextField.delegate = self
        
        // Add toolbar to amount text field
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let doneButton = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(dismissKeyboard))
        let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        toolbar.items = [flexSpace, doneButton]
        amountTextField.inputAccessoryView = toolbar
    }
    
    // MARK: - View Model Binding
    private func bindViewModel() {
        viewModel.$currentBalance
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.balanceLabel.text = "Available: \(self?.viewModel.formattedBalance ?? "0.00")"
            }
            .store(in: &cancellables)
        
        viewModel.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                if isLoading {
                    self?.loadingIndicator.startAnimating()
                    self?.sendButton.isEnabled = false
                    self?.sendButton.alpha = 0.6
                } else {
                    self?.loadingIndicator.stopAnimating()
                    self?.sendButton.isEnabled = true
                    self?.sendButton.alpha = 1.0
                }
            }
            .store(in: &cancellables)
        
        viewModel.$errorMessage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] error in
                if let error = error {
                    self?.showMessage(error, isError: true)
                }
            }
            .store(in: &cancellables)
        
        viewModel.$successMessage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] success in
                if let success = success {
                    self?.showMessage(success, isError: false)
                    
                    // Auto dismiss after success
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        self?.dismiss(animated: true)
                    }
                }
            }
            .store(in: &cancellables)
        
        // Update send button state based on form validity
        Publishers.CombineLatest(
            viewModel.$recipientAddress,
            viewModel.$amount
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] _, _ in
            self?.updateSendButtonState()
        }
        .store(in: &cancellables)
    }
    
    // MARK: - Actions
    @objc private func closeButtonTapped() {
        dismiss(animated: true)
    }
    
    @objc private func pasteButtonTapped() {
        if let pasteString = UIPasteboard.general.string {
            recipientTextField.text = pasteString
            viewModel.recipientAddress = pasteString
            viewModel.validateAddress()
        }
    }
    
    @objc private func maxButtonTapped() {
        viewModel.setMaxAmount()
        amountTextField.text = viewModel.amount
    }
    
    @objc private func sendButtonTapped() {
        viewModel.sendTransaction()
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    // MARK: - Helper Methods
    private func updateSendButtonState() {
        sendButton.backgroundColor = viewModel.canSendTransaction ? .systemBlue : .systemGray
        sendButton.isEnabled = viewModel.canSendTransaction
    }
    
    private func showMessage(_ message: String, isError: Bool) {
        messageLabel.text = message
        messageLabel.textColor = isError ? .systemRed : .systemGreen
        messageLabel.isHidden = false
        
        // Auto hide non-error messages
        if !isError {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                self.messageLabel.isHidden = true
            }
        }
    }
}

// MARK: - UITextFieldDelegate
extension SendViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let updatedText = (textField.text as NSString?)?.replacingCharacters(in: range, with: string) ?? string
        
        if textField == recipientTextField {
            viewModel.recipientAddress = updatedText
            viewModel.validateAddress()
        } else if textField == amountTextField {
            // Allow only numeric input with decimal point
            let allowedCharacters = CharacterSet(charactersIn: "0123456789.")
            let characterSet = CharacterSet(charactersIn: string)
            
            if !allowedCharacters.isSuperset(of: characterSet) {
                return false
            }
            
            // Prevent multiple decimal points
            if string == "." && updatedText.contains(".") {
                return false
            }
            
            viewModel.amount = updatedText
            viewModel.validateAmount()
        }
        
        return true
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        if textField == recipientTextField {
            viewModel.validateAddress()
        } else if textField == amountTextField {
            viewModel.validateAmount()
        }
    }
}