//
//  MKMTSwiftFilterByURLModel.swift
//  MKLoRaWANMTSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Eddystone-URL 过滤页数据模型（对应 OC `MKMTFilterByURLModel`）
public class MKMTSwiftFilterByURLModel: NSObject, MKLoRaSwiftFilterByURLPageProtocol {

    public var pageTitle: String? = ""

    public var isOn: Bool = false

    public var url: String? = ""

    private let readQueue = DispatchQueue(label: "filterURLQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFilterStatus() {
                self.operationFailedBlockWithMsg("Read Filter Status Error", block: failedBlock)
                return
            }
            if !self.readURLContent() {
                self.operationFailedBlockWithMsg("Read URL Content Error", block: failedBlock)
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
            if !self.configFilterStatus() {
                self.operationFailedBlockWithMsg("Config Filter Status Error", block: failedBlock)
                return
            }
            if !self.configURLContent() {
                self.operationFailedBlockWithMsg("Config URL Content Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - private method

    private func readFilterStatus() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readFilterByURLStatus(sucBlock: { returnData in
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

    private func configFilterStatus() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configFilterByURLStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readURLContent() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readFilterByURLContent(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.url = MKMTSwiftValue.string(result?["url"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configURLContent() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configFilterByURLContent(url ?? "", sucBlock: {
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
            let error = NSError(domain: "filterURLParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if (url ?? "").count > 100 {
            return false
        }
        return true
    }
}
