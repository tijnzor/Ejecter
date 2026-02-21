import Foundation
import AppKit

enum EjectionResult {
    case success(volumeName: String)
    case failure(volumeName: String, error: EjectionError)
}

enum EjectionError: LocalizedError {
    case volumeNotFound(name: String)
    case volumeBusy(name: String)
    case permissionDenied(name: String)
    case unknown(name: String, underlyingError: Error)

    var errorDescription: String? {
        switch self {
        case .volumeNotFound(let name):
            return "'\(name)' is no longer mounted."
        case .volumeBusy(let name):
            return "'\(name)' is busy. Close any apps using it and try again."
        case .permissionDenied(let name):
            return "Permission denied to eject '\(name)'."
        case .unknown(let name, let error):
            return "Failed to eject '\(name)': \(error.localizedDescription)"
        }
    }
}

final class EjectionService {

    func eject(volume: Volume) -> EjectionResult {
        guard FileManager.default.fileExists(atPath: volume.mountPoint.path) else {
            return .failure(
                volumeName: volume.name,
                error: .volumeNotFound(name: volume.name)
            )
        }

        do {
            try NSWorkspace.shared.unmountAndEjectDevice(at: volume.mountPoint)
            return .success(volumeName: volume.name)
        } catch {
            let nsError = error as NSError
            if nsError.domain == NSCocoaErrorDomain {
                switch nsError.code {
                case NSFileWriteNoPermissionError:
                    return .failure(
                        volumeName: volume.name,
                        error: .permissionDenied(name: volume.name)
                    )
                default:
                    return .failure(
                        volumeName: volume.name,
                        error: .volumeBusy(name: volume.name)
                    )
                }
            }
            return .failure(
                volumeName: volume.name,
                error: .unknown(name: volume.name, underlyingError: error)
            )
        }
    }

    func ejectAll(volumes: [Volume]) -> [EjectionResult] {
        volumes.map { eject(volume: $0) }
    }
}
