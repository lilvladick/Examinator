import SwiftUI

enum AppStyle {
    static let cardRadius: CGFloat = 12
    static let cornerRadiusLarge: CGFloat = 18
    static let contentPadding: CGFloat = 16
    static let horizontalPadding: CGFloat = 16
    static let accentGradient: LinearGradient = LinearGradient(
        colors: [Color.accentColor, Color.accentColor.opacity(0.75)],
        startPoint: .leading,
        endPoint: .trailing
    )
}

struct CardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(AppStyle.contentPadding)
            .background(
                RoundedRectangle(cornerRadius: AppStyle.cardRadius)
                    .fill(Color(.systemBackground))
                    .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 6)
            )
    }
}

extension View {
    func appCard() -> some View { modifier(CardModifier()) }
}

struct PrimaryButtonStyle: ButtonStyle {
    var filled: Bool = true
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(
                Group {
                    if filled {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(AppStyle.accentGradient)
                            .opacity(configuration.isPressed ? 0.9 : 1)
                    } else {
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(AppStyle.accentGradient, lineWidth: 2)
                            .background(Color.clear)
                    }
                }
            )
            .foregroundColor(.white)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.spring(response: 0.28, dampingFraction: 0.72), value: configuration.isPressed)
    }
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

extension View {
    func glow(color: Color, intensity: CGFloat = 0.8) -> some View {
        self.shadow(color: color.opacity(Double(intensity * 0.6)), radius: 6, x: 0, y: 0)
    }
}
