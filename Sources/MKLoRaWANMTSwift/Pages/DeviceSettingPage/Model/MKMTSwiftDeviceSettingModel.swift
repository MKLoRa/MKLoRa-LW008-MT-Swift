//
//  MKMTSwiftDeviceSettingModel.swift
//  MKLoRaWANMTSwift
//

import Foundation

/// Device Settings 页数据模型（对应 OC `MKMTDeviceSettingModel`）
public class MKMTSwiftDeviceSettingModel: NSObject {

    /// 时区列表下标（0~52）
    public var timeZone: Int = 0

    public var shutdownPayload = false

    public var lowPowerPayload = false

    private let readQueue = DispatchQueue(label: "DeviceSettingQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readTimeZone() {
                self.operationFailedBlockWithMsg("Read Time Zone Error", block: failedBlock)
                return
            }
            if !self.readLowPowerPayload() {
                self.operationFailedBlockWithMsg("Read Low Power Payload Error", block: failedBlock)
                return
            }
            if !self.readShutdownPayload() {
                self.operationFailedBlockWithMsg("Read Shutdown Payload Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readTimeZone() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readTimeZone(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.timeZone = MKMTSwiftValue.int(result?["timeZone"]) + 24
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerPayload() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLowPowerPayloadStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.lowPowerPayload = MKMTSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readShutdownPayload() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readShutdownPayloadStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.shutdownPayload = MKMTSwiftValue.bool(result?["isOn"])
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
            let error = NSError(domain: "DeviceSettingParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
