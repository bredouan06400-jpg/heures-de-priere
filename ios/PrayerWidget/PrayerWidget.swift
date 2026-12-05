// Widget iOS « Prochaine prière » (extension WidgetKit).
//
// À ajouter dans Xcode comme cible « Widget Extension » nommée PrayerWidget,
// avec le groupe d'applications group.com.heuresdepriere.heuresDePriere
// (voir le README, « Widget iOS »).
//
// L'application enregistre une semaine d'horaires déjà calculés et formatés
// (widget_snapshot.dart). La timeline WidgetKit contient une entrée par
// prière : iOS change d'affichage tout seul à chaque heure de prière, sans
// réveiller l'application ni utiliser le réseau.

import SwiftUI
import WidgetKit

private let appGroupId = "group.com.heuresdepriere.heuresDePriere"
private let dataKey = "prayer_widget"

struct WidgetSnapshot: Decodable {
  struct Day: Decodable {
    let date: String
    let times: [Int64]
    let text: [String]
  }

  let v: Int
  let lang: String
  let rtl: Bool
  let place: String
  let nextLabel: String
  let staleLabel: String
  let prayers: [String]
  let days: [Day]

  static func load() -> WidgetSnapshot? {
    guard let json = UserDefaults(suiteName: appGroupId)?.string(forKey: dataKey),
      let data = json.data(using: .utf8)
    else { return nil }
    return try? JSONDecoder().decode(WidgetSnapshot.self, from: data)
  }

  /// Toutes les prières à venir, dans l'ordre : (jour, prière, instant).
  func upcoming(after now: Date) -> [(day: Int, prayer: Int, time: Date)] {
    var result: [(Int, Int, Date)] = []
    for (d, day) in days.enumerated() {
      for (p, ms) in day.times.enumerated() {
        let t = Date(timeIntervalSince1970: TimeInterval(ms) / 1000)
        if t > now { result.append((d, p, t)) }
      }
    }
    return result
  }
}

struct PrayerEntry: TimelineEntry {
  let date: Date
  let snapshot: WidgetSnapshot?
  /// Prochaine prière à cet instant (nil : données absentes ou épuisées).
  let next: (day: Int, prayer: Int, time: Date)?
}

struct PrayerProvider: TimelineProvider {
  func placeholder(in context: Context) -> PrayerEntry {
    PrayerEntry(date: Date(), snapshot: nil, next: nil)
  }

  func getSnapshot(in context: Context, completion: @escaping (PrayerEntry) -> Void) {
    let snapshot = WidgetSnapshot.load()
    let now = Date()
    completion(PrayerEntry(date: now, snapshot: snapshot, next: snapshot?.upcoming(after: now).first))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<PrayerEntry>) -> Void) {
    let now = Date()
    guard let snapshot = WidgetSnapshot.load() else {
      completion(Timeline(entries: [PrayerEntry(date: now, snapshot: nil, next: nil)], policy: .never))
      return
    }
    let upcoming = snapshot.upcoming(after: now)
    // Une entrée maintenant, puis une à chaque prière (qui désigne la suivante).
    var entries = [PrayerEntry(date: now, snapshot: snapshot, next: upcoming.first)]
    for (i, item) in upcoming.enumerated() {
      let next = i + 1 < upcoming.count ? upcoming[i + 1] : nil
      entries.append(PrayerEntry(date: item.time, snapshot: snapshot, next: next))
    }
    // Après la dernière entrée : afficher l'invitation à ouvrir l'application.
    completion(Timeline(entries: entries, policy: .atEnd))
  }
}

private let green = Color(red: 0x14 / 255, green: 0x55 / 255, blue: 0x3A / 255)
private let gold = Color(red: 0xE3 / 255, green: 0xC7 / 255, blue: 0x66 / 255)

struct PrayerWidgetView: View {
  let entry: PrayerEntry
  @Environment(\.widgetFamily) private var family

  var body: some View {
    content
      .foregroundColor(.white)
      .environment(\.layoutDirection, entry.snapshot?.rtl == true ? .rightToLeft : .leftToRight)
      .widgetBackground(green)
  }

  @ViewBuilder private var content: some View {
    if let snapshot = entry.snapshot, let next = entry.next {
      let day = snapshot.days[next.day]
      VStack(alignment: .leading, spacing: 4) {
        HStack {
          Text(snapshot.nextLabel).font(.caption).foregroundColor(gold)
          Spacer()
          if family != .systemSmall {
            Text(snapshot.place).font(.caption).opacity(0.7).lineLimit(1)
          }
        }
        HStack(alignment: .firstTextBaseline) {
          Text(snapshot.prayers[next.prayer]).font(.title2).bold()
          Spacer()
          Text(day.text[next.prayer]).font(.title2)
        }
        // Compte à rebours mis à jour par iOS.
        Text(next.time, style: .timer).font(.subheadline).foregroundColor(gold)
        if family != .systemSmall {
          HStack {
            ForEach(0..<min(snapshot.prayers.count, day.text.count), id: \.self) { i in
              VStack(spacing: 2) {
                Text(snapshot.prayers[i]).font(.caption2).lineLimit(1)
                Text(day.text[i]).font(.caption).bold()
              }
              .foregroundColor(i == next.prayer ? gold : .white)
              .frame(maxWidth: .infinity)
            }
          }
          .padding(.vertical, 4)
          .background(Color.white.opacity(0.15))
          .cornerRadius(10)
        }
      }
      .padding(family == .systemSmall ? 0 : 2)
    } else {
      Text(entry.snapshot?.staleLabel ?? "Heures de prière")
        .font(.subheadline)
        .multilineTextAlignment(.center)
    }
  }
}

extension View {
  /// Fond du widget, compatible iOS 14 à 17+.
  @ViewBuilder func widgetBackground(_ color: Color) -> some View {
    if #available(iOSApplicationExtension 17.0, *) {
      self.containerBackground(color, for: .widget)
    } else {
      self.padding().background(color)
    }
  }
}

@main
struct PrayerWidget: Widget {
  /// Doit correspondre à iosWidgetKind dans home_widget_gateway.dart.
  let kind = "PrayerWidget"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: PrayerProvider()) { entry in
      PrayerWidgetView(entry: entry)
    }
    .configurationDisplayName(NSLocalizedString("widget_name", value: "Prochaine prière", comment: ""))
    .description(NSLocalizedString(
      "widget_description",
      value: "Affiche la prochaine prière, le compte à rebours et les horaires du jour.",
      comment: ""))
    .supportedFamilies([.systemSmall, .systemMedium])
  }
}
