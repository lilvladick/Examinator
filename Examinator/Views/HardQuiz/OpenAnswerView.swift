import SwiftUI

struct OpenAnswerView: View {
    let question: HardQuizQuestion
    let onSubmit: (Any) -> Void

    @State private var text = ""

    var body: some View {
        VStack {
            TextEditor(text: $text)
                .frame(height: 120)
                .border(.gray)

            Button("Ответить") {
                onSubmit(text)
            }
        }
    }
}
