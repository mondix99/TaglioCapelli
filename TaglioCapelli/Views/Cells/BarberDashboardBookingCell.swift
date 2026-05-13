//
//  BarberDashboardBookingCell.swift
//  TaglioCapelli
//

import UIKit

// MARK: - Delegate

protocol BarberDashboardBookingCellDelegate: AnyObject {
    func barberDashboardCell(_ cell: BarberDashboardBookingCell, didChoose booking: BookingModel, accept: Bool)
}

// MARK: - Cell
// Reuse Identifier: "BarberDashboardCell" (must match storyboard prototype cell)
// Custom Class:     BarberDashboardBookingCell
// Module:           TaglioCapelli

final class BarberDashboardBookingCell: UITableViewCell {

    // MARK: - IBOutlets
    // All 6 outlets are connected to the "BarberDashboardCell" prototype in Main.storyboard.

    @IBOutlet weak var avatarImageView: UIImageView!
    @IBOutlet weak var customerNameLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var timeLabel: UILabel!
    @IBOutlet weak var declineButton: UIButton!
    @IBOutlet weak var acceptButton: UIButton!

    // MARK: - State

    weak var delegate: BarberDashboardBookingCellDelegate?
    private var booking: BookingModel?

    // MARK: - Lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none

        // avatarImageView is guaranteed non-nil here (injected before awakeFromNib).
        avatarImageView.layer.cornerRadius = 24
        avatarImageView.clipsToBounds      = true
        avatarImageView.image              = UIImage(systemName: "person.crop.circle.fill")
        avatarImageView.tintColor          = .secondaryLabel
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        booking                  = nil
        customerNameLabel?.text  = nil
        subtitleLabel?.text      = nil
        timeLabel?.text          = nil
        avatarImageView?.image   = UIImage(systemName: "person.crop.circle.fill")
        declineButton?.isHidden  = false
        acceptButton?.isHidden   = false
    }

    // MARK: - Configuration

    func configure(booking: BookingModel) {
        self.booking = booking

        customerNameLabel.text = booking.customerName
        subtitleLabel.text     = "Appointment"
        timeLabel.text         = "\(booking.formattedDateDisplay()) · \(booking.time)"

        let isPending          = booking.status == .pending
        declineButton.isHidden = !isPending
        acceptButton.isHidden  = !isPending
    }

    // MARK: - IBActions

    @IBAction func declineTapped(_ sender: UIButton) {
        guard let booking = booking else { return }
        delegate?.barberDashboardCell(self, didChoose: booking, accept: false)
    }

    @IBAction func acceptTapped(_ sender: UIButton) {
        guard let booking = booking else { return }
        delegate?.barberDashboardCell(self, didChoose: booking, accept: true)
    }
}
