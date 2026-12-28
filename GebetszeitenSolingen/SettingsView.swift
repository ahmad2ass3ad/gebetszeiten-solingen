import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var notifications: NotificationManager
    private let prayerNames = ["Fajr", "Schuruq", "Dhuhr", "Asr", "Maghrib", "Isha"]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle("Erinnerungen", isOn: $notifications.isEnabled)
                    if notifications.authorizationDenied {
                        Text("Mitteilungen sind für diese App ausgeschaltet. Erlaube sie in den iPhone-Einstellungen unter „Gebetszeiten“ > „Mitteilungen“.")
                            .font(.subheadline)
                            .foregroundStyle(.orange)
                    }
                } footer: {
                    Text("Die Erinnerung kommt auch, wenn die App geschlossen ist. Geplant werden immer die nächsten 10 Tage; beim Öffnen der App wird der Plan erneuert.")
                }

                Section("Zeitpunkt") {
                    Picker("Erinnern", selection: $notifications.minutesBefore) {
                        Text("Zur Gebetszeit").tag(0)
                        Text("5 Minuten vorher").tag(5)
                        Text("10 Minuten vorher").tag(10)
                        Text("15 Minuten vorher").tag(15)
                    }
                }

                Section("Gebete") {
                    ForEach(prayerNames, id: \.self) { name in
                        Toggle(name, isOn: Binding(
                            get: { notifications.prayerEnabled(name) },
                            set: { notifications.setPrayer(name, enabled: $0) }
                        ))
                    }
                }

                Section("Über diese App") {
                    LabeledContent("Ort", value: "Solingen")
                    LabeledContent("Koordinaten", value: "51.1652° N, 7.0845° O")
                    LabeledContent("Berechnung", value: "Fajr/Isha 12°/12°")
                    LabeledContent("Asr", value: "Normal (Schattenfaktor 1)")
                    Text("Alle Zeiten werden auf dem iPhone berechnet. Es werden keine Daten gespeichert oder gesendet.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Erinnerungen")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
