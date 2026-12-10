// Architecture: PortsAndAdapters
// Layer: Data

import Foundation
import UIKit
import CoreImage

struct QuadPTRPoints: Equatable, Sendable {
    var topLeftPTRValue: CGPoint
    var topRightPTRValue: CGPoint
    var bottomLeftPTRValue: CGPoint
    var bottomRightPTRValue: CGPoint

    static let defaultPTRValue = QuadPTRPoints(
        topLeftPTRValue: CGPoint(x: 0.04, y: 0.10),
        topRightPTRValue: CGPoint(x: 0.96, y: 0.10),
        bottomLeftPTRValue: CGPoint(x: 0.04, y: 0.90),
        bottomRightPTRValue: CGPoint(x: 0.96, y: 0.90)
    )

    var isPTRUsable: Bool {
        let widthPTRValue = abs(topRightPTRValue.x - topLeftPTRValue.x)
        let heightPTRValue = abs(bottomLeftPTRValue.y - topLeftPTRValue.y)
        return widthPTRValue > 0.02 && heightPTRValue > 0.02
    }
}

enum ImagePTRProcessor {
    static func cropPTRImage(_ imagePTRValue: UIImage, quadPTRValue: QuadPTRPoints) -> UIImage? {
        guard let inputCIImagePTRValue = CIImage(image: imagePTRValue, options: [.applyOrientationProperty: true]) else {
            return nil
        }
        let extentPTRValue = inputCIImagePTRValue.extent
        let usablePTRQuad = quadPTRValue.isPTRUsable ? quadPTRValue : QuadPTRPoints.defaultPTRValue
        func pointPTRValue(_ normalizedPTRValue: CGPoint) -> CGPoint {
            CGPoint(
                x: extentPTRValue.origin.x + extentPTRValue.width * normalizedPTRValue.x,
                y: extentPTRValue.origin.y + extentPTRValue.height * (1 - normalizedPTRValue.y)
            )
        }
        guard let filterPTRValue = CIFilter(name: "CIPerspectiveCorrection") else { return nil }
        filterPTRValue.setValue(inputCIImagePTRValue, forKey: kCIInputImageKey)
        filterPTRValue.setValue(CIVector(cgPoint: pointPTRValue(usablePTRQuad.topLeftPTRValue)), forKey: "inputTopLeft")
        filterPTRValue.setValue(CIVector(cgPoint: pointPTRValue(usablePTRQuad.topRightPTRValue)), forKey: "inputTopRight")
        filterPTRValue.setValue(CIVector(cgPoint: pointPTRValue(usablePTRQuad.bottomLeftPTRValue)), forKey: "inputBottomLeft")
        filterPTRValue.setValue(CIVector(cgPoint: pointPTRValue(usablePTRQuad.bottomRightPTRValue)), forKey: "inputBottomRight")
        guard let outputCIImagePTRValue = filterPTRValue.outputImage else { return nil }
        let contextPTRValue = CIContext(options: [.useSoftwareRenderer: false])
        guard let cgImagePTRValue = contextPTRValue.createCGImage(outputCIImagePTRValue, from: outputCIImagePTRValue.extent) else {
            return nil
        }
        var resultPTRImage = UIImage(cgImage: cgImagePTRValue)
        let maxSidePTRValue: CGFloat = 1_600
        let largestPTRSide = max(resultPTRImage.size.width, resultPTRImage.size.height)
        if largestPTRSide > maxSidePTRValue {
            let scalePTRValue = maxSidePTRValue / largestPTRSide
            let newSizePTRValue = CGSize(
                width: resultPTRImage.size.width * scalePTRValue,
                height: resultPTRImage.size.height * scalePTRValue
            )
            let rendererPTRValue = UIGraphicsImageRenderer(size: newSizePTRValue)
            resultPTRImage = rendererPTRValue.image { _ in
                resultPTRImage.draw(in: CGRect(origin: .zero, size: newSizePTRValue))
            }
        }
        return resultPTRImage
    }

    static func resizePTRImage(_ imagePTRValue: UIImage, maxSidePTRValue: CGFloat) -> UIImage {
        let largestPTRSide = max(imagePTRValue.size.width, imagePTRValue.size.height)
        guard largestPTRSide > maxSidePTRValue else { return imagePTRValue }
        let scalePTRValue = maxSidePTRValue / largestPTRSide
        let newSizePTRValue = CGSize(
            width: imagePTRValue.size.width * scalePTRValue,
            height: imagePTRValue.size.height * scalePTRValue
        )
        let rendererPTRValue = UIGraphicsImageRenderer(size: newSizePTRValue)
        return rendererPTRValue.image { _ in
            imagePTRValue.draw(in: CGRect(origin: .zero, size: newSizePTRValue))
        }
    }
}
