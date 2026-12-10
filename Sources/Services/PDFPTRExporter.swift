// Architecture: PortsAndAdapters
// Layer: Data

import Foundation
import UIKit

enum PDFPTRExporter {
    struct GroupPTRValue {
        var titlePTRValue: String
        var recordsPTRValue: [RecordsPTRRecord]
    }

    static func makePTRPDF(
        groupsPTRValue: [GroupPTRValue],
        filePTRName: String = "随身翻译器-译文"
    ) -> URL? {
        guard !groupsPTRValue.isEmpty else { return nil }
        let pageBoundsPTRValue = CGRect(x: 0, y: 0, width: 595, height: 842)
        let metadataPTRValue: [String: Any] = [
            kCGPDFContextCreator as String: "随身翻译器",
            kCGPDFContextAuthor as String: "随身翻译器",
            kCGPDFContextTitle as String: filePTRName
        ]
        let formatPTRValue = UIGraphicsPDFRendererFormat()
        formatPTRValue.documentInfo = metadataPTRValue
        let rendererPTRValue = UIGraphicsPDFRenderer(bounds: pageBoundsPTRValue, format: formatPTRValue)
        let dataPTRValue = rendererPTRValue.pdfData { contextPTRValue in
            let titleAttributesPTRValue: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 22, weight: .bold),
                .foregroundColor: UIColor.label
            ]
            let headerAttributesPTRValue: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 15, weight: .semibold),
                .foregroundColor: UIColor.label
            ]
            let sourceAttributesPTRValue: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 13, weight: .regular),
                .foregroundColor: UIColor.secondaryLabel
            ]
            let targetAttributesPTRValue: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 15, weight: .regular),
                .foregroundColor: UIColor.label
            ]
            var currentYPTRValue: CGFloat = 0
            func beginPagePTRValue() {
                contextPTRValue.beginPage()
                currentYPTRValue = 48
            }
            beginPagePTRValue()
            let titlePTRValue = "随身翻译器 · 翻译记录"
            titlePTRValue.draw(at: CGPoint(x: 48, y: currentYPTRValue), withAttributes: titleAttributesPTRValue)
            currentYPTRValue += 40
            for groupPTRValue in groupsPTRValue {
                guard !groupPTRValue.recordsPTRValue.isEmpty else { continue }
                if currentYPTRValue > 740 {
                    beginPagePTRValue()
                }
                groupPTRValue.titlePTRValue.draw(
                    at: CGPoint(x: 48, y: currentYPTRValue),
                    withAttributes: headerAttributesPTRValue
                )
                currentYPTRValue += 28
                for recordPTRValue in groupPTRValue.recordsPTRValue {
                    let sourcePTRValue = NSAttributedString(
                        string: recordPTRValue.recordPTRSourceText,
                        attributes: sourceAttributesPTRValue
                    )
                    let targetPTRValue = NSAttributedString(
                        string: recordPTRValue.recordPTRTargetText,
                        attributes: targetAttributesPTRValue
                    )
                    let sourceRectPTRValue = sourcePTRValue.boundingRect(
                        with: CGSize(width: 499, height: 200),
                        options: [.usesLineFragmentOrigin, .usesFontLeading],
                        context: nil
                    )
                    let targetRectPTRValue = targetPTRValue.boundingRect(
                        with: CGSize(width: 499, height: 200),
                        options: [.usesLineFragmentOrigin, .usesFontLeading],
                        context: nil
                    )
                    let neededPTRHeight = sourceRectPTRValue.height + targetRectPTRValue.height + 32
                    if currentYPTRValue + neededPTRHeight > 790 {
                        beginPagePTRValue()
                    }
                    sourcePTRValue.draw(
                        with: CGRect(x: 48, y: currentYPTRValue, width: 499, height: sourceRectPTRValue.height),
                        options: [.usesLineFragmentOrigin, .usesFontLeading],
                        context: nil
                    )
                    currentYPTRValue += sourceRectPTRValue.height + 8
                    targetPTRValue.draw(
                        with: CGRect(x: 48, y: currentYPTRValue, width: 499, height: targetRectPTRValue.height),
                        options: [.usesLineFragmentOrigin, .usesFontLeading],
                        context: nil
                    )
                    currentYPTRValue += targetRectPTRValue.height + 22
                }
                currentYPTRValue += 12
            }
            let footerPTRValue = "由 随身翻译器 导出"
            footerPTRValue.draw(
                at: CGPoint(x: 48, y: 806),
                withAttributes: [
                    .font: UIFont.systemFont(ofSize: 10, weight: .regular),
                    .foregroundColor: UIColor.tertiaryLabel
                ]
            )
        }
        let filenamePTRValue = filePTRName.hasSuffix(".pdf") ? filePTRName : filePTRName + ".pdf"
        let urlPTRValue = FileManager.default.temporaryDirectory.appendingPathComponent(filenamePTRValue)
        do {
            try dataPTRValue.write(to: urlPTRValue, options: .atomic)
            return urlPTRValue
        } catch {
            return nil
        }
    }

    static func groupPTRRecords(_ recordsPTRValue: [RecordsPTRRecord]) -> [GroupPTRValue] {
        let groupedPTRValue = Dictionary(grouping: recordsPTRValue) { recordPTRValue in
            "\(LanguagePTRCatalog.displayPTRName(forPTRCode: recordPTRValue.recordPTRSourceLanguage)) → \(LanguagePTRCatalog.displayPTRName(forPTRCode: recordPTRValue.recordPTRTargetLanguage))"
        }
        return groupedPTRValue.keys.sorted().map { keyPTRValue in
            GroupPTRValue(titlePTRValue: keyPTRValue, recordsPTRValue: groupedPTRValue[keyPTRValue] ?? [])
        }
    }
}
