import Foundation
import Combine

// MARK: - Send View Model
@MainActor
class SendViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var recipientAddress: String = ""
    @Published var amount: String = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var successMessage: String?
    @Published var currentBalance: Balance?
    
    // MARK: - Private Properties
    private let walletStorage = WalletStorage.shared
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Computed Properties
    var isValidAddress: Bool {
        return QRGenerator.isValidWalletAddress(recipientAddress.trimmingCharacters(in: .whitespacesAndNewlines))
    }
    
    var isValidAmount: Bool {
        guard let amountValue = Double(amount), amountValue > 0 else { return false }
        guard let balance = currentBalance else { return false }
        return amountValue <= balance.stokAmount
    }
    
    var canSendTransaction: Bool {
        return isValidAddress && isValidAmount && !isLoading
    }
    
    var formattedBalance: String {
        guard let balance = currentBalance else { return "0.00" }
        return String(format: "%.2f STOK", balance.stokAmount)
    }
    
    var maxSendableAmount: Double {
        guard let balance = currentBalance else { return 0.0 }
        // Reserve small amount for gas fees in real implementation
        return max(0, balance.stokAmount - 0.01)
    }
    
    // MARK: - Initialization
    init() {
        loadBalance()
    }
    
    // MARK: - Public Methods
    
    func sendTransaction() {
        guard canSendTransaction else {
            errorMessage = "Invalid transaction details"
            return
        }
        
        guard let sendAmount = Double(amount) else {
            errorMessage = "Invalid amount"
            return
        }
        
        isLoading = true
        errorMessage = nil
        successMessage = nil
        
        Task {
            do {
                // Simulate network delay
                try await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
                
                // Create mock transaction
                let transaction = Transaction(
                    type: .sent,
                    amount: sendAmount,
                    toAddress: recipientAddress.trimmingCharacters(in: .whitespacesAndNewlines),
                    status: .completed
                )
                
                // Update balance
                if let currentBalance = currentBalance {
                    let newBalance = Balance(
                        stokAmount: currentBalance.stokAmount - sendAmount,
                        usdValue: currentBalance.usdValue - (sendAmount * 0.54) // Mock USD conversion
                    )
                    walletStorage.saveBalance(newBalance)
                    self.currentBalance = newBalance
                }
                
                // Save transaction
                walletStorage.addTransaction(transaction)
                
                successMessage = "Transaction sent successfully!"
                
                // Clear form
                recipientAddress = ""
                amount = ""
                
                isLoading = false
                
            } catch {
                errorMessage = "Failed to send transaction: \(error.localizedDescription)"
                isLoading = false
            }
        }
    }
    
    func setMaxAmount() {
        amount = String(format: "%.2f", maxSendableAmount)
    }
    
    func validateAddress() {
        let trimmedAddress = recipientAddress.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if !trimmedAddress.isEmpty && !isValidAddress {
            errorMessage = "Invalid wallet address format"
        } else {
            errorMessage = nil
        }
    }
    
    func validateAmount() {
        guard !amount.isEmpty else {
            errorMessage = nil
            return
        }
        
        guard let amountValue = Double(amount) else {
            errorMessage = "Invalid amount format"
            return
        }
        
        if amountValue <= 0 {
            errorMessage = "Amount must be greater than zero"
            return
        }
        
        guard let balance = currentBalance else {
            errorMessage = "Unable to load balance"
            return
        }
        
        if amountValue > balance.stokAmount {
            errorMessage = "Insufficient balance"
            return
        }
        
        errorMessage = nil
    }
    
    func clearMessages() {
        errorMessage = nil
        successMessage = nil
    }
    
    // MARK: - Private Methods
    
    private func loadBalance() {
        currentBalance = walletStorage.loadBalance()
    }
}

// MARK: - Send Transaction State
enum SendTransactionState {
    case idle
    case validating
    case sending
    case success
    case failure(String)
}