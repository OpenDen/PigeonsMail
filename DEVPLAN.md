# DEVPLAN: PigeonMail restore point

This file is the handover for AI agents and developers. It records what is built, where it lives,
what is still unverified, and how to restart a later phase. Later phases: Phase 2 Rust-based WYSIWYG viewer and editor, Phase 3 Calendar, Phase 4 advanced notification systems. The user-facing description is in [README.md](./README.md). Keep this file current when a milestone changes.

Last updated: 2026-11-11. Git HEAD at the time: `f78e193` ("Beta 1.0 (All main screen, grouping)").

## 1. Status summary

| Area | State |
| --- | --- |
| Phase 1 (mail client) | Feature-complete in code. Live-mailbox, interactive UI and release-runtime checks are pending. |
| Filter row and Group By | Built. Icon-only circular chips with tooltips, one line, 3-state Group By. Needs visual check in the running app. |
| Memory targets | Targets only (Idle 22 MB open, 2 MB minimized, max 140 MB heavy). **Not measured.** |
| Phase 2 | Rust based WYSWYG viewer & editor. |
| Phase 3 | Calendar. One disabled placeholder button and a reserved `events` table exist. |
| Phase 4 | Advanced Notification Systems|

Uncommitted at the time of writing: `README.md` rewrite, `AGENTS.md` reference update, and this file.
Check `git status` before assuming a clean base.

## 2. What was done (chronological, most recent last)

1. **Phase 1 milestones 1A to 1D** implemented: store (SQLCipher), net (IMAP/SMTP/OAuth), render
   (MIME and litehtml), app (Slint UI, list, reader, compose, rules, labels).
2. **Filter row polish** (commit `89303e5` and later):
   - Icon-only `NeuChip` (36 px circle, 20 px icon, tooltip) for Group By, unread, starred, attachments.
   - `ToolButton` compact icon slot for select all, clear selection and trash.
   - New glyphs in `MailIcon.path-for`: `select-all`, `clear`, `indent`.
3. **Group By, 3-state cycle**, driven by `group-mode` (0 off, 1 domain groups with address sub-groups
   expanded, 2 address sub-groups folded):
   - `group-by-domain` is `group-mode > 0`.
   - `MessageListModel::set_sub_expanded` is set from `app.rs` `apply_query` (`ui.get_group_mode() == 1`).
   - Sub-group state per address is a shared `collapsed` set; a header click flips it.
   - Sub-group headers show only when `group-by-domain && !m.domain-collapsed`.
4. **Unread row spacing** increased from 2 px to 6 px so sender and subject do not crowd.
5. **Feature list and README rewrite**: README is now a feature-wise plan with the "Why PigeonMail" section.
   `DEVPLAN.md` was removed and recreated (this file). `AGENTS.md` now points to README and this file.

### Decisions and reasons

- Sub-groups are present from the first Group By click; the second click folds them. An earlier version
  that enabled sub-groups only on the second click was rejected by the user and must not come back.
- Icons are hand-drawn path strings, not an icon font, so there is no font dependency.
- Memory numbers are targets. Do not present them as measured until the release build is measured.
- Keep Phase 3 (Calendar) out of Phase 1 work unless explicitly requested.

## 3. Files and folders

| Path | Purpose | Key items |
| --- | --- | --- |
| `Cargo.toml`, `Cargo.lock` | Workspace manifest (five crates) | |
| `AGENTS.md` | Agent guidance for this repo | Points to README and this file |
| `README.md` | User-facing features, architecture, build, privacy | Roadmap section |
| `DEVPLAN.md` | This restore point | |
| `.cargo\config.toml` | Cargo config | |
| `scripts\dev-env.ps1` | Sets PATH and env (Strawberry Perl for vendored OpenSSL). Dot-source before `cargo` | |
| `mainExe.bat` | Helper batch launcher | |
| `Assets\` | `PigeonMail.png`, `favicon.ico` | |
| `docs\` | `index.html`, `privacy.html`, `terms.html` (static pages) | |
| `crates\core\` | Domain types, commands/events, rule evaluation, compose helpers (`src\compose.rs`) | No network or DB code |
| `crates\store\` | SQLCipher persistence | `src\lib.rs` (schema incl. reserved `events` table, line ~100), `src\queries.rs` (`order_by` sorts domain then address), `src\keystore.rs` (keyring), `src\legacy.rs` (Mailthin migration) |
| `crates\net\` | OAuth, IMAP, SMTP, remote image fetch, worker tasks | `src\oauth.rs`, `src\imap.rs`, `src\smtp.rs`, `src\remote.rs`, `src\worker.rs` (`spawn_account`, body worker), `src\events.rs` (`SyncEvent`, `FetchedMessage`). `oauth-secrets\google-client-secret.txt` is git-ignored; never commit it |
| `crates\render\` | MIME and HTML rendering | `src\mime.rs`, `src\view.rs`, `src\lib.rs` |
| `crates\app\` | Slint UI and wiring | See below |
| `crates\app\src\app.rs` | Main app wiring, `apply_query`, `on!` callbacks, event loop (~2900 lines) | Entry for most UI changes |
| `crates\app\src\list_model.rs` | Message list model, grouping, `to_item`, sub-group state, unit tests | `sub_expanded`, `set_sub_expanded` |
| `crates\app\src\sync_bridge.rs` | Single store-writer thread persisting worker events | `spawn_store_writer` |
| `crates\app\src\compose.rs`, `actions.rs`, `format.rs`, `image_cache.rs`, `memory.rs`, `notify.rs`, `tray.rs` | Compose, message actions, formatting, image cache, memory helpers, notifications, tray | |
| `crates\app\ui\main.slint` | Main window: sidebar, filter row (~line 380 to 410), group headers (~415 to 470), unread row (~515 to 560), disabled Calendar button (~line 360) | `group-mode`, `group-by-domain` |
| `crates\app\ui\widgets.slint` | `MailIcon` glyphs, `Tip`, `ToolButton`, `NeuChip` | `controlled` flag on `NeuChip` |
| `crates\app\ui\compose.slint`, `manage.slint`, `theme.slint` | Compose window, manage dialogs, theme tokens | |
| `vendor\litehtml\` | Vendored Rust binding for litehtml | |
| `vendor\litehtml-sys\` | Vendored C++ litehtml with MSVC patches | `PATCHES.txt` lists local patches. Read before updating |

## 4. Phase 1 scope (implemented, unverified where noted)

- Accounts: Gmail OAuth (sign-in and account creation verified; refresh and restart pending),
  Outlook OAuth (needs `PIGEONMAIL_MICROSOFT_CLIENT_ID` and live test), IMAP/SMTP with password or app password.
- Sync: 30-day header sync, IDLE on Inbox with polling fallback, reconciliation, on-demand body fetch (40 MiB limit).
- List and filters: unified inbox or folder, search (`/`), unread, starred, attachments, Group By 3-state,
  select all, clear selection, move to Trash, multi-select.
- Reader: HTML and text, remote images blocked by default, link confirmation, text selection, Ctrl+C.
- Compose: Markdown with preview, SMTP STARTTLS 587, Sent copy, reply, reply all, forward.
- Rules and labels with dry run.
- Security: Credential Manager for secrets, SQLCipher database, `BODY.PEEK[]` reads, no secrets or bodies in logs.

## 5. Phase 3: Calendar (restart guide)

### Goal

Calendar with Google Calendar and CalDAV sync, local event storage with recurrence, calendar views,
offline viewing, invitation responses, and reminders.

### Hooks already in place

- `crates\store\src\lib.rs` (~line 100): `-- Reserved for Phase 3 (Calendar)` and `events` table. Review the schema
  before changing it; it has not been used by any code yet.
- `crates\app\ui\main.slint` (~line 360): Calendar button, `enabled: false`, tooltip "Calendar arrives in Phase 2".
  Enable it only when a calendar view exists.

### Suggested order

1. **Schema and store API** (`crates\store`): finalize `events` (recurrence rule, time zone, UID, etag, account id), add
   query functions in `queries.rs`, add store tests.
2. **Core types** (`crates\core`): event, recurrence and reminder types with no network or DB code.
3. **Net sync** (`crates\net`): Google Calendar API and CalDAV fetchers, emitting new `SyncEvent` variants in `events.rs`.
   Reuse the worker pattern in `worker.rs`. Keep writes going through the store-writer in `sync_bridge.rs`.
4. **OAuth scopes**: request calendar scopes only when this phase starts. Update `oauth.rs` and document in README.
5. **UI** (`crates\app\ui`): a new calendar view and sidebar toggle. Keep UI state bounded (see `app.rs` memory notes).
6. **Reminders**: reuse `notify.rs`.

### Risks to keep in mind

- Recurrence expansion is easy to get wrong across time zones; test DST boundaries.
- Calendar scopes are sensitive for Google verification; plan that before release.
- Keep the mail-only memory targets in mind; a calendar view must not hold large event lists in RAM.

## 6. Technical notes for agents

- **Build (Windows):** dot-source `scripts\dev-env.ps1` in each new PowerShell session, then `cargo`.
  Release build uses fat LTO and takes several minutes. A debug build takes about 11 to 14 minutes on a cold cache.
- **Test:** `cargo test -p pigeonmail-app -p pigeonmail-core -p pigeonmail-net -p pigeonmail-render -p pigeonmail-store`.
  The keyring round-trip test is `#[ignore]` and writes a Credential Manager entry: run it with `-- --ignored` only on purpose.
- **Linker warnings:** `LNK4099` for `ossl_static.pdb` is harmless. Check for `test result:` lines, not exit code alone.
- **Transient file errors in `target\`** have happened; retry before investigating.
- **Slint:** `NeuChip` flips `active` itself unless `controlled` is true. `Tip` is a `PopupWindow` shown from `changed active`.
  Tooltips need about one second of hover in the running app.
- **Threading:** Tokio runs account workers; a single store-writer thread owns writes; the UI drains worker updates on a 150 ms timer.
  The UI and writer use separate SQLCipher connections.
- **Known small issue:** the `collapsed` set in `list_model.rs` is not cleared when Group By changes state, so a manual
  sub-group flip can persist across states. Decide whether to clear it on state change.
- **Data paths:** DB at `%APPDATA%\PigeonMail\mail.db` (override `PIGEONMAIL_DATA_DIR`). Keyring service `pigeonmail`.
  Mailthin migration is in `crates\store\src\legacy.rs`.
- **Never commit** credentials, tokens, keys, real mail, or `oauth-secrets\`.

## 7. Open verification items

- [ ] Visual check of the filter row and tooltips in the running app (hover about one second).
- [ ] Group By 3-state cycle: domain groups expanded, sub-groups folded, grouping off.
- [ ] Gmail refresh and restart; Outlook sign-in with a client ID.
- [ ] Live IMAP checks: sync, IDLE, body fetch, archive, delete, star, reconciliation.
- [ ] Send with attachments and Sent copy; failed-send recovery.
- [ ] Interactive checks: links, selection, dialogs, remote-image opt-in, window sizes.
- [ ] Memory measurement of the release build (idle open, minimized, heavy operations) against the targets in README.
- [ ] Installer, icon and CI; clean-machine install.

## 8. Proposed features (backlog, not started)

Ideas for later phases. None is scheduled. Each row notes feasibility and constraints.

### Sending controls

| Feature | Idea | Notes |
| --- | --- | --- |
| Scheduled send | Presets: 10, 15, 20, 30, 40 minutes, plus a custom time. | Store in an encrypted `outbox` table with `send_at`. A scheduler sends when due. Sending only happens while the app runs; overdue items send at next launch, after a prompt. Survives restart because the queue is in the database. |
| Send on exit or restart | When the app closes with queued mail, ask: send now, keep queued, or cancel. | Needs the outbox above. Without a running app, nothing can send. A Windows background service or Task Scheduler entry would be a separate phase. |
| Undo send | 5 to 30 second grace window before SMTP is contacted. | Cheapest high-value item. Only a delay before the send call. |
| Outbox view | List queued and failed messages; edit, reschedule or cancel. | Shows state clearly, so scheduled and failed mail is never silent. |
| Send status | Show "Queued", "Sending", "Sent to server", "Sent copy saved", "Failed". | Builds on the current Sent-copy reporting. |

### Snooze and reminders

| Feature | Idea | Notes |
| --- | --- | --- |
| Snooze | Hide a message until later today, tomorrow, next week, or a chosen time. | Local-only first: a `snoozed` table keyed by message id, cleared when due. Messages that come due while the app is closed reappear at next launch. Provider-side snooze is not standard across IMAP providers, so skip it. |
| Follow-up reminder | For sent mail, remind if no reply by a chosen date. | Local reminder table. Match replies by thread headers (`In-Reply-To`, `References`). |
| Attachment reminder | Warn when a draft mentions an attachment but has none. | Local text check on compose. Cheap and common. |

### Read and delivery status

| Feature | Idea | Notes |
| --- | --- | --- |
| Read receipt request | Add `Disposition-Notification-To` (RFC 8098) to outgoing mail. | The recipient's client decides whether to send a receipt, and many ignore or deny it. Show "requested", not "read". |
| Read receipt display | Parse incoming `multipart/report` read receipts and show "Read by recipient" on the Sent item. | Only as reliable as the recipient's client. |
| Delivery failure | Parse incoming bounce messages (DSN, `multipart/report`) and mark the Sent item as failed. | Reliable for bounces the server sends. Show the bounce reason. |
| Read tracking pixels | **Not recommended.** | Conflicts with the app's privacy stance: remote images are blocked by default and tracking pixels are a privacy harm. Do not build this. Read receipts above are the honest alternative. |

### Industry-standard features

| Feature | Idea | Notes |
| --- | --- | --- |
| Command palette | Ctrl+K to run any action or search by name. | Helps with a growing shortcut set. |
| Search operators | `from:`, `to:`, `subject:`, `has:attachment`, `is:unread`, `before:`, `after:`. | Extends the existing FTS query in `crates\store\src\queries.rs`. |
| Templates and signatures | Saved replies and a signature per account. | Local storage; no provider sync. |
| Unsubscribe | Detect `List-Unsubscribe` and one-click unsubscribe (RFC 8058). | Only POST to the URL the sender provides, and confirm first. |
| Phishing and link warnings | Flag links whose text and target domain differ. | Builds on the existing link confirmation. |
| Smart folders | Saved searches or rule-based folders, such as "Newsletters". | Built on existing rules and search. |
| Threads | Group replies by `References`/`In-Reply-To`. | Changes list model; plan carefully against the memory targets. |
| Pin and mute | Pin important messages; mute a thread. | Local flags. |
| Keyboard-only use and accessibility | Full keyboard navigation and screen-reader labels. | Check Slint accessibility support before promising it. |
| Backup and import | Export the encrypted database and import mbox files. | Export must keep the encryption and not write keys to plain files. |

### Suggested order

1. Undo send and the outbox (foundation for scheduled send and status).
2. Scheduled send with presets, then send-on-exit prompt.
3. Snooze (local) and follow-up reminders.
4. Read receipt request and display, plus bounce parsing.
5. Search operators, command palette, templates and signatures.

## 9. Commit guidance

Commit only when asked. Use the Co-authored-by Copilot trailer:
`Co-authored-by: Copilot <223556219+Copilot@users.noreply.github.com>`.
