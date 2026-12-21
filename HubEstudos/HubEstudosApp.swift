import SwiftData
import SwiftUI
import WidgetKit

@main
struct HubEstudosApp: App {
    private let container: ModelContainer?
    private let library: Library?

    init() {
        let testing = ProcessInfo.processInfo.arguments.contains("-memoryStore")
        container = try? testing ? Store.container(inMemory: true) : Store.openForApp()
        if !testing, container != nil {
            // The widget waits for the schema version before it reads the database.
            WidgetCenter.shared.reloadAllTimelines()
        }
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
