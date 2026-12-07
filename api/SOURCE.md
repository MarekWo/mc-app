# Source of openapi-v1.json

| | |
|---|---|
| Repository | MarekWo/mc-webui, branch `v3` |
| Server commit pinned | `ef9bf9f` (api_revision 6) |
| Last commit that changed the file | revision 6: `POST /api/v1/auth/demo-device` (feature `auth.demo_device`), `paired_via: demo` |
| File | `docs/v3/openapi-v1.json` |
| sha256 | `aed9d4ff8ca5ed821f52f2686181686a8af5bfeddc3c928edb83c055ca713c7e` |
| Generator | openapi-generator-cli v7.28.0 (Docker image `openapitools/openapi-generator-cli:v7.28.0`), generator `dart-dio`, `serializationLibrary=json_serializable`, `enumUnknownDefaultCase=true` (no enum name mappings since revision 3) |

The client jumped from revision 3 to 6 at once. Revision 4 made `Message.sender_prefix` and
`Conversation.contact_prefix` required keys (nullable values): the generated client now needs a
server at revision 4 or later (every deployed v3 server is at 5 or later).

To update: copy the file from the server repository, update this table, run `tool/generate_api.sh`, commit the spec and `packages/mc_api` together.
