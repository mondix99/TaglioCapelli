//
//  BarberCell.swift
//  TaglioCapelli
//

import UIKit

// MARK: - Home (Nearby API) cell
// Reuse Identifier: "Baby" — HomeViewController prototype in Main.storyboard.

final class BarberCell: UITableViewCell {

    // MARK: - IBOutlets

    @IBOutlet weak var imageURL: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var typeJobLabel: UILabel!
    @IBOutlet weak var ratingLabel: UILabel!
    @IBOutlet weak var distanceLabel: UILabel!

    // MARK: - Lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none

        imageURL.layer.cornerRadius = 8
        imageURL.clipsToBounds = true
        imageURL.contentMode = .scaleAspectFill

        // Long Places addresses stay within a predictable height for self-sizing cells.
        typeJobLabel.numberOfLines = 2
        typeJobLabel.lineBreakMode = .byTruncatingTail
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        imageURL?.image = nil
        nameLabel?.text = nil
        typeJobLabel?.text = nil
        ratingLabel?.text = nil
        distanceLabel?.text = nil
    }

    // MARK: - Configuration (Places API only — not Firebase)

    func configure(with nearby: NearbyBarber) {
        nameLabel.text = nearby.name
        typeJobLabel.text = nearby.address.isEmpty ? "Barber shop" : nearby.address

        if let r = nearby.rating {
            ratingLabel.text = String(format: "⭐️ %.1f", r)
        } else {
            ratingLabel.text = "⭐️ —"
        }

        distanceLabel.text = nearby.distanceText

        imageURL.tc_setImage(from: nearby.imageURL)
    }
}
