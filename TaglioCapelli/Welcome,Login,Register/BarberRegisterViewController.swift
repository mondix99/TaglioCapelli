//
//  BarberRegisterViewController.swift
//  TaglioCapelli
//

import UIKit

final class BarberRegisterViewController: UIViewController {

    @IBOutlet weak var nameTF: UITextField!
    @IBOutlet weak var emailTF: UITextField!
    @IBOutlet weak var passwordTF: UITextField!
    @IBOutlet weak var shopNameTF: UITextField!
    @IBOutlet weak var locationTF: UITextField!

    override func viewDidLoad() {
        super.viewDidLoad()
    }

    @IBAction func createAccountTapped(_ sender: UIButton) {
        guard let name = nameTF.text?.trimmingCharacters(in: .whitespaces),
              !name.isEmpty,
              let email = emailTF.text?.trimmingCharacters(in: .whitespaces),
              !email.isEmpty,
              let password = passwordTF.text,
              !password.isEmpty,
              let shop = shopNameTF.text?.trimmingCharacters(in: .whitespaces),
              !shop.isEmpty
        else {
            showAlert(title: "Missing Information", message: "Please complete all required fields.")
            return
        }

        if !email.contains("@") {
            showAlert(title: "Invalid Email", message: "Please enter a valid email.")
            return
        }

        if password.count < 6 {
            showAlert(title: "Weak Password", message: "Password should be at least 6 characters.")
            return
        }

        AuthService.shared.registerBarber(
            name: name,
            email: email,
            password: password,
            shopName: shop
        ) { success in
            if success {
                self.showSuccessAlert()
            } else {
                self.showAlert(
                    title: "Registration Failed",
                    message: "Something went wrong. Try again."
                )
            }
        }
    }

    private func showSuccessAlert() {
        let alert = UIAlertController(
            title: "Account Created",
            message: "You can sign in with your email and password.",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Go To Login", style: .default) { _ in
            self.goToLogin()
        })

        present(alert, animated: true)
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    private func goToLogin() {
        guard let vc = storyboard?.instantiateViewController(withIdentifier: "LoginViewController") as? LoginViewController else {
            return
        }
        vc.selectedRole = .barber
        navigationController?.setViewControllers([vc], animated: true)
    }
}
