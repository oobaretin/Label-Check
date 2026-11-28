import SwiftData
import SwiftUI

@main
struct LabelCheckApp: App {
    private let container: ModelContainer
    @StateObject private var appState: AppState

    init() {
        let container: ModelContainer
        if let persistent = try? LabelCheckModelContainer.make() {
            container = persistent
        } else {
            // PLACEHOLDER: in-memory store if disk container fails (e.g. corrupted store).
            container = try! ModelContainer(
                for: PantryItem.self, ScanHistoryEntry.self, FlaggedIngredient.self,
                configurations: ModelConfiguration(isStoredInMemoryOnly: true)
            )
        }
        self.container = container
        _appState = StateObject(wrappedValue: AppState(modelContext: container.mainContext))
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