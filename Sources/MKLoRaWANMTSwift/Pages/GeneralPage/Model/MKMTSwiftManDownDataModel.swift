//
//  MKMTSwiftManDownDataModel.swift
//  MKLoRaWANMTSwift
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// ManDown Detection 页数据模型（对应 OC `MKMTManDownDataModel`）
public class MKMTSwiftManDownDataModel: NSObject, MKLoRaSwiftManDownPageProtocol {

    public var isOn: Bool = false

    /// 1~8760
    public var interval: String = ""

    private let readQueue = DispatchQueue(label: "manDownQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public func read(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readManDownDetection() {
                self.operationFailedBlockWithMsg("Read Man Down Detection Error", block: failedBlock)
                return
            }
            if !self.readIdleDetectionTimeout() {
                self.operationFailedBlockWithMsg("Read Idle Detection Timeout Error", block: failedBlock)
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
            if !self.configManDownDetection() {
                self.operationFailedBlockWithMsg("Config Man Down Detection Error", block: failedBlock)
                return
            }
            if !self.configIdleDetectionTimeout() {
                self.operationFailedBlockWithMsg("Config Idle Detection Timeout Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func resetIdleStatus(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        MKMTSwiftInterface.mt_configIdleStutasReset(sucBlock: sucBlock, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    // MARK: - interface

    private func readManDownDetection() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readManDownDetection(sucBlock: { returnData in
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

    private func configManDownDetection() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configManDownDetectionStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readIdleDetectionTimeout() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readIdleDetectionTimeout(sucBlock: { returnData in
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

    private func configIdleDetectionTimeout() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configIdleDetectionTimeout(MKMTSwiftValue.int(interval), sucBlock: {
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
            let error = NSError(domain: "manDownParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func checkParams() -> Bool {
        if !MKValid.isStringValid(interval)
            || MKMTSwiftValue.int(interval) < 1 || MKMTSwiftValue.int(interval) > 8760 {
            return false
        }
        return true
    }
}
