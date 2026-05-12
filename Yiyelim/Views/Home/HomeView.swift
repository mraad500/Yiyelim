import SwiftUI

struct HomeView: View {
    @Environment(CartStore.self) private var cart
    @Binding var selectedTab: AppTab
    @State private var presentedItem: MenuItem?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    heroBanner
                    branchStrip
                    categoriesGrid
                    featuredSection
                    promoCard
                    Color.clear.frame(height: 24)
                }
                .padding(.top, 4)
            }
            .background(BrandColor.groupedBackground)
            .navigationTitle("Burger Yiyelim")
            .navigationBarTitleDisplayMode(.inline)
        }
        .sheet(item: $presentedItem) { item in
            MenuItemDetailView(item: item)
                .presentationDragIndicator(.visible)
        }
    }

    private var heroBanner: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient.brandHero
                .overlay(
                    GeometryReader { geo in
                        ForEach(0..<6) { index in
                            Circle()
                                .fill(.white.opacity(0.06))
                                .frame(width: 120 + CGFloat(index * 40))
                                .offset(x: geo.size.width - CGFloat(index * 30), y: -CGFloat(index * 20))
                        }
                    }
                )
                .clipShape(.rect(cornerRadius: 28, style: .continuous))

            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill")
                    Text("مشوي على اللهب")
                        .font(.caption.weight(.semibold))
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(.white.opacity(0.2), in: .capsule)
                .foregroundStyle(.white)

                Text("سلسلة برجر ييلم\nالأشهر في تركيا")
                    .font(.title.weight(.heavy))
                    .foregroundStyle(.white)
                    .lineSpacing(4)

                Text("الآن في بغداد • الأعظمية • زيونة • مول العراق")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white.opacity(0.9))

                Button {
                    selectedTab = .menu
                } label: {
                    HStack(spacing: 8) {
                        Text("اطلب الآن")
                            .fontWeight(.semibold)
                        Image(systemName: "arrow.left")
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 11)
                    .background(.white, in: .capsule)
                    .foregroundStyle(BrandColor.primaryDeep)
                }
                .buttonStyle(.plain)
                .padding(.top, 4)
            }
            .padding(20)
        }
        .frame(height: 240)
        .padding(.horizontal, 20)
    }

    private var branchStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(BranchData.all) { branch in
                    Button {
                        selectedTab = .branches
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "mappin.circle.fill")
                                .font(.title3)
                                .foregroundStyle(BrandColor.primary)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(branch.nameAr)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(BrandColor.darkBrown)
                                Text("مفتوح الآن")
                                    .font(.caption2)
                                    .foregroundStyle(.green)
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(BrandColor.cardSurface, in: .capsule)
                        .overlay(Capsule().stroke(.quaternary, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
        }
    }

    private var categoriesGrid: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(titleAr: "تصفح بالأقسام", subtitle: "اختر صنفك المفضل")
                .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(MenuData.availableCategories, id: \.self) { category in
                        Button {
                            selectedTab = .menu
                        } label: {
                            VStack(spacing: 10) {
                                ZStack {
                                    Circle()
                                        .fill(LinearGradient.categoryGradient(for: category.hue))
                                        .frame(width: 64, height: 64)
                                        .shadow(color: category.hue.opacity(0.35), radius: 10, y: 5)
                                    Image(systemName: category.systemIcon)
                                        .font(.title3.weight(.bold))
                                        .foregroundStyle(.white)
                                }
                                VStack(spacing: 2) {
                                    Text(category.titleAr)
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(BrandColor.darkBrown)
                                        .lineLimit(1)
                                    Text("\(MenuData.items(in: category).count) صنف")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .frame(width: 88)
                            .padding(.vertical, 14)
                            .padding(.horizontal, 6)
                            .background(BrandColor.cardSurface, in: .rect(cornerRadius: 20))
                            .shadow(color: .black.opacity(0.04), radius: 10, y: 4)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    private var featuredSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(titleAr: "الأكثر شهرة", subtitle: "وجباتنا الأعلى تقييماً")
                .padding(.horizontal, 20)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(MenuData.featured) { item in
                        CompactMenuCard(item: item) {
                            presentedItem = item
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    private var promoCard: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(BrandColor.accentYellow.opacity(0.4))
                    .frame(width: 64, height: 64)
                Image(systemName: "scooter")
                    .font(.title)
                    .foregroundStyle(BrandColor.primaryDeep)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("توصيل سريع")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(BrandColor.darkBrown)
                Text("استلم طلبك خلال ٣٥ دقيقة، أو استلمه من الفرع.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(BrandColor.warmCream)
        )
        .padding(.horizontal, 20)
    }
}
