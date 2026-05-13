//
//  profilePage.swift
//  TaglioCapelli
//

import UIKit

final class profilePage: UIViewController {

    @IBOutlet weak var darkModeSwitch: UISwitch!

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        let isDark = UserDefaults.standard.bool(forKey: "darkMode")
        darkModeSwitch.isOn = isDark
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        applyTheme()
    }

    // MARK: - Actions

    @IBAction func darkModeChanged(_ sender: UISwitch) {
        UserDefaults.standard.set(sender.isOn, forKey: "darkMode")
        applyTheme()
    }

    @IBAction func signOutTapped(_ sender: UIButton) {
        AuthService.shared.logout()

        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let welcomeVC = storyboard.instantiateViewController(withIdentifier: "WelcomeViewController")
        let nav = UINavigationController(rootViewController: welcomeVC)

        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else { return }

        window.rootViewController = nav
        window.makeKeyAndVisible()
    }

    // MARK: - Theme

    private func applyTheme() {
        let isDark = UserDefaults.standard.bool(forKey: "darkMode")
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else { return }
        window.overrideUserInterfaceStyle = isDark ? .dark : .light
    }
}
