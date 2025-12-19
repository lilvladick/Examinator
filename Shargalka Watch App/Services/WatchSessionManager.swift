import WatchConnectivity
import SwiftUI
import CoreGraphics
import WatchKit
import Combine

final class WatchSessionManager: NSObject, ObservableObject, WCSessionDelegate {
    static let shared = WatchSessionManager()
    
    @Published var pdfURL: URL? = nil
    @Published var pageCount: Int = 0
    
    private override init() {
        super.init()
        if WCSession.isSupported() {
            WCSession.default.delegate = self
            WCSession.default.activate()
        }
        loadLastPDF()
    }
    
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {}
    
    func session(_ session: WCSession, didReceive file: WCSessionFile) {
        let fm = FileManager.default
        guard let docs = try? fm.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true) else { return }
        
        let filename = file.metadata?["filename"] as? String ?? "document.pdf"
        let destURL = docs.appendingPathComponent(filename)
        
        do {
            if fm.fileExists(atPath: destURL.path) {
                try fm.removeItem(at: destURL)
            }
            try fm.moveItem(at: file.fileURL, to: destURL)
            
            let count = (file.metadata?["pageCount"] as? Int) ?? getPDFPageCount(at: destURL) ?? 0
            
            DispatchQueue.main.async {
                self.pdfURL = destURL
                self.pageCount = count
                UserDefaults.standard.set(filename, forKey: "lastPDFName")
            }
        } catch {
            print("Ошибка сохранения файла: \(error)")
        }
    }
    
    private func loadLastPDF() {
        guard let filename = UserDefaults.standard.string(forKey: "lastPDFName"),
              let docs = try? FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false),
              FileManager.default.fileExists(atPath: docs.appendingPathComponent(filename).path) else { return }
        
        let url = docs.appendingPathComponent(filename)
        self.pdfURL = url
        self.pageCount = getPDFPageCount(at: url) ?? 0
    }
    
    func getPDFPageCount(at pdfURL: URL) -> Int? {
        guard let doc = CGPDFDocument(pdfURL as CFURL) else { return nil }
        return doc.numberOfPages
    }
    
    func renderPDFPage(pdfURL: URL, pageIndex: Int, targetSize: CGSize = CGSize(width: 200, height: 300)) -> UIImage? {
        guard let doc = CGPDFDocument(pdfURL as CFURL),
              pageIndex >= 1 && pageIndex <= doc.numberOfPages,
              let page = doc.page(at: pageIndex) else {
            return nil
        }
        
        let scale = WKInterfaceDevice.current().screenScale
        let pixelSize = CGSize(width: targetSize.width * scale, height: targetSize.height * scale)
        
        // Используем старый API, совместимый с watchOS
        UIGraphicsBeginImageContextWithOptions(pixelSize, false, scale)
        guard let context = UIGraphicsGetCurrentContext() else {
            UIGraphicsEndImageContext()
            return nil
        }
        
        // Белый фон
        context.setFillColor(UIColor.white.cgColor)
        context.fill(CGRect(origin: .zero, size: pixelSize))
        
        // Получаем размеры страницы PDF
        var pageRect = page.getBoxRect(.mediaBox)
        if pageRect.isEmpty {
            pageRect = page.getBoxRect(.cropBox)
        }
        
        // Вычисляем масштаб подгонки
        let scaleX = pixelSize.width / pageRect.width
        let scaleY = pixelSize.height / pageRect.height
        let pdfScale = min(scaleX, scaleY)
        
        // Переворачиваем координаты (PDF рисуется снизу вверх)
        context.translateBy(x: 0, y: pixelSize.height)
        context.scaleBy(x: 1.0, y: -1.0)
        
        // Центрирование и масштабирование
        let scaledWidth = pageRect.width * pdfScale
        let scaledHeight = pageRect.height * pdfScale
        let xOffset = (pixelSize.width - scaledWidth) / 2 / pdfScale
        let yOffset = (pixelSize.height - scaledHeight) / 2 / pdfScale
        
        context.scaleBy(x: pdfScale, y: pdfScale)
        context.translateBy(x: xOffset, y: yOffset)
        
        // Рисуем страницу PDF
        context.drawPDFPage(page)
        
        // Получаем готовое изображение
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return image
    }
}
