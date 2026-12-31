# Yomidori — agent & contributor guide

A reading companion for Japanese paperbacks on iPhone and iPad: freeze the page,
tap a word, get its reading and pitch, keep the sentence as a card. This file is
how to *work on* the repo, for humans and AI agents alike.

**Alpha on TestFlight**, nothing on the App
Store yet. The first form of the whole app exists and has been read with on
real paperbacks; ARCHITECTURE.md's *What exists* is the inventory, ROADMAP.md
what remains and how far the builds have come. Work goes in PR-sized chunks, one concern each, with a
CHANGELOG bullet under *Unreleased* for anything a reader would notice.

Separate project from its siblings [Donpa Squad](https://github.com/vlumi/donpa)
(Minesweeper), [Puck Around](https://github.com/vlumi/puckaround) (air hockey)
and [Skid Jam](https://github.com/vlumi/skid) (a couch racer). Donpa is the
proving ground for the conventions below; Puck Around is the closest relative in
shape (iOS-only, one app target, the same lane). Reuse their *approach* by
copying and adapting, never by sharing a package — the repo is fully independent
and self-contained, and every convention it carries is repeated here in full, so
nothing cross-repo is needed to act on it. **When the flow changes here, change
it in the siblings too**, so the four repos stay one habit.

## Where things are documented

One place per concern — don't duplicate, link:

| | |
| --- | --- |
| **What the system is** | [ARCHITECTURE.md](ARCHITECTURE.md) — the capture-to-card pipeline, the data it stands on, and a fenced *Planned* chapter |
| **How to work on it** | this file — conventions, toolchain, PR process |
| **What's next, and when** | [ROADMAP.md](ROADMAP.md) |
| **Why a design was chosen** | woven into [ARCHITECTURE.md](ARCHITECTURE.md); a big undecided feature may get a temporary `docs/*-plan.md`, retired once it ships |
| **How it ships** | [RELEASING.md](RELEASING.md) |
| **What shipped** | [CHANGELOG.md](CHANGELOG.md) |

When something ships, move it out of ARCHITECTURE.md's *Planned* chapter and
into the prose above it. The fence exists because architecture notes drift into
describing intent as fact otherwise.

## Project facts

- **Platforms:** iOS 26+ / iPadOS 26+ — iPhone and iPad — and macOS 26+, one
  bundle id, one App Store record. **The floor is iOS 26 and macOS 26**
  (decided 2026-09-22, up from 16): the tab bar's search pill and Liquid Glass,
  and no `#available` anywhere. Platform-only APIs go behind a wrapper (see
  *Platform wrappers*). **No watch, no TV.** The Mac target (`Yomidori-macOS`,
  since 2026-09-30) is the same Kit with no camera: UIKit- and camera-only code
  sits behind `#if os(iOS)` / `#if canImport(UIKit)`, with an AppKit branch
  where the Mac needs one of its own (colors, the pasteboard, the Dictionary
  app) and nothing where it does not. CI builds both.
- **Toolchain:** Xcode 27.3 / Swift 6 language mode, data races checked by the
  compiler (the package's tools version 6.2, the app target's `SWIFT_VERSION` 6; the
  iPhone Duo takes a build against the iOS 27 SDK at its own size, an older
  one in compatibility mode),
  **XcodeGen** (`.xcodeproj` generated, gitignored, never committed). The team
  ID IS committed in `project.yml` (it's not a secret, and the release lane's
  headless automatic signing needs it); certs/profiles are fetched by
  `-allowProvisioningUpdates`.
- **Name:** the app ships as **Yomidori** on the English storefront and
  **ヨミドリ** on the Japanese one; `Yomidori` is the repo/target/module name.
  **Bundle id:** `fi.misaki.yomidori`, matching the App Store Connect record —
  **don't change it** (an ASC bundle id can't be edited or reused once the
  record exists). MIT, no monetization.
- **Localization:** English and Japanese from day one — String Catalog +
  `Text(_, bundle:)` / `String(localized:)`, never hardcoded literals. Japanese
  *content* (the words, readings, sentences) is data, not UI, and is never
  localized.
- **Everything runs on the device.** No server of ours, no account, no
  analytics. The one thing that leaves the device is sync, and only to the
  reader's own iCloud (`YomidoriSync`, CloudKit's private database, switchable
  in Settings). No cloud model, ever: a word looked up is never sent anywhere to
  be looked up. This is a product rule as much as a privacy one ([PRIVACY.md](PRIVACY.md)
  promises it).
- **Dictionary data is built, not committed.** `make dictionary` runs
  `Scripts/data/build-jmdict.py`, which downloads JMdict_e, KANJIDIC2, KRADFILE,
  KanjiVG (a pinned release; bump the URL in the script to update) and Kanjium's accent list
  once into `.build-data/` and writes
  `Sources/Shared/Dictionaries/jmdict.sqlite` (~78 MB with its full-text index and the strokes, gitignored); the project generation depends on it, so `make build-ios`
  and the run targets build it on first use, and CI does the same. `swift test`
  needs none of this: the dictionary tests read a fixture in the test target,
  built by the same script from the `*-fixture.*` files beside it (the command
  is in the XML's header comment).
  JMdict, KANJIDIC2, KRADFILE and Kanjium are CC BY-SA 4.0 and KanjiVG CC BY-SA 3.0 — the attributions are in
  [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md), shown on the About screen,
  and in the database's `meta` table.
- **Estimated pitch is optional and built into the dictionary.** `make pitch`
  runs `Scripts/data/estimate-pitch.py` on the built dictionary, in a venv of
  its own (`.build-data/pitch-venv`, Homebrew's `python@3.13`; `pyopenjtalk`
  builds from source there), and adds the `accent_estimate` table (~4 MB). Once
  the venv exists, `make dictionary` runs it again after every rebuild. Without
  it the app shows no estimates, so CI and a fresh clone are unaffected; a
  release wants it run. `make pitch-measure` prints the agreement with Kanjium
  on compounds held out. Open JTalk and its dictionary are Modified BSD; the
  notice is in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

- **Third-party code at runtime: none by default.** Everything ships with the OS
  (Foundation, SwiftUI, UIKit, Vision and VisionKit, AVFoundation, CloudKit,
  Core ML, Charts, App Intents, UserNotifications). The one exception is
  MeCab with IPADic (the Mecab-Swift package, pinned to a commit), which is in
  the app as the *alternative* tokenizer while the choice against the OS's own
  analyzer is compared in the field; it lives in its own target,
  `YomidoriMeCab`, so nothing else imports it and cutting it is one line in
  `Package.swift`. Its notices are in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md),
  which every bundled license goes into; the file is bundled into the app and
  shown on the About screen, so editing it is the whole job. Nothing
  else joins without the same write-up in ARCHITECTURE.md. Dev tools (SwiftLint,
  XcodeGen) don't count and aren't SPM deps.

## Architecture: from a tap to a card

The load-bearing decisions and their rationale live in
[ARCHITECTURE.md](ARCHITECTURE.md). The essentials:

- **Help only where asked.** The app never annotates what wasn't tapped: no
  furigana over the page, no translation. Recognizing what you know is the
  reading practice; the app answers the one word you asked about.
- **The reading is the unit.** A selection resolves to *words* (`WordFinder`
  over the tokenizer's cut), each with reading, pitch and dictionary form. A card
  asks three things, the reading and the meaning by typing and the pitch by a
  pick, each on its own schedule; the meaning is a tap further on the page and
  never shown unasked.
- **The book is the corpus.** A card's front is the sentence as it stood on the
  page, so example sentences need no corpus, no license
  and no generation. One card per word; sentences accumulate across books.
- **Testable logic goes in `YomidoriCore`.** The coverage gate covers Core; the
  SwiftUI/Vision/camera layer (`YomidoriKit`) is ignored wholesale, so logic
  left there is logic left untested.

### Structure

```text
yomidori/
├── project.yml                     XcodeGen spec (the iOS app target)
├── Makefile                        Short targets; run `make` to list them
├── slipway.yml                     Settings for the shared plumbing in Scripts/slipway
├── Scripts/                        One job per script; the Makefile wires them
│     slipway/                      Shared plumbing, a pinned copy: generate, build, test, the release lane (its README.md; RELEASING.md). Never edit it — fix slipway, then make slipway-update
│     ensure-dictionary.sh          Builds the dictionary before xcodegen when it's missing (slipway.yml's pre_generate)
│     run-ios.sh / run-device.sh / demo.sh (the seeded demo, make demo-iphone)
│     assets/make-icon.swift        Renders the app icon PNG (make icon)
│     data/build-jmdict.py          JMdict, KANJIDIC2, KRADFILE, KanjiVG, Kanjium accents → the bundled SQLite (make dictionary)
│     data/estimate-pitch.py        Open JTalk and Kanjium's habits → estimated pitch in the SQLite (make pitch; optional)
├── Sources/iOS/                    Thin @main app shell and the orientation hook (+ Info.plist, entitlements)
├── Sources/macOS/                  The Mac's @main shell: the window, Settings (⌘,), About in the app menu, CloudKit's pushes (+ Info.plist, entitlements: sandbox, iCloud)
├── Sources/Shared/                 The Shortcuts action (ReadInYomidori), the asset catalog (AppIcon), the app-level String Catalogs (InfoPlist too)
│     Dictionaries/jmdict.sqlite    Built by make dictionary; gitignored
└── Packages/YomidoriCore/          Swift package — all the code
    ├── Sources/YomidoriCore/       Pure logic — tested, coverage-gated; grouped by domain as it grows:
    │   ├── Kana.swift              katakana ↔ hiragana, the first of the reading helpers
    │   ├── Cards/                  Card, Sighting, CardStore, Collection, Lesson, LookupHistory, WordKey; RecordFile (the one JSON store under all three); the sync side (SyncRecord, CardMerge, UnsentChanges); what comes in and goes out (Intake, SharedCollection, Backup)
    │   ├── Dictionary/             DictionaryEntry, the WordDictionary protocol and its lookups, KanjiEntry, KanjiPart, CharacterFix, SVGPath
    │   ├── Reading/                Token, Tokenizer, SystemTokenizer, Deinflector, WordFinder, PageReading, TextFix, PitchAccent, PitchPhrase, Sentence, Spread, TranscriptLines
    │   ├── Recognition/            RecognizedLine, VisionPage, TextGeometry (the Vision-box ↔ view seam), SpreadLayout, QuarterTurn, ImageIntake, Zoom, DrawerDetents, CoverLines, Sharpness (the still's sharpest frame)
    │   ├── Scheduling/             FSRS, Rank, ReadingCheck, MeaningCheck, Progress, PeriodSum (with Trend), ProgressSpan, RankSnapshot, BadgeSchedule, Upcoming, ReviewQueue
    │   └── Text/                   MarkdownBlocks, Sanitize, Insertion
    ├── Sources/YomidoriDictionary/ JMdict, the SQLite reader over the bundled database (system SQLite)
    ├── Sources/YomidoriMeCab/      MeCab + IPADic behind Tokenizer — the one third-party dependency, quarantined
    ├── Sources/YomidoriSync/       CloudSync: iCloud sync through CKSyncEngine, the only CloudKit code; coverage-ignored
    ├── Sources/YomidoriKit/        SwiftUI + UIKit + Vision, depends on Core, Dictionary, MeCab and Sync; coverage-ignored
    │   ├── App/                    AppRoot (the tabs, TabStack), HomeView, Wordmark (with StudyLabel), Screen, Destinations, TabTaps, AppCommands (the ⌘ keys), SettingsView, SettingsKey, Haptics (Haptic, HapticBeat), Appearance, AppLanguage, Warmup, Sync (the sync engine's owner), AppBadge, StillInbox, OrientationLock, SwipeBack, AboutView, NoticesView, AppInfo, Palette, Compat, FlowLayout, FitsOrStacks, JapaneseText (`Text(japanese:)`) — a file per main type, its small helpers with it
    │   ├── Capture/                Camera, CameraPreview, FrameSink, Still, TextRecognizer, LiveText*, PageRecognition (both at once), CaptureState, CaptureView (+Pages, +Vision) and its drawer, StillView with Zoomable, the camera buttons, PageControls with the ZoomSlider and ZoomControl, SpreadNotice, TextPage; on the Mac MacReadView (the text box, TextBox, ReadingPage and the words beside it)
    │   ├── Cards/                  CardsView (+Detail, the split's detail column), CardView and its sections (AcceptedMeanings, SentenceEditor, CardFacts with QuestionTable), StudyView, ProgressScreen with PeriodTable and JLPTSection (JLPTUnkeptView, a level's words not kept yet), LessonView/LessonCard, ReviewView with front, back, ReviewParts (StopButton, ReviewTagRow), ReviewFeedback (haptics, the promotion flash), AnswerField, QuestionTag, PitchChoices and SessionSummary, RankName/RankChart, Collection* screens and CollectionFile, BackupFile, CoverScanView, TagsEditor, CoverArchive, Cards (the store roots), MeaningFold
    │   ├── Reading/                TranscriptReadout, RecognizedTextStrip, ChunkFlow, PageReader, WordReadout, PageFix with CharacterFixView, WordDetails/WordSections, EntryView/EntryRow, KanjiView/KanjiRow, KanjiByPartsView, StrokeOrderView, SearchView with SearchFieldButton, LookupHistoryView, WordTitle, PitchReading, EstimatedPitch, Speaker, DictionaryButton, KeepButton, SentenceKeeper, TokenizerChoice
    │   ├── Demo/                   DemoMode, DemoData, DemoText, DemoRenderer — the seeded demo (see Demo mode)
    │   └── Resources/              Localizable.xcstrings (the Kit's strings, en + ja)
    └── Tests/YomidoriCoreTests/    Grouped by domain, mirroring Core
```

Both targets and the tests group **by domain, not by type**.

### Art assets

The icons are the only PNGs in the repo, and they are *generated*: `make icon`
runs `Scripts/assets/make-icon.swift` (pure CoreGraphics) into
`Sources/Shared/Assets.xcassets/AppIcon.appiconset/`: `icon-1024.png` for the
phone, flattened to opaque because App Store Connect silently rejects a
transparent icon, and `mac-*.png`, the same picture on the Mac's rounded plate
with its margins and shadow, every size the Dock asks for, transparent as
macOS expects. To change the icon, change the script and re-run — never
hand-edit a PNG. The icon is
the mascot, the family's silver Java sparrow, drawn head-on and mochi-round on
a perch; every proportion is a named constant at the top of the script, so a
tweak is a number, not a redraw.

## Build, run, test

Everything is a `make` target so Xcode never has to be opened
(`make` / `make help` lists them):

```sh
make test              # package logic tests (swift test; no Xcode project needed)
make coverage          # the same tests with coverage: a table by file, least covered first
make lint              # SwiftLint + swift-format --strict, and markdownlint on the docs, as CI runs them
make format            # rewrite sources with swift-format
make build-ios         # generate the project if stale, build the app for the simulator (unsigned)
make build-mac         # the Mac app, unsigned (as CI builds it)
make run-mac           # the Mac app signed for this Mac (iCloud needs it) and opened; demo-mac for the seeded demo; SHOTS=<s> saves pictures of the window to the app's container
make run-iphone        # build + install + launch on an iPhone simulator (DEVICE="SE" to pick)
make run-ipad          # same, iPad (DEVICE="Air")
make run-device        # build + install + launch on a paired iPhone/iPad (DEVICE="<name>" to pick)
make demo-iphone       # build + launch the seeded demo on a simulator (DEVICE=, TAB=, SCREEN=, SEARCH=, SPREAD=1); demo-ipad likewise
make icon              # regenerate the app icon PNG
make dictionary        # build the bundled JMdict database (downloads JMdict_e once)
make pitch             # estimate the pitch Kanjium lacks into the dictionary (optional; python3.13 + venv)
make pitch-measure     # how often the estimate agrees with Kanjium, on compounds held out
make generate          # regenerate Yomidori.xcodeproj from project.yml (only if stale)
make clean             # remove the generated project + build output
```

`swift test` runs on the Mac, headless — that's the inner loop. The camera needs
a real device: the simulator has no camera, so the capture flow is tried on a
phone over a real book with `make run-device` (the phone plugged in or on the
same Wi-Fi, unlocked, in Developer Mode; in the simulator the photo picker
stands in for *Read the page*), and only the logic below it is unit-tested.
`make release` is the release lane, documented in [RELEASING.md](RELEASING.md).

### Lint & format

```sh
swiftlint lint --strict                 # style + light correctness (config: .swiftlint.yml)
swift format lint --strict --recursive --configuration .swift-format \
  Packages/YomidoriCore/Sources Packages/YomidoriCore/Tests Sources
swift format --in-place --recursive --configuration .swift-format <paths>   # auto-format
npx --yes markdownlint-cli2@0.23.3 '*.md'   # the docs at the repo's root (config: .markdownlint-cli2.jsonc)
```

CI runs all three, the Swift ones with `--strict` (warnings fail). **swift-format is the authority
on whitespace/punctuation**; where SwiftLint conflicts (trailing commas, brace
placement) those SwiftLint rules are disabled rather than fought. Run the
formatter before committing.

**Run SwiftLint from the repo root.** Its `excluded:` paths (`.build`,
`Packages/YomidoriCore/.build`) resolve relative to the invocation directory,
not the config file — run it elsewhere and it lints the build dirs, drowning
you in noise from generated sources.

**SwiftLint is pinned to a specific version** (`SWIFTLINT_VERSION` in
`.github/workflows/ci.yml`, currently **0.65.1**) so CI and local runs agree —
an unpinned `brew install` follows the rolling latest, so a new release can
turn CI red on untouched code. Match it locally where possible (a patch release
ahead is usually fine; a minor one isn't). Bump the CI version deliberately and
update this line. swift-format needs no pin — it ships with the Xcode toolchain,
which CI pins via `XCODE_VERSION`. **markdownlint is pinned in two places**
that move together: the `Makefile`'s lint target and
`.github/workflows/ci.yml`; it runs through `npx`, so Node is a dev tool here.

## Pull requests & CI

Branch off `main`; the initial bootstrap was committed directly, everything
since goes through a PR (details in [CONTRIBUTING.md](CONTRIBUTING.md)).
Agent-specific mechanics on top of that:

- **One commit per concern.** A commit is one coherent step that builds and
  makes sense on its own; a PR is sized by concern too — not padded out with
  unrelated changes, and not split into fragments that only make sense together.
  Squash the fix-the-previous-commit noise locally before pushing; rewriting an
  open PR branch is fine, `main` is never rewritten.
- **Commit trailer:** end commit messages with a
  `Co-Authored-By: <model> <noreply@anthropic.com>` line.
- **A user-facing PR writes its own CHANGELOG bullet** under the newest
  version's `### Unreleased (next build)` heading — the release lane only
  stamps the build number, it never writes entries. See CHANGELOG.md's preamble.
- **Codecov is a required check.** `codecov/patch` (80% on new, non-ignored
  code) must be green for a PR to merge, and `--auto` waits for it with the
  rest. A failed upload fails the test job, so a missing report is red, never
  silently absent. New logic comes with its tests in the same PR.
- **The whole `YomidoriKit` target is coverage-ignored** (the SwiftUI/Vision
  layer), and `YomidoriSync` with it, so pure logic goes
  in `YomidoriCore` to be tracked. If a Kit file
  grows testable logic, move the logic, don't widen the ignore list.
- **BEHIND blocks merge** (branch protection). Merge `origin/main` into the
  branch to catch it up; auto-merge needs required checks, so a base without
  protection falls back to a direct merge after the CI wait.

## Demo mode

`make demo-iphone` launches the simulator build with `-yomidori-demo`
(`Scripts/demo.sh`, like the siblings' launchers). More arguments open it
where a screenshot or a look is wanted, each with its variable for `make`:
`-yomidori-tab` (`TAB=home|read|study|cards|search`), `-yomidori-screen`
pushed on that tab (`SCREEN=review|lesson|progress|settings|about|collections`),
`-yomidori-search` filling the search field (`SEARCH=見当`),
`-yomidori-spread` opening Read on two pages (`SPREAD=1`),
`-yomidori-select` opening the card list selecting (`SELECT=1`), and
`-yomidori-pick` opening Read with that text selected, on the demo's page
or, where it is not there, as a page of its own (`PICK=見当`, `PICK=トロイの木馬だろう`). `YomidoriKit/Demo`: `DemoMode`
routes every store (cards, collections, lookups, covers) to a temp folder wiped
and reseeded at each launch and the settings to their own defaults suite;
`DemoData` seeds a hundred cards from four public-domain openings (漱石's
吾輩は猫である, 太宰's 走れメロス, 芥川's 羅生門, 賢治's 銀河鉄道の夜) and a shop sign, at
every rank with sightings, shelved names, search-kept words, collections with
rendered covers and a lookup history, dates relative to now so the queue is
always in the same state, each card answered at its due dates so the ranks by
day replay to where it stands; `DemoRenderer` draws the page and the
covers from text with CoreText, vertical Mincho on cream, so Read opens on a
page with its transcript already known (`CaptureState.transcript`). The camera
is untouched; the data can be changed in the session and is gone at the next
launch. Nothing of this runs without the argument.

## Conventions

- **Comments minimal:** a comment says only what the code cannot, after the
  names have done their best: a coordinate convention, an API default that
  bites, a linguistic rule, a threshold's reason. A type or function whose
  name says what it is gets no doc comment. No historical / roadmap ("lands
  later", "compared in the field") narration in source — that goes in commit
  messages and the docs.
- **Pitch is drawn one way**: a line over the high morae with a drop where the
  accent falls, and the downstep number in brackets beside it (`PitchReading`).
  Tokyo accent, from Kanjium, keyed by headword and reading; an estimate where
  Kanjium has none is drawn the same, marked as one, and never asked.
- **Readings are hiragana, shown and stored**: a card's and a lookup's key is
  the headword and its hiragana reading (`WordKey`). `Kana` converts what a
  tokenizer or the dictionary gives in katakana.
- **`WordKey` never changes what it gives.** A card's id is made from it
  (`WordKey.cardID`, a name-based UUID in a namespace fixed for good), and the
  card's record in iCloud is named by that id: change either and every card
  kept stops matching its own record.
- **A new record type or field in sync needs its schema deployed.** CloudKit's
  production schema is deployed by hand in its console before a release that
  writes it ([RELEASING.md](RELEASING.md) has the step); say so in the PR.
- **Every write to a store goes through `RecordFile`**, which says what
  changed and whether it was made here or came from sync; screens refresh from
  `Cards.changes(of:)`, by the kind of record they show.
- **Unicode-scalar work stays in Core**, tested against real Japanese strings
  (kanji, both kana, the length mark, punctuation); never assume one scalar per
  character in the Kit.
- **Coordinates from Vision are normalized and y-up**; convert to view space at
  the one seam that maps a tap to a character, nowhere else.
- **No network code outside `YomidoriSync`**, and that one talks only to the
  reader's private CloudKit database. If something needs a download (a
  dictionary update, say), it becomes an App Store update.
- **Nothing from outside is trusted.** Text, records and images that enter from a
  shared file, another device, the photo library or the clipboard go through
  Core's intake before they reach a store or a screen: `Sanitize` for text
  (control and bidirectional characters out, a length cap), `Intake` and the
  records' `sanitized()` for bounded lists and sane numbers, `ImageIntake` for
  images (image data only, a size cap, the pixel count read before decoding).
  A new way in uses them too, with a test that feeds it hostile input.
- `.vscode/` is gitignored and must not be pushed.
- When you change what a tap does or what a card asks, update `README.md` too.

### Platform wrappers

The floor is iOS 26 and macOS 26, so there are no version fallbacks; what
remains is the platform split, in `YomidoriKit/App/Compat.swift`:

- **Platform-only wrappers** — no-ops off iOS, so views stay free of `#if`.
  UIKit-, camera- and Vision-only *code* sits in an `#if os(iOS)` block; where
  the Mac app needs the same thing its own way, an `#elseif canImport(AppKit)`
  branch follows (`Palette`'s colors, `Clipboard`, `ReferenceLibrary`), and
  where it does not (the camera, the orientation lock, swipe-back) the
  fallback does nothing. The Mac app is the same Kit, so a view that would be
  wrong on a Mac is hidden with `#if os(iOS)` rather than duplicated.

### String catalogs (`.xcstrings`)

- **Xcode's serialized form is canonical** (spaced colons, 2-space indent).
  After any scripted/CLI edit, normalize before committing:
  `plutil -convert json -r -o FILE FILE` — then opening the project in Xcode
  produces no churn.
- **`InfoPlist.xcstrings` needs an explicit `en` unit for every key.** Its keys
  are plist keys, and a catalog falls back to the key as the source-language
  value, so without one English devices see `NSCameraUsageDescription` as the
  camera's reason and App Store Connect flags it (ITMS-90738).
- **Renaming a key must update its explicit `en` unit too.** An entry with an
  `en` localization whose value overrides the key would leave English silently
  showing the old text. Audit: flag any entry whose explicit `en` value ≠ its
  key (positional-format entries like `%1$@…` are the legit exceptions).
- **A number shown verbatim goes through `.formatted()`.** A localized
  string's `%lld` (`Text("\(n) cards")`) groups thousands by itself; plain
  interpolation (`Text(verbatim: "\(n)")`) does not, and 1234 shows bare.
- Localize the **concept**, not the word — each locale by a native ear. The
  Japanese interface is for Japanese readers of the app, not a translation
  exercise for learners.

## Gotchas

- SourceKit in-IDE diagnostics may report `No such module 'YomidoriCore'`
  for files it hasn't indexed — these are **false**. The authoritative checks
  are `swift build` / `swift test` / `xcodebuild`.
- The first build of a fresh clone stamps `GitCommitSHA = unknown` until there
  is a commit; `embed-commit-sha.sh` treats that as fine, not as an error.
