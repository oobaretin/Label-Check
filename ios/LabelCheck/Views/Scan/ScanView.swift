import SwiftUI
import LabelCheckCore

struct ScanView: View {
    @EnvironmentObject private var appState: AppState
    @State private var viewModel = ScanViewModel()
    @State private var navigationProduct: ScannedProduct?
    @State private var morphAnchorProduct: ScannedProduct?
    @State private var statusSymbol = "barcode.viewfinder"
    @Namespace private var productHeroNamespace

    private var retryBarcode: String {
        if !viewModel.lastAttemptedBarcode.isEmpty { return viewModel.lastAttemptedBarcode }
        return viewModel.manualCode
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: LCSpacing.md) {
                scannerSection

                if let barcode = viewModel.loadingBarcode {
                    ScanLoadingHero(barcode: barcode)
                        .transition(.opacity.combined(with: .scale(scale: 0.98)))
                }

                if let error = viewModel.errorMessage {
                    LCErrorBanner(message: error) {
                        Task { await performLookup(barcode: retryBarcode) }
                    }
                }

                manualEntrySection

                Spacer(minLength: 0)
            }
            .padding(LCSpacing.md)
            .background(LCColors.background)
            .overlay(alignment: .center) {
                if let anchor = morphAnchorProduct {
                    ProductHeroCard(
                        product: anchor,
                        namespace: productHeroNamespace,
                        isSource: true
                    )
                    .padding(LCSpacing.md)
                    .opacity(0.02)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                }
            }
            .navigationTitle("Scan")
            .navigationDestination(item: $navigationProduct) { item in
                ProductDetailView(
                    product: item,
                    heroNamespace: productHeroNamespace,
                    useHeroMorph: true
                )
            }
            .onAppear {
                viewModel.refreshScannerAvailability()
            }
            .onChange(of: viewModel.isLoading) { _, loading in
                withAnimation(LCAnimation.preferred(LCAnimation.snappy, reduceMotion: LCMotion.reduceMotion)) {
                    statusSymbol = loading ? "arrow.triangle.2.circlepath" : "barcode.viewfinder"
                }
            }
            .onChange(of: navigationProduct) { _, product in
                if product == nil {
                    morphAnchorProduct = nil
                }
            }
        }
    }

    @ViewBuilder
    private var scannerSection: some View {
        if viewModel.scannerAvailable {
            ZStack(alignment: .bottom) {
                BarcodeScannerView { code in
                    Task { await performLookup(barcode: code) }
                }
                .frame(height: 280)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(LCColors.leaf.opacity(viewModel.isLoading ? 0.55 : 0.35), lineWidth: 2)
                )
                .overlay {
                    if viewModel.isLoading {
                        Color.black.opacity(0.12)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .allowsHitTesting(true)
                    }
                }
                .accessibilityLabel("Barcode scanner")

                HStack(spacing: LCSpacing.xs) {
                    Image(systemName: statusSymbol)
                        .contentTransition(.symbolEffect(.replace))
                    Text(viewModel.isLoading ? "Looking up…" : "Scanning")
                        .font(.caption.weight(.medium))
                }
                .padding(.horizontal, LCSpacing.sm)
                .padding(.vertical, LCSpacing.xs)
                .background(.ultraThinMaterial, in: Capsule())
                .padding(LCSpacing.xs)
            }
        } else {
            LCEmptyState(
                symbol: "barcode.viewfinder",
                title: "Camera scan unavailable",
                message: "Use the simulator or enter a barcode manually below."
            )
            .frame(minHeight: 200)
        }
    }

    @ViewBuilder
    private var manualEntrySection: some View {
        VStack(spacing: LCSpacing.sm) {
            if viewModel.showManualEntry {
                TextField("Enter UPC / EAN", text: $viewModel.manualCode)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)
                    .frame(minHeight: LCSpacing.minTouchTarget)
                    .accessibilityLabel("Barcode number")

                LCPrimaryButton("Look up product", systemImage: "magnifyingglass") {
                    Task { await performLookup(barcode: viewModel.manualCode) }
                }
                .disabled(!viewModel.canSubmitManual)
            } else {
                Button {
                    withAnimation(LCAnimation.preferred(LCAnimation.soft, reduceMotion: LCMotion.reduceMotion)) {
                        viewModel.showManualEntry = true
                    }
                    LCHaptics.light()
                } label: {
                    Text("Enter barcode manually")
                        .font(.subheadline.weight(.medium))
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: LCSpacing.minTouchTarget)
                }
                .buttonStyle(.bordered)
                .tint(LCColors.charcoal.opacity(0.6))
            }
        }
    }

    private func performLookup(barcode: String) async {
        guard appState.network.isConnected else {
            viewModel.setOfflineError()
            return
        }
        viewModel.clearError()
        let enrich = appState.settings.enrichWithUSDA && !appState.settings.usdaAPIKey.isEmpty
        guard let product = await viewModel.lookup(
            barcode: barcode,
            lookup: appState.lookup,
            enrichWithUSDA: enrich
        ) else { return }

        appState.pantry.recordScan(product, isPro: appState.isPro)
        morphAnchorProduct = product
        withAnimation(LCAnimation.preferred(LCAnimation.snappy, reduceMotion: LCMotion.reduceMotion)) {
            navigationProduct = product
        }
    }
}