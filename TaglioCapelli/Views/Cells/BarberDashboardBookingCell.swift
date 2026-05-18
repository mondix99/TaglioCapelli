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

    @IBOutlet weak var avatarImageView: UIImageView!
    @IBOutlet weak var customerNameLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var timeLabel: UILabel!
    @IBOutlet weak var declineButton: UIButton!
    @IBOutlet weak var acceptButton: UIButton!
    @IBOutlet weak var buttonStackHeightConstraint: NSLayoutConstraint!

    // MARK: - Properties

    weak var delegate: BarberDashboardBookingCellDelegate?
    private var booking: BookingModel?

    // MARK: - Lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor             = .clear
        contentView.backgroundColor = .clear

        customerNameLabel.textColor = .label
        subtitleLabel.textColor     = .secondaryLabel
        timeLabel.textColor         = .secondaryLabel

        avatarImageView.layer.cornerRadius = 24
        avatarImageView.clipsToBounds      = true
        avatarImageView.image              = UIImage(systemName: "person.crop.circle.fill")
        avatarImageView.tintColor          = .secondaryLabel
        avatarImageView.backgroundColor    = .tertiarySystemFill

        for card in contentView.subviews {
            card.backgroundColor    = .secondarySystemBackground
            card.layer.cornerRadius = 12
        }
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        booking = nil
        delegate = nil

        customerNameLabel?.text = nil
        subtitleLabel?.text     = nil
        timeLabel?.text         = nil
        avatarImageView?.image  = UIImage(systemName: "person.crop.circle.fill")

        declineButton?.isHidden = false
        acceptButton?.isHidden  = false
        buttonStackHeightConstraint?.constant = 44
    }

    // MARK: - Configuration

    func configure(booking: BookingModel) {
        self.booking = booking

        customerNameLabel.textColor = .label
        subtitleLabel.textColor     = .secondaryLabel
        timeLabel.textColor         = .secondaryLabel

        customerNameLabel.text = booking.customerName
        subtitleLabel.text     = "Appointment"
        timeLabel.text         = "\(booking.formattedDateDisplay()) · \(booking.time)"

        let showsActions = booking.status == .pending && !booking.isPastAppointment
        declineButton.isHidden = !showsActions
        acceptButton.isHidden  = !showsActions
        buttonStackHeightConstraint.constant = showsActions ? 44 : 0
    }

    // MARK: - Actions

    @IBAction func declineTapped(_ sender: UIButton) {
        guard let booking = booking else { return }
        delegate?.barberDashboardCell(self, didChoose: booking, accept: false)
    }

    @IBAction func acceptTapped(_ sender: UIButton) {
        guard let booking = booking else { return }
        delegate?.barberDashboardCell(self, didChoose: booking, accept: true)
    }
}
