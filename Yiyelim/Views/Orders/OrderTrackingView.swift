import SwiftUI
import MapKit
import CoreLocation

struct OrderTrackingView: View {
    @Environment(OrderStore.self) private var orders
    @Environment(\.dismiss) private var dismiss
    let orderId: String

    @State private var cameraPosition: MapCameraPosition = .automatic
    @State private var driverProgress: Double = 0
    @State private var driverAnimationTask: Task<Void, Never>?

    private var order: Order? { orders.order(with: orderId) }

    var body: some View {
        Group {
            if let order {
                content(order)
            } else {
                ContentUnavailableView("لم يتم العثور على الطلب", systemImage: "exclamationmark.bubble")
            }
        }
        .background(BrandColor.groupedBackground)
        .navigationTitle("تتبع الطلب")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func content(_ order: Order) -> some View {
        ScrollView {
            VStack(spacing: 18) {
                mapSection(order)
                statusCard(order)
                timeline(order)
                summary(order)
                actions(order)
                Color.clear.frame(height: 30)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
        }
        .onAppear {
            updateCamera(order)
            startDriverAnimation(order)
        }
        .onChange(of: order.status) { _, _ in
            updateCamera(order)
            startDriverAnimation(order)
        }
        .onDisappear {
            driverAnimationTask?.cancel()
        }
    }

    private func mapSection(_ order: Order) -> some View {
        Map(position: $cameraPosition) {
            Annotation(order.branch.nameAr, coordinate: order.branch.coordinate) {
                BranchPin()
            }
            if order.type == .delivery {
                let dest = destinationCoordinate(order)
                Annotation("عنوان التوصيل", coordinate: dest) {
                    DestinationPin()
                }
                if order.status >= .onTheWay {
                    Annotation("السائق", coordinate: driverCoordinate(order, progress: driverProgress)) {
                        DriverPin()
                    }
                }
                MapPolyline(coordinates: [order.branch.coordinate, dest])
                    .stroke(BrandColor.primary.opacity(0.55), style: StrokeStyle(lineWidth: 4, lineCap: .round, dash: [8, 6]))
            }
        }
        .mapStyle(.standard(elevation: .realistic, pointsOfInterest: .excludingAll))
        .frame(height: 280)
        .clipShape(.rect(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 16, y: 8)
        .overlay(alignment: .topLeading) {
            HStack(spacing: 6) {
                Image(systemName: order.type.icon)
                Text(order.type.titleAr)
                    .font(.caption.weight(.semibold))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(.ultraThinMaterial, in: .capsule)
            .padding(12)
        }
    }

    private func statusCard(_ order: Order) -> some View {
        VStack(spacing: 14) {
            HStack {
                ZStack {
                    Circle()
                        .fill(LinearGradient.brandHero)
                        .frame(width: 56, height: 56)
                    Image(systemName: order.type == .pickup ? order.status.pickupIcon : order.status.icon)
                        .font(.title3.bold())
                        .foregroundStyle(.white)
                        .symbolEffect(.pulse, options: .repeating)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(order.type == .pickup ? order.status.pickupTitleAr : order.status.titleAr)
                        .font(.headline.bold())
                        .foregroundStyle(BrandColor.darkBrown)
                    Text("الطلب رقم #\(order.id)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }

            ProgressView(value: progressValue(order))
                .tint(BrandColor.primary)
                .scaleEffect(x: 1, y: 1.5, anchor: .center)

            HStack {
                Label("الوقت المتبقي", systemImage: "clock.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(remainingMinutes(order)) دقيقة تقريباً")
                    .font(.caption.bold())
                    .foregroundStyle(BrandColor.primary)
            }
        }
        .padding(18)
        .background(BrandColor.cardSurface, in: .rect(cornerRadius: 22))
        .shadow(color: .black.opacity(0.05), radius: 12, y: 5)
    }

    private func timeline(_ order: Order) -> some View {
        let stages: [OrderStatus] = order.type == .pickup
            ? [.received, .preparing, .grilling, .packing, .onTheWay]
            : [.received, .preparing, .grilling, .packing, .onTheWay, .delivered]

        return VStack(alignment: .leading, spacing: 0) {
            Text("مراحل التحضير")
                .font(.headline)
                .foregroundStyle(BrandColor.darkBrown)
                .padding(.bottom, 12)
            ForEach(Array(stages.enumerated()), id: \.element) { index, stage in
                TimelineRow(
                    title: order.type == .pickup ? stage.pickupTitleAr : stage.titleAr,
                    icon: order.type == .pickup ? stage.pickupIcon : stage.icon,
                    isCurrent: stage == order.status,
                    isCompleted: stage.rawValue <= order.status.rawValue,
                    isLast: index == stages.count - 1
                )
            }
        }
        .padding(18)
        .background(BrandColor.cardSurface, in: .rect(cornerRadius: 22))
        .shadow(color: .black.opacity(0.05), radius: 12, y: 5)
    }

    private func summary(_ order: Order) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("تفاصيل الطلب")
                .font(.headline).foregroundStyle(BrandColor.darkBrown)
            ForEach(order.items) { line in
                HStack {
                    Text("\(line.quantity)×")
                        .font(.caption.bold())
                        .foregroundStyle(BrandColor.primary)
                    Text(line.item.nameAr)
                        .font(.subheadline)
                        .lineLimit(1)
                    Spacer()
                    PriceTag(priceIQD: line.lineTotal, compact: true)
                }
            }
            Divider().opacity(0.4)
            HStack {
                Text("الإجمالي")
                    .font(.subheadline.bold())
                Spacer()
                PriceTag(priceIQD: order.total)
            }
        }
        .padding(16)
        .background(BrandColor.cardSurface, in: .rect(cornerRadius: 22))
        .shadow(color: .black.opacity(0.05), radius: 12, y: 5)
    }

    private func actions(_ order: Order) -> some View {
        VStack(spacing: 10) {
            if let phone = order.branch.phones.first {
                Link(destination: URL(string: "tel://\(phone)")!) {
                    HStack(spacing: 8) {
                        Image(systemName: "phone.fill")
                        Text("اتصل بالفرع \(order.branch.nameAr)")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .foregroundStyle(BrandColor.primary)
                    .overlay(Capsule().stroke(BrandColor.primary.opacity(0.4), lineWidth: 1.5))
                }
            }
            Button {
                openInMaps(order.branch.coordinate, name: order.branch.nameAr)
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "map.fill")
                    Text("افتح الفرع في الخرائط")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity, minHeight: 50)
                .foregroundStyle(BrandColor.darkBrown)
                .overlay(Capsule().stroke(.quaternary, lineWidth: 1.5))
            }
        }
    }

    private func progressValue(_ order: Order) -> Double {
        let total = order.type == .pickup ? 4.0 : 5.0
        return Double(order.status.rawValue) / total
    }

    private func remainingMinutes(_ order: Order) -> Int {
        let elapsed = max(0, Int(Date().timeIntervalSince(order.placedAt) / 60))
        return max(1, order.estimatedMinutes - elapsed)
    }

    private func updateCamera(_ order: Order) {
        if order.type == .delivery {
            let dest = destinationCoordinate(order)
            let center = CLLocationCoordinate2D(
                latitude: (order.branch.coordinate.latitude + dest.latitude) / 2,
                longitude: (order.branch.coordinate.longitude + dest.longitude) / 2
            )
            cameraPosition = .region(
                MKCoordinateRegion(center: center, span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05))
            )
        } else {
            cameraPosition = .region(
                MKCoordinateRegion(center: order.branch.coordinate, span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01))
            )
        }
    }

    private func destinationCoordinate(_ order: Order) -> CLLocationCoordinate2D {
        CLLocationCoordinate2D(
            latitude: order.branch.coordinate.latitude + 0.018,
            longitude: order.branch.coordinate.longitude + 0.022
        )
    }

    private func driverCoordinate(_ order: Order, progress: Double) -> CLLocationCoordinate2D {
        let from = order.branch.coordinate
        let to = destinationCoordinate(order)
        let p = min(max(progress, 0), 1)
        return CLLocationCoordinate2D(
            latitude: from.latitude + (to.latitude - from.latitude) * p,
            longitude: from.longitude + (to.longitude - from.longitude) * p
        )
    }

    private func startDriverAnimation(_ order: Order) {
        driverAnimationTask?.cancel()
        guard order.type == .delivery, order.status == .onTheWay else {
            driverProgress = order.status > .onTheWay ? 1 : 0
            return
        }
        driverProgress = 0
        driverAnimationTask = Task { @MainActor in
            while driverProgress < 1 && !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 500_000_000)
                if Task.isCancelled { return }
                withAnimation(.linear(duration: 0.5)) {
                    driverProgress = min(1, driverProgress + 0.025)
                }
            }
        }
    }

    private func openInMaps(_ coordinate: CLLocationCoordinate2D, name: String) {
        let location = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        let item = MKMapItem(location: location, address: nil)
        item.name = name
        item.openInMaps()
    }
}

private struct TimelineRow: View {
    let title: String
    let icon: String
    let isCurrent: Bool
    let isCompleted: Bool
    let isLast: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(isCompleted ? BrandColor.primary : Color.gray.opacity(0.18))
                        .frame(width: 38, height: 38)
                    if isCurrent {
                        Circle()
                            .stroke(BrandColor.primary, lineWidth: 2)
                            .frame(width: 50, height: 50)
                            .opacity(0.6)
                    }
                    Image(systemName: icon)
                        .font(.subheadline.bold())
                        .foregroundStyle(isCompleted ? .white : .gray)
                }
                if !isLast {
                    Rectangle()
                        .fill(isCompleted ? BrandColor.primary : Color.gray.opacity(0.2))
                        .frame(width: 2, height: 28)
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(isCurrent ? .bold : .medium))
                    .foregroundStyle(isCompleted ? BrandColor.darkBrown : .secondary)
                if isCurrent {
                    Text("جاري الآن")
                        .font(.caption2.bold())
                        .foregroundStyle(BrandColor.primary)
                }
            }
            .padding(.top, 8)
            Spacer()
        }
    }
}

private struct BranchPin: View {
    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Circle()
                    .fill(LinearGradient.brandHero)
                    .frame(width: 48, height: 48)
                    .shadow(color: BrandColor.primary.opacity(0.5), radius: 8, y: 3)
                Image(systemName: "fork.knife")
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
            }
            Triangle()
                .fill(BrandColor.primaryDeep)
                .frame(width: 14, height: 10)
                .offset(y: -2)
        }
    }
}

private struct DestinationPin: View {
    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Circle()
                    .fill(BrandColor.darkBrown)
                    .frame(width: 42, height: 42)
                    .shadow(color: .black.opacity(0.3), radius: 6, y: 3)
                Image(systemName: "house.fill")
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
            }
            Triangle()
                .fill(BrandColor.darkBrown)
                .frame(width: 12, height: 9)
                .offset(y: -2)
        }
    }
}

private struct DriverPin: View {
    @State private var pulse: Bool = false
    var body: some View {
        ZStack {
            Circle()
                .fill(BrandColor.accentRed.opacity(0.25))
                .frame(width: 60, height: 60)
                .scaleEffect(pulse ? 1.4 : 1)
                .opacity(pulse ? 0 : 1)
            Circle()
                .fill(BrandColor.accentRed)
                .frame(width: 38, height: 38)
                .shadow(color: .black.opacity(0.3), radius: 6, y: 3)
            Image(systemName: "scooter")
                .font(.caption.bold())
                .foregroundStyle(.white)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.4).repeatForever(autoreverses: false)) {
                pulse = true
            }
        }
    }
}

private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.closeSubpath()
        return p
    }
}
