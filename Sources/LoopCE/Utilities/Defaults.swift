//
//  Defaults.swift
//  LoopCE
//
//  A small stand-in for sindresorhus/Defaults, with the same call syntax as upstream Loop:
//  `Defaults[.key]` and `@Default(.key) var value`. Current versions of the package need a newer Swift
//  than Catalina can run, and this keeps the app free of dependencies.
//

import Combine
import SwiftUI

enum Defaults {
    class Keys {
        typealias Key = Defaults.Key
        let name: String

        fileprivate init(name: String) {
            self.name = name
        }

        /// Whether a stored value, for example from a settings file, can be read as this key's type
        func accepts(_: Any) -> Bool {
            false
        }
    }

    final class Key<Value: Codable>: Keys {
        let defaultValue: Value

        init(_ name: String, default defaultValue: Value) {
            self.defaultValue = defaultValue
            super.init(name: name)
        }

        override func accepts(_ object: Any) -> Bool {
            DefaultsStore.shared.decode(object, as: Value.self) != nil
        }
    }

    static subscript<Value: Codable>(key: Key<Value>) -> Value {
        get { DefaultsStore.shared.get(key) }
        set { DefaultsStore.shared.set(key, to: newValue) }
    }

    static func reset<Value: Codable>(_ key: Key<Value>) {
        DefaultsStore.shared.set(key, to: key.defaultValue)
    }
}

/// Only used from the main thread.
final class DefaultsStore: ObservableObject {
    static let shared = DefaultsStore()

    let objectWillChange = ObservableObjectPublisher()
    private let userDefaults = UserDefaults.standard
    private var cache: [String: Any] = [:]

    func get<Value: Codable>(_ key: Defaults.Key<Value>) -> Value {
        if let cached = cache[key.name] as? Value {
            return cached
        }
        let value = decode(userDefaults.object(forKey: key.name), as: Value.self) ?? key.defaultValue
        cache[key.name] = value
        return value
    }

    func set<Value: Codable>(_ key: Defaults.Key<Value>, to value: Value) {
        objectWillChange.send()
        cache[key.name] = value
        userDefaults.set(encode(value), forKey: key.name)
        Notification.Name.settingChanged.post(object: key.name)
    }

    /// The value as it is saved, or nil if it was never changed
    func stored(_ name: String) -> Any? {
        userDefaults.object(forKey: name)
    }

    /// Sets all of these keys at once. Those without a value go back to their default.
    func replace(_ keys: [Defaults.Keys], with values: [String: Any]) {
        objectWillChange.send()
        for key in keys {
            cache[key.name] = nil
            if let value = values[key.name] {
                userDefaults.set(value, forKey: key.name)
            } else {
                userDefaults.removeObject(forKey: key.name)
            }
        }
        for key in keys {
            Notification.Name.settingChanged.post(object: key.name)
        }
    }

    // Simple values are stored natively, so `defaults write` works as documented. The rest is stored as JSON.
    private func encode<Value: Codable>(_ value: Value) -> Any? {
        if let value = value as? Bool { return value }
        if let value = value as? CGFloat { return Double(value) }
        if let value = value as? Double { return value }
        // Wrapped in an array, because older systems refuse a bare number or string as JSON
        return try? JSONEncoder().encode([value])
    }

    func decode<Value: Codable>(_ object: Any?, as _: Value.Type) -> Value? {
        guard let object = object else { return nil }
        if Value.self == Bool.self { return (object as? NSNumber)?.boolValue as? Value }
        if Value.self == CGFloat.self { return (object as? NSNumber).map { CGFloat($0.doubleValue) } as? Value }
        if Value.self == Double.self { return (object as? NSNumber)?.doubleValue as? Value }
        guard let data = object as? Data else { return nil }
        return (try? JSONDecoder().decode([Value].self, from: data))?.first
    }
}

@propertyWrapper
struct Default<Value: Codable>: DynamicProperty {
    @ObservedObject private var store = DefaultsStore.shared
    private let key: Defaults.Key<Value>

    init(_ key: Defaults.Key<Value>) {
        self.key = key
    }

    var wrappedValue: Value {
        get { store.get(key) }
        nonmutating set { store.set(key, to: newValue) }
    }

    var projectedValue: Binding<Value> {
        let key = self.key
        return Binding(
            get: { DefaultsStore.shared.get(key) },
            set: { DefaultsStore.shared.set(key, to: $0) }
        )
    }
}
