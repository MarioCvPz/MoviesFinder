//
//  MovieTableViewCell.swift
//  MoviesFinder
//
//  Created by Mananas on 4/12/25.
//

import UIKit

class MovieTableViewCell: UITableViewCell {

    @IBOutlet weak var yearMovieLabel: UILabel!
    @IBOutlet weak var movieTitleLabel: UILabel!
    @IBOutlet weak var movieImage: UIImageView!

    override func awakeFromNib() {
        super.awakeFromNib()
        movieImage.contentMode = .scaleAspectFill
        movieImage.clipsToBounds = true
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        movieImage.image = nil
        movieTitleLabel.text = nil
        yearMovieLabel.text = nil
    }
}
