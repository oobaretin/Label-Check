import SwiftData
import SwiftUI

@main
struct LabelCheckApp: App {
    private let container: ModelContainer
    private let storageIsEphemeral: Bool
    @StateObject private var appState: AppState

    init() {
        let container: ModelContainer
        var ephemeral = false
        if let persistent = try? LabelCheckModelContainer.make() {
            container = persistent
        } else if let fallback = try? ModelContainer(
            for: PantryItem.self, ScanHistoryEntry.self, FlaggedIngredient.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        ) {
            container = fallback
            ephemeral = true
        } else {
            fatalError("SwiftData container could not be created.")
        }
        self.container = container
        self.storageIsEphemeral = ephemeral
        _appState = StateObject(wrappedValue: AppState(
            modelContext: container.mainContext,
            storageIsEphemeral: ephemeral
        ))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .task {
                    await appState.subscription.refresh()
                }
        }
        .modelContainer(container)
    }
}