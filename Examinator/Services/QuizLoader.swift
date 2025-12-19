import Foundation

final class QuizLoader {

    static func load() -> [QuizQuestion] {
        guard
            let url = Bundle.main.url(forResource: "exam", withExtension: "csv"),
            let content = try? String(contentsOf: url, encoding: .utf8)
        else {
            return []
        }

        let lines = content
            .split(separator: "\n")
            .dropFirst()

        return lines.compactMap { line in
            let parts = parseCSVLine(String(line))
            guard parts.count >= 4 else { return nil }

            return QuizQuestion(
                question: parts[0],
                correctAnswer: parts[1],
                wrongAnswers: [parts[2], parts[3]]
            )
        }
    }
    
    static func load_json(from filename: String) -> [HardQuizQuestion] {
        guard
            let url = Bundle.main.url(forResource: filename, withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let questions = try? JSONDecoder().decode([HardQuizQuestion].self, from: data)
        else {
            fatalError("Не удалось загрузить \(filename).json")
        }

        return questions
    }

    private static func parseCSVLine(_ line: String) -> [String] {
        var result: [String] = []
        var current = ""
        var insideQuotes = false

        for char in line {
            if char == "\"" {
                insideQuotes.toggle()
            } else if char == "," && !insideQuotes {
                result.append(current)
                current = ""
            } else {
                current.append(char)
            }
        }
        result.append(current)
        return result
    }
}
