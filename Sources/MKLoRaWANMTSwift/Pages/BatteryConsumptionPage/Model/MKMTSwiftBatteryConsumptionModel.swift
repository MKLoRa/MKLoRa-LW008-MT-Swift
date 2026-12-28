//
//  MKMTSwiftBatteryConsumptionModel.swift
//  MKLoRaWANMTSwift
//

import Foundation

import MKBaseSwiftModule

/// Battery Consumption 页数据模型（对应 OC `MKMTBatteryConsumptionModel`）
public class MKMTSwiftBatteryConsumptionModel: NSObject {

    /// 当前电池循环信息
    public var currentInfo: [String: Any] = [:]

    /// 所有电池循环信息
    public var allInfo: [String: Any] = [:]

    /// 上一电池循环信息
    public var lastInfo: [String: Any] = [:]

    private let readQueue = DispatchQueue(label: "BatteryConsumptionQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readCurrent() {
                self.operationFailedBlockWithMsg("Read Current Cycle Battery Information Error", block: failedBlock)
                return
            }
            if !self.readLast() {
                self.operationFailedBlockWithMsg("Read Last Cycle Battery Information Error", block: failedBlock)
                return
            }
            if !self.readAll() {
                self.operationFailedBlockWithMsg("Read All Cycle Battery Information Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readCurrent() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readNewBatteryInformation(sucBlock: { returnData in
            success = true
            self.currentInfo = returnData["result"] as? [String: Any] ?? [:]
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLast() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readNewLastCycleBatteryInformation(sucBlock: { returnData in
            success = true
            self.lastInfo = returnData["result"] as? [String: Any] ?? [:]
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAll() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readNewAllCycleBatteryInformation(sucBlock: { returnData in
            success = true
            self.allInfo = returnData["result"] as? [String: Any] ?? [:]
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
            let error = NSError(domain: "BatteryConsumption",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
