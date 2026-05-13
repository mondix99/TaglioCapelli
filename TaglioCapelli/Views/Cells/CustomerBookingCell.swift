//
//  CustomerBookingCell.swift
//  TaglioCapelli
//

import UIKit

// MARK: - Customer Booking Cell
// Reuse Identifier: "BookingCell" (must match storyboard prototype cell in BookingsPage scene)
// Custom Class:     CustomerBookingCell
// Module:           TaglioCapelli

final class CustomerBookingCell: UITableViewCell {

    // MARK: - IBOutlets
    // All 6 outlets are connected to the "BookingCell" prototype in Main.storyboard.

    @IBOutlet weak var nameBarberBook: UILabel!
    @IBOutlet weak var dateBarberBook: UILabel!
    @IBOutlet weak var timeBarberBook: UILabel!
    @IBOutlet weak var imageBarberBook: UIImageView!
    @IBOutlet weak var viewCardCellBook: UIView!
    @IBOutlet weak var cancelButton: UIButton!

    // MARK: - State

    /// Closure called when the user taps the Cancel Booking button.
    var onCancel: (() -> Void)?

    // MARK: - Lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none

        // IBOutlets are injected before awakeFromNib — safe to configure here.
        imageBarberBook.layer.cornerRadius   = 8
        imageBarberBook.clipsToBounds        = true
        viewCardCellBook.layer.cornerRadius  = 12
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onCancel                     = nil
        nameBarberBook?.text         = nil
        dateBarberBook?.text         = nil
        timeBarberBook?.text         = nil
        imageBarberBook?.image       = nil
        viewCardCellBook?.alpha      = 1.0
        cancelButton?.isHidden       = false
        timeBarberBook?.textColor    = .label
    }

    // MARK: - Configuration

    func configure(booking: BookingModel) {
        nameBarberBook.text  = booking.barberName
        dateBarberBook.text  = booking.formattedDateDisplay()
        timeBarberBook.text  = booking.time

        imageBarberBook.image      = UIImage(systemName: "person.crop.circle.fill")
        imageBarberBook.tintColor  = .secondaryLabel

        switch booking.status {
        case .pending:
            viewCardCellBook.alpha  = 1.0
            cancelButton.isHidden   = false
            timeBarberBook.textColor = .systemOrange

        case .confirmed:
            viewCardCellBook.alpha  = 1.0
            cancelButton.isHidden   = true
            timeBarberBook.textColor = .systemGreen

        case .rejected:
            viewCardCellBook.alpha  = 0.5
            cancelButton.isHidden   = true
            timeBarberBook.textColor = .systemRed
        }
    }

    // MARK: - IBActions

    @IBAction func cancelTapped(_ sender: UIButton) {
        onCancel?()
    }
}
