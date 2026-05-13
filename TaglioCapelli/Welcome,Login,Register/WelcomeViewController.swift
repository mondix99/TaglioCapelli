//
//  WelcomeViewController.swift
//  TaglioCapelli
//
//  Created by IFTS 24 on 23/04/26.
//

import UIKit

class WelcomeViewController: UIViewController {
    
    var selectedRole: UserRole?
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
    }
    

    
    @IBAction func customerTapped(_ sender: UIButton) {
        print("customer tapped")
        goToLogin(role: .customer)
    }
    
    @IBAction func barberTapped(_ sender: UIButton) {
        goToLogin(role: .barber)
    }
    
    func goToLogin(role: UserRole) {
        
        let vc = storyboard?.instantiateViewController(withIdentifier: "LoginViewController") as! LoginViewController
        
        vc.selectedRole = role
        navigationController?.pushViewController(vc, animated: true)
    }


    
}
