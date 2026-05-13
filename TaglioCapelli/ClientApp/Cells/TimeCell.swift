
import UIKit

class TimeCell: UICollectionViewCell {

    @IBOutlet weak var label: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()

        contentView.layer.cornerRadius = 10
        contentView.layer.borderWidth = 1
        contentView.layer.borderColor = UIColor.lightGray.cgColor
    }
    
    override var isSelected: Bool {
        didSet {
            contentView.backgroundColor = isSelected ? .black : .lightGray
            label.textColor = isSelected ? .white : .black
        }
    }
}
