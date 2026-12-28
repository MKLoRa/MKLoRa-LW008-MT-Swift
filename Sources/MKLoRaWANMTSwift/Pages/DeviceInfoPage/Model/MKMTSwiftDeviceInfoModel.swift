//
//  MKMTSwiftDeviceInfoModel.swift
//  MKLoRaWANMTSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Device Information 页数据模型（对应 OC `MKMTDeviceInfoModel`）
public class MKMTSwiftDeviceInfoModel: NSObject, MKLoRaSwiftDeviceInfoPageProtocol {

    public var software: String = ""

    public var firmware: String = ""

    public var hardware: String = ""

    /// 电池电压，单位 mV
    public var voltage: String = ""

    public var macAddress: String = ""

    public var productMode: String = ""

    public var manu: String = ""

    /// 页面跳转需要，由 MKMTSwiftDeviceInfoController 赋值
    public weak var controller: UIViewController?

    private let readQueue = DispatchQueue(label: "deviceInfoParamsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - MKLoRaSwiftDeviceInfoPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readMacAddress() {
                self.operationFailedBlockWithMsg("Read mac address error", block: failedBlock)
                return
            }
            if !self.readDeviceModel() {
                self.operationFailedBlockWithMsg("Read device model error", block: failedBlock)
                return
            }
            if !self.readSoftware() {
                self.operationFailedBlockWithMsg("Read software error", block: failedBlock)
                return
            }
            if !self.readHardware() {
                self.operationFailedBlockWithMsg("Read hardware error", block: failedBlock)
                return
            }
            if !self.readVoltage() {
                self.operationFailedBlockWithMsg("Read voltage error", block: failedBlock)
                return
            }
            if !self.readFirmware() {
                self.operationFailedBlockWithMsg("Read firmware error", block: failedBlock)
                return
            }
            if !self.readManu() {
                self.operationFailedBlockWithMsg("Read manu error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func deviceInfoPageShouldHandleFirmwareTap() -> Bool {
        let vc = MKLoRaSwiftUpdateController()
        vc.pageProtocol = MKMTSwiftUpdateModel()
        controller?.navigationController?.pushViewController(vc, animated: true)
        return true
    }

    public func deviceInfoPageDidSelectBatteryConsumption() {
        let vc = MKMTSwiftBatteryConsumptionController()
        controller?.navigationController?.pushViewController(vc, animated: true)
    }

    public func deviceInfoPageDidSelectDebugger(withMacAddress macAddress: String) {
        let vc = MKLoRaSwiftDebuggerController()
        let model = MKMTSwiftDebuggerModel()
        model.macAddress = macAddress
        vc.pageProtocol = model
        controller?.navigationController?.pushViewController(vc, animated: true)
    }

    public func deviceInfoPageDidTripleTap() {
        if MKMTSwiftConnectModel.shared.isV109 {
            let vc = MKMTSwiftSelftestNewController()
            controller?.navigationController?.pushViewController(vc, animated: true)
            return
        }
        let vc = MKMTSwiftSelftestController()
        controller?.navigationController?.pushViewController(vc, animated: true)
    }

    public func deviceInfoPageShouldObserveDFUNotification() -> Bool {
        true
    }

    public func deviceInfoPageStartDfuNotificationName() -> String? {
        "mk_mt_startDfuProcessNotification"
    }

    // MARK: - interface

    private func readMacAddress() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readMacAddress(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.macAddress = MKMTSwiftValue.string(result?["macAddress"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDeviceModel() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readDeviceModel(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.productMode = MKMTSwiftValue.string(result?["modeID"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readSoftware() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readSoftware(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.software = MKMTSwiftValue.string(result?["software"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFirmware() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readFirmware(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.firmware = MKMTSwiftValue.string(result?["firmware"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readHardware() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readHardware(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.hardware = MKMTSwiftValue.string(result?["hardware"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readVoltage() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readBatteryVoltage(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.voltage = "\(MKMTSwiftValue.int(result?["voltage"]))"
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readManu() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readManufacturer(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.manu = MKMTSwiftValue.string(result?["manufacturer"])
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
            let error = NSError(domain: "deviceInformation",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
