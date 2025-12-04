//
//  OMDbModels.swift
//  MoviesFinder
//
//  Created by Mananas on 4/12/25.
//

import Foundation

struct OMDbSearchResponse: Decodable {
    let search: [OMDbMovieSummary]?
    let totalResults: String?
    let response: String
    let error: String?

    enum CodingKeys: String, CodingKey {
        case search = "Search"
        case totalResults
        case response = "Response"
        case error = "Error"
    }
}

struct OMDbMovieSummary: Decodable {
    let title: String
    let year: String
    let imdbID: String
    let poster: String

    enum CodingKeys: String, CodingKey {
        case title = "Title"
        case year = "Year"
        case imdbID
        case poster = "Poster"
    }
}

struct OMDbMovieDetail: Decodable {
    let title: String
    let year: String
    let poster: String
    let plot: String
    let runtime: String
    let director: String
    let genre: String
    let country: String
    let response: String

    enum CodingKeys: String, CodingKey {
        case title = "Title"
        case year = "Year"
        case poster = "Poster"
        case plot = "Plot"
        case runtime = "Runtime"
        case director = "Director"
        case genre = "Genre"
        case country = "Country"
        case response = "Response"
    }
}
