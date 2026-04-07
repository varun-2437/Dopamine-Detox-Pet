import ManagedSettings
import ManagedSettingsUI
import UIKit

final class DopamineDetoxPetShieldConfigurationExtension: ShieldConfigurationDataSource {
    override func configuration(shielding application: Application) -> ShieldConfiguration {
        ShieldConfiguration(
            backgroundBlurStyle: .systemUltraThinMaterialDark,
            backgroundColor: UIColor(red: 0.12, green: 0.16, blue: 0.23, alpha: 0.92),
            icon: UIImage(systemName: "pawprint.fill"),
            title: ShieldConfiguration.Label(text: "Your pet needs a break", color: .white),
            subtitle: ShieldConfiguration.Label(text: "Close the app and give your streak a chance to recover.", color: .systemGray5),
            primaryButtonLabel: ShieldConfiguration.Label(text: "Stay Offline", color: .white),
            primaryButtonBackgroundColor: UIColor(red: 0.29, green: 0.65, blue: 0.39, alpha: 1),
            secondaryButtonLabel: ShieldConfiguration.Label(text: "Ignore", color: .systemGray4)
        )
    }
}
