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

    // MARK: - Navegación con segue (conectado desde la celda)
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "ShowDetail",
           let detailVC = segue.destination as? DetailMovieViewController,
           let indexPath = moviesTableView.indexPathForSelectedRow {
            let movie = movies[indexPath.row]
            detailVC.imdbID = movie.imdbID
        }
    }
}

extension MovieFinderViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { movies.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let reuseId = "MovieCell"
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
        // No llamamos a performSegue manual para evitar duplicados.
        tableView.deselectRow(at: indexPath, animated: true)
    }
}

extension MovieFinderViewController: UISearchBarDelegate {
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
        performSearch(text: searchBar.text ?? "")
    }
}
