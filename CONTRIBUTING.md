# Contributing to PKRacha

## Development setup

Install Python 3.10 or newer, `uv`, `make`, Git, and a C++ compiler. Then run:

```sh
make setup
uv run pre-commit install
```

`make setup` installs the locked Python dependencies and builds the pinned
WOFF2 encoder under the ignored `woff2/` directory.

## Make font changes

1. Create a focused branch from `main`.
2. Edit the Glyphs package sources under `sources/`. Do not edit generated font
   files directly.
3. Update `FONTLOG.txt` when behavior, glyphs, metadata, or distributed files
   change.
4. Rebuild every distributed format:

   ```sh
   make build
   ```

5. Run the release checks:

   ```sh
   make test
   uv run pre-commit run --all-files
   ```

6. Commit the source changes and regenerated files under `fonts/` together.

## What the checks cover

The pre-commit hook checks the committed font files for:

- `PKRacha` and `PKRacha NL` family, full, unique, and PostScript names;
- matching CFF and OpenType names in OTF files;
- OFL copyright and license metadata;
- STAT tables in every distributed format;
- removal of `calt` from the no-ligature family; and
- the end-of-line texture-healing shaping regression.

`make test` additionally runs FontBakery's universal profile against both TTF
families.

## Pull requests (merge requests)

Pull requests run `.github/workflows/build.yml`. The required job should pass
before merging. It performs these checks in order:

1. installs only the versions recorded by the repository;
2. runs pre-commit against the committed font files;
3. performs a clean build from the Glyphs sources;
4. runs FontBakery on the rebuilt TTF families; and
5. validates metadata in every rebuilt TTF, OTF, and WOFF2 file and runs the
   shaping regression against each standard-family TTF.

Keep each pull request focused. Describe the user-visible effect, list the font
styles or glyphs affected, and include the exact local validation commands.
Include comparison images when outlines or spacing change.

Maintainers should configure the repository's `main` branch rules to require
the **Build and test fonts / build** status check and at least one approving
review before merge.
