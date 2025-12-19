import Foundation

struct HardQuizQuestion: Codable, Identifiable {
    let id: UUID
    let topicNumber: Int
    let topicTitle: String
    let type: QuestionType
    let text: String
    let options: [QuizOption]?
    let correctAnswerIds: [Int]?
    let canonicalAnswer: String?
    let requiredKeywords: [String]?
    let explanation: String?
    let difficulty: Int
}

struct QuizOption: Codable, Identifiable {
    let id: Int
    let text: String
}

