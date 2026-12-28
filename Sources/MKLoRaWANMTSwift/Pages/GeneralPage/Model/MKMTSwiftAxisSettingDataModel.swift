//
//  MKMTSwiftAxisSettingDataModel.swift
//  MKLoRaWANMTSwift
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// 3-Axis Settings 页数据模型（对应 OC `MKMTAxisSettingDataModel`）
///
/// 与 OC 一致：公共 3-Axis 页面展示 Wakeup/Motion 四项，
/// Shock Thresholds 同时读写（与 OC 一致），但不在该页面展示。
public class MKMTSwiftAxisSettingDataModel: NSObject, MKLoRaSwiftAxisSettingPageProtocol {

    /// 1~20
    public var wakeupThreshold: String = ""

    /// 1~10
    public var wakeupDuration: String = ""

    /// 10~250
    public var motionThreshold: String = ""

    /// 1~50
    public var motionDuration: String = ""

    /// 10~255
    public var vibrationThresholds: String = ""

    private let readQueue = DispatchQueue(label: "axisSettingQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public func read(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readWakeupConditions() {
                self.operationFailedBlockWithMsg("Read Wakeup Conditions Error", block: failedBlock)
                return
            }
            if !self.readMotionConditions() {
                self.operationFailedBlockWithMsg("Read Motion Conditions Error", block: failedBlock)
                return
            }
            if !self.readVibrationThresholds() {
                self.operationFailedBlockWithMsg("Read Vibration  Thresholds Error", block: failedBlock)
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
            if !self.configWakeupConditions() {
                self.operationFailedBlockWithMsg("Config Wakeup Conditions Error", block: failedBlock)
                return
            }
            if !self.configMotionConditions() {
                self.operationFailedBlockWithMsg("Config Motion Conditions Error", block: failedBlock)
                return
            }
            if !self.configVibrationThresholds() {
                self.operationFailedBlockWithMsg("Config Vibration  Thresholds Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readWakeupConditions() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readThreeAxisWakeupConditions(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.wakeupThreshold = MKMTSwiftValue.string(result?["threshold"])
            self.wakeupDuration = MKMTSwiftValue.string(result?["duration"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configWakeupConditions() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configThreeAxisWakeupConditions(MKMTSwiftValue.int(wakeupThreshold),
                                                              duration: MKMTSwiftValue.int(wakeupDuration),
                                                              sucBlock: {
                                                                  success = true
                                                                  self.semaphore.signal()
                                                              }, failedBlock: { _ in
                                                                  self.semaphore.signal()
                                                              })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMotionConditions() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readThreeAxisMotionParameters(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.motionThreshold = MKMTSwiftValue.string(result?["threshold"])
            self.motionDuration = MKMTSwiftValue.string(result?["duration"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMotionConditions() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configThreeAxisMotionParameters(MKMTSwiftValue.int(motionThreshold),
                                                              duration: MKMTSwiftValue.int(motionDuration),
                                                              sucBlock: {
                                                                  success = true
                                                                  self.semaphore.signal()
                                                              }, failedBlock: { _ in
                                                                  self.semaphore.signal()
                                                              })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readVibrationThresholds() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readShockThresholds(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.vibrationThresholds = MKMTSwiftValue.string(result?["threshold"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configVibrationThresholds() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configShockThresholds(MKMTSwiftValue.int(vibrationThresholds), sucBlock: {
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
            let error = NSError(domain: "axisSettingParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func checkParams() -> Bool {
        if !MKValid.isStringValid(wakeupThreshold)
            || MKMTSwiftValue.int(wakeupThreshold) < 1 || MKMTSwiftValue.int(wakeupThreshold) > 20 {
            return false
        }
        if !MKValid.isStringValid(wakeupDuration)
            || MKMTSwiftValue.int(wakeupDuration) < 1 || MKMTSwiftValue.int(wakeupDuration) > 10 {
            return false
        }
        if !MKValid.isStringValid(motionThreshold)
            || MKMTSwiftValue.int(motionThreshold) < 10 || MKMTSwiftValue.int(motionThreshold) > 250 {
            return false
        }
        if !MKValid.isStringValid(motionDuration)
            || MKMTSwiftValue.int(motionDuration) < 1 || MKMTSwiftValue.int(motionDuration) > 50 {
            return false
        }
        if !MKValid.isStringValid(vibrationThresholds)
            || MKMTSwiftValue.int(vibrationThresholds) < 10 || MKMTSwiftValue.int(vibrationThresholds) > 255 {
            return false
        }
        return true
    }
}
