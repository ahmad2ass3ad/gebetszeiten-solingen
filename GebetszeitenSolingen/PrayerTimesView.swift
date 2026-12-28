import SwiftUI

struct PrayerTimesView: View {
    @State private var dayOffset = 0

    private var selectedDay: Date {
        Calendar.current.date(byAdding: .day, value: dayOffset, to: Date())!
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    header
                    if dayOffset == 0 {
                        nextPrayerCard
                    }
                    dayNavigation
                    prayerList
                    infoTiles
                    Text("Berechnung direkt in der App, ohne Internet. Abweichungen von 1–2 Minuten gegenüber Moschee-Kalendern sind möglich.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
            }
            .background(Color(red: 0.04, green: 0.10, blue: 0.08).ignoresSafeArea())
            .navigationTitle("Gebetszeiten Solingen")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var header: some View {
        VStack(spacing: 4) {
            Text(Format.dayLong.string(from: selectedDay))
                .font(.headline)
            Text(Format.islamicDate(for: selectedDay))
                .font(.subheadline)
                .foregroundStyle(.secondary)
            TimelineView(.periodic(from: .now, by: 1)) { context in
                Text(Format.time.string(from: context.date) + ":\(String(format: "%02d", Calendar.current.component(.second, from: context.date)))")
                    .font(.title3.monospacedDigit())
                    .foregroundStyle(Color(red: 0.85, green: 0.68, blue: 0.25))
            }
        }
    }

    private var nextPrayerCard: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let next = PrayerCalculator.nextPrayer(after: context.date)
            VStack(spacing: 6) {
                Text("NÄCHSTES GEBET")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                Text("\(next.name)  \(Format.time.string(from: next.date))")
                    .font(.largeTitle.bold())
                Text("Noch \(Format.countdown(to: next.date, from: context.date))")
                    .font(.title3.monospacedDigit())
                    .foregroundStyle(Color(red: 0.85, green: 0.68, blue: 0.25))
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16))
        }
    }

    private var dayNavigation: some View {
        HStack {
            Button("‹ Gestern") { dayOffset -= 1 }
            Spacer()
            Button("Heute") { dayOffset = 0 }
                .fontWeight(dayOffset == 0 ? .bold : .regular)
            Spacer()
            Button("Morgen ›") { dayOffset += 1 }
        }
        .buttonStyle(.bordered)
    }

    private var prayerList: some View {
        let prayers = PrayerCalculator.prayers(on: selectedDay)
        let next = dayOffset == 0 ? PrayerCalculator.nextPrayer(after: Date()) : nil
        return VStack(spacing: 0) {
            ForEach(prayers) { prayer in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(prayer.name).font(.headline)
                        Text(prayer.detail).font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    if let next, next.name == prayer.name, Calendar.current.isDate(next.date, inSameDayAs: selectedDay) {
                        Text("ALS NÄCHSTES")
                            .font(.caption2.bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color(red: 0.85, green: 0.68, blue: 0.25), in: Capsule())
                            .foregroundStyle(.black)
                    }
                    Text(Format.time.string(from: prayer.date))
                        .font(.title3.monospacedDigit().bold())
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 12)
                .background(
                    next?.name == prayer.name && Calendar.current.isDate(next!.date, inSameDayAs: selectedDay)
                        ? Color(red: 0.85, green: 0.68, blue: 0.25).opacity(0.15)
                        : Color.clear,
                    in: RoundedRectangle(cornerRadius: 10)
                )
                if prayer.id != prayers.last?.id {
                    Divider().opacity(0.4)
                }
            }
        }
        .padding(6)
        .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 16))
    }

    private var infoTiles: some View {
        HStack(spacing: 12) {
            VStack(spacing: 4) {
                Text("BERECHNUNG").font(.caption.bold()).foregroundStyle(.secondary)
                Text("12°/12° • Asr normal").font(.subheadline.bold())
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 14))

            VStack(spacing: 4) {
                Text("QIBLA-RICHTUNG").font(.caption.bold()).foregroundStyle(.secondary)
                Text(String(format: "%.1f° (SO)", PrayerCalculator.qiblaBearing)
                    .replacingOccurrences(of: ".", with: ","))
                    .font(.subheadline.bold())
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 14))
        }
    }
}
