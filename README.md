# PKRacha

PKRacha is a monospaced font for source code, terminals, and technical writing.
It emphasizes clear character shapes, comfortable spacing, and predictable
ligatures.

## Install

Download the repository and open the `fonts/` directory. Choose one desktop
format for each style—TTF or OTF—and avoid installing both formats at the same
time.

- macOS: double-click each font file and select **Install Font**.
- Windows: select the font files, right-click, and choose **Install**.
- Linux: copy the files to `~/.local/share/fonts/`, then run `fc-cache -f`.

Use the files in `fonts/No-Ligatures/` when you want the separate `PKRacha NL`
family without contextual alternates, texture healing, or coding ligatures.

## Configure editors

Visual Studio Code (`settings.json`):

```json
{
  "editor.fontFamily": "PKRacha",
  "editor.fontLigatures": true
}
```

For the no-ligature build, set `editor.fontFamily` to `PKRacha NL` and set
`editor.fontLigatures` to `false`.

Zed (`settings.json`):

```json
{
  "buffer_font_family": "PKRacha"
}
```

JetBrains IDEs: open **Settings → Editor → Font**, select `PKRacha`, and enable
font ligatures if desired.

Terminal applications use the same family name. Open the terminal's profile or
appearance settings and select `PKRacha` or `PKRacha NL`.

## Use as a webfont

```css
@font-face {
  font-family: "PKRacha";
  src: url("PKRacha-Regular.woff2") format("woff2");
  font-style: normal;
  font-weight: 400;
  font-display: swap;
}

code,
pre {
  font-family: "PKRacha", monospace;
}
```

Add corresponding `@font-face` entries for Bold (`font-weight: 700`) and
Italic (`font-style: italic`). Distribute the [LICENSE](LICENSE) with the font
files.

## Develop

Requirements: Python 3.10 or newer, `uv`, Git, `make`, and a C++ toolchain for
the WOFF2 encoder.

```sh
make setup
make build
```

Generated OTF, TTF, and WOFF2 files are written to `fonts/`. The
`fonts/No-Ligatures/` directory contains builds without contextual alternates,
including texture healing and coding ligatures.

Install the local commit checks once:

```sh
uv run pre-commit install
```

Run the same checks manually with `uv run pre-commit run --all-files`. See
[CONTRIBUTING.md](CONTRIBUTING.md) for the source-editing and pull-request
workflow.

## Install a development build on macOS

```sh
make install
```

This target rebuilds the font and installs the OTF files in `~/Library/Fonts`,
so it is intended for macOS development machines.

## License

PKRacha is distributed under the SIL Open Font License 1.1. It is derived from
[0xProto](https://github.com/0xType/0xProto). See [LICENSE](LICENSE) for the
copyright notices and license terms.
