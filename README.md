# Gebetszeiten Solingen – native iPhone-App (kostenlos, nur für Ahmads iPhone)

Native SwiftUI-App nach dem Vorbild der Web-App
https://lovely-stroopwafel-8cbb61.netlify.app/ (mit Erlaubnis des Erstellers).
Kein App Store, keine 100 € Developer-Gebühr: Die App wird als unsignierte
IPA in der Cloud gebaut und mit AltStore über Ahmads ThinkPad und seine
normale (kostenlose) Apple ID auf seinem iPhone installiert.

## Was die App kann

- Gebetszeiten für Solingen (51.1652° N, 7.0845° O), Fajr/Isha 12°/12°,
  Asr normal (Schattenfaktor 1), komplett offline berechnet
- Nächstes Gebet mit Countdown, Gestern/Heute/Morgen, islamisches Datum
- **Erinnerungen auch bei geschlossener App** (das kann die Web-App nicht):
  pro Gebet an/aus, 0/5/10/15 Minuten vorher, 10 Tage im Voraus geplant
- Qibla-Kompass (127,1° SO ab Solingen) mit iPhone-Sensoren
- Monatskalender mit allen Zeiten, als Text teilbar
- Keine Daten werden gespeichert oder gesendet

Geprüft gegen die Web-App am 28.12.2026 (Fajr 07:13, Schuruq 08:35,
Dhuhr 12:33, Asr 14:15, Maghrib 16:31, Isha 17:53): Die App berechnet
dieselben Zeiten, nur Schuruq 08:36 statt 08:35. Abweichungen von
1–2 Minuten gegenüber Moschee-Kalendern sind möglich.

## Schritt 1: IPA bauen (kostenlos über GitHub)

Auf dem ThinkPad läuft kein Xcode (nur Mac), deshalb baut GitHub die App
auf einem Mac in der Cloud. Die Workflow-Datei liegt schon bei
(`.github/workflows/build-ipa.yml`).

1. Kostenloses Konto auf github.com anlegen (falls noch keins da ist).
2. Neues Repository anlegen, z. B. `gebetszeiten-solingen`
   (öffentlich = Cloud-Builds kostenlos und unbegrenzt; im Code stehen
   keine persönlichen Daten).
3. Diesen Ordner als Inhalt des Repositorys hochladen
   („uploading an existing file“ auf der Repository-Seite, oder Muse
   über die GitHub-Verbindung hochladen lassen).
4. Reiter **Actions** öffnen: Der Build „iOS-App bauen“ startet automatisch.
   Nach ein paar Minuten steht unten das Artefakt
   **GebetszeitenSolingen-IPA** zum Herunterladen bereit.
5. Herunterladen und entpacken: darin liegt `GebetszeitenSolingen.ipa`.

## Schritt 2: AltStore auf dem ThinkPad einrichten (einmalig)

1. **iTunes** und **iCloud** von apple.com installieren – *nicht* die
   Versionen aus dem Microsoft Store, mit denen kann AltServer nichts anfangen.
2. **AltServer für Windows** von altstore.io herunterladen und installieren.
3. iPhone per Kabel ans ThinkPad, entsperren, „Vertrauen“ tippen.
4. In iTunes das iPhone auswählen und „Mit diesem iPhone über WLAN
   synchronisieren“ aktivieren, dann „Anwenden“.
5. AltServer-Symbol unten rechts (Pfeil bei der Uhr) anklicken →
   **Install AltStore** → iPhone auswählen → Apple ID eingeben.
   Das Passwort nur dort auf dem eigenen ThinkPad eingeben, niemals im Chat.
   Wer vorsichtig ist, nimmt eine extra Apple ID nur dafür.
6. Auf dem iPhone: Einstellungen → Allgemein → VPN & Geräteverwaltung →
   eigene Apple ID → „Vertrauen“.
7. Falls gefragt: Entwicklermodus einschalten
   (Einstellungen → Datenschutz & Sicherheit → Entwicklermodus, Neustart).

## Schritt 3: App installieren

1. `GebetszeitenSolingen.ipa` aufs iPhone bringen (z. B. per Kabel,
   E-Mail an sich selbst oder Cloud) oder auf dem ThinkPad bereithalten.
2. AltStore auf dem iPhone öffnen → **My Apps** → **+** → die IPA auswählen.
   ThinkPad und iPhone müssen im selben WLAN sein, AltServer muss laufen.
3. App „Gebetszeiten“ öffnen, Mitteilungen erlauben, fertig.

## Wichtig: alle 7 Tage auffrischen

Mit kostenloser Apple ID signierte Apps laufen nach 7 Tagen ab und öffnen
dann nicht mehr (Daten gehen nicht verloren). AltStore frischt sie im
Hintergrund auf, solange das ThinkPad an ist, AltServer läuft und iPhone
und ThinkPad im selben WLAN sind. Von Hand geht es in AltStore unter
**My Apps → Refresh All**. Höchstens 3 solcher Apps gleichzeitig
(AltStore zählt mit).

## Später, falls doch App Store

Siehe PLAN.md. Dafür braucht es die Apple-Developer-Mitgliedschaft
(98,99 €/Jahr) oder eine gemeinnützige Organisation mit Gebührenbefreiung.
Der Code hier ist dafür schon die Grundlage.
