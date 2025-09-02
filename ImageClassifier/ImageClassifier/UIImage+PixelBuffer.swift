import UIKit
import CoreVideo

extension UIImage {
    
    func pixelBuffer(width: Int, height: Int) -> CVPixelBuffer? {
        let attrs: [CFString: Any] = [
            kCVPixelBufferCGImageCompatibilityKey: true,
            kCVPixelBufferCGBitmapContextCompatibilityKey: true
        ]

        var pixelBuffer: CVPixelBuffer?
        let status = CVPixelBufferCreate(kCFAllocatorDefault,
                                         width,
                                         height,
                                         kCVPixelFormatType_32BGRA,
                                         attrs as CFDictionary,
                                         &pixelBuffer)
        guard status == kCVReturnSuccess, let buffer = pixelBuffer else { return nil }

        CVPixelBufferLockBaseAddress(buffer, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(buffer, .readOnly) }

        // Ensure we have a CGImage to draw
        let cgImage: CGImage? = self.cgImage ?? {
            let renderer = UIGraphicsImageRenderer(size: self.size)
            return renderer.image { _ in self.draw(at: .zero) }.cgImage
        }()
        guard let cg = cgImage else { return nil }

        guard let context = CGContext(data: CVPixelBufferGetBaseAddress(buffer),
                                      width: width,
                                      height: height,
                                      bitsPerComponent: 8,
                                      bytesPerRow: CVPixelBufferGetBytesPerRow(buffer),
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)
        else { return nil }

        // Flip context to match Core Graphics coordinate system
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: 1, y: -1)

        // Aspect-fill draw to avoid distortion
        let imageWidth = CGFloat(cg.width)
        let imageHeight = CGFloat(cg.height)
        let scale = max(CGFloat(width) / imageWidth, CGFloat(height) / imageHeight)
        let scaledWidth = imageWidth * scale
        let scaledHeight = imageHeight * scale
        let x = (CGFloat(width) - scaledWidth) / 2.0
        let y = (CGFloat(height) - scaledHeight) / 2.0
        let drawRect = CGRect(x: x, y: y, width: scaledWidth, height: scaledHeight)

        context.clear(CGRect(x: 0, y: 0, width: CGFloat(width), height: CGFloat(height)))
        context.draw(cg, in: drawRect)

        return buffer
    }
}


