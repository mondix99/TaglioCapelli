//
//  BarberDashboardViewController.swift
//  TaglioCapelli
//

import UIKit
import FirebaseFirestore

// MARK: - Barber Home Dashboard

final class BarberDashboardViewController: UIViewController {

    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var shopLabel: UILabel!
    @IBOutlet weak var pendingLabel: UILabel!
    @IBOutlet weak var bookingsLabel: UILabel!
    @IBOutlet weak var photosLabel: UILabel!
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var tableView: UITableView!

    private var allBookings: [BookingModel] = []
    private var bookingsListener: ListenerRegistration?
    private var isShopOpen = true

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadProfileHeader()
        attachBookingsListener()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        bookingsListener?.remove()
        bookingsListener = nil
    }

    deinit {
        bookingsListener?.remove()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let side = profileImageView.frame.height
        if side > 0 {
            profileImageView.layer.cornerRadius = side / 2
        }
    }

    // MARK: - Data Loading

    private func loadProfileHeader() {
        AuthService.shared.fetchCurrentUser { [weak self] user in
            guard let self = self else { return }
            self.nameLabel.text = user?.name ?? ""
            self.shopLabel.text = user?.shopName ?? ""
            self.profileImageView.image = UIImage(systemName: "person.circle.fill")
            self.profileImageView.tintColor = .secondaryLabel
            self.profileImageView.clipsToBounds = true

            if let urlString = user?.imageURL,
               !urlString.isEmpty,
               let url = URL(string: urlString) {
                URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
                    guard let data = data, let image = UIImage(data: data) else { return }
                    DispatchQueue.main.async {
                        self?.profileImageView.image = image
                    }
                }.resume()
            }
        }
    }

    private func attachBookingsListener() {
        guard let uid = AuthService.shared.currentFirebaseUID() else { return }

        bookingsListener?.remove()
        bookingsListener = BookingService.shared.listenForBarberBookings(barberId: uid) { [weak self] bookings in
            self?.allBookings = bookings
            self?.refreshSummaryLabels()
            self?.tableView.reloadData()
        }
    }

    private func refreshSummaryLabels() {
        let pending = allBookings.filter { $0.status == .pending }.count
        let today = allBookings.filter { isTodayBookingDate($0.date) && $0.status == .confirmed }.count

        pendingLabel.text = "\(pending)"
        bookingsLabel.text = "\(today)"
        photosLabel.text = "\(MockData.portfolioPlaceholderCount)"
    }

    private func isTodayBookingDate(_ dateString: String) -> Bool {
        let parser = DateFormatter()
        parser.locale = Locale(identifier: "en_US_POSIX")
        parser.dateFormat = "yyyy-MM-dd"
        guard let date = parser.date(from: dateString) else { return false }
        return Calendar.current.isDateInToday(date)
    }

    /// Latest pending bookings (newest first), limited to two rows on the dashboard.
    private func dashboardRequests() -> [BookingModel] {
        let pending = allBookings.filter { $0.status == .pending }
        return Array(pending.prefix(2))
    }

    // MARK: - IBActions

    @IBAction func changeStatusTapped(_ sender: UIButton) {
        isShopOpen.toggle()
    }

    @IBAction func addPhotoTapped(_ sender: UIButton) {
        print("Add Portfolio tapped")
    }

    @IBAction func editServicesTapped(_ sender: UIButton) {
        print("Shop Settings tapped")
    }

    @IBAction func updateProfileTapped(_ sender: UIButton) {
        print("Update Profile tapped")
    }
}

// MARK: - UITableView

extension BarberDashboardViewController: UITableViewDelegate, UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        dashboardRequests().count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: "BarberDashboardCell",
            for: indexPath
        ) as? BarberDashboardBookingCell else {
            return UITableViewCell()
        }

        let booking = dashboardRequests()[indexPath.row]
        cell.configure(booking: booking)
        cell.delegate = self

        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        100
    }
}

// MARK: - BarberDashboardBookingCellDelegate

extension BarberDashboardViewController: BarberDashboardBookingCellDelegate {

    func barberDashboardCell(_ cell: BarberDashboardBookingCell, didChoose booking: BookingModel, accept: Bool) {
        if accept {
            BookingService.shared.confirmBooking(bookingId: booking.bookingId) { error in
                if let error = error { print("Accept error: \(error.localizedDescription)") }
            }
        } else {
            BookingService.shared.rejectBooking(bookingId: booking.bookingId) { error in
                if let error = error { print("Reject error: \(error.localizedDescription)") }
            }
        }
    }
}
