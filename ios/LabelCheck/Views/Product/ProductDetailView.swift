import SwiftUI
import LabelCheckCore

struct ProductDetailView: View {
    @EnvironmentObject private var appState: AppState
    @State var product: ScannedProduct
    var heroNamespace: Namespace.ID?
    var useHeroMorph: Bool = false

    @State private var ingredientsExpanded = false
    @State private var showPaywall = false
    @State private var saveNotice: String?
    @State private var savePulse = false
    @State private var scoreReveal: CGFloat = 0
    @State private var secondaryVisible = false

    private let scorer = ProcessingScorer()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: LCSpacing.lg) {
                ProductHeroCard(
                    product: product,
                    namespace: useHeroMorph ? heroNamespace : nil,
                    isSource: false
                )

                ScoreRevealCard(product: product, revealProgress: $scoreReveal)

                secondaryContent
            }
            .padding(LCSpacing.md)
        }
        .background(LCColors.background)
        .navigationTitle("Product")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            bottomActions
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
        .alert("Shelf", isPresented: Binding(
            get: { saveNotice != nil },
            set: { if !$0 { saveNotice = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(saveNotice ?? "")
        }
        .onAppear {
            runRevealSequence()
        }
    }

    @ViewBuilder
    private var secondaryContent: some View {
        Group {
            ingredientsSection
            betterSwaps
            if appState.isPro {
                flaggedMatches
            }
        }
        .opacity(secondaryVisible ? 1 : 0.28)
        .blur(radius: secondaryVisible ? 0 : (LCMotion.reduceMotion ? 0 : 2))
        .animation(LCAnimation.preferred(LCAnimation.soft, reduceMotion: LCMotion.reduceMotion), value: secondaryVisible)
        .allowsHitTesting(secondaryVisible)
    }

    private var bottomActions: some View {
        VStack(spacing: LCSpacing.sm) {
            LCPrimaryButton("Save to pantry", systemImage: "cabinet.fill") {
                saveToPantry()
            }
            .successPulse(trigger: $savePulse)

            if appState.isPro {
                ShareLink(item: ProductShareFormatter.text(for: product)) {
                    Label("Share card", systemImage: "square.and.arrow.up")
                        .font(.subheadline)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: LCSpacing.minTouchTarget - 8)
                }
                .buttonStyle(.bordered)
            } else {
                Button {
                    showPaywall = true
                } label: {
                    Label("Share card (Pro)", systemImage: "lock.fill")
                        .font(.caption)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(LCColors.charcoal.opacity(0.45))
            }
        }
        .padding(.horizontal, LCSpacing.md)
        .padding(.vertical, LCSpacing.sm)
        .background(.bar)
    }

    private var ingredientsSection: some View {
        VStack(alignment: .leading, spacing: LCSpacing.xs) {
            Button {
                withAnimation(LCAnimation.preferred(LCAnimation.snappy, reduceMotion: LCMotion.reduceMotion)) {
                    ingredientsExpanded.toggle()
                }
            } label: {
                HStack {
                    Text("Ingredients")
                        .font(.headline)
                    Spacer()
                    Image(systemName: ingredientsExpanded ? "chevron.up" : "chevron.down")
                        .contentTransition(.symbolEffect(.replace))
                }
            }
            .buttonStyle(.plain)
            .frame(minHeight: LCSpacing.minTouchTarget)

            if ingredientsExpanded {
                if product.ingredients.isEmpty, let text = product.ingredientsText {
                    Text(text)
                        .font(.subheadline)
                } else {
                    Text(product.ingredients.joined(separator: ", "))
                        .font(.subheadline)
                }
            } else {
                Text(ingredientPreview)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(LCSpacing.md)
        .background(.background, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var ingredientPreview: String {
        if let text = product.ingredientsText, !text.isEmpty { return text }
        if !product.ingredients.isEmpty { return product.ingredients.joined(separator: ", ") }
        return "No ingredient list on file."
    }

    private var betterSwaps: some View {
        let tips = scorer.betterSwapTips(for: product.processingScore, ingredients: product.ingredients)
        return VStack(alignment: .leading, spacing: LCSpacing.sm) {
            Text("Better swap ideas")
                .font(.headline)
            ForEach(tips, id: \.title) { tip in
                VStack(alignment: .leading, spacing: 4) {
                    Text(tip.title).font(.subheadline.weight(.semibold))
                    Text(tip.body).font(.caption).foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }
        }
        .padding(LCSpacing.md)
        .background(.background, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    @ViewBuilder
    private var flaggedMatches: some View {
        let flags = appState.flaggedIngredients.items
        if !flags.isEmpty {
            let blob = ingredientPreview.lowercased()
            let hits = flags.filter { blob.contains($0.lowercased()) }
            VStack(alignment: .leading, spacing: LCSpacing.xs) {
                Text("Your flagged ingredients")
                    .font(.headline)
                if hits.isEmpty {
                    Text("None of your flagged ingredients appear in this list.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(hits, id: \.self) { hit in
                        Label(hit, systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.orange)
                            .font(.subheadline)
                    }
                }
            }
            .padding(LCSpacing.md)
            .background(.background, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private func runRevealSequence() {
        if LCMotion.reduceMotion {
            scoreReveal = 1
            secondaryVisible = true
            return
        }
        withAnimation(LCAnimation.soft) {
            scoreReveal = 1
        }
        Task {
            try? await Task.sleep(for: .milliseconds(320))
            withAnimation(LCAnimation.soft) {
                secondaryVisible = true
            }
        }
    }

    private func saveToPantry() {
        do {
            try appState.pantry.save(product, isPro: appState.isPro)
            savePulse = true
            saveNotice = "Saved to your pantry shelf."
        } catch {
            if let pantryError = error as? PantryError, case .limitReached = pantryError {
                showPaywall = true
            }
            saveNotice = error.localizedDescription
        }
    }
}