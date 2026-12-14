import AppKit

// Isolate the transformation only. Both sides get the same dispatch and CGEvents.
@inline(never) func scrollTune(_ event: CGEvent, _ config: ScrollConfig) {
    ScrollEngine.apply(config, to: event)
}

enum Mode: String, CaseIterable {
    case tune, uswDefault, uswInversionOnly

    func configure() -> (CGEvent) -> Void {
        let config = ScrollConfig()
        switch self {
        case .tune: return { scrollTune($0, config) }
        case .uswDefault, .uswInversionOnly:
            Options.shared.disableScrollAccel = self == .uswDefault
            return { upstream($0) }
        }
    }
}

func make(_ y: Int32, _ unit: CGScrollEventUnit = .line) -> CGEvent {
    CGEvent(scrollWheelEvent2Source: nil, units: unit, wheelCount: 1,
            wheel1: y, wheel2: 0, wheel3: 0)!
}

func delta(_ event: CGEvent) -> [Int64] {
    [event.getIntegerValueField(.scrollWheelEventDeltaAxis1),
     event.getIntegerValueField(.scrollWheelEventFixedPtDeltaAxis1),
     event.getIntegerValueField(.scrollWheelEventPointDeltaAxis1)]
}

let inputs = (-12...12).filter { $0 != 0 }.map { Int32($0) }
precondition(Options.shared.invertVerticalScroll && !Options.shared.invertHorizontalScroll
             && Options.shared.disableScrollAccel && Options.shared.scrollLines == 3
             && !Options.shared.alternateDetectionMethod)
print("mode,input,appkitY,lineOut,fixedOut16_16,pointsOut,pointsIn,halfLineIn,halfLineAppKitOut,pixelIn,pixelOut")
for mode in Mode.allCases {
    let transform = mode.configure()
    var restored = 0, preserved = 0, pixels = 0, fractional = 0
    for y in inputs {
        let event = make(y)
        let before = delta(event)
        transform(event)
        let after = delta(event)
        let observed = NSEvent(cgEvent: event)!.scrollingDeltaY
        if observed == -CGFloat(y) { preserved += 1 }
        let lineResult = "\(mode.rawValue),\(y),\(observed),\(after[0]),\(after[1]),\(after[2]),\(before[2])"
        transform(event)
        if delta(event) == before { restored += 1 }

        let pixel = make(y, .pixel)
        let original = delta(pixel)
        transform(pixel)
        if delta(pixel) == original { pixels += 1 }

        // Stress case: give the fixed-point field a half-line component.
        let mixed = make(y)
        let fraction = Double(y) - (y > 0 ? 0.5 : -0.5)
        mixed.setDoubleValueField(.scrollWheelEventFixedPtDeltaAxis1, value: fraction)
        mixed.setIntegerValueField(.scrollWheelEventPointDeltaAxis1, value: Int64(fraction * 10))
        let input = NSEvent(cgEvent: mixed)!.scrollingDeltaY
        precondition(input == fraction)
        transform(mixed)
        let output = NSEvent(cgEvent: mixed)!.scrollingDeltaY
        if output == -input { fractional += 1 }
        print("\(lineResult),\(input),\(output),\(original[2]),\(delta(pixel)[2])")
    }
    print("checks \(mode.rawValue): exactLine=\(preserved) roundTripAllFields=\(restored) pixelUnchanged=\(pixels) fractional=\(fractional) / \(inputs.count)")
}

// Rotate the six possible execution orders equally. Each timed block starts
// with fresh events. Exclude creation, settings changes and validation.
let modes = Mode.allCases
let orders = [[0,1,2],[1,2,0],[2,0,1],[2,1,0],[1,0,2],[0,2,1]]
let batch = 2400
let rounds = 90
@inline(never) func timed(_ events: [CGEvent], _ transform: (CGEvent)->Void) -> Double {
    let start = DispatchTime.now().uptimeNanoseconds
    for event in events { transform(event) }
    return Double(DispatchTime.now().uptimeNanoseconds - start) / Double(events.count)
}
for (kind,unit) in [("line",CGScrollEventUnit.line),("pixel",.pixel)] {
    var samples = Array(repeating: [Double](), count: modes.count)
    for r in 0..<(rounds+6) {
        for i in orders[r % orders.count] {
            autoreleasepool {
                let events = (0..<batch).map { make(inputs[$0 % inputs.count],unit) }
                let ns = timed(events, modes[i].configure())
                if r>=6 { samples[i].append(ns) }
            }
        }
    }
    for (i,mode) in modes.enumerated() {
        let sorted = samples[i].sorted()
        let median = (sorted[rounds/2-1]+sorted[rounds/2])/2
        print("ns/event \(kind) \(mode.rawValue) median=\(median) p95Batch=\(sorted[Int(ceil(0.95*Double(rounds)))-1])")
        print("batches", samples[i].map {String(format:"%.3f",$0)}.joined(separator:","))
    }
}
