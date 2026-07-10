//
//  POEditorRepository.swift
//  POEditor
//
//  Created by Nicolas Bush on 10/07/2026.
//

import Foundation

struct POEditorRepository : Sendable {
    let configuration: POEditorConfiguration

    init(configuration: POEditorConfiguration) {
        self.configuration = configuration
    }
}
