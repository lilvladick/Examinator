enum AnswerState {
    case normal, correct, wrong, disabled
}

struct AnswerOption: Identifiable, Codable {
    let id: Int
    let text: String
}

enum QuestionType: String, Codable {
    case singleChoice
    case multipleChoice
    case trueFalse
    case open
}

enum QuizState {
    case start
    case inProgress
    case finished
}

