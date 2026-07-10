#!/usr/bin/env bash
set -euo pipefail

if ! command -v poeditor > /dev/null; then
  echo "poeditor is not installed. See https://github.com/cordechasse/POEditorExporter"
  exit 1
fi

: "${POEDITOR_TOKEN:?POEDITOR_TOKEN env var is required}"
: "${POEDITOR_PROJECT_ID:?POEDITOR_PROJECT_ID env var is required}"

output="./localizables"

# 1. Fetch translations from POEditor into <output>/<code>.lproj/
poeditor export \
    --token "$POEDITOR_TOKEN" \
    --project_id "$POEDITOR_PROJECT_ID" \
    --output "$output"

# 2. Convert cross-platform {name} placeholders into iOS-native format specifiers.
#    Adjust the list below to match the numeric placeholders used in your project.
find "$output" -type f -name "*.strings" -print0 | xargs -0 sed -i '' \
  -e "s/{total}/%d/g" \
  -e "s/{count}/%d/g" \
  -e "s/{num}/%d/g" \
  -e "s/{[a-zA-Z_0-9]*}/%@/g"

# 3. Generate the L10n Swift file (see Examples/swiftgen/flat-swift5.stencil)
swiftgen config run --config ./swiftgen.yml
