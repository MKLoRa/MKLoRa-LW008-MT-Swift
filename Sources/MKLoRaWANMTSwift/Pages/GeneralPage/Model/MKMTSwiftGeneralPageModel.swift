//
//  MKMTSwiftGeneralPageModel.swift
//  MKLoRaWANMTSwift
//

import Foundation

import MKBaseSwiftModule

/// General 页心跳数据模型（对应 OC `MKMTGeneralPageModel`）
public class MKMTSwiftGeneralPageModel: NSObject {

    /// 300~86400
    public var interval: String = ""

    /// 3-Axis Sensor 开关（仅 V1.0.9 及以上固件有效）
    public var isOn = false

    private let readQueue = DispatchQueue(label: "GeneralSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readInterval() {
                self.operationFailedBlockWithMsg("Read Interval Error", block: failedBlock)
                return
            }
            if MKMTSwiftConnectModel.shared.isV109 {
                if !self.readAxisStatus() {
                    self.operationFailedBlockWithMsg("Read Axis Status Error", block: failedBlock)
                    return
                }
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlockWithMsg("Opps！Save failed. Please check the input characters and try again.",
                                                 block: failedBlock)
                return
            }
            if !self.configInterval() {
                self.operationFailedBlockWithMsg("Config Interval Error", block: failedBlock)
                return
            }
            if MKMTSwiftConnectModel.shared.isV109 {
                if !self.configAxisStatus() {
                    self.operationFailedBlockWithMsg("Config Axis Status Error", block: failedBlock)
                    return
                }
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readInterval() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readHeartbeatInterval(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.interval = MKMTSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configInterval() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configHeartbeatInterval(MKMTSwiftValue.int(interval), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAxisStatus() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readAxisSwitchStatus(sucBlock: { returnData in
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

    private func configAxisStatus() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configAxisSwitchStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - private method

    private func operationFailedBlockWithMsg(_ msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "GeneralSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if !MKValid.isStringValid(interval)
            || MKMTSwiftValue.int(interval) < 300
            || MKMTSwiftValue.int(interval) > 86400 {
            return false
        }
        return true
    }
}
