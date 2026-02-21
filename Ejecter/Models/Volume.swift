import Foundation

struct Volume: Identifiable, Hashable {
    /// Stable identifier from volume UUID, or composite fallback
    let id: String

    /// Human-readable volume name (e.g., "Backup Drive")
    let name: String

    /// Mount point URL (e.g., /Volumes/Backup Drive)
    let mountPoint: URL

    /// Total capacity in bytes
    let totalCapacity: Int64

    /// Whether the OS reports this volume as ejectable
    let isEjectable: Bool

    /// Whether the OS reports this volume as removable
    let isRemovable: Bool

    /// File system format (e.g., "APFS", "ExFAT")
    let fileSystemType: String

    /// Formatted capacity string for display
    var formattedCapacity: String {
        ByteCountFormatter.string(fromByteCount: totalCapacity, countStyle: .file)
    }

    /// Create a stable identifier for a volume.
    /// Prefers UUID, falls back to a composite of name + capacity + filesystem.
    static func stableID(uuid: String?, name: String, capacity: Int64, fsType: String) -> String {
        if let uuid, !uuid.isEmpty {
            return uuid
        }
        return "\(name)|\(capacity)|\(fsType)"
    }
}
