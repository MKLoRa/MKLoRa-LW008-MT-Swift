//
//  MKMTSwiftFilterByTLMModel.swift
//  MKLoRaWANMTSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Eddystone-TLM 过滤页数据模型（对应 OC `MKMTFilterByTLMModel`）
public class MKMTSwiftFilterByTLMModel: NSObject, MKLoRaSwiftFilterByTLMPageProtocol {

    public var pageTitle: String? = ""

    public var isOn: Bool = false

    /// 0:过滤所有TLM  1:过滤非加密类型TLM 2:过滤加密类型TLM
    public var tlm: Int = 0

    private let readQueue = DispatchQueue(label: "filterTLMQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFilterStatus() {
                self.operationFailedBlockWithMsg("Read Filter Status Error", block: failedBlock)
                return
            }
            if !self.readTLMVersion() {
                self.operationFailedBlockWithMsg("Read TLM Version Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configFilterStatus(_ isOn: Bool,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            var success = false
            MKMTSwiftInterface.mt_configFilterByTLMStatus(isOn, sucBlock: {
                success = true
                self.semaphore.signal()
            }, failedBlock: { _ in
                self.semaphore.signal()
            })
            _ = self.semaphore.wait(timeout: .distantFuture)
            if success {
                DispatchQueue.main.async {
                    sucBlock()
                }
            } else {
                self.operationFailedBlockWithMsg("Config Filter Status Error", block: failedBlock)
            }
        }
    }

    public func configTLMVersion(_ version: Int,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            var success = false
            MKMTSwiftInterface.mt_configFilterByTLMVersion(MKMTSwiftFilterByTLMVersion(rawValue: version) ?? .null,
                                                           sucBlock: {
                                                               success = true
                                                               self.semaphore.signal()
                                                           }, failedBlock: { _ in
                                                               self.semaphore.signal()
                                                           })
            _ = self.semaphore.wait(timeout: .distantFuture)
            if success {
                DispatchQueue.main.async {
                    sucBlock()
                }
            } else {
                self.operationFailedBlockWithMsg("Config TLM Version Error", block: failedBlock)
            }
        }
    }

    // MARK: - private method

    private func readFilterStatus() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readFilterByTLMStatus(sucBlock: { returnData in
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

    private func readTLMVersion() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readFilterByTLMVersion(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.tlm = MKMTSwiftValue.int(result?["version"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlockWithMsg(_ msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "filterTLMParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
