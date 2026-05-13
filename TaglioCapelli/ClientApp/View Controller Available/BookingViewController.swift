//
//  BookingViewController.swift
//  TaglioCapelli
//

import UIKit

// MARK: - Select Appointment

final class BookingViewController: UIViewController {

    @IBOutlet weak var datesCollectionView: UICollectionView!
    @IBOutlet weak var timesCollectionView: UICollectionView!
    @IBOutlet weak var bookingLabel: UIButton!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var ratingLabel: UILabel!
    @IBOutlet weak var addressLabel: UILabel!
    @IBOutlet weak var imageUrlDetails: UIImageView!

    var barberProfile: BarberProfile?

    private var selectedDate: Date?
    private var selectedTime: String?

    private var dates: [Date] = []
    private let times = ["09:00", "09:30", "10:00", "10:30", "11:00", "11:30",
                         "12:00", "12:30", "14:00", "14:30", "15:00", "15:30"]

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        setupCollectionViews()
        setupUI()
        generateDates()
    }

    // MARK: - Setup

    private func setupCollectionViews() {
        datesCollectionView.delegate = self
        datesCollectionView.dataSource = self
        timesCollectionView.delegate = self
        timesCollectionView.dataSource = self

        if let layout = datesCollectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.scrollDirection = .horizontal
        }

        datesCollectionView.allowsMultipleSelection = false
        timesCollectionView.allowsMultipleSelection = false
    }

    private func setupUI() {
        guard let barber = barberProfile else { return }

        nameLabel.text = barber.name
        ratingLabel.text = barber.shopName.isEmpty ? "Barber" : barber.shopName
        addressLabel.text = barber.shopName

        imageUrlDetails.image = UIImage(systemName: "person.crop.circle.fill")

        if let urlString = barber.imageURL,
           !urlString.isEmpty,
           let url = URL(string: urlString) {
            URLSession.shared.dataTask(with: url) { data, _, _ in
                if let data = data {
                    DispatchQueue.main.async {
                        self.imageUrlDetails.image = UIImage(data: data)
                    }
                }
            }.resume()
        }
    }

    private func generateDates() {
        let calendar = Calendar.current
        let today = Date()
        for i in 0 ..< 14 {
            if let date = calendar.date(byAdding: .day, value: i, to: today) {
                dates.append(date)
            }
        }
    }

    // MARK: - Actions

    @IBAction func confirmTapped(_ sender: UIButton) {
        guard let date = selectedDate else {
            presentAlert(title: "Select Date", message: "Please pick a date for your appointment.")
            return
        }
        guard let time = selectedTime else {
            presentAlert(title: "Select Time", message: "Please pick a time slot.")
            return
        }
        guard let barber = barberProfile else { return }

        AuthService.shared.fetchCurrentUser { user in
            guard let user = user, user.role == .customer else {
                self.presentAlert(title: "Login Required", message: "Please log in as a customer.")
                return
            }

            let storageFormatter = DateFormatter()
            storageFormatter.locale = Locale(identifier: "en_US_POSIX")
            storageFormatter.dateFormat = "yyyy-MM-dd"
            let dateKey = storageFormatter.string(from: date)

            let booking = BookingModel(
                bookingId: UUID().uuidString,
                barberId: barber.uid,
                customerId: user.uid,
                customerName: user.name,
                barberName: barber.name,
                date: dateKey,
                time: time,
                status: .pending,
                createdAt: nil
            )

            BookingService.shared.createBooking(booking) { success, isDuplicate, error in
                if isDuplicate {
                    self.presentAlert(
                        title: "Slot Unavailable",
                        message: "\(barber.name) already has a booking for \(time) on that date. Please choose another time."
                    )
                    return
                }

                if let error = error {
                    print("Booking error: \(error.localizedDescription)")
                    self.presentAlert(title: "Error", message: "Could not save booking. Try again.")
                    return
                }

                if success {
                    self.showSuccessView()
                }
            }
        }
    }

    // MARK: - Helpers

    private func presentAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    private func showSuccessView() {
        let successView = UIView(frame: view.bounds)
        successView.backgroundColor = UIColor.black.withAlphaComponent(0.6)

        let box = UIView(frame: CGRect(x: 40, y: 300, width: view.frame.width - 80, height: 200))
        box.backgroundColor = .white
        box.layer.cornerRadius = 20

        let icon = UIImageView(image: UIImage(systemName: "checkmark.circle.fill"))
        icon.tintColor = .systemGreen
        icon.frame = CGRect(x: box.frame.width / 2 - 25, y: 30, width: 50, height: 50)

        let label = UILabel(frame: CGRect(x: 0, y: 100, width: box.frame.width, height: 30))
        label.text = "Booking Requested!"
        label.textAlignment = .center
        label.font = UIFont.boldSystemFont(ofSize: 18)

        box.addSubview(icon)
        box.addSubview(label)
        successView.addSubview(box)
        view.addSubview(successView)

        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            successView.removeFromSuperview()
            self.tabBarController?.selectedIndex = 2
            self.navigationController?.popToRootViewController(animated: true)
        }
    }
}

// MARK: - UICollectionView

extension BookingViewController: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        collectionView == datesCollectionView ? dates.count : times.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView == datesCollectionView {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "datecell", for: indexPath) as! DateCell
            let date = dates[indexPath.row]
            let formatter = DateFormatter()

            formatter.dateFormat = "EEE"
            cell.label.text = formatter.string(from: date)

            formatter.dateFormat = "d"
            cell.numberLabel.text = formatter.string(from: date)

            formatter.dateFormat = "MMM"
            cell.monthLabel.text = formatter.string(from: date)
            return cell
        } else {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "time", for: indexPath) as! TimeCell
            cell.label.text = times[indexPath.row]
            return cell
        }
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView == datesCollectionView {
            selectedDate = dates[indexPath.row]
        } else {
            selectedTime = times[indexPath.row]
        }
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        if collectionView == datesCollectionView {
            return CGSize(width: 70, height: 90)
        }
        let padding: CGFloat = 20
        let spacing: CGFloat = 10
        let itemsPerRow: CGFloat = 3
        let totalSpacing = (itemsPerRow - 1) * spacing
        let width = (collectionView.frame.width - padding - totalSpacing) / itemsPerRow
        return CGSize(width: width, height: 70)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumInteritemSpacingForSectionAt section: Int
    ) -> CGFloat { 10 }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumLineSpacingForSectionAt section: Int
    ) -> CGFloat { 10 }
}
