// space_apps — 打印「当前桌面上有窗口的应用」的 bundle id，一行一个。
//
// 为什么需要它: 切回 macOS 原生 Spaces 之后，没有 aerospace/yabai 那种
// `list-windows --workspace N` 可用。原生 Spaces 没有公开接口能枚举
// 任意桌面的窗口 —— 能拿到的只有「当前桌面」这一份。
//
// CGWindowListCopyWindowInfo 配 .optionOnScreenOnly 正好就是这个语义:
// 它只返回当前桌面上可见的窗口。这是公开 API，不碰私有符号，也不需要
// 「屏幕录制」权限 —— 那个权限管的是窗口标题和内容，而这里只读
// ownerPID 和 layer，两者都不受限。
//
// 代价写在明处: 没访问过的桌面查不到，图标要等切过去一次才出现。
// 调用方 spaces_refresh.sh 按桌面号缓存结果来弥补。

import AppKit

let opts: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
guard let list = CGWindowListCopyWindowInfo(opts, kCGNullWindowID) as? [[String: Any]] else {
    exit(0)
}

var seen = Set<String>()
for w in list {
    // layer 0 = 普通应用窗口。菜单栏、Dock、SketchyBar 自己都在别的层，
    // 不过滤的话每个桌面都会多出一堆系统项的图标。
    guard let layer = w[kCGWindowLayer as String] as? Int, layer == 0 else { continue }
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
