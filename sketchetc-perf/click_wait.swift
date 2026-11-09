// Blocks until the next left-click, so closing a popup does not wait on a poll.
//
// Prints: mouseX mouseYFromTop leftClickCount
//
//   click_wait                      one shot, print and exit 0
//   click_wait <baseline> <ms>      wait for clicks > baseline, up to <ms>.
//                                   exit 0 = a click landed, exit 1 = timed out.
//
// CoreGraphics only, deliberately. mouse_info imports AppKit for NSEvent and
// NSScreen and measured ~85ms per run, nearly all of it framework load — which
// is why click_watch could only afford to look once a second, and why a popup
// took up to a second to notice you had clicked away from it. CGEvent already
// reports the cursor in top-left origin coordinates, so neither AppKit nor a
// screen-height conversion is needed here.
//
// Reading the counters and the location needs no Accessibility permission; an
// event tap would, which is the reason this polls rather than subscribes.
import CoreGraphics
import Foundation

func clicks() -> Int {
    Int(CGEventSource.counterForEventType(.combinedSessionState, eventType: .leftMouseDown))
}

func report(_ n: Int) {
    let p = CGEvent(source: nil)?.location ?? .zero
    print("\(Int(p.x)) \(Int(p.y)) \(n)")
}

let args = CommandLine.arguments
guard args.count >= 3, let base = Int(args[1]), let budgetMs = Int(args[2]) else {
    report(clicks())
    exit(0)
}

// 25ms is under the threshold where a dismissal reads as "immediate" and still
// leaves the process asleep for essentially the whole interval.
//
// The deadline is absolute rather than a count of sleeps: counting undershot the
// budget by ~20% because each iteration also pays for the counter read, and the
// caller is a 1s timer that must not be overrun.
let stepUs: UInt32 = 25_000
let deadline = Date().addingTimeInterval(Double(budgetMs) / 1000.0)
while Date() < deadline {
    let n = clicks()
    if n > base {
        report(n)
        exit(0)
    }
    usleep(stepUs)
}
report(clicks())
exit(1)
