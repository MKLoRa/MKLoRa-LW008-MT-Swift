//
//  MKMTSwiftInterface.swift
//  MKLoRaWANMTSwiftSDK
//

import Foundation

/// MT SDK 对外接口（对应 OC `MKMTInterface`）
///
/// - 读接口（对应 OC `MKMTInterface.h/.m`）：`MKMTSwiftInterface+Read.swift`
/// - 配置写入接口（对应 OC `MKMTInterface+MKMTConfig.h/.m`）：`MKMTSwiftInterface+Config.swift`
///
/// 读接口调用方式：
/// `MKMTSwiftInterface.mt_readXxx(sucBlock:failedBlock:)`
///
/// 写接口调用方式：
/// `MKMTSwiftInterface.mt_configXxx(... sucBlock:failedBlock:)`
///
/// 成功回调返回 `[String: Any]`（`msg` / `code` / `result`），其中 `result` 为解析后的数据字典，
/// 具体字段见各方法注释（与 OC 头文件保持一致）。
public enum MKMTSwiftInterface {}
