# Changelog

All notable changes to Yomidori are documented here. The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

Grouped by **marketing version** (a roadmap milestone), then by **build number** within it — the version stays steady while the build climbs each TestFlight upload (see [RELEASING.md](RELEASING.md)). The build heading is just `### build N — <date>`; the version comes from the `## vX.Y.Z` above it.

Each version's top section, **Unreleased (next build)**, collects entries merged to `main` but not yet in a TestFlight build; cutting a release renames it to that build's heading and opens a fresh empty one. Keep that heading immediately followed by its list items (no prose between), so the release script can promote it. A user-facing PR writes its own bullet here.

The `## vX.Y.Z` heading is written by the release lane too, whenever a release cuts a new marketing version — so nothing about a version's heading is hand-set.

**One bullet, one line — no hard wrapping.** Editors soft-wrap and rendered Markdown ignores the line breaks, while hard wraps make an edited entry re-flow into a diff nobody can read. **Order the unreleased list by what a reader notices**, not by merge order, and fold entries that tell one story into one bullet.

## v1.0.9

### Unreleased (next build)

- **Big counts have their thousands separated everywhere**: the rank legends in Progress and Upcoming, the card list's and collections' counts, and a lesson's place, where 1234 showed bare.

### build 68 — 2026-12-30

- **Sharper pages in low light, and a flashlight**: the Read the page button keeps the sharpest frame of the next half second, not the one shaken by the tap, and the camera keeps its exposure short in a dim room, grainier but sharp. A flashlight button beside the paste lights the page, for reading in bed or under a lamp that casts the phone's shadow.

### build 67 — 2026-12-29

- **A word's row under the page says what Keep will do**: a new word shows Keep in a word, a word with a card shows the card's rank as a dot that opens it, and a Sentence button beside the dot adds this page's sentence where the card lacks it. A card just kept opens from the same row, the page left as it was.
- **A review is felt, and a promotion celebrated**: a light tap for a right answer, a buzz for a wrong one, and when a question goes up a rank a flash of the new rank's color with a badge naming it, ▲ ④ Flying, over the next question. Keeping a word taps too, firmer for a new card than for a sentence added. Haptics can be turned off in Settings.
- **A card shows what its next rank takes**: its questions stand in a table of rank, right and wrong answers, the day each is next asked, and the next rank with the right answers on time it takes and the day of the last (④ ×2, 28 Feb). A review shows the question's rank as a small dot beside its tag, so an old word reads apart from a new one.
- **Built in Swift 6**: the compiler now checks the app for data races; the card stores, the dictionary and MeCab say how they are safe across threads, and MeCab takes one text at a time behind a lock.
- **The dictionary refreshed** to JMdict, KANJIDIC2 and KRADFILE as of 29 December 2026.

## v1.0.8

### build 66 — 2026-12-21

- **Japanese reads more evenly**: Live Text goes by its Japanese name, テキスト認識表示, as in the system; numbers sit against their counters (3枚中1枚目, 5件を選択中); a card's next review reads 復習できます once it is due; a card's sentences are 文 everywhere, and forgetting a card or clearing the words looked up is 消す everywhere, where cards were 忘れる. The Mac dictionary's hint under an empty search is in Japanese, where it was in English.
- **Progress's daily averages are called Pace**: the switch reads Pace (ペース), as the table then shows the pace of each period, today's against the recent days'.
- **The dictionary refreshed** to JMdict, KANJIDIC2 and KRADFILE as of 21 December 2026, some four hundred entries more, with pitch estimates for the new words.

### build 65 — 2026-12-21

- **Progress compares each period with the one before**: yesterday, last week and last month stand under today, this week and this month where they have anything in them, and a switch turns the table into daily averages, marked up or down against the period before. In totals the table counts the wrong answers; the share right moves to the daily averages.
- **The words of a JLPT level not kept yet**: an opened level in Progress lists the words of its list you have no card for, common words first, to search through and keep one by one or several at once with Select (picking rows on the Mac). A word kept this way waits for a lesson with no sentence, asked by the word alone until a page or Add a sentence gives it one.

### build 64 — 2026-12-21

- **JLPT levels open to their ranks**: a tap on a level shows its cards by rank, how much of its list is started, and Show these cards, which opens the card list at that level. The words on no list have their bar too, and against your cards every bar is its own level's mix, counted as started over cards (194 / 920), so a level of a dozen cards reads as well as the rest.
- **A meaning missed in a review shows whole**: its senses wrap to as many lines as they need, where they were cut to one line each while the sentence above had room to spare; a list longer than the screen scrolls, with a few lines of the sentence kept in sight.
- **Progress leaves out a period that repeats the row above it**: on the week's first day this week is today, and a month begun the day this week did is this week, so neither gets a row of its own then.

## v1.0.7

### build 63 — 2026-12-19

- **JLPT levels show how far each level's cards have grown**: on Progress each level's bar is its cards in their ranks' colors, the most grown first and the waiting in gray, with how many are started. A switch in the header draws the bars against the level's whole list or against your cards, so a few cards no longer leave every bar a sliver.

### build 62 — 2026-12-19

- **JLPT levels on the current N5 to N1 scale**: a word's level stands small under its title, and a kanji's level is now the new one, where it was the test's old four levels shown as if new (一 read N4). Progress counts the cards' words at each level against its list, and how many are on no list at all; the card list's sort and filter menu can show one level. From Jonathan Waller's lists, the usual estimate since the test publishes none.
- **Progress opens on one table** of today, this week, this month and all time, a row each under one row of column names: reviews, the share right, the time and the words started, so the periods read against each other. The streak going on moves to the Streaks header.
- **A review stops with its summary**: an X in place of the back shows what the sitting has done so far and how many remain, with Continue to go back to the question as it was and Done to leave. Leaving by the back lost the summary, and the sitting finished later summed up only its own part.

## v1.0.6

### build 61 — 2026-12-09

- **Big counts no longer break across two lines** on the Progress tiles, the session summary and Home's buttons: a number that outgrows its column shrinks a little to fit, on the iPhone SE from five digits.

### build 60 — 2026-12-09

- **A round X on the page lets the selection go**, at the top of the page's controls in the selection's green while a word is selected, where the drawer's small X beside Hear the sentence was easy to miss.
- **Big numbers have their thousands separated** on Progress, in the records, in a session's summary and on Home's buttons, as the counts in sentences already had, now that the reviews have passed 10,000.

### build 59 — 2026-12-09

- **Coming up** has its scale up the side, whole numbers with their lines as the Progress charts have, the same in both charts.
- **Progress scrolls smoothly** past the year of days: the grid is worked out once, and the pickers no longer rebuild the screen on every scroll frame.

### build 58 — 2026-12-09

- **An X beside Hear the sentence** lets the selection go: on a printed page there is seldom a bare spot to tap beside the word, and a tap on the next word opened the menu instead.
- **Progress** puts the days studied, the streaks and the records right after the numbers, and the span and question pickers right above the charts they shape.
- **Two pitch questions in a row** no longer carry the picked chip's fading highlight on to the next word's choices.

## v1.0.5

### build 57 — 2026-11-30

- **On the iPhone Duo** the app is laid out for the screen in use, folded or unfolded, with the tabs beside the clock; a lesson's next card no longer shows through that column, and the Read tab turns with the device unfolded, as on an iPad, staying upright only folded. Built with Xcode 27.2.

## v1.0.4

### build 56 — 2026-11-28

- **The rank history is the same on every device.** The ranks-by-day chart is replayed from the cards' own answers now, so it no longer depends on which device opened the app each day, and comes back whole with a restored backup. A card remembers when it was started, sent back to waiting or shelved, so the replay follows; for the time before, a card is read from where it stands now.

- **A backup carries the covers.** The collections' cover pictures are in the backup file now, and come back with a restore; a backup from before restores as it did.

- **Erase all data.** A button in Settings takes every card, collection, cover and the lookup history off this device and, through iCloud, off your other devices, a device that is offline now included when it next syncs. To correct a backup by hand, erase first and then restore the corrected file.

- **An answer keeps its zone through a backup and a sync.** Restoring a backup or receiving a card from another device left every answer stamped with this device's zone instead of the one it was given in; the zone now comes through as recorded.

### build 55 — 2026-11-28

- **A day's reviews stay on their day across time zones.** Every answer now remembers the zone it was given in, so the calendar, the streaks and the charts count it on the date it was given, wherever you open the app later; answers from before are taken as given in the zone the device is in at the first launch of this build.

## v1.0.3

### build 54 — 2026-11-16

- **The dictionary refreshed** to JMdict, KANJIDIC2, KRADFILE and Kanjium as of mid-November 2026, some three hundred entries more; the pitch estimates come from a newer Open JTalk and agree with Kanjium exactly as before.
- **The review's scroll indicator** runs along the screen's edge instead of over the choices.

### build 53 — 2026-11-16

- **Long words in the pitch question** no longer run into each other: the choices take a column each once the reading is too wide for two.
- **The ranks' colors tell apart.** Each rank now has its own hue as well as its own lightness, gray, silver, yellow, green, night green, sky blue, indigo, so neighbours on the charts no longer blur into each other; checked for color-blind vision too.
- **One card for a word read two ways.** Where the dictionary lists a word under two readings for the same thing (吐く はく and つく), Keep files a new sighting under the card you already have instead of starting a second, a reading question takes either reading as right, and a card that did get split has a *Merge into* row for its twin, which moves its sentences and answers over. Readings that mean something else (生地 きじ and せいち) stay apart.

## v1.0.2

### build 52 — 2026-11-04

- **Coming up's charts hold still under a finger**: the readouts keep the height of the whole span's, so moving over a slot with nothing due or fewer ranks no longer shifts the charts below.

### build 51 — 2026-11-03

- **Coming up shows ranks and questions at once**: with All, a second, smaller chart under the ranks stacks the same bars by what they ask, both read out together under one finger; the Ranks/Questions switch is gone, and 7 days/30 days stands alone in the heading. The Time chart's Per day/Added up switch moved into its heading too, out of the chart's numbers.
- **Each question has a color of its own, the same everywhere**: violet for the reading, rose for the meaning, amber for the pitch, on the review's tag, the card's rows, Coming up's Questions legend and the Progress charts filtered to one question, each with the tag's symbol in a small round mark; green is the app's and All's alone, no longer also the reading's, and blue the ranks' alone.

### build 50 — 2026-11-03

- **A sentence can be taken off a card**: Remove the sentence, under Correct the sentence on the card; a card changed on another device at the same time keeps it off rather than bringing it back.
- **Coming up's switches sit together above its chart**: Ranks/Questions moved up beside 7 days/30 days in the heading, where every chart's switches are.
- **The week starts where the system says, without a restart**: Progress's weekly bars, week records and calendar follow First Day of Week in Settings › General › Language & Region as soon as it changes.

## v1.0.1

### build 49 — 2026-10-30

- **Today stands out in the Progress charts**: the Reviews, Time and Words started bars have today's column (or this week's or month's) shaded behind them, and a tick on the baseline where there is nothing in it yet, so an empty today is told apart from no day at all.
- **An inflected word shows its dictionary form beside it with the system tokenizer too**: 訊い from 訊いた has 訊く beside it in gray, taken from the dictionary's entry where the tokenizer gives no dictionary form.

### build 48 — 2026-10-21

- **A card is the word as the book writes it**: a word kept from a page is headed as printed, in its dictionary form, こと where it was 事, 戰爭 where it was 戦争, 讀む for 讀んだ, so a word met in two spellings makes two cards. Katakana endings and prewar kana are kept as hiragana written today, 但し for 但シ and 思う for 思ふ, and a word in katakana alone takes the dictionary's kana, こと for コト but テレビ for テレビ. The card, a lesson and a review's answer show the dictionary's spelling beside it in gray, 事 beside こと, 戦争 beside 戰爭. Cards kept before keep their headings.
- **A word read in another form shows both**: the word's title is the word as recognized on the page, 戰爭, 但シ or 思ふ, with the form it was looked up in beside it, 戦争, 但し or 思う, so a misreading can still be seen.
- **A word written in kana finds the word usually written so**: こと is 事, not 琴, and よう is 様, not 酔う. The dictionary now keeps JMdict's note that a word is usually written in kana, and among common words that note decides for a word the page has in kana.
- **A run of text can be read right to left, or its katakana as hiragana**: Fix the text offers both, with what each would read, for a prewar sign written right to left (店商田山 as 山田商店) or old-style endings in katakana the page did not take as such.
- **Common verbs are no longer read as other verbs spelled alike**: 行った was 行う, 降りた was 下る, and 終った was 仕舞う. Among the verbs a cut stem could come from, the one the page's reading matches now comes first.
- **Prewar kana spelling is found**: a word that finds nothing as printed is looked up in modern kana, 思ふ as 思う, 言ひ as 言い, あはれ as 哀れ, 戰へ as 戦う, with the page still showing it as printed. は, へ and を as particles are left alone.
- **Old kanji forms are found**: a word printed in prewar forms, 戰爭 or 圖書館, that the dictionary has no entry for as written is looked up in modern forms, 戦争 and 図書館.
- **Text with its endings in katakana is read**: in the old official style, 但シ、本日ヨリ外出ヲ禁ズ, a line with no hiragana has its katakana endings and particles read as hiragana, so 但し, より and 禁ず are found where 但 stood alone. Loanwords in such a line, タワー or チーム, stay as they are, and the page still shows the katakana as printed.
- **Study's rank bars count the eggs and everything started**: with no finger on them, the line above says how many eggs wait for a lesson and how many cards are started, the hatchling up, where it named only the tallest bar.
- **Coming up colors each question by its own rank**: with all questions shown, a card's meaning known for months was colored as young as its newest question; each question now takes its own rank, as it does with one question picked, since each keeps its own schedule.
- **Progress's filters float as soon as they reach the bar**: the span and question pills slid half under the navigation bar before a copy took over; it now takes over the moment their top meets the bar.
- **A sentence marks the word whole**: a verb or adjective through its endings, 恨んでいる where 恨ん alone was green, and a する noun without its する, 黙認 in 黙認します. Cards kept before are marked the same way.
- **The meaning question no longer shows the reading**: the word as written is all that is given, so a kanji word is not read out before it is asked what it means. The pitch question keeps the reading, since the pitch is of the reading.
- **Progress shows the year as a calendar of days studied**: a square a day, filled the fuller the more was answered, with how many of the last 30 days were studied; a finger on a square names the day and its reviews.
- **Progress keeps streaks and records**: the five longest runs of days studied, a lesson's practice counting like a review, and the most reviews and time in a day and in a week, each with when it was done. A switch in Settings hides the streaks for a reader who would rather not count.
- **Cards can be searched**: a search field on the Cards list finds cards by kana in either script, by kanji, or by a word of their meaning, within whatever collection and kind of word is chosen.
- **The Review button says when the next review comes** while nothing is due, "Next in 2 hr" in place of "Nothing due", on Home and on Study.
- **Progress charts the time spent**: a Time chart under the ranks follows the span and question filters like the others, each day, week or month as a bar, or added up as the span went, and a finger on it gives that period's time.
- **A stem the recognizer left behind no longer lands on a noun spelled like a verb's form**: にけ, from a 欠 the recognizer dropped, was read as 肉 by way of にく; a deinflected form now finds verbs and adjectives alone.
- **A word written in kana alone is no longer asked its reading**: its headword is its reading. Cards that already had a reading question keep its answers in the log but are asked only the meaning and the pitch from now on, and rank by those.
- **A word's readings are listed once each**: an entry with うんざり and ウンザリ showed the same reading and pitch twice.
- **The numbers stand out**: what is due and waiting on the Review and Lesson buttons, what remains in a review, and the lesson's page count are big and plain where they were small and gray.
- **A card says when each question comes back**, under its answers: due now, or the time until the next review.
- **The camera rests while the app is away and is up again when it comes back**, so the first photo after the phone was in a pocket no longer waits several seconds.
- **A reading typed wrong is shown against the right one, kana by kana**: the kana that should not be there struck through in red, the ones missing underlined in green, so a typo reads as one wrong kana and a wrong reading as a different word.
- **A word the recognizer broke over a line is read whole**: 不気 at the foot of one column and 味 at the head of the next, or one character to a line, join into 不気味 when the dictionary knows it, lit on the picture as one.

## v1.0.0

### build 47 — 2026-10-09

- **Japanese wording tidied**: the study buttons' "nothing due" and "none waiting", the forget and keep actions, the repeat's tag, the Coming up footers, and the keyboard hints' punctuation, made consistent.

## v0.1.0

### build 46 — 2026-10-09

- **The counts of what is due catch up at once** when the app comes back to the front, and by the minute while it stays there; before, Home, Study and the tab's badge kept the number from the last time a card changed, and a review opened on dozens where they said three.

### build 45 — 2026-10-09

- **On the iPad, a card or an entry beside its list keeps its title small in the bar**: large, it only repeated the header under it, flush with the column's edge.
- **On the Mac, the review's answer sits under its question without the sidebar jumping away**, and a picture on Read fits its pane again when the window is resized, until you zoom it yourself.
- **A burst of changes reloads each screen once.** A sync applying many cards at once had every card screen reload per card; now they reload a moment after the last, which also keeps an iPad from stalling at launch.

### build 44 — 2026-10-08

- **On the iPad, Cards and the Dictionary are two plain columns**, as on the Mac, so the top of each column no longer slips under the tab bar or leaves a blank band after the columns are hidden and shown or the iPad turns.
- **A lesson's collections are ticked rows, all ticked to begin with**, with All and None over them; cards in no collection are always in, so None means those alone.
- **On the Mac, a lesson's setup is a grouped form no wider than a page, and a review's answer sits right under its question** rather than at the window's bottom.
- **More of the app from the keyboard.** A Study menu with Review ⌘⇧R, Lesson ⌘⇧L and Progress ⌘⇧P; ⌘[ goes back a screen; ↩ begins a lesson and closes a session's summary; ⌘⌫ forgets a card from its page; ⌘K keeps a dictionary entry.
- **On the Mac and the iPad, a card stays chosen and where it was scrolled when you come back** from a related word, a kanji or the Collections screen; before, the way back landed on "Select a card".
- **On the Mac, each pitch choice shows the key that picks it**: the downstep's number, 0 for flat, as the choices are laid out.

### build 43 — 2026-10-08

- **On a phone the camera stands on the drawer's edge, at the thumb's side**, and the next-page button at the other end; the page's own column is the spread's way out and the zoom, so a reach for the zoom can't take a photo.
- **A tap beside the text lets the selection go**: in Vision, a tap on the page clear of any recognized text; in Live Text, the tap outside the selection that already cleared it on the picture now clears the words too.
- **Home stands still.** The bird, large, on a faint round of its green up top, the name under it, and Read, Review and Lesson down by the thumb, just over the tab bar; nothing to scroll.

### build 42 — 2026-10-08

- **A lesson's pages keep a small title**, so scrolling a card near the top no longer fights the growing title.
- **Coming up looks a month ahead too**: 7 days by quarter day as before, or 30 days by the day, with a week's name under each; the Ranks/Questions colors switch moved under the chart.
- **A lesson is pages to swipe through.** Back and forth between its cards; Drop or Later takes a card out and the next waiting one joins at the tail; the last page's Start practice starts them all and goes straight to the practice, no screen between. ⌘← and ⌘→ turn the pages on a keyboard.
- **A review or practice ends with every card it touched**, under the numbers: the ones promoted first, each with its answers and its rank before and after; a card opens from its row.
- **Review and Lesson are two fat buttons side by side**, on Home and on Study, each in its own color with its count under its name, gray when nothing is due or waiting; Home's Progress row is gone, Progress stays a step from Study.
- **Progress's span and question filters sit between the numbers and the charts**, which is what they shape, and float under the bar once scrolled past; the title is large again.
- **An expression read inflected shows its dictionary form**: 目が眩んで on the page is titled 目が眩ん with 目が眩む beside it, as a verb alone always was.

### build 41 — 2026-10-07

- **Stroke order from KanjiVG's July 2026 release**, a year newer than the one bundled before: one more kanji, and a year of corrected strokes.
- **The dictionary is current again.** JMdict, KANJIDIC2 and KRADFILE as of October 2026, where the last builds carried September's; a `make dictionary-fresh` target refetches them so a release starts from the night's files.
- **A repeated question says so in a word beside its tag**, not in a sentence over the word that pushed the page down.

### build 40 — 2026-10-07

- **In a review, the question's name and the count stand right above the answer**, where the eyes are, and the title is back in the bar.
- **Counts of one read right in English.** A lesson of one is "1 card", not "1 cards"; the same for collections, strokes, words started, answers, and the import and forget summaries.
- **A card shows each question's rank** beside its good and again counts, under the card's own.
- **Progress is easier to find and to filter.** It has a button in Study's toolbar and a row in Home's Study list, not only a link under the ranks chart; and its two filters, the span and the question, stand together in a bar under the title that stays while the charts scroll.
- **The reading, the meaning and the pitch each have a rank of their own to look at, and a card's rank is its weakest question's.** A question picker over Study's and Progress's charts shows one question's ranks and what is coming up for it, or all; with all shown, Coming up colors its bars by rank or by what the questions ask, as you choose. The per-question history fills in from this build on.
- **The chart captions no longer wrap word by word.** The day and its count, and the ranks' numbers, go on one line where they fit and on two where seven ranks and a phone's width would break every word.
- **The reading, the meaning and the pitch each have a rank of their own to look at.** A question picker over Study's and Progress's charts shows one question's ranks and what is coming up for it, or all; with all shown, Coming up colors its bars by rank or by what the questions ask, as you choose. The per-question history fills in from this build on.

### build 39 — 2026-10-06

- **The last words in the drawer come up above the tab bar.** Since they began running under the bar, the last rows could be seen only while a finger held them up; the bar's height is a margin now. And Live Text reads a finer copy of the page, for highlights that sit closer on the word.

### build 38 — 2026-10-06

- **Sync says when something failed, and keeps saying it until it goes through.** A failed save was overwritten by *Up to date* a moment later; a save refused for a full iCloud is tried again the next time the app comes to the front; a cover changed under its upload is sent as it is now; two devices that changed a setting or a collection at the same moment settle on the same one; and turning sync off and on quickly no longer runs two engines over one state file.
- **The camera is only called ready when it runs.** A camera that was not there at one start was taken as there at the next; the notifications that tell a flat phone from one held up were ended more often than begun, which could leave the page's turn unknown; the cover scanner's shutter now waits for its frame as the page's does, and a frame that comes after a photo was picked meanwhile is let go.
- **Pictures are decoded off the main thread wherever they come in** — a file opened, a picture pasted on the Mac, a shortcut's screenshot — where a big one held the screen for a second or two; the full frame is let go once both recognizers have read it, which halves what a spread keeps in memory; the sound setup before *Hear the sentence* is off the main thread too; and the note that badges were refused in Settings can now actually show.
- **The card list and a selected phrase look the dictionary up off the main thread.** Opening Cards with a thousand cards no longer pauses while each is classed, and a phrase's entry is looked up once, not at every redraw.
- **Records from a backup, a shared collection or another device are cleaned of the impossible.** A date before 2024 or past tomorrow is drawn in (one such date ran the progress chart back to year one), an absurd offset no longer trips the app, a schedule's stability is capped at a hundred years, and a few guards keep a stray index or an empty review queue from a crash.
- **A long text reads in time.** A pasted chapter without line breaks took seconds to read into words and seconds more to show, growing with the square of its length; both are linear now, and MeCab's dictionary, when chosen, loads at launch rather than at the first glance.
- **Removing a big collection and importing a big one no longer stall.** Taking a collection off its cards is one write of the card file, not one a card; a shared collection's words find their cards in one step each; and a sentence that comes in a shared file keeps one identity on every device that imports it, so it is not twice on the synced card.
- **The shutter never waits forever.** A frame that does not come within four seconds — the camera taken by a call or another app, or stopped under the button — lets go; the preview says the camera is busy elsewhere and comes back when it is free, and a camera session that falls over is started again.
- **A store the app cannot read is never written over.** A sync push can start the app while the phone is locked, when its files are sealed; they read as empty, and the next write would have replaced them with that emptiness. Nothing is written, seeded or synced until the files can be read, and sync starts once the phone unlocks. Two copies of a card under one id, as an old build's leftovers could leave, are folded into one.

### build 37 — 2026-10-06

- **A full page of small print reads better in Vision mode.** The recognizer works at a size of its own, so on a whole page the furigana melted into the kanji beside them; a dense page is now read again in four tiles, as if zoomed in, and the tiles' characters laid into the page's lines — the line context kept, the furigana dropped, lines that were only furigana gone too.
- **Live Text's highlight lands on the word again.** Since build 35 it sat a tenth too low: the overlay was drawing against the full frame while the screen showed a smaller copy. Live Text now reads the copy it draws on; Vision reads the full frame as before.
- **Retyping a run of the page whole no longer leaves the screen deaf.** The fix sheet belonged to the row it was opened from; when the correction read the page again and took that row away while the sheet was still closing, nothing answered a tap afterwards. The sheet now belongs to the words' panel, which stays.
- **The shutter answers at once, and the still is made faster.** *Taking the page…* shows the moment the button is pressed, where there were a few seconds of nothing; and the frame is turned upright and drawn down for the screen in one pass as it is taken, not as two more 48-megapixel bitmaps afterwards.

### build 36 — 2026-10-05

- **The words run under the tab bar.** They show through the glass, and when the bar folds to its one icon on a scroll the band it leaves shows the words, not a bare strip of the drawer's color.
- **The page's controls stay on the page.** With the drawer at its tallest the column of buttons climbed into the status bar; it now keeps under it, the zoom slider shortening and then stepping aside where there is no room for it (the pinch zooms regardless).

### build 35 — 2026-10-05

- **No more freeze after the shutter.** The screen shows the page at a size it can draw at once while the recognizers read the full frame.
- **The camera's controls, where the thumb is and where they can be seen.** The camera button stands just above the zoom, nearest the thumb; after +, *Cancel* and *Start over* stand at the camera's top — the old *Back to the page* lay under the drawer's button row, since the camera was laid out over the whole screen rather than the page's room, which is also why the live preview now fills exactly that room.

### build 34 — 2026-10-05

- **A kept sentence keeps its quotation whole.** A full stop inside 「」 no longer cuts the sentence, and what follows the quote — と呟いた — stays with it; a line of dialogue on its own is a sentence by itself; a page number or running head never joins. A speech longer than 120 characters is still cut at its own full stops.
- **Small print made a size larger.** The review's title is the full-size one and what remains and the question's name beside it are readable; the labels under the progress numbers, a kanji's meanings and readings, a collection's note and tags, the parts of speech, the accent numbers and the hints under a page all went up a step.
- **The iPad's words column no longer says nothing was recognized before a page is taken.** It says the words will read out there.
- **The Mac's Collections row in the card list reads as a row**, with a chevron and the whole width to click, not a label clickable on its letters.
- **The Mac's picture zooms by menu and key** — Zoom In ⌘=, Zoom Out ⌘−, Actual Size ⌘0, Zoom to Fit ⌘9 — for a mouse without a trackpad's pinch, as the phone has its slider.
- **Ranks count from the egg.** A waiting card is 0, the first started rank 1, the migrating bird 5; a shelved card, outside the climb, shows a dash on its dot instead of a number.
- **The study settings sync.** The retention the schedule aims at, and the lesson's order and size, are the same on every device signed into the same iCloud; the later change wins. What a device keeps to itself — its look, language, badge, which hand holds it, its layout — stays its own.
- **The Swipe back setting is gone.** iOS 26 drives the back swipe with a gesture the switch no longer reached, so it had stopped doing anything; the swipe is the system's, on, as everywhere.
- **The card list sorts, groups and filters.** A new menu beside the collection filter sorts by rank, date kept or date changed — each sort also the grouping, into ranks or months, every section folding away under its header with its count — and shows one kind of word: nouns, verbs, adjectives, adverbs, expressions or the rest, read off the dictionary.
- **A collection, one looked-up word or one accepted meaning can be removed on the Mac.** Each row has it in its menu (right-click, or a long press on the phone and iPad), beside the swipe the phone had; a collection could not be removed on the Mac at all before.
- **On the Mac, a picture sent by the Read in Yomidori shortcut is read.** It was shown on the page but never recognized, so the words column said nothing was recognized.
- **The Mac can read a picture with Vision too.** A *Recognizer* picker in the page bar, as the phone's drawer has; and where Live Text finds nothing, Vision's lines stand in by themselves, so a Mac without Live Text still reads.
- **A collection's cover is chosen on the Mac, not scanned.** *Choose a cover…* opens a pane that takes a picture from Photos, a file or a drop, in place of the black camera pane with a shutter that could not fire.
- **A picture gets to the Read tab from anywhere on an iPhone or iPad.** The Paste button takes a copied picture as well as text; a folder button opens one from Files; a picture dragged onto the page from another app is read; and ⌘V on a keyboard pastes a picture or a text — the ways the Mac already had.
- **A pasted page has the camera button too.** The hint under the words said the camera button takes a new page, but a pasted text had none; now it does, on the side the page controls stand.
- **The Mac can copy a picture's recognized text.** The Copy button under the words shows for a picture, as on the phone; typed text, being in a box already, still has none.
- **Three Mac sheets have a proper size:** the card opened from a dictionary entry, *Add a sentence* on a card, and the collection's cover sheet, which came up as small as their content let them.
- **Settings and About speak of the device in hand.** On an iPad the page-controls note says iPad, not phone, and the shortcut note points to Control Center and the Home Screen rather than Back Tap; on the Mac, badges and iCloud point to System Settings and About no longer mentions a camera. The hint while a page is read names the camera button, not the Read tab.
- **The cards picked in Select can be forgotten together.** A red *Forget…* at the end of the bar asks with their number first, as the Mac's ⌫ does.
- **⌘F and ⌘, on an iPad with a keyboard.** ⌘F puts the cursor in the dictionary's search field from anywhere on that tab, as on the Mac; ⌘, opens Settings.
- **A card's row has *Forget…* in its menu** — a right-click on the Mac, a long press on the phone and iPad — asking first; the swipe stays as it was.
- **Clearing the dictionary's history takes a deliberate step.** The *Clear* that sat by the search field is now *Clear the history…* under the ⋯ menu, in red, and asks with the number of words before anything goes; the Mac's button under its column asks the same.
- **A card can be forgotten from anywhere.** On an iPad the row swipes to forget as on the phone, and the card itself has *Forget this card* under its actions, asked once, on every platform.
- **A camera button on the page, and a way back from +.** A camera button in the page's controls takes another photo, so a retake no longer means finding the Read tab; and the + pressed by mistake has *Back to the page*, which brings the page just taken back as it was.

### build 33 — 2026-10-04

- **The iPad's Read, settled.** Turning the iPad with the camera up no longer rebuilds the camera; on its side the camera takes the room, the words column waits narrow with the buttons until there is a page, and then its edge drags wider or narrower; and the bar at the top keeps its own color instead of the page's black.

### build 32 — 2026-10-04

- **The first read, warmer and plainer.** The recognizers are warmed on a page of real text as the app starts, at a priority that finishes before a finger reaches the button, so the first page should read as fast as the second; and while a page is being read the whole screen says so, not only the picture.
- **A save that fails says so.** Keeping a word, answering, filing a card or editing a collection that could not be written — a full disk, a file gone — now shows what went wrong once, instead of looking as if it had happened.
- **The camera runs lighter while you frame.** Its frames stream in the sensor's own format and only the one you take is converted, a third of the memory a frame took before.
- **Cards and the Dictionary in two columns on the iPad.** With room, the list stays and the card or the entry opens beside it, as on the Mac; a phone, or an iPad sharing its screen, keeps the stack.
- **The sections by key on an iPad.** With a keyboard, ⌘1 to ⌘4 go to Read, Study, Cards and the Dictionary as on the Mac, and ⌘0 to Home; a pointer lights the word it is over.
- **The Mac takes pictures from files only.** A web address pasted or dropped on Read is left alone, where before the app went and fetched it; a file is checked for its size before being read.
- **The iPad on its side reads like the Mac.** In landscape the page fills the left and the words stand in a column beside it, no drawer; portrait keeps the phone's drawer.
- **Close-up is gone, and 210 MB with it.** The third reader, manga-ocr on a window around the tap, read nothing the page's own readers did not; the picker is Live Text and Vision now, and the app is a third of its size, under the cellular download limit.
- **The Japanese read over.** Progress no longer says 右 for the answers got right (正解); keeping a word is 残す everywhere, a kanji is found by its 部品, strokes are 筆順, ranks are ランク, recognized text is 読み取った本文; a format for VoiceOver's percent fixed; and some thirty labels and footers that read as a translation now read as Japanese.
- **Live Text fits the Japanese picker.** The recognizer picker says Live Text in Japanese too, as Apple does, instead of テキスト認識表示, which did not fit a smaller phone.
- **About reads its name.** The name's reading with its pitch, よみどり [2], stands under the title on the About page as on Home.
- **Appearance and language of your own.** Settings lets the app be light or dark regardless of the device, at once, and English or Japanese regardless of the device, from the next time it is opened.

### build 31 — 2026-10-03

- **Aim to remember 90 % or 95 %.** A switch in Settings: at 95 % each word comes back about twice as often, for a reader who would rather see them more. Counts from the next answer, on this device.
- **A part of the word before no longer stays on under the next.** The words a joined word is made of are rows of their own word now; the first one could be left over from the selection before, with its reading and its mark.
- **Coming up, as a picture.** The Study tab's week ahead is a chart now: a bar for each quarter of a day, the questions due in it stacked in the colors of their cards' ranks, a hairline between the days, the overdue in now's bar; a finger on a bar reads out its hours, its count and its ranks, the whole week's otherwise.
- **The Mac window's sections stay in view.** A narrow window no longer clips the sidebar on the Dictionary, Cards or Read, nor folds its *Hide Sidebar* into an overflow menu: the columns fit the window they are given, and the Dictionary's can go a little narrower.

### build 30 — 2026-10-03

- **The last search result clears the search bar.** Scrolled to the end, the results list no longer springs back under the bar floating over the keyboard.
- **Review and the lesson open on Study.** Started from Home, they switch to the Study tab and open there, where they live, instead of over Home.
- **The first page reads as fast as the second.** The dictionary, the tokenizer and the recognizers are warmed up in the background as the app starts, so the first page no longer waits for them, nor holds the rest of the app while it does.
- **The drawer stays under the finger.** Dragging the drawer no longer makes it run ahead to the next stop at the start and then follow at a distance: it moves as far as the finger does, from where it was.

### build 29 — 2026-10-02

- **The drawer follows the finger.** Dragging the drawer under a page no longer shakes on the way, as if it resisted: the drag is measured on the screen and not against the handle, which moves with it.
- **Reviews coming up.** The Study tab shows the week ahead in numbers: the questions that come due today (with whatever is overdue), tomorrow and each of the five days after, a bar beside each so a wall is seen coming, and how many lie beyond the week.

### build 28 — 2026-10-02

- **The bird at home.** The Home screen shows the sparrow over the name, and under it the name read as the app reads any word: よみどり with its pitch drawn, dropping after the second mora.
- **The parts of a joined word.** Where the dictionary knows several words together as one, トロイの木馬 or 蛍光灯, the words it is made of stand under it in the drawer, each with its reading and its own Keep: 木馬 by itself, when that was the word you wanted.
- **No red circles while selecting.** Choosing *Select* in the card list no longer flashes the delete circles beside the tick boxes; a card is still forgotten by a swipe.

### build 27 — 2026-10-01

- **Cards in no collection.** The card list's filter offers *In no collection*, with their number, while there are any: the ones to tidy, ready for *Select* and *Add to…*. It goes from the menu once every card has a collection.
- **Room round the page.** The page scrolls half a screen's width beyond its own edge on every side, in every mode, so a word at the edge comes out from under the zoom and page buttons.
- **Correct a sentence in the lesson.** Each sentence on a lesson's card has *Correct the sentence* under it, as on the card itself and in a review, so a misread line is put right where the word is first learned.
- **Cards in bulk.** *Select* in the card list ticks several cards (*All* takes every one shown), and the bar under the list puts them in a collection or takes them out of one together: for the words kept before their book had a collection. On the Mac, pick several rows with ⌘ or ⇧ and the same two actions stand on the right.

### build 26 — 2026-09-30

- **The answer field takes the keys on the Mac** as each reading or meaning question comes, so typing starts at once.
- **The search tab is the Dictionary**, on every screen, since that is what it is; the sidebar and the View menu say so. On the Mac the field stands in the Dictionary column over the results it fills, ⌘F puts the cursor in it, and the Read window is titled Read.
- **Search on the Mac in three columns.** History, which folds away; the results under the field; and the entry picked from either, opening on the right. The collection filter's button reads what is chosen.
- **Cards on the Mac are a split, and reviews have keys.** The list on the left and the card on the right, ↑ and ↓ moving through it, ⌫ forgetting a card after asking. In a review ⌘↩ shows the answer, the digits pick a pitch, ⌘Y counts a miss right, ⌘⇧A adds the typed meaning, ⌘⌫ sends the card back to waiting; in a lesson ↩ starts, ⌘→ puts back, ⌘⌫ drops. The keys work on an iPad with a keyboard too, and the review reads at a page's width there and on the Mac.
- **Search on the Mac is a split.** The words you looked up stay in view on the left, a click opening one; the results and the entries on the right; kanji by parts from the toolbar, in a sheet sized for a Mac, as are the fix and card sheets.
- **A picture on the Mac.** Drop a picture of a page on the Read pane, paste one (⌘V) or open one (File › Open a Picture…, ⌘O): it is read as on the phone, with Live Text's own selection over it; *Reading* shows its text as the page instead, and *Clear* puts it away.
- **The Mac's page is one pane.** Paste the text and it shows as its reading, the readings over the words, once read; click a word, shift-click to stretch, ← and → to move (⇧ to stretch), Escape to clear; *Edit* (⌘E) goes back to the text, *Read* (⌘↩) forward again. The recognized text under the box is gone, being the page itself now.
- **A sidebar, and the keys to it.** On a Mac and on an iPad on its side the sections are a sidebar; the View menu has them as ⌘1 to ⌘4. Switching to Read puts the cursor in the text box and switching to Search in the search field, so a switch from another app lands where the paste goes. Icon buttons show what they do on hover, a word in the recognized text has a right-click menu, and shift-click stretches the selection.
- **A verb's stem reads as the verb.** 吹き出した is 吹き出す, not the noun 吹き出し; 揺すりながら is 揺する, not 強請り; 感じた is 感じる, 見た is 見る, 笑いながら is 笑う, 見せて is 見せる rather than the old 見す, 寒ければ is 寒い. The endings after a stem (た, て, いた, ながら, させられ, しまった) no longer show up as words of their own.
- **About shows the icon**, beside the name. On the Mac the tokenizer is a plain pop-up, Copy is gone from beside it since the box is the text, and Settings is laid out as a Mac's.
- **The Mac has its icon, and its recognized text folds into a bar.** The sparrow on the Mac's rounded plate, in the Dock and the Finder; and under the text box the recognized text is a bar when folded and a pane you drag when open.
- **A Mac app.** The same app builds for the Mac: the same cards through iCloud, lessons and reviews on a keyboard, search, the kanji screens, Settings (⌘,) and a backup. Read is the Mac's home: paste the text you are reading into the box, select a word or a phrase in it, and it reads out beside, with the recognized text under the box. Dropping a picture on it comes next. Not on TestFlight yet.
- **The page is read under a short drawer.** With the drawer at its lowest, the page could stay at *Reading the words…* until the drawer was dragged up, on a small screen in particular; it reads at once now.
- **A fix stays with its text.** A character or a word fixed on the page belongs to the page's text as it was read: switching to another recognizer, or taking the page again in a spread, no longer lands the fix on whatever character stands at the same place in the other text. The fix comes back with the text it was made on, and the other page of a spread keeps its own throughout.
- **A pinch starts from where the page stands.** After a double tap back, the zoom slider or a page opening at its fitted size, the next pinch or drag no longer jumps to where the last gesture left off.
- **Spaces are not an answer.** Nothing but spaces typed in a review, then *Show the answer*, no longer offers *Count it right* or *Add as an answer*; it is not answered.
- **Pasted text follows every selection.** After a word was chosen in the recognized-text strip, choosing the earlier word in the pasted text again left the drawer on the strip's word; it follows now.
- **The last meaning stays.** A card's last meaning that counts can no longer be swiped away, which brought the whole dictionary list back in its place.

### build 25 — 2026-09-30

- **A still comes out the way the icons stood.** On a phone the page is now turned the way the buttons' icons pointed when Read was pressed, which is what you saw, and no longer by the camera's own reading of gravity, which on a train leans with the braking and the curves and turned a page sideways under an upright screen. On an iPad the still follows the screen.

### build 24 — 2026-09-29

- **What the app says of itself is current.** About no longer says that nothing leaves the device, which stopped being the whole truth with iCloud sync: everything is read on the device, and nothing is sent anywhere but to your own iCloud, while sync is on. The camera permission's wording says the page is read on the device. The privacy policy names the badge permission, the images and text handed in, and what a backup holds.
- **Hear the sentence.** A speaker button reads a sentence aloud in the system's Japanese voice: on a card's sentences, in a lesson, and for the sentence around the word selected on the page. It plays with the ring switch off too, and a second press stops it. The better voices are a download in the Settings app, under Accessibility, Spoken Content, Voices.
- **Restore a backup.** *Back up cards* now saves the cards, the collections and the lookup history as one file, and *Restore a backup* in Settings brings one back: what the file has is added to what is here, a word's sentences and answers joining its card, and nothing is taken away. The covers are not in the file. A backup made by an earlier build restores too.
- **Fix more than a character.** *Fix the text* on a word or a selected phrase now also takes the whole of it retyped, for a word or a line read wrong in more than one place; a single character is still picked from the words it could be. A selection over several words on one line can be fixed as one.
- **Read any screen.** A new action for the Shortcuts app, *Read in Yomidori*, opens an image on the Read tab. Put after *Take Screenshot* in a shortcut and set to Back Tap or the Action button, a double tap on the back of the phone opens whatever is on the screen, a game's text drawn as pictures included, ready to tap, and nothing is saved to Photos. Settings says how to set it up.
- **Pitch for compounds and expressions.** Words the pitch dictionary lacks, expressions like 見当がつく and 目を覚ます and many long compounds, now show a pitch worked out for them, an expression phrase by phrase (けんとうが [3], つく [1]), marked *estimated*: on cards, in lessons, on the page, in search and in the history. Estimates are never asked in a review. Cards kept before gain it with this build.
- **A review ends right.** A question missed in a review comes back a few questions later until it is answered right; only the first answer counts for the schedule, the rest are there to finish on a right one. Stopping early is fine: a miss then comes back when its schedule says.
- **Check on the right.** Under a review's answer, *Check* now stands on the right and *Show the answer* on the left, the confirming button where iOS and the Mac put it.

### build 23 — 2026-09-29

- **Reviews due on the app icon.** Turned on in Settings, the app icon shows how many questions are due, and keeps counting up as more come due while the app is closed, reviews done on another device included. Only the number: no banners, no sounds.
- **More room for the question.** The review's title sits small beside the back button, with the question's badge and the count left at the right of the bar, instead of a large title and a badge taking the top of the screen; the pitch choices go two to a row on a small phone, and the buttons under the answer stay on one line.

### build 22 — 2026-09-29

- **Two pages as one picture.** A spread's pages now stay side by side in one picture that zooms and pans across both, the second page on the left of a page of columns and below a page of rows (a button moves it if the guess is wrong), so a word on the first page can still be tapped after the second is taken; each page is still read on its own, and a spread is two pages at most.
- **Practice right after a lesson.** A lesson ends with *Practice them now*: the words it started, every question, and a miss comes back a few questions later until each is answered right. The answers count in the schedule, so a word that took a few tries comes back sooner.

### build 21 — 2026-09-28

- **A Live Text selection reads what it covers.** A word selected on the picture no longer reads a character off, starting one early or losing one (の朱のドア for 朱色のドアが): the selection is now counted in the very text Live Text selects in.

### build 20 — 2026-09-28

- **Every sentence has its turn.** A review shows one of the card's sentences at random, not always the newest; and where the sentence has the word in another form (頼みたい for 頼む), a reading question shows the dictionary's form under it, the one to type the reading of.
- **More sentences for a word you know.** A word on the page that already has a card offers *Add this sentence* beside its mark again, which puts the page's sentence, in the form it takes there, on the card; the mark opens the card from a search too; and a card's screen has *Add a sentence*, to type or paste one met elsewhere.

### build 19 — 2026-09-28

- **The whole sentence, and a word on how it went.** A review's sentence shows whole, scrolling if it must, instead of cut short with an ellipsis, and it can be corrected right there with the pencil under it; a sitting of reviews ends in a summary of how many were answered, right and missed, the minutes, and each question's share, and a lesson ends with how many were started, put back and dropped.

### build 18 — 2026-09-28

- **A review you can read at a glance.** Each question wears its name in its own color at the top, reading, meaning or pitch; the reading gets the kana keyboard and the meaning the letters, each remembered on its own; a Check button sits under the field, so the answer can be checked without the keyboard's return key (which only settles the kana), and *Show the answer* checks what is typed first, so a right answer is right however it is sent; the buttons after a miss are proper buttons with icons.
- **The page says it is being read.** While a page is recognized, a spinner and a word stand over the whole picture, not only in the drawer; the picture still zooms and pans under them.

### build 17 — 2026-09-27

- **The meanings that count are yours to edit.** A card's screen lists the meanings a review takes as right, the dictionary's to begin with; take out the ones that make no sense to you and add your own, and only that list counts from then on. A meaning typed in another form of the same words (cut for cutting, carries for carry) counts too.
- **Reviews that keep you honest.** The questions come shuffled across all the cards, not a card's reading, meaning and pitch in a row; a right answer, typed or picked, counts as good at once, and there is no Good without an answer; a missed reading shows the reading alone, the meaning and the pitch being questions of their own.
- **The page's words, closer to their cards.** A word that already has a card shows its kept mark on the page, and the mark opens the card over the page, right after Keep too; while a page is being read into words the picture still zooms and pans, and a word selected meanwhile is taken up once the reading is done; the *Recognized text* title stays at the top of the drawer while its lines scroll, so it can be folded from anywhere.
- **The page comes out the way the phone was held.** A page taken with the phone held flat, or nearly, no longer comes out sideways: with no horizon to go by, the picture is turned the way the live view stood on the screen; held up or on its side, the phone still takes the page upright, as the turned icons show.

### build 16 — 2026-09-26

- **No freeze after fixing a character.** Picking the right character for a misread word no longer leaves the screen deaf to every tap.

### build 15 — 2026-09-25

- **Progress.** A new screen off the Study tab shows the reviewing done: today's answers, how many were right, the minutes spent and the days in a row; the same for all time; and over four weeks, three months, a year or all time (by day, week or month), the answers right and wrong for all questions or one, the cards at each rank as they stood each morning, and the words started; a finger on a chart shows that period's numbers. The time spent on each answer is kept from now on.

### build 14 — 2026-09-25

- **A steadier camera after a retake.** A page taken after a retake no longer comes out upside down, darker than the view, or from the wider camera: the camera is no longer turned between shots, and the picture is turned to the way the phone is held instead.
- **The Read tab stays upright.** Turned sideways, a phone keeps the Read tab's controls along its bottom edge, as the Camera app does, and turns only their icons; a page taken sideways still comes out the right way up. An iPad turns as before.
- **Verbs with their endings read as the verb.** 頼みたい reads as 頼む instead of 頼み and たい, 認めよう as 認める, 読もう as 読む, 行きましょう as 行く, 勉強したい as 勉強; and where the dictionary spells several words alike, the one read as on the page comes first (本 as ほん, not もと; 彼 as かれ).
- **No furigana in Vision's reading.** The small kana printed beside a word (僅 with わず) no longer end up in the text Vision reads, so 僅かに reads as 僅かに, not 僅わずかに.

### build 13 — 2026-09-24

- **The kanji-by-parts button is back.** The grid button at the end of the search box shows again when the Search tab opens with the keyboard up; it went missing when the tab started taking the keyboard as it is shown.

### build 12 — 2026-09-24

- **One card per word across devices.** The same word kept on two devices, even offline, becomes one card when they sync, its sentences, collections and meanings together; cards kept before are given their word's id once, at the first launch, merging any duplicates.
- **Sync keeps every change.** Cards kept, changed or deleted while iCloud sync was off, or before it started, are sent when it is on again; a card deleted here while another device changed it stays deleted, and one changed here while another device deleted it is kept; a card open on screen follows a review or another device instead of writing its old copy back.
- **Quicker pages and search.** A page is read into its words about four times faster, and in a moment when read again; searching in English no longer holds up typing; looking a word up no longer reloads the card screens, and covers are not decoded again on every scroll.
- **No crash on a long word with iCloud on.** Looking up a long word or phrase (お誕生日おめでとうございます) no longer crashes the app when iCloud sync is on, nor keeps crashing it at every launch after. Pressing two answer buttons at once in a review or lesson counts one answer instead of crashing on the last card or skipping the next; the same meaning can't be accepted twice.
- **Cards can't be lost to a file the app can't fully read.** A card, collection or lookup this version cannot read (one written by a newer version, say) is kept as it was and written back, instead of the whole file being read as empty and overwritten; a file that can't be read at all is set aside. Covers are kept too if moving them to their new folder or saving a collection fails.
- **The page behaves.** A character fixed on one page no longer changes the next page; coming back to the Read tab keeps the page, its words and the selection instead of reading it again; a photo from the library is not loaded again on every return; tapping Read from a word's entry goes back to the page instead of throwing it away; the camera no longer stays on after leaving the tab, or takes a picture on its own later; a Live Text selection is followed without polling.
- **No crash on a retake.** Retaking a page after selecting a word in Live Text and pressing Read the page no longer crashes the app.

### build 11 — 2026-09-24

- **No more words made of endings.** Endings and particles next to each other no longer turn into an unrelated word spelled the same in kana (逢ったが no longer shows 箍, *hoop*); kana expressions like かもしれない still read as one.
- **One page, one selection, and taps at once.** A page is read into its words once, in a moment, and the picture, the recognized text and the drawer show the same selection: tap a word in any of them and it is lit in all three. A long press stretches the selection to another word, across lines if you like, and the drawer shows the whole phrase first (looked up as one when the dictionary knows it) and each word under it. Taps are instant: a word lookup that searched the whole dictionary each time now uses its indexes, which also speeds up search.
- **Tap a word in Vision mode.** A tap on a line lands on the character under your finger, and the word there is outlined on the page and read out in the drawer, with its reading, pitch, meaning, Keep and Fix a character, as a Live Text selection is; vertical columns included. The sentences it keeps come from Vision's own reading of the page.
- **Find a kanji by its parts.** While you type a search, the grid button at the end of the search box opens every part kanji are built from, by stroke count: tap the ones you see, parts that lead nowhere fade, and pick from the kanji that have them all; it goes in where your cursor was, or over what you had selected, and you are back to typing.
- **Tidy search and history rows.** Each entry is two even lines, the word with its reading and pitch, then its meaning; no more words squeezed into a column, rows left half empty, or pitch numbers cut off.

### build 10 — 2026-09-23

- **Start again while a page is read.** Tap Read while the page is still being read, a blurred shot or one frozen too soon, and the camera is back at once: the reading is abandoned, not waited for. The two recognizers also read side by side now, so a page is ready sooner.
- **Paste text to read.** Beside the photo library under the camera, the paste button puts copied text where the page would be: select in it and its words read out as from a photo, to keep, look up and fix the same way. Tap Read to go back to the camera.
- **The page's controls on your side.** The zoom is a slider now, one stroke of the thumb instead of taps, and it stands with the next-page button and the spread's way out in one column on one side of the picture, the zoom nearest the thumb. Settings puts that column left or right, for the hand that holds the phone.
- **Search is ready to type.** Switching to the search tab puts the cursor in the field, and every result and history line shows its reading with the pitch drawn over it.
- **Safer with what comes from outside.** Shared collections, records from your other devices, photos and covers are checked and cleaned before the app keeps them: oversized files and images are refused, text that could hide or reverse what it says is cleaned, and a broken schedule is dropped instead of breaking reviews.

### build 9 — 2026-09-23

- **iCloud sync.** Your cards, collections with their covers, and lookup history are kept the same on your devices through your own iCloud: a card kept on the phone is there to review on the iPad, and one answered on both before they met keeps both answers. On in Settings, where it can be turned off and shows how it is doing. The export there is now *Back up cards*.
- **Cards keep text, not photos.** The photo toggle under a page is gone, and so are the page photos and sentence crops on cards and reviews: the first launch deletes the ones kept, which would otherwise weigh on syncing. A card keeps its sentences as before. Covers stay, stored smaller.
- **The Read button is a round glyph.** The text-scanning glyph alone on a round button where the shutter sits, no caption; VoiceOver still names it *Read the page*.
- **Fix a misread character.** Under a word from the page, *Fix a character* shows the word's characters; tap the one the recognizer got wrong and pick the right one from the dictionary's words spelled like the rest (街皮 offers 樹 for 樹皮), or type it. The page's text is corrected in place, so the word is looked up again and Keep saves the corrected sentence; the rest of the word stays as it was.
- **Share a collection.** A collection's screen shares it as a .yomidori file, its words and the sentences they were met in, without photos, cover or reviews. Opened on another phone, from AirDrop, Messages or Files, or imported from the collections list, it joins the collection of the same name: new words wait for a lesson, words already kept gain the sentences they lacked.

### build 8 — 2026-09-23

- **Vision reads a vertical page.** In Vision mode a paperback's columns come back as lines with their places on the page, so a column is tapped as a line is and a kept sentence's crop is cut from a vertical page as from a horizontal one; the older text request, which never read vertical print, is gone, and the percentage under a tapped line is the request's own confidence.
- **Both answers on a card count.** Answering a card's second question in a review no longer wipes the first one's schedule and log line, which it did whenever a card's reading and meaning came up in the same session.
- **Export your cards.** Settings shares the cards file, one JSON document, to keep a copy or move them elsewhere; the photos stay on the device.
- **The button under the live image says what it does.** It is a round button with the text-scanning glyph, named *Read the page* to VoiceOver, in place of a camera's shutter disc; the cover scan's is *Scan the cover*; the volume buttons and the Camera Control freeze the page as before.
- **The word is marked where it is.** A word kept from a sentence that opens a paragraph is no longer marked one character too far on its card: the indent before the sentence is not counted.
- **VoiceOver reads the page.** The lines found on a page are elements to pick, the drawer's height is adjustable, a reading is spoken as one word with its pitch number, Japanese text is spoken in a Japanese voice, and the words under a page and the pitch choices are buttons that say when they are selected; with Differentiate Without Color on, the selected word is outlined.
- **VoiceOver through a review and the lists.** The verdict takes focus as soon as an answer is checked, the count of cards left says what it is, the tag chips say whether they add or remove, a collection's membership and the filter's choices announce their state, the history's icons say where a word came from, and a page announces when it has been read. On a keyboard, Return grades Good and 1 grades Again.
- **Larger type fits.** The wordmarks, the kanji glyph, the rank marks, the stroke numbers and the pitch line grow with the text size; rows that ran out of width at the larger sizes, an entry's gloss, a review's question, a lesson's three buttons, the cover's lines, stack instead of truncating; the page buttons are a full finger wide.
- **Readable marks.** The rank numbers are black on the light ranks and white on the dark ones, so every one reads against its dot; the silver text by day is darker; the count beside the rank chart is plain text. The stroke order says what it is to VoiceOver, replays on its action, and draws at once when Reduce Motion is on.
- **About credits everything bundled.** KANJIDIC2, KRADFILE, KanjiVG and manga-ocr join the list on the About screen; the notices name manga-ocr's license right, Apache 2.0, and a stray mark is gone from IPADic's.
- **Small fixes on the way.** The zoom buttons work again after a trip to another tab while a page is up; the Study badge updates as soon as the due cards are done; a cover scanned and then dropped no longer lingers on disk; a close-up still being read no longer lands on the next page; and in the demo, Keep files a word under the collection picked.
- **Small things.** A kanji's JLPT level reads N5, as printed; the drawer under a page opens at its strip; the zoom buttons reach the same limit in every mode.
- **A collection's tags are chips.** On the collection screen the name and note rows say what they are, and the tags show as chips you remove with a tap, add from a field, or pick from the ones other collections use.
- **Room in the drawer.** The Retake and Add-next-page buttons are gone from under a page: the next page is the + at the picture's bottom left, just above the drawer; a retake is a tap on Read while you are on it; and while a spread is open, an × with the page count sits at the top of the picture to start over.
- **The collection's name under a page** truncates instead of squeezing its icon, and changing it no longer reflows the row.
- **Ranks as a chart.** Study draws the ranks as bars from the nest up to the migrating bird, each in its own color; touch a bar for its number. The nest is the floor now, the egg next. A rank is numbered 0 to 6, the nest to the migrating bird, on a dot of its color, on the chart, in the list and on the card.
- **A tap on the tab you are on** goes back to its first screen and to the top of its list, as elsewhere on iOS.
- **The drawer comes to rest.** Let go and it settles at the nearest of three heights, a strip, half, or most of the screen; a double tap on its handle takes it to the largest and back.
- **Five along the bottom.** Home first, with the name, the Read button and what study is waiting, Settings and About in its corner; then Read, Study (review, lessons, the ranks), Cards (the list and the collections), and the search pill. Scrolling the drawer collapses the bar into its pill.
- **One Clear button on the history**, not one per line.

### build 7 — 2026-09-22

- **The camera in landscape.** Turned sideways, the live image fills the screen instead of shrinking to a portrait strip, and the still comes out the way the phone was held.
- **Vision tries the new document request.** In Vision mode the still is read first with iOS 26's document request, which returns lines with their places on the page; the older request, which never read vertical print, is the fallback. If boxes appear over a vertical page, that request works where the old one did not.
- **The readout, tidied.** The tokenizer is a small menu now and the book field is gone, so the row under a page is the collection, the tokenizer, the photo toggle and Copy. A word's row is its word, reading and Keep; the meaning, the system dictionary and *Full entry*, with the kanji and the words around it, open under the row. A long reading takes a line of its own instead of breaking mid-kana. 負えません finds 負う: a potential stem now reaches its verb. Endings and particles (ません, った) are no longer listed as words.
- **The page reaches the drawer.** The still is laid out down to the drawer's edge, so the bottom of the page can be reached, and it follows the drawer when a drag ends; while the finger is down the drawer lies over the page or leaves a gap. The zoom and the place on the page keep across that, and the drawer follows the finger as it should. The tab bar stays while a page is up, so Cards and Search are a tap away and the page is there when you come back.

### build 6 — 2026-09-22

- **Collections with covers, tags and a note.** A collection is edited on its own screen: scan the cover with the camera or pick it from the photos, and the words read off it are offered for the name and the note, the largest print first, so a title is picked rather than typed. Tags are your own words, book, magazine, an author; the ones already in use are a tap away. The list shows the covers, notes, tags and counts. On Cards, the filter takes any number of collections, or every collection with a tag, or all cards.
- **A history of lookups.** The search tab, while its field is empty, lists the words you looked up, newest first: opened from a search or shown under a page, with a mark on the ones that have a card. Particles and the like are left out. Swipe to forget one, Clear for all; tap to open the word and keep it after all.
- **Collections.** Group cards by book or anything else, a card in as many as you like. Under a page, the collection menu beside the photo toggle sets where Keep files a word, remembered until you change it, a new one named on the spot; a card's screen ticks its collections. Cards filters by collection and lists them, with rename and remove; a lesson can draw from chosen collections. Search results mark the words that already have a card.
- **Ranks, in birds.** A card is an egg while it waits, then a hatchling, a chick, a fledgling, flying, and migrating as its reading settles for a week, a month, four months and a year; shelved cards sit in the nest. Nothing retires. Cards shows the count at each rank and each card its own. A miss now costs at most one rank instead of the scheduler's drop to days; a card you truly forgot goes back to waiting from the review, to come back through a lesson. Reviews come most recently answered first, so a short session churns the fresh cards and the backlog trails.
- **Lessons.** A kept card waits; only a lesson puts it into review. From Cards, a lesson takes the next few waiting cards (how many, and oldest, newest, random or common words first, chosen at the start) and shows each whole: Start it, put it back for Later, or Drop it; then Review them now. Cards are listed by stack, in review, waiting and shelved, and a card's screen moves it between them: start it now, send it back to waiting, or shelve it for the record and never review it. Cards you kept but never reviewed are waiting now.
- **Reviews are typed.** The reading is typed in kana and checked strictly, as before; the meaning is typed in English and checked leniently against every gloss, a whole gloss or a phrase of one, one typo forgiven. The verdict only suggests the grade: on a miss, *Count it right* takes the point for a typo too broken to forgive, and *Add as an answer* also keeps your wording on the card, where it counts from then on; the card lists your meanings and lets you add or remove them. *Show the answer* gives up on a question. The typed-answer switch is gone, since typing is the way.
- **A card's dates and its record.** A card shows when it was added and last changed (a sentence, a photo, a new sighting; reviews do not count), and how each question has gone, good against again; the list shows how long ago each card changed. Every answer is kept on the card, for the graphs to come. Correcting a sentence and removing photos are plain rows on the card now, where before they hid in a section header.
- **Read first, cards as the front page.** The first tab is the camera itself, live; the bar hides while a page is frozen and the page keeps when you switch tabs. The app opens on Cards: what is due with a Review button on top, the cards under it, Settings and About in the top corner.
- **iOS 26 is the floor.** The app asks for iOS 26; the fallbacks for older systems are gone. Nothing changes on a phone that has it.
- **A tab bar.** Home, Cards and Search are tabs along the bottom; on iOS 26 the search is its own pill that opens into the search field. Cards shows how many are due. Settings and About are the gear and the ⓘ at the top right of home, out of the thumb's way. The camera still opens from the big Read button and hides the bar.

### build 5 — 2026-09-21

- **Settings, with a swipe-back switch.** A Settings screen beside About. Swipe back is on, as everywhere on iOS; off, only the back button leaves a screen, so a swipe meant for a word on the page's left edge never pops you home. The typed-answer switch lives there too, as well as in the review's toolbar.
- **The page stays.** Swiping back to home from a frozen page, by accident or not, and coming back to Read finds the still, its pages, the mode and the zoom as they were left; nothing is read again.
- **Stroke order.** A kanji's screen draws it stroke by stroke over its faint finished form, each stroke numbered; tap to watch again. The data is KanjiVG, built into the bundled dictionary.
- **Three questions per card.** The meaning is always asked now, on its own schedule, so the toggle is gone; and where the dictionary knows the word's pitch, a third question shows every pattern the reading allows, drawn as they would be printed, and you pick the right one.
- **Photos on request, sentences you can fix.** A card keeps the page photo and the crop only while the photo toggle beside the book field is on; off by default. On a card, each sentence has a pencil to correct what the recognizer read (the word is found again in the corrected text) and, where photos were kept, a button to drop them.
- **Kanji, and the words around a word.** A word's screen, on a card or from a search, now lists every reading with its pitch, the meaning, each kanji in the word, the other words read the same way with their pitch side by side (はし: 橋, 箸, 端), and the words it appears in. A kanji opens on its own: on and kun readings, name readings, meanings, stroke count, school grade, JLPT level and frequency, the components it is made of, and the words it is in. The data is KANJIDIC2 and KRADFILE, built into the bundled dictionary.
- **Tap to focus.** A tap on the live image focuses and meters on that spot; when the page moves, the camera goes back to following it.
- **The drawer lies over the page.** Dragging it no longer relays the page out under it, so the drag is smooth and the still keeps its zoom; the page is sized for the drawer at its smallest. A still opens filling the width, its top in view, and two buttons beside it zoom in and out one-handed. Live Text's selection highlight re-measures on every layout and zoom, so it no longer drifts off its word.
- **Every word in a selection.** Select a run of text on the page and each word in it is listed, a compound the dictionary knows (蛍光灯) as one word and an inflected verb under its dictionary form (照らされていた finds 照らす). The meaning opens on a tap anywhere along the word's row; the dictionary and Keep buttons are icons, so a long reading no longer wraps them. Live Text is the recognizer a page opens in.

### build 4 — 2026-09-18

- **A drawer you size yourself.** Under a frozen page, the readout is a drawer with a handle: drag it down for the page while looking for a word, up for the reading and the meaning once found; it remembers. The recognized text sits behind a fold, closed unless you open it.

### build 3 — 2026-09-18

- **A home screen.** The app opens on its name with one big *Read* button, *Cards* with how many are due, and *About*; the camera starts only when you ask. Reopened after a restart, it returns to the screen you were on.
- **About.** Top left of the camera: the version, the promise that nothing leaves the device, how the pitch line is read, and the licenses and notices of everything bundled, JMdict, Kanjium, MeCab, IPADic and Mecab-Swift.
- **Keep a word.** Beside a tapped word, *Keep* makes a card of it: the line it stands in as the sentence, with the word marked, and the page it was read from. A word kept again gets another sentence on the same card. *Cards*, top right, lists them and opens each with its reading and pitch, its sentences and its pages; swipe to remove.
- **What a card keeps.** A kept sentence now runs from full stop to full stop across the page's wrapped lines. *Add next page* on a frozen page takes the next still and reads the two as one text, so a word or a sentence cut by the page turn is whole; the card keeps every page. A kept word's card now carries a crop of the sentence's own lines out of the page, shown under the text on the front of a review; on a vertical page, where lines have no positions yet, the whole page stands in as before. A field above the transcript takes where you are reading, in your own words, and remembers it; each sentence you keep records it, and the card shows it.
- **Review what is due.** From *Cards*, *Review* runs the cards whose time has come, one at a time: the sentence from the page with the word marked, then a tap for the reading with its pitch and the meaning, then *Again* or *Good*. The scheduler is FSRS; a new card comes back in three days after a *Good*, tomorrow after an *Again*, and the intervals grow from there. No streaks, no reminders.
- **Type the reading.** A switch on the review asks for the reading typed in kana instead of tapped; it is checked strictly, katakana counting as hiragana, and the verdict shows with the answer, with the grade it suggests ready to press.
- **Ask the meaning too.** A switch on a card makes it also ask what the word means, as its own question with its own schedule; the reading is shown on that question's front, the senses and the dictionary on its back. Off by default: the reading is what the app is for.
- **Search for a word.** From home, type kana or kanji to find words that start with it, or English to search the meanings; a result shows the word with its pitch and senses, and can be kept as a card that asks for the word alone until a page supplies a sentence.
- **The system dictionary, one tap away.** Beside a tapped word, on a card and on the back of a review, *Dictionary* opens the phone's own dictionary on the word, スーパー大辞林 when it is installed, for the Japanese meaning; the button appears only when the dictionary has the word.
- **The pitch over the reading.** A tapped word the dictionary knows shows its reading with the Tokyo pitch accent drawn over it, a line over the high morae dropping where the accent falls, and the downstep number beside it; from Kanjium, built into the app with JMdict.
- **The meaning, one fold away.** Under a tapped word, a "Meaning" fold opens its JMdict entries: headword, readings, and the senses' glosses in English; a word with no entry says so, which is what a misread word looks like. JMdict is built into the app from its source at build time.
- **Inflected words find their entry.** A verb or adjective tapped as its stem (頷い, 漂っ, 古く) now opens the entry for its dictionary form (頷く, 漂う, 古い) under *Meaning*, with either tokenizer.
- **Words and their readings under the transcript.** The Live Text transcript is shown as its words, each with its reading over it, and a tap shows the word large with its reading and dictionary form; a switch runs the same page through the OS's own analyzer or through MeCab with IPADic, to compare them on real pages, and the transcript copies out with one button.
- **Select a word on the page.** In Live Text mode, a word selected on the page itself, the way text is selected in Photos, is read out below as if tapped in the strip, with its reading, pitch, meaning and Keep, and its line as the sentence. iOS 17 and up; on iOS 16 the words under the transcript remain the way.
- **The frozen page zooms.** Pinch the still to zoom and drag it to pan, in every mode, so a small word is easy to hit; a double tap brings the page back.
- **The volume buttons are a shutter.** Either volume button, or the Camera Control on phones that have one, freezes the page, so the book stays in the other hand. iOS 17.2 and up; before that the shutter is on screen.
- **A third reader up close.** Reading up close now also shows what manga-ocr, an on-device model built for Japanese lines, makes of the few characters around the tap, beside Vision and Live Text; it reads vertical print and bold print where the others stumble. Only in builds that bundle the model.
- **The close-up reads the whole line.** Reading up close now cuts the whole line under the tap out of the still, with the paper around it, instead of a square that halved the glyphs at its edges; a word near the end of a line reads as well as one in the middle.
- **ヨミドリ under the icon** on a phone set to Japanese; Yomidori elsewhere, as on the two storefronts.

### build 2 — 2026-09-17

- **The still is the sensor's full frame.** Build 1 froze a preview-sized frame of about a megapixel, which is why small print read so badly; the shutter now keeps the full-resolution frame, and reading up close has real pixels to work with.
- **The camera permission asks in a sentence, in English too.** Build 1 showed English devices the raw key instead of the reason.

### build 1 — 2026-09-17

- **The camera reads the page.** Frame a paperback and press the shutter, or choose a screenshot from the photo library; the still freezes on the screen with every line Vision recognized boxed over it, and a tap on a line reads it out large with the recognizer's confidence. A switch at the bottom shows the same still through Live Text instead, with its transcript and its own text selection, or reads up close: tap a word and a full-resolution square around it is read on its own, by both engines, and shown magnified. Pinch the live view to zoom before the shutter; up close the camera goes macro on phones that have it. Both engines run on the device; the image never leaves it. This is the spike the roadmap starts with: which on-device engine, if either, reads a real page and its vertical columns.
- **The mascot on the icon.** A silver Java sparrow, head-on and mochi-round, perched low on a silver rule with its toes showing, drawn in night green and silver; the placeholder roundel retires.
