import Foundation

/// Ein Gebet mit Name und Uhrzeit.
struct Prayer: Identifiable, Equatable {
    let name: String
    let detail: String
    let date: Date
    var id: String { name }
}

/// Berechnet die Gebetszeiten für Solingen direkt auf dem Gerät, ohne Internet.
///
/// Methode wie auf der Web-App: Fajr/Isha bei 12° Sonnentiefe,
/// Asr normal (Schattenfaktor 1), Koordinaten 51.1652° N, 7.0845° O.
/// Astronomische Näherung nach dem PrayTimes-Verfahren; die Sonnenposition
/// wird für jede Gebetszeit einzeln (iterativ) berechnet.
/// Geprüft gegen die Web-App am 28.12.2026: 5 von 6 Zeiten stimmen auf die
/// Minute, Schuruq weicht um 1 Minute ab. Abweichungen von 1–2 Minuten
/// gegenüber Moschee-Kalendern sind möglich.
enum PrayerCalculator {
    static let latitude = 51.1652
    static let longitude = 7.0845
    static let fajrAngle = 12.0
    static let ishaAngle = 12.0
    static let asrShadowFactor = 1.0
    static let timeZone = TimeZone(identifier: "Europe/Berlin")!

    /// Qibla-Richtung ab Solingen in Grad (0 = Norden, im Uhrzeigersinn).
    static var qiblaBearing: Double {
        let kaabaLat = 21.4225
        let kaabaLng = 39.8262
        let phi1 = radians(latitude)
        let phi2 = radians(kaabaLat)
        let deltaLambda = radians(kaabaLng - longitude)
        let y = sin(deltaLambda)
        let x = cos(phi1) * tan(phi2) - sin(phi1) * cos(deltaLambda)
        return fix360(degrees(atan2(y, x)))
    }

    /// Alle sechs Zeiten für den Tag, auf dem `day` liegt (Zeitzone Berlin).
    static func prayers(on day: Date) -> [Prayer] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let startOfDay = calendar.startOfDay(for: day)
        let comps = calendar.dateComponents([.year, .month, .day], from: startOfDay)
        let tzHours = Double(timeZone.secondsFromGMT(for: startOfDay)) / 3600.0

        let hours = prayerHours(year: comps.year!, month: comps.month!, day: comps.day!, tzHours: tzHours)
        let definitions: [(name: String, detail: String, key: String)] = [
            ("Fajr", "12°", "fajr"),
            ("Schuruq", "Sonnenaufgang", "sunrise"),
            ("Dhuhr", "Mittag", "dhuhr"),
            ("Asr", "Normal (1×)", "asr"),
            ("Maghrib", "Sonnenuntergang", "maghrib"),
            ("Isha", "12°", "isha"),
        ]
        return definitions.map { def in
            let minutes = Int((hours[def.key]! * 60).rounded())
            let date = calendar.date(byAdding: .minute, value: minutes, to: startOfDay)!
            return Prayer(name: def.name, detail: def.detail, date: date)
        }
    }

    /// Das nächste Gebet ab `now` (heute oder morgen früh Fajr).
    static func nextPrayer(after now: Date) -> Prayer {
        let today = prayers(on: now)
        if let next = today.first(where: { $0.date > now }) {
            return next
        }
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: now)!
        return prayers(on: tomorrow)[0]
    }

    // MARK: - Astronomie

    private static func prayerHours(year: Int, month: Int, day: Int, tzHours: Double) -> [String: Double] {
        let jd = julianDay(year: year, month: month, day: day)
        // Startwerte, danach iterativ verfeinert.
        var guesses: [String: Double] = [
            "fajr": 5, "sunrise": 6, "dhuhr": 12, "asr": 15, "maghrib": 18, "isha": 19,
        ]
        var result: [String: Double] = [:]
        for _ in 0..<3 {
            for (key, guess) in guesses {
                let (declination, equationOfTime) = sunPosition(julianDay: jd + guess / 24 - longitude / 360)
                let noon = 12 + tzHours - longitude / 15 - equationOfTime
                func hourAngle(altitude: Double) -> Double {
                    let cosH = (sin(radians(altitude)) - sin(radians(declination)) * sin(radians(latitude)))
                        / (cos(radians(declination)) * cos(radians(latitude)))
                    return degrees(acos(min(1, max(-1, cosH)))) / 15
                }
                let value: Double
                switch key {
                case "fajr": value = noon - hourAngle(altitude: -fajrAngle)
                case "sunrise": value = noon - hourAngle(altitude: -0.833)
                case "dhuhr": value = noon
                case "asr":
                    let altitude = degrees(atan(1 / (asrShadowFactor + tan(radians(abs(latitude - declination))))))
                    value = noon + hourAngle(altitude: altitude)
                case "maghrib": value = noon + hourAngle(altitude: -0.833)
                default: value = noon + hourAngle(altitude: -ishaAngle)
                }
                result[key] = value
                guesses[key] = value
            }
        }
        return result
    }

    /// Sonnendeklination (Grad) und Zeitgleichung (Stunden) für einen Julianischen Tag.
    private static func sunPosition(julianDay jd: Double) -> (declination: Double, equationOfTime: Double) {
        let d = jd - 2451545.0
        let g = fix360(357.529 + 0.98560028 * d)          // mittlere Anomalie
        let q = fix360(280.459 + 0.98564736 * d)          // mittlere Länge
        let l = fix360(q + 1.915 * sin(radians(g)) + 0.020 * sin(radians(2 * g))) // ekliptikale Länge
        let e = 23.439 - 0.00000036 * d                   // Schiefe der Ekliptik
        var ra = degrees(atan2(cos(radians(e)) * sin(radians(l)), cos(radians(l)))) / 15
        ra = fix24(ra)
        let declination = degrees(asin(sin(radians(e)) * sin(radians(l))))
        var equationOfTime = q / 15 - ra
        if equationOfTime > 12 { equationOfTime -= 24 }
        if equationOfTime < -12 { equationOfTime += 24 }
        return (declination, equationOfTime)
    }

    private static func julianDay(year: Int, month: Int, day: Int) -> Double {
        var y = year
        var m = month
        if m <= 2 { y -= 1; m += 12 }
        let a = y / 100
        let b = 2 - a + a / 4
        return Double(Int(365.25 * Double(y + 4716)))
            + Double(Int(30.6001 * Double(m + 1)))
            + Double(day + b) - 1524.5
    }

    private static func radians(_ degrees: Double) -> Double { degrees * .pi / 180 }
    private static func degrees(_ radians: Double) -> Double { radians * 180 / .pi }
    private static func fix360(_ a: Double) -> Double { a.truncatingRemainder(dividingBy: 360) < 0 ? a.truncatingRemainder(dividingBy: 360) + 360 : a.truncatingRemainder(dividingBy: 360) }
    private static func fix24(_ a: Double) -> Double { a.truncatingRemainder(dividingBy: 24) < 0 ? a.truncatingRemainder(dividingBy: 24) + 24 : a.truncatingRemainder(dividingBy: 24) }
}
