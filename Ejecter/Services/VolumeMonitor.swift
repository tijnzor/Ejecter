import Foundation
import AppKit
import Combine

@Observable
final class VolumeMonitor {
    private(set) var mountedVolumes: [Volume] = []
    private var cancellables = Set<AnyCancellable>()

    private static let resourceKeys: Set<URLResourceKey> = [
        .volumeUUIDStringKey,
        .volumeLocalizedNameKey,
        .volumeIsEjectableKey,
        .volumeIsRemovableKey,
        .volumeIsInternalKey,
        .volumeTotalCapacityKey,
        .volumeLocalizedFormatDescriptionKey,
    ]

    init() {
        refreshVolumes()
        startMonitoring()
    }

    func refreshVolumes() {
        guard let volumeURLs = FileManager.default.mountedVolumeURLs(
            includingResourceValuesForKeys: Array(Self.resourceKeys),
            options: [.skipHiddenVolumes]
        ) else {
            mountedVolumes = []
            return
        }

        mountedVolumes = volumeURLs.compactMap { url -> Volume? in
            guard let values = try? url.resourceValues(forKeys: Self.resourceKeys) else {
                return nil
            }

            let isInternal = values.volumeIsInternal ?? true
            let isEjectable = values.volumeIsEjectable ?? false
            let isRemovable = values.volumeIsRemovable ?? false

            // Include any non-internal volume (Thunderbolt SSDs report ejectable=false, removable=false)
            guard !isInternal else {
                return nil
            }

            let uuid = values.volumeUUIDString
            let name = values.volumeLocalizedName ?? url.lastPathComponent
            let capacity = Int64(values.volumeTotalCapacity ?? 0)
            let fsType = values.volumeLocalizedFormatDescription ?? "Unknown"

            let id = Volume.stableID(uuid: uuid, name: name, capacity: capacity, fsType: fsType)

            return Volume(
                id: id,
                name: name,
                mountPoint: url,
                totalCapacity: capacity,
                isEjectable: isEjectable,
                isRemovable: isRemovable,
                fileSystemType: fsType
            )
        }
    }

    private func startMonitoring() {
        let nc = NSWorkspace.shared.notificationCenter

        nc.publisher(for: NSWorkspace.didMountNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.refreshVolumes() }
            .store(in: &cancellables)

        nc.publisher(for: NSWorkspace.didUnmountNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.refreshVolumes() }
            .store(in: &cancellables)

        nc.publisher(for: NSWorkspace.didRenameVolumeNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.refreshVolumes() }
            .store(in: &cancellables)
    }
}
