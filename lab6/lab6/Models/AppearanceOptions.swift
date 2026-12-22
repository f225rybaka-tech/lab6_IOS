import SwiftUI

// MARK: - Варіанти налаштувань вигляду

enum AppTheme: String, CaseIterable, Identifiable {
    case system, light, dark

    var id: Self { self }

    var title: String {
        switch self {
        case .system: return "Системна"
        case .light: return "Світла"
        case .dark: return "Темна"
        }
    }

    // nil означає "як у системі"
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

enum AccentOption: String, CaseIterable, Identifiable {
    case green, blue, purple, orange

    var id: Self { self }

    var title: String {
        switch self {
        case .green: return "Зелений"
        case .blue: return "Синій"
        case .purple: return "Фіолетовий"
        case .orange: return "Помаранчевий"
        }
    }

    var color: Color {
        switch self {
        case .green: return .green
        case .blue: return .blue
        case .purple: return .purple
        case .orange: return .orange
        }
    }
}

enum TextSize: String, CaseIterable, Identifiable {
    case small, medium, large

    var id: Self { self }

    var title: String {
        switch self {
        case .small: return "Малий"
        case .medium: return "Середній"
        case .large: return "Великий"
        }
    }

    var dynamicTypeSize: DynamicTypeSize {
        switch self {
        case .small: return .small
        case .medium: return .large
        case .large: return .xxLarge
        }
    }
}
