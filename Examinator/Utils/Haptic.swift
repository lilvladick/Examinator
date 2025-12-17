import UIKit

func hapticSuccess() {
    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
}
