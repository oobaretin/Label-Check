import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var appState: AppState
    @State private var viewModel = OnboardingViewModel()
    @State private var successPulse = false

    var body: some View {
        NavigationStack {
        VStack(spacing: 0) {
            LabelCheckBrandHeader()
                .padding(.horizontal, LCSpacing.lg)
                .padding(.top, LCSpacing.lg)
                .opacity(viewModel.page == 0 ? 1 : 0.4)
                .animation(LCAnimation.preferred(LCAnimation.soft, reduceMotion: LCMotion.reduceMotion), value: viewModel.page)

            TabView(selection: $viewModel.page) {
                ForEach(viewModel.pages.indices, id: \.self) { idx in
                    OnboardingPageView(
                        page: viewModel.pages[idx],
                        revealStep: viewModel.page == idx ? viewModel.revealStep : 0,
                        isActive: viewModel.page == idx
                    )
                    .tag(idx)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .onChange(of: viewModel.page) { _, _ in
                Task { await viewModel.runRevealSequence() }
            }

            VStack(spacing: LCSpacing.sm) {
                LCPrimaryButton(viewModel.primaryTitle, systemImage: viewModel.isLastPage ? "checkmark" : "arrow.right") {
                    if viewModel.isLastPage {
                        successPulse = true
                        appState.completeOnboarding()
                    } else {
                        withAnimation(LCAnimation.preferred(LCAnimation.snappy, reduceMotion: LCMotion.reduceMotion)) {
                            viewModel.advance(onComplete: {})
                        }
                    }
                }
                .successPulse(trigger: $successPulse)

                Text("Informational only—not medical or dietary advice.")
                    .font(.caption)
                    .foregroundStyle(LCColors.charcoal.opacity(0.45))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, LCSpacing.md)
            }
            .padding(LCSpacing.md)
            .background(LCColors.sage.opacity(0.45))
        }
        .background(LCColors.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Skip") {
                    successPulse = true
                    appState.completeOnboarding()
                }
                .font(LabelCheckTypography.scalable(.body))
                .accessibilityLabel("Skip onboarding")
            }
        }
        .task {
            await viewModel.runRevealSequence()
        }
        }
    }
}

private struct OnboardingPageView: View {
    let page: (title: String, body: String, symbol: String)
    let revealStep: Int
    let isActive: Bool

    var body: some View {
        VStack(spacing: LCSpacing.lg) {
            Spacer()

            Image(systemName: page.symbol)
                .font(.system(size: 56))
                .foregroundStyle(LCColors.leaf)
                .opacity(revealStep >= 1 ? 1 : 0.15)
                .scaleEffect(revealStep >= 1 ? 1 : 0.9)
                .blur(radius: revealStep >= 1 ? 0 : (LCMotion.reduceMotion ? 0 : 3))
                .contentTransition(.symbolEffect(.replace))

            Text(page.title)
                .font(LabelCheckTypography.brand(size: 26, weight: .bold))
                .kerning(LabelCheckTypography.tracking(forSize: 26))
                .foregroundStyle(LCColors.primaryText)
                .multilineTextAlignment(.center)
                .opacity(revealStep >= 2 ? 1 : 0.2)
                .padding(.horizontal, LCSpacing.md)

            Text(page.body)
                .font(LabelCheckTypography.brand(size: 17))
                .foregroundStyle(LCColors.charcoal.opacity(0.65))
                .multilineTextAlignment(.center)
                .padding(.horizontal, LCSpacing.lg)
                .opacity(revealStep >= 3 ? 1 : 0.15)

            Spacer()
        }
        .animation(LCAnimation.preferred(LCAnimation.soft, reduceMotion: LCMotion.reduceMotion), value: revealStep)
        .accessibilityElement(children: isActive ? .contain : .ignore)
    }
}