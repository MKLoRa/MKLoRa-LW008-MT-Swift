//
//  MKMTSwiftFilterByBXPButtonModel.swift
//  MKLoRaWANMTSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// BXP-Button 过滤页数据模型（对应 OC `MKMTFilterByBXPButtonModel`）
public class MKMTSwiftFilterByBXPButtonModel: NSObject, MKLoRaSwiftFilterByBXPButtonPageProtocol {

    public var pageTitle: String = ""

    public var isOn: Bool = false

    public var singlePress: Bool = false

    public var doublePress: Bool = false

    public var longPress: Bool = false

    public var abnormal: Bool = false

    private let readQueue = DispatchQueue(label: "filterButtonQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFilterStatus() {
                self.operationFailedBlockWithMsg("Read Filter Status Error", block: failedBlock)
                return
            }
            if !self.readButtonAlarmContent() {
                self.operationFailedBlockWithMsg("Read BXP-Button Content Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configFilterStatus() {
                self.operationFailedBlockWithMsg("Config Filter Status Error", block: failedBlock)
                return
            }
            if !self.configBXPButtonContent() {
                self.operationFailedBlockWithMsg("Config BXP-Button Content Error", block: failedBlock)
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
        MKMTSwiftInterface.mt_readBXPButtonFilterStatus(sucBlock: { returnData in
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
        MKMTSwiftInterface.mt_configFilterByBXPButtonStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readButtonAlarmContent() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readBXPButtonAlarmFilterStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.singlePress = MKMTSwiftValue.bool(result?["singlePresse"])
            self.doublePress = MKMTSwiftValue.bool(result?["doublePresse"])
            self.longPress = MKMTSwiftValue.bool(result?["longPresse"])
            self.abnormal = MKMTSwiftValue.bool(result?["abnormal"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBXPButtonContent() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configFilterByBXPButtonAlarmStatus(singlePress,
                                                                 doublePress: doublePress,
                                                                 longPress: longPress,
                                                                 abnormalInactivity: abnormal,
                                                                 sucBlock: {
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
            let error = NSError(domain: "filterButtonParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
