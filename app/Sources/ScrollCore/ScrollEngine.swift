import CoreGraphics

public struct ScrollConfig: Sendable, Equatable {
    public var vertical: Bool
    public var horizontal: Bool

    public init(vertical: Bool = true, horizontal: Bool = false) {
        self.vertical = vertical
        self.horizontal = horizontal
    }

    public var enabled: Bool { vertical || horizontal }
}

public enum ScrollEngine {
    public static func apply(_ config: ScrollConfig, to event: CGEvent) {
        // Prefer a missed mouse event over reversing a gesture. Some drivers
        // emit pixel scrolling even when a physical wheel is in use.
        guard config.enabled, event.type == .scrollWheel,
              event.getIntegerValueField(.scrollWheelEventIsContinuous) == 0,
              event.getIntegerValueField(.scrollWheelEventScrollPhase) == 0,
              event.getIntegerValueField(.scrollWheelEventMomentumPhase) == 0
        else { return }

        if config.vertical {
            invert(event, .scrollWheelEventDeltaAxis1, .scrollWheelEventFixedPtDeltaAxis1,
                   .scrollWheelEventPointDeltaAxis1)
        }
        if config.horizontal {
            invert(event, .scrollWheelEventDeltaAxis2, .scrollWheelEventFixedPtDeltaAxis2,
                   .scrollWheelEventPointDeltaAxis2)
        }
    }

    private static func invert(
        _ event: CGEvent, _ lines: CGEventField, _ fixed: CGEventField, _ points: CGEventField
    ) {
        // Writing the line delta can recalculate both other fields. Snapshot
        // them first, including the fractional bits of the 16.16 fixed value.
        let l = event.getIntegerValueField(lines)
        let f = event.getIntegerValueField(fixed)
        let p = event.getIntegerValueField(points)
        guard l != 0 || f != 0 || p != 0 else { return }
        event.setIntegerValueField(lines, value: 0 &- l)
        event.setIntegerValueField(fixed, value: 0 &- f)
        event.setIntegerValueField(points, value: 0 &- p)
    }
}
