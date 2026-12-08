import SwiftData
import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            DeadlinesView()
                .tabItem { Label("Prazos", systemImage: "clock") }
            ComingSoonView(title: "Cartões")
                .tabItem { Label("Cartões", systemImage: "rectangle.stack") }
            ComingSoonView(title: "Inglês")
                .tabItem { Label("Inglês", systemImage: "waveform") }
        }
        .tint(Style.accent)
    }
}

struct ComingSoonView: View {
    let title: String

    var body: some View {
        ContentUnavailableView(title, systemImage: "hourglass", description: Text("Em breve."))
    }
}

#Preview("App com dados") {
    PreviewData.host(filled: true) { RootView() }
}

#Preview("Em breve") {
    ComingSoonView(title: "Cartões")
}
