import SwiftUI
import StoreKit

struct PaywallView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = PaywallViewModel()
    @State private var restoreNotice: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: LCSpacing.lg) {
                    header

                    VStack(alignment: .leading, spacing: LCSpacing.sm) {
                        ForEach(Array(viewModel.featureCopy.enumerated()), id: \.offset) { index, item in
                            PaywallFeatureRow(title: item.0, symbol: item.1)
                                .opacity(viewModel.featuresVisible ? 1 : 0.2)
                                .blur(radius: viewModel.featuresVisible ? 0 : (LCMotion.reduceMotion ? 0 : 2))
                                .offset(y: viewModel.featuresVisible ? 0 : 8)
                                .animation(
                                    LCAnimation.preferred(LCAnimation.soft, reduceMotion: LCMotion.reduceMotion)
                                        .delay(Double(index) * 0.06),
                                    value: viewModel.featuresVisible
                                )
                        }
                    }

                    if appState.subscription.products.isEmpty {
                        ProgressView("Loading plans…")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, LCSpacing.xl)
                    } else if viewModel.plansVisible {
                        planPicker
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }

                    if let error = viewModel.errorMessage {
                        LCErrorBanner(message: error) {
                            viewModel.errorMessage = nil
                        }
                    }

                    if let restoreNotice {
                        Text(restoreNotice)
                            .font(.caption)
                            .foregroundStyle(LCAccessibility.secondaryText)
                            .accessibilityLabel(restoreNotice)
                    }

                    legalFooter
                        .opacity(viewModel.plansVisible ? 1 : 0.35)
                }
                .padding(LCSpacing.md)
                .padding(.bottom, 100)
            }
            .background(LCColors.background)
            .safeAreaInset(edge: .bottom) {
                bottomBar
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .font(.subheadline)
                }
            }
            .task {
                await appState.subscription.refresh()
                viewModel.pickDefaultProduct(from: appState.subscription.products)
                await viewModel.stagedReveal()
            }
            .onChange(of: appState.subscription.products.count) { _, _ in
                viewModel.pickDefaultProduct(from: appState.subscription.products)
            }
            .onChange(of: appState.isPro) { _, isPro in
                if isPro { dismiss() }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: LCSpacing.xs) {
            Text("Label Check Pro")
                .font(LabelCheckTypography.brand(size: 34, weight: .bold))
                .foregroundStyle(LCColors.primaryText)
            Text("Unlimited shelf, scan history, shareable cards, and ingredient flags.")
                .font(LabelCheckTypography.brand(size: 17))
                .foregroundStyle(LCColors.charcoal.opacity(0.65))
        }
    }

    @ViewBuilder
    private var planPicker: some View {
        let products = appState.subscription.products
        VStack(alignment: .leading, spacing: LCSpacing.sm) {
            Text("Choose a plan")
                .font(.headline)
                .foregroundStyle(LCColors.primaryText)

            ForEach(products, id: \.id) { product in
                Button {
                    viewModel.selectedProductID = product.id
                    LCHaptics.light()
                } label: {
                    HStack {
                        Image(systemName: viewModel.selectedProductID == product.id ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(viewModel.selectedProductID == product.id ? LCColors.leaf : LCColors.charcoal.opacity(0.35))
                            .contentTransition(.symbolEffect(.replace))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(product.displayName)
                                .font(.subheadline.weight(.semibold))
                            Text(product.description)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }
                        Spacer()
                        Text(product.displayPrice)
                            .font(.headline)
                    }
                    .padding(LCSpacing.md)
                    .background(
                        viewModel.selectedProductID == product.id
                            ? LCColors.sage
                            : Color(.secondarySystemBackground),
                        in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                    )
                }
                .buttonStyle(.plain)
                .frame(minHeight: LCSpacing.minTouchTarget)
            }
        }
    }

    @ViewBuilder
    private var bottomBar: some View {
        VStack(spacing: LCSpacing.xs) {
            if let product = viewModel.selectedProduct(from: appState.subscription.products) {
                LCPrimaryButton("Continue with \(product.displayName)", systemImage: "checkmark.seal") {
                    Task { await purchase(product) }
                }
                .disabled(appState.subscription.purchaseInFlight)
            }

            Button("Restore purchases") {
                Task {
                    restoreNotice = nil
                    await appState.subscription.restore()
                    restoreNotice = appState.isPro
                        ? "Purchases restored."
                        : "No active subscription found for this Apple ID."
                    if appState.isPro { LCHaptics.success() }
                }
            }
            .font(.caption)
            .foregroundStyle(LCColors.charcoal.opacity(0.55))
            .frame(minHeight: LCSpacing.minTouchTarget - 12)
        }
        .padding(.horizontal, LCSpacing.md)
        .padding(.vertical, LCSpacing.sm)
        .background(.bar)
    }

    private var legalFooter: some View {
        VStack(alignment: .leading, spacing: LCSpacing.xs) {
            Text("Subscriptions auto-renew until canceled. Manage in Settings › Apple ID › Subscriptions.")
                .font(.caption2)
                .foregroundStyle(.tertiary)
            HStack(spacing: LCSpacing.md) {
                Link("Terms of Use", destination: LegalURLs.terms)
                Link("Privacy Policy", destination: LegalURLs.privacy)
            }
            .font(.caption2)
        }
    }

    private func purchase(_ product: Product) async {
        viewModel.errorMessage = nil
        do {
            try await appState.subscription.purchase(product)
        } catch {
            viewModel.errorMessage = "Purchase could not be completed."
            LCHaptics.warning()
        }
    }
}

private struct PaywallFeatureRow: View {
    let title: String
    let symbol: String

    var body: some View {
        Label(title, systemImage: symbol)
            .font(.subheadline)
            .foregroundStyle(LCColors.primaryText)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, LCSpacing.xxs)
    }
}