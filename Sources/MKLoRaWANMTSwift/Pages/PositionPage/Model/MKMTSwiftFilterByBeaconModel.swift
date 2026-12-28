//
//  MKMTSwiftFilterByBeaconModel.swift
//  MKLoRaWANMTSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// iBeacon / BXP-iBeacon 过滤页数据模型（对应 OC `MKMTFilterByBeaconModel`）
public class MKMTSwiftFilterByBeaconModel: NSObject, MKLoRaSwiftFilterByBeaconPageProtocol {

    public var pageTitle: String = ""

    public var pageType: MKLoRaSwiftFilterByBeaconPageType = .beacon

    public var isOn: Bool = false

    public var uuid: String = ""

    public var minMajor: String = ""

    public var maxMajor: String = ""

    public var minMinor: String = ""

    public var maxMinor: String = ""

    private let readQueue = DispatchQueue(label: "filterBeaconQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        if pageType == .beacon {
            readBeaconData(sucBlock: sucBlock, failedBlock: failedBlock)
            return
        }
        if pageType == .bxpBeacon {
            readBXPBeaconData(sucBlock: sucBlock, failedBlock: failedBlock)
            return
        }
        DispatchQueue.main.async {
            sucBlock()
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        if pageType == .beacon {
            configBeaconData(sucBlock: sucBlock, failedBlock: failedBlock)
            return
        }
        if pageType == .bxpBeacon {
            configBXPBeaconData(sucBlock: sucBlock, failedBlock: failedBlock)
            return
        }
        DispatchQueue.main.async {
            sucBlock()
        }
    }

    // MARK: - iBeacon

    private func readBeaconData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readBeaconFilterStatus() {
                self.operationFailedBlockWithMsg("Read Filter Status Error", block: failedBlock)
                return
            }
            if !self.readBeaconFilterMajor() {
                self.operationFailedBlockWithMsg("Read Beacon Major Error", block: failedBlock)
                return
            }
            if !self.readBeaconFilterMinor() {
                self.operationFailedBlockWithMsg("Read Beacon Minor Error", block: failedBlock)
                return
            }
            if !self.readBeaconFilterUUID() {
                self.operationFailedBlockWithMsg("Read Beacon UUID Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    private func configBeaconData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlockWithMsg("Opps！Save failed. Please check the input characters and try again.",
                                                 block: failedBlock)
                return
            }
            if !self.configBeaconFilterStatus() {
                self.operationFailedBlockWithMsg("Config Filter Status Error", block: failedBlock)
                return
            }
            if !self.configBeaconFilterMajor() {
                self.operationFailedBlockWithMsg("Config Beacon Major Error", block: failedBlock)
                return
            }
            if !self.configBeaconFilterMinor() {
                self.operationFailedBlockWithMsg("Config Beacon Minor Error", block: failedBlock)
                return
            }
            if !self.configBeaconFilterUUID() {
                self.operationFailedBlockWithMsg("Config Beacon UUID Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    private func readBeaconFilterStatus() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readFilterByBeaconStatus(sucBlock: { returnData in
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

    private func configBeaconFilterStatus() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configFilterByBeaconStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBeaconFilterMajor() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readFilterByBeaconMajorRange(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let isOn = MKMTSwiftValue.bool(result?["isOn"])
            if isOn {
                self.minMajor = MKMTSwiftValue.string(result?["minValue"])
                self.maxMajor = MKMTSwiftValue.string(result?["maxValue"])
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBeaconFilterMajor() -> Bool {
        var success = false
        let isOn = MKValid.isStringValid(minMajor)
        var min = 0
        if MKValid.isStringValid(minMajor) {
            min = MKMTSwiftValue.int(minMajor)
        }
        var max = 0
        if MKValid.isStringValid(maxMajor) {
            max = MKMTSwiftValue.int(maxMajor)
        }
        MKMTSwiftInterface.mt_configFilterByBeaconMajor(isOn, minValue: min, maxValue: max, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBeaconFilterMinor() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readFilterByBeaconMinorRange(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let isOn = MKMTSwiftValue.bool(result?["isOn"])
            if isOn {
                self.minMinor = MKMTSwiftValue.string(result?["minValue"])
                self.maxMinor = MKMTSwiftValue.string(result?["maxValue"])
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBeaconFilterMinor() -> Bool {
        var success = false
        let isOn = MKValid.isStringValid(minMinor)
        var min = 0
        if MKValid.isStringValid(minMinor) {
            min = MKMTSwiftValue.int(minMinor)
        }
        var max = 0
        if MKValid.isStringValid(maxMinor) {
            max = MKMTSwiftValue.int(maxMinor)
        }
        MKMTSwiftInterface.mt_configFilterByBeaconMinor(isOn, minValue: min, maxValue: max, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBeaconFilterUUID() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readFilterByBeaconUUID(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.uuid = MKMTSwiftValue.string(result?["uuid"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBeaconFilterUUID() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configFilterByBeaconUUID(uuid, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - BXP-iBeacon

    private func readBXPBeaconData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readBXPBeaconFilterStatus() {
                self.operationFailedBlockWithMsg("Read Filter Status Error", block: failedBlock)
                return
            }
            if !self.readBXPBeaconFilterMajor() {
                self.operationFailedBlockWithMsg("Read Beacon Major Error", block: failedBlock)
                return
            }
            if !self.readBXPBeaconFilterMinor() {
                self.operationFailedBlockWithMsg("Read Beacon Minor Error", block: failedBlock)
                return
            }
            if !self.readBXPBeaconFilterUUID() {
                self.operationFailedBlockWithMsg("Read Beacon UUID Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    private func configBXPBeaconData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlockWithMsg("Opps！Save failed. Please check the input characters and try again.",
                                                 block: failedBlock)
                return
            }
            if !self.configBXPBeaconFilterStatus() {
                self.operationFailedBlockWithMsg("Config Filter Status Error", block: failedBlock)
                return
            }
            if !self.configBXPBeaconFilterMajor() {
                self.operationFailedBlockWithMsg("Config Beacon Major Error", block: failedBlock)
                return
            }
            if !self.configBXPBeaconFilterMinor() {
                self.operationFailedBlockWithMsg("Config Beacon Minor Error", block: failedBlock)
                return
            }
            if !self.configBXPBeaconFilterUUID() {
                self.operationFailedBlockWithMsg("Config Beacon UUID Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    private func readBXPBeaconFilterStatus() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readFilterByBXPBeaconStatus(sucBlock: { returnData in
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

    private func configBXPBeaconFilterStatus() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configFilterByBXPBeaconStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBXPBeaconFilterMajor() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readFilterByBXPBeaconMajorRange(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let isOn = MKMTSwiftValue.bool(result?["isOn"])
            if isOn {
                self.minMajor = MKMTSwiftValue.string(result?["minValue"])
                self.maxMajor = MKMTSwiftValue.string(result?["maxValue"])
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBXPBeaconFilterMajor() -> Bool {
        var success = false
        let isOn = MKValid.isStringValid(minMajor)
        var min = 0
        if MKValid.isStringValid(minMajor) {
            min = MKMTSwiftValue.int(minMajor)
        }
        var max = 0
        if MKValid.isStringValid(maxMajor) {
            max = MKMTSwiftValue.int(maxMajor)
        }
        MKMTSwiftInterface.mt_configFilterByBXPBeaconMajor(isOn, minValue: min, maxValue: max, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBXPBeaconFilterMinor() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readFilterByBXPBeaconMinorRange(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let isOn = MKMTSwiftValue.bool(result?["isOn"])
            if isOn {
                self.minMinor = MKMTSwiftValue.string(result?["minValue"])
                self.maxMinor = MKMTSwiftValue.string(result?["maxValue"])
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBXPBeaconFilterMinor() -> Bool {
        var success = false
        let isOn = MKValid.isStringValid(minMinor)
        var min = 0
        if MKValid.isStringValid(minMinor) {
            min = MKMTSwiftValue.int(minMinor)
        }
        var max = 0
        if MKValid.isStringValid(maxMinor) {
            max = MKMTSwiftValue.int(maxMinor)
        }
        MKMTSwiftInterface.mt_configFilterByBXPBeaconMinor(isOn, minValue: min, maxValue: max, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBXPBeaconFilterUUID() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readFilterByBXPBeaconUUID(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.uuid = MKMTSwiftValue.string(result?["uuid"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBXPBeaconFilterUUID() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configFilterByBXPBeaconUUID(uuid, sucBlock: {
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
            let error = NSError(domain: "filterBeaconParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if uuid.count > 32 || uuid.count % 2 != 0 {
            return false
        }
        if MKValid.isStringValid(minMinor) && !MKValid.isStringValid(maxMinor) {
            return false
        }
        if !MKValid.isStringValid(minMinor) && MKValid.isStringValid(maxMinor) {
            return false
        }
        if MKValid.isStringValid(minMinor) && MKValid.isStringValid(maxMinor) {
            if MKMTSwiftValue.int(minMinor) < 0 || MKMTSwiftValue.int(minMinor) > 65535 {
                return false
            }
            if MKMTSwiftValue.int(maxMinor) < MKMTSwiftValue.int(minMinor)
                || MKMTSwiftValue.int(maxMinor) > 65535 {
                return false
            }
        }

        if MKValid.isStringValid(minMajor) && !MKValid.isStringValid(maxMajor) {
            return false
        }
        if !MKValid.isStringValid(minMajor) && MKValid.isStringValid(maxMajor) {
            return false
        }
        if MKValid.isStringValid(minMajor) && MKValid.isStringValid(maxMajor) {
            if MKMTSwiftValue.int(minMajor) < 0 || MKMTSwiftValue.int(minMajor) > 65535 {
                return false
            }
            if MKMTSwiftValue.int(maxMajor) < MKMTSwiftValue.int(minMajor)
                || MKMTSwiftValue.int(maxMajor) > 65535 {
                return false
            }
        }

        return true
    }
}
