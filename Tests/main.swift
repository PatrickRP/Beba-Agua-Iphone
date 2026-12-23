import Foundation

var calendar = Calendar(identifier: .gregorian)
calendar.timeZone = TimeZone(identifier: "America/Campo_Grande")!

func date(_ day: Int, _ hour: Int, _ minute: Int) -> Date {
    calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
}

func check(_ ok: Bool, _ name: String) {
    guard ok else { print("FALHOU: \(name)"); exit(1) }
    print("ok: \(name)")
}

func next(_ from: Date, _ interval: Int, _ quiet: Bool) -> Date? {
    Schedule.next(after: from, interval: interval, quiet: quiet, calendar: calendar)
}

for interval in Schedule.options {
    for quiet in [true, false] {
        let count = Schedule.slots(interval: interval, quiet: quiet).count
        check((1...64).contains(count), "\(interval) min, pausa \(quiet): \(count) notificações, limite 64")
    }
}
check(next(date(22, 16, 44), 30, true) == date(22, 17, 0), "30 min durante o dia")
check(next(date(22, 21, 30), 30, true) == date(23, 7, 0), "depois das 21h30 vai para as 7h")
check(next(date(22, 2, 0), 30, true) == date(22, 7, 0), "madrugada vai para as 7h")
check(next(date(22, 23, 50), 30, false) == date(23, 0, 0), "sem pausa toca à noite")
check(next(date(22, 7, 1), 45, true) == date(22, 7, 45), "45 min conta a partir das 7h")
