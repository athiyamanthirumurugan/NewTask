import Foundation

// MARK: - Wallet Storage Service
class WalletStorage {
    static let shared = WalletStorage()
    
    private init() {}
    
    private let keychainService = KeychainService.shared
    private let userDefaults = UserDefaults.standard
    
    // Keys
    private let walletKey = "wallet_data"
    private let balanceKey = "wallet_balance"
    private let transactionsKey = "wallet_transactions"
    private let isWalletSetupKey = "is_wallet_setup"
    private let lastPriceUpdateKey = "last_price_update"
    
    // MARK: - Wallet Management
    
    var isWalletSetup: Bool {
        get {
            userDefaults.bool(forKey: isWalletSetupKey)
        }
        set {
            userDefaults.set(newValue, forKey: isWalletSetupKey)
        }
    }
    
    func saveWallet(_ wallet: Wallet) throws {
        try keychainService.save(wallet, for: walletKey)
        isWalletSetup = true
    }
    
    func loadWallet() throws -> Wallet {
        return try keychainService.load(Wallet.self, for: walletKey)
    }
    
    func deleteWallet() throws {
        try keychainService.delete(for: walletKey)
        deleteBalance()
        deleteTransactions()
        isWalletSetup = false
    }
    
    func walletExists() -> Bool {
        return keychainService.exists(for: walletKey)
    }
    
    // MARK: - Balance Management
    
    func saveBalance(_ balance: Balance) {
        do {
            let data = try JSONEncoder().encode(balance)
            userDefaults.set(data, forKey: balanceKey)
        } catch {
            print("Failed to save balance: \(error)")
        }
    }
    
    func loadBalance() -> Balance? {
        guard let data = userDefaults.data(forKey: balanceKey) else {
            return nil
        }
        
        do {
            return try JSONDecoder().decode(Balance.self, from: data)
        } catch {
            print("Failed to load balance: \(error)")
            return nil
        }
    }
    
    func deleteBalance() {
        userDefaults.removeObject(forKey: balanceKey)
    }
    
    // MARK: - Transaction Management
    
    func saveTransactions(_ transactions: [Transaction]) {
        do {
            let data = try JSONEncoder().encode(transactions)
            userDefaults.set(data, forKey: transactionsKey)
        } catch {
            print("Failed to save transactions: \(error)")
        }
    }
    
    func loadTransactions() -> [Transaction] {
        guard let data = userDefaults.data(forKey: transactionsKey) else {
            return []
        }
        
        do {
            return try JSONDecoder().decode([Transaction].self, from: data)
        } catch {
            print("Failed to load transactions: \(error)")
            return []
        }
    }
    
    func addTransaction(_ transaction: Transaction) {
        var existingTransactions = loadTransactions()
        existingTransactions.insert(transaction, at: 0) // Add at beginning for newest first
        
        // Keep only last 50 transactions for storage efficiency
        if existingTransactions.count > 50 {
            existingTransactions = Array(existingTransactions.prefix(50))
        }
        
        saveTransactions(existingTransactions)
    }
    
    func deleteTransactions() {
        userDefaults.removeObject(forKey: transactionsKey)
    }
    
    // MARK: - Price Update Timestamp
    
    var lastPriceUpdate: Date? {
        get {
            return userDefaults.object(forKey: lastPriceUpdateKey) as? Date
        }
        set {
            userDefaults.set(newValue, forKey: lastPriceUpdateKey)
        }
    }
    
    // MARK: - Mock Data Initialization
    
    func initializeMockDataIfNeeded() {
        // Initialize balance if it doesn't exist
        if loadBalance() == nil {
            saveBalance(Balance.mockBalance)
        }
        
        // Initialize transactions if they don't exist
        if loadTransactions().isEmpty {
            let mockTransactions = Transaction.mockTransactionHistory()
            saveTransactions(mockTransactions)
        }
    }
    
    // MARK: - Reset All Data
    
    func resetAllData() throws {
        try deleteWallet()
        deleteBalance()
        deleteTransactions()
        lastPriceUpdate = nil
    }
}