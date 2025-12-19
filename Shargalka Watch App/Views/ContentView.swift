import SwiftUI
import WatchKit

struct ContentView: View {
    @ObservedObject private var session = WatchSessionManager.shared

    var body: some View {
        if let url = session.pdfURL, session.pageCount > 0 {
            PDFPageView(pdfURL: url, totalPages: session.pageCount)
        } else {
            Text("Нет PDF-документа\nОтправьте файл с iPhone")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding()
        }
    }
}

// Простая тонкая подложка для кнопок — совместимая с watchOS (используем system material, fallback если не поддерживается)
fileprivate struct VisualEffectView: View {
    var body: some View {
        // На watchOS можно использовать .background(.ultraThinMaterial) начиная с определённых версий;
        // для совместимости используем полупрозрачный черный прямоугольник
        Color.black.opacity(0.22)
    }
}
