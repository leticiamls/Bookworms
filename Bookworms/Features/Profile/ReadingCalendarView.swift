//
//  ReadingCalendarView.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 03/12/26.
//
import SwiftUI

/// Calendário mensal de leitura: dias lidos, sequências, marcos e meta semanal.
struct ReadingCalendarView: View {
    /// Início de cada dia lido (o `dayBucket` dos check-ins).
    let readingDays: Set<Date>
    var weeklyGoal = 3

    @Environment(\.colorScheme) private var colorScheme
    @State private var month: Date = Calendar.current.dateInterval(of: .month, for: .now)!.start

    private let calendar = Calendar.current
    private let cellHeight: CGFloat = 44
    private let weekColumnWidth: CGFloat = 52

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header
            weekdayHeader

            VStack(spacing: 6) {
                ForEach(Array(weeks.enumerated()), id: \.offset) { _, week in
                    weekRow(week)
                }
            }

            legend
        }
        .padding(20)
        .background(Color(.secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.secondary.opacity(0.2))
        )
    }

    // MARK: - Cabeçalho

    private var header: some View {
        HStack(spacing: 12) {
            Text(monthTitle)
                .font(.title2.bold())

            Spacer()

            navButton("chevron.left") { changeMonth(by: -1) }

            navButton("chevron.right") { changeMonth(by: 1) }
                .disabled(isCurrentMonth)
                .opacity(isCurrentMonth ? 0.4 : 1)
        }
    }

    private func navButton(_ systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.headline)
                .foregroundStyle(.primary)
                .frame(width: 44, height: 44)
                .background(.bwCard, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var weekdayHeader: some View {
        HStack(spacing: 0) {
            ForEach(weekdaySymbols, id: \.self) { symbol in
                Text(symbol)
                    .frame(maxWidth: .infinity)
            }
            Text("Sem.")
                .frame(width: weekColumnWidth)
        }
        .font(.subheadline)
        .foregroundStyle(.secondary)
    }

    // MARK: - Semana

    private func weekRow(_ week: [Date?]) -> some View {
        HStack(spacing: 0) {
            ForEach(0..<7, id: \.self) { index in
                dayCell(week, index)
                    .frame(maxWidth: .infinity)
                    .frame(height: cellHeight)
            }
            weekChip(for: week)
                .frame(width: weekColumnWidth, height: cellHeight)
        }
    }
    
    @ViewBuilder
    private func dayCell(_ week: [Date?], _ index: Int) -> some View {
        if let date = week[index] {
            let didRead = isRead(date)
            DayCellView(
                day: calendar.component(.day, from: date),
                didRead: didRead,
                joinsLeft: didRead && index > 0 && isRead(week[index - 1]),
                joinsRight: didRead && index < 6 && isRead(week[index + 1]),
                isMilestone: didRead && streakLength(endingAt: date) % 7 == 0,
                isToday: calendar.isDateInToday(date),
                isFuture: date > .now
            )
            .accessibilityLabel(
                date.formatted(.dateTime.day().month(.wide)) + (didRead ? ", dia de leitura" : "")
            )
        } else {
            Color.clear
        }
    }
    
    private func weekChip(for week: [Date?]) -> some View {
        let days = week.compactMap { $0 }
        let readCount = days.filter { isRead($0) }.count
        let isDone = readCount >= weeklyGoal
        let isFutureWeek = days.allSatisfy { $0 > .now }

        return Group {
            if isDone {
                Image(systemName: "checkmark")
                    .fontWeight(.bold)
            } else if isFutureWeek {
                Text("—")
            } else {
                Text("\(readCount)/\(weeklyGoal)")
            }
        }
        .font(.subheadline)
        .foregroundStyle(isDone ? Color.bwPink : Color.secondary)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(isDone ? Color.bwPink.opacity(colorScheme == .dark ? 0.25 : 0.15) : Color.bwCard,
                    in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .padding(4)
    }

    // MARK: - Legenda

    private var legend: some View {
        HStack {
            legendItem("Lido") { Circle().fill(.bwPink) }
            Spacer()
            legendItem("Sequência") { Circle().fill(Color.bwPink.opacity(0.3)) }
            Spacer()
            legendItem("Marco") {
                Circle()
                    .fill(.bwYellow)
                    .overlay {
                        Image(systemName: "sparkle")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundStyle(.black)
                    }
            }
            Spacer()
            legendItem("Hoje") { Circle().strokeBorder(.bwPink, lineWidth: 2) }
        }
        .font(.subheadline)
        .foregroundStyle(.secondary)
    }

    private func legendItem<Symbol: View>(_ title: String,
                                          @ViewBuilder symbol: () -> Symbol) -> some View {
        HStack(spacing: 6) {
            symbol().frame(width: 16, height: 16)
            Text(title)
        }
    }

    // MARK: - Lógica

    private var monthTitle: String {
        let name = month.formatted(.dateTime.month(.wide)).capitalized
        return "\(name) \(calendar.component(.year, from: month))"
    }

    /// Semanas do mês, 7 casas cada. `nil` = casa vazia (fora do mês).
    private var weeks: [[Date?]] {
        guard let range = calendar.range(of: .day, in: .month, for: month) else { return [] }
        let firstWeekday = calendar.component(.weekday, from: month)
        let leadingBlanks = (firstWeekday - calendar.firstWeekday + 7) % 7

        let days: [Date?] = range.map { calendar.date(byAdding: .day, value: $0 - 1, to: month) }
        var slots = [Date?](repeating: nil, count: leadingBlanks) + days
        while slots.count % 7 != 0 { slots.append(nil) }

        return stride(from: 0, to: slots.count, by: 7).map { Array(slots[$0..<$0 + 7]) }
    }

    private var weekdaySymbols: [String] {
        let symbols = calendar.shortStandaloneWeekdaySymbols.map {
            $0.replacingOccurrences(of: ".", with: "").capitalized
        }
        let start = calendar.firstWeekday - 1
        return Array(symbols[start...] + symbols[..<start])
    }

    private var isCurrentMonth: Bool {
        calendar.isDate(month, equalTo: .now, toGranularity: .month)
    }

    private func isRead(_ date: Date?) -> Bool {
        guard let date else { return false }
        return readingDays.contains(calendar.startOfDay(for: date))
    }

    /// Quantos dias seguidos de leitura terminam neste dia (contando ele).
    private func streakLength(endingAt date: Date) -> Int {
        var count = 0
        var cursor = calendar.startOfDay(for: date)
        while readingDays.contains(cursor) {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = previous
        }
        return count
    }

    private func changeMonth(by value: Int) {
        guard let newMonth = calendar.date(byAdding: .month, value: value, to: month) else { return }
        withAnimation(.snappy) { month = newMonth }
    }
}

// MARK: - Célula do dia
private struct DayCellView: View {
    @Environment(\.colorScheme) private var colorScheme

    let day: Int
    let didRead: Bool
    let joinsLeft: Bool
    let joinsRight: Bool
    let isMilestone: Bool
    let isToday: Bool
    let isFuture: Bool

    private let radius: CGFloat = 12
    private var inStreak: Bool { joinsLeft || joinsRight }
    private var isDark: Bool { colorScheme == .dark }

    /// Lido sozinho: rosinha no claro, rosa cheio no escuro.
    private var readFill: Color { isDark ? .bwPink : Color.bwPink.opacity(0.15) }
    /// Faixa da sequência: um pouco mais forte no escuro para aparecer.
    private var streakFill: Color { Color.bwPink.opacity(isDark ? 0.25 : 0.15) }

    var body: some View {
        Text("\(day)")
            .font(.body.weight(.semibold).monospacedDigit())
            .foregroundStyle(textColor)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background { background }
    }

    private var textColor: Color {
        if isMilestone { return .black }
        if didRead && !inStreak { return .black }
        if inStreak || isToday { return .bwPink }
        if isFuture { return .secondary }
        return .primary
    }

    private var background: some View {
        ZStack {
            if inStreak {
                UnevenRoundedRectangle(
                    topLeadingRadius: joinsLeft ? 0 : radius,
                    bottomLeadingRadius: joinsLeft ? 0 : radius,
                    bottomTrailingRadius: joinsRight ? 0 : radius,
                    topTrailingRadius: joinsRight ? 0 : radius,
                    style: .continuous
                )
                .fill(streakFill)
                .padding(.vertical, 2)
            } else if didRead {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(readFill)
                    .padding(4)
            }

            if isMilestone {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(.bwYellow)
                    .overlay(alignment: .topTrailing) {
                        Image(systemName: "sparkle")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(.black)
                            .offset(x: 3, y: -3)
                    }
                    .padding(4)
            }

            if isToday {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Color.bwPink.opacity(didRead || isDark ? 0 : 0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: radius, style: .continuous)
                            .strokeBorder(Color.bwPink, lineWidth: 2)
                    )
                    .padding(4)
            }
        }
    }
}

#Preview {
    // 7 dias seguidos até ontem (o 7º vira marco) + 2 dias soltos antes
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: .now)
    let offsets = [1, 2, 3, 4, 5, 6, 7, 9, 11]
    let days = Set(offsets.compactMap { calendar.date(byAdding: .day, value: -$0, to: today) })

    return ReadingCalendarView(readingDays: days)
        .padding()
}
