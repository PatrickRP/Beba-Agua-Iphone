import SwiftUI
import UIKit

@main
struct BebaAguaApp: App {
    @StateObject private var store: ReminderStore

    init() {
        // Cria já no launch, para o delegate de notificações existir a tempo.
        let store = ReminderStore()
        _store = StateObject(wrappedValue: store)
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                HomeView(store: store)
                if store.showAlert {
                    AlertView { store.showAlert = false }
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.3), value: store.showAlert)
        }
    }
}

struct HomeView: View {
    @ObservedObject var store: ReminderStore
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            WaterView(level: 0.22)
            VStack(spacing: 28) {
                Spacer()
                TimelineView(.periodic(from: .now, by: 1)) { timeline in
                    Text(status(at: timeline.date))
                        .font(.title3)
                        .foregroundStyle(Color.foam)
                }
                HStack(spacing: 24) {
                    stepButton("minus", "Diminuir intervalo", -1)
                    VStack(spacing: 0) {
                        Text("\(store.interval)")
                            .font(.system(size: 84, weight: .bold, design: .rounded))
                            .monospacedDigit()
                        Text("minutos").foregroundStyle(.secondary)
                    }
                    .frame(width: 160)
                    .accessibilityElement(children: .combine)
                    stepButton("plus", "Aumentar intervalo", 1)
                }
                Button(action: store.toggle) {
                    Text(store.enabled ? "Parar" : "Iniciar")
                        .font(.title2.bold())
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .background(store.enabled ? Color(white: 0.2) : Color.water, in: Capsule())
                }
                .buttonStyle(.plain)

                VStack(spacing: 14) {
                    Toggle(
                        "Pausar das \(Schedule.quietStart)h às \(Schedule.quietEnd)h",
                        isOn: Binding(get: { store.quiet }, set: { store.setQuiet($0) })
                    )
                    Toggle(
                        "Tocar som",
                        isOn: Binding(get: { store.sound }, set: { store.setSound($0) })
                    )
                }
                .tint(.water)
                .padding(18)
                .background(Color(white: 0.11), in: RoundedRectangle(cornerRadius: 20))

                if store.permissionDenied {
                    Button("As notificações estão bloqueadas. Abrir Ajustes") {
                        if let url = URL(string: UIApplication.openNotificationSettingsURLString) {
                            openURL(url)
                        }
                    }
                    .font(.callout)
                    .foregroundStyle(.orange)
                }
                Spacer()
                Spacer()
            }
            .padding(.horizontal, 24)
            .foregroundStyle(.white)
        }
        .onChange(of: scenePhase, initial: true) { _, phase in
            if phase == .active { store.refreshPermission() }
        }
    }

    private func status(at date: Date) -> String {
        guard let next = store.next(after: date) else { return "Lembrar a cada" }
        return "Próximo às \(next.formatted(date: .omitted, time: .shortened))"
    }

    private func stepButton(_ icon: String, _ label: String, _ direction: Int) -> some View {
        Button { store.step(direction) } label: {
            Image(systemName: icon)
                .font(.title2.bold())
                .frame(width: 60, height: 60)
                .background(Color(white: 0.2), in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}
