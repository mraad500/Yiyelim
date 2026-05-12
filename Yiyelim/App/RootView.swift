import SwiftUI

enum AppTab: Hashable {
    case home, menu, cart, orders, branches
}

struct RootView: View {
    @State private var selectedTab: AppTab = .home
    @State private var cart = CartStore()
    @State private var orders = OrderStore()

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("الرئيسية", systemImage: "house.fill", value: AppTab.home) {
                HomeView(selectedTab: $selectedTab)
            }
            Tab("المنيو", systemImage: "menucard.fill", value: AppTab.menu) {
                MenuView()
            }
            Tab("السلة", systemImage: "cart.fill", value: AppTab.cart) {
                CartView(selectedTab: $selectedTab)
            }
            .badge(cart.itemCount)
            Tab("طلباتي", systemImage: "bag.fill", value: AppTab.orders) {
                OrdersView(selectedTab: $selectedTab)
            }
            Tab("الفروع", systemImage: "mappin.and.ellipse", value: AppTab.branches) {
                BranchesView()
            }
        }
        .tint(BrandColor.primary)
        .environment(cart)
        .environment(orders)
        .environment(\.layoutDirection, .rightToLeft)
    }
}

#Preview {
    RootView()
}
