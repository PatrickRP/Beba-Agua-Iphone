import AudioToolbox
import SwiftUI
import UserNotifications

/// Estado do lembrete e agendamento das notificações locais.
final class ReminderStore: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    @Published private(set) var enabled: Bool
    @Published private(set) var interval: Int
    @Published private(set) var quiet: Bool
    @Published private(set) var sound: Bool
    @Published var showAlert = false
    @Published var permissionDenied = false

    private let defaults = UserDefaults.standard
    private let center = UNUserNotificationCenter.current()

    override init() {
        let defaults = UserDefaults.standard
        defaults.register(defaults: [
            "interval": Schedule.defaultInterval,
            "quiet": true,
        ])
        enabled = defaults.bool(forKey: "enabled")
        interval = defaults.integer(forKey: "interval")
        quiet = defaults.bool(forKey: "quiet")
        sound = defaults.bool(forKey: "sound")
        super.init()
        // Precisa existir antes do fim do launch, senão o toque na notificação se perde.
        center.delegate = self
    }

    func toggle() {
        if enabled {
            enabled = false
            save()
            center.removeAllPendingNotificationRequests()
            return
        }
        center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
            DispatchQueue.main.async {
                self.permissionDenied = !granted
                guard granted else { return }
                self.enabled = true
                self.save()
                self.reschedule()
                self.present() // mostra na hora como será o aviso
            }
        }
    }

    func step(_ direction: Int) {
        let index = Schedule.options.firstIndex(of: interval) ?? 2
        let target = min(max(index + direction, 0), Schedule.options.count - 1)
        interval = Schedule.options[target]
        changed()
    }

    func setQuiet(_ value: Bool) {
        quiet = value
        changed()
    }

    func setSound(_ value: Bool) {
        sound = value
        changed()
    }

    func next(after date: Date) -> Date? {
        guard enabled else { return nil }
        return Schedule.next(after: date, interval: interval, quiet: quiet, calendar: .current)
    }

    /// A permissão pode ter mudado nos Ajustes enquanto o app estava fechado.
    func refreshPermission() {
        center.getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.permissionDenied = settings.authorizationStatus == .denied
            }
        }
    }

    private func changed() {
        save()
        if enabled { reschedule() }
    }

    private func save() {
        defaults.set(enabled, forKey: "enabled")
        defaults.set(interval, forKey: "interval")
        defaults.set(quiet, forKey: "quiet")
        defaults.set(sound, forKey: "sound")
    }

    private func reschedule() {
        center.removeAllPendingNotificationRequests()
        let content = UNMutableNotificationContent()
        content.title = "Hora de beber água 💧"
        content.body = "Toque para abrir."
        // Sem som, o iOS não vibra. O arquivo mudo dá a vibração sem o toque.
        content.sound = sound
            ? .default
            : UNNotificationSound(named: UNNotificationSoundName("silencio.wav"))

        for (index, slot) in Schedule.slots(interval: interval, quiet: quiet).enumerated() {
            let when = DateComponents(hour: slot.hour, minute: slot.minute)
            let trigger = UNCalendarNotificationTrigger(dateMatching: when, repeats: true)
            center.add(UNNotificationRequest(identifier: "agua-\(index)", content: content, trigger: trigger))
        }
    }

    private func present() {
        AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
        showAlert = true
    }

    // App aberto: troca o banner pela animação.
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        DispatchQueue.main.async { self.present() }
        completionHandler([])
    }

    // Toque na notificação: abre direto na animação.
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        DispatchQueue.main.async {
            center.removeAllDeliveredNotifications()
            self.showAlert = true
            completionHandler()
        }
    }
}
