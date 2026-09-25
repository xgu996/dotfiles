// main_display — 打印主显示器在「显示器排列」里的序号（1 起）。
//
// 给 apply.sh 用来决定工作区药丸挂在 sketchybar 的哪块屏上。
// sketchybar 的 display=<N> 按显示器排列顺序编号，这里用同样的排序规则
// （先按 origin.x，再按 origin.y）算主屏落在第几位。
//
// ⚠ 为什么不直接写 display=main: sketchybar v2.24.0 的合法取值是
//   <数字>|all|active，"main" 不在其中 —— 写了等于给了个无效值，
//   结果是哪块屏都不画，药丸整排消失。踩过一次。
//
// ⚠ 算不出来就什么都不打印（而不是打印 0 或猜一个）。apply.sh 拿到空值就
//   完全不写 SPACE_DISPLAY，药丸退化成「两块屏都画」—— 宁可副屏多一排没用的，
//   也不要再来一次整排消失。
//
// ═══ 沿革 ═══
// 这个文件原名 space_apps.swift，除了上面这件事，还负责用
// CGWindowListCopyWindowInfo(.optionOnScreenOnly) 查「当前桌面有哪些应用」。
// 那半边在 2026-09-25 整个删掉了：那个 API 只看得见当前桌面，所以没访问过的
// 桌面图标是空的，要切过去一次才出现。改用 sketchybar 内置的
// space_windows_change 事件之后就不需要了 —— 它内部走 SkyLight，
// 能枚举所有桌面。详见 plugins/spaces_refresh.sh 顶部。
//
// 剩下的只有主屏序号这一件事，名字也就跟着改了。

import AppKit

var count: UInt32 = 0
CGGetActiveDisplayList(0, nil, &count)
guard count > 0 else { exit(0) }

var ids = [CGDirectDisplayID](repeating: 0, count: Int(count))
CGGetActiveDisplayList(count, &ids, &count)

// CGDisplayBounds 用的是「左上角为原点」的全局坐标；NSScreen.frame 是
// 左下角原点的 Cocoa 坐标，混用会上下颠倒。
let sorted = ids.prefix(Int(count)).sorted { a, b in
    let ba = CGDisplayBounds(a), bb = CGDisplayBounds(b)
    return ba.origin.x != bb.origin.x ? ba.origin.x < bb.origin.x
                                      : ba.origin.y < bb.origin.y
}

if let idx = sorted.firstIndex(of: CGMainDisplayID()) {
    print(idx + 1)
}
