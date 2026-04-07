import SwiftUI

struct PetAvatarView: View {
    let speciesEmoji: String
    let moodEmoji: String
    let health: Double

    @State private var bobbing = false
    @State private var wobbling = false
    @State private var sparklePulse = false

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.white.opacity(0.3),
                            moodTint.opacity(0.08)
                        ],
                        center: .center,
                        startRadius: 4,
                        endRadius: 80
                    )
                )
                .frame(width: 126, height: 126)
                .scaleEffect(sparklePulse ? 1.04 : 0.96)
                .blur(radius: 2)

            Text(speciesEmoji)
                .font(.system(size: 68))
                .rotationEffect(.degrees(wobbling ? wobbleAngle : -wobbleAngle))
                .offset(y: bobbing ? -8 : 6)

            Text(moodEmoji)
                .font(.title2)
                .offset(x: 34, y: -34)
                .scaleEffect(sparklePulse ? 1.08 : 0.92)
        }
        .frame(width: 140, height: 140)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                bobbing = true
                sparklePulse = true
            }
            withAnimation(.easeInOut(duration: 0.18).repeatForever(autoreverses: true)) {
                wobbling = true
            }
        }
    }

    private var wobbleAngle: Double {
        switch health {
        case 0..<20: return 6
        case 20..<50: return 3.5
        default: return 1.5
        }
    }

    private var moodTint: Color {
        switch health {
        case 0..<20: return .red
        case 20..<50: return .orange
        case 50..<80: return .yellow
        default: return .mint
        }
    }
}
