import SwiftUI

@main
struct GebetszeitenApp: App {
    @StateObject private var notifications = NotificationManager.shared
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(notifications)
                .preferredColorScheme(.dark)
                .onAppear { notifications.activate() }
                .onChange(of: scenePhase) { phase in
                    // Erinnerungen bei jedem Öffnen erneuern (10-Tage-Fenster).
                    if phase == .active { notifications.reschedule() }
                }
        }
    }
}

struct ContentView: View {
    var body: some View {
        TabView {
            PrayerTimesView()
                .tabItem { Label("Zeiten", systemImage: "clock") }
            QiblaView()
                .tabItem { Label("Qibla", systemImage: "location.north.line") }
            MonthCalendarView()
                .tabItem { Label("Monat", systemImage: "calendar") }
            SettingsView()
                .tabItem { Label("Erinnerungen", systemImage: "bell") }
        }
        .tint(Color(red: 0.85, green: 0.68, blue: 0.25))
    }
}

/// Gemeinsame Formatierung.
enum Format {
    static let time: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "de_DE")
        f.timeZone = PrayerCalculator.timeZone
        f.dateFormat = "HH:mm"
        return f
    }()

    static let dayLong: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "de_DE")
        f.timeZone = PrayerCalculator.timeZone
        f.dateFormat = "EEEE, d. MMMM yyyy"
        return f
    }()

    static func islamicDate(for date: Date) -> String {
        var calendar = Calendar(identifier: .islamicUmmAlQura)
        calendar.timeZone = PrayerCalculator.timeZone
        calendar.locale = Locale(identifier: "de_DE")
        let f = DateFormatter()
        f.locale = Locale(identifier: "de_DE")
        f.calendar = calendar
        f.timeZone = PrayerCalculator.timeZone
        f.dateFormat = "d. MMMM yyyy"
        return f.string(from: date) + " AH"
    }

    static func countdown(to date: Date, from now: Date) -> String {
        let seconds = max(0, Int(date.timeIntervalSince(now)))
        return String(format: "%02d:%02d:%02d", seconds / 3600, (seconds % 3600) / 60, seconds % 60)
    }
}
