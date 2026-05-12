import SwiftUI

struct SectionHeader: View {
    let titleAr: String
    var subtitle: String? = nil
    var trailing: AnyView? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(titleAr)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(BrandColor.darkBrown)
                if let subtitle {
                    Text(subtitle)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            trailing
        }
    }
}
