#!/usr/bin/env bash
# 把点击延迟的优化补丁重新打进 sketchetc 的 checkout。
#
# 为什么需要这个: 和 ../sketchetc-rift/apply.sh 同样的理由 —— sketchetc 的配置是
# 一个 git checkout, 软链到 ~/.config/sketchybar。它升级时跑 `git pull --ff-only`,
# 本地改动会被 `git stash` 掉。升级完跑一下这个脚本即可。
#
#   ~/dotfiles/sketchetc-perf/apply.sh
#
# 补丁做了什么 (每一项都是实测出来的, 不是猜的):
#   user_config.sh  uc_migrate 加版本印章, 只在每个 release 跑一次。它原本被
#                   colors.sh -> 每个插件 -> 每个事件调用, 约 25 次 fork,
#                   每次 hover/点击/定时 tick 白付 ~100ms。
#   colors.sh       env cache 的文件名不再用 `printf|cksum|cut` 三次 fork 算,
#                   staleness 检查不再为路径开子 shell。
#   hover.sh        toggle_popup 里的 mouse_info (AppKit, ~85ms) 挪到后台。
#                   它跑在 popup 画完之后, 本来就没有任何画面收益。
#   click_wait      新增的 CoreGraphics-only helper: 阻塞到下一次点击才返回。
#                   原来 click_watch 每秒只看一眼, 所以"点别处关掉 popup"最慢要
#                   等满 1 秒。现在这个 tick 剩下的时间都睡在 click_wait 里,
#                   点击一落地就醒 —— 关闭延迟 1000ms -> ~90ms, 而且阻塞期间
#                   user/sys 都是 0.00s, 比原来每秒跑一次 mouse_info 还省。
#   click_watch.sh  改用 click_wait; 判定逻辑收敛成一个 judge();
#                   基线还没落地时先兜住, popup 不会卡住关不掉。
#   popup_row.sh    多了"光标是否压在某一行上"的标记。关闭快到 90ms 之后,
#                   点 keep_open 的行 (全屏守卫开关、journal 手风琴) 会在指针
#                   底下被闪掉 —— 有行在指针下时, 这一次点击算那一行的。
#   popup_lib.sh    popup 的行改成回收复用, 不再每次开都拆了重建。实测: 一次
#                   `--set` 不管带多少行多少属性都是 ~10ms, `--add` 十个新行
#                   ~12ms, 但一次 `--remove` 要 ~117ms —— 而且正则一个都没匹配
#                   上时同样是 117ms。所以 pop_begin 改成把本 popup 的行全部
#                   drawing=off, 每个 builder 调用按位置认领一个槽位, 多出来的
#                   槽位留着下次用。槽位按序号而不是按内容命名: sketchybar 只在
#                   创建时决定 popup 子项的位置, 事后没有任何搬动手段
#                   (--reorder/--move 只作用于 bar 上的 item), 名字跟着内容变的
#                   话行数一变顺序就乱。
#                   槽位复用意味着上一次它可能是标题、可能是缩略图、可能被指针
#                   留了个高亮边框, 所以 _pop_slot 是把每个 builder 会碰的属性
#                   全部写回默认值, 而不是做差分。其中 background.drawing=off
#                   必须排在颜色后面 —— 设 background.color 会把背景重新打开。
#                   rows + `popup.drawing=on` 也合成了一条消息 (pop_open)。
#                   点开到出内容: ports 199ms -> 47ms, cpu 284 -> 102,
#                   network 236 -> 53, ram 333 -> 119。剩下的都是取数据的时间
#                   (ps / SwitchAudioSource), 不再是 sketchybar。
#   journal/front_app/volume/switches/github/bluetooth/update_check
#                   同样去掉 --remove; 后四个原本还是"每行一次 sketchybar 调用",
#                   一并收进 popup_lib。bluetooth 的行宽顺手修了: 原本写的是
#                   `background.corner_radius=6 $POP_W_WIDE`, 漏了 `width=`。
#
# 补丁还修了几个跟性能无关、但一起碰到的问题:
#   app_font_glyphs.sh (新增)
#                   问字体到底有哪些字形。icon_map_fn.sh 映射了一千多个应用名,
#                   而装着的 sketchybar-app-font 只有 242 个字形; 对不上的时候
#                   字体里连拉丁字母都没有, 所以不是退化成文字而是画出一片空白。
#                   Ghostty / Microsoft Outlook / Cisco AnyConnect 就是这样没图标的。
#   front_app.sh    字体里有就用字形, 没有 (或映射到 :default:) 就用
#                   `image=app.<bundle id>` 拿 macOS 真实应用图标 —— 弹窗和顶栏
#                   胶囊都是。之前 MuMu模拟器/喜马拉雅/Nutstore/AlDente 全是同一个
#                   无名方块, Skim 画的是 Preview 的图标。
#                   对齐是量出来的: 应用图标被钉死在行的左边缘, icon.padding_left /
#                   icon.background.x_offset / icon.background.padding_left 三个
#                   都推不动它, 所以是把字形移过去对齐, 再用行的 padding_left 把
#                   左留白补回来。标签列 = icon.width + icon.padding_right,
#                   跟 padding_left 无关, 两种行声明同样的 icon.width 就对齐了。
#   github.sh       gh 没登录时每个查询都返回空, 部件把这读成"没数据"于是把自己
#                   隐藏了 —— 所以在菜单里打开它看起来毫无反应。现在分得清
#                   "没装 / 没登录 / 没 PR", 没登录时显示 login 并在弹窗里说清楚。
#   hover.sh        `read ... < "$FILE" 2>/dev/null` 的重定向顺序反了: 重定向从左
#                   往右生效, 输入那个先失败, 报错时 stderr 还没被丢掉。没有 popup
#                   打开时每次点击都会往 stderr 写一行。network.sh 里同一个写法一样。
#   front_app.sh    System Events 的 AppleScript (~450ms) 换成 lsappinfo (~65ms),
#                   顺带拿到 bundle ID 和本地化名字 (原来 Ghostty 被报成
#                   "ghostty", MuMu模拟器 被报成 "MuMuPlayer");
#                   17 次 --add (每次 ~64ms IPC) 合并成 1 次。
#   network.sh      nettop 单次采样要 ~5.0s, 从点击路径挪到后台, popup 读快照。
#   ram/cpu/ports/journal/volume  逐行 --add 合并成一次调用。
#   volume.sh       `output volume of (get volume settings)` (~222ms) 改成异步,
#                   两个 SwitchAudioSource 调用并行。
#   ai_agents.sh    四个互不依赖的 helper (两次 token 扫描 + rules + ps) 并行,
#                   等最慢的那个而不是等它们的和。
#   pomodoro.sh     开计时器时的 mouse_info + `gh search prs` 网络请求挪到后台。
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP="${SKETCHETC_APP:-$HOME/.local/share/sketchetc/app}"

[ -d "$APP/config" ] || { echo "找不到 sketchetc checkout: $APP" >&2; exit 1; }

# 新增的文件不是对上游文件的改动, git diff 抓不到, 所以走安装而不是打补丁。
# build.sh 会编译 bin/ 下任何比二进制新的 .swift, 二进制本身是 gitignore 的。
install -m 644 "$SRC/click_wait.swift" "$APP/config/plugins/bin/click_wait.swift"
install -m 644 "$SRC/app_font_glyphs.sh" "$APP/config/plugins/app_font_glyphs.sh"
CONFIG_DIR="$APP/config" "$APP/config/plugins/build.sh"

# 先问"是不是已经打过了" —— 否则 --3way 会为一堆已修改的文件刷出
# "does not match index", 看着像出事了, 其实只是重复运行。
if git -C "$APP" apply --reverse --check "$SRC/perf.patch" 2>/dev/null; then
  echo "补丁已经在了, 跳过"
# --3way: 上游改了别的行也能合上去, 真冲突了会明确报出来而不是悄悄丢掉。
elif git -C "$APP" apply --3way --whitespace=nowarn "$SRC/perf.patch"; then
  # --3way 会把结果同时写进 index。sketchetc 的升级流程把这里当成"普通的本地
  # 改动"来 stash, 留在暂存区只会让 `git diff` 看起来是干净的 —— 撤出来。
  git -C "$APP" diff --cached --name-only \
    | xargs -r git -C "$APP" restore --staged -- 2>/dev/null || true
  echo "补丁已打上"
else
  echo "补丁没打上 —— 上游可能改动了同样的位置。" >&2
  echo "手动看: git -C $APP status" >&2
  exit 1
fi

if command -v sketchybar >/dev/null; then
  sketchybar --reload
  echo "sketchybar 已重载"
fi

echo "提醒: 升级后还要跑 ~/dotfiles/sketchetc-rift/apply.sh (工作区部件跟随 rift)。"
