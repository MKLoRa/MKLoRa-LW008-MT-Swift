//
//  MKMTSwiftVibrationDataModel.swift
//  MKLoRaWANMTSwift
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Shock Detection 页数据模型（对应 OC `MKMTVibrationDataModel`）
public class MKMTSwiftVibrationDataModel: NSObject, MKLoRaSwiftVibrationPageProtocol {

    public var isOn: Bool = false

    /// 3~255
    public var reportInterval: String = ""

    /// 1~20
    public var vibrationTimeout: String = ""

    /// MT 页面不展示 Shock Thresholds
    public var vibrationThresholds: String = ""

    public var hideShockThresholds: Bool { true }

    private let readQueue = DispatchQueue(label: "vibrationQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readVibrationDetection() {
                self.operationFailedBlockWithMsg("Read Vibration Detection Error", block: failedBlock)
                return
            }
            if !self.readReportInterval() {
                self.operationFailedBlockWithMsg("Read Report Interval Error", block: failedBlock)
                return
            }
            if !self.readVibrationTimeout() {
                self.operationFailedBlockWithMsg("Read Vibration Timeout Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.checkParams() {
                self.operationFailedBlockWithMsg("Opps！Save failed. Please check the input characters and try again.",
                                                 block: failedBlock)
                return
            }
            if !self.configVibrationDetection() {
                self.operationFailedBlockWithMsg("Config Vibration Detection Error", block: failedBlock)
                return
            }
            if !self.configReportInterval() {
                self.operationFailedBlockWithMsg("Config Report Interval Error", block: failedBlock)
                return
            }
            if !self.configVibrationTimeout() {
                self.operationFailedBlockWithMsg("Config Vibration Timeout Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readVibrationDetection() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readShockDetectionStatus(sucBlock: { returnData in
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

    private func configVibrationDetection() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configShockDetectionStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportInterval() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readShockDetectionReportInterval(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.reportInterval = MKMTSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportInterval() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configShockDetectionReportInterval(MKMTSwiftValue.int(reportInterval), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readVibrationTimeout() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readShockTimeout(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.vibrationTimeout = MKMTSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configVibrationTimeout() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configShockTimeout(MKMTSwiftValue.int(vibrationTimeout), sucBlock: {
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
            let error = NSError(domain: "vibrationParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func checkParams() -> Bool {
        if !MKValid.isStringValid(reportInterval)
            || MKMTSwiftValue.int(reportInterval) < 3 || MKMTSwiftValue.int(reportInterval) > 255 {
            return false
        }
        if !MKValid.isStringValid(vibrationTimeout)
            || MKMTSwiftValue.int(vibrationTimeout) < 1 || MKMTSwiftValue.int(vibrationTimeout) > 20 {
            return false
        }
        return true
    }
}
