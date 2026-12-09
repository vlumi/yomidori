import SwiftUI
import YomidoriCore

/// The last year of days as a grid, a week a column, a studied day's square filled and the
/// fuller the more was answered. The caption counts the last 30 days; a finger on a square
/// names that day and its reviews instead.
///
/// The year is worked out once, when the view is made: a count per square from the first
/// day to today, and the month names over their columns. A draw is then a walk down an
/// array, no calendar arithmetic and no lookups, so the screen scrolls without a hitch
/// where it redraws the grid.
struct StudyCalendar: View {
    let calendar: Calendar
    /// The first column's first day: the week holding the day a year back.
    private let firstDay: Date
    /// Reviews per square, the first day's first.
    private let totals: [Int]
    private let most: Int
    /// The month's name over the column its first day falls in, unless the last one is too
    /// close to read apart.
    private let months: [(column: Int, name: String)]
    @State private var width: CGFloat = 0
    /// The square under the finger, as its place in `totals`.
    @State private var picked: Int?

    private static let weeks = 52
    private static let gap: CGFloat = 2
    private static let labels: CGFloat = 16
    private static let lastDays = 30

    /// `days`: every day up to today, as `Progress.tallies` gives them.
    init(days: [DayTally], now: Date, calendar: Calendar) {
        self.calendar = calendar
        let today = calendar.startOfDay(for: now)
        let back = calendar.date(byAdding: .day, value: -(Self.weeks * 7 - 1), to: today) ?? today
        firstDay = calendar.dateInterval(of: .weekOfYear, for: back)?.start ?? back
        let byDay = Dictionary(
            days.map { ($0.day, $0.total) }, uniquingKeysWith: { first, _ in first })
        var totals: [Int] = []
        var months: [(column: Int, name: String)] = []
        var lastLabel = -3
        var day = firstDay
        while day <= today {
            let column = totals.count / 7
            totals.append(byDay[day] ?? 0)
            if calendar.component(.day, from: day) == 1, column - lastLabel >= 3 {
                months.append((column, day.formatted(.dateTime.month(.abbreviated))))
                lastLabel = column
            }
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        self.totals = totals
        self.months = months
        most = days.map(\.total).max() ?? 0
    }

    private var columns: Int { (totals.count + 6) / 7 }

    private var cell: CGFloat {
        guard width > 0 else { return 0 }
        return (width - Self.gap * CGFloat(columns - 1)) / CGFloat(columns)
    }

    private var height: CGFloat { Self.labels + cell * 7 + Self.gap * 6 }

    private var studiedLately: Int {
        totals.suffix(Self.lastDays).filter { $0 > 0 }.count
    }

    private func day(at index: Int) -> Date {
        calendar.date(byAdding: .day, value: index, to: firstDay) ?? firstDay
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ChartCaption {
                if let picked {
                    Text(verbatim: Period.label(day(at: picked), unit: .day, calendar: calendar))
                        .fontWeight(.semibold)
                    Text("\(totals[picked]) reviews", bundle: .module)
                } else {
                    Text(
                        "Studied \(studiedLately) of the last \(Self.lastDays) days",
                        bundle: .module)
                }
            }
            grid
        }
    }

    private var grid: some View {
        Canvas { context, _ in draw(in: &context) }
            .frame(height: height)
            .frame(maxWidth: .infinity)
            .onGeometryChange(for: CGFloat.self) {
                $0.size.width
            } action: {
                width = $0
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { picked = square(at: $0.location) }
                    .onEnded { _ in picked = nil }
            )
            .accessibilityHidden(true)
    }

    private func origin(column: Int, row: Int) -> CGPoint {
        CGPoint(
            x: CGFloat(column) * (cell + Self.gap),
            y: Self.labels + CGFloat(row) * (cell + Self.gap))
    }

    private func square(at point: CGPoint) -> Int? {
        guard cell > 0, point.y >= Self.labels else { return nil }
        let column = Int(point.x / (cell + Self.gap))
        let row = Int((point.y - Self.labels) / (cell + Self.gap))
        guard (0..<columns).contains(column), (0..<7).contains(row) else { return nil }
        let index = column * 7 + row
        return totals.indices.contains(index) ? index : nil
    }

    private func draw(in context: inout GraphicsContext) {
        guard cell > 0 else { return }
        for (index, total) in totals.enumerated() {
            let square = CGRect(
                origin: origin(column: index / 7, row: index % 7),
                size: CGSize(width: cell, height: cell))
            let fill: Color
            if total > 0, most > 0 {
                fill = Palette.nightGreen.opacity(0.35 + 0.65 * Double(total) / Double(most))
            } else {
                fill = Color.primary.opacity(0.08)
            }
            context.fill(Path(roundedRect: square, cornerRadius: cell / 4), with: .color(fill))
            if picked == index {
                context.stroke(
                    Path(roundedRect: square.insetBy(dx: -1, dy: -1), cornerRadius: cell / 4),
                    with: .color(.primary), lineWidth: 1.5)
            }
        }
        for month in months {
            context.draw(
                Text(verbatim: month.name).font(.caption2).foregroundStyle(.secondary),
                at: CGPoint(x: origin(column: month.column, row: 0).x, y: 0), anchor: .topLeading)
        }
    }
}
