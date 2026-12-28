//
//  MKMTSwiftTaskAdopterKey.swift
//  MKLoRaWANMTSwiftSDK
//

import Foundation

/// 任务解析字典的 key（对应 OC `mk_mt_totalNumKey` / `mk_mt_totalIndexKey` / `mk_mt_contentKey`）
public enum MKMTSwiftTaskAdopterKey {
    /// 分帧数据总条数
    public static let totalNum = "mk_mt_totalNumKey"
    /// 分帧数据当前序号
    public static let totalIndex = "mk_mt_totalIndexKey"
    /// 分帧数据内容
    public static let content = "mk_mt_contentKey"
}
