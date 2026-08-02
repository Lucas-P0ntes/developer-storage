import SwiftUI

/// Banner shown when Full Disk Access has not been granted.
struct PermissionGateView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "lock.shield.fill")
                .font(.title2)
                .foregroundStyle(.orange)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text("Full Disk Access Recommended")
                    .font(.headline)
                Text("Without it, some folder sizes may be incomplete. Grant access in System Settings → Privacy & Security → Full Disk Access, then check again.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 10) {
                    Button("Open System Settings") {
                        PermissionService.openFullDiskAccessSettings()
                    }
                    Button("Check Again") {
                        model.recheckPermissions()
                    }
                    .buttonStyle(.borderless)
                }
                .padding(.top, 4)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.orange.opacity(0.1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(.orange.opacity(0.3), lineWidth: 0.5)
        )
    }
}
