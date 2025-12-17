import SwiftUI

struct QuizAnswerButtonView: View {
    let text: String
    let state: AnswerState
    let action: () -> Void


    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.body.weight(.medium))
                .frame(maxWidth: .infinity)
                .padding()
                .background(background)
                .foregroundColor(.white)
                .cornerRadius(18)
                .overlay(glowOverlay)
                .scaleEffect(state == .normal ? 1.0 : 0.97)
                .animation(.spring(response: 0.35), value: state)
        }
        .disabled(state != .normal)
    }

    private var background: Color {
        switch state {
        case .normal: return .blue
        case .correct: return .green
        case .wrong: return .red
        case .disabled: return .gray
        }
    }

    @ViewBuilder
    private var glowOverlay: some View {
        switch state {
        case .correct:
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.green.opacity(0.9), lineWidth: 2)
                .glow(color: .green)
        case .wrong:
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.red.opacity(0.9), lineWidth: 2)
                .glow(color: .red, intensity: 0.5)
        default:
            EmptyView()
        }
    }
}

