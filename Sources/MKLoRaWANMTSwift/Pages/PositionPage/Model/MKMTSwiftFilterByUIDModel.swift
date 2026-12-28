//
//  MKMTSwiftFilterByUIDModel.swift
//  MKLoRaWANMTSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Eddystone-UID 过滤页数据模型（对应 OC `MKMTFilterByUIDModel`）
public class MKMTSwiftFilterByUIDModel: NSObject, MKLoRaSwiftFilterByUIDPageProtocol {

    public var pageTitle: String? = ""

    public var isOn: Bool = false

    public var namespaceID: String? = ""

    public var instanceID: String? = ""

    private let readQueue = DispatchQueue(label: "filterUIDQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFilterStatus() {
                self.operationFailedBlockWithMsg("Read Filter Status Error", block: failedBlock)
                return
            }
            if !self.readNamespaceID() {
                self.operationFailedBlockWithMsg("Read Namespace ID Error", block: failedBlock)
                return
            }
            if !self.readInstanceID() {
                self.operationFailedBlockWithMsg("Read Instance ID Error", block: failedBlock)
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
            if !self.configNamespaceID() {
                self.operationFailedBlockWithMsg("Config Namespace ID Error", block: failedBlock)
                return
            }
            if !self.configInstanceID() {
                self.operationFailedBlockWithMsg("Config Instance ID Error", block: failedBlock)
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
        MKMTSwiftInterface.mt_readFilterByUIDStatus(sucBlock: { returnData in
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
        MKMTSwiftInterface.mt_configFilterByUIDStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNamespaceID() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readFilterByUIDNamespaceID(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.namespaceID = MKMTSwiftValue.string(result?["namespaceID"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNamespaceID() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configFilterByUIDNamespaceID(namespaceID ?? "", sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readInstanceID() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readFilterByUIDInstanceID(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.instanceID = MKMTSwiftValue.string(result?["instanceID"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configInstanceID() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configFilterByUIDInstanceID(instanceID ?? "", sucBlock: {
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
            let error = NSError(domain: "filterUIDParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        let namespaceID = namespaceID ?? ""
        let instanceID = instanceID ?? ""
        if namespaceID.count > 20 || instanceID.count > 12
            || namespaceID.count % 2 != 0 || instanceID.count % 2 != 0 {
            return false
        }
        return true
    }
}
