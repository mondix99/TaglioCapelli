//
//  BookingService.swift
//  TaglioCapelli
//

import Foundation
import FirebaseFirestore

// MARK: - Booking Service

final class BookingService {

    static let shared = BookingService()

    private let db = Firestore.firestore()

    private init() {}

    private var bookingsCollection: CollectionReference {
        db.collection("bookings")
    }

    private func runOnMain(_ block: @escaping () -> Void) {
        if Thread.isMainThread {
            block()
        } else {
            DispatchQueue.main.async(execute: block)
        }
    }

    // MARK: - Create Booking (with duplicate prevention)

    /// Creates a booking in Firestore only if no pending/confirmed booking exists
    /// for the same barber, date, and time slot.
    /// Note: Firestore may require a composite index on (`barberId`, `date`, `time`) for this query.
    func createBooking(
        _ booking: BookingModel,
        completion: @escaping (_ success: Bool, _ isDuplicate: Bool, _ error: Error?) -> Void
    ) {
        bookingsCollection
            .whereField("barberId", isEqualTo: booking.barberId)
            .whereField("date", isEqualTo: booking.date)
            .whereField("time", isEqualTo: booking.time)
            .getDocuments { snapshot, error in

                if let error = error {
                    self.runOnMain { completion(false, false, error) }
                    return
                }

                let existingDocs = snapshot?.documents ?? []
                let hasConflict = existingDocs.contains { doc in
                    let statusRaw = doc.data()["status"] as? String ?? ""
                    return statusRaw == BookingStatus.pending.rawValue
                        || statusRaw == BookingStatus.confirmed.rawValue
                }

                if hasConflict {
                    self.runOnMain { completion(false, true, nil) }
                    return
                }

                let data: [String: Any] = [
                    "bookingId": booking.bookingId,
                    "barberId": booking.barberId,
                    "customerId": booking.customerId,
                    "customerName": booking.customerName,
                    "barberName": booking.barberName,
                    "date": booking.date,
                    "time": booking.time,
                    "status": booking.status.rawValue,
                    "createdAt": FieldValue.serverTimestamp()
                ]

                self.bookingsCollection.document(booking.bookingId).setData(data) { error in
                    if let error = error {
                        self.runOnMain { completion(false, false, error) }
                    } else {
                        self.runOnMain { completion(true, false, nil) }
                    }
                }
            }
    }

    /// Removes a pending booking the customer no longer wants (document delete).
    func deletePendingBooking(bookingId: String, completion: @escaping (Error?) -> Void) {
        bookingsCollection.document(bookingId).delete { error in
            self.runOnMain { completion(error) }
        }
    }

    // MARK: - Listeners (callbacks on main queue)

    func listenForBarberBookings(
        barberId: String,
        completion: @escaping ([BookingModel]) -> Void
    ) -> ListenerRegistration {
        bookingsCollection
            .whereField("barberId", isEqualTo: barberId)
            .addSnapshotListener { snapshot, _ in
                guard let documents = snapshot?.documents else {
                    self.runOnMain { completion([]) }
                    return
                }
                let bookings = documents
                    .compactMap { Self.booking(from: $0) }
                    .sorted { ($0.createdAt ?? .distantPast) > ($1.createdAt ?? .distantPast) }
                self.runOnMain { completion(bookings) }
            }
    }

    func listenForCustomerBookings(
        customerId: String,
        completion: @escaping ([BookingModel]) -> Void
    ) -> ListenerRegistration {
        bookingsCollection
            .whereField("customerId", isEqualTo: customerId)
            .addSnapshotListener { snapshot, _ in
                guard let documents = snapshot?.documents else {
                    self.runOnMain { completion([]) }
                    return
                }
                let bookings = documents
                    .compactMap { Self.booking(from: $0) }
                    .sorted { ($0.createdAt ?? .distantPast) > ($1.createdAt ?? .distantPast) }
                self.runOnMain { completion(bookings) }
            }
    }

    // MARK: - Updates

    func confirmBooking(bookingId: String, completion: @escaping (Error?) -> Void) {
        bookingsCollection.document(bookingId).updateData(
            ["status": BookingStatus.confirmed.rawValue]
        ) { error in
            self.runOnMain { completion(error) }
        }
    }

    func rejectBooking(bookingId: String, completion: @escaping (Error?) -> Void) {
        bookingsCollection.document(bookingId).updateData(
            ["status": BookingStatus.rejected.rawValue]
        ) { error in
            self.runOnMain { completion(error) }
        }
    }

    // MARK: - Parsing

    private static func booking(from document: QueryDocumentSnapshot) -> BookingModel? {
        let data = document.data()
        let id = data["bookingId"] as? String ?? document.documentID

        guard let barberId = data["barberId"] as? String,
              let customerId = data["customerId"] as? String,
              let customerName = data["customerName"] as? String,
              let barberName = data["barberName"] as? String,
              let date = data["date"] as? String,
              let time = data["time"] as? String,
              let statusRaw = data["status"] as? String,
              let status = BookingStatus(rawValue: statusRaw) else {
            return nil
        }

        var createdAt: Date?
        if let timestamp = data["createdAt"] as? Timestamp {
            createdAt = timestamp.dateValue()
        }

        return BookingModel(
            bookingId: id,
            barberId: barberId,
            customerId: customerId,
            customerName: customerName,
            barberName: barberName,
            date: date,
            time: time,
            status: status,
            createdAt: createdAt
        )
    }
}
