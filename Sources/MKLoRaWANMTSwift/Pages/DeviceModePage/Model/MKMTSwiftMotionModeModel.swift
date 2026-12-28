//
//  MKMTSwiftMotionModeModel.swift
//  MKLoRaWANMTSwift
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Motion Mode 事件配置（对应 OC `MKMTMotionModeEventsModel`）
public class MKMTSwiftMotionModeEventsModel: NSObject, MKMTSwiftMotionModeEventsProtocol {

    public var fixOnStart = false

    public var fixInTrip = false

    public var fixOnEnd = false

    public var notifyEventOnStart = false

    public var notifyEventInTrip = false

    public var notifyEventOnEnd = false
}

/// Motion Mode 页数据模型（对应 OC `MKMTMotionModeModel`）
public class MKMTSwiftMotionModeModel: NSObject, MKLoRaSwiftMotionModePageProtocol {

    public var fixOnStationary = false

    public var reportIntervalOnStationary: String = ""

    public var posStrategyOnStationary: Int = 0

    public var fixOnStart = false

    public var numberOfFixOnStart: String = ""

    public var posStrategyOnStart: Int = 0

    public var fixInTrip = false

    public var reportIntervalInTrip: String = ""

    public var posStrategyInTrip: Int = 0

    public var fixOnEnd = false

    public var tripEndTimeout: String = ""

    public var numberOfFixOnEnd: String = ""

    public var reportIntervalOnEnd: String = ""

    public var posStrategyOnEnd: Int = 0

    public var notifyEventOnStart = false

    public var notifyEventInTrip = false

    public var notifyEventOnEnd = false

    public var posStrategyDataList: [String] {
        ["WIFI", "BLE", "GPS", "WIFI+GPS", "BLE+GPS", "WIFI+BLE", "WIFI+BLE+GPS"]
    }

    public var posStrategyInTripDataList: [String] {
        ["WIFI", "BLE", "GPS", "WIFI+GPS", "BLE+GPS", "WIFI+BLE", "WIFI+BLE+GPS"]
    }

    public var hideStationary: Bool { true }

    public var fixCountOnStartPlaceholder: String { "1~255" }

    public var tripEndTimeoutPlaceholder: String { "3~180" }

    public var numberOfFixOnEndPlaceholder: String { "1~255" }

    private let readQueue = DispatchQueue(label: "motionModeQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readMotionModeEvents() {
                self.operationFailedBlockWithMsg("Read Motion Mode Events Error", block: failedBlock)
                return
            }
            if !self.readNumberOfFixOnStart() {
                self.operationFailedBlockWithMsg("Read Number Of Fix On Start Error", block: failedBlock)
                return
            }
            if !self.readPosStrategyOnStart() {
                self.operationFailedBlockWithMsg("Read Pos-Strategy On Start Error", block: failedBlock)
                return
            }
            if !self.readReportIntervalInTrip() {
                self.operationFailedBlockWithMsg("Read Report Interval In Trip Error", block: failedBlock)
                return
            }
            if !self.readPosStrategyInTrip() {
                self.operationFailedBlockWithMsg("Read Pos-Strategy In Trip Error", block: failedBlock)
                return
            }
            if !self.readTripEndTimeout() {
                self.operationFailedBlockWithMsg("Read Trip End Timeout Error", block: failedBlock)
                return
            }
            if !self.readNumberOfFixOnEnd() {
                self.operationFailedBlockWithMsg("Read Number Of Fix On End Error", block: failedBlock)
                return
            }
            if !self.readReportIntervalOnEnd() {
                self.operationFailedBlockWithMsg("Read Report Interval On End Error", block: failedBlock)
                return
            }
            if !self.readPosStrategyOnEnd() {
                self.operationFailedBlockWithMsg("Read Pos-Strategy On End Error", block: failedBlock)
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
            if !self.configMotionModeEvents() {
                self.operationFailedBlockWithMsg("Config Motion Mode Events Error", block: failedBlock)
                return
            }
            if !self.configNumberOfFixOnStart() {
                self.operationFailedBlockWithMsg("Config Number Of Fix On Start Error", block: failedBlock)
                return
            }
            if !self.configPosStrategyOnStart() {
                self.operationFailedBlockWithMsg("Config Pos-Strategy On Start Error", block: failedBlock)
                return
            }
            if !self.configReportIntervalInTrip() {
                self.operationFailedBlockWithMsg("Config Report Interval In Trip Error", block: failedBlock)
                return
            }
            if !self.configPosStrategyInTrip() {
                self.operationFailedBlockWithMsg("Config Pos-Strategy In Trip Error", block: failedBlock)
                return
            }
            if !self.configTripEndTimeout() {
                self.operationFailedBlockWithMsg("Config Trip End Timeout Error", block: failedBlock)
                return
            }
            if !self.configNumberOfFixOnEnd() {
                self.operationFailedBlockWithMsg("Config Number Of Fix On End Error", block: failedBlock)
                return
            }
            if !self.configReportIntervalOnEnd() {
                self.operationFailedBlockWithMsg("Config Report Interval On End Error", block: failedBlock)
                return
            }
            if !self.configPosStrategyOnEnd() {
                self.operationFailedBlockWithMsg("Config Pos-Strategy On End Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readMotionModeEvents() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readMotionModeEvents(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.notifyEventOnStart = MKMTSwiftValue.bool(result?["notifyEventOnStart"])
            self.fixOnStart = MKMTSwiftValue.bool(result?["fixOnStart"])
            self.notifyEventInTrip = MKMTSwiftValue.bool(result?["notifyEventInTrip"])
            self.fixInTrip = MKMTSwiftValue.bool(result?["fixInTrip"])
            self.notifyEventOnEnd = MKMTSwiftValue.bool(result?["notifyEventOnEnd"])
            self.fixOnEnd = MKMTSwiftValue.bool(result?["fixOnEnd"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMotionModeEvents() -> Bool {
        var success = false
        let eventModel = MKMTSwiftMotionModeEventsModel()
        eventModel.notifyEventOnStart = notifyEventOnStart
        eventModel.fixOnStart = fixOnStart
        eventModel.notifyEventInTrip = notifyEventInTrip
        eventModel.fixInTrip = fixInTrip
        eventModel.notifyEventOnEnd = notifyEventOnEnd
        eventModel.fixOnEnd = fixOnEnd
        MKMTSwiftInterface.mt_configMotionModeEvents(eventModel, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNumberOfFixOnStart() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readMotionModeNumberOfFixOnStart(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.numberOfFixOnStart = MKMTSwiftValue.string(result?["number"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNumberOfFixOnStart() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configMotionModeNumberOfFixOnStart(MKMTSwiftValue.int(numberOfFixOnStart), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPosStrategyOnStart() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readMotionModePosStrategyOnStart(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.posStrategyOnStart = MKMTSwiftValue.int(result?["strategy"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPosStrategyOnStart() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configMotionModePosStrategyOnStart(MKMTSwiftPositioningStrategy(rawValue: posStrategyOnStart) ?? .wifi,
                                                                 sucBlock: {
                                                                     success = true
                                                                     self.semaphore.signal()
                                                                 }, failedBlock: { _ in
                                                                     self.semaphore.signal()
                                                                 })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportIntervalInTrip() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readMotionModeReportIntervalInTrip(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.reportIntervalInTrip = MKMTSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportIntervalInTrip() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configMotionModeReportIntervalInTrip(MKMTSwiftValue.int(reportIntervalInTrip), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPosStrategyInTrip() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readMotionModePosStrategyInTrip(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.posStrategyInTrip = MKMTSwiftValue.int(result?["strategy"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPosStrategyInTrip() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configMotionModePosStrategyInTrip(MKMTSwiftPositioningStrategy(rawValue: posStrategyInTrip) ?? .wifi,
                                                                sucBlock: {
                                                                    success = true
                                                                    self.semaphore.signal()
                                                                }, failedBlock: { _ in
                                                                    self.semaphore.signal()
                                                                })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readTripEndTimeout() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readMotionModeTripEndTimeout(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.tripEndTimeout = MKMTSwiftValue.string(result?["time"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTripEndTimeout() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configMotionModeTripEndTimeout(MKMTSwiftValue.int(tripEndTimeout), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNumberOfFixOnEnd() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readMotionModeNumberOfFixOnEnd(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.numberOfFixOnEnd = MKMTSwiftValue.string(result?["number"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNumberOfFixOnEnd() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configMotionModeNumberOfFixOnEnd(MKMTSwiftValue.int(numberOfFixOnEnd), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportIntervalOnEnd() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readMotionModeReportIntervalOnEnd(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.reportIntervalOnEnd = MKMTSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportIntervalOnEnd() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configMotionModeReportIntervalOnEnd(MKMTSwiftValue.int(reportIntervalOnEnd), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPosStrategyOnEnd() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readMotionModePosStrategyOnEnd(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.posStrategyOnEnd = MKMTSwiftValue.int(result?["strategy"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPosStrategyOnEnd() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configMotionModePosStrategyOnEnd(MKMTSwiftPositioningStrategy(rawValue: posStrategyOnEnd) ?? .wifi,
                                                               sucBlock: {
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
            let error = NSError(domain: "motionModeParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if !MKValid.isStringValid(numberOfFixOnStart)
            || MKMTSwiftValue.int(numberOfFixOnStart) < 1 || MKMTSwiftValue.int(numberOfFixOnStart) > 255 {
            return false
        }
        if !MKValid.isStringValid(reportIntervalInTrip)
            || MKMTSwiftValue.int(reportIntervalInTrip) < 10 || MKMTSwiftValue.int(reportIntervalInTrip) > 86400 {
            return false
        }
        if !MKValid.isStringValid(tripEndTimeout)
            || MKMTSwiftValue.int(tripEndTimeout) < 3 || MKMTSwiftValue.int(tripEndTimeout) > 180 {
            return false
        }
        if !MKValid.isStringValid(numberOfFixOnEnd)
            || MKMTSwiftValue.int(numberOfFixOnEnd) < 1 || MKMTSwiftValue.int(numberOfFixOnEnd) > 255 {
            return false
        }
        if !MKValid.isStringValid(reportIntervalOnEnd)
            || MKMTSwiftValue.int(reportIntervalOnEnd) < 10 || MKMTSwiftValue.int(reportIntervalOnEnd) > 300 {
            return false
        }
        return true
    }
}
