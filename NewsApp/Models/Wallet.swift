import Foundation

// MARK: - Wallet Model
struct Wallet: Codable {
    let address: String
    let privateKey: String
    let publicKey: String
    let isImported: Bool
    let creationDate: Date
    
    init(address: String, privateKey: String, publicKey: String, isImported: Bool = false) {
        self.address = address
        self.privateKey = privateKey
        self.publicKey = publicKey
        self.isImported = isImported
        self.creationDate = Date()
    }
    
    // Mock wallet generation for prototype
    static func generateMockWallet() -> Wallet {
        let mockAddress = generateMockAddress()
        let mockPrivateKey = generateMockPrivateKey()
        let mockPublicKey = generateMockPublicKey()
        
        return Wallet(
            address: mockAddress,
            privateKey: mockPrivateKey,
            publicKey: mockPublicKey,
            isImported: false
        )
    }
    
    static func importMockWallet(seedPhrase: String) -> Wallet {
        // In a real app, this would derive keys from seed phrase
        let mockAddress = generateMockAddress()
        let mockPrivateKey = generateMockPrivateKey()
        let mockPublicKey = generateMockPublicKey()
        
        return Wallet(
            address: mockAddress,
            privateKey: mockPrivateKey,
            publicKey: mockPublicKey,
            isImported: true
        )
    }
    
    private static func generateMockAddress() -> String {
        let chars = "0123456789abcdef"
        return "0x" + String((0..<40).map { _ in chars.randomElement()! })
    }
    
    private static func generateMockPrivateKey() -> String {
        let chars = "0123456789abcdef"
        return String((0..<64).map { _ in chars.randomElement()! })
    }
    
    private static func generateMockPublicKey() -> String {
        let chars = "0123456789abcdef"
        return String((0..<128).map { _ in chars.randomElement()! })
    }
}

// MARK: - Balance Model
struct Balance: Codable {
    let stokAmount: Double
    let usdValue: Double
    
    static let mockBalance = Balance(stokAmount: 10000.0, usdValue: 5420.50)
}