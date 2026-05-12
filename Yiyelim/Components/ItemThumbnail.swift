import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct ItemThumbnail: View {
    let category: MenuCategory
    var imageName: String? = nil
    var badge: ItemBadge? = nil
    var size: CGFloat = 100
    var cornerRadius: CGFloat = 22

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(LinearGradient(
                    colors: [Color.white, BrandColor.warmCream.opacity(0.6)],
                    startPoint: .top,
                    endPoint: .bottom
                ))

            if let imageName, UIImage(named: imageName) != nil {
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .padding(size * 0.04)
                    .shadow(color: .black.opacity(0.18), radius: size * 0.08, y: size * 0.04)
            } else {
                ZStack {
                    Circle()
                        .fill(LinearGradient.categoryGradient(for: category.hue))
                        .frame(width: size * 0.7, height: size * 0.7)
                    Image(systemName: category.systemIcon)
                        .font(.system(size: size * 0.32, weight: .semibold))
                        .foregroundStyle(.white)
                        .symbolRenderingMode(.hierarchical)
                }
            }

            if let badge {
                VStack {
                    HStack {
                        BadgeChip(badge: badge)
                            .padding(8)
                        Spacer()
                    }
                    Spacer()
                }
            }
        }
        .frame(width: size, height: size)
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(Color.black.opacity(0.04), lineWidth: 1)
        )
    }
}

struct BadgeChip: View {
    let badge: ItemBadge

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: badge.icon)
                .font(.caption2.bold())
            Text(badge.labelAr)
                .font(.caption2.bold())
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(badge.tint, in: .capsule)
        .foregroundStyle(.white)
        .shadow(color: .black.opacity(0.15), radius: 4, y: 2)
    }
}
