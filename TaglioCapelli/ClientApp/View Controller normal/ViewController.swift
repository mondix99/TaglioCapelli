//
//  ViewController.swift
//  TaglioCapelli
//

import UIKit
import CoreLocation

// MARK: - Customer Home (Nearby public shops — Places API, not Firebase)

final class HomeViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!

    private var nearbyBarbers: [NearbyBarber] = []

    private let locationManager = CLLocationManager()

    /// Default area when the user denies location (Northern Italy fallback).
    private let fallbackLatitude = 45.1847
    private let fallbackLongitude = 9.1582

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.delegate = self
        tableView.dataSource = self
        // Self-sizing rows: avoids Auto Layout conflicts when address text needs more than a fixed 110pt row.
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 148
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshLocationFlow()
    }

    // MARK: - Location

    private func refreshLocationFlow() {
        switch locationManager.authorizationStatus {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .authorizedAlways, .authorizedWhenInUse:
            locationManager.requestLocation()
        default:
            fetchNearbyUsingCoordinates(latitude: fallbackLatitude, longitude: fallbackLongitude)
        }
    }

    private func fetchNearbyUsingCoordinates(latitude: Double, longitude: Double) {
        NearbyBarberService.shared.fetchNearbyBarbers(latitude: latitude, longitude: longitude) { [weak self] list, error in
            guard let self = self else { return }
            if let error = error {
                print("NearbyBarberService: \(error.localizedDescription)")
            }
            let userLoc = CLLocation(latitude: latitude, longitude: longitude)
            self.nearbyBarbers = self.applyDistances(to: list, from: userLoc)
            self.tableView.reloadData()
        }
    }

    private func applyDistances(to list: [NearbyBarber], from user: CLLocation) -> [NearbyBarber] {
        list.map { barber in
            var copy = barber
            let place = CLLocation(latitude: barber.latitude, longitude: barber.longitude)
            let meters = user.distance(from: place)
            let km = meters / 1000.0
            copy.distanceText = String(format: "📍 %.1f km", km)
            return copy
        }
    }
}

// MARK: - CLLocationManagerDelegate

extension HomeViewController: CLLocationManagerDelegate {

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            manager.requestLocation()
        case .denied, .restricted:
            fetchNearbyUsingCoordinates(latitude: fallbackLatitude, longitude: fallbackLongitude)
        default:
            break
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.first else { return }
        fetchNearbyUsingCoordinates(latitude: loc.coordinate.latitude, longitude: loc.coordinate.longitude)
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error: \(error.localizedDescription)")
        fetchNearbyUsingCoordinates(latitude: fallbackLatitude, longitude: fallbackLongitude)
    }
}

// MARK: - UITableView

extension HomeViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        nearbyBarbers.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: "Baby",
            for: indexPath
        ) as? BarberCell else {
            return UITableViewCell()
        }

        cell.configure(with: nearbyBarbers[indexPath.row])
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let selected = nearbyBarbers[indexPath.row]

        guard let vc = storyboard?.instantiateViewController(withIdentifier: "barberdetails") as? BarberDetailsViewController else {
            return
        }

        vc.nearbyBarber = selected
        vc.barberProfile = nil
        navigationController?.pushViewController(vc, animated: true)
    }
}
