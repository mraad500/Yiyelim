import SwiftUI

struct CartView: View {
    @Environment(CartStore.self) private var cart
    @Binding var selectedTab: AppTab
    @State private var presentCheckout: Bool = false

    var body: some View {
        NavigationStack {
            Group {
                if cart.isEmpty {
                    emptyState
                } else {
                    list
                }
            }
            .background(BrandColor.groupedBackground)
            .navigationTitle("سلة المشتريات")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(isPresented: $presentCheckout) {
            CheckoutView(onPlaced: {
                presentCheckout = false
                selectedTab = .orders
            })
        }
    }

    private var emptyState: some View {
        VStack(spacing: 18) {
            Spacer()
            ZStack {
                Circle()
                    .fill(BrandColor.warmCream)
                    .frame(width: 140, height: 140)
                Image(systemName: "cart")
                    .font(.system(size: 56, weight: .semibold))
                    .foregroundStyle(BrandColor.primary)
                    .symbolRenderingMode(.hierarchical)
            }
            Text("سلتك فارغة")
                .font(.title2.bold())
                .foregroundStyle(BrandColor.darkBrown)
            Text("ابدأ بإضافة الوجبات من المنيو")
                .font(.callout)
                .foregroundStyle(.secondary)
            PrimaryButton(title: "تصفح المنيو", icon: "menucard.fill") {
                selectedTab = .menu
            }
            .padding(.horizontal, 60)
            .padding(.top, 8)
            Spacer()
        }
    }

    private var list: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(cart.lines) { line in
                    CartLineRow(line: line)
                        .padding(.horizontal, 20)
                }
                summary
                    .padding(.horizontal, 20)
                    .padding(.top, 14)
                Color.clear.frame(height: 100)
            }
            .padding(.top, 4)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 0) {
                Divider().opacity(0.5)
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("الإجمالي الفرعي")
                            .font(.caption).foregroundStyle(.secondary)
                        PriceTag(priceIQD: cart.subtotal)
                    }
                    Spacer()
                    PrimaryButton(title: "متابعة الطلب", icon: "arrow.left") {
                        presentCheckout = true
                    }
                    .frame(maxWidth: 220)
                }
                .padding(.horizontal, 20)
                .padding(.top, 14)
                .padding(.bottom, 22)
                .background(.ultraThinMaterial)
            }
        }
    }

    private var summary: some View {
        VStack(spacing: 10) {
            HStack {
                Text("عدد الوجبات")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(cart.itemCount)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(BrandColor.darkBrown)
            }
            Divider().opacity(0.4)
            HStack {
                Text("المجموع")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                PriceTag(priceIQD: cart.subtotal, compact: true)
            }
        }
        .padding(16)
        .background(BrandColor.cardSurface, in: .rect(cornerRadius: 18))
        .shadow(color: .black.opacity(0.04), radius: 10, y: 4)
    }
}

private struct CartLineRow: View {
    @Environment(CartStore.self) private var cart
    let line: CartItem

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ItemThumbnail(category: line.item.category, imageName: line.item.imageName, size: 100, cornerRadius: 18)

            VStack(alignment: .leading, spacing: 6) {
                Text(line.item.nameAr)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(BrandColor.darkBrown)
                HStack(spacing: 6) {
                    Image(systemName: line.variant.size.icon)
                        .font(.caption2)
                    Text(line.variant.size.labelAr)
                        .font(.caption)
                }
                .foregroundStyle(.secondary)
                if !line.note.isEmpty {
                    Text("ملاحظة: \(line.note)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                PriceTag(priceIQD: line.lineTotal, compact: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(spacing: 8) {
                Button { cart.increment(line) } label: {
                    Image(systemName: "plus")
                        .font(.caption.bold())
                        .frame(width: 30, height: 30)
                        .foregroundStyle(.white)
                        .background(BrandColor.primary, in: .circle)
                }
                .buttonStyle(.plain)
                Text("\(line.quantity)")
                    .font(.subheadline.bold())
                    .foregroundStyle(BrandColor.darkBrown)
                    .contentTransition(.numericText())
                Button { cart.decrement(line) } label: {
                    Image(systemName: line.quantity > 1 ? "minus" : "trash")
                        .font(.caption.bold())
                        .frame(width: 30, height: 30)
                        .foregroundStyle(BrandColor.primary)
                        .background(BrandColor.primary.opacity(0.12), in: .circle)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(12)
        .background(BrandColor.cardSurface, in: .rect(cornerRadius: 18))
        .shadow(color: .black.opacity(0.04), radius: 10, y: 4)
    }
}
