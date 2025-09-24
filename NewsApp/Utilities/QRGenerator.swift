import UIKit
import CoreImage

// MARK: - QR Generator Utility
class QRGenerator {
    
    enum QRError: Error, LocalizedError {
        case invalidInput
        case generationFailed
        case scalingFailed
        
        var errorDescription: String? {
            switch self {
            case .invalidInput:
                return "Invalid input data for QR code generation"
            case .generationFailed:
                return "Failed to generate QR code"
            case .scalingFailed:
                return "Failed to scale QR code image"
            }
        }
    }
    
    // MARK: - Generate QR Code (Static 300x300) - Default "Dummy"
    static func generateQRCode(from string: String = "Dummy") throws -> UIImage {
        let size = CGSize(width: 300, height: 300)
        print("[QRGenerator] Generating QR code for string: \(string)")
        print("[QRGenerator] Target size: \(size)")
        
        guard !string.isEmpty else {
            print("[QRGenerator] Error: Empty string input")
            throw QRError.invalidInput
        }
        
        guard let data = string.data(using: .utf8) else {
            print("[QRGenerator] Error: Failed to convert string to data")
            throw QRError.invalidInput
        }
        
        // Create QR code filter
        guard let filter = CIFilter(name: "CIQRCodeGenerator") else {
            print("[QRGenerator] Error: CIQRCodeGenerator filter not available")
            throw QRError.generationFailed
        }
        
        filter.setValue(data, forKey: "inputMessage")
        filter.setValue("M", forKey: "inputCorrectionLevel") // Medium error correction
        
        guard let ciImage = filter.outputImage else {
            print("[QRGenerator] Error: Failed to get output image from filter")
            throw QRError.generationFailed
        }
        
        print("[QRGenerator] CIImage created successfully, extent: \(ciImage.extent)")
        
        // KEY FIX: Use nearest neighbor interpolation for sharp scaling
        let scaleX = size.width / ciImage.extent.width
        let scaleY = size.height / ciImage.extent.height
        print("[QRGenerator] Scaling factors - X: \(scaleX), Y: \(scaleY)")
        
        let scaledImage = ciImage.transformed(by: CGAffineTransform(scaleX: scaleX, y: scaleY))
        
        // Create context with kCIContextUseSoftwareRenderer for better quality
        let context = CIContext(options: [
            .useSoftwareRenderer: true,
            .workingColorSpace: CGColorSpace(name: CGColorSpace.sRGB)!
        ])
        
        guard let cgImage = context.createCGImage(scaledImage, from: scaledImage.extent) else {
            print("[QRGenerator] Error: Failed to create CGImage from CIImage")
            throw QRError.scalingFailed
        }
        
        let finalImage = UIImage(cgImage: cgImage)
        print("[QRGenerator] QR generation successful, final image size: \(finalImage.size)")
        
        return finalImage
    }
    
    // MARK: - Generate Pixel-Perfect QR Code (Static 250x250) - Default "Dummy"
    static func generatePixelPerfectQRCode(from string: String = "Dummy") throws -> UIImage {
        let pixelsPerModule = 10
        let size = CGSize(width: 250, height: 250)
        print("[QRGenerator] Generating pixel-perfect QR code")
        
        guard !string.isEmpty else {
            throw QRError.invalidInput
        }
        
        guard let data = string.data(using: .utf8) else {
            throw QRError.invalidInput
        }
        
        // Create QR code filter
        guard let filter = CIFilter(name: "CIQRCodeGenerator") else {
            throw QRError.generationFailed
        }
        
        filter.setValue(data, forKey: "inputMessage")
        filter.setValue("M", forKey: "inputCorrectionLevel")
        
        guard let ciImage = filter.outputImage else {
            throw QRError.generationFailed
        }
        
        // Calculate exact scale for pixel-perfect result
        let originalSize = ciImage.extent.size
        let scale = CGFloat(pixelsPerModule)
        let targetSize = CGSize(width: originalSize.width * scale, height: originalSize.height * scale)
        
        // Use UIGraphics for pixel-perfect scaling
        UIGraphicsBeginImageContextWithOptions(targetSize, false, 1.0) // Scale 1.0 for exact pixels
        defer { UIGraphicsEndImageContext() }
        
        guard let context = UIGraphicsGetCurrentContext() else {
            throw QRError.scalingFailed
        }
        
        // Disable interpolation for sharp edges
        context.interpolationQuality = .none
        
        // Convert CIImage to CGImage first
        let ciContext = CIContext(options: [.useSoftwareRenderer: true])
        guard let cgImage = ciContext.createCGImage(ciImage, from: ciImage.extent) else {
            throw QRError.scalingFailed
        }
        
        // Draw with no interpolation
        context.draw(cgImage, in: CGRect(origin: .zero, size: targetSize))
        
        guard let pixelPerfectImage = UIGraphicsGetImageFromCurrentImageContext() else {
            throw QRError.scalingFailed
        }
        
        return pixelPerfectImage
    }
    
    // MARK: - Generate Styled QR Code (Static 280x280) - Default "Dummy"
    static func generateStyledQRCode(
        from string: String = "Dummy",
        backgroundColor: UIColor = .white,
        foregroundColor: UIColor = .black
    ) throws -> UIImage {
        
        let size = CGSize(width: 280, height: 280)
        let cornerRadius: CGFloat = 12
        let padding: CGFloat = 20
        
        // Generate sharp QR code first
        let adjustedSize = CGSize(width: size.width - (padding * 2), height: size.height - (padding * 2))
        let qrImage = try generatePixelPerfectQRCode(from: string)
        
        // Create styled version with proper rendering
        UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
        defer { UIGraphicsEndImageContext() }
        
        guard let context = UIGraphicsGetCurrentContext() else {
            throw QRError.scalingFailed
        }
        
        // Disable interpolation for sharp QR code
        context.interpolationQuality = .none
        
        // Draw background with rounded corners
        let backgroundRect = CGRect(origin: .zero, size: size)
        let backgroundPath = UIBezierPath(roundedRect: backgroundRect, cornerRadius: cornerRadius)
        
        backgroundColor.setFill()
        backgroundPath.fill()
        
        // Create clipping path for QR code
        backgroundPath.addClip()
        
        // Calculate QR code position (centered with padding)
        let qrRect = CGRect(
            x: padding,
            y: padding,
            width: size.width - (padding * 2),
            height: size.height - (padding * 2)
        )
        
        // Draw QR code with custom colors and sharp edges
        if let coloredQRImage = qrImage.withTintColor(foregroundColor, renderingMode: .alwaysTemplate) {
            coloredQRImage.draw(in: qrRect)
        } else {
            qrImage.draw(in: qrRect)
        }
        
        guard let styledImage = UIGraphicsGetImageFromCurrentImageContext() else {
            throw QRError.scalingFailed
        }
        
        return styledImage
    }
    
    // MARK: - Generate Wallet Address QR Code (Static 300x300)
    static func generateWalletQRCode(
        address: String,
        amount: Double? = nil
    ) throws -> UIImage {
        
        print("[QRGenerator] Generating wallet QR code for address: \(address)")
        print("[QRGenerator] Amount: \(amount ?? 0)")
        
        var qrString = address
        
        // If amount is provided, create a more structured QR code
        if let amount = amount, amount > 0 {
            qrString = "ethereum:\(address)?value=\(Int(amount * 1e18))" // Wei conversion
            print("[QRGenerator] Using structured QR string: \(qrString)")
        } else {
            print("[QRGenerator] Using simple address: \(qrString)")
        }
        
        return try generateStyledQRCode(
            from: qrString,
            backgroundColor: UIColor.systemBackground,
            foregroundColor: UIColor.label
        )
    }
    
    // MARK: - Validate QR Code Content
    static func isValidWalletAddress(_ address: String) -> Bool {
        // Basic Ethereum address validation
        let pattern = "^0x[a-fA-F0-9]{40}$"
        let regex = NSPredicate(format: "SELF MATCHES %@", pattern)
        return regex.evaluate(with: address)
    }
}

// MARK: - UIImage Extension
extension UIImage {
    func withTintColor(_ color: UIColor, renderingMode: RenderingMode = .automatic) -> UIImage? {
        UIGraphicsBeginImageContextWithOptions(size, false, scale)
        defer { UIGraphicsEndImageContext() }
        
        guard let context = UIGraphicsGetCurrentContext() else { return nil }
        
        // Disable interpolation for sharp edges
        context.interpolationQuality = .none
        
        color.set()
        withRenderingMode(.alwaysTemplate).draw(in: CGRect(origin: .zero, size: size))
        
        return UIGraphicsGetImageFromCurrentImageContext()?.withRenderingMode(renderingMode)
    }
}

// MARK: - Usage Example
/*
class QRTestViewController: UIViewController {
    @IBOutlet weak var qrImageView: UIImageView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        generateTestQR()
    }
    
    func generateTestQR() {
        do {
            // Method 1: Sharp pixel-perfect QR with "Dummy" (250x250)
            let sharpQR = try QRGenerator.generatePixelPerfectQRCode()
            qrImageView.image = sharpQR
            
            // Method 2: Styled QR with "Dummy" (280x280)
            let styledQR = try QRGenerator.generateStyledQRCode(
                backgroundColor: .systemBackground,
                foregroundColor: .label
            )
            qrImageView.image = styledQR
            
            // Method 3: Custom text QR
            let customQR = try QRGenerator.generateQRCode(from: "Custom Text")
            qrImageView.image = customQR
            
        } catch {
            print("QR Generation failed: \(error)")
        }
    }
}
*/
