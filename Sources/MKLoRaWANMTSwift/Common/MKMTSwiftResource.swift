//
//  MKMTSwiftResource.swift
//  MKLoRaWANMTSwift
//

import Foundation
import UIKit

/// 模块资源访问（对齐 OC `LOADICON(@"MKLoRaWAN-MT", ...)`）
public enum MKMTSwiftResource {

    public static var bundle: Bundle {
        #if SWIFT_PACKAGE
        return Bundle.module
        #else
        return Bundle(for: MKMTSwiftResourceToken.self)
        #endif
    }

    /// 按名称读取模块内图片（不需要带 @2x/@3x 与后缀）
    public static func icon(name: String) -> UIImage? {
        UIImage(named: name, in: bundle, compatibleWith: nil)
    }
}

private final class MKMTSwiftResourceToken {}
