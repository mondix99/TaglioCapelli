//
//  NearbyBarberService.swift
//  TaglioCapelli
//
//  Google Places Nearby Search → NearbyBarber models (not Firebase).
//

import Foundation

// MARK: - Service

final class NearbyBarberService {

    static let shared = NearbyBarberService()

    private let session: URLSession

    private init() {
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = 20
        session = URLSession(configuration: config)
    }

    // MARK: - Public

    /// Fetches nearby barber-type shops. Completion is called on the main queue.
    func fetchNearbyBarbers(
        latitude: Double,
        longitude: Double,
        radiusMeters: Int = 3000,
        completion: @escaping (_ barbers: [NearbyBarber], _ error: Error?) -> Void
    ) {
        guard let apiKey = Self.readAPIKey(), !apiKey.isEmpty else {
            DispatchQueue.main.async {
                completion([], NearbyBarberServiceError.missingAPIKey)
            }
            return
        }

        var components = URLComponents(string: "https://maps.googleapis.com/maps/api/place/nearbysearch/json")
        components?.queryItems = [
            URLQueryItem(name: "location", value: "\(latitude),\(longitude)"),
            URLQueryItem(name: "radius", value: "\(radiusMeters)"),
            URLQueryItem(name: "keyword", value: "barber"),
            URLQueryItem(name: "key", value: apiKey)
        ]

        guard let url = components?.url else {
            DispatchQueue.main.async {
                completion([], NearbyBarberServiceError.badURL)
            }
            return
        }

        let task = session.dataTask(with: url) { data, response, error in
            if let error = error {
                DispatchQueue.main.async { completion([], error) }
                return
            }

            if let http = response as? HTTPURLResponse, http.statusCode != 200 {
                let err = NSError(
                    domain: "NearbyBarberService",
                    code: http.statusCode,
                    userInfo: [NSLocalizedDescriptionKey: "HTTP \(http.statusCode)"]
                )
                DispatchQueue.main.async { completion([], err) }
                return
            }

            guard let data = data else {
                DispatchQueue.main.async {
                    completion([], NearbyBarberServiceError.noData)
                }
                return
            }

            do {
                let decoded = try JSONDecoder().decode(NearbyBarberResponse.self, from: data)
                let mapped = Self.mapResults(decoded.results, apiKey: apiKey)
                DispatchQueue.main.async {
                    if decoded.status == "OK" || decoded.status == "ZERO_RESULTS" {
                        completion(mapped, nil)
                    } else {
                        completion(
                            mapped,
                            NSError(
                                domain: "NearbyBarberService",
                                code: 1,
                                userInfo: [NSLocalizedDescriptionKey: "Places status: \(decoded.status)"]
                            )
                        )
                    }
                }
            } catch {
                DispatchQueue.main.async { completion([], error) }
            }
        }
        task.resume()
    }

    // MARK: - Mapping

    private static func mapResults(_ results: [NearbyPlaceResult], apiKey: String) -> [NearbyBarber] {
        results.compactMap { row -> NearbyBarber? in
            guard let geometry = row.geometry else { return nil }

            let lat = geometry.location.lat
            let lng = geometry.location.lng
            let address = row.vicinity ?? ""
            let photoRef = row.photos?.first?.photo_reference
            let imageURL: String?
            if let ref = photoRef, !ref.isEmpty {
                var photoComp = URLComponents(string: "https://maps.googleapis.com/maps/api/place/photo")
                photoComp?.queryItems = [
                    URLQueryItem(name: "maxwidth", value: "400"),
                    URLQueryItem(name: "photoreference", value: ref),
                    URLQueryItem(name: "key", value: apiKey)
                ]
                imageURL = photoComp?.url?.absoluteString
            } else {
                imageURL = nil
            }

            return NearbyBarber(
                id: row.place_id,
                name: row.name,
                address: address,
                rating: row.rating,
                latitude: lat,
                longitude: lng,
                imageURL: imageURL,
                distanceText: "—",
                phone: nil,
                website: nil
            )
        }
    }

    // MARK: - API key

    private static func readAPIKey() -> String? {
        Bundle.main.object(forInfoDictionaryKey: "GOOGLE_PLACES_API_KEY") as? String
    }
}

// MARK: - Errors

enum NearbyBarberServiceError: LocalizedError {
    case missingAPIKey
    case badURL
    case noData

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "Add GOOGLE_PLACES_API_KEY to Info.plist (Google Cloud Places API key)."
        case .badURL:
            return "Could not build Places URL."
        case .noData:
            return "Empty response from Places API."
        }
    }
}
