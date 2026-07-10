@testable import POEditor
import Foundation
import Testing

@Suite("Language directories")
struct LanguageDirectoriesTests {
    private let output = URL(fileURLWithPath: "/tmp/exports", isDirectory: true)

    @Test("target directory appends <code>.lproj")
    func targetDirectoryAppendsLproj() {
        let language = Language(name: "French", code: "fr")

        let directory = language.getTargetDirectory(from: output)

        #expect(directory.lastPathComponent == "fr.lproj")
        #expect(directory.deletingLastPathComponent().path == "/tmp/exports")
    }

    @Test("translation file lives inside the language lproj")
    func translationFileInsideLproj() {
        let language = Language(name: "English", code: "en")

        let file = language.getTargetTranslationFile(from: output)

        #expect(file.lastPathComponent == "Localizable.strings")
        #expect(file.deletingLastPathComponent().lastPathComponent == "en.lproj")
    }
}
