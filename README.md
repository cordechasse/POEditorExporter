# POEditorExporter

A command-line tool that pulls translations from [POEditor](https://poeditor.com)
and generates iOS `.strings` files ready to be consumed by your localization
pipeline.

Beyond raw translations, the generated `Localizable.strings` embed each term's
metadata (tags, POEditor comment, fuzzy state) as `.strings` comments, so
downstream tools can pick them up.

## Installation

Requirements:

- macOS 14 or later
- Swift 6 toolchain (bundled with Xcode 16+)

Build and install the `poeditor` binary into `/usr/local/bin`:

```console
sudo make release
```

Verify the installation:

```console
poeditor --help
```

## Usage

Run the `export` subcommand with your POEditor credentials and a destination
directory:

```console
poeditor export \
    --token <POEDITOR_READ_TOKEN> \
    --project_id <POEDITOR_PROJECT_ID> \
    --output ./path/to/localizables
```

### Options

| Option         | Required | Default                            | Description                                |
| -------------- | -------- | ---------------------------------- | ------------------------------------------ |
| `--token`      | yes      | —                                  | POEditor read API token                    |
| `--project_id` | yes      | —                                  | Numeric id of the POEditor project         |
| `--output`     | yes      | —                                  | Directory where the `.lproj/` folders land |
| `--apiPath`    | no       | `https://api.poeditor.com/v2`      | Base URL of the POEditor API               |

## Output layout

For each language returned by POEditor, the tool creates a standard iOS
`.lproj` folder under `--output`:

```
<output>/
├── translations_export.txt      # generation report (CLI version, date, languages…)
├── en.lproj/
│   ├── Localizable.strings      # full translations + metadata as comments
│   └── InfoPlist.strings        # only NS*/CF* keys, minimal format
├── fr.lproj/
│   ├── Localizable.strings
│   └── InfoPlist.strings
└── …
```

- `Localizable.strings` — every term from the project, sorted alphabetically,
  with a comment block above each entry carrying tags, POEditor comment and
  fuzzy state.
- `InfoPlist.strings` — only the terms whose key starts with `NS` or `CF`
  (Apple's convention for `Info.plist` usage descriptions). Emitted without
  comments and sorted, so it can be copied directly next to your
  `Info.plist`. The file is skipped for languages that have no matching key.
- `translations_export.txt` — plain-text report written once at the end,
  useful to diff or archive.

## `.strings` format

Each entry in `Localizable.strings` is composed of an optional metadata
comment block followed by the usual `"key" = "value";` line:

```
/* Shown on the first launch screen
@tags: onboarding, marketing
@deprecated: 3.2
Fuzzy */
"welcome_title" = "Welcome to the app";
```

The comment block is only emitted when at least one metadata line applies.
Lines appear in this order, each omitted when empty:

1. The POEditor **comment** verbatim (multi-line supported).
2. `@tags:` — the full comma-separated list of POEditor tags attached to
   the term.
3. `@deprecated: MAJOR.MINOR` — emitted when one of the tags matches the
   strict `deprecated_MAJOR.MINOR` pattern (see [Conventions](#conventions)).
4. `Fuzzy` — emitted when POEditor marks the translation as fuzzy.

Files are UTF-8 encoded and entries are sorted alphabetically by key to
keep diffs stable across runs.

## Conventions

### Placeholders

Translations must use named placeholders in curly braces, e.g. `{count}` or
`{name}`, rather than platform-specific tokens like `%@` or `%d`. This is a
cross-platform convention shared with Android, so the same POEditor project
can feed both codebases. Converting `{name}` into `%@` / `%d` is the
responsibility of the downstream pipeline consuming the generated
`.strings` (typically a small `sed` step or a build script).

### Deprecation tag

A translation is flagged as deprecated when it carries a POEditor tag that
**exactly** matches the pattern:

```
deprecated_MAJOR.MINOR
```

`MAJOR` and `MINOR` must be non-empty digit sequences (e.g. `deprecated_3.2`,
`deprecated_10.0`). Anything else — `deprecated`, `deprecated_v3.2`,
`deprecated_3`, `deprecated_3.2.1` — is treated as a plain tag and appears
only in the `@tags:` line.

When a term matches, an extra `@deprecated: MAJOR.MINOR` line is written in
the metadata block, letting downstream tools (SwiftGen templates, linters,
custom scripts) surface the deprecation in generated code.

### Value escaping

Values are escaped for the `.strings` format:

| Input       | Output |
| ----------- | ------ |
| `\`         | `\\`   |
| `"`         | `\"`   |
| newline     | `\n`   |
| CR          | `\r`   |
| tab         | `\t`   |
| `%`         | `%%`   |

Doubling `%` is safe because of the placeholder convention above: any `%`
that reaches the generator is a literal (e.g. `-20%`), never a format
specifier, so escaping it avoids runtime crashes in `String(format:)`.
Inside comment blocks, occurrences of `*/` in the POEditor comment are
neutralized as `* /` to prevent premature closing of the block.

## Development

Build a debug binary:

```console
swift build
```

Run the test suite (Swift Testing framework):

```console
swift test
```

## Going further

### Consuming `@deprecated:` from SwiftGen

The metadata written above each entry is plain Stencil-friendly text, so any
[SwiftGen](https://github.com/SwiftGen/SwiftGen) template can lift it into
the generated Swift code. The key fragment — dropped right before emitting
each string accessor — turns every `@deprecated: MAJOR.MINOR` line into a
proper Swift availability attribute:

```stencil
{% for line in string.comment|split:"\n" %}
  {% if line|hasPrefix:"@deprecated: " %}
  {% set version line|replace:"@deprecated: ","" %}
  @available(*, deprecated, message: "Deprecated in {{version}}")
  {% endif %}
{% endfor %}
```

Result on the caller side:

```swift
L10n.welcomeTitle
// ⚠️ 'welcomeTitle' is deprecated: Deprecated in 3.2
```

A full, ready-to-use template based on SwiftGen's default `flat-swift5`
with this deprecation block wired in is provided at
[`Examples/swiftgen/flat-swift5.stencil`](Examples/swiftgen/flat-swift5.stencil).

### End-to-end pipeline

A typical iOS workflow chains three steps: pull translations, normalize the
placeholders into iOS-native `%@` / `%d`, then run SwiftGen with the
template above. A generic shell script that does exactly that is provided
at [`Examples/scripts/update_translations.sh`](Examples/scripts/update_translations.sh)
— copy it, adjust the placeholder list to match your project, and drive it
with the `POEDITOR_TOKEN` / `POEDITOR_PROJECT_ID` environment variables.
