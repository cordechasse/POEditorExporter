@testable import POEditor
import Foundation
import Testing

@Suite("StringsFileGenerator")
struct StringsFileGeneratorTests {
    private let generator = StringsFileGenerator()

    // MARK: - Localizable.strings — metadata

    @Test("emits key/value pair without comment when no metadata")
    func minimalEntryHasNoCommentBlock() {
        let term = Term(term: "hello", tags: [], comment: nil, translation: Translation(content: "Bonjour", fuzzy: false))

        let output = generator.renderLocalizable([term])

        #expect(output == "\"hello\" = \"Bonjour\";\n")
    }

    @Test("includes @tags line when tags are present")
    func tagsAreInjectedInCommentBlock() {
        let term = Term(term: "hello", tags: ["ios", "onboarding"], comment: nil, translation: Translation(content: "Bonjour", fuzzy: false))

        let output = generator.renderLocalizable([term])

        #expect(output.contains("@tags: ios, onboarding"))
    }

    @Test("emits @deprecated line for tags matching deprecated_X.Y")
    func deprecatedTagIsExtractedAsVersion() {
        let term = Term(term: "old", tags: ["deprecated_3.2"], comment: nil, translation: Translation(content: "Vieux", fuzzy: false))

        let output = generator.renderLocalizable([term])

        #expect(output.contains("@deprecated: 3.2"))
    }

    @Test("does not emit @deprecated for tags with wrong format")
    func nonMatchingDeprecatedTagIsIgnored() {
        let term = Term(term: "old", tags: ["deprecated", "deprecated_v3.2", "deprecated_3"], comment: nil, translation: Translation(content: "Vieux", fuzzy: false))

        let output = generator.renderLocalizable([term])

        #expect(!output.contains("@deprecated:"))
    }

    @Test("keeps the POEditor comment on the first line of the block")
    func commentIsPreservedAboveTags() {
        let term = Term(term: "welcome", tags: ["ui"], comment: "Shown on first launch", translation: Translation(content: "Bienvenue", fuzzy: false))

        let output = generator.renderLocalizable([term])
        let expected = """
        /* Shown on first launch
        @tags: ui */
        "welcome" = "Bienvenue";

        """
        #expect(output == expected)
    }

    @Test("emits Fuzzy marker when translation is fuzzy")
    func fuzzyMarkerIsEmitted() {
        let term = Term(term: "hello", tags: [], comment: nil, translation: Translation(content: "Bonjour", fuzzy: true))

        let output = generator.renderLocalizable([term])

        #expect(output.contains("Fuzzy"))
    }

    @Test("keeps entries without translation as empty value")
    func emptyTranslationsAreKept() {
        let term = Term(term: "empty", tags: [], comment: nil, translation: nil)

        let output = generator.renderLocalizable([term])

        #expect(output == "\"empty\" = \"\";\n")
    }

    @Test("sorts entries alphabetically for git stability")
    func entriesAreSortedByKey() {
        let terms = [
            Term(term: "b_key", tags: [], comment: nil, translation: Translation(content: "B", fuzzy: false)),
            Term(term: "a_key", tags: [], comment: nil, translation: Translation(content: "A", fuzzy: false)),
        ]

        let output = generator.renderLocalizable(terms)
        let aIndex = output.range(of: "a_key")!.lowerBound
        let bIndex = output.range(of: "b_key")!.lowerBound

        #expect(aIndex < bIndex)
    }

    // MARK: - Value escaping

    @Test("escapes double quotes in value")
    func escapesDoubleQuotesInValue() {
        let term = Term(term: "k", tags: [], comment: nil, translation: Translation(content: #"say "hi""#, fuzzy: false))

        let output = generator.renderLocalizable([term])

        #expect(output.contains(#""k" = "say \"hi\"";"#))
    }

    @Test("escapes backslash in value")
    func escapesBackslashInValue() {
        let term = Term(term: "k", tags: [], comment: nil, translation: Translation(content: #"path\to"#, fuzzy: false))

        let output = generator.renderLocalizable([term])

        #expect(output.contains(#""k" = "path\\to";"#))
    }

    @Test("escapes newlines and tabs in value")
    func escapesControlCharactersInValue() {
        let term = Term(term: "k", tags: [], comment: nil, translation: Translation(content: "line1\nline2\tend", fuzzy: false))

        let output = generator.renderLocalizable([term])

        #expect(output.contains(#""k" = "line1\nline2\tend";"#))
    }

    @Test("doubles literal percent to avoid String(format:) interpretation")
    func doublesLiteralPercent() {
        let term = Term(term: "promo", tags: [], comment: nil, translation: Translation(content: "-20%", fuzzy: false))

        let output = generator.renderLocalizable([term])

        #expect(output.contains(#""promo" = "-20%%";"#))
    }

    @Test("preserves unicode characters as-is")
    func preservesUnicode() {
        let term = Term(term: "emoji", tags: [], comment: nil, translation: Translation(content: "🚀 café", fuzzy: false))

        let output = generator.renderLocalizable([term])

        #expect(output.contains(#""emoji" = "🚀 café";"#))
    }

    @Test("neutralizes */ in a comment to avoid closing the block early")
    func sanitizesCommentBlockClose() {
        let term = Term(term: "k", tags: [], comment: "look at /path/*/foo */", translation: Translation(content: "v", fuzzy: false))

        let output = generator.renderLocalizable([term])

        // Un seul `*/` restant : celui qui ferme légitimement le bloc de commentaire.
        #expect(output.components(separatedBy: "*/").count - 1 == 1)
        // Le `*/` de l'input a bien été neutralisé.
        #expect(output.contains("* /"))
    }

    // MARK: - InfoPlist.strings

    @Test("infoPlist output has no comment block")
    func infoPlistIsMinimal() {
        let term = Term(term: "NSCameraUsageDescription", tags: ["ios"], comment: "Camera", translation: Translation(content: "Access needed", fuzzy: true))

        let output = generator.renderInfoPlist([term])

        #expect(output == "\"NSCameraUsageDescription\" = \"Access needed\";\n")
    }

    @Test("infoPlist entries are sorted")
    func infoPlistIsSorted() {
        let terms = [
            Term(term: "NSPhotoLibraryUsageDescription", tags: [], comment: nil, translation: Translation(content: "Photo", fuzzy: false)),
            Term(term: "NSCameraUsageDescription", tags: [], comment: nil, translation: Translation(content: "Camera", fuzzy: false)),
        ]

        let output = generator.renderInfoPlist(terms)
        let camera = output.range(of: "NSCameraUsageDescription")!.lowerBound
        let photo = output.range(of: "NSPhotoLibraryUsageDescription")!.lowerBound

        #expect(camera < photo)
    }
}
