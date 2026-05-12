import SwiftUI

struct MenuItemCard: View {
    let item: MenuItem
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .top, spacing: 14) {
                ItemThumbnail(category: item.category, imageName: item.imageName, badge: item.badge, size: 150)

                VStack(alignment: .leading, spacing: 8) {
                    Text(item.nameAr)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(BrandColor.darkBrown)
                        .lineLimit(1)
                    Text(item.descriptionAr)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                    HStack(spacing: 6) {
                        Image(systemName: "tag.fill")
                            .font(.caption2)
                            .foregroundStyle(BrandColor.primary.opacity(0.7))
                        Text("ابتداءً من")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        PriceTag(priceIQD: item.basePrice, compact: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 4)
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(BrandColor.cardSurface)
                    .shadow(color: .black.opacity(0.06), radius: 16, y: 8)
            )
        }
        .buttonStyle(.plain)
    }
}

struct CompactMenuCard: View {
    let item: MenuItem
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 10) {
                ItemThumbnail(category: item.category, imageName: item.imageName, badge: item.badge, size: 210)
                    .frame(maxWidth: .infinity)
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.nameAr)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(BrandColor.darkBrown)
                        .lineLimit(1)
                    PriceTag(priceIQD: item.basePrice, compact: true)
                }
                .padding(.horizontal, 6)
                .padding(.bottom, 4)
            }
            .padding(10)
            .frame(width: 230)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(BrandColor.cardSurface)
                    .shadow(color: .black.opacity(0.06), radius: 14, y: 6)
            )
        }
        .buttonStyle(.plain)
    }
}
