import Foundation

/// Horários dos lembretes, sem dependência de UI.
///
/// O iOS não acorda o app a cada N minutos e guarda no máximo 64 notificações locais
/// pendentes. Em vez de enfileirar disparos avulsos (que acabariam em poucas horas),
/// cada lembrete é um horário que se repete: a série nunca se esgota.
enum Schedule {
    static let options = [15, 20, 30, 45, 60, 90, 120, 180]
    static let defaultInterval = 30
    static let quietStart = 22
    static let quietEnd = 7

    /// `hour == nil` significa "toda hora, neste minuto".
    struct Slot: Equatable {
        let hour: Int?
        let minute: Int
    }

    static func slots(interval: Int, quiet: Bool) -> [Slot] {
        if quiet {
            return stride(from: quietEnd * 60, to: quietStart * 60, by: interval)
                .map { Slot(hour: $0 / 60, minute: $0 % 60) }
        }
        if 60 % interval == 0 {
            return stride(from: 0, to: 60, by: interval).map { Slot(hour: nil, minute: $0) }
        }
        return stride(from: 0, to: 24 * 60, by: interval)
            .map { Slot(hour: $0 / 60, minute: $0 % 60) }
    }

    static func next(after date: Date, interval: Int, quiet: Bool, calendar: Calendar) -> Date? {
        slots(interval: interval, quiet: quiet)
            .compactMap { slot in
                calendar.nextDate(
                    after: date,
                    matching: DateComponents(hour: slot.hour, minute: slot.minute, second: 0),
                    matchingPolicy: .nextTime
                )
            }
            .min()
    }
}
