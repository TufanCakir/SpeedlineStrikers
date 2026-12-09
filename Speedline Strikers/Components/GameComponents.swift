import SwiftUI

enum GameStorageKey {

    // MARK: - Player

    static let credits = "credits"
    static let ownedCars = "ownedCars"
    static let selectedCar = "selectedCar"

    // MARK: - Audio

    static let musicEnabled = "musicEnabled"
    static let musicVolume = "musicVolume"
    static let soundEnabled = "soundEnabled"
    static let soundVolume = "soundVolume"

    // MARK: - Controls

    static let steeringMode = "steeringMode"
    static let hapticsEnabled = "hapticsEnabled"

    // MARK: - Graphics

    static let frameRate = "frameRate"
    static let speedlinesEnabled = "speedlinesEnabled"
    static let abilityEffectsEnabled = "abilityEffectsEnabled"
    static let damageFlashEnabled = "damageFlashEnabled"

    // MARK: - Gameplay

    static let speedUnit = "speedUnit"
    static let floatingRewardsEnabled = "floatingRewardsEnabled"

    // MARK: - General

    static let language = "language"
}

struct GameHeader: View {

    var title: String = ""
    var showCredits = true
    var onBack: (() -> Void)? = nil

    var body: some View {

        HStack(spacing: 12) {

            if let onBack {

                Button(action: onBack) {

                    GameIconView(
                        id: "back",
                        gradientColors: Color.appGradientColors
                    )
                    .frame(width: 24, height: 24)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Back")
            }

            if !title.isEmpty {

                Text(title.uppercased())
                    .font(.headline)
                    .fontWeight(.heavy)
                    .italic()
                    .foregroundStyle(
                        LinearGradient(
                            colors: Color.appGradientColors,
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }

            Spacer()

            if showCredits {

                GameCreditView()
            }
        }
        .frame(minHeight: 44)
    }
}

#Preview {

    VStack(spacing: 24) {

        GameHeader()

        GameHeader(title: "Garage") {}

        GameHeader(title: "Select Mode") {}

        GameHeader(
            title: "Settings",
            showCredits: false
        ) {}
    }
    .padding()
    .preferredColorScheme(.dark)
}

struct GameFooter: View {
    private var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
            ?? "1.0"
    }

    var body: some View {
        Text("VERSION \(version)")
            .font(.caption2.monospaced())
            .foregroundStyle(.secondary)
    }
}
