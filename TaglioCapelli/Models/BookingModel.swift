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
        case .rejected: return "Cancelled"
        }
    }

    // MARK: - Appointment timing

    /// Combines stored `date` (`yyyy-MM-dd`) and `time` (`HH:mm`) for comparison with now.
    func appointmentDateTime() -> Date? {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        return formatter.date(from: "\(date) \(time)")
    }

    /// True when the appointment start is before the current moment.
    var isPastAppointment: Bool {
        guard let appointment = appointmentDateTime() else { return false }
        return appointment < Date()
    }

    // MARK: - Sorting helpers

    /// Sort upcoming bookings soonest-first (uses `Date`, not string comparison).
    static func sortedUpcomingAscending(_ bookings: [BookingModel]) -> [BookingModel] {
        bookings.sorted { lhs, rhs in
            let left  = lhs.appointmentDateTime() ?? .distantFuture
            let right = rhs.appointmentDateTime() ?? .distantFuture
            return left < right
        }
    }

    /// Sort past bookings most-recent-first.
    static func sortedPastDescending(_ bookings: [BookingModel]) -> [BookingModel] {
        bookings.sorted { lhs, rhs in
            let left  = lhs.appointmentDateTime() ?? .distantPast
            let right = rhs.appointmentDateTime() ?? .distantPast
            return left > right
        }
    }
}
