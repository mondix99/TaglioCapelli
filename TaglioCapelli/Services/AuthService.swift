//
//  AuthService.swift
//  TaglioCapelli
//

import Foundation
import FirebaseAuth
import FirebaseFirestore

// MARK: - Auth Service

final class AuthService {

    static let shared = AuthService()

    private let auth = Auth.auth()
    private let db = Firestore.firestore()

    private init() {}

    private func runOnMain(_ block: @escaping () -> Void) {
        if Thread.isMainThread {
            block()
        } else {
            DispatchQueue.main.async(execute: block)
        }
    }

    // MARK: - Registration

    func registerCustomer(
        name: String,
        email: String,
        password: String,
        completion: @escaping (Bool) -> Void
    ) {
        auth.createUser(withEmail: email, password: password) { result, error in
            guard let result = result, error == nil else {
                self.runOnMain { completion(false) }
                return
            }

            let uid = result.user.uid
            self.db.collection("users").document(uid).setData([
                "uid": uid,
                "name": name,
                "email": email,
                "role": UserRole.customer.rawValue,
                "shopName": "",
                "imageURL": ""
            ]) { err in
                self.runOnMain { completion(err == nil) }
            }
        }
    }

    func registerBarber(
        name: String,
        email: String,
        password: String,
        shopName: String,
        completion: @escaping (Bool) -> Void
    ) {
        auth.createUser(withEmail: email, password: password) { result, error in
            guard let result = result, error == nil else {
                self.runOnMain { completion(false) }
                return
            }

            let uid = result.user.uid
            self.db.collection("users").document(uid).setData([
                "uid": uid,
                "name": name,
                "email": email,
                "role": UserRole.barber.rawValue,
                "shopName": shopName,
                "imageURL": ""
            ]) { err in
                self.runOnMain { completion(err == nil) }
            }
        }
    }

    // MARK: - Login / Logout

    func login(
        email: String,
        password: String,
        completion: @escaping (_ success: Bool, _ roleOrReason: String) -> Void
    ) {
        auth.signIn(withEmail: email, password: password) { result, error in
            guard let result = result, error == nil else {
                self.runOnMain { completion(false, "") }
                return
            }

            let uid = result.user.uid
            self.db.collection("users").document(uid).getDocument { snapshot, _ in
                guard let data = snapshot?.data(),
                      let roleString = data["role"] as? String else {
                    self.runOnMain { completion(false, "") }
                    return
                }

                self.runOnMain { completion(true, roleString) }
            }
        }
    }

    func logout() {
        try? auth.signOut()
    }

    // MARK: - Current User

    func currentFirebaseUID() -> String? {
        auth.currentUser?.uid
    }

    func fetchCurrentUser(completion: @escaping (AuthenticatedUser?) -> Void) {
        guard let uid = auth.currentUser?.uid else {
            runOnMain { completion(nil) }
            return
        }

        db.collection("users").document(uid).getDocument { snapshot, _ in
            guard let data = snapshot?.data(),
                  let roleString = data["role"] as? String,
                  let role = UserRole(rawValue: roleString) else {
                self.runOnMain { completion(nil) }
                return
            }

            let user = AuthenticatedUser(
                uid: uid,
                email: data["email"] as? String ?? "",
                name: data["name"] as? String ?? "",
                role: role,
                shopName: data["shopName"] as? String,
                imageURL: data["imageURL"] as? String
            )
            self.runOnMain { completion(user) }
        }
    }

    // MARK: - Barbers List (customers)

    /// Real-time list of barbers from Firestore `users`. Completion is always called on the main queue.
    func listenBarbers(completion: @escaping ([BarberProfile]) -> Void) -> ListenerRegistration {
        db.collection("users")
            .whereField("role", isEqualTo: UserRole.barber.rawValue)
            .addSnapshotListener { snapshot, _ in
                guard let documents = snapshot?.documents else {
                    self.runOnMain { completion([]) }
                    return
                }

                let barbers: [BarberProfile] = documents.compactMap { doc in
                    let data = doc.data()
                    let uid = data["uid"] as? String ?? doc.documentID
                    let name = data["name"] as? String ?? "Barber"
                    let shop = data["shopName"] as? String ?? ""
                    let imageURL = data["imageURL"] as? String
                    let emptyImage = imageURL ?? ""
                    return BarberProfile(
                        uid: uid,
                        name: name,
                        shopName: shop,
                        imageURL: emptyImage.isEmpty ? nil : imageURL
                    )
                }

                self.runOnMain { completion(barbers) }
            }
    }
}
