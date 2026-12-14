# Victory quotes

Each JSON file maps a roster key (the same keys used by `tools/build_fight.py`)
to 1-4 victory quotes.  The win screen cycles through four slots, so shorter
lists are padded by repeating the last quote.

| File | Runtime value (`Q_LANG`) |
| --- | --- |
| `en.json` | 0 (English, default) |
| `pt-BR.json` | 1 (Portuguese - Brazil) |
| `es.json` | 2 (Spanish) |
| `fr.json` | 3 (French) |
| `ja.json` | 4 (Japanese) |

The OPTIONS > LANGUAGE row stores the selected index in `Q_LANG`
(`$F07F`, one byte); the next victory screen uses it.  `FightMain` initialises
it to 0 at power-on only, so changing it in OPTIONS persists across matches.

## Formatting

Quotes are word-wrapped into at most two rows of 30 glyphs and folded onto the
lifebar font.  For Latin languages that font contains
`A-Z 0-9 . : ! ? ' - / +` and space, so accented source text is transliterated
(`VOCÊ` -> `VOCE`, `ÇA` -> `CA`, `¡`/`¿` are dropped).  Keep each quote at 60
characters or less after transliteration; `tools/tests/test_quotes.py`
validates this.

Japanese uses the kana table added for the JAPANESE option
(`tools/kana_charset.py`, glyphs in `assets/fonts/kana8.chr`).  The 8x8 font
has no kanji room, so `ja.json` is written in hiragana/katakana; full-width
`！？` and `…` are folded by NFKC to the ASCII punctuation already present.
The fight HUD has no free 173-tile BG3 window, so the build uses the first
Japanese quote of each fighter and stores only the kana it needs.  At the
first match-over frame `JaQuotePrepare` copies those glyphs into the 20 free
BG3 tiles (1004..1023) plus 13 ASCII slots the win screen does not draw
(41..53); the quote row uses per-quote slot codes.  All four runtime slots
show that same first quote.

## Sources

- KOF '98 in-game win quotes, cross-checked with the SNK Wiki, KOF Fandom and
  English Wikiquote character pages.
- Street Fighter Alpha 2 quotes for Ryu, Ken, Chun-Li, Sakura and Vega, from
  the GameFAQs Quotes/Dialogue Guide (FAQ 916) and the Street Fighter Wiki.
  M. Bison (Vega in Japan) uses quotes from the Street Fighter II series,
  prioritizing Street Fighter II and Super Street Fighter II Turbo HD Remix,
  from the Street Fighter Wiki `M._Bison/Quotes` page.
- Fatal Fury / Art of Fighting quotes for the SNK guest characters.

Translations are free adaptations kept short enough for the 30x2 HUD rows.

### Mr. Karate (Robert variant)

Source: [SNK Wiki — Mr. Karate/Quotes](https://snk.fandom.com/wiki/Mr._Karate/Quotes).
The four slots are free adaptations for the two-row HUD: Kyokugen's
invincibility (KOF '96 Game Boy), the training criticism and masked identity
(SVC Chaos), and Yuri's safety (Art of Fighting's Ryo pre-battle dialogue,
rephrased for the victory screen). They are adaptations, not verbatim dialogue.
The speaker is Robert: self-identification uses Robert, and Yuri is addressed
as "my love" / "meu amor" / "mi amor" / "mon amour", never as his sister.

### Jason, John and Lucia (GTA tribute trio)

- **John Crawley**: [SNK Wiki — John Crawley/Quotes](https://snk.fandom.com/wiki/John_Crawley/Quotes)
  (Art of Fighting 2 win quotes, cross-checked with the GameFAQs AOF2 quote
  list). Slots 1/2 are the English win quotes, slot 3 is the Japanese win
  quote ("I've seen hell on the battlefield..."), slot 4 the short "That all
  you've got? That's too bad."
- **Jason and Lucia**: lines transcribed from the characters' own voice banks
  (`Jason_Quotes.md` / `Lucia_Quotes.md`, groups 12 and 13). The victory slots
  reuse the taunt/victory lines ("Stuck together..." / "What matters is who
  you know..."), shortened to fit the two 30-column rows.
- **CJ (Carl Johnson)**: [GTA Fandom — Carl Johnson/Quotes](https://gta.fandom.com/wiki/Carl_Johnson/Quotes),
  picking lines from the "Car-jacking", "Fighting" and "Shooting pedestrians"
  groups: "Welcome to San Andreas, fool!", "You picked the wrong playa, fool!",
  "Is that the best you got? Too bad." and "CJ, remember the name!". The
  stronger profanity is dropped because the lifebar font only carries
  `A-Z 0-9 . : ! ? ' - / +`; the street tone stays.

Translations are free adaptations. John keeps his AOF2 bravado in all four
languages; Jason/Lucia keep the trailer dialogue's tone; CJ keeps the San
Andreas slang ("playa", "fool", Ganton bravado) in every language.
References to an opposing Ryo remain references to Ryo.

### Li-Fen (Lin Fen)

Li-Fen is 18, Chun-Li's **adopted younger sister** and the resident computer
expert.  Her four slots mix the family backstory with Linux/sysadmin culture:

- **"M. Bison killed my mom and my older sister's dad. IT wins."** — the story
  slot.  The English/Portuguese/Spanish/French rows use **M. Bison**; the
  Japanese row uses **Vega (ベガ)**, the Japanese name for the same
  character.  Li-Fen's biological mother and the father of her adopted older
  sister, Chun-Li, were killed by him.  She refuses to be intimidated because
  IT/technology and information outlive his brutality.  The rows compress the
  family clause to fit 2x30: Portuguese says "mãe e o pai da irmã mais velha"
  and uses **TI** (Tecnologia da Informação) for tech+info; English/Spanish
  keep "my mom and my older sister's dad"; French says "maman et papa de ma
  grande soeur" and uses **IT**; Japanese keeps "my mother and my older
  sister's father" and uses Vega.  The adoption is documented here and in her
  character entry.
- **"Talk is cheap. Show me the code."** — Linus Torvalds, Linux Kernel
  Mailing List, 25 Aug 2000
  ([LKML](https://lkml.org/lkml/2000/8/25/132);
  [Wikiquote](https://en.wikiquote.org/wiki/Linus_Torvalds)).
- **"I use Arch. Have you tried turning it off and on again?"** — combines
  the Arch Linux user meme with the IT-support line popularised by *The IT
  Crowd* (2006), covering the Linux-professional side in one row set.
- **"Linus, you're being a dick. Stop it."** — condensed from Sarah Sharp's
  July 2013 LKML call-out of Torvalds ("Linus, you're one of the worst
  offenders when it comes to verbally abusing people and publicly tearing
  their emotions apart... I'm not going to put up with that shit any more";
  [LKML thread](https://lkml.org/lkml/2013/7/15/407)).  The blunt "being a
  dick" framing is the one used by the 2018 press coverage of Torvalds's
  apology (Fast Company, Gizmodo).  Japanese softens it to "don't hurt
  people".

Torvalds's "So Nvidia, f*** you!" (Aalto University, 2012) was researched but
left out: the HUD font has no `*`, and the four slots already cover the
family story, the programmer, the Linux professional, and the woman who
called him out.  Translations are free adaptations; the Japanese build shows
only the first quote (the Vega story) because the 8x8 kana cache has room for
one line set.

### Orochi, Orochi Chris, Orochi Shermie and Orochi Yashiro

Sources (SNK Wiki): [Orochi/Quotes](https://snk.fandom.com/wiki/Orochi/Quotes),
[Orochi Chris/Quotes](https://snk.fandom.com/wiki/Orochi_Chris/Quotes),
[Orochi Shermie/Quotes](https://snk.fandom.com/wiki/Orochi_Shermie/Quotes) and
[Orochi Yashiro/Quotes](https://snk.fandom.com/wiki/Orochi_Yashiro/Quotes).
The four slots blend KOF '97/'98 and KOF 2002/2002 UM battle and win lines;
the originals are Japanese, so the English rows follow the wiki translations
and the Portuguese/Spanish/French rows are free adaptations kept inside the
two 30-column HUD rows.  The Japanese rows are kana-only and use the same
lines from the wiki (the HUD shows the first one, as for every fighter).
