//
//  UIImageView+NetworkImage.swift
//  TaglioCapelli
//

import UIKit

extension UIImageView {

    /// Loads an image from a URL string on a background thread; updates on main.
    func tc_setImage(from urlString: String?, placeholder: UIImage? = nil) {
        image = placeholder ?? UIImage(systemName: "person.crop.circle.fill")
        tintColor = .secondaryLabel

        guard let urlString = urlString,
              !urlString.isEmpty,
              let url = URL(string: urlString) else { return }

        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let data = data, let img = UIImage(data: data) else { return }
            DispatchQueue.main.async {
                self?.image = img
                self?.tintColor = nil
            }
        }.resume()
    }
}
