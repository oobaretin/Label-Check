import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            ScanView()
                .tabItem {
                    Label("Scan", systemImage: "barcode.viewfinder")
                }
                .tag(0)
                .accessibilityLabel("Scan tab")
                .accessibilityHint("Scan barcodes or enter a product code")

            PantryView(selectedTab: $selectedTab)
                .tabItem {
                    Label("Pantry", systemImage: "cabinet.fill")
                }
                .tag(1)
                .accessibilityLabel("Pantry tab")
                .accessibilityHint("Saved products on your shelf")

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(2)
                .accessibilityLabel("Settings tab")
                .accessibilityHint("Data sources, subscription, and preferences")
        }
    }
}