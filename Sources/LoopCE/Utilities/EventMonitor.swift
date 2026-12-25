//
//  EventMonitor.swift
//  Loop
//
//  Created by Kai Azim on 2023-09-07.
//  Changed for LoopCE: event taps are created on start and torn down on stop (upstream leaks one per use),
//  and a tap that macOS disabled for being slow is switched on again.
//

import Cocoa

protocol EventMonitor {
    var isEnabled: Bool { get }
    func start()
    func stop()
}

class NSEventMonitor: EventMonitor {
    private var localEventMonitor: Any?
    private var globalEventMonitor: Any?

    private let scope: Scope
    private let eventTypeMask: NSEvent.EventTypeMask
    private let eventHandler: (NSEvent) -> (NSEvent?)

    var isEnabled: Bool {
        localEventMonitor != nil || globalEventMonitor != nil
    }

    enum Scope {
        case local
        case global
        case all
    }

    init(scope: Scope, eventMask: NSEvent.EventTypeMask, handler: @escaping (NSEvent) -> (NSEvent?)) {
        self.eventTypeMask = eventMask
        self.eventHandler = handler
        self.scope = scope
    }

    deinit {
        stop()
    }

    func start() {
        guard !isEnabled else { return }
        let handler = eventHandler

        if scope == .local || scope == .all {
            localEventMonitor = NSEvent.addLocalMonitorForEvents(matching: eventTypeMask, handler: handler)
        }

        if scope == .global || scope == .all {
            globalEventMonitor = NSEvent.addGlobalMonitorForEvents(matching: eventTypeMask) { event in
                _ = handler(event)
            }
        }
    }

    func stop() {
        if let monitor = localEventMonitor {
            NSEvent.removeMonitor(monitor)
        }
        if let monitor = globalEventMonitor {
            NSEvent.removeMonitor(monitor)
        }
        localEventMonitor = nil
        globalEventMonitor = nil
    }
}

class CGEventMonitor: EventMonitor {
    private let eventMask: NSEvent.EventTypeMask
    private let eventCallback: (CGEvent) -> Unmanaged<CGEvent>?

    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?

    var isEnabled: Bool {
        eventTap != nil
    }

    init(eventMask: NSEvent.EventTypeMask, callback: @escaping (CGEvent) -> Unmanaged<CGEvent>?) {
        self.eventMask = eventMask
        self.eventCallback = callback
    }

    deinit {
        if let eventTap = eventTap {
            CGEventMonitor.tearDown(eventTap, runLoopSource)
        }
    }

    func start() {
        guard eventTap == nil else { return }

        // The tap holds an unretained pointer to self. stop() keeps self alive until the tap is gone.
        let newTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(eventMask.rawValue),
            callback: { _, type, event, refcon in
                guard let refcon = refcon else { return Unmanaged.passUnretained(event) }
                let monitor = Unmanaged<CGEventMonitor>.fromOpaque(refcon).takeUnretainedValue()
                return monitor.handleEvent(type: type, event: event)
            },
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        )

        guard let tap = newTap else {
            print("ERROR: Failed to create event tap (event mask: \(eventMask))")
            return
        }

        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)

        eventTap = tap
        runLoopSource = source
    }

    func stop() {
        guard let tap = eventTap else { return }
        let source = runLoopSource
        eventTap = nil
        runLoopSource = nil
        CGEvent.tapEnable(tap: tap, enable: false)

        // stop() is often called from inside the tap's own callback, so wait until that has returned.
        DispatchQueue.main.async {
            withExtendedLifetime(self) {
                CGEventMonitor.tearDown(tap, source)
            }
        }
    }

    private static func tearDown(_ tap: CFMachPort, _ source: CFRunLoopSource?) {
        if let source = source {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
        }
        CFMachPortInvalidate(tap)
    }

    private func handleEvent(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap = eventTap {
                CGEvent.tapEnable(tap: tap, enable: true)
            }
            return Unmanaged.passUnretained(event)
        }
        return eventCallback(event)
    }
}
