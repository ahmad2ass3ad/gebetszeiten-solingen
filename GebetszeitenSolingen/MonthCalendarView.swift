import SwiftUI

struct MonthCalendarView: View {
    @State private var monthOffset = 0

    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = PrayerCalculator.timeZone
        c.locale = Locale(identifier: "de_DE")
        return c
    }

    private var displayedMonth: Date {
        let now = Date()
        let first = calendar.date(from: calendar.dateComponents([.year, .month], from: now))!
        return calendar.date(byAdding: .month, value: monthOffset, to: first)!
    }

    private var daysInMonth: [Date] {
        let range = calendar.range(of: .day, in: .month, for: displayedMonth)!
        return range.compactMap { calendar.date(byAdding: .day, value: $0 - 1, to: displayedMonth) }
    }

    private var monthTitle: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "de_DE")
        f.timeZone = PrayerCalculator.timeZone
        f.dateFormat = "MMMM yyyy"
        return f.string(from: displayedMonth)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                HStack {
                    Button("‹") { monthOffset -= 1 }
                        .font(.title2)
                    Spacer()
                    Text(monthTitle).font(.headline)
                    Spacer()
                    Button("›") { monthOffset += 1 }
                        .font(.title2)
                }
                .padding(.horizontal)

                Text("Fajr/Isha 12°/12° • Asr normal (Schattenfaktor 1) • Solingen (51.1652° N, 7.0845° O)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                ScrollView {
                    VStack(spacing: 0) {
                        headerRow
                        ForEach(daysInMonth, id: \.self) { day in
                            row(for: day)
                            Divider().opacity(0.3)
                        }
                    }
                    .padding(.horizontal, 8)
                }

                ShareLink(item: shareText) {
                    Label("Monat als Text teilen", systemImage: "square.and.arrow.up")
                }
                .buttonStyle(.bordered)
            }
            .padding(.vertical)
            .background(Color(red: 0.04, green: 0.10, blue: 0.08).ignoresSafeArea())
            .navigationTitle("Monatskalender")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var headerRow: some View {
        HStack(spacing: 0) {
            Text("Tag").frame(width: 34, alignment: .leading)
            ForEach(["Fajr", "Schuruq", "Dhuhr", "Asr", "Maghrib", "Isha"], id: \.self) { name in
                Text(name).frame(maxWidth: .infinity)
            }
        }
        .font(.caption.bold())
        .foregroundStyle(.secondary)
        .padding(.vertical, 6)
    }

    private func row(for day: Date) -> some View {
        let isToday = calendar.isDateInToday(day)
        let prayers = PrayerCalculator.prayers(on: day)
        return HStack(spacing: 0) {
            Text("\(calendar.component(.day, from: day))")
                .frame(width: 34, alignment: .leading)
                .fontWeight(isToday ? .bold : .regular)
            ForEach(prayers) { prayer in
                Text(Format.time.string(from: prayer.date))
                    .frame(maxWidth: .infinity)
                    .fontWeight(isToday ? .bold : .regular)
            }
        }
        .font(.subheadline.monospacedDigit())
        .padding(.vertical, 5)
        .background(isToday ? Color(red: 0.85, green: 0.68, blue: 0.25).opacity(0.18) : Color.clear,
                    in: RoundedRectangle(cornerRadius: 8))
    }

    private var shareText: String {
        var lines = ["Gebetszeiten Solingen – \(monthTitle)",
                     "Fajr/Isha 12°/12° • Asr normal",
                     "Tag  Fajr  Schuruq  Dhuhr  Asr  Maghrib  Isha"]
        for day in daysInMonth {
            let times = PrayerCalculator.prayers(on: day).map { Format.time.string(from: $0.date) }
            lines.append("\(calendar.component(.day, from: day)).  " + times.joined(separator: "  "))
        }
        return lines.joined(separator: "\n")
    }
}
