import ArgumentParser

@main
public struct POEditor: AsyncParsableCommand {
    public static let configuration = CommandConfiguration(
        abstract: "POEditor command-line tool",
        version: poeditorVersion,
        subcommands: [
            FetchTranslationsCommand.self,
        ]
    )

    public init() {}
}
