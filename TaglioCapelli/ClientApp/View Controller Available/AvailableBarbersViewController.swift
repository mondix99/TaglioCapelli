//
//  AvailableBarbersViewController.swift
//  TaglioCapelli
//

import UIKit
import FirebaseFirestore

// MARK: - Available Barbers (Firestore)

final class AvailableBarbersViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!

    private var barbers: [BarberProfile] = []
    private var barbersListener: ListenerRegistration?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor     = .systemGroupedBackground
        tableView.delegate       = self
        tableView.dataSource     = self
        tableView.separatorStyle = .none
        tableView.backgroundColor = .clear
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        attachListener()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        barbersListener?.remove()
        barbersListener = nil
    }

    deinit {
        barbersListener?.remove()
    }

    // MARK: - Private

    private func attachListener() {
        barbersListener?.remove()
        barbersListener = AuthService.shared.listenBarbers { [weak self] list in
            self?.barbers = list
            self?.tableView.reloadData()
        }
    }
}

// MARK: - UITableViewDataSource & UITableViewDelegate

extension AvailableBarbersViewController: UITableViewDelegate, UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        barbers.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        // Safely dequeue — the prototype cell with identifier "AvailableBarberCell" is in storyboard.
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: "AvailableBarberCell",
            for: indexPath
        ) as? AvailableBarberCell else {
            assertionFailure("Expected AvailableBarberCell for identifier 'AvailableBarberCell'. Check storyboard prototype cell class and identifier.")
            return UITableViewCell()
        }

        let barber = barbers[indexPath.row]
        cell.configure(with: barber)

        cell.bookAction = { [weak self] in
            self?.goToBooking(barber: barber)
        }

        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        openDetails(barber: barbers[indexPath.row])
    }

    // MARK: - Navigation

    private func goToBooking(barber: BarberProfile) {
        guard let vc = storyboard?.instantiateViewController(
            withIdentifier: "BookingViewController"
        ) as? BookingViewController else {
            return
        }
        vc.barberProfile = barber
        navigationController?.pushViewController(vc, animated: true)
    }

    private func openDetails(barber: BarberProfile) {
        guard let vc = storyboard?.instantiateViewController(
            withIdentifier: "AvailableBarberDetails"
        ) as? AvailableBarberDetailsViewController else {
            return
        }
        vc.barberProfile = barber
        navigationController?.pushViewController(vc, animated: true)
    }
}
