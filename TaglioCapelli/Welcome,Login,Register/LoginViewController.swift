//
//  LoginViewController.swift
//  TaglioCapelli
//

import UIKit

final class LoginViewController: UIViewController {

    var selectedRole: UserRole?

    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
    }

    // MARK: - Actions

    @IBAction func loginTapped(_ sender: UIButton) {
        guard let email = emailTextField.text?
            .trimmingCharacters(in: .whitespaces),
              !email.isEmpty,
              let password = passwordTextField.text,
              !password.isEmpty else {
            showAlert(title: "Missing Info", message: "Please enter email and password.")
            return
        }

        AuthService.shared.login(email: email, password: password) { success, roleString in
            if success {
                if let expected = self.selectedRole,
                   roleString != expected.rawValue {
                    AuthService.shared.logout()
                    let message: String
                    if roleString == UserRole.barber.rawValue {
                        message = "This account is registered as a barber. Please choose Barber on the welcome screen and try again."
                    } else if roleString == UserRole.customer.rawValue {
                        message = "This account is registered as a customer. Please choose Customer on the welcome screen and try again."
                    } else {
                        message = "This account does not match the role you selected."
                    }
                    self.showAlert(title: "Wrong Role", message: message)
                    return
                }

                if roleString == UserRole.barber.rawValue {
                    self.goToBarberApp()
                } else if roleString == UserRole.customer.rawValue {
                    self.goToCustomerApp()
                } else {
                    self.showAlert(title: "Login Failed", message: "Unknown account role.")
                }
            } else {
                self.showAlert(title: "Login Failed", message: "Wrong email or password.")
            }
        }
    }

    @IBAction func registerTapped(_ sender: UIButton) {
        if selectedRole == .customer {
            goToCustomerRegister()
        } else if selectedRole == .barber {
            goToBarberRegister()
        } else {
            goToCustomerRegister()
        }
    }

    // MARK: - Navigation

    private func goToCustomerApp() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let tabBar = storyboard.instantiateViewController(withIdentifier: "CustomerTabBarController") as? UITabBarController else {
            return
        }
        setRootViewController(tabBar)
    }

    private func goToBarberApp() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let tabBar = storyboard.instantiateViewController(withIdentifier: "BarberTabBarController") as? UITabBarController else {
            return
        }
        setRootViewController(tabBar)
    }

    private func setRootViewController(_ vc: UIViewController) {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else { return }
        window.rootViewController = vc
        window.makeKeyAndVisible()
    }

    private func goToCustomerRegister() {
        guard let vc = storyboard?.instantiateViewController(withIdentifier: "CustomerRegisterVC") as? CustomerRegisterViewController else {
            return
        }
        navigationController?.pushViewController(vc, animated: true)
    }

    private func goToBarberRegister() {
        guard let vc = storyboard?.instantiateViewController(withIdentifier: "BarberRegisterVC") as? BarberRegisterViewController else {
            return
        }
        navigationController?.pushViewController(vc, animated: true)
    }

    // MARK: - Alert

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
