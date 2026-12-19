# Designing a coding font people can actually read

Code is read far more often than it is written, often at small sizes, late at night, by tired eyes. PKRacha is my monospaced font for source code, terminals and technical writing, built around one question: how quickly can a reader tell characters apart?

![PKRacha specimen](specimen.svg)

## Legibility is an accessibility feature

- **Confusables first.** `0` vs `O`, `1` vs `l` vs `I`, `rn` vs `m` — these pairs cause real bugs when misread in IDs, hashes and logs. Distinct shapes matter more than decoration.
- **Comfortable spacing.** Monospace does not have to mean cramped; generous advance width and line spacing reduce eye strain over long sessions.
- **Predictable ligatures.** Ligatures should clarify operators, never hide what was typed. A separate No-Ligatures build (`PKRacha NL`) exists for readers and tools that prefer literal characters.

## Formats for every surface

Regular, Bold and Italic ship as TTF/OTF for desktop editors and terminals, plus WOFF2 for the web, so the same reading experience follows code from IDE to documentation.

## Try it

Install from the `fonts/` directory, set your editor font to `PKRacha` (or `PKRacha NL`), and read your own code for a day. Source and license: https://github.com/PKRacha/PKRacha-Font
