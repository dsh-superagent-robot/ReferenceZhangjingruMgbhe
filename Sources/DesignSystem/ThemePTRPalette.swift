// Architecture: PortsAndAdapters
// Layer: Presentation / DesignSystem

import SwiftUI

enum SemanticPTRColor: String, CaseIterable, Sendable {
    case actionPTR
    case actionBluePTR
    case actionGreenPTR
    case actionIndigoPTR
    case actionOrangePTR
    case actionPurplePTR
    case actionRedPTR
    case labelDisabledPTR
    case labelSecondaryPTR
    case backgroundPTR
    case backgroundQuaternaryPTR
    case backgroundSecondaryPTR
    case backgroundTertiaryPTR
    case bgStop1PTR
    case bgStop2PTR
    case primaryFillPTR
    case quaternaryFillPTR
    case secondaryFillPTR
    case segmentedSelectionPTR
    case tertiaryFillPTR
    case foregroundLabelPTR
    case labelPTR
    case labelQuaternaryPTR
    case labelTertiaryPTR
    case overlayPTR
    case separatorPTR
    case separatorNonOpaquePTR
    case statusErrorPTR
    case statusInfoPTR
    case statusSuccessPTR
    case statusWarningPTR
    case contextMenuBackgroundPTR
    case accentBrandPTR
    case actionBlue20PTR
    case backgroundPurePTR
    case backgroundSheetPTR
    case selectedTabLabelPTR
}

struct PTRColorValue: Sendable {
    let hexPTRValue: String
    let alphaPTRValue: Double

    func colorPTR(opacityPTRValue: Double? = nil) -> Color {
        Color(ptrHexPTRValue: hexPTRValue, alphaPTRValue: opacityPTRValue ?? alphaPTRValue)
    }
}

extension Color {
    init(ptrHexPTRValue: String, alphaPTRValue: Double = 1.0) {
        let cleanedPTRValue = ptrHexPTRValue
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
            .replacingOccurrences(of: "#", with: "")
        var valuePTRNumber: UInt64 = 0
        Scanner(string: cleanedPTRValue).scanHexInt64(&valuePTRNumber)
        let redPTRValue: Double
        let greenPTRValue: Double
        let bluePTRValue: Double
        let alphaPTRStored: Double
        if cleanedPTRValue.count == 8 {
            redPTRValue = Double((valuePTRNumber >> 24) & 0xFF) / 255.0
            greenPTRValue = Double((valuePTRNumber >> 16) & 0xFF) / 255.0
            bluePTRValue = Double((valuePTRNumber >> 8) & 0xFF) / 255.0
            alphaPTRStored = Double(valuePTRNumber & 0xFF) / 255.0
        } else {
            redPTRValue = Double((valuePTRNumber >> 16) & 0xFF) / 255.0
            greenPTRValue = Double((valuePTRNumber >> 8) & 0xFF) / 255.0
            bluePTRValue = Double(valuePTRNumber & 0xFF) / 255.0
            alphaPTRStored = 1.0
        }
        self.init(.sRGB, red: redPTRValue, green: greenPTRValue, blue: bluePTRValue, opacity: alphaPTRValue * alphaPTRStored)
    }
}

struct ThemePTRPalette: Sendable {
    static let defaultPTRIdentifier = "default"
    static let tangerinePTRIdentifier = "tangerine"

    let themePTRIdentifier: String
    let isPTRDark: Bool
    let isPTRNewOS: Bool
    private let colorsPTRDictionary: [SemanticPTRColor: PTRColorValue]

    init(themePTRIdentifier: String, appearancePTRDark: Bool) {
        self.themePTRIdentifier = themePTRIdentifier == ThemePTRPalette.tangerinePTRIdentifier
            ? ThemePTRPalette.tangerinePTRIdentifier
            : ThemePTRPalette.defaultPTRIdentifier
        self.isPTRDark = appearancePTRDark
        self.isPTRNewOS = ProcessInfo.processInfo.operatingSystemVersion.majorVersion >= 26
        self.colorsPTRDictionary = ThemePTRPalette.makePTRColors(
            themePTRIdentifier: self.themePTRIdentifier,
            isPTRDark: appearancePTRDark,
            isPTRNewOS: self.isPTRNewOS
        )
    }

    func valuePTR(_ slotPTRValue: SemanticPTRColor) -> PTRColorValue {
        colorsPTRDictionary[slotPTRValue] ?? PTRColorValue(hexPTRValue: "#FF00FF", alphaPTRValue: 1.0)
    }

    func colorPTR(_ slotPTRValue: SemanticPTRColor, opacityPTRValue: Double? = nil) -> Color {
        valuePTR(slotPTRValue).colorPTR(opacityPTRValue: opacityPTRValue)
    }

    var actionPTR: Color { colorPTR(.actionPTR) }
    var labelPTR: Color { colorPTR(.labelPTR) }
    var secondaryLabelPTR: Color { colorPTR(.labelSecondaryPTR) }
    var primaryTextPTR: Color { isPTRDark ? Color.white : Color(ptrHexPTRValue: "#3C3C43", alphaPTRValue: 0.95) }
    var backgroundPTR: Color { colorPTR(.backgroundPTR) }
    var pureBackgroundPTR: Color { colorPTR(.backgroundPurePTR) }
    var sheetBackgroundPTR: Color { colorPTR(.backgroundSheetPTR) }
    var separatorPTR: Color { colorPTR(.separatorPTR) }
    var successPTR: Color { colorPTR(.statusSuccessPTR) }
    var errorPTR: Color { colorPTR(.statusErrorPTR) }
    var warningPTR: Color { colorPTR(.statusWarningPTR) }
    var infoPTR: Color { colorPTR(.statusInfoPTR) }

    var backgroundGradientPTR: LinearGradient {
        LinearGradient(
            colors: [colorPTR(.bgStop1PTR), colorPTR(.bgStop2PTR)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    static func makePTRColors(
        themePTRIdentifier: String,
        isPTRDark: Bool,
        isPTRNewOS: Bool
    ) -> [SemanticPTRColor: PTRColorValue] {
        let isTangerinePTRValue = themePTRIdentifier == tangerinePTRIdentifier
        func entryPTRValue(_ lightOld: String, _ darkOld: String, _ lightNew: String, _ darkNew: String) -> PTRColorValue {
            if isPTRNewOS {
                return PTRColorValue(hexPTRValue: isPTRDark ? darkNew : lightNew, alphaPTRValue: 1.0)
            }
            return PTRColorValue(hexPTRValue: isPTRDark ? darkOld : lightOld, alphaPTRValue: 1.0)
        }
        func alphaEntryPTRValue(_ lightOld: String, _ lightAlphaOld: Double, _ darkOld: String, _ darkAlphaOld: Double,
                                _ lightNew: String, _ lightAlphaNew: Double, _ darkNew: String, _ darkAlphaNew: Double) -> PTRColorValue {
            if isPTRNewOS {
                return PTRColorValue(hexPTRValue: isPTRDark ? darkNew : lightNew, alphaPTRValue: isPTRDark ? darkAlphaNew : lightAlphaNew)
            }
            return PTRColorValue(hexPTRValue: isPTRDark ? darkOld : lightOld, alphaPTRValue: isPTRDark ? darkAlphaOld : lightAlphaOld)
        }

        let brandPTRValue = isTangerinePTRValue
            ? entryPTRValue("#FF8D28", "#FF9230", "#FF8D28", "#FF9230")
            : entryPTRValue("#0088FF", "#0091FF", "#007AFF", "#0A84FF")

        let colorsPTRValue: [SemanticPTRColor: PTRColorValue] = [
            .actionPTR: brandPTRValue,
            .actionBluePTR: entryPTRValue("#0088FF", "#0091FF", "#007AFF", "#0A84FF"),
            .actionGreenPTR: entryPTRValue("#34C759", "#30D158", "#34C759", "#30D158"),
            .actionIndigoPTR: isTangerinePTRValue
                ? entryPTRValue("#6155F5", "#6B5DFF", "#5856D6", "#5E5CE6")
                : entryPTRValue("#6155F5", "#6B5DFF", "#6155F5", "#6B5DFF"),
            .actionOrangePTR: entryPTRValue("#FF8D28", "#FF9230", "#FF9500", "#FF9F0A"),
            .actionPurplePTR: entryPTRValue("#CB30E0", "#DB34F2", "#AF52DE", "#BF5AF2"),
            .actionRedPTR: entryPTRValue("#FF383C", "#FF4245", "#FF3B30", "#FF453A"),
            .labelDisabledPTR: brandPTRValue,
            .labelSecondaryPTR: alphaEntryPTRValue("#3C3C43", 0.60, "#EBEBF5", 0.62, "#3C3C43", 0.60, "#EBEBF5", 0.62),
            .backgroundPTR: entryPTRValue("#F2F2F7", isPTRNewOS ? "#0A84FF" : "#0091FF", "#F2F2F7", "#0A84FF"),
            .backgroundQuaternaryPTR: alphaEntryPTRValue("#FFFFFF", 1.0, "#FFFFFF", 0.18, "#FFFFFF", 1.0, "#FFFFFF", 0.18),
            .backgroundSecondaryPTR: alphaEntryPTRValue("#FFFFFF", 1.0, "#FFFFFF", 0.08, "#FFFFFF", 1.0, "#FFFFFF", 0.08),
            .backgroundTertiaryPTR: alphaEntryPTRValue("#F2F2F7", 1.0, "#FFFFFF", 0.12, "#F2F2F7", 1.0, "#FFFFFF", 0.12),
            .bgStop1PTR: isTangerinePTRValue
                ? entryPTRValue("#FAF0E8", "#341F0D", "#FAF0E8", "#341F0D")
                : entryPTRValue("#FBFAFA", "#0D2034", "#FBFAFA", "#0D2034"),
            .bgStop2PTR: isTangerinePTRValue
                ? entryPTRValue("#FAF7F5", "#120802", "#FAF7F5", "#120802")
                : entryPTRValue("#EFEFEF", "#0D2034", "#EFEFEF", "#0D2034"),
            .primaryFillPTR: alphaEntryPTRValue("#787878", 1.0, "#FFFFFF", 0.28, "#787880", 1.0, "#FFFFFF", 0.28),
            .quaternaryFillPTR: alphaEntryPTRValue("#787878", 0.08, "#FFFFFF", 0.06, "#787878", 0.08, "#FFFFFF", 0.06),
            .secondaryFillPTR: alphaEntryPTRValue("#787878", 0.16, "#FFFFFF", 0.06, "#787880", 0.08, "#FFFFFF", 0.06),
            .segmentedSelectionPTR: entryPTRValue("#E5E5EA", "#6C6C71", "#E5E5EA", "#6C6C71"),
            .tertiaryFillPTR: alphaEntryPTRValue("#767680", 0.12, "#FFFFFF", 1.0, "#787880", 0.12, "#FFFFFF", 1.0),
            .foregroundLabelPTR: PTRColorValue(hexPTRValue: "#FFFFFF", alphaPTRValue: 1.0),
            .labelPTR: PTRColorValue(hexPTRValue: "#FFFFFF", alphaPTRValue: 1.0),
            .labelQuaternaryPTR: alphaEntryPTRValue("#3C3C43", 0.30, "#EBEBF5", 0.32, "#3C3C43", 0.30, "#EBEBF5", 0.32),
            .labelTertiaryPTR: alphaEntryPTRValue("#3C3C43", 0.42, "#EBEBF5", 0.44, "#3C3C43", 0.42, "#EBEBF5", 0.44),
            .overlayPTR: alphaEntryPTRValue("#29293A", 0.23, "#121212", 0.56, "#FFFFFF", 0.18, "#EBEBF5", 0.06),
            .separatorPTR: alphaEntryPTRValue("#C6C6C8", 1.0, "#FFFFFF", 0.56, "#C6C6C8", 1.0, "#FFFFFF", 0.06),
            .separatorNonOpaquePTR: alphaEntryPTRValue("#FFFFFF", 1.0, "#FFFFFF", 0.17, "#545456", 0.3, "#545456", 0.06),
            .statusErrorPTR: entryPTRValue("#FF383C", "#FF4245", "#FF3B30", "#FF453A"),
            .statusInfoPTR: entryPTRValue("#0088FF", "#0091FF", "#007AFF", "#0A84FF"),
            .statusSuccessPTR: entryPTRValue("#34C759", "#30D158", "#34C759", "#30D158"),
            .statusWarningPTR: entryPTRValue("#FFCC00", "#FFD600", "#FFCC00", "#FFD60A"),
            .contextMenuBackgroundPTR: alphaEntryPTRValue("#F3F3F3", 0.9, "#F3F3F3", 0.9, "#505050", 0.9, "#505050", 0.9),
            .accentBrandPTR: brandPTRValue,
            .actionBlue20PTR: alphaEntryPTRValue("#0088FF", 0.2, "#0091FF", 0.2, "#007AFF", 0.2, "#0A84FF", 0.2),
            .backgroundPurePTR: entryPTRValue("#FFFFFF", "#1C1C1E", "#FFFFFF", "#1C1C1E"),
            .backgroundSheetPTR: entryPTRValue("#F2F2F7", "#1C1C1E", "#F2F2F7", "#1C1C1E"),
            .selectedTabLabelPTR: isTangerinePTRValue
                ? entryPTRValue("#FF8D28", "#FF9230", "#FF8D28", "#FF9230")
                : entryPTRValue("#0088FF", "#0088FF", "#0088FF", "#FFFFFF")
        ]

        return colorsPTRValue
    }
}
