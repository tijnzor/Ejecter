import SwiftUI

struct MenuBarView: View {
    @Bindable var viewModel: EjecterViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Volume list
            if viewModel.volumeMonitor.mountedVolumes.isEmpty {
                Text("No external drives connected")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 20)
            } else {
                ForEach(viewModel.volumeMonitor.mountedVolumes) { volume in
                    VolumeRowView(
                        volume: volume,
                        isSelected: viewModel.isSelected(volume),
                        onToggle: { viewModel.toggleSelection(for: volume) },
                        onEject: { viewModel.ejectSingle(volume) }
                    )
                }
            }

            Divider()
                .padding(.vertical, 4)

            // Eject Selected button
            Button(action: { viewModel.performEjectSelected() }) {
                HStack {
                    Image(systemName: "eject.fill")
                    Text("Eject Selected")
                    Spacer()
                    Text(viewModel.selectedPreset.displayName)
                        .foregroundStyle(.secondary)
                        .font(.caption)
                }
            }
            .disabled(viewModel.selectedMountedVolumes.isEmpty || viewModel.isEjecting)
            .buttonStyle(.plain)
            .padding(.horizontal, 12)
            .padding(.vertical, 4)

            // Status banner
            if viewModel.showResultsBanner {
                Divider()
                    .padding(.vertical, 4)

                VStack(alignment: .leading, spacing: 2) {
                    ForEach(Array(viewModel.lastEjectionResults.enumerated()), id: \.offset) { _, result in
                        HStack(spacing: 4) {
                            switch result {
                            case .success(let name):
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.green)
                                Text(name)
                                    .font(.caption)
                            case .failure(_, let error):
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.red)
                                Text(error.errorDescription ?? "Error")
                                    .font(.caption)
                            }
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .transition(.opacity)
            }

            Divider()
                .padding(.vertical, 4)

            // Footer
            SettingsLink {
                Text("Settings...")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 12)
            .padding(.vertical, 4)

            Button {
                NSApplication.shared.terminate(nil)
            } label: {
                Text("Quit")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 12)
            .padding(.vertical, 4)
        }
        .frame(width: 280)
        .padding(.vertical, 8)
    }
}
