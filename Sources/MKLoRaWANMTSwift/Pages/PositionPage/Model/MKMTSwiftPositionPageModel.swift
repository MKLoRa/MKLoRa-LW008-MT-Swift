//
//  MKMTSwiftPositionPageModel.swift
//  MKLoRaWANMTSwift
//

import UIKit

/// Positioning Strategy 页数据模型（对应 OC `MKMTPositionPageModel`）
public class MKMTSwiftPositionPageModel: NSObject {

    public var offline = false

    private let readQueue = DispatchQueue(label: "PositioningStrategyQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readOfflineFix() {
                self.operationFailedBlockWithMsg("Read Offline Fix Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configOffline(_ offline: Bool,
                              sucBlock: @escaping () -> Void,
                              failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configOfflineFix(offline) {
                self.operationFailedBlockWithMsg("Config Offline Fix Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - private method

    private func readOfflineFix() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readOfflineFixStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.offline = MKMTSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configOfflineFix(_ offline: Bool) -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configOfflineFix(offline, sucBlock: {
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
            let error = NSError(domain: "PositioningStrategy",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
