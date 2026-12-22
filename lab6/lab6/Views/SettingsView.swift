import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var settings: SettingsViewModel

    var body: some View {
        NavigationStack {
            Form {
                Section("Тема") {
                    Picker("Тема", selection: $settings.theme) {
                        ForEach(AppTheme.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Колір акценту") {
                    Picker("Колір акценту", selection: $settings.accent) {
                        ForEach(AccentOption.allCases) { option in
                            HStack {
                                Circle()
                                    .fill(option.color)
                                    .frame(width: 18, height: 18)
                                Text(option.title)
                            }
                            .tag(option)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }

                Section("Розмір шрифту") {
                    Picker("Розмір шрифту", selection: $settings.textSize) {
                        ForEach(TextSize.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)

                    Text("Приклад тексту такого розміру")
                }

                Button("Скинути налаштування", action: settings.reset)
            }
            .navigationTitle("Налаштування")
        }
    }
}
