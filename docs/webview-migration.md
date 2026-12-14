# WebView → mc-app migration

A series started in the testing week of December 2026 (mc-webui `docs/v3/test-feedback-2026-12.md`, T10).
The tools the app still opens in a WebView of the server's web UI get native screens, one part at a time.
Marek names each part; one coordinating session keeps this file up to date.

Rules for every part:

- Built on the branch the next beta comes from (as of 2026-12-14: `claude/elegant-shamir-fe24fc`, T9, not on
  `main`). Nothing is merged into `main` without Marek's yes. No version bump or release in a part.
- `/api/v1` as it is. A part that needs an API change stops and is reported; the mc-webui repo is not edited here.
- One commit (or a small series) per part, strings in EN and PL, widget tests, `flutter analyze` clean.
- When a native screen replaces a web tool, the web tile goes away (no two ways to the same thing).

## Web tools the app opens

| Where in the app | Tool (web path) | Who | State |
|---|---|---|---|
| Repeater page, "In the web UI" | Command line (`/repeaters/manage?tool=cli`) | owner | **native, part 1** (`RepeaterConsolePage`) |
| Repeater page, "In the web UI" | Settings (`tool=settings`) | owner | web |
| Repeater page, "In the web UI" | Regions (`tool=regions`) | owner | web |
| Repeater page, "In the web UI" | Neighbours (`tool=neighbors`) | owner | web |
| Repeater page, "In the web UI" | Messages routed through it (Path Analyzer, `token=`) | all | web |
| Repeater page (server without `web.embed`) | The whole repeater page (`/repeaters/manage`) | owner | web |
| Web tools | Path Analyzer (`/path-analyzer`) | all | web |
| Web tools | Archive of a day (`/?archive=`) | all | web |
| Web tools, Contacts menu | Contact cleanup (`/contacts/manage?section=cleanup`) | all (writes: owner) | web |
| Web tools, Radio tab | Analyzer templates (`/?open=settings&tab=analyzer`) | all | native on revision 10 (`analyzers.write`), web before |
| Web tools, Radio tab | MQTT observer (`/?open=settings&tab=observer`) | owner | native on revision 10 (`observer`), web before |
| Web tools | Diagnostics (`/?open=settings&tab=diagnostics`) | owner | web |
| Web tools | System log (`/logs`) | owner | web |
| Web tools | Console of the companion radio (`/console`) | owner | web |
| Web tools | Backups (`/?open=backups`) | owner | web |
| Web tools | Updater (`/?open=updater`) | owner | web |
| Web tools, server list | The whole web UI (`/`) | all | web (stays: the fallback for everything) |
| Contact details | Path Analyzer: messages of a sender / through a repeater | all | web |
| Route map | Path Analyzer: one message and its copies | all | web |

## Parts

### Part 1: repeater command line (T10), 2026-12-14

`lib/features/radio/repeater_console_page.dart`, `repeater_console.dart`; the repeater page's new "Command line"
section opens it (owner). `MeshBackend.repeaterCli` runs the operation `repeater.cli`.

- Commands go out as typed (only the blanks around them are dropped, as the server does), so custom firmware
  commands pass. One at a time; cancel while it waits when the server allows it. No auto-retry: a command that got
  no reply "may have been done" (the kind is not read-only).
- History per server and repeater (50 commands, no repeats, newest first in the picker) and the transcript of the
  last 100 commands with replies, kept in `data_<server>_repeater_console.json` (removed with the server). Older
  entries are faded above a line, as in the web Console. The menu clears the history or the window, each alone.
- The console's state lives in a provider per server and repeater (`cliConsoleProvider`), not in the page: a
  reply that comes after the page closed still lands in the transcript, and the page opened again shows the command
  still waiting. `repeater.cli` came with the rest of G9 (mc-webui `b098ad6`, the same commit as `repeater.login`),
  so no feature check: every server the repeater page works with has it.
- As in the companion's Console, a history button sits left of the field (newest first). The quick commands under
  the window are the user's favourites, shared by every repeater (`cliFavoritesProvider`,
  `repeater_console_favorites.json`): the menu opens an editor to add (the field's text is offered), remove, reorder
  and restore the defaults (`ver`, `clock`, `get name`, `get radio`, `get tx`, `neighbors`). Added 2026-12-14 at
  Marek's request.
- Commands that carry a secret (`password …`, `set guest.password …`, `set prv.key …`) are never kept in the
  history and show masked (a tap puts back only the command words); the server masks a changed admin password in the
  reply. Replies are stored as they came: `get guest.password` leaves that password in the transcript file until the
  window is cleared.
- Lock-out commands (`poweroff`, `shutdown`, `erase`, `start ota`, `clkreboot`, `tempradio`, `set radio`,
  `set freq`, `set prv.key`) ask for the repeater's name and send it as `confirm_name`. The server refuses them
  without it with a bare 400 `invalid_request` (no field), so the app keeps its own copy of the list, in step with
  `_LOCK_OUT` in mc-webui `app/domain/repeater_cli.py`. A server-side change of that list needs the copy updated.
- 160 bytes per command are checked on the phone; the server's own words are shown for its refusals (the 159-byte
  limit of an old companion, `region load`).

## Next

Waiting for Marek to name part 2. Candidates from the table, in the order the repeater page shows them: settings,
regions, neighbours.
