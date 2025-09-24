import Foundation
import Combine

// MARK: - Loader View Model
@MainActor
class LoaderViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var progress: Double = 0.0
    @Published var loadingText = "Initializing Wallet..."
    @Published var isComplete = false
    @Published var coinRotation: Double = 0.0
    
    // MARK: - Private Properties
    private var progressTimer: Timer?
    private var rotationTimer: Timer?
    private let loadingMessages = [
        "Initializing Wallet...",
        "Connecting to Network...",
        "Syncing Blockchain...",
        "Loading Balance...",
        "Fetching Transactions...",
        "Almost Ready...",
        "Welcome to STOK!"
    ]
    
    // MARK: - Public Methods
    
    func startLoading() {
        progress = 0.0
        isComplete = false
        coinRotation = 0.0
        
        startProgressAnimation()
        startCoinRotation()
    }
    
    func stopLoading() {
        progressTimer?.invalidate()
        rotationTimer?.invalidate()
        progressTimer = nil
        rotationTimer = nil
    }
    
    // MARK: - Private Methods
    
    private func startProgressAnimation() {
        progressTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            Task { @MainActor in
                if self.progress < 1.0 {
                    // Variable speed progress for more realistic loading
                    let increment = self.calculateProgressIncrement()
                    self.progress += increment
                    
                    // Update loading text based on progress
                    self.updateLoadingText()
                } else {
                    self.progress = 1.0
                    self.loadingText = "Welcome to STOK!"
                    
                    // Small delay before completion
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        Task { @MainActor in
                            self.isComplete = true
                            self.stopLoading()
                        }
                    }
                }
            }
        }
    }
    
    private func startCoinRotation() {
        rotationTimer = Timer.scheduledTimer(withTimeInterval: 0.02, repeats: true) { _ in
            Task { @MainActor in
                self.coinRotation += 3.0 // Degrees per frame
                if self.coinRotation >= 360.0 {
                    self.coinRotation = 0.0
                }
            }
        }
    }
    
    private func calculateProgressIncrement() -> Double {
        // Variable speed: slower at start and end, faster in middle
        let normalizedProgress = progress
        
        if normalizedProgress < 0.1 {
            return 0.005 // Slow start
        } else if normalizedProgress < 0.8 {
            return 0.015 // Fast middle
        } else {
            return 0.008 // Slow finish
        }
    }
    
    private func updateLoadingText() {
        let messageIndex = min(Int(progress * Double(loadingMessages.count)), loadingMessages.count - 1)
        loadingText = loadingMessages[messageIndex]
    }
    
    deinit {
        Task { @MainActor in
            stopLoading()
        }
    }
}

// MARK: - Loading Phase Enum
enum LoadingPhase: CaseIterable {
    case initializing
    case connecting
    case syncing
    case loadingBalance
    case fetchingTransactions
    case finalizing
    case complete
    
    var message: String {
        switch self {
        case .initializing:
            return "Initializing Wallet..."
        case .connecting:
            return "Connecting to Network..."
        case .syncing:
            return "Syncing Blockchain..."
        case .loadingBalance:
            return "Loading Balance..."
        case .fetchingTransactions:
            return "Fetching Transactions..."
        case .finalizing:
            return "Almost Ready..."
        case .complete:
            return "Welcome to STOK!"
        }
    }
    
    var duration: Double {
        switch self {
        case .initializing:
            return 1.0
        case .connecting:
            return 0.8
        case .syncing:
            return 1.2
        case .loadingBalance:
            return 0.6
        case .fetchingTransactions:
            return 0.9
        case .finalizing:
            return 0.7
        case .complete:
            return 0.5
        }
    }
}
