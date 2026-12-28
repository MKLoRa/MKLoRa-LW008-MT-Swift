//
//  MKMTSwiftWifiFixModel.swift
//  MKLoRaWANMTSwift
//

import Foundation

import MKBaseSwiftModule

/// WIFI Fix 页数据模型（对应 OC `MKMTWifiFixModel`）
public class MKMTSwiftWifiFixModel: NSObject {

    /// 1~4
    public var timeout: String = ""

    /// 1~5
    public var number: String = ""

    /// 0:DAS 1:Customer
    public var dataType: Int = 0

    private let readQueue = DispatchQueue(label: "wifiPositionQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public func read(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readPositioningTimeout() {
                self.operationFailedBlockWithMsg("Read positioning timeout error", block: failedBlock)
                return
            }
            if !self.readNumberOfBSSID() {
                self.operationFailedBlockWithMsg("Read number of BSSID error", block: failedBlock)
                return
            }
            if !self.readDataType() {
                self.operationFailedBlockWithMsg("Read Data Type error", block: failedBlock)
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
            if !self.configPositioningTimeout() {
                self.operationFailedBlockWithMsg("Config positioning timeout error", block: failedBlock)
                return
            }
            if !self.configNumberOfBSSID() {
                self.operationFailedBlockWithMsg("Config number of BSSID error", block: failedBlock)
                return
            }
            if !self.configDataType() {
                self.operationFailedBlockWithMsg("Config Data Type error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readPositioningTimeout() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readWifiPositioningTimeout(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.timeout = MKMTSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPositioningTimeout() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configWifiPositioningTimeout(MKMTSwiftValue.int(timeout), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNumberOfBSSID() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readWifiNumberOfBSSID(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.number = MKMTSwiftValue.string(result?["number"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNumberOfBSSID() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configWifiNumberOfBSSID(MKMTSwiftValue.int(number), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDataType() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readWifiDataType(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.dataType = MKMTSwiftValue.int(result?["dataType"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDataType() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configWifiDataType(MKMTSwiftDataFormat(rawValue: dataType) ?? .das, sucBlock: {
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
            let error = NSError(domain: "wifiPositionParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func checkParams() -> Bool {
        if !MKValid.isStringValid(timeout)
            || MKMTSwiftValue.int(timeout) < 1 || MKMTSwiftValue.int(timeout) > 4 {
            return false
        }
        if !MKValid.isStringValid(number)
            || MKMTSwiftValue.int(number) < 1 || MKMTSwiftValue.int(number) > 5 {
            return false
        }
        return true
    }
}
