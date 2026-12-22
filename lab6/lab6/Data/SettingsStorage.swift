import Foundation

// Збереження налаштувань у UserDefaults
struct SettingsStorage {
    enum Key: String {
        case theme, accent, textSize
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    // Повертає nil, якщо значення ще не збережене або незнайоме
    func load<Value: RawRepresentable>(_ key: Key) -> Value? where Value.RawValue == String {
        defaults.string(forKey: key.rawValue).flatMap(Value.init(rawValue:))
    }

    func save<Value: RawRepresentable>(_ value: Value, for key: Key) where Value.RawValue == String {
        defaults.set(value.rawValue, forKey: key.rawValue)
    }
}
