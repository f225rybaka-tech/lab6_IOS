import Foundation

@MainActor
final class SettingsViewModel: ObservableObject {
    // Кожна зміна одразу записується в UserDefaults
    @Published var theme: AppTheme {
        didSet { storage.save(theme, for: .theme) }
    }
    @Published var accent: AccentOption {
        didSet { storage.save(accent, for: .accent) }
    }
    @Published var textSize: TextSize {
        didSet { storage.save(textSize, for: .textSize) }
    }

    private let storage: SettingsStorage

    init(storage: SettingsStorage = SettingsStorage()) {
        self.storage = storage
        // Якщо нічого не збережено, беремо значення за замовчуванням
        theme = storage.load(.theme) ?? .system
        accent = storage.load(.accent) ?? .green
        textSize = storage.load(.textSize) ?? .medium
    }

    func reset() {
        theme = .system
        accent = .green
        textSize = .medium
    }
}
