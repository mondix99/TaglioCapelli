//
//  BookingsViewController.swift
//  TaglioCapelli
//

import UIKit
import FirebaseFirestore

// MARK: - Barber Bookings Screen

final class BookingsViewController: UIViewController, UITableViewDelegate {

    // MARK: - IBOutlets
    // Connected to the "Bookings" scene in Main.storyboard.

    @IBOutlet weak var segmentedControl: UISegmentedControl!
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var tableView: UITableView!

    // MARK: - State

    private var allBookings: [BookingModel] = []
    private var filteredBookings: [BookingModel] = []
    private var bookingsListener: ListenerRegistration?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        attachListener()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        bookingsListener?.remove()
        bookingsListener = nil
    }

    deinit {
        bookingsListener?.remove()
    }

    // MARK: - Setup

    private func setupUI() {
        title                = "Bookings"
        view.backgroundColor = .systemBackground

        // Segment titles: readable in light and dark mode.
        segmentedControl.setTitleTextAttributes(
            [.foregroundColor: UIColor.secondaryLabel],
            for: .normal
        )
        segmentedControl.setTitleTextAttributes(
            [.foregroundColor: UIColor.label, .font: UIFont.boldSystemFont(ofSize: 14)],
            for: .selected
        )
        segmentedControl.backgroundColor = .secondarySystemBackground
        segmentedControl.superview?.backgroundColor = .secondarySystemBackground

        headerLabel.textColor = .label
        headerLabel.font      = UIFont.boldSystemFont(ofSize: 17)

        tableView.backgroundColor              = .systemBackground
        tableView.separatorStyle               = .none
        tableView.showsVerticalScrollIndicator = false
        tableView.delegate                     = self
        tableView.dataSource                   = self
        tableView.rowHeight                    = UITableView.automaticDimension
        tableView.estimatedRowHeight           = 180

        updateHeaderLabel()
    }

    private func attachListener() {
        guard let uid = AuthService.shared.currentFirebaseUID() else { return }

        bookingsListener?.remove()
        bookingsListener = BookingService.shared.listenForBarberBookings(barberId: uid) { [weak self] bookings in
            self?.allBookings = bookings
            self?.filterBookings()
        }
    }

    // MARK: - Filtering

    /// Upcoming pending appointments only (not in history yet).
    private var pendingBookings: [BookingModel] {
        let upcoming = allBookings.filter { $0.status == .pending && !$0.isPastAppointment }
        return BookingModel.sortedUpcomingAscending(upcoming)
    }

    /// Upcoming confirmed appointments only.
    private var confirmedBookings: [BookingModel] {
        let upcoming = allBookings.filter { $0.status == .confirmed && !$0.isPastAppointment }
        return BookingModel.sortedUpcomingAscending(upcoming)
    }

    /// Past appointments only; badge keeps original status styling in the cell.
    private var historyBookings: [BookingModel] {
        let past = allBookings.filter { $0.isPastAppointment }
        return BookingModel.sortedPastDescending(past)
    }

    private func filterBookings() {
        switch segmentedControl.selectedSegmentIndex {
        case 0:  filteredBookings = pendingBookings
        case 1:  filteredBookings = confirmedBookings
        case 2:  filteredBookings = historyBookings
        default: filteredBookings = allBookings
        }
        tableView.reloadData()
    }

    private func updateHeaderLabel() {
        switch segmentedControl.selectedSegmentIndex {
        case 0:  headerLabel.text = "Pending Bookings"
        case 1:  headerLabel.text = "Confirmed Bookings"
        case 2:  headerLabel.text = "Booking History"
        default: headerLabel.text = "Bookings"
        }
    }

    // MARK: - IBActions

    @IBAction func segmentChanged(_ sender: UISegmentedControl) {
        updateHeaderLabel()
        filterBookings()
    }
}

// MARK: - UITableViewDataSource

extension BookingsViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        filteredBookings.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        // The prototype cell with identifier "BookingsCell" and class BarberBookingsCell
        // is defined in the storyboard. If this cast fails, check:
        //   1. Prototype cell reuseIdentifier == "BookingsCell"
        //   2. Prototype cell Custom Class    == BarberBookingsCell
        //   3. Prototype cell Module          == TaglioCapelli
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: "BookingsCell",
            for: indexPath
        ) as? BarberBookingsCell else {
            assertionFailure("Expected BarberBookingsCell for identifier 'BookingsCell'. Check storyboard.")
            return UITableViewCell()
        }

        let booking = filteredBookings[indexPath.row]
        cell.configure(with: booking)
        cell.delegate = self

        return cell
    }
}

// MARK: - BookingCellDelegate

extension BookingsViewController: BookingCellDelegate {

    func didTapAccept(for booking: BookingModel) {
        BookingService.shared.confirmBooking(bookingId: booking.bookingId) { error in
            if let error = error {
                print("Accept error: \(error.localizedDescription)")
            }
        }
    }

    func didTapReject(for booking: BookingModel) {
        BookingService.shared.rejectBooking(bookingId: booking.bookingId) { error in
            if let error = error {
                print("Reject error: \(error.localizedDescription)")
            }
        }
    }
}
