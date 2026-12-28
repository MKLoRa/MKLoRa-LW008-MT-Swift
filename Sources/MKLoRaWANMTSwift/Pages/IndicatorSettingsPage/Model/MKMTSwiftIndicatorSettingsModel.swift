//
//  MKMTSwiftIndicatorSettingsModel.swift
//  MKLoRaWANMTSwift
//

import Foundation

import MKBaseSwiftModule

/// Indicator Settings 页数据模型（对应 OC `MKMTIndicatorSettingsModel`）
public class MKMTSwiftIndicatorSettingsModel: NSObject, MKMTSwiftIndicatorSettingsProtocol {

    public var LowPower = false

    public var NetworkCheck = false

    public var InFix = false

    public var FixSuccessful = false

    public var FailToFix = false

    private let readQueue = DispatchQueue(label: "indicatorSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public func read(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readIndicatorSettings() {
                self.operationFailedBlockWithMsg("Read Indicator Settings Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func config(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configIndicatorSettings() {
                self.operationFailedBlockWithMsg("Config Indicator Settings Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readIndicatorSettings() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readIndicatorSettings(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let settings = result?["indicatorSettings"] as? [String: Any]
            self.LowPower = MKMTSwiftValue.bool(settings?["lowPower"])
            self.NetworkCheck = MKMTSwiftValue.bool(settings?["networkCheck"])
            self.InFix = MKMTSwiftValue.bool(settings?["inFix"])
            self.FixSuccessful = MKMTSwiftValue.bool(settings?["fixSuccessful"])
            self.FailToFix = MKMTSwiftValue.bool(settings?["failToFix"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configIndicatorSettings() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configIndicatorSettings(self, sucBlock: {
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
            let error = NSError(domain: "indicatorSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
