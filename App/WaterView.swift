import SwiftUI

extension Color {
    static let deepWater = Color(red: 1 / 255, green: 87 / 255, blue: 155 / 255)
    static let water = Color(red: 2 / 255, green: 119 / 255, blue: 189 / 255)
    static let drop = Color(red: 79 / 255, green: 195 / 255, blue: 247 / 255)
    static let foam = Color(red: 179 / 255, green: 229 / 255, blue: 252 / 255)
}

/// Água com ondas e bolhas. `level` é a fração da tela preenchida depois de subir.
struct WaterView: View {
    let level: CGFloat
    @State private var start = Date()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { timeline in
            Canvas { context, size in
                let t = reduceMotion ? 3 : timeline.date.timeIntervalSince(start)
                draw(&context, size, CGFloat(max(t, 0)))
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    private func draw(_ context: inout GraphicsContext, _ size: CGSize, _ t: CGFloat) {
        let inverse = 1 - min(t / 1.8, 1)
        let rise = 1 - inverse * inverse * inverse
        let top = size.height * (1.05 - (level + 0.05) * rise)

        context.fill(wave(size, top - 14, 13, t * 1.6 + 2), with: .color(.deepWater))
        context.fill(wave(size, top, 10, -t * 2.2), with: .color(.water))

        for i in 0..<8 {
            let n = CGFloat(i)
            let phase = (t * (0.12 + n * 0.02) + n * 0.37).truncatingRemainder(dividingBy: 1)
            let x = size.width * (0.1 + 0.115 * n) + sin(t * 2 + n) * 5
            let y = size.height - (size.height - top) * phase
            let r = 3 + CGFloat(i % 3) * 1.5
            let rect = CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)
            context.fill(Path(ellipseIn: rect), with: .color(.foam.opacity(0.4)))
        }
    }

    private func wave(_ size: CGSize, _ y: CGFloat, _ amp: CGFloat, _ phase: CGFloat) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: size.height))
        for i in 0...60 {
            let fx = CGFloat(i) / 60
            let point = CGPoint(x: size.width * fx, y: y + amp * sin(fx * 2 * .pi * 1.3 + phase))
            path.addLine(to: point)
        }
        path.addLine(to: CGPoint(x: size.width, y: size.height))
        path.closeSubpath()
        return path
    }
}

/// Aviso em tela cheia. Fecha com um toque ou sozinho.
struct AlertView: View {
    let close: () -> Void
    @State private var visible = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            WaterView(level: 0.55)
            VStack(spacing: 0) {
                Image(systemName: "drop.fill")
                    .font(.system(size: 110))
                    .foregroundStyle(Color.drop)
                    .scaleEffect(visible ? 1 : 0.1)
                    .frame(maxHeight: .infinity)
                Text("Hora de\nbeber água")
                    .font(.system(size: 46, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white)
                    .opacity(visible ? 1 : 0)
                    .frame(maxHeight: .infinity)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: close)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint("Toque para fechar")
        .onAppear {
            withAnimation(.spring(duration: 0.8, bounce: 0.4).delay(0.3)) { visible = true }
        }
        .task {
            try? await Task.sleep(for: .seconds(8))
            if !Task.isCancelled { close() }
        }
    }
}
