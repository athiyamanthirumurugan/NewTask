import Foundation
import Combine

// MARK: - Setup View Model
@MainActor
class SetupViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isWalletCreated = false
    
    // MARK: - Private Properties
    private let walletStorage = WalletStorage.shared
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    init() {
        checkWalletStatus()
    }
    
    // MARK: - Public Methods
    
    func createNewWallet() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                // Simulate wallet creation delay for UX
                try await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
                
                let newWallet = Wallet.generateMockWallet()
                try walletStorage.saveWallet(newWallet)
                
                // Initialize mock data
                walletStorage.initializeMockDataIfNeeded()
                
                isWalletCreated = true
                isLoading = false
                
            } catch {
                errorMessage = "Failed to create wallet: \(error.localizedDescription)"
                isLoading = false
            }
        }
    }
    
    func importWallet(seedPhrase: String) {
        guard !seedPhrase.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "Please enter a valid seed phrase"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                // Simulate wallet import delay for UX
                try await Task.sleep(nanoseconds: 1_500_000_000) // 1.5 seconds
                
                let importedWallet = Wallet.importMockWallet(seedPhrase: seedPhrase)
                try walletStorage.saveWallet(importedWallet)
                
                // Initialize mock data
                walletStorage.initializeMockDataIfNeeded()
                
                isWalletCreated = true
                isLoading = false
                
            } catch {
                errorMessage = "Failed to import wallet: \(error.localizedDescription)"
                isLoading = false
            }
        }
    }
    
    func validateSeedPhrase(_ seedPhrase: String) -> Bool {
        let words = seedPhrase.trimmingCharacters(in: .whitespacesAndNewlines)
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
        
        // Basic validation: 12 or 24 words
        return words.count == 12 || words.count == 24
    }
    
    func clearError() {
        errorMessage = nil
    }
    
    // MARK: - Private Methods
    
    private func checkWalletStatus() {
        isWalletCreated = walletStorage.isWalletSetup
    }
}

// MARK: - Setup State Enum
enum SetupState {
    case initial
    case creating
    case importing
    case completed
    case error(String)
}