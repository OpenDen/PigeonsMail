# PigeonMail

PigeonMail is a lightweight desktop mail client for Windows, written in Rust with a Slint interface.
It connects to Gmail, Outlook and generic IMAP/SMTP accounts, keeps mail in an encrypted local
database, and works offline for cached mail and search.

## Why PigeonMail

Mainstream mail apps are heavy. Memory use for a typical Outlook window is roughly the figures
below, as commonly reported. PigeonMail is designed to stay small, and these are its targets:

| State | Outlook (typical) | PigeonMail (target) |
| --- | --- | --- |
| Heavy mail operations (sync, open messages, search) | about 600 MB | max 140 MB |
| Idle, window open | about 400 MB | about 22 MB |
| Minimized | about 220 MB | about 2 MB |

These targets are **not measured yet**. Measurement on the release build is pending (see
[Roadmap](#roadmap)). Outlook figures are approximate and depend on the account and mailbox.

Why this matters:

- **Low memory use** leaves RAM for the work you are doing and works on older or low-spec machines.
- **Privacy by default:** remote images are blocked, links need confirmation, and the local database is encrypted.
- **Local and offline:** cached mail and search work without a connection.
- **Open and direct:** you choose your provider and keep control of your credentials, which stay in the Windows Credential Manager.

## Features

Status key: **Done** = built and unit-tested; **Built, needs live test** = implemented but not yet
verified against a real mailbox or interactively.

### Accounts and sign-in

- Gmail and Outlook sign-in with OAuth 2.0 (authorization code flow, PKCE, local loopback redirect). Status: Gmail sign-in and account creation verified; refresh and restart pending. Outlook built, needs a Microsoft client ID and live test.
- Generic IMAP/SMTP accounts with a password or app password. Server addresses are guessed from the email address unless you enter them. Built, needs live test.
- Multiple accounts. Built, needs live test.
- Edit IMAP and SMTP server settings. Built, needs live test.
- Remove an account (its local mail is deleted; the server copy is not). Built, needs live test.

### Sync

- Header sync for the last 30 days per account and folder. Built, needs live test.
- Live updates on Inbox with IMAP IDLE, polling fallback and backoff. Built, needs live test.
- Server-side changes (read state, moves, deletions) are reconciled for synced messages. Built, needs live test.
- Manual refresh. Built, needs live test.
- Full message download on demand, with a 40 MiB limit. Built, needs live test.

### Mail list and filters

- **Unified inbox** or a single folder, chosen from the sidebar. Done.
- **Search** across the local database (full-text, shortcut `/`). Done.
- **Icon filter row** (one line of buttons, each with a tooltip):
  - **Group By**: three states per click:
    1. Domain groups with address sub-groups expanded.
    2. Address sub-groups folded.
    3. Grouping off.
  - **Unread only**: show unread messages.
  - **Starred only**: show starred messages.
  - **Attachments only**: show messages with attachments.
  - **Select all**: tick every message in the current list.
  - **Clear selection**: untick all messages.
  - **Move to Trash**: move the selected messages to Trash.
- **Group headers** show the sender domain, with full addresses as sub-groups. Click a header to expand or collapse it.
- **Rows** show avatar with initials, sender, subject, date, unread dot, star and attachment badge.
- **Multi-select** for bulk actions: tick a message's avatar.

### Reader

- HTML and plain-text rendering, with layout that updates on resize without reloading. Built, needs interactive test.
- Remote images blocked by default; opt-in loading over HTTPS with size and network limits. Built, needs live test.
- Links need confirmation before opening (http, https and mailto only). Built, needs interactive test.
- Text selection and Ctrl+C copy. Built, needs interactive test.
- Message actions: Reply, Reply all, Forward, Archive, Delete (to Trash; deleting from Trash is permanent), Star. Built, needs live test.
- Attachments can be saved to a chosen path, and are opened only after you confirm. Built, needs live test.

### Compose and send

- New message with To, Cc and subject. Built, needs live test.
- Markdown formatting controls with a rendered preview. The composer is Markdown, not WYSIWYG.
- Attachments picked from a native dialog, with count and size limits and sanitized filenames.
- Sending over SMTP with STARTTLS (port 587). Failed sends are recoverable.
- Sent copy saved to the Sent folder; a failed copy is reported separately from the send.
- Reply, reply all and forward with recipients and threading headers. Built, needs live test.

### Rules and labels

- Rules run on arrival and match on sender, recipient, subject and attachments. Built, needs live test.
- Rule editor with a dry run against the latest 50 messages. Built, needs live test.
- Labels: create, rename, apply, delete and display. Built, needs live test.

### Privacy and security

- Remote content and links are untrusted; remote images are off by default.
- Bodies are fetched with `BODY.PEEK[]`, so reading does not change server flags.
- Passwords and OAuth tokens are stored in the Windows Credential Manager, never in the database, logs or config files.
- The database is encrypted with SQLCipher; its key is in the Credential Manager.
- OAuth requests only the scopes the implemented features need.
- Logs must not contain secrets, message bodies or attachment contents.

### Window and system

- Compact toolbar with hover descriptions, light/dark mode and four accent colors. Icons use
  Windows' Segoe Fluent Icons, falling back to Segoe MDL2 Assets when unavailable.
- Collapsible sidebar with an icon-only mode.
- Desktop notifications and a system tray icon. Closing or minimizing hides the window to the tray; use the tray icon's **Quit** entry to exit. Built, needs interactive test.
- Bounded memory: at most 300 cached bodies, four pages of 50 list rows, and the open message only in the reader.
- Calendar button is visible but disabled until Phase 3.

### Keyboard shortcuts

Outside text inputs: `e` archive, `#` delete, `s` star, `/` search, Ctrl+C copy reader selection.

## Roadmap

### Now: verification

- [ ] Gmail and generic IMAP live tests: sync, IDLE, opening cached and uncached messages, reconnects, archive, delete and star.
- [ ] Outlook sign-in with a configured client ID.
- [ ] OAuth refresh after token expiry and across restarts.
- [ ] Reconciliation of server-side flag changes, moves and deletes.
- [ ] Multiple accounts syncing at once; offline search and cached reading.
- [ ] Send with attachments; Sent copy; failed-send recovery.
- [ ] Rules firing on real messages; label create, rename, apply and display.
- [ ] Interactive checks: links, selection, search, dialogs, remote-image opt-in and layout at common window sizes.

### Now: performance

- [ ] Measure the release build's private working set at idle, with a message open, while scrolling, and after closing it. Use the same mailbox, window size and renderer, and wait 60 seconds after a body download before the idle reading.
- [ ] Repeat with `SLINT_BACKEND=winit-software`.
- [ ] Measure cached and uncached open times separately, for small, large and attachment-heavy messages.
- [ ] Compare results with the targets above and record the exact Windows metric and workload. Do not record message contents or credentials.
- [ ] If measurements exceed targets, investigate UI-thread MIME/HTML preparation and decoded-image memory.

### Next: release readiness

- [ ] Installer, app icon and CI; clean-machine install on supported Windows versions.
- [ ] Provider setup and any Google verification needed before general distribution.
- [ ] Cleanup: remove the unused `attachments` columns (`inline_blob`, `encrypted_path`) and the unused `argon2` dependencies, unless a planned feature needs them.

### Later

- [ ] macOS and Linux support (keyring configuration and build testing).
- [ ] Phase 3, Calendar: Google Calendar and CalDAV sync, event storage and recurrence, calendar views, invitation responses and reminders. Calendar OAuth scopes will be requested only when that feature is built.

## Architecture

| Crate | Responsibility |
| --- | --- |
| `core` | Synchronous domain types, commands and events, and rule evaluation. No network or database code. |
| `store` | SQLCipher persistence, queries, full-text search, body cache and keyring access. All database access goes through this crate. |
| `net` | OAuth, IMAP sync and actions, SMTP sending and remote image downloads. Emits events; does not touch the database. |
| `render` | MIME interpretation and litehtml rendering. Remote content and links are treated as untrusted. |
| `app` | Slint UI, message-list model, account wiring and the store-writer thread. UI code is in `crates/app/ui`. |

A Tokio runtime runs account sync. A separate on-demand IMAP task fetches bodies so a sync pass does
not delay the message you opened; it closes after 60 seconds idle. The UI and store writer use
separate SQLCipher connections. The UI drains worker updates on a 150 ms timer.

The vendored `litehtml-sys` carries local MSVC build patches; see
[PATCHES.txt](./vendor/litehtml-sys/PATCHES.txt).

## Libraries

| Crate | Library | Used for |
| --- | --- | --- |
| `pigeonmail-app` | [slint](https://slint.dev) 1.8 | User interface (winit backend, FemtoVG and software renderers) |
| `pigeonmail-app` | [rfd](https://crates.io/crates/rfd) 0.15 | Native file dialogs and confirmation prompts |
| `pigeonmail-app` | [pulldown-cmark](https://crates.io/crates/pulldown-cmark) | Markdown rendering in the composer preview |
| `pigeonmail-app` | [arboard](https://crates.io/crates/arboard) | Clipboard access |
| `pigeonmail-app` | [open](https://crates.io/crates/open) | Opening saved attachments and links with the OS |
| `pigeonmail-render` | [litehtml](https://crates.io/crates/litehtml) 0.2 (vendored, patched for MSVC) | HTML layout and drawing for message bodies |
| `pigeonmail-render` | [mail-parser](https://crates.io/crates/mail-parser) | MIME parsing, decoding and attachment extraction |
| `pigeonmail-store` | [rusqlite](https://crates.io/crates/rusqlite) 0.32 with bundled SQLCipher | Encrypted database, full-text search, body cache |
| `pigeonmail-store` | [keyring](https://crates.io/crates/keyring) 3.2 | Database key, passwords and OAuth refresh tokens |
| `pigeonmail-net` | [async-imap](https://crates.io/crates/async-imap) 0.12 (Tokio) | IMAP sync, IDLE, body fetch and server actions |
| `pigeonmail-net` | [lettre](https://crates.io/crates/lettre) 0.11 | SMTP sending |
| `pigeonmail-net` | [oauth2](https://crates.io/crates/oauth2) 5 and [tiny_http](https://crates.io/crates/tiny_http) | OAuth with PKCE and a loopback redirect |
| `pigeonmail-net` | [reqwest](https://crates.io/crates/reqwest) (rustls) | OAuth token requests and remote image downloads |
| `pigeonmail-net` | [tokio](https://tokio.rs), [tokio-rustls](https://crates.io/crates/tokio-rustls), [webpki-roots](https://crates.io/crates/webpki-roots) | Async runtime and TLS for IMAP and SMTP |
| `pigeonmail-core` | [serde](https://serde.rs) | Serialization of domain types |

## Protocols

| Protocol | Details |
| --- | --- |
| IMAP over TLS | Header sync with `UID` commands; IDLE on Inbox with polling fallback; `BODY.PEEK[]` for full messages (40 MiB limit); `UID FLAGS`, `UID MOVE`/`COPY` and deletes for server actions. |
| SMTP | STARTTLS on port 587; the sent message is appended to the Sent folder when available. |
| OAuth 2.0 | Authorization code flow with PKCE; Gmail and Outlook use a loopback redirect. Refreshes for one account are serialized. |
| HTTPS | Remote images only, when enabled. HTTPS only, public addresses only, redirects validated, 5 MiB per response and 16 MiB encoded per message. |

## Data storage

| Data | Where and how |
| --- | --- |
| Mail database | `%APPDATA%\PigeonMail\mail.db`, SQLCipher-encrypted SQLite in WAL mode. Set `PIGEONMAIL_DATA_DIR` to change the folder. |
| Headers, folders and metadata | Tables in the encrypted database, per account and folder. |
| Full-text search index | FTS tables in the same database, from headers and cached body text. |
| Message bodies | Encrypted `bodies` table; up to 300 bodies, older entries evicted. |
| Attachments | Not cached. Extracted on demand when you save or open one, with size limits. |
| Database key | Windows Credential Manager, service `pigeonmail`, user `database-key`. |
| Passwords and OAuth refresh tokens | Windows Credential Manager, service `pigeonmail`, user `account:<email>`. |
| In memory | At most four pages of 50 list rows. The reader holds the open message only; closing it drops the content. |

On first start after the rename, an installation from the old `Mailthin` name is migrated: its
database (with `-wal` and `-shm` files) is copied to `%APPDATA%\PigeonMail` if no database exists
there, and keyring entries under `mailthin` are copied to `pigeonmail` when first needed. The old
files are left as a backup. Migration is skipped when `PIGEONMAIL_DATA_DIR` is set.

Losing the database key makes the database unreadable. Changing `PIGEONMAIL_DATA_DIR` moves the
database but not the keyring entries.

## Build and run (Windows)

### Prerequisites

- Rust stable, MSVC toolchain.
- Visual Studio Build Tools with **Desktop development with C++**.
- Strawberry Perl for vendored OpenSSL. `scripts\dev-env.ps1` assumes `C:\Strawberry\perl\bin`; adjust it if installed elsewhere.

From the repository root, load the environment in each new PowerShell session:

```powershell
. .\scripts\dev-env.ps1
cargo run -p pigeonmail-app                       # debug
cargo build --release -p pigeonmail-app          # release (fat LTO; several minutes)
.\target\release\pigeonmail-app.exe
```

From Command Prompt (`cmd.exe`), use the batch environment instead:

```bat
call scripts\dev-env.cmd
cargo build --release -p pigeonmail-app
```

You can also run `mainExe.bat` to clean, build the release executable, and launch it.

There is no installer yet. Close an older running instance before comparing a rebuilt version.

### Tests

```powershell
. .\scripts\dev-env.ps1
cargo test -p pigeonmail-app -p pigeonmail-core -p pigeonmail-net -p pigeonmail-render -p pigeonmail-store
cargo test -p pigeonmail-store -- --ignored       # keyring round trip; writes a Credential Manager entry
```

The keyring round-trip test is ignored by default. Tests do not replace live
mailbox, interactive UI or release-runtime checks.

## Configuration

**Google OAuth.** The desktop client ID is built in; `PIGEONMAIL_GOOGLE_CLIENT_ID` overrides it at
runtime. The optional client secret is read at build time from the git-ignored
`crates/net/oauth-secrets/google-client-secret.txt`; `PIGEONMAIL_GOOGLE_CLIENT_SECRET` overrides it.
Without a secret, Google sign-in reports that it is not configured.

**Microsoft OAuth.** Requires `PIGEONMAIL_MICROSOFT_CLIENT_ID` at runtime, a desktop/public-client
loopback redirect, and the mail permissions listed in [oauth.rs](./crates/net/src/oauth.rs).

**Distribution.** A secret embedded in a desktop executable can be extracted, so it is not a
confidential credential. Google apps in testing mode allow only configured test users; general
release may require provider verification.

Never commit credentials, tokens, keys or real mail, and do not place them in documentation.

## Troubleshooting

| Symptom | Check |
| --- | --- |
w| `cargo` not recognized | Rust is not installed. Install Rust stable with the MSVC toolchain from https://rustup.rs/, then reopen the terminal. |
| PowerShell dot-sourcing syntax fails in Command Prompt | Run `call scripts\dev-env.cmd` instead of `. .\scripts\dev-env.ps1`. |
| OpenSSL cannot find Perl modules | Load `scripts\dev-env.ps1` in PowerShell or `scripts\dev-env.cmd` in Command Prompt; verify Strawberry Perl is installed under `C:\Strawberry\perl`. |
| Native litehtml/MSVC build errors | Confirm the local `litehtml-sys` patches are present; see `vendor/litehtml-sys/PATCHES.txt`. |
| Google sign-in is not configured | Check the build-time secret file or the runtime override. Never print the secret. |
| Microsoft sign-in is not configured | Set `PIGEONMAIL_MICROSOFT_CLIENT_ID`. |
| Login fails | Check the displayed error, account permissions, IMAP access, host and port, and OAuth consent or app password. |
| Message body does not open | Check the reader status and connection. Messages over 40 MiB are refused. |
| Remote images stay blocked | Choose **Load remote images**. Non-HTTPS, private-network or oversized images are refused. |
| Database cannot be opened | Confirm the database key is still in Windows Credential Manager. Do not delete the database or key as a shortcut. |
| Release build is slow | The first release build compiles all dependencies with fat LTO. Use the debug build for iteration. |
