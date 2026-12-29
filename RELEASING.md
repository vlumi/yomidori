# Releasing

How Yomidori versions, builds, and ships. Mechanical steps only. The lane mirrors
its sibling projects': one cut is both apps, the iPhone's and the Mac's, under
one build number, each with its own tag.

## Branching

Trunk-based: `main` is the single trunk. Every change is a short-lived branch →
PR → merge to `main`. Releases are **tags**, not long-lived branches (see
Cutting a release). No `develop` branch.

**Version-line release branches are cut ON DEMAND, not routinely.** The only
reason to want one is patching an already-shipped version *after* trunk has
moved on. Branch from that version's last release tag then:

- Cut `release/<minor>.x` (e.g. `release/0.5.x`) **from that version's last
  release tag** (`git switch -c release/0.5.x ios/v0.5.0-3`). Forward work
  stays on `main`. (Any name but a `v` prefix — `release/v…` is reserved for
  the lane's own PR branches.)
- **Fixes land on the release branch** (branch off it → PR into it), NOT on
  `main`. Cut the patch build with the normal lane from the branch: the build
  number continues past every existing tag (trains never collide). Auto-merge
  falls back to a direct merge after green CI (the branch has no protection).
- **Every release-branch fix must also reach `main`** — cherry-pick it over,
  or the next version silently regresses it.
- **Delete it once that patched version ships.**

(Distinct from the transient `release/vX.Y.Z-N` branch `make release` creates
to carry a bump PR — that's lane machinery, auto-merged and deleted per build.)

## Versioning

Two numbers, both in [project.yml](project.yml) (the source of truth — the
`.xcodeproj` is generated, never hand-edited):

| Setting | Info.plist key | Meaning | Rule |
| --- | --- | --- | --- |
| `MARKETING_VERSION` | `CFBundleShortVersionString` | User-facing version, e.g. `0.1.0` | SemVer. Bump on a meaningful milestone. |
| `CURRENT_PROJECT_VERSION` | `CFBundleVersion` | Build number, e.g. `3` | **Unique & strictly increasing per upload — globally, regardless of the marketing version.** |

The repo started at `0.1.0` build `0`: zero means never released, and the first
`make release` cut build 1.

**The build-number rule is load-bearing.** App Store Connect rejects any
upload whose build number isn't higher than every build already uploaded, and
this counter does **not** reset when the marketing version changes. If ASC has
seen build 2, the next accepted upload is build 3 — even across a `0.1.0 →
0.5.0` bump. The lane enforces this: the next build is always one past the
highest existing tag (`highest_tagged_build` in
[Scripts/slipway/release-lib.sh](Scripts/slipway/release-lib.sh)), never reset by a version
bump.

### When to bump what

- **New build of the same version** (`0.5.0 (3)` → `0.5.0 (4)`): bump only
  `CURRENT_PROJECT_VERSION`. No TestFlight Beta App Review.
- **New version** (`0.5.0` → `0.6.0`): bump `MARKETING_VERSION`. **The first
  external build of a new version triggers a one-time Beta App Review**
  (~hours), keyed on the version *string*, not the change size.

**Version-bump policy (pre-1.0).** Bump `MARKETING_VERSION` only when a
**roadmap milestone** lands (see [ROADMAP.md](ROADMAP.md)) — never for routine
iteration; climb build numbers freely within a milestone. Keeps the version
string meaningful (version = milestone = tags / GitHub releases / changelog)
and spreads each version's one-time Beta App Review across the project.

> Xcode's Organizer auto-increments the build number past an existing one at
> distribution time. If that happens, resync `project.yml`'s
> `CURRENT_PROJECT_VERSION` so the repo doesn't drift from the upload.

## Cutting a release

**If sync's records changed shape** (a new record type or field in
`YomidoriSync`), deploy the schema first: run a development build on a device so
CloudKit creates the change in Development, then CloudKit Console → Development
→ *Deploy Schema Changes…*. TestFlight and App Store builds use Production and
fail to save a type Production lacks. A change inside a record's `json` payload
needs nothing.

One command from a clean, up-to-date release base — `main`, or a version-line
`release/<minor>.x` branch when patching a shipped version:

```sh
make release                 # both apps → App Store Connect (PLATFORM defaults to all)
make release PLATFORM=ios    # the iPhone app alone; PLATFORM=macos the Mac's
make release UPLOAD=0        # everything through export, no ASC upload
make release-build           # alias for UPLOAD=0
```

`make release` runs a four-step chain (each step its own script in
[`Scripts/slipway/`](Scripts/slipway/), the shared release lane — see its
README.md; `slipway.yml` holds Yomidori's settings for it). The pure
steps re-derive their inputs from git + `project.yml`, so the only state passed
between them is the merged commit on the base — no state file:

1. **preflight** — fetch origin and mirror its tags, then refuse unless on a
   clean release base matching its origin, with `gh`/`xcodegen` available and an
   **opaque app icon** (ASC silently rejects a transparent icon; `make icon`
   flattens it). **What the
   release bundles is what this Mac has built:** the dictionary as `make
   dictionary` last built it, from downloads cached in `.build-data/` that
   are fetched once and kept — run `make dictionary-fresh` before a release
   to refetch EDRDG's nightly files and rebuild (it reports the JMdict date it
   got), with estimated pitch only if the pitch venv is there (`make pitch`
   once).
2. **publish** — the interactive, stateful step. Prompts to bump
   `MARKETING_VERSION` on **every** release (blank = keep, `p` = patch, `m` =
   minor, or type `X.Y.Z`); always bumps the build number to one past the
   highest tag. Stamps the changelog's *Unreleased (next build)* into
   `### build N` — and opens a `## vX.Y.Z` section for it when the version
   changed, leaving the previous heading over the builds it shipped. Commits on
   a `release/vX.Y.Z-N` branch, opens a PR, sets **auto-merge**, and **blocks
   until CI passes and it merges**. Red CI stops here — PR left open, nothing
   tagged or built.
3. **tag** — tags the merge commit and publishes a GitHub release with a
   version/build/commit table and the commits since the previous tag.
4. **distribute** — regenerates the project, archives, exports, and (unless
   `UPLOAD=0`) uploads to App Store Connect via
   [Scripts/slipway/distribute.sh](Scripts/slipway/distribute.sh).

### Tags

Every tag MUST be exactly `<prefix>/vMAJOR.MINOR.PATCH-BUILD` — platform
`<prefix>` is `ios` or `mac`; version is plain
SemVer; the suffix is the **build number**, not a beta/rc label:

```sh
ios/v0.1.0-1    # iOS, version 0.1.0, build 1
```

This format is **load-bearing**:

- **Platform prefix required** — the Mac app shares the bundle id and the
  build number, so each platform's build has a tag of its own.
- **The suffix is a plain integer build number.** No `-beta.N` / `-rc.N`: the
  lane orders tags with `--sort=-v:refname` and parses `(version, build)` to
  pick the previous release for a changelog (`previous_tag` in
  [Scripts/slipway/release-lib.sh](Scripts/slipway/release-lib.sh)); a pre-release suffix
  would mis-sort and corrupt that choice.

The **git tags are the source of truth** — immutable pointers to the exact
commit each build shipped from. GitHub releases are a presentation layer.

> **Never delete an immutable GitHub release.** GitHub permanently reserves the
> tag name — you cannot re-create a release on it. *Edit* to revise notes.

`make release` creates these; never tag by hand in the normal flow.

### By hand (fallback)

If you must bypass the lane (e.g. an Xcode-Organizer archive while debugging
signing), archive from a clean `main`, Distribute → App Store Connect, then
create the tag + GitHub release matching the scheme above. Prefer re-running
the lane; this is the escape hatch.

## Recovering from a failed release

The steps are **idempotent against the real artifacts** (tags, merge state) —
no progress file to go stale. Re-enter the chain at the right point:

| Where it died | What happened | Recovery |
| --- | --- | --- |
| preflight / publish, **before** the PR merged | nothing irreversible; PR (if any) left open | `make release` again — a clean restart |
| **after** the PR merged, before tagging | the base has the bumped build but no tag | `make release` — **publish self-skips** (its build is already ahead of every tag) and the chain tags + distributes |
| **tagged**, but a later step failed and you want the same build number back | the tag is on origin; nothing shipped under it (no GitHub release worth keeping) | delete the tag on origin (`git push --delete origin <prefix>/vX.Y.Z-N`), then `make release` — the lane mirrors origin's tags into the clone, so the deleted tag stops counting and **publish self-skips** straight to tagging |
| **partway through tagging** | tag or release missing | `make release-tag` — skips a done one, creates a missing release for an existing tag |
| **upload only** (export ok, ASC upload flaked) | the `.ipa` is already in `dist/` | `make release-upload` — uploads the existing package, no rebuild |
| **archive/export** | release is tagged; the build failed | `make release-distribute-retry` — verifies the tag exists, then re-archives/exports/uploads **without** touching git/PR/tags |

## Privacy manifest

`Sources/Shared/PrivacyInfo.xcprivacy` ships in both apps: nothing collected, no
tracking, and the two "required reason" APIs the app touches — UserDefaults for
its own settings (CA92.1) and file modification dates of its own cover files
(C617.1). Using another such API (disk space, boot time, the active keyboard
list) means adding its reason there, or App Store Connect flags the upload
(ITMS-91053).

## App Store listing & screenshots

The listing lives in the repo and is synced, never typed into App Store
Connect: [`Scripts/asc/listing.json`](Scripts/asc/listing.json) is the text
(name, subtitle, description, keywords, promotional text, URLs; en-US and ja),
[`Scripts/asc/shots.json`](Scripts/asc/shots.json) the screenshots — each one
a set of demo arguments, so `make shots` stages and captures every shot by
itself, per platform and language, and `make asc-screenshots-apply` replaces
the sets in ASC, uploading only the shots that changed. [`Scripts/asc/README.md`](Scripts/asc/README.md) has the
commands and the few things still set by hand on the record (categories, age
rating, App Privacy, pricing);
[`Scripts/asc/SCREENSHOTS.md`](Scripts/asc/SCREENSHOTS.md) the shot plan,
sizes and the capture.

```sh
make asc-listing && make asc-listing-apply        # the text, both platforms
make shots PLATFORM=iphone                        # then duo, ipad, mac
make asc-screenshots && make asc-screenshots-apply
```

## The website

[yomidori.app](https://yomidori.app) lives in its own repository,
`vlumi/yomidori-site` (Hugo; its README has the build and the deploy). It does
not follow the app by itself, so **with each App Store release**, once the
new shots are taken:

- copy the shots whose screens changed into `assets/img/shots/` under the names
  [`content/screenshots.md`](https://github.com/vlumi/yomidori-site/blob/main/content/screenshots.md)
  expects, and update their captions;
- bring the landing page's features (`layouts/index.html`) in line with what the
  release adds;
- copy `PRIVACY.md` over `content/privacy.md` if it changed;
- open a PR there, merge it, and run `./deploy.sh` on the host.

## One-time setup

- **App Store Connect app record** for `fi.misaki.yomidori` — exists.
- **ASC API key**: App Store Connect → Users and Access → Integrations →
  App Store Connect API → generate (App Manager role). Put the `.p8` at
  `~/.appstoreconnect/private_keys/AuthKey_<KEY_ID>.p8`, then copy
  `Scripts/.asc-config.example` → `Scripts/.asc-config` (gitignored) and fill
  in the Key ID + Issuer ID. The same key serves every sibling.
- **Signing** is automatic (`-allowProvisioningUpdates`); no manual certs.
- **iCloud container** `iCloud.fi.misaki.yomidori` with CloudKit and push,
  enabled for the app id (done 2026-09-23; the entitlements are in
  `project.yml`). Its schema — the record types `Card`, `Collection`, `Lookup`,
  `HistoryClear` (deployed 2026-09-23), `Settings` (added 2026-10-04) and
  `Erase` (deployed 2026-11-28) — must be in Production.
- **Repo settings**: "Allow auto-merge" enabled (the release PR self-merges on
  green CI); branch protection on `main` with the CI checks required.
