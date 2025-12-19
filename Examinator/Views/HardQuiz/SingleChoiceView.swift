import SwiftUI

struct SingleChoiceView: View {
    let question: HardQuizQuestion
    let onSubmit: (Any) -> Void

    @State private var selected: Int?

    var body: some View {
        VStack {
            ForEach(question.options ?? []) { option in
                Button(option.text) {
                    selected = option.id
                    onSubmit(option.id)
                }
            }
        }
    }
}
