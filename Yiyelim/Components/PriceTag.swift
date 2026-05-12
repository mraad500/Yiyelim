import SwiftUI

struct PriceTag: View {
    let priceIQD: Int
    var compact: Bool = false

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 3) {
            Text("\(formatted)")
                .font(compact ? .subheadline.weight(.bold) : .title3.weight(.bold))
                .foregroundStyle(BrandColor.primaryDeep)
                .contentTransition(.numericText())
            Text("د.ع")
                .font(compact ? .caption2.weight(.semibold) : .caption.weight(.semibold))
                .foregroundStyle(BrandColor.primaryDeep.opacity(0.7))
        }
    }

    private var formatted: String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.locale = Locale(identifier: "ar_IQ")
        return f.string(from: NSNumber(value: priceIQD)) ?? "\(priceIQD)"
    }
}
