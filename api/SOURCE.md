# Source of openapi-v1.json

| | |
|---|---|
| Repository | MarekWo/mc-webui, branch `v3` (revision 10 from branch `claude/v3-api-rev10-observer-ad21fe` until it is merged) |
| Server commit pinned | `134b94d` (api_revision 10) |
| Last commit that changed the file | revision 10: analyzer writes (`include_disabled`, POST/PATCH/DELETE, default), `GET /observer`, observer settings and brokers (features `analyzers.write`, `observer`, `ws.observer_status`); revision 9 made `RadioStats.battery_read_at` required (the app reads stats as a raw map); revision 8: `POST /api/v1/auth/web-session-code` (features `auth.web_session`, `web.embed`); revision 7 added `/settings/chat`, `/repeaters/sessions`, `/repeaters/{key}/session`, `Message.repeaters` |
| File | `docs/v3/openapi-v1.json` |
| sha256 | `45f6921b8b3b73fd0fde5990a1dfb4253b52cc691fb3255c214700ecdef5d597` |
| Generator | openapi-generator-cli v7.28.0 (Docker image `openapitools/openapi-generator-cli:v7.28.0`), generator `dart-dio`, `serializationLibrary=json_serializable`, `enumUnknownDefaultCase=true` (no enum name mappings since revision 3) |

The client jumped from revision 3 to 6 at once. Revision 4 made `Message.sender_prefix` and
`Conversation.contact_prefix` required keys (nullable values): the generated client now needs a
server at revision 4 or later (every deployed v3 server is at 5 or later).

To update: copy the file from the server repository, update this table, run `tool/generate_api.sh`, commit the spec and `packages/mc_api` together.
