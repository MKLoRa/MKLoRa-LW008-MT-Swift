//
//  MKMTSwiftFilterByMacModel.swift
//  MKLoRaWANMTSwift
//

import UIKit

import MKBaseSwiftModule
import MKSwiftBleModule
import MKLoRaSwiftCommonModule

/// Filter by MAC 页数据模型（对应 OC `MKMTFilterByMacModel`）
public class MKMTSwiftFilterByMacModel: NSObject, MKLoRaSwiftFilterByMacPageProtocol {

    public var pageTitle: String? = ""

    /// Filter by MAC Precise Match
    public var match: Bool = false

    /// Reverse Filter
    public var filter: Bool = false

    /// MAC 列表，最多 10 个
    public var macList: [String] = []

    private let readQueue = DispatchQueue(label: "FilterByMacQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFilterPreciseMatch() {
                self.operationFailedBlockWithMsg("Read Filter Precise Match Error", block: failedBlock)
                return
            }
            if !self.readReverseFilter() {
                self.operationFailedBlockWithMsg("Read Reverse Filter Error", block: failedBlock)
                return
            }
            if !self.readMacList() {
                self.operationFailedBlockWithMsg("Read Mac List Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(macList: [String],
                           sucBlock: @escaping () -> Void,
                           failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams(macList) {
                self.operationFailedBlockWithMsg("Opps！Save failed. Please check the input characters and try again.",
                                                 block: failedBlock)
                return
            }
            if !self.configFilterPreciseMatch() {
                self.operationFailedBlockWithMsg("Config Filter Precise Match Error", block: failedBlock)
                return
            }
            if !self.configReverseFilter() {
                self.operationFailedBlockWithMsg("Config Reverse Filter Error", block: failedBlock)
                return
            }
            if !self.configMacList(macList) {
                self.operationFailedBlockWithMsg("Config Mac List Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - private method

    private func readFilterPreciseMatch() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readFilterByMacPreciseMatch(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.match = MKMTSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFilterPreciseMatch() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configFilterByMacPreciseMatch(match, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReverseFilter() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readFilterByMacReverseFilter(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.filter = MKMTSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReverseFilter() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configFilterByMacReverseFilter(filter, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMacList() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readFilterMACAddressList(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.macList = result?["macList"] as? [String] ?? []
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMacList(_ list: [String]) -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configFilterMACAddressList(list, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlockWithMsg(_ msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "FilterByMacParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams(_ macList: [String]) -> Bool {
        if macList.count > 10 {
            return false
        }
        for mac in macList {
            if mac.count % 2 != 0 || !MKValid.isStringValid(mac) || mac.count > 12
                || !MKSwiftBleSDKAdopter.checkHexCharacter(mac) {
                return false
            }
        }
        return true
    }
}
