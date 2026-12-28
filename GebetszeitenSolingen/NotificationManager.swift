import Foundation
import UserNotifications

/// Plant lokale Erinnerungen zu den Gebetszeiten.
/// Sie kommen auch, wenn die App geschlossen ist – das kann die Web-App nicht.
/// iOS erlaubt höchstens 64 geplante Mitteilungen; wir planen 10 Tage im
/// Voraus und erneuern den Plan bei jedem App-Start und jeder Änderung.
@MainActor
final class NotificationManager: ObservableObject {
    static let shared = NotificationManager()

    @Published var isEnabled: Bool {
        didSet { defaults.set(isEnabled, forKey: "notificationsEnabled"); reschedule() }
    }
    /// Minuten vor dem Gebet, zu denen erinnert wird (0 = zur Gebetszeit).
    @Published var minutesBefore: Int {
        didSet { defaults.set(minutesBefore, forKey: "minutesBefore"); reschedule() }
    }
    /// Pro Gebet an/aus, Schlüssel ist der Gebetsname.
    @Published var enabledPrayers: [String: Bool] {
        didSet { defaults.set(enabledPrayers, forKey: "enabledPrayers"); reschedule() }
    }
    @Published var authorizationDenied = false

    private let defaults = UserDefaults.standard
    private let center = UNUserNotificationCenter.current()
    private var isRescheduling = false

    private init() {
        isEnabled = defaults.object(forKey: "notificationsEnabled") as? Bool ?? true
        minutesBefore = defaults.object(forKey: "minutesBefore") as? Int ?? 0
        enabledPrayers = defaults.dictionary(forKey: "enabledPrayers") as? [String: Bool]
            ?? ["Fajr": true, "Schuruq": false, "Dhuhr": true, "Asr": true, "Maghrib": true, "Isha": true]
    }

    func prayerEnabled(_ name: String) -> Bool { enabledPrayers[name] ?? true }

    func setPrayer(_ name: String, enabled: Bool) {
        enabledPrayers[name] = enabled
    }

    /// Berechtigung anfragen (falls nötig) und Erinnerungen neu planen.
    func activate() {
        Task {
            let settings = await center.notificationSettings()
            switch settings.authorizationStatus {
            case .notDetermined:
                let granted = (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
                authorizationDenied = !granted
            case .denied:
                authorizationDenied = true
            default:
                authorizationDenied = false
            }
            reschedule()
        }
    }

    func reschedule() {
        guard !isRescheduling else { return }
        isRescheduling = true
        center.removeAllPendingNotificationRequests()
        defer { isRescheduling = false }
        guard isEnabled, !authorizationDenied else { return }

        let now = Date()
        let timeFormatter = DateFormatter()
        timeFormatter.locale = Locale(identifier: "de_DE")
        timeFormatter.timeZone = PrayerCalculator.timeZone
        timeFormatter.dateFormat = "HH:mm"

        for dayOffset in 0..<10 {
            guard let day = Calendar.current.date(byAdding: .day, value: dayOffset, to: now) else { continue }
            for prayer in PrayerCalculator.prayers(on: day) where prayerEnabled(prayer.name) {
                let fireDate = prayer.date.addingTimeInterval(-Double(minutesBefore) * 60)
                guard fireDate > now else { continue }

                let content = UNMutableNotificationContent()
                content.title = prayer.name
                if minutesBefore > 0 {
                    content.body = "\(prayer.name) ist um \(timeFormatter.string(from: prayer.date)) Uhr (in \(minutesBefore) Minuten)."
                } else {
                    content.body = "Es ist Zeit für \(prayer.name) (\(timeFormatter.string(from: prayer.date)) Uhr)."
                }
                content.sound = .default

                var calendar = Calendar(identifier: .gregorian)
                calendar.timeZone = PrayerCalculator.timeZone
                let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
                let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
                let request = UNNotificationRequest(
                    identifier: "\(prayer.name)-\(components.year!)-\(components.month!)-\(components.day!)",
                    content: content,
                    trigger: trigger
                )
                center.add(request)
            }
        }
    }
}
