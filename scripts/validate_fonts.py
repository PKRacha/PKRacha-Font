#!/usr/bin/env python3
"""Validate PKRacha naming, licensing metadata, and shaping regressions."""

from pathlib import Path

import uharfbuzz as hb
from fontTools.ttLib import TTFont


ROOT = Path(__file__).resolve().parents[1]
FONTS = ROOT / "fonts"
STYLES = ("Regular", "Bold", "Italic")


def names(font: TTFont, name_id: int) -> set[str]:
    return {
        record.toUnicode()
        for record in font["name"].names
        if record.nameID == name_id
    }


def shape(font_path: Path, text: str) -> list[str]:
    data = font_path.read_bytes()
    face = hb.Face(data)
    font = hb.Font(face)
    buffer = hb.Buffer()
    buffer.add_str(text)
    buffer.guess_segment_properties()
    hb.shape(font, buffer)
    glyph_order = TTFont(font_path).getGlyphOrder()
    return [glyph_order[info.codepoint] for info in buffer.glyph_infos]


def validate_names(font_path: Path, expected_family: str) -> None:
    font = TTFont(font_path)
    visible_names = set().union(
        *(names(font, name_id) for name_id in (1, 3, 4, 6, 8, 9, 11, 12, 16, 21))
    )
    assert visible_names, f"no visible names in {font_path}"
    assert all("0xProto" not in value for value in visible_names), font_path
    assert all("0xtype" not in value.lower() for value in visible_names), font_path
    assert any(value == expected_family for value in names(font, 1)), font_path
    assert any(";PKRA;" in value for value in names(font, 3)), font_path

    copyrights = names(font, 0)
    assert any("0xType Project Authors" in value for value in copyrights), font_path
    assert any("Prashanth Kumar Rachamalla" in value for value in copyrights), font_path
    assert "SIL Open Font License 1.1" in names(font, 13), font_path
    assert "https://openfontlicense.org" in names(font, 14), font_path

    if "CFF " in font:
        postscript_names = names(font, 6)
        cff_names = {
            value.decode("ascii") if isinstance(value, bytes) else value
            for value in font["CFF "].cff.fontNames
        }
        assert postscript_names == cff_names, font_path


def main() -> None:
    for style in STYLES:
        standard_ttf = FONTS / f"PKRacha-{style}.ttf"
        standard_otf = FONTS / f"PKRacha-{style}.otf"
        standard_woff2 = FONTS / f"PKRacha-{style}.woff2"
        no_ligatures_ttf = FONTS / "No-Ligatures" / f"PKRacha-{style}-NL.ttf"
        no_ligatures_otf = FONTS / "No-Ligatures" / f"PKRacha-{style}-NL.otf"
        no_ligatures_woff2 = FONTS / "No-Ligatures" / f"PKRacha-{style}-NL.woff2"

        for font_path in (standard_ttf, standard_otf, standard_woff2):
            validate_names(font_path, "PKRacha")
            assert "STAT" in TTFont(font_path), font_path

        for font_path in (no_ligatures_ttf, no_ligatures_otf, no_ligatures_woff2):
            validate_names(font_path, "PKRacha NL")
            assert "STAT" in TTFont(font_path), font_path

        for font_path in (no_ligatures_ttf, no_ligatures_otf, no_ligatures_woff2):
            feature_tags = {
                record.FeatureTag
                for record in TTFont(font_path)["GSUB"].table.FeatureList.FeatureRecord
            }
            assert "calt" not in feature_tags, font_path

        assert shape(standard_ttf, "im") == ["i.left", "m.left"], standard_ttf
        assert shape(standard_ttf, "imi") == ["i.left", "m.both", "i.right"], standard_ttf

    print("PKRacha font validation passed.")


if __name__ == "__main__":
    main()
