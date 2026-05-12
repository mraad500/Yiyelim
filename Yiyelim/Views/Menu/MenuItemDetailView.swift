import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct MenuItemDetailView: View {
    let item: MenuItem
    @Environment(\.dismiss) private var dismiss
    @Environment(CartStore.self) private var cart

    @State private var selectedVariant: MenuItem.Variant
    @State private var quantity: Int = 1
    @State private var note: String = ""
    @State private var addedConfirmation: Bool = false

    init(item: MenuItem) {
        self.item = item
        _selectedVariant = State(initialValue: item.variants.first!)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                hero
                content
            }
        }
        .background(BrandColor.groupedBackground)
        .ignoresSafeArea(edges: .top)
        .overlay(alignment: .bottom) {
            footer
        }
        .overlay(alignment: .topTrailing) {
            closeButton
        }
        .overlay {
            if addedConfirmation {
                AddedToast()
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }

    private var hero: some View {
        ZStack(alignment: .bottom) {
            LinearGradient.categoryGradient(for: item.category.hue)
                .frame(height: 460)
                .overlay(alignment: .topTrailing) {
                    Circle()
                        .fill(.white.opacity(0.08))
                        .frame(width: 320, height: 320)
                        .offset(x: 90, y: -100)
                }
                .overlay(alignment: .bottomLeading) {
                    Circle()
                        .fill(.white.opacity(0.06))
                        .frame(width: 240, height: 240)
                        .offset(x: -70, y: 70)
                }
                .overlay(alignment: .center) {
                    if let imageName = item.imageName, UIImage(named: imageName) != nil {
                        Image(imageName)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 400)
                            .padding(.horizontal, 16)
                            .shadow(color: .black.opacity(0.32), radius: 36, y: 18)
                    } else {
                        ZStack {
                            Circle().fill(.white.opacity(0.12)).frame(width: 300, height: 300)
                            Circle().fill(.white.opacity(0.18)).frame(width: 210, height: 210)
                            Image(systemName: item.category.systemIcon)
                                .font(.system(size: 130, weight: .semibold))
                                .foregroundStyle(.white)
                                .symbolRenderingMode(.hierarchical)
                                .shadow(color: .black.opacity(0.15), radius: 20, y: 8)
                        }
                    }
                }

            HStack(spacing: 8) {
                if let badge = item.badge {
                    BadgeChip(badge: badge)
                }
                Text(item.category.titleAr)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(.ultraThinMaterial, in: .capsule)
                    .foregroundStyle(.white)
            }
            .padding(.bottom, 16)
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 22) {
            VStack(alignment: .leading, spacing: 8) {
                Text(item.nameAr)
                    .font(.title.weight(.bold))
                    .foregroundStyle(BrandColor.darkBrown)
                Text(item.nameEn)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                Text(item.descriptionAr)
                    .font(.callout)
                    .foregroundStyle(BrandColor.darkBrown.opacity(0.85))
                    .padding(.top, 4)
            }

            if item.variants.count > 1 {
                VStack(alignment: .leading, spacing: 12) {
                    Text("اختر الحجم")
                        .font(.headline)
                        .foregroundStyle(BrandColor.darkBrown)
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        ForEach(item.variants) { variant in
                            VariantPicker(variant: variant, selected: selectedVariant == variant) {
                                withAnimation(.snappy) {
                                    selectedVariant = variant
                                }
                            }
                        }
                    }
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("الكمية")
                    .font(.headline)
                    .foregroundStyle(BrandColor.darkBrown)
                QuantityStepper(quantity: $quantity)
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("ملاحظة (اختياري)")
                    .font(.headline)
                    .foregroundStyle(BrandColor.darkBrown)
                TextField("مثلاً: بدون مخلل", text: $note, axis: .vertical)
                    .textFieldStyle(.plain)
                    .padding(14)
                    .frame(minHeight: 60, alignment: .top)
                    .background(BrandColor.cardSurface, in: .rect(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(.quaternary, lineWidth: 1)
                    )
            }

            Color.clear.frame(height: 110)
        }
        .padding(.horizontal, 20)
        .padding(.top, 24)
    }

    private var footer: some View {
        VStack(spacing: 0) {
            Divider().opacity(0.5)
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("الإجمالي")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    PriceTag(priceIQD: selectedVariant.priceIQD * quantity)
                }
                Spacer()
                PrimaryButton(title: "أضف للسلة", icon: "cart.badge.plus") {
                    cart.add(item, variant: selectedVariant, quantity: quantity, note: note)
                    withAnimation(.snappy) { addedConfirmation = true }
                    Task {
                        try? await Task.sleep(nanoseconds: 1_400_000_000)
                        withAnimation(.snappy) { addedConfirmation = false }
                        dismiss()
                    }
                }
                .frame(maxWidth: 220)
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)
            .padding(.bottom, 22)
            .background(.ultraThinMaterial)
        }
    }

    private var closeButton: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "xmark")
                .font(.headline.bold())
                .foregroundStyle(BrandColor.darkBrown)
                .frame(width: 38, height: 38)
                .background(.ultraThinMaterial, in: .circle)
        }
        .padding(.top, 60)
        .padding(.trailing, 20)
    }
}

private struct VariantPicker: View {
    let variant: MenuItem.Variant
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: variant.size.icon)
                    .font(.title3)
                    .foregroundStyle(selected ? .white : BrandColor.primary)
                VStack(alignment: .leading, spacing: 2) {
                    Text(variant.size.labelAr)
                        .font(.subheadline.weight(.semibold))
                    PriceTag(priceIQD: variant.priceIQD, compact: true)
                        .environment(\.colorScheme, selected ? .dark : .light)
                }
                Spacer()
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(selected ? AnyShapeStyle(LinearGradient.brandHero) : AnyShapeStyle(BrandColor.cardSurface))
                    .shadow(color: selected ? BrandColor.primary.opacity(0.3) : .black.opacity(0.05), radius: 8, y: 4)
            )
            .foregroundStyle(selected ? .white : BrandColor.darkBrown)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(selected ? Color.clear : Color.black.opacity(0.06), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

struct QuantityStepper: View {
    @Binding var quantity: Int
    var minimum: Int = 1
    var maximum: Int = 20

    var body: some View {
        HStack(spacing: 0) {
            Button { if quantity > minimum { quantity -= 1 } } label: {
                Image(systemName: "minus")
                    .font(.headline.bold())
                    .frame(width: 44, height: 44)
                    .foregroundStyle(BrandColor.primary)
            }
            Text("\(quantity)")
                .font(.title3.bold())
                .frame(minWidth: 50)
                .foregroundStyle(BrandColor.darkBrown)
                .contentTransition(.numericText())
            Button { if quantity < maximum { quantity += 1 } } label: {
                Image(systemName: "plus")
                    .font(.headline.bold())
                    .frame(width: 44, height: 44)
                    .foregroundStyle(BrandColor.primary)
            }
        }
        .padding(.horizontal, 6)
        .background(
            Capsule()
                .fill(BrandColor.cardSurface)
                .shadow(color: .black.opacity(0.05), radius: 8, y: 3)
        )
        .overlay(
            Capsule().stroke(.quaternary, lineWidth: 1)
        )
    }
}

private struct AddedToast: View {
    var body: some View {
        VStack {
            HStack(spacing: 10) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title3)
                Text("تمت الإضافة إلى السلة")
                    .font(.subheadline.bold())
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background(.green.gradient, in: .capsule)
            .foregroundStyle(.white)
            .shadow(color: .green.opacity(0.3), radius: 14, y: 6)
            Spacer()
        }
        .padding(.top, 70)
    }
}
