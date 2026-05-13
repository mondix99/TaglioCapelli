//
//  UserRole.swift
//  TaglioCapelli
//

import Foundation

/// Stored in Firestore under `users.role` as a string.
enum UserRole: String, Codable {
    case customer
    case barber
}
