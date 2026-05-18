//
//  BarberBookingsCell.swift
//  TaglioCapelli
//

import UIKit

// MARK: - Delegate

protocol BookingCellDelegate: AnyObject {
    func didTapAccept(for booking: BookingModel)
    func didTapReject(for booking: BookingModel)
}

// MARK: - Barber Bookings Cell
// Reuse Identifier: "BookingsCell" (must match storyboard prototype cell)
// Custom Class:     BarberBookingsCell
// Module:           TaglioCapelli

final class BarberBookingsCell: UITableViewCell {

    // MARK: - IBOutlets

    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var logoImageView: UIImageView!
    @IBOutlet weak var customerNameLabel: UILabel!
    @IBOutlet weak var serviceLabel: UILabel!
    @IBOutlet weak var statusBadgeView: UIView!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var timeLabel: UILabel!
    @IBOutlet weak var rejectButton: UIButton!
    @IBOutlet weak var acceptButton: UIButton!
    @IBOutlet weak var rejectButtonHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var acceptButtonHeightConstraint: NSLayoutConstraint!

    // MARK: - Properties

    weak var delegate: BookingCellDelegate?
    private var currentBooking: BookingModel?

    private let pendingBadgeText   = UIColor.systemOrange
    private let pendingBadgeBG     = UIColor.systemOrange.withAlphaComponent(0.2)
    private let confirmedBadgeText = UIColor.systemGreen
    private let confirmedBadgeBG   = UIColor.systemGreen.withAlphaComponent(0.2)
    private let cancelledBadgeText = UIColor.systemRed
    private let cancelledBadgeBG   = UIColor.systemRed.withAlphaComponent(0.2)

    // MARK: - Lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()
        setupAppearance()
    }

    override func prepareForReuse() {
        super.prepareForReuse()

        currentBooking = nil
        delegate       = nil

        customerNameLabel?.text = nil
        serviceLabel?.text      = nil
        dateLabel?.text         = nil
        timeLabel?.text         = nil
        statusLabel?.text       = nil
        logoImageView?.image    = nil

        rejectButton?.isHidden  = false
        acceptButton?.isHidden  = false
        rejectButtonHeightConstraint?.constant = 40
        acceptButtonHeightConstraint?.constant = 40

        resetStatusBadge()
    }

    // MARK: - Configuration

    func configure(with booking: BookingModel) {
        currentBooking = booking

        customerNameLabel.textColor = .label
        serviceLabel.textColor      = .secondaryLabel
        dateLabel.textColor         = .secondaryLabel
        timeLabel.textColor         = .secondaryLabel

        customerNameLabel.text = booking.customerName
        serviceLabel.text      = "Appointment"
        dateLabel.text         = booking.formattedDateDisplay()
        timeLabel.text         = booking.time

        logoImageView.image     = UIImage(systemName: "person.crop.circle")
        logoImageView.tintColor = .secondaryLabel

        applyStatusBadge(for: booking.status, title: booking.statusDisplayText())

        let showsActions = booking.status == .pending && !booking.isPastAppointment
        rejectButton.isHidden = !showsActions
        acceptButton.isHidden = !showsActions
        rejectButtonHeightConstraint.constant = showsActions ? 40 : 0
        acceptButtonHeightConstraint.constant = showsActions ? 40 : 0
    }

    // MARK: - Actions

    @IBAction func rejectTapped(_ sender: UIButton) {
        guard let booking = currentBooking else { return }
        delegate?.didTapReject(for: booking)
    }

    @IBAction func acceptTapped(_ sender: UIButton) {
        guard let booking = currentBooking else { return }
        delegate?.didTapAccept(for: booking)
    }

    // MARK: - Helpers

    private func setupAppearance() {
        backgroundColor             = .clear
        contentView.backgroundColor = .clear
        selectionStyle              = .none

        cardView.backgroundColor = .secondarySystemBackground

        customerNameLabel.textColor = .label
        serviceLabel.textColor      = .secondaryLabel
        dateLabel.textColor         = .secondaryLabel
        timeLabel.textColor         = .secondaryLabel

        logoImageView.layer.cornerRadius = 8
        logoImageView.clipsToBounds      = true
        logoImageView.backgroundColor    = .tertiarySystemFill
    }

    private func resetStatusBadge() {
        statusBadgeView.backgroundColor = .clear
        statusLabel.textColor           = .label
    }

    private func applyStatusBadge(for status: BookingStatus, title: String) {
        statusLabel.text = title

        switch status {
        case .pending:
            statusBadgeView.backgroundColor = pendingBadgeBG
            statusLabel.textColor           = pendingBadgeText
        case .confirmed:
            statusBadgeView.backgroundColor = confirmedBadgeBG
            statusLabel.textColor           = confirmedBadgeText
        case .rejected:
            statusBadgeView.backgroundColor = cancelledBadgeBG
            statusLabel.textColor           = cancelledBadgeText
        }
    }
}
