import UIKit

class DateCell: UICollectionViewCell {

    @IBOutlet weak var label: UILabel!
    @IBOutlet weak var numberLabel: UILabel!
    @IBOutlet weak var monthLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()

        contentView.layer.cornerRadius = 12
        contentView.layer.borderWidth = 1
        contentView.layer.borderColor = UIColor.lightGray.cgColor
    }
    
    override var isSelected: Bool {
        didSet {
            contentView.backgroundColor = isSelected ? .black : .white
            label.textColor = isSelected ? .white : .black
            numberLabel.textColor = isSelected ? .white : .black
            monthLabel.textColor = isSelected ? .white : .black
        }
    }

}
