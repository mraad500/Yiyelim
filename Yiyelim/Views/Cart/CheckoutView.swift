import SwiftUI

struct CheckoutView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(CartStore.self) private var cart
    @Environment(OrderStore.self) private var orders

    let onPlaced: () -> Void

    @State private var orderType: OrderType = .delivery
    @State private var selectedBranch: Branch = BranchData.primary
    @State private var name: String = ""
    @State private var phone: String = ""
    @State private var address: String = ""
    @State private var isPlacing: Bool = false

    private var deliveryFee: Int { orderType == .delivery ? 2000 : 0 }
    private var total: Int { cart.subtotal + deliveryFee }
    private var canPlace: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        phone.trimmingCharacters(in: .whitespaces).count >= 10 &&
        (orderType == .pickup || !address.trimmingCharacters(in: .whitespaces).isEmpty)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    typePicker
                    branchPicker
                    customerInfo
                    if orderType == .delivery {
                        addressInfo
                    }
                    summaryCard
                    Color.clear.frame(height: 100)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
            }
            .background(BrandColor.groupedBackground)
            .navigationTitle("إتمام الطلب")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("إلغاء") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 0) {
                    Divider().opacity(0.5)
                    PrimaryButton(
                        title: isPlacing ? "جاري إرسال الطلب..." : "تأكيد الطلب \(CurrencyFormatter.iqd(total))",
                        icon: isPlacing ? nil : "checkmark.seal.fill",
                        isLoading: isPlacing
                    ) {
                        place()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 14)
                    .padding(.bottom, 22)
                    .background(.ultraThinMaterial)
                    .opacity(canPlace ? 1 : 0.6)
                    .allowsHitTesting(canPlace && !isPlacing)
                }
            }
        }
    }

    private var typePicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("نوع الطلب")
                .font(.headline).foregroundStyle(BrandColor.darkBrown)
            HStack(spacing: 10) {
                ForEach(OrderType.allCases) { type in
                    Button {
                        withAnimation(.snappy) { orderType = type }
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: type.icon)
                                .font(.title2)
                            Text(type.titleAr)
                                .font(.subheadline.weight(.semibold))
                        }
                        .frame(maxWidth: .infinity, minHeight: 86)
                        .foregroundStyle(orderType == type ? .white : BrandColor.darkBrown)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(orderType == type ? AnyShapeStyle(LinearGradient.brandHero) : AnyShapeStyle(BrandColor.cardSurface))
                                .shadow(color: orderType == type ? BrandColor.primary.opacity(0.3) : .black.opacity(0.04), radius: 10, y: 4)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 18)
                                .stroke(orderType == type ? Color.clear : Color.black.opacity(0.06), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var branchPicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("اختر الفرع")
                .font(.headline).foregroundStyle(BrandColor.darkBrown)
            VStack(spacing: 8) {
                ForEach(BranchData.all) { branch in
                    Button {
                        withAnimation(.snappy) { selectedBranch = branch }
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: selectedBranch.id == branch.id ? "largecircle.fill.circle" : "circle")
                                .font(.title3)
                                .foregroundStyle(BrandColor.primary)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(branch.nameAr)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(BrandColor.darkBrown)
                                Text(branch.addressAr)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "mappin.circle.fill")
                                .foregroundStyle(BrandColor.primary.opacity(0.6))
                        }
                        .padding(14)
                        .background(BrandColor.cardSurface, in: .rect(cornerRadius: 16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(selectedBranch.id == branch.id ? BrandColor.primary.opacity(0.7) : Color.black.opacity(0.06), lineWidth: 1.5)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var customerInfo: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("بيانات العميل")
                .font(.headline).foregroundStyle(BrandColor.darkBrown)
            VStack(spacing: 10) {
                InputField(icon: "person.fill", placeholder: "الاسم الكامل", text: $name)
                InputField(icon: "phone.fill", placeholder: "رقم الموبايل", text: $phone, keyboard: .phonePad)
            }
        }
    }

    private var addressInfo: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("عنوان التوصيل")
                .font(.headline).foregroundStyle(BrandColor.darkBrown)
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "mappin.and.ellipse")
                        .foregroundStyle(BrandColor.primary)
                        .padding(.top, 2)
                    TextField("المنطقة، الشارع، أقرب نقطة دالة", text: $address, axis: .vertical)
                        .lineLimit(2...4)
                }
                .padding(14)
                .background(BrandColor.cardSurface, in: .rect(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(.quaternary, lineWidth: 1))
            }
        }
    }

    private var summaryCard: some View {
        VStack(spacing: 10) {
            ForEach(cart.lines) { line in
                HStack {
                    Text("\(line.quantity)×")
                        .font(.caption.bold())
                        .foregroundStyle(BrandColor.primary)
                    Text(line.item.nameAr)
                        .font(.subheadline)
                        .foregroundStyle(BrandColor.darkBrown)
                        .lineLimit(1)
                    Spacer()
                    PriceTag(priceIQD: line.lineTotal, compact: true)
                }
            }
            Divider().opacity(0.4)
            HStack {
                Text("الإجمالي الفرعي").font(.subheadline).foregroundStyle(.secondary)
                Spacer()
                PriceTag(priceIQD: cart.subtotal, compact: true)
            }
            HStack {
                Text("رسوم التوصيل").font(.subheadline).foregroundStyle(.secondary)
                Spacer()
                if deliveryFee == 0 {
                    Text("مجاني").font(.caption.bold()).foregroundStyle(.green)
                } else {
                    PriceTag(priceIQD: deliveryFee, compact: true)
                }
            }
            Divider().opacity(0.4)
            HStack {
                Text("الإجمالي")
                    .font(.headline)
                    .foregroundStyle(BrandColor.darkBrown)
                Spacer()
                PriceTag(priceIQD: total)
            }
        }
        .padding(16)
        .background(BrandColor.cardSurface, in: .rect(cornerRadius: 18))
        .shadow(color: .black.opacity(0.04), radius: 10, y: 4)
    }

    private func place() {
        guard canPlace else { return }
        isPlacing = true
        Task {
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            _ = orders.place(
                items: cart.lines,
                type: orderType,
                branch: selectedBranch,
                address: orderType == .delivery ? address : selectedBranch.addressAr,
                customerName: name,
                customerPhone: phone
            )
            cart.clear()
            isPlacing = false
            onPlaced()
        }
    }
}

private struct InputField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(BrandColor.primary)
            TextField(placeholder, text: $text)
                .keyboardType(keyboard)
                .textInputAutocapitalization(.words)
        }
        .padding(14)
        .background(BrandColor.cardSurface, in: .rect(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(.quaternary, lineWidth: 1))
    }
}
