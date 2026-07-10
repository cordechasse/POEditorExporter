//
//  StringsFileGenerator.swift
//  POEditor
//
//  Created by Nicolas Bush on 10/07/2026.
//

import Foundation

/// Génère le contenu d'un fichier `.strings` iOS à partir d'une liste de `Term`.
///
/// Deux formats supportés :
/// - `Localizable.strings` : inclut les métadonnées (`@tags`, `@deprecated`, `Fuzzy`)
///   dans un commentaire au-dessus de chaque entrée, exploitable ensuite par SwiftGen.
/// - `InfoPlist.strings` : format minimal sans commentaires.
struct StringsFileGenerator {
    private static let deprecatedTagPrefix = "deprecated_"

    /// Sortie pour `Localizable.strings` avec métadonnées.
    func renderLocalizable(_ terms: [Term]) -> String {
        let sorted = terms.sorted { $0.term < $1.term }
        return sorted.map(renderEntryWithMetadata).joined(separator: "\n\n") + "\n"
    }

    /// Sortie pour `InfoPlist.strings` : uniquement `"key" = "value";`.
    func renderInfoPlist(_ terms: [Term]) -> String {
        let sorted = terms.sorted { $0.term < $1.term }
        return sorted.map(renderMinimalEntry).joined(separator: "\n") + "\n"
    }

    // MARK: - Rendering

    private func renderEntryWithMetadata(_ term: Term) -> String {
        let commentBlock = buildCommentBlock(for: term)
        let entry = renderMinimalEntry(term)
        return commentBlock.map { "\($0)\n\(entry)" } ?? entry
    }

    private func renderMinimalEntry(_ term: Term) -> String {
        let key = escapeKey(term.term)
        let value = escapeValue(term.translation?.content ?? "")
        return "\"\(key)\" = \"\(value)\";"
    }

    private func buildCommentBlock(for term: Term) -> String? {
        var lines: [String] = []

        if let comment = term.comment, !comment.isEmpty {
            lines.append(sanitizeCommentText(comment))
        }
        if !term.tags.isEmpty {
            lines.append("@tags: \(term.tags.joined(separator: ", "))")
        }
        if let version = deprecatedVersion(from: term.tags) {
            lines.append("@deprecated: \(version)")
        }
        if term.translation?.fuzzy == true {
            lines.append("Fuzzy")
        }

        guard !lines.isEmpty else { return nil }
        return "/* \(lines.joined(separator: "\n")) */"
    }

    /// Extrait la version d'un tag `deprecated_MAJOR.MINOR`. Retourne `nil` si aucun tag
    /// ne matche exactement ce format (ex : `deprecated`, `deprecated_v3.2`, `deprecated_3`).
    private func deprecatedVersion(from tags: [String]) -> String? {
        for tag in tags where tag.hasPrefix(Self.deprecatedTagPrefix) {
            let version = String(tag.dropFirst(Self.deprecatedTagPrefix.count))
            if isValidMajorMinor(version) {
                return version
            }
        }
        return nil
    }

    private func isValidMajorMinor(_ version: String) -> Bool {
        let parts = version.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count == 2 else { return false }
        return parts.allSatisfy { !$0.isEmpty && $0.allSatisfy(\.isNumber) }
    }

    // MARK: - Escaping

    /// Échappe une valeur de traduction pour le format `.strings`.
    ///
    /// Convention Openrunner : les placeholders utilisent `{name}` uniquement.
    /// Tout `%` rencontré est donc littéral et doit être doublé pour éviter
    /// une interprétation par `String(format:)`.
    private func escapeValue(_ raw: String) -> String {
        var result = ""
        result.reserveCapacity(raw.count)
        for scalar in raw.unicodeScalars {
            switch scalar {
                case "\\": result += "\\\\"
                case "\"": result += "\\\""
                case "\n": result += "\\n"
                case "\r": result += "\\r"
                case "\t": result += "\\t"
                case "\0": result += "\\0"
                case "%": result += "%%"
                default: result.unicodeScalars.append(scalar)
            }
        }
        return result
    }

    private func escapeKey(_ raw: String) -> String {
        raw
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
    }

    /// Neutralise `*/` dans le texte d'un commentaire pour ne pas rompre le bloc.
    private func sanitizeCommentText(_ raw: String) -> String {
        raw.replacingOccurrences(of: "*/", with: "* /")
    }
}
