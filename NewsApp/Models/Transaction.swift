import Foundation

// MARK: - Transaction Model
struct Transaction: Codable, Identifiable {
    let id: String
    let type: TransactionType
    let amount: Double
    let toAddress: String?
    let fromAddress: String?
    let timestamp: Date
    let status: TransactionStatus
    let txHash: String
    let gasUsed: Double?
    
    init(type: TransactionType, amount: Double, toAddress: String? = nil, fromAddress: String? = nil, status: TransactionStatus = .pending, timestamp: Date = Date()) {
        self.id = UUID().uuidString
        self.type = type
        self.amount = amount
        self.toAddress = toAddress
        self.fromAddress = fromAddress
        self.timestamp = timestamp
        self.status = status
        self.txHash = Transaction.generateMockTxHash()
        self.gasUsed = Double.random(in: 0.001...0.005)
    }
    
    private static func generateMockTxHash() -> String {
        let chars = "0123456789abcdef"
        return "0x" + String((0..<64).map { _ in chars.randomElement()! })
    }
    
    // Mock transaction history
    static func mockTransactionHistory() -> [Transaction] {
        let addresses = [
            "0xa1b2c3d4e5f6789012345678901234567890abcd",
            "0xfedcba0987654321098765432109876543210fed",
            "0x1234567890abcdef1234567890abcdef12345678"
        ]
        
        var transactions: [Transaction] = []
        
        // Generate mock transactions
        for i in 0..<10 {
            let isReceived = Bool.random()
            let amount = Double.random(in: 10...1000)
            let daysAgo = Double(i * 2)
            
            // Create transaction with past timestamp
            let calendar = Calendar.current
            let pastDate = calendar.date(byAdding: .day, value: -Int(daysAgo), to: Date()) ?? Date()
            
            let transaction = Transaction(
                type: isReceived ? .received : .sent,
                amount: amount,
                toAddress: isReceived ? nil : addresses.randomElement(),
                fromAddress: isReceived ? addresses.randomElement() : nil,
                status: .completed,
                timestamp: pastDate
            )
            
            transactions.append(transaction)
        }
        
        return transactions.sorted { $0.timestamp > $1.timestamp }
    }
}

// MARK: - Transaction Enums
enum TransactionType: String, Codable, CaseIterable {
    case sent = "sent"
    case received = "received"
    case swap = "swap"
    
    var displayName: String {
        switch self {
        case .sent:
            return "Sent"
        case .received:
            return "Received"
        case .swap:
            return "Swapped"
        }
    }
    
    var symbol: String {
        switch self {
        case .sent:
            return "↑"
        case .received:
            return "↓"
        case .swap:
            return "⇄"
        }
    }
}

enum TransactionStatus: String, Codable {
    case pending = "pending"
    case completed = "completed"
    case failed = "failed"
    
    var displayName: String {
        switch self {
        case .pending:
            return "Pending"
        case .completed:
            return "Completed"
        case .failed:
            return "Failed"
        }
    }
}