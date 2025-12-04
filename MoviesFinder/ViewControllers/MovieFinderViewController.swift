//
//  ViewController.swift
//  MoviesFinder
//
//  Created by Mananas on 4/12/25.
//

import UIKit

class MovieFinderViewController: UIViewController {

    @IBOutlet weak var moviesTableView: UITableView!
    @IBOutlet weak var searchBar: UISearchBar!

    private var movies: [OMDbMovieSummary] = []
    private var searchTask: Task<Void, Never>?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Movies Finder"

        moviesTableView.dataSource = self
        moviesTableView.delegate = self
        searchBar.delegate = self

        // Si la celda está creada en storyboard, basta con que el Reuse Identifier sea "MovieCell".
        // Si estuviera en XIB, registra aquí el nib:
        // moviesTableView.register(UINib(nibName: "MovieTableViewCell", bundle: nil), forCellReuseIdentifier: "MovieCell")
    }

    private func performSearch(text: String) {
        searchTask?.cancel()
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            movies = []
            moviesTableView.reloadData()
            return
        }

        searchTask = Task { [weak self] in
            guard let self = self else { return }
            do {
                let results = try await OMDbAPI.shared.searchMovies(by: trimmed)
                await MainActor.run {
                    self.movies = results
                    self.moviesTableView.reloadData()
                }
            } catch {
                await MainActor.run {
                    self.movies = []
                    self.moviesTableView.reloadData()
                }
            }
        }
    }

    private func showDetail(for movie: OMDbMovieSummary) {
        // Supuesto: Storyboard principal "Main" y Storyboard ID del detalle = "DetailMovieViewController"
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let vc = storyboard.instantiateViewController(withIdentifier: "DetailMovieViewController") as? DetailMovieViewController else {
            return
        }
        vc.imdbID = movie.imdbID
        navigationController?.pushViewController(vc, animated: true)
    }
}

extension MovieFinderViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        movies.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let reuseId = "MovieCell" // Asegúrate que coincide con el storyboard
        guard let cell = tableView.dequeueReusableCell(withIdentifier: reuseId, for: indexPath) as? MovieTableViewCell else {
            return UITableViewCell()
        }

        let movie = movies[indexPath.row]
        cell.movieTitleLabel.text = movie.title
        cell.yearMovieLabel.text = movie.year
        cell.movieImage.setImage(from: movie.poster, placeholder: nil)

        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let movie = movies[indexPath.row]
        showDetail(for: movie)
    }
}

extension MovieFinderViewController: UISearchBarDelegate {
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
        performSearch(text: searchBar.text ?? "")
    }

    // Si quisieras buscar en tiempo real, podrías descomentar y añadir debounce.
    // func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
    //     performSearch(text: searchText)
    // }
}
