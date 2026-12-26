import SwiftUI

/// The old Accessibility entry may still appear enabled after a move or update.
struct StalePermissionRecoveryView: View {
    var maxWidth: CGFloat?

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "arrow.triangle.2.circlepath")
                .foregroundStyle(.orange)
            VStack(alignment: .leading, spacing: 4) {
                Text("Already switched on?").font(.callout.weight(.semibold))
                Text("macOS may still list the previous copy. Select Hold To Talk, click − to remove it, then drag in the current app and turn it on.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: maxWidth ?? .infinity, alignment: .leading)
        .padding(12)
        .background(.orange.opacity(0.09), in: RoundedRectangle(cornerRadius: 14))
    }
}
