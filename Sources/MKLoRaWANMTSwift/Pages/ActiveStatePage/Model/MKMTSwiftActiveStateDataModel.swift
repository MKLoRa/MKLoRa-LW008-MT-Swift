//
//  MKMTSwiftActiveStateDataModel.swift
//  MKLoRaWANMTSwift
//

import Foundation

import MKBaseSwiftModule

/// Active State Count 页数据模型（对应 OC `MKMTActiveStateDataModel`）
public class MKMTSwiftActiveStateDataModel: NSObject {

    /// Active State Count 开关
    public var isOn = false

    /// 1~86400
    public var interval: String = ""

    private let readQueue = DispatchQueue(label: "activeStateQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public func read(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readActiveStateCount() {
                self.operationFailedBlockWithMsg("Read Active State Count Error", block: failedBlock)
                return
            }
            if !self.readActiveStateTimeout() {
                self.operationFailedBlockWithMsg("Read Active State Timeout Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func config(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.checkParams() {
                self.operationFailedBlockWithMsg("Opps！Save failed. Please check the input characters and try again.",
                                                 block: failedBlock)
                return
            }
            if !self.configActiveStateCount() {
                self.operationFailedBlockWithMsg("Config Active State Count Error", block: failedBlock)
                return
            }
            if !self.configActiveStateTimeout() {
                self.operationFailedBlockWithMsg("Config Active State Timeout Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readActiveStateCount() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readActiveStateCountStatus(sucBlock: { returnData in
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

    private func configActiveStateCount() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configActiveStateCountStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readActiveStateTimeout() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readActiveStateTimeout(sucBlock: { returnData in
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

    private func configActiveStateTimeout() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configActiveStateTimeout(MKMTSwiftValue.int(interval), sucBlock: {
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
            let error = NSError(domain: "activeStateParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func checkParams() -> Bool {
        if !MKValid.isStringValid(interval)
            || MKMTSwiftValue.int(interval) < 1 || MKMTSwiftValue.int(interval) > 86400 {
            return false
        }
        return true
    }
}
