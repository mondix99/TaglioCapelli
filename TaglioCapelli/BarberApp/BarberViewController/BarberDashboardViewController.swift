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
    private var dashboardTableHeightConstraint: NSLayoutConstraint?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.backgroundColor = .systemBackground
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 170
        tableView.isScrollEnabled = false

        dashboardTableHeightConstraint = tableView.constraints.first { $0.firstAttribute == .height }
        applyReadableTextColors()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let side = profileImageView.frame.height
        if side > 0 {
            profileImageView.layer.cornerRadius = side / 2
        }
        styleEmbeddedLabels()
    }

    /// Semantic text colors for dashboard header and summary (dark-mode safe).
    private func applyReadableTextColors() {
        nameLabel.textColor     = .label
        shopLabel.textColor     = .secondaryLabel
        pendingLabel.textColor  = .label
        bookingsLabel.textColor = .label
        photosLabel.textColor   = .label
    }

    /// Fixes storyboard section titles and quick-action rows that use low-contrast colors.
    private func styleEmbeddedLabels() {
        let sectionHeaders = Set(["TODAY SUMMARY", "QUICK ACTIONS", "RECENT REQUESTS"])
        let actionTitles   = Set(["Shop Settings", "Add Portfolio", "Pending", "Today", "portfolio"])
        applyLabelColors(in: view, whereTextIn: sectionHeaders, color: .label)
        applyLabelColors(in: view, whereTextIn: actionTitles, color: .label)
    }

    private func applyLabelColors(in root: UIView, whereTextIn texts: Set<String>, color: UIColor) {
        if let label = root as? UILabel, let text = label.text, texts.contains(text) {
            label.textColor = color
            if text == text.uppercased(), text.count > 3 {
                label.numberOfLines = 0
                label.setContentCompressionResistancePriority(.required, for: .vertical)
                label.setContentCompressionResistancePriority(.required, for: .horizontal)
            }
        }
        for child in root.subviews {
            applyLabelColors(in: child, whereTextIn: texts, color: color)
        }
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
            self?.updateDashboardTableHeight()
        }
    }

    private func refreshSummaryLabels() {
        // Count only upcoming pending requests (exclude past slots).
        let pending = allBookings.filter { $0.status == .pending && !$0.isPastAppointment }.count
        let today = allBookings.filter { isTodayBookingDate($0.date) && $0.status == .confirmed }.count

        pendingLabel.text = "\(pending)"
        bookingsLabel.text = "\(today)"
        photosLabel.text = "0"
    }

    private func isTodayBookingDate(_ dateString: String) -> Bool {
        let parser = DateFormatter()
        parser.locale = Locale(identifier: "en_US_POSIX")
        parser.dateFormat = "yyyy-MM-dd"
        guard let date = parser.date(from: dateString) else { return false }
        return Calendar.current.isDateInToday(date)
    }

    /// Latest upcoming pending bookings, limited to two rows on the dashboard.
    private func dashboardRequests() -> [BookingModel] {
        let pending = BookingModel.sortedUpcomingAscending(
            allBookings.filter { $0.status == .pending && !$0.isPastAppointment }
        )
        return Array(pending.prefix(2))
    }

    private func updateDashboardTableHeight() {
        tableView.layoutIfNeeded()
        let height = tableView.contentSize.height
        dashboardTableHeightConstraint?.constant = max(height, 0)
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
