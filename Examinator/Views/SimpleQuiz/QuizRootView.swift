import SwiftUI

struct QuizRootView: View {
    @StateObject private var vm = QuizViewModel()

    var body: some View {
        switch vm.state {
        case .start:
            QuizStartView(vm: vm)
        case .inProgress:
            QuizView(vm: vm)
        case .finished:
            QuizResultView(vm: vm)
        }
    }
    
}
