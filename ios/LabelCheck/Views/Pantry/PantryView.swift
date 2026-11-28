import SwiftUI
import LabelCheckCore

struct PantryView: View {
    @EnvironmentObject private var appState: AppState
    @Binding var selectedTab: Int
    @State private var viewModel: PantryViewModel?
    @State private var showPaywall = false
    @State private var showHistory = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                pantryContent

                VStack(spacing: LCSpacing.sm) {
                    if let viewModel, viewModel.showsUndo, let product = viewModel.undoProduct {
                        LCUndoToast(
                            productName: product.name,
                            onUndo: { viewModel.undoDelete() },
                            onDismiss: { viewModel.dismissUndo() }
                        )
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .padding(.horizontal, LCSpacing.md)
                    }

                    if viewModel?.showsEmpty == true {
                        LCPrimaryButton("Scan a product", systemImage: "barcode.viewfinder") {
                            selectedTab = 0
                        }
                        .padding(.horizontal, LCSpacing.md)
                    }
                }
                .padding(.bottom, LCSpacing.md)
                .background(
                    LinearGradient(
                        colors: [LCColors.background.opacity(0), LCColors.background],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 120)
                    .allowsHitTesting(false),
                    alignment: .bottom
                )
            }
            .background(LCColors.background)
            .navigationTitle("Pantry")
            .navigationDestination(for: ScannedProduct.self) { product in
                ProductDetailView(product: product)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if viewModel?.isPro != true {
                        Button("Pro", role: .none) {
                            showPaywall = true
                        }
                        .font(.subheadline)
                        .accessibilityLabel("Upgrade to Pro")
                    }
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
            .onAppear {
                bootstrapIfNeeded()
                viewModel?.load(isPro: appState.isPro)
            }
            .onChange(of: appState.pantry.items.count) { _, _ in
                viewModel?.load(isPro: appState.isPro)
            }
            .onChange(of: appState.isPro) { _, isPro in
                viewModel?.load(isPro: isPro)
            }
            .animation(LCAnimation.preferred(LCAnimation.soft, reduceMotion: LCMotion.reduceMotion), value: viewModel?.showsUndo)
        }
    }

    @ViewBuilder
    private var pantryContent: some View {
        if let viewModel {
            if viewModel.isLoading {
                PantryListPlaceholder()
            } else if let error = viewModel.errorMessage {
                VStack(spacing: LCSpacing.lg) {
                    LCErrorBanner(message: error, onRetry: { viewModel.retry() })
                        .padding(.horizontal, LCSpacing.md)
                    Spacer()
                }
                .padding(.top, LCSpacing.md)
            } else if viewModel.showsEmpty {
                ScrollView {
                    LCEmptyState(
                        symbol: "cabinet",
                        title: "Nothing saved yet",
                        message: "Scan a product and save it to build your shelf."
                    )
                    .padding(.top, LCSpacing.xl)
                    .padding(.bottom, 120)
                }
                .rubberBandScroll()
            } else {
                List {
                    Section {
                        ForEach(viewModel.items) { item in
                            NavigationLink(value: item) {
                                PantrySwipeRow(product: item) {
                                    viewModel.delete(product: item)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    } footer: {
                        if !viewModel.isPro {
                            Text("\(viewModel.items.count)/\(viewModel.freeCap) free saves used.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    if viewModel.isPro, !viewModel.scanHistory.isEmpty {
                        Section {
                            if showHistory {
                                ForEach(viewModel.scanHistory) { item in
                                    NavigationLink(value: item) {
                                        PantryRow(product: item, showDate: true)
                                    }
                                }
                            }
                        } header: {
                            Button {
                                withAnimation(LCAnimation.preferred(LCAnimation.soft, reduceMotion: LCMotion.reduceMotion)) {
                                    showHistory.toggle()
                                }
                            } label: {
                                HStack {
                                    Text("Scan history")
                                    Spacer()
                                    Image(systemName: showHistory ? "chevron.up" : "chevron.down")
                                        .font(.caption.weight(.semibold))
                                        .contentTransition(.symbolEffect(.replace))
                                }
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(showHistory ? "Collapse scan history" : "Expand scan history")
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
                .scrollBounceBehavior(.basedOnSize)
            }
        } else {
            PantryListPlaceholder()
        }
    }

    private func bootstrapIfNeeded() {
        if viewModel == nil {
            viewModel = PantryViewModel(pantry: appState.pantry)
        }
    }
}