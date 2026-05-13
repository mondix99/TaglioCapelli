//
//  CustomerRegisterViewController.swift
//  TaglioCapelli
//

import UIKit

final class CustomerRegisterViewController: UIViewController {

    @IBOutlet weak var nameTF: UITextField!
    @IBOutlet weak var emailTF: UITextField!
    @IBOutlet weak var passwordTF: UITextField!

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
    }

    // MARK: - Actions

    @IBAction func createAccountTapped(_ sender: UIButton) {
        guard let name = nameTF.text?.trimmingCharacters(in: .whitespaces),
              !name.isEmpty,
              let email = emailTF.text?.trimmingCharacters(in: .whitespaces),
              !email.isEmpty,
              let password = passwordTF.text,
              !password.isEmpty else {
            showAlert(title: "Missing Info", message: "Please fill in all fields.")
            return
        }

        AuthService.shared.registerCustomer(name: name, email: email, password: password) { success in
            if success {
                self.showSuccessAlert()
            } else {
                self.showAlert(title: "Registration Failed", message: "Something went wrong. Try again.")
            }
        }
    }

    @IBAction func goToLoginTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }

    // MARK: - Alerts

    private func showSuccessAlert() {
        let alert = UIAlertController(
            title: "Account Created",
            message: "You can now sign in with your email and password.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Go to Login", style: .default) { _ in
            self.navigationController?.popViewController(animated: true)
        })
        present(alert, animated: true)
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
