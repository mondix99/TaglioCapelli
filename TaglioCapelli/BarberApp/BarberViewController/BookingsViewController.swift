//
//  BookingsViewController.swift
//  TaglioCapelli
//

import UIKit
import FirebaseFirestore

// MARK: - Barber Bookings Screen

final class BookingsViewController: UIViewController {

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
        title                    = "Bookings"
        view.backgroundColor     = .systemBackground

        segmentedControl.setTitleTextAttributes(
            [.foregroundColor: UIColor.white],
            for: .normal
        )
        segmentedControl.setTitleTextAttributes(
            [.foregroundColor: UIColor.black, .font: UIFont.boldSystemFont(ofSize: 14)],
            for: .selected
        )

        tableView.backgroundColor        = .systemBackground
        tableView.separatorStyle         = .none
        tableView.showsVerticalScrollIndicator = false
        tableView.delegate               = self
        tableView.dataSource             = self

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

    private func filterBookings() {
        switch segmentedControl.selectedSegmentIndex {
        case 0:  filteredBookings = allBookings.filter { $0.status == .pending }
        case 1:  filteredBookings = allBookings.filter { $0.status == .confirmed }
        case 2:  filteredBookings = allBookings.filter { $0.status == .rejected }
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

// MARK: - UITableViewDelegate

extension BookingsViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let booking = filteredBookings[indexPath.row]
        return booking.status == .pending ? 220 : 160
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
