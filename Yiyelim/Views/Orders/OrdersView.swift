import SwiftUI

struct OrdersView: View {
    @Environment(OrderStore.self) private var orders
    @Binding var selectedTab: AppTab

    var body: some View {
        NavigationStack {
            Group {
                if orders.orders.isEmpty {
                    emptyState
                } else {
                    list
                }
            }
            .background(BrandColor.groupedBackground)
            .navigationTitle("طلباتي")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 18) {
            Spacer()
            ZStack {
                Circle()
                    .fill(BrandColor.warmCream)
                    .frame(width: 140, height: 140)
                Image(systemName: "bag")
                    .font(.system(size: 56, weight: .semibold))
                    .foregroundStyle(BrandColor.primary)
                    .symbolRenderingMode(.hierarchical)
            }
            Text("لا توجد طلبات بعد")
                .font(.title2.bold())
                .foregroundStyle(BrandColor.darkBrown)
            Text("ستظهر هنا طلباتك السابقة والقيد التحضير")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            PrimaryButton(title: "اطلب الآن", icon: "menucard.fill") {
                selectedTab = .menu
            }
            .padding(.horizontal, 60)
            .padding(.top, 8)
            Spacer()
        }
    }

    private var list: some View {
        ScrollView {
            VStack(spacing: 18) {
                if !orders.activeOrders.isEmpty {
                    section("قيد التحضير", orders.activeOrders, accent: true)
                }
                if !orders.pastOrders.isEmpty {
                    section("الطلبات السابقة", orders.pastOrders, accent: false)
                }
                Color.clear.frame(height: 24)
            }
            .padding(.top, 8)
        }
    }

    @ViewBuilder
    private func section(_ title: String, _ items: [Order], accent: Bool) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(titleAr: title)
                .padding(.horizontal, 20)
            VStack(spacing: 12) {
                ForEach(items) { order in
                    NavigationLink {
                        OrderTrackingView(orderId: order.id)
                    } label: {
                        OrderRow(order: order, accent: accent)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 20)
                }
            }
        }
    }
}

private struct OrderRow: View {
    let order: Order
    let accent: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("طلب #\(order.id)")
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)
                    Text(order.type == .pickup ? order.status.pickupTitleAr : order.status.titleAr)
                        .font(.headline.bold())
                        .foregroundStyle(BrandColor.darkBrown)
                }
                Spacer()
                ZStack {
                    Circle()
                        .fill(accent ? BrandColor.primary.opacity(0.12) : Color.gray.opacity(0.12))
                        .frame(width: 44, height: 44)
                    Image(systemName: order.type == .pickup ? order.status.pickupIcon : order.status.icon)
                        .foregroundStyle(accent ? BrandColor.primary : .secondary)
                        .font(.headline)
                }
            }

            HStack(spacing: 8) {
                Image(systemName: "mappin.circle.fill")
                    .foregroundStyle(BrandColor.primary.opacity(0.8))
                Text(order.branch.nameAr)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(order.items.count) عنصر")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("•")
                    .foregroundStyle(.secondary)
                PriceTag(priceIQD: order.total, compact: true)
            }

            if accent {
                ProgressView(value: progressValue)
                    .tint(BrandColor.primary)
            }
        }
        .padding(16)
        .background(BrandColor.cardSurface, in: .rect(cornerRadius: 20))
        .shadow(color: .black.opacity(0.04), radius: 10, y: 4)
    }

    private var progressValue: Double {
        let total = order.type == .pickup ? 4.0 : 5.0
        return Double(order.status.rawValue) / total
    }
}
