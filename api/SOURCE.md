# Source of openapi-v1.json

| | |
|---|---|
| Repository | MarekWo/mc-webui, branch `v3` |
| Server commit pinned | `396245e` (api_revision 8) |
| Last commit that changed the file | revision 8: `POST /api/v1/auth/web-session-code` (features `auth.web_session`, `web.embed`); revision 7 added `/settings/chat`, `/repeaters/sessions`, `/repeaters/{key}/session`, `Message.repeaters` |
| File | `docs/v3/openapi-v1.json` |
| sha256 | `b5e1f9418f002c4ccba41c912d9282b21719a3e4d26754f7d9d955a4adb917c2` |
| Generator | openapi-generator-cli v7.28.0 (Docker image `openapitools/openapi-generator-cli:v7.28.0`), generator `dart-dio`, `serializationLibrary=json_serializable`, `enumUnknownDefaultCase=true` (no enum name mappings since revision 3) |

The client jumped from revision 3 to 6 at once. Revision 4 made `Message.sender_prefix` and
`Conversation.contact_prefix` required keys (nullable values): the generated client now needs a
server at revision 4 or later (every deployed v3 server is at 5 or later).

To update: copy the file from the server repository, update this table, run `tool/generate_api.sh`, commit the spec and `packages/mc_api` together.
