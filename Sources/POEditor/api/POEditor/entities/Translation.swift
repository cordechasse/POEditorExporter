//
//  Translation.swift
//  POEditor
//
//  Created by Nicolas Bush on 10/07/2026.
//

import Foundation

struct Translation: Sendable {
    var content: String?
    var fuzzy: Bool
}

extension Translation: Decodable {
    private enum CodingKeys: String, CodingKey {
        case content
        case fuzzy
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        // POEditor renvoie soit une String, soit un dictionnaire pour les pluriels.
        // On ne supporte que les singuliers — les pluriels retombent sur nil.
        content = try? container.decodeIfPresent(String.self, forKey: .content)
        fuzzy = (try container.decodeIfPresent(Int.self, forKey: .fuzzy) ?? 0) != 0
    }
}
