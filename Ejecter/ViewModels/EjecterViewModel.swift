import SwiftUI
import KeyboardShortcuts
import UserNotifications

@Observable
final class EjecterViewModel {
    let volumeMonitor = VolumeMonitor()
    let ejectionService = EjectionService()

    var isEjecting = false
    var lastEjectionResults: [EjectionResult] = []
    var showResultsBanner = false

    var showNotifications: Bool {
        didSet { UserDefaults.standard.set(showNotifications, forKey: "showNotifications") }
    }

    var selectedPreset: ShortcutPreset {
        didSet {
            UserDefaults.standard.set(selectedPreset.rawValue, forKey: "selectedShortcutPreset")
            KeyboardShortcuts.setShortcut(selectedPreset.shortcut, for: .ejectSelected)
        }
    }

    var selectedVolumeIDs: Set<String> {
        didSet {
            let data = try? JSONEncoder().encode(selectedVolumeIDs)
            UserDefaults.standard.set(data, forKey: "selectedVolumeIDs")
        }
    }

    /// Currently mounted volumes that the user has selected
    var selectedMountedVolumes: [Volume] {
        volumeMonitor.mountedVolumes.filter { selectedVolumeIDs.contains($0.id) }
    }

    init() {
        // Restore persisted state
        let presetRaw = UserDefaults.standard.string(forKey: "selectedShortcutPreset") ?? ShortcutPreset.cmdShiftE.rawValue
        self.selectedPreset = ShortcutPreset(rawValue: presetRaw) ?? .cmdShiftE
        self.showNotifications = UserDefaults.standard.object(forKey: "showNotifications") as? Bool ?? true

        if let data = UserDefaults.standard.data(forKey: "selectedVolumeIDs"),
           let ids = try? JSONDecoder().decode(Set<String>.self, from: data) {
            self.selectedVolumeIDs = ids
        } else {
            self.selectedVolumeIDs = []
        }

        // Apply the stored shortcut
        KeyboardShortcuts.setShortcut(selectedPreset.shortcut, for: .ejectSelected)

        // Register the global shortcut handler
        KeyboardShortcuts.onKeyUp(for: .ejectSelected) { [weak self] in
            self?.performEjectSelected()
        }

        // Request notification permission
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    func toggleSelection(for volume: Volume) {
        if selectedVolumeIDs.contains(volume.id) {
            selectedVolumeIDs.remove(volume.id)
        } else {
            selectedVolumeIDs.insert(volume.id)
        }
    }

    func isSelected(_ volume: Volume) -> Bool {
        selectedVolumeIDs.contains(volume.id)
    }

    func performEjectSelected() {
        let toEject = selectedMountedVolumes
        guard !toEject.isEmpty else { return }

        isEjecting = true
        lastEjectionResults = ejectionService.ejectAll(volumes: toEject)
        isEjecting = false

        showResultsBanner = true
        postNotifications(for: lastEjectionResults)

        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
            self?.showResultsBanner = false
        }
    }

    func ejectSingle(_ volume: Volume) {
        isEjecting = true
        let result = ejectionService.eject(volume: volume)
        lastEjectionResults = [result]
        isEjecting = false

        showResultsBanner = true
        postNotifications(for: [result])

        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
            self?.showResultsBanner = false
        }
    }

    private func postNotifications(for results: [EjectionResult]) {
        guard showNotifications else { return }

        let center = UNUserNotificationCenter.current()

        let successes = results.compactMap { result -> String? in
            if case .success(let name) = result { return name }
            return nil
        }
        let failures = results.compactMap { result -> (String, EjectionError)? in
            if case .failure(let name, let error) = result { return (name, error) }
            return nil
        }

        if !successes.isEmpty {
            let content = UNMutableNotificationContent()
            content.title = successes.count == 1 ? "Drive Ejected" : "Drives Ejected"
            content.body = successes.joined(separator: ", ")
            content.sound = .default
            let request = UNNotificationRequest(
                identifier: UUID().uuidString,
                content: content,
                trigger: nil
            )
            center.add(request)
        }

        for (_, error) in failures {
            let content = UNMutableNotificationContent()
            content.title = "Eject Failed"
            content.body = error.errorDescription ?? "Unknown error"
            content.sound = .defaultCritical
            let request = UNNotificationRequest(
                identifier: UUID().uuidString,
                content: content,
                trigger: nil
            )
            center.add(request)
        }
    }
}
