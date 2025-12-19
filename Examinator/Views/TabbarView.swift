import SwiftUI

enum Tabs {
    case easyQuest, shpargalka
}

struct TabBarView: View {
    @State var selectedTabs: Tabs = .easyQuest
    
    var body: some View {
        TabView(selection: $selectedTabs) {
            Tab("Easy Quest", systemImage: "questionmark.text.page", value: .easyQuest) {
                QuizRootView()
            }
            Tab("PDF", systemImage: "text.document", value: .shpargalka) {
                PDFPickerView()
            }
        }
        .tabBarMinimizeBehavior(.onScrollDown)
    
        .animation(.easeInOut, value: selectedTabs)
    }
}

#Preview {
    TabBarView()
}
