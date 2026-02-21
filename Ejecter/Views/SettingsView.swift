import SwiftUI
import LaunchAtLogin

struct SettingsView: View {
    @Bindable var viewModel: EjecterViewModel

    var body: some View {
        Form {
            Section("Keyboard Shortcut") {
                Picker("Eject shortcut:", selection: $viewModel.selectedPreset) {
                    ForEach(ShortcutPreset.allCases) { preset in
                        Text(preset.displayName).tag(preset)
                    }
                }
                .pickerStyle(.menu)

                Text("Press this shortcut anywhere to eject your selected drives.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Startup") {
                LaunchAtLogin.Toggle("Launch Ejecter at login")
            }

            Section("Notifications") {
                Toggle("Show notification on eject", isOn: $viewModel.showNotifications)
            }
        }
        .formStyle(.grouped)
        .frame(width: 380, height: 240)
    }
}
