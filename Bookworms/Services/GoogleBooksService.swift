//
//  GoogleBooksService.swift
//  Bookworms
//
//  Created by Letícia Marreiro Lopes Silva on 11/12/26.
//
import Foundation

nonisolated struct GoogleBooksService: Sendable {
    private static let apiKey = "AIzaSyAXkBps6blP-9B0ImDROvOJXps7Hw65hIo"

    func search(_ query: String) async throws -> [Book] {
        var components = URLComponents(string: "https://www.googleapis.com/books/v1/volumes")!
        components.queryItems = [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "maxResults", value: "20"),
            URLQueryItem(name: "printType", value: "books"),
            URLQueryItem(name: "key", value: Self.apiKey)
        ]

        var request = URLRequest(url: components.url!)
        // Necessário para a restrição "Apps iOS" da chave funcionar
        request.setValue(Bundle.main.bundleIdentifier, forHTTPHeaderField: "X-Ios-Bundle-Identifier")

        let (data, response) = try await URLSession.shared.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw BookwormsError.cloudUnavailable
        }

        let items = try JSONDecoder().decode(GBResponse.self, from: data).items ?? []
        var seen = Set<Book>()
        return items
            .map { item in
                let info = item.volumeInfo
                let cover = info.imageLinks?.thumbnail
                    .map { $0.replacingOccurrences(of: "http://", with: "https://") }
                    .flatMap(URL.init(string:))
                return Book(
                    title: info.title,
                    author: info.authors?.joined(separator: ", "),
                    totalPages: info.pageCount.flatMap { $0 > 0 ? $0 : nil },
                    coverURL: cover
                )
            }
            .filter { seen.insert($0).inserted }   // tira repetidos (várias edições)
    }
}

// Só os campos que usamos do JSON do Google
nonisolated private struct GBResponse: Decodable { let items: [GBItem]? }
nonisolated private struct GBItem: Decodable { let volumeInfo: GBVolumeInfo }
nonisolated private struct GBVolumeInfo: Decodable {
    let title: String
    let authors: [String]?
    let pageCount: Int?
    let imageLinks: GBImageLinks?
}
nonisolated private struct GBImageLinks: Decodable { let thumbnail: String? }
