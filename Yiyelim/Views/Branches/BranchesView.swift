import SwiftUI
import MapKit
import CoreLocation

struct BranchesView: View {
    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 33.32, longitude: 44.42),
            span: MKCoordinateSpan(latitudeDelta: 0.25, longitudeDelta: 0.25)
        )
    )
    @State private var selectedBranchId: String?

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Map(position: $cameraPosition, selection: $selectedBranchId) {
                    ForEach(BranchData.all) { branch in
                        Marker(branch.nameAr, systemImage: "fork.knife", coordinate: branch.coordinate)
                            .tint(BrandColor.primary)
                            .tag(branch.id)
                    }
                }
                .mapStyle(.standard(elevation: .realistic))
                .ignoresSafeArea(.container, edges: .bottom)

                branchSheet
            }
            .navigationTitle("الفروع")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var branchSheet: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(.tertiary)
                .frame(width: 40, height: 5)
                .padding(.top, 10)

            Text("فروعنا")
                .font(.title3.bold())
                .foregroundStyle(BrandColor.darkBrown)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.top, 12)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(BranchData.all) { branch in
                        BranchCard(branch: branch, selected: selectedBranchId == branch.id) {
                            withAnimation(.snappy) {
                                selectedBranchId = branch.id
                                cameraPosition = .region(
                                    MKCoordinateRegion(
                                        center: branch.coordinate,
                                        span: MKCoordinateSpan(latitudeDelta: 0.015, longitudeDelta: 0.015)
                                    )
                                )
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
            }
        }
        .background(.ultraThinMaterial)
        .clipShape(.rect(topLeadingRadius: 28, topTrailingRadius: 28, style: .continuous))
        .shadow(color: .black.opacity(0.1), radius: 18, y: -6)
    }
}

private struct BranchCard: View {
    let branch: Branch
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(LinearGradient.brandHero)
                            .frame(width: 40, height: 40)
                        Image(systemName: "fork.knife")
                            .font(.subheadline.bold())
                            .foregroundStyle(.white)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(branch.nameAr)
                            .font(.subheadline.bold())
                            .foregroundStyle(BrandColor.darkBrown)
                        Text(branch.addressAr)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 0)
                }

                HStack(spacing: 6) {
                    Image(systemName: "clock.fill")
                        .font(.caption2)
                        .foregroundStyle(.green)
                    Text(branch.openingHoursAr)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                HStack(spacing: 8) {
                    if let phone = branch.phones.first {
                        Link(destination: URL(string: "tel://\(phone)")!) {
                            HStack(spacing: 4) {
                                Image(systemName: "phone.fill")
                                Text("اتصل")
                                    .font(.caption.weight(.semibold))
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(BrandColor.primary, in: .capsule)
                            .foregroundStyle(.white)
                        }
                    }
                    Button {
                        let location = CLLocation(latitude: branch.coordinate.latitude, longitude: branch.coordinate.longitude)
                        let item = MKMapItem(location: location, address: nil)
                        item.name = branch.nameAr
                        item.openInMaps()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "location.fill")
                            Text("اتجاهات")
                                .font(.caption.weight(.semibold))
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(BrandColor.warmCream, in: .capsule)
                        .foregroundStyle(BrandColor.primaryDeep)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(14)
            .frame(width: 260, alignment: .leading)
            .background(BrandColor.cardSurface, in: .rect(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(selected ? BrandColor.primary : Color.black.opacity(0.06), lineWidth: selected ? 2 : 1)
            )
            .shadow(color: .black.opacity(0.05), radius: 10, y: 4)
        }
        .buttonStyle(.plain)
    }
}
