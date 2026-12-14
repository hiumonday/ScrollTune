import AppKit
import Testing
@testable import ScrollCore

private func wheel(_ unit: CGScrollEventUnit = .line, y: Int32 = 6, x: Int32 = -2) throws -> CGEvent {
    try #require(CGEvent(scrollWheelEvent2Source: nil, units: unit, wheelCount: 2,
                         wheel1: y, wheel2: x, wheel3: 0))
}

private func values(_ event: CGEvent) -> [Int64] {
    let fields: [CGEventField] = [
        .scrollWheelEventDeltaAxis1, .scrollWheelEventFixedPtDeltaAxis1, .scrollWheelEventPointDeltaAxis1,
        .scrollWheelEventDeltaAxis2, .scrollWheelEventFixedPtDeltaAxis2, .scrollWheelEventPointDeltaAxis2
    ]
    return fields.map { event.getIntegerValueField($0) }
}

@Test(arguments: [ScrollConfig(), ScrollConfig(vertical: false, horizontal: true),
                  ScrollConfig(horizontal: true), ScrollConfig(vertical: false)])
func axisSelection(config: ScrollConfig) throws {
    let event = try wheel()
    event.flags = [.maskShift, .maskCommand]
    let before = values(event)
    let flags = event.flags
    let timestamp = event.timestamp
    ScrollEngine.apply(config, to: event)
    let expected = before.enumerated().map { i, value in
        (i < 3 ? config.vertical : config.horizontal) ? -value : value
    }
    #expect(values(event) == expected)
    #expect(event.flags == flags)
    #expect(event.timestamp == timestamp)
    ScrollEngine.apply(config, to: event)
    #expect(values(event) == before)
}

@Test func fractionalDeltas() throws {
    let event = try wheel(y: 0, x: 0)
    event.setDoubleValueField(.scrollWheelEventFixedPtDeltaAxis1, value: -0.375)
    event.setIntegerValueField(.scrollWheelEventPointDeltaAxis1, value: -4)
    ScrollEngine.apply(ScrollConfig(), to: event)
    #expect(event.getDoubleValueField(.scrollWheelEventFixedPtDeltaAxis1) == 0.375)
    #expect(event.getIntegerValueField(.scrollWheelEventPointDeltaAxis1) == 4)
    #expect(event.getIntegerValueField(.scrollWheelEventDeltaAxis1) == 0)
}

@Test func appKitDirection() throws {
    let event = try wheel(y: -12)
    ScrollEngine.apply(ScrollConfig(), to: event)
    let result = try #require(NSEvent(cgEvent: event))
    #expect(result.scrollingDeltaY == 12)
    #expect(result.scrollingDeltaX == -2)
}

@Test func gesturesAndPixelsPassThrough() throws {
    let gesture = try wheel()
    gesture.setIntegerValueField(.scrollWheelEventScrollPhase, value: 2)
    let momentum = try wheel()
    momentum.setIntegerValueField(.scrollWheelEventMomentumPhase, value: 1)
    for event in [try wheel(.pixel), gesture, momentum] {
        let before = values(event)
        ScrollEngine.apply(ScrollConfig(horizontal: true), to: event)
        #expect(values(event) == before)
    }
}

@Test func noChangeForOtherEvents() throws {
    let event = try wheel()
    event.type = .mouseMoved
    let before = values(event)
    ScrollEngine.apply(ScrollConfig(horizontal: true), to: event)
    #expect(values(event) == before)
}
