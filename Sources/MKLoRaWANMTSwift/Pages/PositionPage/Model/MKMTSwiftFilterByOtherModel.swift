//
//  MKMTSwiftFilterByOtherModel.swift
//  MKLoRaWANMTSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Other 过滤条件（对应 OC `MKMTFilterRawAdvDataModel`）
public class MKMTSwiftFilterRawAdvDataModel: NSObject, MKMTSwiftBLEFilterRawDataProtocol {

    /// 过滤的数据类型，1 字节的 16 进制字符串
    public var dataType: String = ""

    /// 过滤数据的起始位置
    public var minIndex: Int = 0

    /// 过滤数据的结束位置
    public var maxIndex: Int = 0

    /// 过滤的内容
    public var rawData: String = ""
}

/// Other Type Filter 页数据模型（对应 OC `MKMTFilterByOtherModel`）
public class MKMTSwiftFilterByOtherModel: NSObject, MKLoRaSwiftFilterByOtherPageProtocol {

    public var pageTitle: String = ""

    public var isOn: Bool = false

    /// 0:A  1:A & B  2:A | B  3:A & B & C  4:(A & B) | C  5:A | B | C
    public var relationship: Int = 0

    /// 当前过滤条件列表（对应设备返回的 conditionList，key: type/start/end/data）
    public var rawDataList: [[String: Any]] = []

    private let readQueue = DispatchQueue(label: "filterOtherQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFilterStatus() {
                self.operationFailedBlockWithMsg("Read Filter Status Error", block: failedBlock)
                return
            }
            if !self.readRelationship() {
                self.operationFailedBlockWithMsg("Read Relationship Error", block: failedBlock)
                return
            }
            if !self.readConditions() {
                self.operationFailedBlockWithMsg("Read Conditions Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configWithRawDataList(_ list: [MKLoRaSwiftFilterRawAdvDataModel],
                                      relationship: MKLoRaSwiftFilterByOtherType,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (NSError) -> Void) {
        var tempList: [MKMTSwiftFilterRawAdvDataModel] = []
        for model in list {
            let tempModel = MKMTSwiftFilterRawAdvDataModel()
            tempModel.dataType = model.dataType
            tempModel.minIndex = model.minIndex
            tempModel.maxIndex = model.maxIndex
            tempModel.rawData = model.rawData
            tempList.append(tempModel)
        }
        configData(rawDataList: tempList,
                   relationship: MKMTSwiftFilterByOther(rawValue: relationship.rawValue) ?? .a,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    public func configData(rawDataList: [MKMTSwiftFilterRawAdvDataModel],
                           relationship: MKMTSwiftFilterByOther,
                           sucBlock: @escaping () -> Void,
                           failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configConditions(rawDataList) {
                self.operationFailedBlockWithMsg("Config Conditions Error", block: failedBlock)
                return
            }
            if !self.configFilterStatus() {
                self.operationFailedBlockWithMsg("Config Filter Status Error", block: failedBlock)
                return
            }
            if !self.configRelationship(relationship) {
                self.operationFailedBlockWithMsg("Config Relationship Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - private method

    private func readFilterStatus() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readFilterByOtherStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.isOn = MKMTSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFilterStatus() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configFilterByOtherStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readRelationship() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readFilterByOtherRelationship(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.relationship = MKMTSwiftValue.int(result?["relationship"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configRelationship(_ relationship: MKMTSwiftFilterByOther) -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configFilterByOtherRelationship(relationship, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readConditions() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readFilterByOtherConditions(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.rawDataList = result?["conditionList"] as? [[String: Any]] ?? []
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configConditions(_ list: [MKMTSwiftFilterRawAdvDataModel]) -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configFilterByOtherConditions(list, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlockWithMsg(_ msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "filterOtherParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
