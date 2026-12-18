#!/usr/bin/env bash
# Regenerates packages/mc_api from api/openapi-v1.json (see api/SOURCE.md).
# Needs Docker and the Flutter/Dart SDK on PATH.
set -euo pipefail
cd "$(dirname "$0")/.."
rm -rf packages/mc_api
# Keys later revisions made required stay optional (older servers).
mkdir -p build
python tool/spec_compat.py api/openapi-v1.json build/openapi-v1.compat.json
MSYS_NO_PATHCONV=1 docker run --rm -v "$(pwd -W 2>/dev/null || pwd):/work" \
  openapitools/openapi-generator-cli:v7.28.0 generate \
  -i /work/build/openapi-v1.compat.json -g dart-dio -o /work/packages/mc_api \
  --additional-properties=pubName=mc_api,pubVersion=1.0.0,pubDescription="Generated client of the mc-server /api/v1",serializationLibrary=json_serializable,enumUnknownDefaultCase=true,pubLibrary=mc_api,pubAuthor=mc-app,pubHomepage= \
  --enum-name-mappings value=valueRead \
  --skip-validate-spec
cd packages/mc_api
# json_serializable emits null-aware elements: needs Dart >= 3.8 (api-v1-gaps.md section 4)
sed -i "s/sdk: '>=3.5.0 <4.0.0'/sdk: '>=3.8.0 <4.0.0'/; s/^homepage: *$/publish_to: none/" pubspec.yaml
rm -rf .openapi-generator-ignore test git_push.sh .travis.yml
dart pub get
dart run build_runner build --delete-conflicting-outputs
