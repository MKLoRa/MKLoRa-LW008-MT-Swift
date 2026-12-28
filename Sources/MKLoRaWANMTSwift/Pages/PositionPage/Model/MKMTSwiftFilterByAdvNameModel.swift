//
//  MKMTSwiftFilterByAdvNameModel.swift
//  MKLoRaWANMTSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Filter by ADV Name 页数据模型（对应 OC `MKMTFilterByAdvNameModel`）
public class MKMTSwiftFilterByAdvNameModel: NSObject, MKLoRaSwiftFilterByAdvNamePageProtocol {

    public var pageTitle: String? = ""

    public var match: Bool = false

    public var filter: Bool = false

    /// ADV Name 列表，最多 10 个
    public var nameList: [String] = []

    private let readQueue = DispatchQueue(label: "FilterByAdvNameQueue")

    private let semaphore = DispatchSemaphore(value: 0)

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
            if !self.readAdvNameList() {
                self.operationFailedBlockWithMsg("Read Adv Name List Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(nameList: [String],
                           sucBlock: @escaping () -> Void,
                           failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams(nameList) {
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
            if !self.configAdvNameList(nameList) {
                self.operationFailedBlockWithMsg("Config Adv Name List Error", block: failedBlock)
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
        MKMTSwiftInterface.mt_readFilterByAdvNamePreciseMatch(sucBlock: { returnData in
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
        MKMTSwiftInterface.mt_configFilterByAdvNamePreciseMatch(match, sucBlock: {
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
        MKMTSwiftInterface.mt_readFilterByAdvNameReverseFilter(sucBlock: { returnData in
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
        MKMTSwiftInterface.mt_configFilterByAdvNameReverseFilter(filter, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAdvNameList() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readFilterAdvNameList(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.nameList = result?["nameList"] as? [String] ?? []
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAdvNameList(_ list: [String]) -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configFilterAdvNameList(list, sucBlock: {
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
            let error = NSError(domain: "FilterByAdvNameParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams(_ nameList: [String]) -> Bool {
        if nameList.count > 10 {
            return false
        }
        for name in nameList {
            if !MKValid.isStringValid(name) || name.count > 20 {
                return false
            }
        }
        return true
    }
}
