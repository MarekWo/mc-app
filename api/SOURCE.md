# Source of openapi-v1.json

| | |
|---|---|
| Repository | MarekWo/mc-webui, branch `claude/quirky-booth-381052` (revision 14, not on `v3` yet) |
| Server commit pinned | `368ae60` (api_revision 14: 409 `not_on_device`, contact cleanup, `OperationWithResult.progress`; features `dm.not_on_device`, `contacts.cleanup`, `contacts.cleanup.nightly`, `operations.progress`) |
| Last commit that changed the file | revision 13: `Message.echo_state` / `auto_resent` / `rssi`, `Echo.rssi`, `Settings.channel_resend`, DM echoes; revision 10: analyzer writes (`include_disabled`, POST/PATCH/DELETE, default), `GET /observer`, observer settings and brokers (features `analyzers.write`, `observer`, `ws.observer_status`); revision 9 made `RadioStats.battery_read_at` required (the app reads stats as a raw map); revision 8: `POST /api/v1/auth/web-session-code` (features `auth.web_session`, `web.embed`); revision 7 added `/settings/chat`, `/repeaters/sessions`, `/repeaters/{key}/session`, `Message.repeaters` |
| File | `docs/v3/openapi-v1.json` |
| sha256 | `4a29368fa138509c0306e93409353f91bca2d8cf138fd42d08c37896f7e7e7ea` |
| Generator | openapi-generator-cli v7.28.0 (Docker image `openapitools/openapi-generator-cli:v7.28.0`), generator `dart-dio`, `serializationLibrary=json_serializable`, `enumUnknownDefaultCase=true` (no enum name mappings since revision 3) |

The client jumped from revision 3 to 6 at once. Revision 4 made `Message.sender_prefix` and
`Conversation.contact_prefix` required keys (nullable values): the generated client now needs a
server at revision 4 or later (every deployed v3 server is at 5 or later).

Revision 11 made `RepeaterSession.fw_ver_level` / `last_answer_at` / `role` / `unanswered` and
`RepeaterLoginResult.fw_ver_level` required. The client must still read older servers, so
`tool/generate_api.sh` generates from a copy made by `tool/spec_compat.py`, which turns keys
required after revision 10 optional again (listed in that script). The spec file here stays the
server's, byte for byte.

To update: copy the file from the server repository, update this table, run `tool/generate_api.sh`, commit the spec and `packages/mc_api` together.
