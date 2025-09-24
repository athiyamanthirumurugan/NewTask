import Foundation
import UIKit
import Combine



class ReceiveViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var walletAddress: String = ""
    @Published var qrCodeImage: UIImage?
    @Published var isGeneratingQR: Bool = false
    @Published var errorMessage: String?
    @Published var showCopiedMessage: Bool = false
    @Published var requestAmount: String = ""
    
    // MARK: - Private Properties
    private var cancellables = Set<AnyCancellable>()
    private let mockAddress = "0x742d35Cc6635C0532925a3b8D0E6f8e2f8f8f8f8" // Demo address
    
    // MARK: - Initialization
    init() {
        print("[ReceiveViewModel] Initializing")
        setupInitialData()
        loadDummyQRImage()
    }
    
    // MARK: - Setup Methods
    private func setupInitialData() {
        // Set mock wallet address (in real app, get from wallet service)
        walletAddress = mockAddress
        print("[ReceiveViewModel] Wallet address set: \(walletAddress)")
    }
    
    private func loadDummyQRImage() {
        print("[ReceiveViewModel] Loading dummy QR image from assets")
        
        if let image = UIImage(named: "dummy_qr") {
            qrCodeImage = image
            print("[ReceiveViewModel] ✅ Dummy QR image loaded successfully")
        } else {
            print("[ReceiveViewModel] ❌ Failed to load dummy_qr image from assets")
            errorMessage = "QR image not found in assets"
        }
    }
    
    // MARK: - Public Methods
    func refreshQRCode() {
        print("[ReceiveViewModel] refreshQRCode called - reloading dummy image")
        loadDummyQRImage()
    }
    
    func copyAddressToClipboard() {
        UIPasteboard.general.string = walletAddress
        showCopiedMessage = true
        
        // Hide message after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.showCopiedMessage = false
        }
        
        print("[ReceiveViewModel] Address copied to clipboard")
    }
    
    func updateRequestAmount(_ amount: String) {
        requestAmount = amount
        print("[ReceiveViewModel] Request amount updated: \(amount)")
        // Note: Using dummy QR - amount doesn't change the image
    }
    
    func clearRequestAmount() {
        requestAmount = ""
        print("[ReceiveViewModel] Request amount cleared")
        // Note: Using dummy QR - clearing amount doesn't change the image
    }
    
    func shareAddress() -> String {
        if !requestAmount.isEmpty, let amount = Double(requestAmount), amount > 0 {
            return """
            Please send \(amount) STOK to this address:
            \(walletAddress)
            
            Scan the QR code or copy the address above.
            """
        } else {
            return """
            Send STOK to this address:
            \(walletAddress)
            
            Scan the QR code or copy the address above.
            """
        }
    }
    
    // MARK: - Debug Methods
    func forceRegenerateQR() {
        print("[ReceiveViewModel] Force regenerating QR - reloading dummy image")
        loadDummyQRImage()
    }
    
    func testQRGeneration() {
        print("[ReceiveViewModel] Testing dummy image loading")
        loadDummyQRImage()
    }
}

// MARK: - Extension for easier debugging
extension ReceiveViewModel {
    var debugInfo: String {
        return """
        ReceiveViewModel Debug Info:
        - Wallet Address: \(walletAddress)
        - Request Amount: \(requestAmount)
        - Has QR Image: \(qrCodeImage != nil)
        - Is Generating: \(isGeneratingQR)
        - Error: \(errorMessage ?? "None")
        """
    }
}
