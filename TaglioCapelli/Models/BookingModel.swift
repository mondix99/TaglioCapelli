//
//  BookingModel.swift
//  TaglioCapelli
//

import Foundation

/// Matches Firestore `bookings` documents (flat fields).
struct BookingModel: Codable {

    let bookingId: String
    let barberId: String
    let customerId: String
    let customerName: String
    let barberName: String

    /// Stored as `yyyy-MM-dd` for stable sorting and display.
    let date: String
    let time: String
    var status: BookingStatus

    /// From Firestore `createdAt`; used for ordering lists (optional for older docs).
    let createdAt: Date?

    // MARK: - Display helpers

    func formattedDateDisplay() -> String {
        let parser = DateFormatter()
        parser.locale = Locale(identifier: "en_US_POSIX")
        parser.dateFormat = "yyyy-MM-dd"
        guard let d = parser.date(from: date) else { return date }

        let out = DateFormatter()
        out.dateStyle = .medium
        out.timeStyle = .none
        return out.string(from: d)
    }

    func statusDisplayText() -> String {
        switch status {
        case .pending: return "Pending"
        case .confirmed: return "Confirmed"
        case .rejected: return "Rejected"
        }
    }
}
