import KeyboardShortcuts

extension KeyboardShortcuts.Name {
    static let ejectSelected = Self("ejectSelected", default: .init(.e, modifiers: [.command, .shift]))
}

/// Preset shortcut options for the settings dropdown
enum ShortcutPreset: String, CaseIterable, Identifiable {
    case cmdShiftE = "cmdShiftE"
    case cmdOptionE = "cmdOptionE"
    case ctrlOptionE = "ctrlOptionE"
    case cmdShiftBackspace = "cmdShiftBackspace"
    case cmdOptionBackspace = "cmdOptionBackspace"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .cmdShiftE: return "\u{2318}\u{21E7}E"
        case .cmdOptionE: return "\u{2318}\u{2325}E"
        case .ctrlOptionE: return "\u{2303}\u{2325}E"
        case .cmdShiftBackspace: return "\u{2318}\u{21E7}\u{232B}"
        case .cmdOptionBackspace: return "\u{2318}\u{2325}\u{232B}"
        }
    }

    var shortcut: KeyboardShortcuts.Shortcut {
        switch self {
        case .cmdShiftE:
            return .init(.e, modifiers: [.command, .shift])
        case .cmdOptionE:
            return .init(.e, modifiers: [.command, .option])
        case .ctrlOptionE:
            return .init(.e, modifiers: [.control, .option])
        case .cmdShiftBackspace:
            return .init(.delete, modifiers: [.command, .shift])
        case .cmdOptionBackspace:
            return .init(.delete, modifiers: [.command, .option])
        }
    }
}
