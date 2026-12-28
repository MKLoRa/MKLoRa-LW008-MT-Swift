//
//  MKMTSwiftValue.swift
//  MKLoRaWANMTSwift
//

import Foundation

/// SDK 返回字典取值兼容工具。
///
/// OC 里大量使用 `[obj integerValue]` / `[obj boolValue]`，这些字段可能来自
/// `NSNumber`，也可能是 `NSString`，Swift 里不能直接 `as? Int`，
/// 统一由该工具转换，保持与 OC 相同的取值结果。
public enum MKMTSwiftValue {

    /// 兼容 String / NSNumber / Bool 的 Int 取值，异常时返回 0
    public static func int(_ value: Any?) -> Int {
        if let number = value as? NSNumber {
            return number.intValue
        }
        if let string = value as? String {
            return Int(string) ?? 0
        }
        return 0
    }

    /// 兼容 String / NSNumber 的 String 取值，异常时返回空串
    public static func string(_ value: Any?) -> String {
        if let string = value as? String {
            return string
        }
        if let number = value as? NSNumber {
            return number.stringValue
        }
        return ""
    }

    /// 兼容 String / NSNumber 的 Bool 取值，异常时返回 false
    public static func bool(_ value: Any?) -> Bool {
        if let number = value as? NSNumber {
            return number.boolValue
        }
        if let string = value as? String {
            return (string as NSString).boolValue
        }
        return false
    }
}
