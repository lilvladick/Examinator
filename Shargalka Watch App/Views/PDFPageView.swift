import SwiftUI
import WatchKit

struct PDFPageView: View {
    let pdfURL: URL
    let totalPages: Int
    @State private var currentPage: Int = 1
    @State private var image: UIImage? = nil
    @State private var scale: CGFloat = 1.0
    @State private var crownScale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    @State private var lastDragValue: CGSize = .zero
    @State private var showPageButtons: Bool = false
    @State private var hideButtonsWorkItem: DispatchWorkItem?

    private let minScale: CGFloat = 1.0
    private let maxScale: CGFloat = 4.0
    private let buttonAutoHideSeconds: TimeInterval = 3.0

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.clear
                    .contentShape(Rectangle())

                if let img = image {
                    let fitSize = fitSize(for: img.size, in: geo.size)
                    let scaledSize = CGSize(width: fitSize.width * scale, height: fitSize.height * scale)

                    let imgView = Image(uiImage: img)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: geo.size.width, height: geo.size.height)
                        .scaleEffect(scale)
                        .offset(offset)

                    if scale > minScale {
                        imgView
                            .gesture(
                                DragGesture()
                                    .onChanged { value in
                                        let newOffset = CGSize(
                                            width: lastDragValue.width + value.translation.width,
                                            height: lastDragValue.height + value.translation.height
                                        )
                                        offset = clampedOffset(newOffset, scaledSize: scaledSize, containerSize: geo.size)
                                    }
                                    .onEnded { _ in
                                        lastDragValue = offset
                                    }
                            )
                    } else {
                        imgView
                            .onAppear {
                                offset = .zero
                                lastDragValue = .zero
                            }
                    }
                } else {
                    ProgressView("Страница \(currentPage)")
                        .progressViewStyle(.circular)
                }

                VStack {
                    Spacer()
                    HStack {
                        pageButton(systemName: "chevron.left", disabled: currentPage <= 1) {
                            previousPage()
                        }

                        Spacer()

                        Text("\(currentPage) / \(totalPages)")
                            .font(.caption2)
                            .foregroundColor(.white)
                            .padding(.horizontal, 4)

                        Spacer()

                        pageButton(systemName: "chevron.right", disabled: currentPage >= totalPages) {
                            nextPage()
                        }
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .background(VisualEffectView())
                    .cornerRadius(12)
                    .shadow(color: Color.black.opacity(0.35), radius: 4, x: 0, y: 1)
                    .padding(.horizontal, 8)
                    .padding(.bottom, 6)
                    .opacity(showPageButtons ? 1.0 : 0.0)
                    .animation(.easeInOut(duration: 0.18), value: showPageButtons)
                }
            }
            .simultaneousGesture(
                TapGesture().onEnded {
                    togglePageButtons()
                }
            )
            .focusable()
            .digitalCrownRotation($crownScale,
                                  from: minScale,
                                  through: maxScale,
                                  by: 0.1,
                                  sensitivity: .medium,
                                  isContinuous: false)
            .onChange(of: crownScale) { newValue, _ in
                let clampedScale = max(minScale, min(maxScale, newValue))
                scale = clampedScale
                if let img = image {
                    let fitSize = fitSize(for: img.size, in: geo.size)
                    let scaledSize = CGSize(width: fitSize.width * scale, height: fitSize.height * scale)
                    let clamped = clampedOffset(offset, scaledSize: scaledSize, containerSize: geo.size)
                    offset = clamped
                    lastDragValue = clamped
                }
            }
            .onAppear {
                loadPage(currentPage)
                scale = 1.0
                crownScale = 1.0
                offset = .zero
                lastDragValue = .zero
            }
            .onDisappear {
                hideButtonsWorkItem?.cancel()
            }
        }
    }

    private func loadPage(_ page: Int) {
        DispatchQueue.global(qos: .userInitiated).async {
            let rendered = WatchSessionManager.shared.renderPDFPage(pdfURL: pdfURL, pageIndex: page)
            DispatchQueue.main.async {
                image = rendered
                scale = 1.0
                crownScale = 1.0
                offset = .zero
                lastDragValue = .zero
                showPageButtons = true
                resetButtonHideTimer()
            }
        }
    }

    private func nextPage() {
        guard currentPage < totalPages else { return }
        currentPage += 1
        loadPage(currentPage)
        resetButtonHideTimer()
    }

    private func previousPage() {
        guard currentPage > 1 else { return }
        currentPage -= 1
        loadPage(currentPage)
        resetButtonHideTimer()
    }

    private func togglePageButtons() {
        showPageButtons.toggle()
        if showPageButtons {
            resetButtonHideTimer()
        } else {
            hideButtonsWorkItem?.cancel()
        }
    }

    private func resetButtonHideTimer() {
        hideButtonsWorkItem?.cancel()
        let workItem = DispatchWorkItem {
            withAnimation { showPageButtons = false }
        }
        hideButtonsWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + buttonAutoHideSeconds, execute: workItem)
    }

    private func fitSize(for imageSize: CGSize, in container: CGSize) -> CGSize {
        guard imageSize.width > 0 && imageSize.height > 0 else { return .zero }
        let imageAspect = imageSize.width / imageSize.height
        let containerAspect = container.width / container.height

        if imageAspect > containerAspect {
            let width = container.width
            let height = width / imageAspect
            return CGSize(width: width, height: height)
        } else {
            let height = container.height
            let width = height * imageAspect
            return CGSize(width: width, height: height)
        }
    }

    private func clampedOffset(_ proposed: CGSize, scaledSize: CGSize, containerSize: CGSize) -> CGSize {
        let maxOffsetX = max(0, (scaledSize.width - containerSize.width) / 2)
        let maxOffsetY = max(0, (scaledSize.height - containerSize.height) / 2)

        let clampedX = min(max(proposed.width, -maxOffsetX), maxOffsetX)
        let clampedY = min(max(proposed.height, -maxOffsetY), maxOffsetY)
        return CGSize(width: clampedX, height: clampedY)
    }

    @ViewBuilder
    private func pageButton(systemName: String, disabled: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: {
            WKInterfaceDevice.current().play(.click)
            action()
            showPageButtons = true
            resetButtonHideTimer()
        }) {
            Image(systemName: systemName)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(disabled ? Color.white.opacity(0.45) : .white)
                .frame(width: 28, height: 28)
        }
        .buttonStyle(PlainButtonStyle())
        .padding(8)
        .contentShape(Rectangle())
        .frame(minWidth: 44, minHeight: 44)
        .opacity(disabled ? 0.6 : 1.0)
        .disabled(disabled)
    }
}

fileprivate struct VisualEffectView: View {
    var body: some View {
        Color.black.opacity(0.4)
    }
}
