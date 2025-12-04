//
//  DetailMovieViewController.swift
//  MoviesFinder
//
//  Created by Mananas on 4/12/25.
//

import UIKit

class DetailMovieViewController: UIViewController {

    @IBOutlet weak var directorMovieLabel: UILabel!
    @IBOutlet weak var sinopsisMovieTextFild: UITextView!
    @IBOutlet weak var countryMovieLabel: UILabel!
    @IBOutlet weak var genreMovieLabel: UILabel!
    @IBOutlet weak var durationMovieLabel: UILabel!
    @IBOutlet weak var yearMovieLabel: UILabel!
    @IBOutlet weak var titleMovieLabel: UILabel!
    @IBOutlet weak var movieImage: UIImageView!

    // Recibida desde la lista
    var imdbID: String!

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Movie Detail"
        fetchDetail()
    }

    private func fetchDetail() {
        guard let imdbID = imdbID else { return }
        Task {
            do {
                let detail = try await OMDbAPI.shared.fetchMovieDetail(imdbID: imdbID)
                await MainActor.run {
                    self.apply(detail: detail)
                }
            } catch {
                // Manejo simple de error
            }
        }
    }

    private func apply(detail: OMDbMovieDetail) {
        titleMovieLabel.text = detail.title
        yearMovieLabel.text = detail.year
        durationMovieLabel.text = detail.runtime
        genreMovieLabel.text = detail.genre
        directorMovieLabel.text = detail.director
        countryMovieLabel.text = detail.country
        sinopsisMovieTextFild.text = detail.plot
        movieImage.setImage(from: detail.poster, placeholder: nil)
    }
}
