//
//  WalletViewController.swift
//  NewsApp
//
//  Created by Gowtham on 12/09/25.
//

import UIKit

class EarningsViewController: UIViewController {
    
    @IBOutlet weak var newsEarningsLabel: UILabel!
    @IBOutlet weak var weatherEarningsLabel: UILabel!
    @IBOutlet weak var totalLabel: UILabel!
    @IBOutlet weak var convertButton: UIButton!
    @IBOutlet weak var cryptoWalletButton: UIButton!
    
    private var currentUser: User?
    private var newsEarnings: Double = 0.0
    private var weatherEarnings: Double = 0.0
    private var totalEarnings: Double = 0.0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        getCurrentUser()
        updateEarnings()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        getCurrentUser()
        updateEarnings()
    }
    
    private func setupUI() {
        title = "Wallet"
        
        convertButton.setTitle("Convert to Local Currency", for: .normal)
        convertButton.backgroundColor = .systemBlue
        convertButton.setTitleColor(.white, for: .normal)
        convertButton.layer.cornerRadius = 8
        convertButton.addTarget(self, action: #selector(convertButtonTapped), for: .touchUpInside)
        
        // Configure crypto wallet button
        cryptoWalletButton.setTitle("🚀 Open STOK Wallet", for: .normal)
        cryptoWalletButton.backgroundColor = .systemOrange
        cryptoWalletButton.setTitleColor(.white, for: .normal)
        cryptoWalletButton.layer.cornerRadius = 8
        cryptoWalletButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        cryptoWalletButton.addTarget(self, action: #selector(cryptoWalletButtonTapped), for: .touchUpInside)
        
        // Add pulsing animation to crypto wallet button
        addPulsingAnimationToCryptoButton()
    }
    
    private func getCurrentUser() {
        currentUser = CoreDataManager.shared.getCurrentLoggedInUser()
        if currentUser == nil {
            navigateToLogin()
        }
    }
    
    private func navigateToLogin() {
        DispatchQueue.main.async {
            if let loginVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "BYZ-38-t0r") as? LoginViewController {
                loginVC.modalPresentationStyle = .fullScreen
                self.present(loginVC, animated: true, completion: nil)
            }
        }
    }
    
    private func updateEarnings() {
        guard let user = currentUser else { return }
        
        let earnings = CoreDataManager.shared.getTotalEarnings(for: user)
        newsEarnings = earnings.newsEarnings
        weatherEarnings = earnings.weatherEarnings
        totalEarnings = earnings.total
        
        newsEarningsLabel.text = "News Earnings: $\(String(format: "%.2f", newsEarnings))"
        weatherEarningsLabel.text = "Weather Earnings: $\(String(format: "%.2f", weatherEarnings))"
        totalLabel.text = "Total: $\(String(format: "%.2f", totalEarnings))"
    }
    
    @objc private func convertButtonTapped() {
        showCurrencyConversionOptions()
    }
    
    // MARK: - Crypto Wallet Methods
    
    @objc private func cryptoWalletButtonTapped() {
        // Add haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
        
        // Add visual feedback
        UIView.animate(withDuration: 0.1, animations: {
            self.cryptoWalletButton.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                self.cryptoWalletButton.transform = CGAffineTransform.identity
            }
        }
        
        // Navigate to crypto wallet
        navigateToCryptoWallet()
    }
    
    private func navigateToCryptoWallet() {
        let walletStorage = WalletStorage.shared
        
        if walletStorage.isWalletSetup {
            // Navigate directly to dashboard
            let dashboardVC = DashboardViewController()
            let navController = UINavigationController(rootViewController: dashboardVC)
            navController.modalPresentationStyle = .fullScreen
            present(navController, animated: true)
        } else {
            // Navigate to wallet setup
            let setupVC = SetupViewController()
            setupVC.modalPresentationStyle = .fullScreen
            present(setupVC, animated: true)
        }
    }
    
    private func addPulsingAnimationToCryptoButton() {
        // Create a subtle pulsing glow effect
        let pulseAnimation = CABasicAnimation(keyPath: "opacity")
        pulseAnimation.duration = 2.0
        pulseAnimation.fromValue = 0.7
        pulseAnimation.toValue = 1.0
        pulseAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        pulseAnimation.autoreverses = true
        pulseAnimation.repeatCount = .infinity
        
        // Add shadow for glow effect
        cryptoWalletButton.layer.shadowColor = UIColor.systemOrange.cgColor
        cryptoWalletButton.layer.shadowOffset = CGSize(width: 0, height: 0)
        cryptoWalletButton.layer.shadowRadius = 10
        cryptoWalletButton.layer.shadowOpacity = 0.5
        
        // Apply the pulsing animation
        cryptoWalletButton.layer.add(pulseAnimation, forKey: "pulsing")
        
        // Add a gentle scale animation
        let scaleAnimation = CABasicAnimation(keyPath: "transform.scale")
        scaleAnimation.duration = 2.5
        scaleAnimation.fromValue = 1.0
        scaleAnimation.toValue = 1.02
        scaleAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        scaleAnimation.autoreverses = true
        scaleAnimation.repeatCount = .infinity
        
        cryptoWalletButton.layer.add(scaleAnimation, forKey: "scaling")
    }
    
    private func showCurrencyConversionOptions() {
        let alert = UIAlertController(title: "Convert Currency", message: "Choose conversion option:", preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: "Convert to EUR", style: .default) { [weak self] _ in
            self?.convertCurrency(to: "EUR")
        })
        
        alert.addAction(UIAlertAction(title: "Convert to GBP", style: .default) { [weak self] _ in
            self?.convertCurrency(to: "GBP")
        })
        
        alert.addAction(UIAlertAction(title: "Convert to INR", style: .default) { [weak self] _ in
            self?.convertCurrency(to: "INR")
        })
        
        alert.addAction(UIAlertAction(title: "Convert to JPY", style: .default) { [weak self] _ in
            self?.convertCurrency(to: "JPY")
        })
        
        alert.addAction(UIAlertAction(title: "Show Bitcoin Price", style: .default) { [weak self] _ in
            self?.showBitcoinPrice()
        })
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        // For iPad
        if let popover = alert.popoverPresentationController {
            popover.sourceView = convertButton
            popover.sourceRect = convertButton.bounds
        }
        
        present(alert, animated: true)
    }
    
    private func convertCurrency(to targetCurrency: String) {
        NetworkManager.shared.getExchangeRate(from: "USD", to: targetCurrency) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let exchangeResponse):
                    if let strongSelf = self {
                        let convertedAmount = strongSelf.totalEarnings * exchangeResponse.result
                        let currencySymbol = strongSelf.getCurrencySymbol(for: targetCurrency)
                        let message = "Your earnings of $\(String(format: "%.2f", strongSelf.totalEarnings)) USD\\n≈ \(currencySymbol)\(String(format: "%.2f", convertedAmount)) \(targetCurrency)\\n\\nExchange rate: 1 USD = \(String(format: "%.4f", exchangeResponse.result)) \(targetCurrency)"
                        strongSelf.showAlert(title: "Currency Conversion", message: message)
                    }
                case .failure(let error):
                    print("Error converting currency: \(error)")
                    self?.showAlert(title: "Error", message: "Failed to convert currency. Please try again.")
                }
            }
        }
    }
    
    private func showBitcoinPrice() {
        NetworkManager.shared.getBitcoinPrice { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let coinResponse):
                    if let strongSelf = self {
                        let btcAmount = strongSelf.totalEarnings / coinResponse.bitcoin.usd
                        let message = "Your earnings of $\(String(format: "%.2f", strongSelf.totalEarnings)) USD\\n≈ \(String(format: "%.8f", btcAmount)) BTC\\n\\nBitcoin price: $\(String(format: "%.2f", coinResponse.bitcoin.usd)) USD"
                        strongSelf.showAlert(title: "Bitcoin Conversion", message: message)
                    }
                case .failure(let error):
                    print("Error fetching Bitcoin price: \(error)")
                    self?.showAlert(title: "Error", message: "Failed to fetch Bitcoin price. Please try again.")
                }
            }
        }
    }
    
    private func getCurrencySymbol(for currency: String) -> String {
        switch currency {
        case "EUR":
            return "€"
        case "GBP":
            return "£"
        case "INR":
            return "₹"
        case "JPY":
            return "¥"
        default:
            return ""
        }
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
