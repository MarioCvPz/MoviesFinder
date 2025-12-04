//
//  OMDbAPI.swift
//  MoviesFinder
//
//  Created by Mananas on 4/12/25.
//

import Foundation

final class OMDbAPI {
    static let shared = OMDbAPI()
    private init() {}

    private let apiKey = "5a032e38"
    private let baseURL = "https://www.omdbapi.com/"

    func searchMovies(by query: String) async throws -> [OMDbMovieSummary] {
        guard let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "\(baseURL)?apikey=\(apiKey)&s=\(encoded)") else {
            throw URLError(.badURL)
        }
        let (data, _) = try await URLSession.shared.data(from: url)
        let decoder = JSONDecoder()
        let result = try decoder.decode(OMDbSearchResponse.self, from: data)

        if result.response.lowercased() == "true" {
            return result.search ?? []
        } else {
            return []
        }
    }

    func fetchMovieDetail(imdbID: String) async throws -> OMDbMovieDetail {
        guard let url = URL(string: "\(baseURL)?apikey=\(apiKey)&i=\(imdbID)&plot=full") else {
            throw URLError(.badURL)
        }
        let (data, _) = try await URLSession.shared.data(from: url)
        let decoder = JSONDecoder()
        let detail = try decoder.decode(OMDbMovieDetail.self, from: data)
        return detail
    }
}
