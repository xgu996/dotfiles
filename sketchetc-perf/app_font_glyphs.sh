#!/bin/bash
# Which glyphs does the installed sketchybar-app-font actually have?
#
# icon_map_fn.sh maps well over a thousand application names to glyph names like
# ":ghostty:", but the font shipped alongside it carries 242 glyphs. The two
# drift apart on every release, and the failure is silent in the worst way: the
# app font has no Latin letters, so a name the font never heard of does not fall
# back to readable text, it renders as nothing at all. That is why Ghostty,
# Microsoft Outlook and Cisco AnyConnect were blank rows while iTerm2 and Chrome
# were fine — the map knew them, the font did not.
#
# So ask the font. This writes one line of concatenated glyph names, which is a
# `case` match at the call site rather than a grep per row.
#
#   . app_font_glyphs.sh   →  $APP_GLYPHS = ":default::finder::iterm:..."
#
# Regenerating needs python3 with fontTools, which ships with the font tooling
# this config already depends on. If it is not there the cache stays empty and
# callers keep their old behaviour (glyph first, no fallback) rather than
# breaking.
FONT="${APP_FONT_TTF:-$HOME/Library/Fonts/sketchybar-app-font.ttf}"
GLYPH_CACHE="${CONFIG_DIR:-$HOME/.config/sketchybar}/.cache/app_font_glyphs"

_app_glyphs_build() {
  mkdir -p "$(dirname "$GLYPH_CACHE")" 2>/dev/null
  python3 - "$FONT" > "$GLYPH_CACHE.tmp" 2>/dev/null <<'PY' && mv "$GLYPH_CACHE.tmp" "$GLYPH_CACHE" 2>/dev/null
import sys
from fontTools.ttLib import TTFont
# lazy: the glyph order is in the header, so this never parses the outlines
print("".join(g for g in TTFont(sys.argv[1], lazy=True).getGlyphOrder()
               if g.startswith(":") and g.endswith(":")))
PY
  rm -f "$GLYPH_CACHE.tmp" 2>/dev/null
}

# Rebuild when the font is newer than the cache — that is exactly when the
# available glyphs can have changed, and it costs one stat.
if [ -r "$FONT" ] && { [ ! -s "$GLYPH_CACHE" ] || [ "$FONT" -nt "$GLYPH_CACHE" ]; }; then
  _app_glyphs_build
fi
read -r APP_GLYPHS < "$GLYPH_CACHE" 2>/dev/null || APP_GLYPHS=""
