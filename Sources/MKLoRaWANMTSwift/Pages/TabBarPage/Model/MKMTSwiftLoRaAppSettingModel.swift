//
//  MKMTSwiftLoRaAppSettingModel.swift
//  MKLoRaWANMTSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Application Settings 页数据模型（对应 OC `MKMTLoRaAppSettingModel`）
public class MKMTSwiftLoRaAppSettingModel: NSObject, MKLoRaSwiftApplicationPageProtocol {

    public var timeSyncInterval: String = ""

    public var checkInterval: String = ""

    private let readQueue = DispatchQueue(label: "LoRaAppSettingQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - MKLoRaSwiftApplicationPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readTimeSyncInterval() {
                self.operationFailedBlockWithMsg("Read Time Sync Interval Error", block: failedBlock)
                return
            }
            if !self.readNetworkCheckInterval() {
                self.operationFailedBlockWithMsg("Read Network Check Interval Error", block: failedBlock)
                return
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
            if !self.configTimeSyncInterval() {
                self.operationFailedBlockWithMsg("Config Time Sync Interval Error", block: failedBlock)
                return
            }
            if !self.configNetworkCheckInterval() {
                self.operationFailedBlockWithMsg("Config Network Check Interval Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public var hideMessageType: Bool { true }

    public var checkIntervalTitle: String { "Network Check Interval" }

    // MARK: - interface

    private func readTimeSyncInterval() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLorawanTimeSyncInterval(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.timeSyncInterval = MKMTSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTimeSyncInterval() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configTimeSyncInterval(MKMTSwiftValue.int(timeSyncInterval), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNetworkCheckInterval() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLorawanNetworkCheckInterval(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.checkInterval = MKMTSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNetworkCheckInterval() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configLorawanNetworkCheckInterval(MKMTSwiftValue.int(checkInterval), sucBlock: {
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
            let error = NSError(domain: "LoRaAppSettingParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if !MKValid.isStringValid(timeSyncInterval)
            || MKMTSwiftValue.int(timeSyncInterval) < 0
            || MKMTSwiftValue.int(timeSyncInterval) > 255 {
            return false
        }
        if !MKValid.isStringValid(checkInterval)
            || MKMTSwiftValue.int(checkInterval) < 0
            || MKMTSwiftValue.int(checkInterval) > 255 {
            return false
        }
        return true
    }
}
