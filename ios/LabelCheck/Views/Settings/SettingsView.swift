import SwiftUI
import LabelCheckCore

struct SettingsView: View {
    @EnvironmentObject private var appState: AppState
    @State private var newFlag = ""
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            Form {
                dataSourcesSection
                usdaSection
                flaggedSection
                legalSection
                subscriptionSection
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
            .onChange(of: appState.settings.usdaAPIKey) { _, _ in
                appState.reloadLookup()
            }
        }
    }

    private var dataSourcesSection: some View {
        Section {
            Link("Open Food Facts", destination: URL(string: "https://world.openfoodfacts.org")!)
                .font(LabelCheckTypography.scalable(.body))
                .accessibilityHint("Opens the Open Food Facts website in Safari")

            Text("Product data is provided by Open Food Facts contributors. Label Check is not affiliated with Open Food Facts.")
                .font(LabelCheckTypography.scalable(.caption))
                .foregroundStyle(LCAccessibility.secondaryText)

            VStack(alignment: .leading, spacing: LCSpacing.xxs) {
                Text("API user agent")
                    .font(LabelCheckTypography.scalable(.caption, weight: .semibold))
                    .foregroundStyle(LCColors.primaryText)
                Text(HTTPClient.openFoodFactsUserAgent)
                    .font(LabelCheckTypography.scalable(.caption2))
                    .foregroundStyle(LCAccessibility.tertiaryText)
                    .textSelection(.enabled)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("API user agent, \(HTTPClient.openFoodFactsUserAgent)")
        } header: {
            Text("Data sources")
                .font(LabelCheckTypography.scalable(.headline))
        }
    }

    private var usdaSection: some View {
        Section {
            Toggle(isOn: $appState.settings.enrichWithUSDA) {
                Text("Enrich sparse labels via USDA")
                    .font(LabelCheckTypography.scalable(.body))
            }
            .accessibilityHint("When enabled, searches USDA FoodData Central if Open Food Facts has no ingredients")

            SecureField("USDA FoodData Central API key", text: $appState.settings.usdaAPIKey)
                .textContentType(.password)
                .font(LabelCheckTypography.scalable(.body))
                .accessibilityLabel("U S D A Food Data Central API key")
                .accessibilityHint("Optional. Stored on this device only")

            Text("Used only when Open Food Facts lacks ingredients. Get a free key at fdc.nal.usda.gov.")
                .font(LabelCheckTypography.scalable(.caption))
                .foregroundStyle(LCAccessibility.secondaryText)
        } header: {
            Text("USDA enrichment (optional)")
        }
    }

    private var flaggedSection: some View {
        Section {
            if appState.isPro {
                if appState.flaggedIngredients.isEmpty {
                    Text("No flagged ingredients yet.")
                        .font(LabelCheckTypography.scalable(.subheadline))
                        .foregroundStyle(LCAccessibility.secondaryText)
                        .accessibilityLabel("No flagged ingredients")
                }

                ForEach(appState.flaggedIngredients.items, id: \.self) { item in
                    Text(item)
                        .font(LabelCheckTypography.scalable(.body))
                        .accessibilityLabel("Flagged ingredient, \(item)")
                }
                .onDelete(perform: deleteFlag)

                HStack(spacing: LCSpacing.sm) {
                    TextField("Add ingredient to flag", text: $newFlag)
                        .font(LabelCheckTypography.scalable(.body))
                        .accessibilityLabel("New ingredient to flag")

                    Button("Add") {
                        addFlag()
                    }
                    .font(LabelCheckTypography.scalable(.body, weight: .semibold))
                    .frame(minWidth: LCSpacing.minTouchTarget, minHeight: LCSpacing.minTouchTarget)
                    .accessibilityLabel("Add flagged ingredient")
                    .accessibilityHint("Adds the typed ingredient to your watch list on product cards")
                }
            } else {
                Button {
                    showPaywall = true
                } label: {
                    Text("Unlock ingredient flags (Pro)")
                        .font(LabelCheckTypography.scalable(.body))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(minHeight: LCSpacing.minTouchTarget)
                .accessibilityHint("Opens subscription options")
            }
        } header: {
            Text("Flagged ingredients")
        } footer: {
            Text("Pro feature: highlight your watch-list ingredients on product cards.")
                .font(LabelCheckTypography.scalable(.caption))
        }
    }

    private var legalSection: some View {
        Section {
            Link("Privacy Policy", destination: LegalURLs.privacy)
                .font(LabelCheckTypography.scalable(.body))
            Link("Terms of Use", destination: LegalURLs.terms)
                .font(LabelCheckTypography.scalable(.body))
            Text("Label Check shows label and processing information for general education only. It is not medical advice, diagnosis, or treatment. Always read official packaging and consult a qualified professional for dietary needs.")
                .font(LabelCheckTypography.scalable(.caption))
                .foregroundStyle(LCAccessibility.secondaryText)
                .accessibilityLabel("Disclaimer. Label Check is informational only, not medical advice.")
        } header: {
            Text("Legal & privacy")
        }
    }

    private var subscriptionSection: some View {
        Section {
            if appState.isPro {
                Label {
                    Text("Pro active")
                        .font(LabelCheckTypography.scalable(.body, weight: .semibold))
                } icon: {
                    Image(systemName: "checkmark.seal.fill")
                }
                .foregroundStyle(LCColors.leaf)
                .accessibilityLabel("Pro subscription active")
            } else {
                Button("Upgrade to Pro") {
                    showPaywall = true
                }
                .font(LabelCheckTypography.scalable(.body, weight: .semibold))
                .frame(minHeight: LCSpacing.minTouchTarget)
                .accessibilityHint("Shows monthly and yearly plans")
            }
        } header: {
            Text("Subscription")
        }
    }

    private func addFlag() {
        let trimmed = newFlag.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        try? appState.flaggedIngredients.add(trimmed)
        newFlag = ""
        LCHaptics.light()
    }

    private func deleteFlag(at offsets: IndexSet) {
        appState.flaggedIngredients.delete(at: offsets)
        LCHaptics.light()
    }
}