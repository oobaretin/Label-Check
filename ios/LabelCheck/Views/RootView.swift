import SwiftUI

struct RootView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        VStack(spacing: 0) {
            if appState.storageIsEphemeral {
                storageWarningBanner
            }
            if !appState.network.isConnected {
                offlineBanner
            }
            Group {
                if appState.hasCompletedOnboarding {
                    MainTabView()
                } else {
                    OnboardingView()
                }
            }
        }
        .tint(LabelCheckTheme.accent)
    }

    private var storageWarningBanner: some View {
        Text("Local storage isn't available. Saved data may not persist until you free space and restart the app.")
            .font(.caption)
            .foregroundStyle(LCColors.primaryText)
            .padding(LCSpacing.sm)
            .frame(maxWidth: .infinity)
            .background(LCColors.destructive.opacity(0.12))
            .accessibilityLabel("Warning. Local storage unavailable. Data may not persist.")
    }

    private var offlineBanner: some View {
        Text("You're offline. Product lookup needs internet.")
            .font(.caption)
            .foregroundStyle(LCColors.primaryText)
            .padding(LCSpacing.xs)
            .frame(maxWidth: .infinity)
            .background(LCColors.accentMutedAdaptive)
            .accessibilityLabel("You're offline")
    }
}