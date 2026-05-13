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
    // All 10 outlets are connected to the "BookingsCell" prototype in Main.storyboard.
    // DO NOT rename these without updating the storyboard connections.
    // NOTE: We deliberately avoid 'backgroundView' as a property name because
    //       UITableViewCell already exposes a 'backgroundView: UIView?' property —
    //       redeclaring it as a non-optional @IBOutlet would cause a KVC crash at
    //       runtime when UIKit tries to resolve the key path.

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

    // MARK: - State

    weak var delegate: BookingCellDelegate?
    private var currentBooking: BookingModel?

    // MARK: - Colours

    private let accentGold            = UIColor(red: 0.8,  green: 0.678, blue: 0.369, alpha: 1.0)
    private let pendingBadgeBG        = UIColor(red: 0.4,  green: 0.34,  blue: 0.18,  alpha: 0.5)
    private let confirmedBadgeBG      = UIColor(red: 0.2,  green: 0.35,  blue: 0.2,   alpha: 0.5)
    private let confirmedTextColor    = UIColor(red: 0.4,  green: 0.7,   blue: 0.4,   alpha: 1.0)
    private let rejectedBadgeBG       = UIColor(red: 0.3,  green: 0.3,   blue: 0.3,   alpha: 0.5)
    private let rejectedTextColor     = UIColor(red: 0.6,  green: 0.6,   blue: 0.6,   alpha: 1.0)

    // MARK: - Lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()
        // All @IBOutlets are injected before awakeFromNib is called — safe to configure here.
        setupAppearance()
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        currentBooking = nil
        // Use optional chaining here as a safety net in case the cell is ever
        // dequeued via a fallback path that bypasses the nib.
        rejectButton?.isHidden  = false
        acceptButton?.isHidden  = false
        logoImageView?.image    = nil
        customerNameLabel?.text = nil
        serviceLabel?.text      = nil
        dateLabel?.text         = nil
        timeLabel?.text         = nil
    }

    // MARK: - Private Setup

    private func setupAppearance() {
        backgroundColor              = .clear
        contentView.backgroundColor  = .clear
        selectionStyle               = .none

        logoImageView.layer.cornerRadius = 8
        logoImageView.clipsToBounds      = true
    }

    // MARK: - Public Configuration

    func configure(with booking: BookingModel) {
        currentBooking = booking

        customerNameLabel.text = booking.customerName
        serviceLabel.text      = "Appointment"
        dateLabel.text         = booking.formattedDateDisplay()
        timeLabel.text         = booking.time

        logoImageView.image      = UIImage(systemName: "person.crop.circle")
        logoImageView.tintColor  = .secondaryLabel

        configureStatus(booking.status)

        let isPending          = booking.status == .pending
        rejectButton.isHidden  = !isPending
        acceptButton.isHidden  = !isPending
    }

    // MARK: - Private Helpers

    private func configureStatus(_ status: BookingStatus) {
        statusLabel.text = status.rawValue.capitalized

        switch status {
        case .pending:
            statusBadgeView.backgroundColor = pendingBadgeBG
            statusLabel.textColor           = accentGold
        case .confirmed:
            statusBadgeView.backgroundColor = confirmedBadgeBG
            statusLabel.textColor           = confirmedTextColor
        case .rejected:
            statusBadgeView.backgroundColor = rejectedBadgeBG
            statusLabel.textColor           = rejectedTextColor
        }
    }

    // MARK: - IBActions

    @IBAction func rejectTapped(_ sender: UIButton) {
        guard let booking = currentBooking else { return }
        delegate?.didTapReject(for: booking)
    }

    @IBAction func acceptTapped(_ sender: UIButton) {
        guard let booking = currentBooking else { return }
        delegate?.didTapAccept(for: booking)
    }
}
