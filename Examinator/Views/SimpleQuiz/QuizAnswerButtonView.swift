import SwiftUI

struct QuizAnswerButtonView: View {
    let text: String
    let state: AnswerState
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(text)
                    .font(.body.weight(.medium))
                    .multilineTextAlignment(.leading)
                Spacer()
            }
            .padding()
            .background(background)
            .foregroundColor(.white)
            .cornerRadius(AppStyle.cornerRadiusLarge)
            .overlay(glowOverlay)
            .scaleEffect(state == .normal ? 1 : 0.985)
            .animation(.spring(response: 0.35), value: state)
        }
        .buttonStyle(ScaleButtonStyle())
        .disabled(state != .normal)
        .padding(.horizontal, AppStyle.horizontalPadding)
    }

    private var background: some View {
        Group {
            switch state {
            case .normal:
                RoundedRectangle(cornerRadius: AppStyle.cornerRadiusLarge)
                    .fill(Color(.systemBlue))
                    .overlay(RoundedRectangle(cornerRadius: AppStyle.cornerRadiusLarge).stroke(Color.primary.opacity(0.03)))
            case .correct:
                RoundedRectangle(cornerRadius: AppStyle.cornerRadiusLarge)
                    .fill(Color.green)
            case .wrong:
                RoundedRectangle(cornerRadius: AppStyle.cornerRadiusLarge)
                    .fill(Color.red)
            case .disabled:
                RoundedRectangle(cornerRadius: AppStyle.cornerRadiusLarge)
                    .fill(Color.gray.opacity(0.35))
            }
        }
    }

    @ViewBuilder
    private var glowOverlay: some View {
        switch state {
        case .correct:
            RoundedRectangle(cornerRadius: AppStyle.cornerRadiusLarge)
                .stroke(Color.green.opacity(0.9), lineWidth: 2)
                .glow(color: .green)
        case .wrong:
            RoundedRectangle(cornerRadius: AppStyle.cornerRadiusLarge)
                .stroke(Color.red.opacity(0.9), lineWidth: 2)
                .glow(color: .red, intensity: 0.5)
        default:
            EmptyView()
        }
    }
}
