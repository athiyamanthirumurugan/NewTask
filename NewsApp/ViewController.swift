//
//  ViewController.swift
//  NewsApp
//
//  Created by Gowtham on 12/09/25.
//

import UIKit

class ViewController: UIViewController {
    
    // MARK: - UI Components
    @IBOutlet weak var welcomeLabel: UILabel!
    @IBOutlet weak var userNameLabel: UILabel!
    @IBOutlet weak var cryptoWalletButton: UIButton!
    @IBOutlet weak var quickStatsView: UIView!
    @IBOutlet weak var totalEarningsLabel: UILabel!
    @IBOutlet weak var todayEarningsLabel: UILabel!
    
    // MARK: - Properties
    private var currentUser: User?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        getCurrentUser()
        updateUserInfo()
        addWalletButtonAnimations()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateUserInfo()
        updateStats()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        title = "Home"
        view.backgroundColor = .systemBackground
        
        // If storyboard outlets are not connected, create UI programmatically
        if welcomeLabel == nil {
            createUIElementsProgrammatically()
        }
        
        // Configure welcome label
        welcomeLabel?.text = "Welcome Back!"
        welcomeLabel?.font = .systemFont(ofSize: 28, weight: .bold)
        welcomeLabel?.textColor = .label
        
        // Configure user name label
        userNameLabel?.font = .systemFont(ofSize: 20, weight: .medium)
        userNameLabel?.textColor = .secondaryLabel
        
        // Configure crypto wallet button
        cryptoWalletButton?.setTitle("🚀 Open STOK Wallet", for: .normal)
        cryptoWalletButton?.backgroundColor = .systemOrange
        cryptoWalletButton?.setTitleColor(.white, for: .normal)
        cryptoWalletButton?.layer.cornerRadius = 12
        cryptoWalletButton?.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        cryptoWalletButton?.addTarget(self, action: #selector(cryptoWalletButtonTapped), for: .touchUpInside)
        
        // Configure stats view
        quickStatsView?.backgroundColor = .secondarySystemBackground
        quickStatsView?.layer.cornerRadius = 12
        
        totalEarningsLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        totalEarningsLabel?.textColor = .systemGreen
        
        todayEarningsLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        todayEarningsLabel?.textColor = .secondaryLabel
    }
    
    private func createUIElementsProgrammatically() {
        // Create welcome label
        let welcome = UILabel()
        welcome.translatesAutoresizingMaskIntoConstraints = false
        welcome.text = "Welcome Back!"
        welcome.font = .systemFont(ofSize: 28, weight: .bold)
        welcome.textColor = .label
        welcome.textAlignment = .center
        view.addSubview(welcome)
        
        // Create user name label
        let userName = UILabel()
        userName.translatesAutoresizingMaskIntoConstraints = false
        userName.font = .systemFont(ofSize: 20, weight: .medium)
        userName.textColor = .secondaryLabel
        userName.textAlignment = .center
        view.addSubview(userName)
        
        // Create crypto wallet button
        let walletBtn = UIButton(type: .system)
        walletBtn.translatesAutoresizingMaskIntoConstraints = false
        walletBtn.setTitle(" Open STOK Wallet", for: .normal)
        walletBtn.backgroundColor = .systemOrange
        walletBtn.setTitleColor(.white, for: .normal)
        walletBtn.layer.cornerRadius = 12
        walletBtn.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        walletBtn.addTarget(self, action: #selector(cryptoWalletButtonTapped), for: .touchUpInside)
        view.addSubview(walletBtn)
        
        // Create stats container
        let statsContainer = UIView()
        statsContainer.translatesAutoresizingMaskIntoConstraints = false
        statsContainer.backgroundColor = .secondarySystemBackground
        statsContainer.layer.cornerRadius = 12
        view.addSubview(statsContainer)
        
        // Create stats labels
        let totalEarnings = UILabel()
        totalEarnings.translatesAutoresizingMaskIntoConstraints = false
        totalEarnings.font = .systemFont(ofSize: 16, weight: .medium)
        totalEarnings.textColor = .systemGreen
        totalEarnings.textAlignment = .center
        statsContainer.addSubview(totalEarnings)
        
        let todayEarnings = UILabel()
        todayEarnings.translatesAutoresizingMaskIntoConstraints = false
        todayEarnings.font = .systemFont(ofSize: 14, weight: .medium)
        todayEarnings.textColor = .secondaryLabel
        todayEarnings.textAlignment = .center
        statsContainer.addSubview(todayEarnings)
        
        // Set up constraints
        NSLayoutConstraint.activate([
            welcome.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            welcome.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            welcome.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            userName.topAnchor.constraint(equalTo: welcome.bottomAnchor, constant: 10),
            userName.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            userName.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            walletBtn.topAnchor.constraint(equalTo: userName.bottomAnchor, constant: 60),
            walletBtn.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            walletBtn.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            walletBtn.heightAnchor.constraint(equalToConstant: 60),
            
            statsContainer.topAnchor.constraint(equalTo: walletBtn.bottomAnchor, constant: 40),
            statsContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            statsContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            statsContainer.heightAnchor.constraint(equalToConstant: 80),
            
            totalEarnings.topAnchor.constraint(equalTo: statsContainer.topAnchor, constant: 15),
            totalEarnings.leadingAnchor.constraint(equalTo: statsContainer.leadingAnchor, constant: 20),
            totalEarnings.trailingAnchor.constraint(equalTo: statsContainer.trailingAnchor, constant: -20),
            
            todayEarnings.topAnchor.constraint(equalTo: totalEarnings.bottomAnchor, constant: 5),
            todayEarnings.leadingAnchor.constraint(equalTo: statsContainer.leadingAnchor, constant: 20),
            todayEarnings.trailingAnchor.constraint(equalTo: statsContainer.trailingAnchor, constant: -20)
        ])
        
        // Assign to instance variables for later use
        self.welcomeLabel = welcome
        self.userNameLabel = userName
        self.cryptoWalletButton = walletBtn
        self.quickStatsView = statsContainer
        self.totalEarningsLabel = totalEarnings
        self.todayEarningsLabel = todayEarnings
    }
    
    // MARK: - Data Methods
    private func getCurrentUser() {
        currentUser = CoreDataManager.shared.getCurrentLoggedInUser()
    }
    
    private func updateUserInfo() {
        guard let user = currentUser else { return }
        userNameLabel?.text = user.username ?? "User"
    }
    
    private func updateStats() {
        guard let user = currentUser else { return }
        
        let earnings = CoreDataManager.shared.getTotalEarnings(for: user)
        totalEarningsLabel?.text = "Total Earnings: $\(String(format: "%.2f", earnings.total))"
        
        // Mock today's earnings
        let todayEarnings = Double.random(in: 0...10)
        todayEarningsLabel?.text = "Today: $\(String(format: "%.2f", todayEarnings))"
    }
    
    // MARK: - Animation Methods
    private func addWalletButtonAnimations() {
        guard let button = cryptoWalletButton else { return }
        
        // Add shadow for glow effect
        button.layer.shadowColor = UIColor.systemOrange.cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 0)
        button.layer.shadowRadius = 8
        button.layer.shadowOpacity = 0.3
        
        // Create pulsing animation
        let pulseAnimation = CABasicAnimation(keyPath: "opacity")
        pulseAnimation.duration = 2.0
        pulseAnimation.fromValue = 0.7
        pulseAnimation.toValue = 1.0
        pulseAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        pulseAnimation.autoreverses = true
        pulseAnimation.repeatCount = .infinity
        
        button.layer.add(pulseAnimation, forKey: "pulsing")
        
        // Add gentle floating animation
        let floatAnimation = CABasicAnimation(keyPath: "transform.translation.y")
        floatAnimation.duration = 3.0
        floatAnimation.fromValue = 0
        floatAnimation.toValue = -3
        floatAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        floatAnimation.autoreverses = true
        floatAnimation.repeatCount = .infinity
        
        button.layer.add(floatAnimation, forKey: "floating")
    }
    
    // MARK: - Actions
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
}

