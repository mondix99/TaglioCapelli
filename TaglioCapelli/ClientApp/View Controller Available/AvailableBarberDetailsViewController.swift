//
//  AvailableBarberDetailsViewController.swift
//  TaglioCapelli
//

import UIKit

// MARK: - Available Barber Details

final class AvailableBarberDetailsViewController: UIViewController {

    @IBOutlet weak var barberImageView: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var locationLabel: UILabel!

    var barberProfile: BarberProfile?

    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
        fillData()
    }

    private func setupUI() {
        view.backgroundColor = .systemGroupedBackground
        barberImageView.layer.cornerRadius = 60
        barberImageView.clipsToBounds = true
        barberImageView.contentMode = .scaleAspectFill
        nameLabel.font = UIFont.boldSystemFont(ofSize: 22)
        locationLabel.textColor = .secondaryLabel
    }

    private func fillData() {
        guard let barber = barberProfile else { return }

        nameLabel.text = barber.name
        locationLabel.text = barber.shopName.isEmpty ? "" : "📍 \(barber.shopName)"

        barberImageView.image = UIImage(systemName: "person.crop.circle.fill")

        if let urlString = barber.imageURL,
           !urlString.isEmpty,
           let url = URL(string: urlString) {
            URLSession.shared.dataTask(with: url) { data, _, _ in
                if let data = data {
                    DispatchQueue.main.async {
                        self.barberImageView.image = UIImage(data: data)
                    }
                }
            }.resume()
        }
    }
}
