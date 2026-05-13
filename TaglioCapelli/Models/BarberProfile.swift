//
//  BarberProfile.swift
//  TaglioCapelli
//

import Foundation

/// Barber row from `users` where `role` is `barber`.
struct BarberProfile: Codable {
    let uid: String
    let name: String
    let shopName: String
    let imageURL: String?
}
