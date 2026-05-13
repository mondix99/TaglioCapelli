//
//  AuthenticatedUser.swift
//  TaglioCapelli
//

import Foundation

/// Parsed document from `users/{uid}` after login.
struct AuthenticatedUser {
    let uid: String
    let email: String
    let name: String
    let role: UserRole
    let shopName: String?
    let imageURL: String?
}
