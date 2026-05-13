//
//  NearbyBarber.swift
//  TaglioCapelli
//
//  Public nearby shop from Places API (not Firebase).
//

import Foundation

// MARK: - Nearby Barber (API)

struct NearbyBarber: Equatable {

    let id: String
    let name: String
    let address: String
    let rating: Double?
    let latitude: Double
    let longitude: Double

    /// Full Places Photo URL, or nil if no photo reference.
    let imageURL: String?

    /// Shown in lists; updated after location is known.
    var distanceText: String

    let phone: String?
    let website: String?

    init(
        id: String,
        name: String,
        address: String,
        rating: Double?,
        latitude: Double,
        longitude: Double,
        imageURL: String?,
        distanceText: String = "—",
        phone: String? = nil,
        website: String? = nil
    ) {
        self.id = id
        self.name = name
        self.address = address
        self.rating = rating
        self.latitude = latitude
        self.longitude = longitude
        self.imageURL = imageURL
        self.distanceText = distanceText
        self.phone = phone
        self.website = website
    }
}
