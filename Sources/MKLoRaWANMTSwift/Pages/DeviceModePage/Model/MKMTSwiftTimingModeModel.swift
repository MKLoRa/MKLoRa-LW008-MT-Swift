//
//  MKMTSwiftTimingModeModel.swift
//  MKLoRaWANMTSwift
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Timing Mode 时间点（实现 SDK 写接口）
fileprivate class MKMTSwiftTimingModeTimePoint: NSObject, MKMTSwiftTimingModeReportingTimePointProtocol {

    var hour: Int = 0

    var minuteGear: Int = 0
}

/// Timing Mode 页数据模型（对应 OC `MKMTTimingModeModel`）
public class MKMTSwiftTimingModeModel: NSObject, MKLoRaSwiftTimingModePageProtocol {

    /// 0:WIFI 1:BLE 2:GPS 3:WIFI+GPS 4:BLE+GPS 5:WIFI+BLE 6:WIFI+BLE+GPS
    public var strategy: Int = 0

    public var pointList: [MKLoRaSwiftTimingModeTimePointModel] = []

    public var maxPointList: Int = 10

    public var strategyDataList: [String] {
        ["WIFI", "BLE", "GPS", "WIFI+GPS", "BLE+GPS", "WIFI+BLE", "WIFI+BLE+GPS"]
    }

    public var timePointMinuteGearList: [String]? {
        ["00", "15", "30", "45"]
    }

    private let readQueue = DispatchQueue(label: "timingModeQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public override init() {
        super.init()
        maxPointList = 10
    }

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readStrategy() {
                self.operationFailedBlockWithMsg("Read Positioning Strategy Error", block: failedBlock)
                return
            }
            if !self.readReportingTimePoint() {
                self.operationFailedBlockWithMsg("Read Reporting Time Point Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(pointList: [MKLoRaSwiftTimingModeTimePointModel],
                           sucBlock: @escaping () -> Void,
                           failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configStrategy() {
                self.operationFailedBlockWithMsg("Config Positioning Strategy Error", block: failedBlock)
                return
            }
            if !self.configReportingTimePoint(pointList) {
                self.operationFailedBlockWithMsg("Config Reporting Time Point Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readStrategy() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readTimingModePositioningStrategy(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.strategy = MKMTSwiftValue.int(result?["strategy"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configStrategy() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configTimingModePositioningStrategy(MKMTSwiftPositioningStrategy(rawValue: strategy) ?? .wifi,
                                                                  sucBlock: {
                                                                      success = true
                                                                      self.semaphore.signal()
                                                                  }, failedBlock: { _ in
                                                                      self.semaphore.signal()
                                                                  })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportingTimePoint() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readTimingModeReportingTimePoint(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let pointList = result?["pointList"] as? [[String: Any]] ?? []
            var tempList: [MKLoRaSwiftTimingModeTimePointModel] = []
            for params in pointList {
                let pointModel = MKLoRaSwiftTimingModeTimePointModel()
                pointModel.hour = MKMTSwiftValue.int(params["hour"])
                pointModel.minuteGear = MKMTSwiftValue.int(params["minuteGear"])
                tempList.append(pointModel)
            }
            self.pointList = tempList
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportingTimePoint(_ pointList: [MKLoRaSwiftTimingModeTimePointModel]) -> Bool {
        var success = false
        var list: [any MKMTSwiftTimingModeReportingTimePointProtocol] = []
        for model in pointList {
            let pointModel = MKMTSwiftTimingModeTimePoint()
            pointModel.hour = model.hour
            pointModel.minuteGear = model.minuteGear
            list.append(pointModel)
        }
        MKMTSwiftInterface.mt_configTimingModeReportingTimePoint(list, sucBlock: {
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
            let error = NSError(domain: "timingModeParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
