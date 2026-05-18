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

    @IBOutlet weak var nameBarberBook: UILabel!
    @IBOutlet weak var subtitleBarberBook: UILabel!
    @IBOutlet weak var dateBarberBook: UILabel!
    @IBOutlet weak var timeBarberBook: UILabel!
    @IBOutlet weak var statusBadgeLabel: UILabel!
    @IBOutlet weak var imageBarberBook: UIImageView!
    @IBOutlet weak var viewCardCellBook: UIView!
    @IBOutlet weak var cancelButton: UIButton!
    @IBOutlet weak var cancelButtonHeightConstraint: NSLayoutConstraint!

    // MARK: - Properties

    var onCancel: (() -> Void)?

    private let pendingBadgeText   = UIColor.systemOrange
    private let pendingBadgeBG     = UIColor.systemOrange.withAlphaComponent(0.2)
    private let confirmedBadgeText = UIColor.systemGreen
    private let confirmedBadgeBG   = UIColor.systemGreen.withAlphaComponent(0.2)
    private let cancelledBadgeText = UIColor.systemRed
    private let cancelledBadgeBG   = UIColor.systemRed.withAlphaComponent(0.2)

    // MARK: - Lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none

        imageBarberBook.layer.cornerRadius  = 28
        imageBarberBook.clipsToBounds       = true
        viewCardCellBook.layer.cornerRadius = 20
        viewCardCellBook.backgroundColor    = .secondarySystemBackground

        nameBarberBook.textColor     = .label
        subtitleBarberBook.textColor = .secondaryLabel
        dateBarberBook.textColor     = .secondaryLabel
        timeBarberBook.textColor     = .secondaryLabel

        nameBarberBook.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        statusBadgeLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        statusBadgeLabel.setContentHuggingPriority(.required, for: .horizontal)
    }

    override func prepareForReuse() {
        super.prepareForReuse()

        onCancel = nil

        nameBarberBook.text      = nil
        subtitleBarberBook.text  = nil
        dateBarberBook.text      = nil
        timeBarberBook.text      = nil
        statusBadgeLabel.text    = nil
        imageBarberBook.image    = nil

        viewCardCellBook.alpha = 1.0
        cancelButton.isHidden  = false
        cancelButtonHeightConstraint.constant = 40

        resetStatusBadgeAppearance()
    }

    // MARK: - Configuration

    func configure(booking: BookingModel) {
        nameBarberBook.text     = booking.barberName
        subtitleBarberBook.text = "Appointment"
        dateBarberBook.text     = booking.formattedDateDisplay()
        timeBarberBook.text     = booking.time

        imageBarberBook.image     = UIImage(systemName: "person.crop.circle.fill")
        imageBarberBook.tintColor = .secondaryLabel

        applyStatusBadge(status: booking.status, title: booking.statusDisplayText())

        let isUpcomingPending = booking.status == .pending && !booking.isPastAppointment
        cancelButton.isHidden = !isUpcomingPending
        cancelButtonHeightConstraint.constant = isUpcomingPending ? 40 : 0
        viewCardCellBook.alpha = booking.status == .rejected ? 0.85 : 1.0
    }

    // MARK: - Actions

    @IBAction func cancelTapped(_ sender: UIButton) {
        onCancel?()
    }

    // MARK: - Helpers

    private func resetStatusBadgeAppearance() {
        statusBadgeLabel.backgroundColor = .clear
        statusBadgeLabel.textColor       = .label
    }

    /// Badge text and colors always match `BookingStatus` (fixes reuse showing wrong badge).
    private func applyStatusBadge(status: BookingStatus, title: String) {
        statusBadgeLabel.text = title

        switch status {
        case .pending:
            statusBadgeLabel.backgroundColor = pendingBadgeBG
            statusBadgeLabel.textColor       = pendingBadgeText
        case .confirmed:
            statusBadgeLabel.backgroundColor = confirmedBadgeBG
            statusBadgeLabel.textColor       = confirmedBadgeText
        case .rejected:
            statusBadgeLabel.backgroundColor = cancelledBadgeBG
            statusBadgeLabel.textColor       = cancelledBadgeText
        }
    }
}
