import UIKit
import Combine

class HomeViewController: UIViewController {
    
    // MARK: - UI Components
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    // Header
    private let headerView = UIView()
    private let welcomeLabel = UILabel()
    private let userNameLabel = UILabel()
    private let dateLabel = UILabel()
    
    // Features Grid
    private let featuresContainer = UIView()
    private let walletCard = UIView()
    private let newsCard = UIView()
    private let weatherCard = UIView()
    private let historyCard = UIView()
    
    // Quick Stats
    private let statsContainer = UIView()
    private let totalEarningsLabel = UILabel()
    private let todayEarningsLabel = UILabel()
    
    // Logout Button
    private let logoutButton = UIButton(type: .system)
    
    // MARK: - Properties
    private var currentUser: User?
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        setupNavigationBar()
        getCurrentUser()
        updateUserInfo()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateUserInfo()
        updateStats()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // Configure scroll view
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        setupHeader()
        setupFeaturesGrid()
        setupQuickStats()
        setupLogoutButton()
    }
    
    private func setupHeader() {
        headerView.translatesAutoresizingMaskIntoConstraints = false
        headerView.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.1)
        headerView.layer.cornerRadius = 16
        contentView.addSubview(headerView)
        
        welcomeLabel.translatesAutoresizingMaskIntoConstraints = false
        welcomeLabel.text = "Welcome Back!"
        welcomeLabel.font = .systemFont(ofSize: 28, weight: .bold)
        welcomeLabel.textColor = .label
        headerView.addSubview(welcomeLabel)
        
        userNameLabel.translatesAutoresizingMaskIntoConstraints = false
        userNameLabel.font = .systemFont(ofSize: 20, weight: .medium)
        userNameLabel.textColor = .secondaryLabel
        headerView.addSubview(userNameLabel)
        
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        dateLabel.font = .systemFont(ofSize: 16, weight: .regular)
        dateLabel.textColor = .tertiaryLabel
        headerView.addSubview(dateLabel)
        
        // Set current date
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d, yyyy"
        dateLabel.text = formatter.string(from: Date())
    }
    
    private func setupFeaturesGrid() {
        featuresContainer.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(featuresContainer)
        
        // Wallet Card - Main feature
        setupWalletCard()
        setupNewsCard()
        setupWeatherCard()
        setupHistoryCard()
    }
    
    private func setupWalletCard() {
        walletCard.translatesAutoresizingMaskIntoConstraints = false
        walletCard.backgroundColor = .systemOrange.withAlphaComponent(0.1)
        walletCard.layer.cornerRadius = 16
        walletCard.layer.borderWidth = 2
        walletCard.layer.borderColor = UIColor.systemOrange.cgColor
        featuresContainer.addSubview(walletCard)
        
        let iconImageView = UIImageView()
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.image = UIImage(systemName: "wallet.pass.fill")
        iconImageView.tintColor = .systemOrange
        iconImageView.contentMode = .scaleAspectFit
        walletCard.addSubview(iconImageView)
        
        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "STOK Wallet"
        titleLabel.font = .systemFont(ofSize: 18, weight: .semibold)
        titleLabel.textColor = .label
        walletCard.addSubview(titleLabel)
        
        let subtitleLabel = UILabel()
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.text = "Manage your crypto"
        subtitleLabel.font = .systemFont(ofSize: 14, weight: .medium)
        subtitleLabel.textColor = .secondaryLabel
        walletCard.addSubview(subtitleLabel)
        
        // Add tap gesture
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(walletCardTapped))
        walletCard.addGestureRecognizer(tapGesture)
        walletCard.isUserInteractionEnabled = true
        
        // Add pulsing animation
        addPulsingAnimationToWalletCard()
        
        // Constraints for wallet card content
        NSLayoutConstraint.activate([
            iconImageView.topAnchor.constraint(equalTo: walletCard.topAnchor, constant: 20),
            iconImageView.centerXAnchor.constraint(equalTo: walletCard.centerXAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 40),
            iconImageView.heightAnchor.constraint(equalToConstant: 40),
            
            titleLabel.topAnchor.constraint(equalTo: iconImageView.bottomAnchor, constant: 12),
            titleLabel.centerXAnchor.constraint(equalTo: walletCard.centerXAnchor),
            
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            subtitleLabel.centerXAnchor.constraint(equalTo: walletCard.centerXAnchor)
        ])
    }
    
    private func setupNewsCard() {
        newsCard.translatesAutoresizingMaskIntoConstraints = false
        newsCard.backgroundColor = .systemBlue.withAlphaComponent(0.1)
        newsCard.layer.cornerRadius = 12
        featuresContainer.addSubview(newsCard)
        
        let iconImageView = UIImageView()
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.image = UIImage(systemName: "newspaper.fill")
        iconImageView.tintColor = .systemBlue
        newsCard.addSubview(iconImageView)
        
        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "News"
        titleLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        titleLabel.textAlignment = .center
        newsCard.addSubview(titleLabel)
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(newsCardTapped))
        newsCard.addGestureRecognizer(tapGesture)
        newsCard.isUserInteractionEnabled = true
        
        NSLayoutConstraint.activate([
            iconImageView.topAnchor.constraint(equalTo: newsCard.topAnchor, constant: 16),
            iconImageView.centerXAnchor.constraint(equalTo: newsCard.centerXAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 30),
            iconImageView.heightAnchor.constraint(equalToConstant: 30),
            
            titleLabel.topAnchor.constraint(equalTo: iconImageView.bottomAnchor, constant: 8),
            titleLabel.leadingAnchor.constraint(equalTo: newsCard.leadingAnchor, constant: 8),
            titleLabel.trailingAnchor.constraint(equalTo: newsCard.trailingAnchor, constant: -8)
        ])
    }
    
    private func setupWeatherCard() {
        weatherCard.translatesAutoresizingMaskIntoConstraints = false
        weatherCard.backgroundColor = .systemGreen.withAlphaComponent(0.1)
        weatherCard.layer.cornerRadius = 12
        featuresContainer.addSubview(weatherCard)
        
        let iconImageView = UIImageView()
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.image = UIImage(systemName: "cloud.sun.fill")
        iconImageView.tintColor = .systemGreen
        weatherCard.addSubview(iconImageView)
        
        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "Weather"
        titleLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        titleLabel.textAlignment = .center
        weatherCard.addSubview(titleLabel)
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(weatherCardTapped))
        weatherCard.addGestureRecognizer(tapGesture)
        weatherCard.isUserInteractionEnabled = true
        
        NSLayoutConstraint.activate([
            iconImageView.topAnchor.constraint(equalTo: weatherCard.topAnchor, constant: 16),
            iconImageView.centerXAnchor.constraint(equalTo: weatherCard.centerXAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 30),
            iconImageView.heightAnchor.constraint(equalToConstant: 30),
            
            titleLabel.topAnchor.constraint(equalTo: iconImageView.bottomAnchor, constant: 8),
            titleLabel.leadingAnchor.constraint(equalTo: weatherCard.leadingAnchor, constant: 8),
            titleLabel.trailingAnchor.constraint(equalTo: weatherCard.trailingAnchor, constant: -8)
        ])
    }
    
    private func setupHistoryCard() {
        historyCard.translatesAutoresizingMaskIntoConstraints = false
        historyCard.backgroundColor = .systemPurple.withAlphaComponent(0.1)
        historyCard.layer.cornerRadius = 12
        featuresContainer.addSubview(historyCard)
        
        let iconImageView = UIImageView()
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.image = UIImage(systemName: "clock.fill")
        iconImageView.tintColor = .systemPurple
        historyCard.addSubview(iconImageView)
        
        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "History"
        titleLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        titleLabel.textAlignment = .center
        historyCard.addSubview(titleLabel)
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(historyCardTapped))
        historyCard.addGestureRecognizer(tapGesture)
        historyCard.isUserInteractionEnabled = true
        
        NSLayoutConstraint.activate([
            iconImageView.topAnchor.constraint(equalTo: historyCard.topAnchor, constant: 16),
            iconImageView.centerXAnchor.constraint(equalTo: historyCard.centerXAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 30),
            iconImageView.heightAnchor.constraint(equalToConstant: 30),
            
            titleLabel.topAnchor.constraint(equalTo: iconImageView.bottomAnchor, constant: 8),
            titleLabel.leadingAnchor.constraint(equalTo: historyCard.leadingAnchor, constant: 8),
            titleLabel.trailingAnchor.constraint(equalTo: historyCard.trailingAnchor, constant: -8)
        ])
    }
    
    private func setupQuickStats() {
        statsContainer.translatesAutoresizingMaskIntoConstraints = false
        statsContainer.backgroundColor = .secondarySystemBackground
        statsContainer.layer.cornerRadius = 16
        contentView.addSubview(statsContainer)
        
        let statsTitle = UILabel()
        statsTitle.translatesAutoresizingMaskIntoConstraints = false
        statsTitle.text = "Quick Stats"
        statsTitle.font = .systemFont(ofSize: 20, weight: .bold)
        statsTitle.textColor = .label
        statsContainer.addSubview(statsTitle)
        
        totalEarningsLabel.translatesAutoresizingMaskIntoConstraints = false
        totalEarningsLabel.text = "Total Earnings: $0.00"
        totalEarningsLabel.font = .systemFont(ofSize: 16, weight: .medium)
        totalEarningsLabel.textColor = .systemGreen
        statsContainer.addSubview(totalEarningsLabel)
        
        todayEarningsLabel.translatesAutoresizingMaskIntoConstraints = false
        todayEarningsLabel.text = "Today: $0.00"
        todayEarningsLabel.font = .systemFont(ofSize: 14, weight: .medium)
        todayEarningsLabel.textColor = .secondaryLabel
        statsContainer.addSubview(todayEarningsLabel)
        
        NSLayoutConstraint.activate([
            statsTitle.topAnchor.constraint(equalTo: statsContainer.topAnchor, constant: 16),
            statsTitle.leadingAnchor.constraint(equalTo: statsContainer.leadingAnchor, constant: 16),
            
            totalEarningsLabel.topAnchor.constraint(equalTo: statsTitle.bottomAnchor, constant: 12),
            totalEarningsLabel.leadingAnchor.constraint(equalTo: statsContainer.leadingAnchor, constant: 16),
            
            todayEarningsLabel.topAnchor.constraint(equalTo: totalEarningsLabel.bottomAnchor, constant: 4),
            todayEarningsLabel.leadingAnchor.constraint(equalTo: statsContainer.leadingAnchor, constant: 16)
        ])
    }
    
    private func setupLogoutButton() {
        logoutButton.translatesAutoresizingMaskIntoConstraints = false
        logoutButton.setTitle("Logout", for: .normal)
        logoutButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        logoutButton.setTitleColor(.systemRed, for: .normal)
        logoutButton.backgroundColor = .clear
        logoutButton.layer.borderWidth = 1
        logoutButton.layer.borderColor = UIColor.systemRed.cgColor
        logoutButton.layer.cornerRadius = 8
        logoutButton.addTarget(self, action: #selector(logoutButtonTapped), for: .touchUpInside)
        contentView.addSubview(logoutButton)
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
            headerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            headerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            headerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            headerView.heightAnchor.constraint(equalToConstant: 120),
            
            welcomeLabel.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 20),
            welcomeLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 20),
            
            userNameLabel.topAnchor.constraint(equalTo: welcomeLabel.bottomAnchor, constant: 4),
            userNameLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 20),
            
            dateLabel.topAnchor.constraint(equalTo: userNameLabel.bottomAnchor, constant: 4),
            dateLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 20),
            
            // Features container
            featuresContainer.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 24),
            featuresContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            featuresContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            featuresContainer.heightAnchor.constraint(equalToConstant: 300),
            
            // Wallet card (featured - larger)
            walletCard.topAnchor.constraint(equalTo: featuresContainer.topAnchor),
            walletCard.leadingAnchor.constraint(equalTo: featuresContainer.leadingAnchor),
            walletCard.trailingAnchor.constraint(equalTo: featuresContainer.trailingAnchor),
            walletCard.heightAnchor.constraint(equalToConstant: 140),
            
            // Other cards (smaller)
            newsCard.topAnchor.constraint(equalTo: walletCard.bottomAnchor, constant: 16),
            newsCard.leadingAnchor.constraint(equalTo: featuresContainer.leadingAnchor),
            newsCard.widthAnchor.constraint(equalTo: featuresContainer.widthAnchor, multiplier: 0.31),
            newsCard.heightAnchor.constraint(equalToConstant: 100),
            
            weatherCard.topAnchor.constraint(equalTo: walletCard.bottomAnchor, constant: 16),
            weatherCard.centerXAnchor.constraint(equalTo: featuresContainer.centerXAnchor),
            weatherCard.widthAnchor.constraint(equalTo: featuresContainer.widthAnchor, multiplier: 0.31),
            weatherCard.heightAnchor.constraint(equalToConstant: 100),
            
            historyCard.topAnchor.constraint(equalTo: walletCard.bottomAnchor, constant: 16),
            historyCard.trailingAnchor.constraint(equalTo: featuresContainer.trailingAnchor),
            historyCard.widthAnchor.constraint(equalTo: featuresContainer.widthAnchor, multiplier: 0.31),
            historyCard.heightAnchor.constraint(equalToConstant: 100),
            
            // Stats container
            statsContainer.topAnchor.constraint(equalTo: featuresContainer.bottomAnchor, constant: 24),
            statsContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            statsContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            statsContainer.heightAnchor.constraint(equalToConstant: 100),
            
            // Logout button
            logoutButton.topAnchor.constraint(equalTo: statsContainer.bottomAnchor, constant: 32),
            logoutButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            logoutButton.widthAnchor.constraint(equalToConstant: 120),
            logoutButton.heightAnchor.constraint(equalToConstant: 44),
            logoutButton.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    private func setupNavigationBar() {
        title = "Home"
        navigationController?.navigationBar.prefersLargeTitles = true
    }
    
    // MARK: - Data Methods
    
    private func getCurrentUser() {
        currentUser = CoreDataManager.shared.getCurrentLoggedInUser()
        if currentUser == nil {
            navigateToLogin()
        }
    }
    
    private func updateUserInfo() {
        guard let user = currentUser else { return }
        userNameLabel.text = user.username ?? "User"
    }
    
    private func updateStats() {
        guard let user = currentUser else { return }
        
        let earnings = CoreDataManager.shared.getTotalEarnings(for: user)
        totalEarningsLabel.text = "Total Earnings: $\(String(format: \"%.2f\", earnings.total))"
        
        // Mock today's earnings (in real app, calculate from today's data)
        let todayEarnings = Double.random(in: 0...10)
        todayEarningsLabel.text = "Today: $\(String(format: \"%.2f\", todayEarnings))"
    }
    
    // MARK: - Animation Methods
    
    private func addPulsingAnimationToWalletCard() {
        // Create a subtle pulsing glow effect
        let pulseAnimation = CABasicAnimation(keyPath: "opacity")
        pulseAnimation.duration = 2.0
        pulseAnimation.fromValue = 0.3
        pulseAnimation.toValue = 0.8
        pulseAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        pulseAnimation.autoreverses = true
        pulseAnimation.repeatCount = .infinity
        
        // Add a subtle shadow pulse
        walletCard.layer.shadowColor = UIColor.systemOrange.cgColor
        walletCard.layer.shadowOffset = CGSize(width: 0, height: 0)
        walletCard.layer.shadowRadius = 8
        walletCard.layer.shadowOpacity = 0.3
        
        // Apply the pulsing animation to the shadow
        walletCard.layer.add(pulseAnimation, forKey: "pulsing")
        
        // Add a gentle floating animation
        let floatAnimation = CABasicAnimation(keyPath: "transform.translation.y")
        floatAnimation.duration = 3.0
        floatAnimation.fromValue = 0
        floatAnimation.toValue = -5
        floatAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        floatAnimation.autoreverses = true
        floatAnimation.repeatCount = .infinity
        
        walletCard.layer.add(floatAnimation, forKey: "floating")
    }
    
    private func addTapFeedbackAnimation(to view: UIView) {
        // Haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
        
        // Visual feedback
        UIView.animate(withDuration: 0.1, animations: {
            view.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                view.transform = CGAffineTransform.identity
            }
        }
    }
    
    // MARK: - Navigation Actions
    
    @objc private func walletCardTapped() {
        // Add haptic and visual feedback
        addTapFeedbackAnimation(to: walletCard)
        
        // Always show the gaming-style loader for wallet access
        // This creates a consistent, engaging experience
        launchGamingWalletLoader()
    }
    
    private func launchGamingWalletLoader() {
        // Create epic transition effect
        let transitionView = UIView(frame: view.bounds)
        transitionView.backgroundColor = .black
        transitionView.alpha = 0
        view.addSubview(transitionView)
        
        // Add STOK title to transition
        let titleLabel = UILabel()
        titleLabel.text = "STOK WALLET"
        titleLabel.font = .systemFont(ofSize: 28, weight: .black)
        titleLabel.textColor = .systemOrange
        titleLabel.textAlignment = .center
        titleLabel.alpha = 0
        titleLabel.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        transitionView.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: transitionView.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: transitionView.centerYAnchor)
        ])
        
        // Animate transition
        UIView.animate(withDuration: 0.5, delay: 0, options: .curveEaseOut) {
            transitionView.alpha = 1
            titleLabel.alpha = 1
            titleLabel.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
        } completion: { _ in
            UIView.animate(withDuration: 0.3) {
                titleLabel.transform = CGAffineTransform.identity
            } completion: { _ in
                // Launch the gaming loader
                let loaderVC = LoaderViewController()
                loaderVC.modalPresentationStyle = .fullScreen
                self.present(loaderVC, animated: false) {
                    transitionView.removeFromSuperview()
                }
            }
        }
    }
    
    @objc private func newsCardTapped() {
        // Navigate to news
        if let newsVC = storyboard?.instantiateViewController(withIdentifier: "NewsViewController") {
            navigationController?.pushViewController(newsVC, animated: true)
        }
    }
    
    @objc private func weatherCardTapped() {
        // Navigate to weather
        if let weatherVC = storyboard?.instantiateViewController(withIdentifier: "WeatherViewController") {
            navigationController?.pushViewController(weatherVC, animated: true)
        }
    }
    
    @objc private func historyCardTapped() {
        // Navigate to history
        if let historyVC = storyboard?.instantiateViewController(withIdentifier: "HistoryViewController") {
            navigationController?.pushViewController(historyVC, animated: true)
        }
    }
    
    @objc private func logoutButtonTapped() {
        let alert = UIAlertController(title: "Logout", message: "Are you sure you want to logout?", preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Logout", style: .destructive) { [weak self] _ in
            self?.performLogout()
        })
        
        present(alert, animated: true)
    }
    
    private func performLogout() {
        CoreDataManager.shared.logoutCurrentUser()
        navigateToLogin()
    }
    
    private func navigateToLogin() {
        DispatchQueue.main.async {
            let loginVC = LoginViewController()
            loginVC.modalPresentationStyle = .fullScreen
            self.present(loginVC, animated: true)
        }
    }
}