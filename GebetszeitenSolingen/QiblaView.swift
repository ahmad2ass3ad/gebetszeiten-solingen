import SwiftUI
import CoreLocation

/// Liest die Kompassrichtung des iPhones. Die Sensoren werden nur für den
/// Kompass genutzt; nichts wird gespeichert oder gesendet.
final class CompassManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var heading: Double? = nil
    @Published var denied = false
    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
        manager.headingFilter = 1
    }

    func start() {
        if manager.authorizationStatus == .notDetermined {
            manager.requestWhenInUseAuthorization()
        }
        if CLLocationManager.headingAvailable() {
            manager.startUpdatingHeading()
        }
    }

    func stop() {
        manager.stopUpdatingHeading()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        // trueHeading ist -1, wenn kein Standort bekannt ist; dann magneticHeading.
        heading = newHeading.trueHeading >= 0 ? newHeading.trueHeading : newHeading.magneticHeading
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        denied = manager.authorizationStatus == .denied || manager.authorizationStatus == .restricted
        if !denied { start() }
    }
}

struct QiblaView: View {
    @StateObject private var compass = CompassManager()
    private let qibla = PrayerCalculator.qiblaBearing

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text(String(format: "Qibla %.0f° (SO) ab Solingen", qibla))
                    .font(.headline)

                compassRose
                    .frame(width: 300, height: 300)

                if compass.denied {
                    Text("Standortzugriff ist ausgeschaltet. Erlaube ihn in den iPhone-Einstellungen unter „Gebetszeiten“ > „Standort“, damit der Kompass funktioniert.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                } else if compass.heading == nil {
                    Text("Kompass startet …")
                        .foregroundStyle(.secondary)
                }

                Text("iPhone flach halten und drehen, bis die goldene Nadel mit der Kaaba oben an der grünen Markierung ist. Dann schaust du zur Qibla. Weg von Metall und Magneten halten; zum Kalibrieren das iPhone in einer Acht bewegen.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(red: 0.04, green: 0.10, blue: 0.08).ignoresSafeArea())
            .navigationTitle("Qibla-Kompass")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { compass.start() }
            .onDisappear { compass.stop() }
        }
    }

    private var compassRose: some View {
        let heading = compass.heading ?? 0
        return ZStack {
            Circle()
                .stroke(Color.white.opacity(0.25), lineWidth: 2)
            // Grüne Markierung oben: dorthin muss die Nadel zeigen.
            Capsule()
                .fill(Color.green)
                .frame(width: 6, height: 22)
                .offset(y: -139)

            // Himmelsrichtungen, drehen sich mit dem Kompass.
            ForEach(["N", "O", "S", "W"], id: \.self) { label in
                let angle: Double = ["N": 0, "O": 90, "S": 180, "W": 270][label]!
                Text(label)
                    .font(.headline.bold())
                    .foregroundStyle(label == "N" ? .red : .secondary)
                    .offset(y: -118)
                    .rotationEffect(.degrees(angle - heading))
            }

            // Goldene Qibla-Nadel.
            VStack(spacing: 2) {
                Image(systemName: "building.columns.fill")
                    .foregroundStyle(Color(red: 0.85, green: 0.68, blue: 0.25))
                Capsule()
                    .fill(Color(red: 0.85, green: 0.68, blue: 0.25))
                    .frame(width: 5, height: 95)
                Spacer()
            }
            .frame(height: 260)
            .rotationEffect(.degrees(qibla - heading))
            .animation(.easeOut(duration: 0.15), value: heading)

            Circle()
                .fill(Color.white.opacity(0.8))
                .frame(width: 10, height: 10)
        }
    }
}
