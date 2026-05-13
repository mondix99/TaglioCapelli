//
//  BarberDetailsViewController.swift
//  TaglioCapelli
//

import UIKit
import MapKit

// MARK: - Barber / shop details (Firebase profile OR nearby API place — read-only)

final class BarberDetailsViewController: UIViewController {

    /// Nearby public shop (Places API).
    var nearbyBarber: NearbyBarber?

    /// Registered Firebase barber (legacy path if ever used).
    var barberProfile: BarberProfile?

    @IBOutlet weak var imageUrlDetails: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var ratingLabel: UILabel!
    @IBOutlet weak var addressLabel: UILabel!
    @IBOutlet weak var distanceDetailLabel: UILabel!

    @IBOutlet weak var mapView: MKMapView!

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        mapView.layer.cornerRadius = 16
        mapView.clipsToBounds = true

        setupUI()
        configureMap()
    }

    // MARK: - Actions

    @IBAction func openInMapsTapped(_ sender: UIButton) {
        let coordinate: CLLocationCoordinate2D
        let title: String

        if let n = nearbyBarber {
            coordinate = CLLocationCoordinate2D(latitude: n.latitude, longitude: n.longitude)
            title = n.name
        } else if let p = barberProfile {
            coordinate = CLLocationCoordinate2D(latitude: 45.1847, longitude: 9.1582)
            title = p.shopName.isEmpty ? p.name : p.shopName
        } else {
            return
        }

        let placemark = MKPlacemark(coordinate: coordinate)
        let mapItem = MKMapItem(placemark: placemark)
        mapItem.name = title
        mapItem.openInMaps()
    }

    // MARK: - Private

    private func setupUI() {
        if let n = nearbyBarber {
            title = n.name
            nameLabel.text = n.name

            if let r = n.rating {
                ratingLabel.text = String(format: "⭐️ %.1f", r)
            } else {
                ratingLabel.text = "⭐️ —"
            }

            var lines: [String] = []
            if !n.address.isEmpty { lines.append(n.address) }
            if let p = n.phone, !p.isEmpty { lines.append(p) }
            if let w = n.website, !w.isEmpty { lines.append(w) }
            addressLabel.text = lines.isEmpty ? "—" : lines.joined(separator: "\n")
            addressLabel.numberOfLines = 0

            distanceDetailLabel.text = n.distanceText

            imageUrlDetails.tc_setImage(from: n.imageURL)
            return
        }

        if let barber = barberProfile {
            title = barber.name
            nameLabel.text = barber.name
            ratingLabel.text = barber.shopName.isEmpty ? "⭐️ Barber" : "⭐️ \(barber.shopName)"
            addressLabel.text = barber.shopName.isEmpty ? barber.name : barber.shopName
            addressLabel.numberOfLines = 1
            distanceDetailLabel.text = "—"

            imageUrlDetails.tc_setImage(from: barber.imageURL)
            return
        }

        nameLabel.text = ""
        ratingLabel.text = ""
        addressLabel.text = ""
        distanceDetailLabel.text = ""
    }

    private func configureMap() {
        let coordinate: CLLocationCoordinate2D

        if let n = nearbyBarber {
            coordinate = CLLocationCoordinate2D(latitude: n.latitude, longitude: n.longitude)
        } else if barberProfile != nil {
            coordinate = CLLocationCoordinate2D(latitude: 45.1847, longitude: 9.1582)
        } else {
            return
        }

        let region = MKCoordinateRegion(
            center: coordinate,
            latitudinalMeters: 800,
            longitudinalMeters: 800
        )
        mapView.setRegion(region, animated: false)

        mapView.removeAnnotations(mapView.annotations)
        let annotation = MKPointAnnotation()
        annotation.coordinate = coordinate
        annotation.title = nearbyBarber?.name ?? barberProfile?.name
        mapView.addAnnotation(annotation)
    }
}
