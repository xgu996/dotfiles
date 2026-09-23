// space_apps — 打印「主显示器当前桌面上有窗口的应用」的 bundle id，一行一个。
//
// 为什么需要它: 切回 macOS 原生 Spaces 之后，没有 aerospace/yabai 那种
// `list-windows --workspace N` 可用。原生 Spaces 没有公开接口能枚举
// 任意桌面的窗口 —— 能拿到的只有「当前桌面」这一份。
//
// CGWindowListCopyWindowInfo 配 .optionOnScreenOnly 正好就是这个语义:
// 它只返回当前可见的窗口。这是公开 API，不碰私有符号，也不需要
// 「屏幕录制」权限 —— 那个权限管的是窗口标题和内容，而这里只读
// ownerPID / layer / bounds，都不受限。
//
// 代价写在明处: 没访问过的桌面查不到，图标要等切过去一次才出现。
// 调用方 spaces_refresh.sh 按桌面号缓存结果来弥补。

import AppKit

// ── --main-index: 打印主显示器在排列里的序号（1 起） ──
//
// 给 apply.sh 用来决定工作区药丸挂在 sketchybar 的哪块屏上。
// sketchybar 的 display=<N> 按显示器排列顺序编号，这里用同样的排序规则
// （先按 origin.x，再按 origin.y）算主屏落在第几位。
//
// 为什么不直接写 display=main: sketchybar v2.24.0 的合法取值是
// <数字>|all|active，"main" 不在其中 —— 写了等于给了个无效值，
// 结果是哪块屏都不画，药丸整排消失。踩过一次。
if CommandLine.arguments.contains("--main-index") {
    var count: UInt32 = 0
    CGGetActiveDisplayList(0, nil, &count)
    guard count > 0 else { exit(0) }
    var ids = [CGDirectDisplayID](repeating: 0, count: Int(count))
    CGGetActiveDisplayList(count, &ids, &count)
    let sorted = ids.prefix(Int(count)).sorted { a, b in
        let ba = CGDisplayBounds(a), bb = CGDisplayBounds(b)
        return ba.origin.x != bb.origin.x ? ba.origin.x < bb.origin.x
                                          : ba.origin.y < bb.origin.y
    }
    if let idx = sorted.firstIndex(of: CGMainDisplayID()) {
        print(idx + 1)
    }
    exit(0)
}

let opts: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
guard let list = CGWindowListCopyWindowInfo(opts, kCGNullWindowID) as? [[String: Any]] else {
    exit(0)
}

// ⚠ 只统计主显示器上的窗口。
//
// 系统是「每个显示器独立 Spaces」(spans-displays 未设置，macOS 默认)，这种模式下
// space 索引是跨显示器全局编号的: 主屏 10 个桌面占 1..10，副屏那个是第 11 号。
// 工作区药丸只表示主屏那 10 个。
//
// 不过滤的话有个很隐蔽的错误: .optionOnScreenOnly 返回的是「所有显示器上可见的
// 窗口」，而 spaces_refresh.sh 会把结果写进 current_space 指向的那个桌面号 ——
// 于是副屏上开的应用会被算到主屏某个桌面头上，而且焦点切到副屏时
// current_space 还停在旧值，污染面更大。
//
// CGDisplayBounds 和 kCGWindowBounds 用的是同一套「左上角为原点」的全局坐标，
// 可以直接比；NSScreen.frame 是左下角原点的 Cocoa 坐标，混用会上下颠倒。
let mainBounds = CGDisplayBounds(CGMainDisplayID())

var seen = Set<String>()
for w in list {
    // layer 0 = 普通应用窗口。菜单栏、Dock、SketchyBar 自己都在别的层，
    // 不过滤的话每个桌面都会多出一堆系统项的图标。
    guard let layer = w[kCGWindowLayer as String] as? Int, layer == 0 else { continue }

    guard let bdict = w[kCGWindowBounds as String] as? NSDictionary,
          let rect = CGRect(dictionaryRepresentation: bdict) else { continue }
    // 用窗口中心点判归属，而不是原点 —— 跨屏摆放的窗口按「大头在哪」算。
    guard mainBounds.contains(CGPoint(x: rect.midX, y: rect.midY)) else { continue }

    guard let pid = w[kCGWindowOwnerPID as String] as? pid_t else { continue }
    guard let app = NSRunningApplication(processIdentifier: pid),
          let bid = app.bundleIdentifier, !bid.isEmpty else { continue }
    seen.insert(bid)
}

// 按 bundle id 排序输出。
//
// CGWindowList 给的是前后层叠顺序，会随焦点变化重排 —— 那样每次
// front_app_switched 都会让 spaces_refresh.sh 的签名变化，白白触发重绘，
// 图标还会左右跳。排序后只有「应用增减」才会改变输出。
for bid in seen.sorted() {
    print(bid)
}
