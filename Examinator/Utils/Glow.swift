import SwiftUI

struct Glow: ViewModifier {

    let color: Color
    let radius: CGFloat
    let intensity: Double

    func body(content: Content) -> some View {
        content
            .shadow(color: color.opacity(intensity), radius: radius)
            .shadow(color: color.opacity(intensity * 0.6), radius: radius * 1.5)
            .shadow(color: color.opacity(intensity * 0.3), radius: radius * 2)
    }
}

extension View {
    func glow(
        color: Color,
        radius: CGFloat = 20,
        intensity: Double = 0.6
    ) -> some View {
        modifier(Glow(color: color, radius: radius, intensity: intensity))
    }
}
