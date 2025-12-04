//
//  UIImageView+Remote.swift
//  MoviesFinder
//
//  Created by Mananas on 4/12/25.
//

import UIKit

extension UIImageView {
    private static var imageCache = NSCache<NSString, UIImage>()

    func setImage(from urlString: String, placeholder: UIImage? = nil) {
        self.image = placeholder

        guard let url = URL(string: urlString), urlString != "N/A" else {
            return
        }

        if let cached = UIImageView.imageCache.object(forKey: urlString as NSString) {
            self.image = cached
            return
        }

        let task = URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let self = self,
                  let data = data,
                  let image = UIImage(data: data) else { return }
            UIImageView.imageCache.setObject(image, forKey: urlString as NSString)
            DispatchQueue.main.async {
                self.image = image
            }
        }
        task.resume()
    }
}
