//
//  NearbyBarberResponse.swift
//  TaglioCapelli
//
//  Google Places Nearby Search JSON (subset).
//

import Foundation

// MARK: - API envelope

struct NearbyBarberResponse: Decodable {
    let status: String
    let results: [NearbyPlaceResult]
}

// MARK: - One place row

struct NearbyPlaceResult: Decodable {
    let name: String
    let rating: Double?
    let vicinity: String?
    let place_id: String
    let photos: [NearbyPlacePhoto]?
    let geometry: NearbyPlaceGeometry?
}

struct NearbyPlacePhoto: Decodable {
    let photo_reference: String
}

struct NearbyPlaceGeometry: Decodable {
    let location: NearbyPlaceLocation
}

struct NearbyPlaceLocation: Decodable {
    let lat: Double
    let lng: Double
}
