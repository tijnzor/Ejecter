import SwiftUI

struct VolumeRowView: View {
    let volume: Volume
    let isSelected: Bool
    let onToggle: () -> Void
    let onEject: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Toggle(isOn: Binding(
                get: { isSelected },
                set: { _ in onToggle() }
            )) {
                EmptyView()
            }
            .toggleStyle(.checkbox)

            Image(nsImage: NSWorkspace.shared.icon(forFile: volume.mountPoint.path))
                .resizable()
                .frame(width: 20, height: 20)

            VStack(alignment: .leading, spacing: 1) {
                Text(volume.name)
                    .font(.system(.body, weight: .medium))
                    .lineLimit(1)
                Text("\(volume.formattedCapacity) \u{2022} \(volume.fileSystemType)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button(action: onEject) {
                Image(systemName: "eject")
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            .help("Eject \(volume.name)")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}
