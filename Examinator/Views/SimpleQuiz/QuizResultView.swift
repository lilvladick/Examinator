import SwiftUI

struct QuizResultView: View {
    @ObservedObject var vm: QuizViewModel

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Text("🎉")
                .font(.system(size: 64))
                .scaleEffect(1.1)
                .animation(.spring(), value: vm.score)
            Text("Счёт: \(vm.score) / \(vm.questions.count)")
                .font(.title2)
            Text("Время: \(format(vm.elapsedTime))")
                .foregroundColor(.secondary)
            Button("Начать заново") {
                vm.state = .start
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(14)

            Spacer()
        }
        .padding()
    }

    private func format(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }
}
