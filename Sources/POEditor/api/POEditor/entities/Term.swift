//
//  Term.swift
//  POEditor
//
//  Created by Nicolas Bush on 09/07/2026.
//

import Foundation

struct Term: Sendable {
    var term: String
    var tags: [String]
    var comment: String?
    var translation: Translation?
}

extension Term: Decodable {
    private enum CodingKeys: String, CodingKey {
        case term
        case tags
        case comment
        case translation
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        term = try container.decode(String.self, forKey: .term)
        tags = try container.decodeIfPresent([String].self, forKey: .tags) ?? []
        comment = try container.decodeIfPresent(String.self, forKey: .comment)
        translation = try container.decodeIfPresent(Translation.self, forKey: .translation)
    }
}
