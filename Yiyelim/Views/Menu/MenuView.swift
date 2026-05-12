import SwiftUI

struct MenuView: View {
    @State private var selectedCategory: MenuCategory = MenuData.availableCategories.first ?? .beefBurger
    @State private var search: String = ""
    @State private var presented: MenuItem?

    private var displayedItems: [MenuItem] {
        let inCategory = MenuData.items(in: selectedCategory)
        guard !search.isEmpty else { return inCategory }
        let lowered = search.lowercased()
        return MenuData.allItems.filter {
            $0.nameAr.lowercased().contains(lowered) ||
            $0.nameEn.lowercased().contains(lowered) ||
            $0.descriptionAr.lowercased().contains(lowered)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 16, pinnedViews: [.sectionHeaders]) {
                    Section {
                        ForEach(displayedItems) { item in
                            MenuItemCard(item: item) {
                                presented = item
                            }
                            .padding(.horizontal, 20)
                        }
                        Color.clear.frame(height: 80)
                    } header: {
                        categoryStrip
                    }
                }
                .padding(.top, 4)
            }
            .background(BrandColor.groupedBackground)
            .navigationTitle("المنيو")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $search, prompt: Text("ابحث عن وجبة..."))
        }
        .sheet(item: $presented) { item in
            MenuItemDetailView(item: item)
                .presentationDragIndicator(.visible)
        }
    }

    private var categoryStrip: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(MenuData.availableCategories) { category in
                        CategoryChip(category: category, selected: selectedCategory == category) {
                            withAnimation(.snappy) {
                                selectedCategory = category
                            }
                            withAnimation {
                                proxy.scrollTo(category.id, anchor: .center)
                            }
                        }
                        .id(category.id)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
            }
            .background(.ultraThinMaterial)
        }
    }
}

private struct CategoryChip: View {
    let category: MenuCategory
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: category.systemIcon)
                    .font(.subheadline.weight(.semibold))
                Text(category.titleAr)
                    .font(.subheadline.weight(.semibold))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .foregroundStyle(selected ? .white : BrandColor.darkBrown)
            .background(
                Capsule()
                    .fill(selected ? AnyShapeStyle(LinearGradient.brandHero) : AnyShapeStyle(BrandColor.cardSurface))
                    .shadow(color: selected ? BrandColor.primary.opacity(0.35) : .black.opacity(0.05), radius: 10, y: 4)
            )
            .overlay(
                Capsule().stroke(selected ? Color.clear : Color.black.opacity(0.08), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}
