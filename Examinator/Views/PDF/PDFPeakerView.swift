import SwiftUI
import UniformTypeIdentifiers

struct PDFPickerView: View {
    @StateObject private var vm = PDFPickerViewModel()
    
    var body: some View {
        NavigationView {
            VStack(spacing: 32) {
                VStack(spacing: 16) {
                    Image(systemName: "doc.text.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.accentColor)
                    
                    VStack(spacing: 8) {
                        Text("Шпаргалочка")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Выберите PDF файл для отправки")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.top, 40)
                
                Spacer()
                
                VStack(spacing: 24) {
                    if let name = vm.selectedPDFName {
                        VStack(spacing: 12) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.title)
                                .foregroundColor(.green)
                            
                            VStack(spacing: 4) {
                                Text(name)
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                    .multilineTextAlignment(.center)
                                    .lineLimit(2)
                                
                                Text("Страниц: \(vm.pageCount)")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .transition(.asymmetric(
                            insertion: .scale.combined(with: .opacity),
                            removal: .opacity
                        ))
                    } else {
                        VStack(spacing: 12) {
                            Image(systemName: "doc.text.magnifyingglass")
                                .font(.title)
                                .foregroundColor(.gray)
                            
                            Text("Файл не выбран")
                                .font(.headline)
                                .foregroundColor(.secondary)
                        }
                        .transition(.opacity)
                    }
                    
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            vm.isImporterPresented = true
                        }
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "folder")
                                .font(.headline)
                            
                            Text("Выбрать PDF файл")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.accentColor.opacity(0.1))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.accentColor, lineWidth: 2)
                                )
                        )
                    }
                    .buttonStyle(ScaleButtonStyle())
                    .padding(.horizontal)
                }
                .animation(.easeInOut(duration: 0.3), value: vm.selectedPDFName)
                
                Spacer()
                
                if let err = vm.errorMessage {
                    HStack(spacing: 12) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.orange)
                        
                        Text(err)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.red.opacity(0.1))
                    )
                    .transition(.opacity)
                    .padding(.horizontal)
                }
                
                Button(action: {
                    withAnimation {
                        vm.sendToWatch()
                    }
                }) {
                    if let msg = vm.sessionStatusMessage {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)

                            Text(msg)
                                .font(.caption)
                                .foregroundColor(.green)
                        }
                        .padding(.vertical, 6)
                        .transition(.opacity)
                    }
                    
                    HStack(spacing: 12) {
                        Image(systemName: "applewatch.and.arrow.forward")
                            .font(.headline)

                        
                        Text("Отправить на Watch")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(vm.selectedPDFName != nil ? Color.accentColor : Color.gray.opacity(0.3))
                    )
                    .foregroundColor(.white)
                }
                .buttonStyle(ScaleButtonStyle())
                .disabled(vm.selectedPDFName == nil)
                .opacity(vm.selectedPDFName != nil ? 1 : 0.6)
                .animation(.easeInOut, value: vm.selectedPDFName)
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
            .navigationTitle("")
            .navigationBarHidden(true)
            .fileImporter(isPresented: $vm.isImporterPresented,
                         allowedContentTypes: [.pdf],
                         allowsMultipleSelection: false) { result in
                withAnimation {
                    vm.handleFileImporterResult(result)
                }
            }
        }
    }
}
