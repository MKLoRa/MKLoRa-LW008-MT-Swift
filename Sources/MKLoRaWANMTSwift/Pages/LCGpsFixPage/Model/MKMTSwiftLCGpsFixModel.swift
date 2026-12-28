//
//  MKMTSwiftLCGpsFixModel.swift
//  MKLoRaWANMTSwift
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// GPS Fix（L76C）页数据模型（对应 OC `MKMTLCGpsFixModel`）
public class MKMTSwiftLCGpsFixModel: NSObject, MKLoRaSwiftLCGpsFixPageProtocol {

    /// Positioning Timeout
    public var timeout: String = ""

    /// PDOP
    public var pdop: String = ""

    /// Extrme Mode
    public var extrmeMode: Bool? = false

    public var pdopRangeText: String { "25 ~ 100" }

    public var timeoutRangeText: String { "60 ~ 600" }

    private let readQueue = DispatchQueue(label: "LCGpsFixQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readPositioningTimeout() {
                self.operationFailedBlockWithMsg("Read Positioning Timeout Error", block: failedBlock)
                return
            }
            if !self.readPDOP() {
                self.operationFailedBlockWithMsg("Read PDOP Error", block: failedBlock)
                return
            }
            if !self.readExtrmeMode() {
                self.operationFailedBlockWithMsg("Read Extrme Mode Error", block: failedBlock)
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
            if !self.configPositioningTimeout() {
                self.operationFailedBlockWithMsg("Config Positioning Timeout Error", block: failedBlock)
                return
            }
            if !self.configPDOP() {
                self.operationFailedBlockWithMsg("Config PDOP Error", block: failedBlock)
                return
            }
            if !self.configExtrmeMode() {
                self.operationFailedBlockWithMsg("Config Extrme Mode Error", block: failedBlock)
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
        MKMTSwiftInterface.mt_readLCPositioningTimeout(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.timeout = MKMTSwiftValue.string(result?["timeout"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPositioningTimeout() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configLCPositioningTimeout(MKMTSwiftValue.int(timeout), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPDOP() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLCPDOP(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.pdop = MKMTSwiftValue.string(result?["pdop"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPDOP() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configLCPDOP(MKMTSwiftValue.int(pdop), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readExtrmeMode() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLCGpsExtrmeModeStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.extrmeMode = MKMTSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configExtrmeMode() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configLCGpsExtrmeModeStatus(extrmeMode ?? false, sucBlock: {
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
            let error = NSError(domain: "LCGpsFixParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        true
    }
}
