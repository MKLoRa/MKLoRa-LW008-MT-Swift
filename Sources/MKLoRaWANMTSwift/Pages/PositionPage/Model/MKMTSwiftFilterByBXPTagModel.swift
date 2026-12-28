//
//  MKMTSwiftFilterByBXPTagModel.swift
//  MKLoRaWANMTSwift
//

import UIKit

import MKBaseSwiftModule
import MKSwiftBleModule
import MKLoRaSwiftCommonModule

/// BXP-T&S 过滤页数据模型（对应 OC `MKMTFilterByBXPTagModel`）
public class MKMTSwiftFilterByBXPTagModel: NSObject, MKLoRaSwiftFilterByBXPTagPageProtocol {

    public var pageTitle: String = ""

    public var isOn: Bool = false

    public var precise: Bool = false

    public var reverse: Bool = false

    public var tagIDList: [String] = []

    private let readQueue = DispatchQueue(label: "FilterByTagQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFilterStatus() {
                self.operationFailedBlockWithMsg("Read Filter Status Error", block: failedBlock)
                return
            }
            if !self.readFilterPreciseMatch() {
                self.operationFailedBlockWithMsg("Read Filter Precise Match Error", block: failedBlock)
                return
            }
            if !self.readReverseFilter() {
                self.operationFailedBlockWithMsg("Read Reverse Filter Error", block: failedBlock)
                return
            }
            if !self.readTagIDList() {
                self.operationFailedBlockWithMsg("Read TagID List Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(tagIDList: [String],
                           sucBlock: @escaping () -> Void,
                           failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams(tagIDList) {
                self.operationFailedBlockWithMsg("Opps！Save failed. Please check the input characters and try again.",
                                                 block: failedBlock)
                return
            }
            if !self.configFilterStatus() {
                self.operationFailedBlockWithMsg("Config Filter Status Error", block: failedBlock)
                return
            }
            if !self.configFilterPreciseMatch() {
                self.operationFailedBlockWithMsg("Config Filter Precise Match Error", block: failedBlock)
                return
            }
            if !self.configReverseFilter() {
                self.operationFailedBlockWithMsg("Config Reverse Filter Error", block: failedBlock)
                return
            }
            if !self.configTagIDList(tagIDList) {
                self.operationFailedBlockWithMsg("Config TagID List Error", block: failedBlock)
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
        MKMTSwiftInterface.mt_readFilterByBXPTagIDStatus(sucBlock: { returnData in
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
        MKMTSwiftInterface.mt_configFilterByBXPTagIDStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFilterPreciseMatch() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readPreciseMatchTagIDStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.precise = MKMTSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFilterPreciseMatch() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configPreciseMatchTagIDStatus(precise, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReverseFilter() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readReverseFilterTagIDStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.reverse = MKMTSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReverseFilter() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configReverseFilterTagIDStatus(reverse, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readTagIDList() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readFilterBXPTagIDList(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.tagIDList = result?["tagIDList"] as? [String] ?? []
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTagIDList(_ list: [String]) -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configFilterBXPTagIDList(list, sucBlock: {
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
            let error = NSError(domain: "FilterByTagParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams(_ tagIDList: [String]) -> Bool {
        if tagIDList.count > 10 {
            return false
        }
        for tagID in tagIDList {
            if tagID.count % 2 != 0 || !MKValid.isStringValid(tagID) || tagID.count > 12
                || !MKSwiftBleSDKAdopter.checkHexCharacter(tagID) {
                return false
            }
        }
        return true
    }
}
