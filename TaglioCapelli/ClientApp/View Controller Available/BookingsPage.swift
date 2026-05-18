//
//  BookingsPage.swift
//  TaglioCapelli
//

import UIKit
import FirebaseFirestore

// MARK: - Customer Bookings

final class BookingsPage: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var bookTableView: UITableView!

    // MARK: - Properties

    private var bookings: [BookingModel] = []
    private var listener: ListenerRegistration?

    private enum Section: Int, CaseIterable {
        case pending = 0
        case confirmed = 1
        case history = 2

        var title: String {
            switch self {
            case .pending:   return "Pending"
            case .confirmed: return "Confirmed"
            case .history:   return "History"
            }
        }
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        bookTableView.delegate   = self
        bookTableView.dataSource = self
        bookTableView.separatorStyle = .none
        bookTableView.backgroundColor = .systemGroupedBackground

        bookTableView.rowHeight          = UITableView.automaticDimension
        bookTableView.estimatedRowHeight = 200
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        attachListener()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        listener?.remove()
        listener = nil
    }

    deinit {
        listener?.remove()
    }

    // MARK: - Data

    private func attachListener() {
        guard let uid = AuthService.shared.currentFirebaseUID() else { return }

        listener?.remove()
        listener = BookingService.shared.listenForCustomerBookings(customerId: uid) { [weak self] bookings in
            self?.bookings = bookings
            self?.bookTableView.reloadData()
        }
    }

    // MARK: - Filtering

    private var pendingBookings: [BookingModel] {
        let upcoming = bookings.filter { $0.status == .pending && !$0.isPastAppointment }
        return BookingModel.sortedUpcomingAscending(upcoming)
    }

    private var confirmedBookings: [BookingModel] {
        let upcoming = bookings.filter { $0.status == .confirmed && !$0.isPastAppointment }
        return BookingModel.sortedUpcomingAscending(upcoming)
    }

    private var historyBookings: [BookingModel] {
        let past = bookings.filter { $0.isPastAppointment }
        return BookingModel.sortedPastDescending(past)
    }

    private func bookings(for section: Section) -> [BookingModel] {
        switch section {
        case .pending:   return pendingBookings
        case .confirmed: return confirmedBookings
        case .history:   return historyBookings
        }
    }

    private func bookingModel(at indexPath: IndexPath) -> BookingModel? {
        guard let section = Section(rawValue: indexPath.section) else { return nil }
        let rows = bookings(for: section)
        guard indexPath.row < rows.count else { return nil }
        return rows[indexPath.row]
    }

    // MARK: - Actions

    private func confirmCancellation(of booking: BookingModel) {
        let alert = UIAlertController(
            title: "Cancel Booking",
            message: "Are you sure you want to cancel your appointment with \(booking.barberName)?",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Cancel Booking", style: .destructive) { _ in
            BookingService.shared.deletePendingBooking(bookingId: booking.bookingId) { error in
                if let error = error {
                    print("Cancel error: \(error.localizedDescription)")
                }
            }
        })
        alert.addAction(UIAlertAction(title: "Keep", style: .cancel))
        present(alert, animated: true)
    }
}

// MARK: - UITableView

extension BookingsPage: UITableViewDataSource, UITableViewDelegate {

    func numberOfSections(in tableView: UITableView) -> Int {
        Section.allCases.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        guard let sec = Section(rawValue: section) else { return 0 }
        return bookings(for: sec).count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        guard let sec = Section(rawValue: section) else { return nil }
        return bookings(for: sec).isEmpty ? nil : sec.title
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: "BookingCell",
            for: indexPath
        ) as? CustomerBookingCell else {
            assertionFailure("Expected CustomerBookingCell for identifier 'BookingCell'.")
            return UITableViewCell()
        }

        guard let booking = bookingModel(at: indexPath) else {
            return UITableViewCell()
        }

        cell.configure(booking: booking)
        cell.onCancel = { [weak self] in
            guard let self = self, booking.status == .pending, !booking.isPastAppointment else { return }
            self.confirmCancellation(of: booking)
        }

        return cell
    }
}
