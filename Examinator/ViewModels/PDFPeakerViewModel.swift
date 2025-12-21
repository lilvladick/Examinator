import SwiftUI
import Combine
import UniformTypeIdentifiers
import CoreGraphics
import WatchConnectivity

final class PDFPickerViewModel: ObservableObject {
    @Published var isImporterPresented: Bool = false
    @Published var selectedPDFURL: URL? = nil
    @Published var selectedPDFName: String? = nil
    @Published var pageCount: Int = 0
    @Published var previewImage: UIImage? = nil
    @Published var errorMessage: String? = nil
    @Published var sessionStatusMessage: String? = nil

    
    private var cancellables = Set<AnyCancellable>()
    
    @MainActor
    func handleFileImporterResult(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            if let first = urls.first {
                Task { await processPickedURL(first) }
            } else {
                errorMessage = "Файл не выбран"
            }
        case .failure(let error):
            errorMessage = "Ошибка выбора файла: \(error.localizedDescription)"
        }
    }
    
    @MainActor
    func processPickedURL(_ url: URL) async {
        errorMessage = nil
        do {
            let destURL = try copyToAppStorage(url: url)
            selectedPDFURL = destURL
            selectedPDFName = destURL.lastPathComponent
            pageCount = try getPDFPageCount(at: destURL)
            
            let sessionManager = PhoneSessionManager.shared
            sessionManager.activateIfNeeded()
            sessionStatusMessage = sessionManager.statusMessage
            
            await renderPreviewAsync(url: destURL)
        } catch {
            errorMessage = "Не удалось обработать файл: \(error.localizedDescription)"
        }
    }
    
    private func renderPreviewAsync(url: URL) async {
        let img = await withCheckedContinuation { cont in
            DispatchQueue.global(qos: .userInitiated).async {
                let rendered = self.renderPDFPage(pdfURL: url, pageIndex: 1, targetSize: CGSize(width: 600, height: 800))
                cont.resume(returning: rendered)
            }
        }
        await MainActor.run { previewImage = img }
    }
    
    func copyToAppStorage(url: URL) throws -> URL {
        let fm = FileManager.default
        let docs = try fm.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
        let targetDir = docs.appendingPathComponent("ImportedPDFs", isDirectory: true)
        try fm.createDirectory(at: targetDir, withIntermediateDirectories: true)
        
        let destURL = targetDir.appendingPathComponent(UUID().uuidString + ".pdf")
        
        let didAccess = url.startAccessingSecurityScopedResource()
        defer { if didAccess { url.stopAccessingSecurityScopedResource() } }
        
        let data = try Data(contentsOf: url)
        try data.write(to: destURL, options: .atomic)
        return destURL
    }
    
    func getPDFPageCount(at pdfURL: URL) throws -> Int {
        guard let doc = CGPDFDocument(pdfURL as CFURL) else {
            throw NSError(domain: "PDFError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Невозможно прочитать PDF"])
        }
        return doc.numberOfPages
    }
    
    func renderPDFPage(pdfURL: URL, pageIndex: Int, targetSize: CGSize, scale: CGFloat = UIScreen.main.scale) -> UIImage? {
        guard let doc = CGPDFDocument(pdfURL as CFURL),
              pageIndex >= 1 && pageIndex <= doc.numberOfPages,
              let page = doc.page(at: pageIndex) else { return nil }
        
        let pixelSize = CGSize(width: targetSize.width * scale, height: targetSize.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        
        let renderer = UIGraphicsImageRenderer(size: pixelSize, format: format)
        let image = renderer.image { ctx in
            let context = ctx.cgContext
            context.setFillColor(UIColor.white.cgColor)
            context.fill(CGRect(origin: .zero, size: pixelSize))
            
            var pageRect = page.getBoxRect(.mediaBox)
            if pageRect.isEmpty { pageRect = page.getBoxRect(.cropBox) }
            
            let scaleX = pixelSize.width / pageRect.width
            let scaleY = pixelSize.height / pageRect.height
            let pdfScale = min(scaleX, scaleY)
            
            context.saveGState()
            context.translateBy(x: 0, y: pixelSize.height)
            context.scaleBy(x: 1.0, y: -1.0)
            
            let scaledWidth = pageRect.width * pdfScale
            let scaledHeight = pageRect.height * pdfScale
            let xOffset = (pixelSize.width - scaledWidth) / 2 / pdfScale
            let yOffset = (pixelSize.height - scaledHeight) / 2 / pdfScale
            
            context.scaleBy(x: pdfScale, y: pdfScale)
            context.translateBy(x: xOffset, y: yOffset)
            
            context.drawPDFPage(page)
            context.restoreGState()
        }
        
        return UIImage(cgImage: image.cgImage!, scale: scale, orientation: .up)
    }
    
    @MainActor
    func sendToWatch() {
        guard let url = selectedPDFURL, let name = selectedPDFName else {
            errorMessage = "Файл не выбран"
            return
        }

        let session = WCSession.default
        if !session.isPaired {
            errorMessage = "Часы не спарены с iPhone"
            return
        }
        if !session.isWatchAppInstalled {
            errorMessage = "Приложение для часов не установлено"
            return
        }
        errorMessage = nil

        let metadata: [String: Any] = ["filename": name, "pageCount": pageCount]
        let transfer = session.transferFile(url, metadata: metadata)
        print("Transfer started: \(transfer)") // для отладки
    }

}
