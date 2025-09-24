import UIKit
import Combine

class ReceiveViewController: UIViewController, UITextFieldDelegate {
    
    // MARK: - UI Components
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    // Header
    private let headerLabel = UILabel()
    private let instructionLabel = UILabel()
    
    // QR Code Section
    private let qrCodeContainer = UIView()
    private let qrCodeImageView = UIImageView()
    private let qrCodeLabel = UILabel()
    private let refreshQRButton = UIButton(type: .system)
    
    // Address Section
    private let addressContainer = UIView()
    private let addressTitleLabel = UILabel()
    private let addressLabel = UILabel()
    private let copyAddressButton = UIButton(type: .system)
    
    // Amount Request Section
    private let amountContainer = UIView()
    private let amountTitleLabel = UILabel()
    private let amountTextField = UITextField()
    private let clearAmountButton = UIButton(type: .system)
    
    // Share Button
    private let shareButton = UIButton(type: .system)
    
    // Loading and Messages
    private let loadingIndicator = UIActivityIndicatorView(style: .medium)
    private let messageLabel = UILabel()
    
    // MARK: - Properties
    private let viewModel = ReceiveViewModel()
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        print("[ReceiveViewController] viewDidLoad")
        setupUI()
        setupConstraints()
        setupNavigationBar()
        bindViewModel()
        setupTextFields()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        print("[ReceiveViewController] viewDidAppear - forcing QR refresh")
        
        // Add debug info
        print("[ReceiveViewController] Current state:")
        print("- Wallet address: \(viewModel.walletAddress)")
        print("- QR image exists: \(viewModel.qrCodeImage != nil)")
        print("- Is generating: \(viewModel.isGeneratingQR)")
        
        // Force QR generation with delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            print("[ReceiveViewController] Forcing QR refresh")
            self.viewModel.refreshQRCode()
        }
        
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
        setupQRCodeSection()
        setupAddressSection()
        setupAmountSection()
        setupShareButton()
        setupLoadingAndMessages()
    }
    
    private func setupHeader() {
        headerLabel.translatesAutoresizingMaskIntoConstraints = false
        headerLabel.text = "Receive STOK"
        headerLabel.font = .systemFont(ofSize: 28, weight: .bold)
        headerLabel.textColor = .label
        headerLabel.textAlignment = .center
        contentView.addSubview(headerLabel)
        
        instructionLabel.translatesAutoresizingMaskIntoConstraints = false
        instructionLabel.text = "Share your address or QR code to receive STOK tokens"
        instructionLabel.font = .systemFont(ofSize: 16, weight: .regular)
        instructionLabel.textColor = .secondaryLabel
        instructionLabel.textAlignment = .center
        instructionLabel.numberOfLines = 0
        contentView.addSubview(instructionLabel)
    }
    
    private func setupQRCodeSection() {
        qrCodeContainer.translatesAutoresizingMaskIntoConstraints = false
        qrCodeContainer.backgroundColor = .secondarySystemBackground
        qrCodeContainer.layer.cornerRadius = 16
        qrCodeContainer.layer.shadowColor = UIColor.black.cgColor
        qrCodeContainer.layer.shadowOffset = CGSize(width: 0, height: 2)
        qrCodeContainer.layer.shadowRadius = 8
        qrCodeContainer.layer.shadowOpacity = 0.1
        contentView.addSubview(qrCodeContainer)
        
        qrCodeImageView.translatesAutoresizingMaskIntoConstraints = false
        qrCodeImageView.backgroundColor = .systemBackground
        qrCodeImageView.contentMode = .scaleAspectFit
        qrCodeImageView.layer.cornerRadius = 12
        qrCodeImageView.clipsToBounds = true
        qrCodeImageView.layer.borderWidth = 1
        qrCodeImageView.layer.borderColor = UIColor.separator.cgColor
        
        // Add placeholder text
        let placeholderLabel = UILabel()
     //   placeholderLabel.text = "QR Code Loading..."
        placeholderLabel.textAlignment = .center
        placeholderLabel.textColor = .secondaryLabel
        placeholderLabel.font = .systemFont(ofSize: 16)
        placeholderLabel.translatesAutoresizingMaskIntoConstraints = false
        qrCodeImageView.addSubview(placeholderLabel)
        NSLayoutConstraint.activate([
            placeholderLabel.centerXAnchor.constraint(equalTo: qrCodeImageView.centerXAnchor),
            placeholderLabel.centerYAnchor.constraint(equalTo: qrCodeImageView.centerYAnchor)
        ])
        
        qrCodeContainer.addSubview(qrCodeImageView)
        
        qrCodeLabel.translatesAutoresizingMaskIntoConstraints = false
        qrCodeLabel.text = "QR Code"
        qrCodeLabel.font = .systemFont(ofSize: 16, weight: .medium)
        qrCodeLabel.textColor = .label
        qrCodeLabel.textAlignment = .center
        qrCodeContainer.addSubview(qrCodeLabel)
        
        refreshQRButton.translatesAutoresizingMaskIntoConstraints = false
        refreshQRButton.setImage(UIImage(systemName: "arrow.clockwise"), for: .normal)
        refreshQRButton.tintColor = .systemBlue
        refreshQRButton.addTarget(self, action: #selector(refreshQRTapped), for: .touchUpInside)
        qrCodeContainer.addSubview(refreshQRButton)
    }
    
    private func setupAddressSection() {
        addressContainer.translatesAutoresizingMaskIntoConstraints = false
        addressContainer.backgroundColor = .secondarySystemBackground
        addressContainer.layer.cornerRadius = 12
        contentView.addSubview(addressContainer)
        
        addressTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        addressTitleLabel.text = "Your Wallet Address"
        addressTitleLabel.font = .systemFont(ofSize: 16, weight: .medium)
        addressTitleLabel.textColor = .label
        addressContainer.addSubview(addressTitleLabel)
        
        addressLabel.translatesAutoresizingMaskIntoConstraints = false
        addressLabel.font = .systemFont(ofSize: 14, weight: .regular)
        addressLabel.textColor = .secondaryLabel
        addressLabel.textAlignment = .center
        addressLabel.numberOfLines = 0
        addressLabel.backgroundColor = .systemBackground
        addressLabel.layer.cornerRadius = 8
        addressLabel.layer.borderWidth = 1
        addressLabel.layer.borderColor = UIColor.separator.cgColor
        addressContainer.addSubview(addressLabel)
        
        copyAddressButton.translatesAutoresizingMaskIntoConstraints = false
        copyAddressButton.setTitle("Copy Address", for: .normal)
        copyAddressButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        copyAddressButton.backgroundColor = .systemBlue
        copyAddressButton.setTitleColor(.white, for: .normal)
        copyAddressButton.layer.cornerRadius = 8
        copyAddressButton.addTarget(self, action: #selector(copyAddressTapped), for: .touchUpInside)
        addressContainer.addSubview(copyAddressButton)
    }
    
    private func setupAmountSection() {
        amountContainer.translatesAutoresizingMaskIntoConstraints = false
        amountContainer.backgroundColor = .secondarySystemBackground
        amountContainer.layer.cornerRadius = 12
        contentView.addSubview(amountContainer)
        
        amountTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        amountTitleLabel.text = "Request Specific Amount (Optional)"
        amountTitleLabel.font = .systemFont(ofSize: 16, weight: .medium)
        amountTitleLabel.textColor = .label
        amountContainer.addSubview(amountTitleLabel)
        
        amountTextField.translatesAutoresizingMaskIntoConstraints = false
        amountTextField.placeholder = "Enter amount in STOK"
        amountTextField.font = .systemFont(ofSize: 16)
        amountTextField.backgroundColor = .systemBackground
        amountTextField.layer.cornerRadius = 8
        amountTextField.layer.borderWidth = 1
        amountTextField.layer.borderColor = UIColor.separator.cgColor
        amountTextField.keyboardType = .decimalPad
        amountTextField.textAlignment = .center
        amountTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 0))
        amountTextField.rightView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 0))
        amountTextField.leftViewMode = .always
        amountTextField.rightViewMode = .always
        amountContainer.addSubview(amountTextField)
        
        clearAmountButton.translatesAutoresizingMaskIntoConstraints = false
        clearAmountButton.setTitle("Clear", for: .normal)
        clearAmountButton.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        clearAmountButton.setTitleColor(.systemRed, for: .normal)
        clearAmountButton.addTarget(self, action: #selector(clearAmountTapped), for: .touchUpInside)
        amountContainer.addSubview(clearAmountButton)
    }
    
    private func setupShareButton() {
        shareButton.translatesAutoresizingMaskIntoConstraints = false
        shareButton.setTitle("Share Address", for: .normal)
        shareButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        shareButton.backgroundColor = .clear
        shareButton.setTitleColor(.systemBlue, for: .normal)
        shareButton.layer.cornerRadius = 12
        shareButton.layer.borderWidth = 2
        shareButton.layer.borderColor = UIColor.systemBlue.cgColor
        shareButton.addTarget(self, action: #selector(shareAddressTapped), for: .touchUpInside)
        contentView.addSubview(shareButton)
    }
    
    private func setupLoadingAndMessages() {
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        loadingIndicator.hidesWhenStopped = true
        qrCodeContainer.addSubview(loadingIndicator)
        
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
            
            instructionLabel.topAnchor.constraint(equalTo: headerLabel.bottomAnchor, constant: 8),
            instructionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            instructionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            // QR Code container
            qrCodeContainer.topAnchor.constraint(equalTo: instructionLabel.bottomAnchor, constant: 32),
            qrCodeContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            qrCodeContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            qrCodeContainer.heightAnchor.constraint(equalToConstant: 380),
            
            qrCodeLabel.topAnchor.constraint(equalTo: qrCodeContainer.topAnchor, constant: 16),
            qrCodeLabel.leadingAnchor.constraint(equalTo: qrCodeContainer.leadingAnchor, constant: 16),
            
            refreshQRButton.topAnchor.constraint(equalTo: qrCodeContainer.topAnchor, constant: 16),
            refreshQRButton.trailingAnchor.constraint(equalTo: qrCodeContainer.trailingAnchor, constant: -16),
            refreshQRButton.widthAnchor.constraint(equalToConstant: 44),
            refreshQRButton.heightAnchor.constraint(equalToConstant: 44),
            
            qrCodeImageView.topAnchor.constraint(equalTo: qrCodeLabel.bottomAnchor, constant: 16),
            qrCodeImageView.centerXAnchor.constraint(equalTo: qrCodeContainer.centerXAnchor),
            qrCodeImageView.widthAnchor.constraint(equalToConstant: 300),
            qrCodeImageView.heightAnchor.constraint(equalToConstant: 300),
            
            loadingIndicator.centerXAnchor.constraint(equalTo: qrCodeImageView.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: qrCodeImageView.centerYAnchor),
            
            // Address container
            addressContainer.topAnchor.constraint(equalTo: qrCodeContainer.bottomAnchor, constant: 20),
            addressContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            addressContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            addressContainer.heightAnchor.constraint(equalToConstant: 140),
            
            addressTitleLabel.topAnchor.constraint(equalTo: addressContainer.topAnchor, constant: 16),
            addressTitleLabel.leadingAnchor.constraint(equalTo: addressContainer.leadingAnchor, constant: 16),
            addressTitleLabel.trailingAnchor.constraint(equalTo: addressContainer.trailingAnchor, constant: -16),
            
            addressLabel.topAnchor.constraint(equalTo: addressTitleLabel.bottomAnchor, constant: 12),
            addressLabel.leadingAnchor.constraint(equalTo: addressContainer.leadingAnchor, constant: 16),
            addressLabel.trailingAnchor.constraint(equalTo: addressContainer.trailingAnchor, constant: -16),
            addressLabel.heightAnchor.constraint(equalToConstant: 44),
            
            copyAddressButton.topAnchor.constraint(equalTo: addressLabel.bottomAnchor, constant: 12),
            copyAddressButton.centerXAnchor.constraint(equalTo: addressContainer.centerXAnchor),
            copyAddressButton.widthAnchor.constraint(equalToConstant: 140),
            copyAddressButton.heightAnchor.constraint(equalToConstant: 36),
            
            // Amount container
            amountContainer.topAnchor.constraint(equalTo: addressContainer.bottomAnchor, constant: 20),
            amountContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            amountContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            amountContainer.heightAnchor.constraint(equalToConstant: 120),
            
            amountTitleLabel.topAnchor.constraint(equalTo: amountContainer.topAnchor, constant: 16),
            amountTitleLabel.leadingAnchor.constraint(equalTo: amountContainer.leadingAnchor, constant: 16),
            
            clearAmountButton.topAnchor.constraint(equalTo: amountContainer.topAnchor, constant: 16),
            clearAmountButton.trailingAnchor.constraint(equalTo: amountContainer.trailingAnchor, constant: -16),
            
            amountTextField.topAnchor.constraint(equalTo: amountTitleLabel.bottomAnchor, constant: 12),
            amountTextField.leadingAnchor.constraint(equalTo: amountContainer.leadingAnchor, constant: 16),
            amountTextField.trailingAnchor.constraint(equalTo: amountContainer.trailingAnchor, constant: -16),
            amountTextField.heightAnchor.constraint(equalToConstant: 44),
            
            // Share button
            shareButton.topAnchor.constraint(equalTo: amountContainer.bottomAnchor, constant: 24),
            shareButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            shareButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            shareButton.heightAnchor.constraint(equalToConstant: 56),
            
            // Message label
            messageLabel.topAnchor.constraint(equalTo: shareButton.bottomAnchor, constant: 16),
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
        viewModel.$walletAddress
            .receive(on: DispatchQueue.main)
            .sink { [weak self] address in
                self?.addressLabel.text = address.isEmpty ? "Loading..." : address
            }
            .store(in: &cancellables)
        
        viewModel.$qrCodeImage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] image in
                print("[ReceiveViewController] QR image updated: \(image != nil ? "Image received" : "No image")")
                self?.qrCodeImageView.image = image
                if image == nil {
                    print("[ReceiveViewController] Setting placeholder background")
                    self?.qrCodeImageView.backgroundColor = .systemGray6
                } else {
                    print("[ReceiveViewController] QR image set successfully")
                    self?.qrCodeImageView.backgroundColor = .clear
                }
            }
            .store(in: &cancellables)
        
        viewModel.$isGeneratingQR
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isGenerating in
                if isGenerating {
                    self?.loadingIndicator.startAnimating()
                } else {
                    self?.loadingIndicator.stopAnimating()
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
        
        viewModel.$showCopiedMessage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] showCopied in
                if showCopied {
                    self?.showMessage("Address copied to clipboard!", isError: false)
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Actions
    @objc private func closeButtonTapped() {
        dismiss(animated: true)
    }
    
    @objc private func refreshQRTapped() {
        viewModel.refreshQRCode()
    }
    
    @objc private func copyAddressTapped() {
        viewModel.copyAddressToClipboard()
    }
    
    @objc private func clearAmountTapped() {
        amountTextField.text = ""
        viewModel.clearRequestAmount()
    }
    
    @objc private func shareAddressTapped() {
        let shareText = viewModel.shareAddress()
        
        var itemsToShare: [Any] = [shareText]
        
        // Include QR code image if available
        if let qrImage = qrCodeImageView.image {
            itemsToShare.append(qrImage)
        }
        
        let activityViewController = UIActivityViewController(
            activityItems: itemsToShare,
            applicationActivities: nil
        )
        
        // For iPad
        if let popover = activityViewController.popoverPresentationController {
            popover.sourceView = shareButton
            popover.sourceRect = shareButton.bounds
        }
        
        present(activityViewController, animated: true)
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    // MARK: - Helper Methods
    private func showMessage(_ message: String, isError: Bool) {
        messageLabel.text = message
        messageLabel.textColor = isError ? .systemRed : .systemGreen
        messageLabel.isHidden = false
        
        // Auto hide message after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.messageLabel.isHidden = true
        }
    }
}
