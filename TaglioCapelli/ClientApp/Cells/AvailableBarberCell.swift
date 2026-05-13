//
//  AvailableBarberCell.swift
//  TaglioCapelli
//

import UIKit

// MARK: - Available Barber Cell
// Reuse Identifier: "AvailableBarberCell" (must match storyboard prototype in AvailableBarbersViewController scene)
// Custom Class:     AvailableBarberCell
// Module:           TaglioCapelli

final class AvailableBarberCell: UITableViewCell {

    // MARK: - IBOutlets

    @IBOutlet weak var barberImage: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var locationLabel: UILabel!
    @IBOutlet weak var bookButton: UIButton!

    // MARK: - State

    var bookAction: (() -> Void)?

    // MARK: - Lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none

        barberImage.layer.cornerRadius = 12
        barberImage.clipsToBounds = true
        barberImage.contentMode = .scaleAspectFill

        bookButton.layer.cornerRadius = 10
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        bookAction = nil
        barberImage?.image = nil
        nameLabel?.text = nil
        locationLabel?.text = nil
    }

    // MARK: - IBActions

    @IBAction func bookTapped(_ sender: UIButton) {
        bookAction?()
    }

    // MARK: - Configuration

    func configure(with barber: BarberProfile) {
        nameLabel.text = barber.name
        locationLabel.text = barber.shopName.isEmpty ? "" : "📍 \(barber.shopName)"

        barberImage.image = UIImage(systemName: "person.crop.circle.fill")
        barberImage.tintColor = .secondaryLabel

        if let urlString = barber.imageURL,
           !urlString.isEmpty,
           let url = URL(string: urlString) {
            URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
                guard let data = data, let image = UIImage(data: data) else { return }
                DispatchQueue.main.async {
                    self?.barberImage.image = image
                }
            }.resume()
        }
    }
}
