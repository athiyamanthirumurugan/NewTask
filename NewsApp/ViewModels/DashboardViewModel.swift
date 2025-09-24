import Foundation
import Combine

// MARK: - Dashboard View Model
@MainActor
class DashboardViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var balance: Balance?
    @Published var transactions: [Transaction] = []
    @Published var btcPrice: AggregatedPrice?
    @Published var isLoadingPrice = false
    @Published var isRefreshing = false
    @Published var errorMessage: String?
    @Published var walletAddress: String = ""
    
    // MARK: - Private Properties
    private let walletStorage = WalletStorage.shared
    private let priceService = PriceService.shared
    private var cancellables = Set<AnyCancellable>()
    private var priceUpdateTimer: Timer?
    
    // MARK: - Computed Properties
    var formattedBalance: String {
        guard let balance = balance else { return "0.00" }
        return String(format: "%.2f", balance.stokAmount)
    }
    
    var formattedUSDValue: String {
        guard let balance = balance else { return "$0.00" }
        return String(format: "$%.2f", balance.usdValue)
    }
    
    var formattedBTCPrice: String {
        guard let btcPrice = btcPrice else { return "$0.00" }
        return String(format: "$%.2f", btcPrice.medianPrice)
    }
    
    var recentTransactions: [Transaction] {
        Array(transactions.prefix(5))
    }
    
    // MARK: - Initialization
    init() {
        loadWalletData()
        startPriceUpdates()
    }
    
    // MARK: - Public Methods
    
    func refreshData() {
        isRefreshing = true
        
        Task {
            await loadBalance()
            await loadTransactions()
            await fetchBTCPrice()
            
            await MainActor.run {
                isRefreshing = false
            }
        }
    }
    
    func loadWalletData() {
        Task {
            await loadWalletAddress()
            await loadBalance()
            await loadTransactions()
            await fetchBTCPrice()
        }
    }
    
    // MARK: - Private Methods
    
    private func loadWalletAddress() async {
        do {
            let wallet = try walletStorage.loadWallet()
            walletAddress = wallet.address
        } catch {
            print("Failed to load wallet address: \(error)")
        }
    }
    
    private func loadBalance() async {
        if let storedBalance = walletStorage.loadBalance() {
            balance = storedBalance
        } else {
            // Initialize with mock data
            let mockBalance = Balance.mockBalance
            walletStorage.saveBalance(mockBalance)
            balance = mockBalance
        }
    }
    
    private func loadTransactions() async {
        let storedTransactions = walletStorage.loadTransactions()
        
        if storedTransactions.isEmpty {
            // Initialize with mock data
            let mockTransactions = Transaction.mockTransactionHistory()
            walletStorage.saveTransactions(mockTransactions)
            transactions = mockTransactions
        } else {
            transactions = storedTransactions
        }
    }
    
    private func fetchBTCPrice() async {
        isLoadingPrice = true
        
        // Try to fetch real price, fall back to mock if needed
        if let aggregatedPrice = await priceService.fetchAggregatedBTCPrice() {
            btcPrice = aggregatedPrice
            walletStorage.lastPriceUpdate = Date()
        } else {
            // Use mock price as fallback
            btcPrice = priceService.getMockPrice()
        }
        
        isLoadingPrice = false
    }
    
    private func startPriceUpdates() {
        // Update price every 5 minutes
        priceUpdateTimer = Timer.scheduledTimer(withTimeInterval: 300, repeats: true) { _ in
            Task {
                await self.fetchBTCPrice()
            }
        }
    }
    
    func addNewTransaction(_ transaction: Transaction) {
        transactions.insert(transaction, at: 0)
        walletStorage.addTransaction(transaction)
        
        // Update balance if it's a receive transaction
        if transaction.type == .received, let currentBalance = balance {
            let newBalance = Balance(
                stokAmount: currentBalance.stokAmount + transaction.amount,
                usdValue: currentBalance.usdValue + (transaction.amount * 0.54) // Mock USD conversion
            )
            balance = newBalance
            walletStorage.saveBalance(newBalance)
        }
    }
    
    func getTransactionDisplayInfo(for transaction: Transaction) -> (title: String, subtitle: String, amount: String) {
        let title: String
        let subtitle: String
        let amount: String
        
        switch transaction.type {
        case .sent:
            title = "Sent STOK"
            subtitle = transaction.toAddress?.prefix(10).appending("...") ?? "Unknown"
            amount = "-\(String(format: "%.2f", transaction.amount))"
        case .received:
            title = "Received STOK"
            subtitle = transaction.fromAddress?.prefix(10).appending("...") ?? "Unknown"
            amount = "+\(String(format: "%.2f", transaction.amount))"
        case .swap:
            title = "Swapped"
            subtitle = "STOK Exchange"
            amount = "±\(String(format: "%.2f", transaction.amount))"
        }
        
        return (title, subtitle, amount)
    }
    
    deinit {
        priceUpdateTimer?.invalidate()
    }
}