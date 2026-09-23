#!/bin/bash
source "$CONFIG_DIR/colors.sh"
if [ "$SENDER" = "mouse.clicked" ]; then
  # ⚠ 上游是 KEY=$((17 + N))，只在 N=1..4 成立 —— macOS 数字键的 key code
  # 不连续（22 是 6 不是 5）。下面这张表照 com.apple.symbolichotkeys
  # 118..127 的 parameters 实测值抄的，改之前先 plutil 看一眼那个 plist。
  case "${NAME#space.}" in
     1) KEY=18 ;;  2) KEY=19 ;;  3) KEY=20 ;;  4) KEY=21 ;;  5) KEY=23 ;;
     6) KEY=22 ;;  7) KEY=26 ;;  8) KEY=28 ;;  9) KEY=25 ;; 10) KEY=17 ;;
     *) exit 0 ;;
  esac
  osascript -e "tell application \"System Events\" to key code $KEY using control down"
  exit 0
fi

sketchybar "${ANIM_FAST[@]}" --set "$NAME" icon.highlight="$SELECTED" \
  background.color=$([ "$SELECTED" = "true" ] && echo $ITEM_BG_COLOR || echo $TRANSPARENT)
