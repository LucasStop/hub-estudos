import SwiftData
import SwiftUI

@main
struct HubEstudosApp: App {
    private let container: ModelContainer?
    private let library: Library?

    init() {
        let testing = ProcessInfo.processInfo.arguments.contains("-memoryStore")
        container = try? Store.container(inMemory: testing)
        library = container.map {
            Library(container: $0, notifications: testing ? SilentNotifications() : SystemNotifications())
        }
        #if DEBUG
        if testing, ProcessInfo.processInfo.arguments.contains("-sampleData"), let library {
            PreviewData.seed(library)
        }
        #endif
    }

    var body: some Scene {
        WindowGroup {
            if let container, let library {
                RootView()
                    .environment(library)
                    .modelContainer(container)
                    .environment(\.locale, Style.locale)
            } else {
                ContentUnavailableView(
                    "Não foi possível abrir o banco",
                    systemImage: "exclamationmark.triangle",
                    description: Text("Feche e abra o app de novo.")
                )
            }
        }
    }
}
