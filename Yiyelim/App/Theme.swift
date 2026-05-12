import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

enum BrandColor {
    static let primary    = Color(red: 0.98, green: 0.46, blue: 0.10)
    static let primaryDeep = Color(red: 0.92, green: 0.36, blue: 0.05)
    static let accentYellow = Color(red: 1.00, green: 0.78, blue: 0.20)
    static let accentRed   = Color(red: 0.93, green: 0.25, blue: 0.20)
    static let warmCream   = Color(red: 1.00, green: 0.96, blue: 0.92)
    static let darkBrown   = Color(red: 0.25, green: 0.15, blue: 0.10)

    #if canImport(UIKit)
    static let cardSurface = Color(uiColor: .systemBackground)
    static let groupedBackground = Color(uiColor: .systemGroupedBackground)
    #else
    static let cardSurface = Color.white
    static let groupedBackground = Color(red: 0.96, green: 0.96, blue: 0.96)
    #endif
}

extension LinearGradient {
    static let brandHero = LinearGradient(
        colors: [BrandColor.primary, BrandColor.primaryDeep],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let brandWarm = LinearGradient(
        colors: [BrandColor.accentYellow.opacity(0.35), BrandColor.primary.opacity(0.55)],
        startPoint: .top,
        endPoint: .bottom
    )

    static func categoryGradient(for color: Color) -> LinearGradient {
        LinearGradient(
            colors: [color.opacity(0.95), color.opacity(0.65)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

enum CurrencyFormatter {
    static func iqd(_ amount: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: "ar_IQ")
        formatter.groupingSeparator = ","
        let number = formatter.string(from: NSNumber(value: amount)) ?? "\(amount)"
        return "\(number) د.ع"
    }
}
