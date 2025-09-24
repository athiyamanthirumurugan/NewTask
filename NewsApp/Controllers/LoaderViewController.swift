import UIKit
import Combine

class LoaderViewController: UIViewController {
    
    // MARK: - UI Components
    private let backgroundGradientLayer = CAGradientLayer()
    private let animatedBackgroundLayer = CAGradientLayer()
    private let coinImageView = UIImageView()
    private let coinGlowLayer = CAShapeLayer()
    private let progressView = UIProgressView()
    private let progressGlowView = UIView()
    private let loadingLabel = UILabel()
    private let percentageLabel = UILabel()
    private let gameStyleTitleLabel = UILabel()
    private let sparkleLayer = CAEmitterLayer()
    private let particleLayer = CAEmitterLayer()
    private let pulseLayer = CAShapeLayer()
    private let orbitingTokensView = UIView()
    private var orbitingTokens: [UIImageView] = []
    
    // MARK: - Properties
    private let viewModel = LoaderViewModel()
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        bindViewModel()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        viewModel.startLoading()
        startAllAnimations()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundGradientLayer.frame = view.bounds
        animatedBackgroundLayer.frame = view.bounds
        
        // Position coin glow layer
        coinGlowLayer.position = CGPoint(x: view.bounds.midX, y: view.bounds.midY - 40)
        
        // Position pulse layer
        pulseLayer.position = CGPoint(x: view.bounds.midX, y: view.bounds.midY - 40)
        
        // Position particle effects
        sparkleLayer.emitterPosition = CGPoint(x: view.bounds.midX, y: view.bounds.midY - 40)
        particleLayer.emitterPosition = CGPoint(x: view.bounds.midX, y: view.bounds.midY - 40)
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = .black
        
        // Setup animated gradient background
        setupAnimatedGradientBackground()
        
        // Setup game-style title
        setupGameStyleTitle()
        
        // Setup orbiting tokens
        setupOrbitingTokens()
        
        // Configure main coin with glow effect
        setupMainCoinWithGlow()
        
        view.addSubview(coinImageView)
        
        // Configure enhanced progress view with glow
        setupEnhancedProgressView()
        
        // Configure loading label with gaming style
        setupLoadingLabels()
        
        // Setup pulse animation layer
        setupPulseLayer()
    }
    
    private func setupAnimatedGradientBackground() {
        // Main gradient background
        backgroundGradientLayer.colors = [
            UIColor.black.cgColor,
            UIColor.systemPurple.withAlphaComponent(0.3).cgColor,
            UIColor.systemBlue.withAlphaComponent(0.2).cgColor,
            UIColor.black.cgColor
        ]
        backgroundGradientLayer.locations = [0, 0.3, 0.7, 1]
        backgroundGradientLayer.startPoint = CGPoint(x: 0, y: 0)
        backgroundGradientLayer.endPoint = CGPoint(x: 1, y: 1)
        view.layer.insertSublayer(backgroundGradientLayer, at: 0)
        
        // Animated overlay gradient
        animatedBackgroundLayer.colors = [
            UIColor.clear.cgColor,
            UIColor.systemOrange.withAlphaComponent(0.1).cgColor,
            UIColor.systemYellow.withAlphaComponent(0.1).cgColor,
            UIColor.clear.cgColor
        ]
        animatedBackgroundLayer.locations = [0, 0.3, 0.7, 1]
        animatedBackgroundLayer.startPoint = CGPoint(x: 0, y: 0)
        animatedBackgroundLayer.endPoint = CGPoint(x: 1, y: 1)
        view.layer.insertSublayer(animatedBackgroundLayer, at: 1)
        
        // Start gradient animation
        startBackgroundAnimation()
    }
    
    private func setupGameStyleTitle() {
        gameStyleTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        gameStyleTitleLabel.text = "STOK WALLET"
        gameStyleTitleLabel.font = .systemFont(ofSize: 32, weight: .black)
        gameStyleTitleLabel.textColor = .white
        gameStyleTitleLabel.textAlignment = .center
        
        // Add glow effect to title
        gameStyleTitleLabel.layer.shadowColor = UIColor.systemOrange.cgColor
        gameStyleTitleLabel.layer.shadowOffset = CGSize.zero
        gameStyleTitleLabel.layer.shadowRadius = 10
        gameStyleTitleLabel.layer.shadowOpacity = 0.8
        
        view.addSubview(gameStyleTitleLabel)
    }
    
    private func setupOrbitingTokens() {
        orbitingTokensView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(orbitingTokensView)
        
        // Create 6 small orbiting tokens
        for i in 0..<6 {
            let token = UIImageView()
            token.image = UIImage(systemName: "bitcoinsign.circle.fill")
            token.tintColor = UIColor.systemOrange.withAlphaComponent(0.6)
            token.frame = CGRect(x: 0, y: 0, width: 20, height: 20)
            
            // Add glow to tokens
            token.layer.shadowColor = UIColor.systemOrange.cgColor
            token.layer.shadowRadius = 4
            token.layer.shadowOpacity = 0.8
            token.layer.shadowOffset = CGSize.zero
            
            orbitingTokensView.addSubview(token)
            orbitingTokens.append(token)
        }
    }
    
    private func setupMainCoinWithGlow() {
        coinImageView.translatesAutoresizingMaskIntoConstraints = false
        coinImageView.contentMode = .scaleAspectFit
        
        // Try to load custom STOK coin image, fallback to system icon
        if let stokImage = UIImage(named: "stok_coin") {
            coinImageView.image = stokImage
        } else {
            coinImageView.image = UIImage(systemName: "bitcoinsign.circle.fill")
            coinImageView.tintColor = .systemOrange
        }
        
        // Enhanced glow effect
        coinImageView.layer.shadowColor = UIColor.systemOrange.cgColor
        coinImageView.layer.shadowOffset = CGSize.zero
        coinImageView.layer.shadowRadius = 20
        coinImageView.layer.shadowOpacity = 1.0
        
        // Add pulsing glow layer behind coin
        coinGlowLayer.path = UIBezierPath(ovalIn: CGRect(x: -70, y: -70, width: 140, height: 140)).cgPath
        coinGlowLayer.fillColor = UIColor.systemOrange.withAlphaComponent(0.3).cgColor
        coinGlowLayer.strokeColor = UIColor.systemOrange.cgColor
        coinGlowLayer.lineWidth = 2
        
        view.layer.insertSublayer(coinGlowLayer, below: coinImageView.layer)
    }
    
    private func setupEnhancedProgressView() {
        // Glow view behind progress
        progressGlowView.translatesAutoresizingMaskIntoConstraints = false
        progressGlowView.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.3)
        progressGlowView.layer.cornerRadius = 6
        progressGlowView.layer.shadowColor = UIColor.systemBlue.cgColor
        progressGlowView.layer.shadowRadius = 8
        progressGlowView.layer.shadowOpacity = 0.8
        progressGlowView.layer.shadowOffset = CGSize.zero
        view.addSubview(progressGlowView)
        
        // Main progress view
        progressView.translatesAutoresizingMaskIntoConstraints = false
        progressView.progressTintColor = UIColor.systemBlue
        progressView.trackTintColor = UIColor.systemBlue.withAlphaComponent(0.2)
        progressView.layer.cornerRadius = 4
        progressView.clipsToBounds = true
        progressView.transform = CGAffineTransform(scaleX: 1, y: 2)
        view.addSubview(progressView)
    }
    
    private func setupLoadingLabels() {
        // Main loading label
        loadingLabel.translatesAutoresizingMaskIntoConstraints = false
        loadingLabel.text = "Initializing Wallet..."
        loadingLabel.font = .systemFont(ofSize: 20, weight: .medium)
        loadingLabel.textColor = .white
        loadingLabel.textAlignment = .center
        loadingLabel.numberOfLines = 0
        
        // Add glow to loading text
        loadingLabel.layer.shadowColor = UIColor.white.cgColor
        loadingLabel.layer.shadowRadius = 4
        loadingLabel.layer.shadowOpacity = 0.6
        loadingLabel.layer.shadowOffset = CGSize.zero
        
        view.addSubview(loadingLabel)
        
        // Percentage label
        percentageLabel.translatesAutoresizingMaskIntoConstraints = false
        percentageLabel.text = "0%"
        percentageLabel.font = .systemFont(ofSize: 18, weight: .bold)
        percentageLabel.textColor = UIColor.systemOrange
        percentageLabel.textAlignment = .center
        
        // Add glow to percentage
        percentageLabel.layer.shadowColor = UIColor.systemOrange.cgColor
        percentageLabel.layer.shadowRadius = 4
        percentageLabel.layer.shadowOpacity = 0.8
        percentageLabel.layer.shadowOffset = CGSize.zero
        
        view.addSubview(percentageLabel)
    }
    
    private func setupPulseLayer() {
        pulseLayer.path = UIBezierPath(ovalIn: CGRect(x: -100, y: -100, width: 200, height: 200)).cgPath
        pulseLayer.fillColor = UIColor.clear.cgColor
        pulseLayer.strokeColor = UIColor.systemOrange.withAlphaComponent(0.5).cgColor
        pulseLayer.lineWidth = 2
        view.layer.insertSublayer(pulseLayer, at: 2)
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Game style title
            gameStyleTitleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 60),
            gameStyleTitleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            gameStyleTitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            gameStyleTitleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            
            // Orbiting tokens container
            orbitingTokensView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            orbitingTokensView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -40),
            orbitingTokensView.widthAnchor.constraint(equalToConstant: 200),
            orbitingTokensView.heightAnchor.constraint(equalToConstant: 200),
            
            // Main coin image view
            coinImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            coinImageView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -40),
            coinImageView.widthAnchor.constraint(equalToConstant: 100),
            coinImageView.heightAnchor.constraint(equalToConstant: 100),
            
            // Progress glow view
            progressGlowView.topAnchor.constraint(equalTo: coinImageView.bottomAnchor, constant: 68),
            progressGlowView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 58),
            progressGlowView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -58),
            progressGlowView.heightAnchor.constraint(equalToConstant: 12),
            
            // Progress view
            progressView.topAnchor.constraint(equalTo: coinImageView.bottomAnchor, constant: 70),
            progressView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 60),
            progressView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -60),
            progressView.heightAnchor.constraint(equalToConstant: 8),
            
            // Percentage label (above progress)
            percentageLabel.bottomAnchor.constraint(equalTo: progressView.topAnchor, constant: -12),
            percentageLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            // Loading label
            loadingLabel.topAnchor.constraint(equalTo: progressView.bottomAnchor, constant: 32),
            loadingLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            loadingLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40)
        ])
    }
    
    // MARK: - View Model Binding
    private func bindViewModel() {
        viewModel.$progress
            .receive(on: DispatchQueue.main)
            .sink { [weak self] progress in
                self?.progressView.setProgress(Float(progress), animated: true)
                self?.percentageLabel.text = "\(Int(progress * 100))%"
            }
            .store(in: &cancellables)
        
        viewModel.$loadingText
            .receive(on: DispatchQueue.main)
            .sink { [weak self] text in
                self?.loadingLabel.text = text
                self?.animateLoadingText()
            }
            .store(in: &cancellables)
        
        viewModel.$coinRotation
            .receive(on: DispatchQueue.main)
            .sink { [weak self] rotation in
                let radians = rotation * .pi / 180
                self?.coinImageView.transform = CGAffineTransform(rotationAngle: radians)
            }
            .store(in: &cancellables)
        
        viewModel.$isComplete
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isComplete in
                if isComplete {
                    self?.navigateToDashboard()
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Gaming-Style Animations
    
    private func startAllAnimations() {
        startTitlePulseAnimation()
        startCoinGlowAnimation()
        startPulseRingAnimation()
        startOrbitingTokensAnimation()
        startParticleEffects()
        startProgressGlowAnimation()
    }
    
    private func startBackgroundAnimation() {
        let colorAnimation = CABasicAnimation(keyPath: "colors")
        colorAnimation.duration = 3.0
        colorAnimation.repeatCount = .infinity
        colorAnimation.autoreverses = true
        
        let colors1 = [
            UIColor.clear.cgColor,
            UIColor.systemPurple.withAlphaComponent(0.15).cgColor,
            UIColor.systemBlue.withAlphaComponent(0.15).cgColor,
            UIColor.clear.cgColor
        ]
        
        let colors2 = [
            UIColor.clear.cgColor,
            UIColor.systemOrange.withAlphaComponent(0.1).cgColor,
            UIColor.systemYellow.withAlphaComponent(0.1).cgColor,
            UIColor.clear.cgColor
        ]
        
        colorAnimation.fromValue = colors1
        colorAnimation.toValue = colors2
        
        animatedBackgroundLayer.add(colorAnimation, forKey: "colorShift")
    }
    
    private func startTitlePulseAnimation() {
        let pulseAnimation = CABasicAnimation(keyPath: "shadowRadius")
        pulseAnimation.duration = 2.0
        pulseAnimation.fromValue = 5
        pulseAnimation.toValue = 15
        pulseAnimation.autoreverses = true
        pulseAnimation.repeatCount = .infinity
        pulseAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        
        gameStyleTitleLabel.layer.add(pulseAnimation, forKey: "titlePulse")
    }
    
    private func startCoinGlowAnimation() {
        // Pulsing glow animation for the coin background
        let glowAnimation = CABasicAnimation(keyPath: "opacity")
        glowAnimation.duration = 1.5
        glowAnimation.fromValue = 0.3
        glowAnimation.toValue = 0.8
        glowAnimation.autoreverses = true
        glowAnimation.repeatCount = .infinity
        glowAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        
        coinGlowLayer.add(glowAnimation, forKey: "coinGlow")
        
        // Scale animation
        let scaleAnimation = CABasicAnimation(keyPath: "transform.scale")
        scaleAnimation.duration = 2.0
        scaleAnimation.fromValue = 1.0
        scaleAnimation.toValue = 1.1
        scaleAnimation.autoreverses = true
        scaleAnimation.repeatCount = .infinity
        scaleAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        
        coinGlowLayer.add(scaleAnimation, forKey: "coinScale")
    }
    
    private func startPulseRingAnimation() {
        let pulseAnimation = CABasicAnimation(keyPath: "transform.scale")
        pulseAnimation.duration = 2.5
        pulseAnimation.fromValue = 0.8
        pulseAnimation.toValue = 1.3
        pulseAnimation.autoreverses = false
        pulseAnimation.repeatCount = .infinity
        pulseAnimation.timingFunction = CAMediaTimingFunction(name: .easeOut)
        
        let opacityAnimation = CABasicAnimation(keyPath: "opacity")
        opacityAnimation.duration = 2.5
        opacityAnimation.fromValue = 0.8
        opacityAnimation.toValue = 0.0
        opacityAnimation.autoreverses = false
        opacityAnimation.repeatCount = .infinity
        opacityAnimation.timingFunction = CAMediaTimingFunction(name: .easeOut)
        
        let group = CAAnimationGroup()
        group.duration = 2.5
        group.repeatCount = .infinity
        group.animations = [pulseAnimation, opacityAnimation]
        
        pulseLayer.add(group, forKey: "pulseRing")
    }
    
    private func startOrbitingTokensAnimation() {
        guard orbitingTokens.count > 0 else { return }
        
        for (index, token) in orbitingTokens.enumerated() {
            let angle = (Double(index) / Double(orbitingTokens.count)) * 2 * Double.pi
            let radius: CGFloat = 80
            let centerX: CGFloat = 100 // Center of orbitingTokensView
            let centerY: CGFloat = 100
            
            // Initial position
            let startX = centerX + cos(angle) * radius
            let startY = centerY + sin(angle) * radius
            token.center = CGPoint(x: startX, y: startY)
            
            // Orbital animation
            let orbitPath = UIBezierPath(arcCenter: CGPoint(x: centerX, y: centerY),
                                       radius: radius,
                                       startAngle: angle,
                                       endAngle: angle + 2 * Double.pi,
                                       clockwise: true)
            
            let orbitAnimation = CAKeyframeAnimation(keyPath: "position")
            orbitAnimation.duration = 8.0 + Double(index) * 0.5 // Staggered timing
            orbitAnimation.path = orbitPath.cgPath
            orbitAnimation.repeatCount = .infinity
            orbitAnimation.timingFunction = CAMediaTimingFunction(name: .linear)
            
            token.layer.add(orbitAnimation, forKey: "orbit")
            
            // Spinning animation
            let spinAnimation = CABasicAnimation(keyPath: "transform.rotation")
            spinAnimation.duration = 2.0
            spinAnimation.fromValue = 0
            spinAnimation.toValue = 2 * Double.pi
            spinAnimation.repeatCount = .infinity
            spinAnimation.timingFunction = CAMediaTimingFunction(name: .linear)
            
            token.layer.add(spinAnimation, forKey: "spin")
        }
    }
    
    private func startParticleEffects() {
        // Enhanced sparkle effect
        sparkleLayer.emitterPosition = CGPoint(x: view.bounds.midX, y: view.bounds.midY - 40)
        sparkleLayer.emitterShape = .circle
        sparkleLayer.emitterSize = CGSize(width: 120, height: 120)
        
        let sparkleCell = CAEmitterCell()
        sparkleCell.birthRate = 20
        sparkleCell.lifetime = 3.0
        sparkleCell.velocity = 60
        sparkleCell.velocityRange = 40
        sparkleCell.emissionRange = .pi * 2
        sparkleCell.scale = 0.2
        sparkleCell.scaleRange = 0.3
        sparkleCell.alphaSpeed = -0.4
        sparkleCell.contents = createEnhancedSparkleImage()?.cgImage
        
        sparkleLayer.emitterCells = [sparkleCell]
        view.layer.addSublayer(sparkleLayer)
        
        // Add particle trail effect
        particleLayer.emitterPosition = CGPoint(x: view.bounds.midX, y: view.bounds.midY - 40)
        particleLayer.emitterShape = .circle
        particleLayer.emitterSize = CGSize(width: 80, height: 80)
        
        let particleCell = CAEmitterCell()
        particleCell.birthRate = 8
        particleCell.lifetime = 2.0
        particleCell.velocity = 30
        particleCell.velocityRange = 20
        particleCell.emissionRange = .pi * 2
        particleCell.scale = 0.1
        particleCell.scaleSpeed = 0.1
        particleCell.alphaSpeed = -0.5
        particleCell.contents = createParticleImage()?.cgImage
        
        particleLayer.emitterCells = [particleCell]
        view.layer.addSublayer(particleLayer)
    }
    
    private func startProgressGlowAnimation() {
        let glowAnimation = CABasicAnimation(keyPath: "shadowRadius")
        glowAnimation.duration = 1.5
        glowAnimation.fromValue = 4
        glowAnimation.toValue = 12
        glowAnimation.autoreverses = true
        glowAnimation.repeatCount = .infinity
        glowAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        
        progressGlowView.layer.add(glowAnimation, forKey: "progressGlow")
    }
    
    private func animateLoadingText() {
        // Enhanced text animation with scale effect
        UIView.animate(withDuration: 0.3, animations: {
            self.loadingLabel.transform = CGAffineTransform(scaleX: 1.05, y: 1.05)
        }) { _ in
            UIView.animate(withDuration: 0.3) {
                self.loadingLabel.transform = CGAffineTransform.identity
            }
        }
        
        UIView.transition(with: loadingLabel,
                         duration: 0.4,
                         options: .transitionCrossDissolve,
                         animations: nil,
                         completion: nil)
    }
    
    private func createEnhancedSparkleImage() -> UIImage? {
        let size = CGSize(width: 24, height: 24)
        
        UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
        defer { UIGraphicsEndImageContext() }
        
        guard let context = UIGraphicsGetCurrentContext() else { return nil }
        
        // Create gradient for sparkle
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let colors = [UIColor.systemYellow.cgColor, UIColor.systemOrange.cgColor]
        let gradient = CGGradient(colorsSpace: colorSpace, colors: colors as CFArray, locations: nil)!
        
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let radius: CGFloat = 4
        
        // Draw enhanced star shape
        let path = CGMutablePath()
        for i in 0..<8 {
            let angle = Double(i) * .pi / 4
            let isOuter = i % 2 == 0
            let currentRadius = isOuter ? radius : radius * 0.5
            let x = center.x + CGFloat(cos(angle)) * currentRadius
            let y = center.y + CGFloat(sin(angle)) * currentRadius
            
            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        path.closeSubpath()
        
        context.addPath(path)
        context.clip()
        context.drawRadialGradient(gradient, startCenter: center, startRadius: 0, endCenter: center, endRadius: radius, options: [])
        
        return UIGraphicsGetImageFromCurrentImageContext()
    }
    
    private func createParticleImage() -> UIImage? {
        let size = CGSize(width: 8, height: 8)
        
        UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
        defer { UIGraphicsEndImageContext() }
        
        guard let context = UIGraphicsGetCurrentContext() else { return nil }
        
        context.setFillColor(UIColor.systemBlue.withAlphaComponent(0.8).cgColor)
        context.fillEllipse(in: CGRect(origin: .zero, size: size))
        
        return UIGraphicsGetImageFromCurrentImageContext()
    }
    
    // MARK: - Navigation
    private func navigateToDashboard() {
        // Epic completion animation sequence
        startCompletionAnimation()
    }
    
    private func startCompletionAnimation() {
        // First: Flash effect
        let flashView = UIView(frame: view.bounds)
        flashView.backgroundColor = UIColor.white.withAlphaComponent(0.8)
        flashView.alpha = 0
        view.addSubview(flashView)
        
        UIView.animate(withDuration: 0.2) {
            flashView.alpha = 1
        } completion: { _ in
            UIView.animate(withDuration: 0.3) {
                flashView.alpha = 0
            } completion: { _ in
                flashView.removeFromSuperview()
            }
        }
        
        // Second: Coin explosion effect
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.startCoinExplosionAnimation()
        }
        
        // Third: Final transition
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            self.performFinalTransition()
        }
    }
    
    private func startCoinExplosionAnimation() {
        // Scale up the coin dramatically
        UIView.animate(withDuration: 0.8, delay: 0, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.8, options: .curveEaseOut) {
            self.coinImageView.transform = CGAffineTransform(scaleX: 2.0, y: 2.0)
            self.gameStyleTitleLabel.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
        }
        
        // Intensify all particle effects
        sparkleLayer.birthRate *= 5
        particleLayer.birthRate *= 3
        
        // Pulse all glow effects
        let intensePulse = CABasicAnimation(keyPath: "shadowRadius")
        intensePulse.duration = 0.3
        intensePulse.fromValue = 20
        intensePulse.toValue = 40
        intensePulse.autoreverses = true
        intensePulse.repeatCount = 2
        
        coinImageView.layer.add(intensePulse, forKey: "completionPulse")
        gameStyleTitleLabel.layer.add(intensePulse, forKey: "titleCompletionPulse")
    }
    
    private func performFinalTransition() {
        // Fade out all elements except coin
        UIView.animate(withDuration: 0.5) {
            self.gameStyleTitleLabel.alpha = 0
            self.loadingLabel.alpha = 0
            self.percentageLabel.alpha = 0
            self.progressView.alpha = 0
            self.progressGlowView.alpha = 0
            self.orbitingTokensView.alpha = 0
        }
        
        // Final coin animation and transition
        UIView.animate(withDuration: 0.8, delay: 0.2, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.5, options: .curveEaseInOut) {
            self.coinImageView.transform = CGAffineTransform(scaleX: 0.1, y: 0.1)
            self.coinImageView.alpha = 0
            self.view.alpha = 0.3
        } completion: { _ in
            // Navigate to dashboard
            let dashboardVC = DashboardViewController()
            let navController = UINavigationController(rootViewController: dashboardVC)
            navController.modalPresentationStyle = .fullScreen
            
            self.present(navController, animated: true) {
                self.cleanup()
            }
        }
    }
    
    private func cleanup() {
        sparkleLayer.removeFromSuperlayer()
        particleLayer.removeFromSuperlayer()
        coinGlowLayer.removeFromSuperlayer()
        pulseLayer.removeFromSuperlayer()
        backgroundGradientLayer.removeFromSuperlayer()
        animatedBackgroundLayer.removeFromSuperlayer()
    }
    
    deinit {
        Task { @MainActor in
            viewModel.stopLoading()
        }
        cleanup()
    }
}