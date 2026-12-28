//
//  MKMTSwiftBleFixDataModel.swift
//  MKLoRaWANMTSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Bluetooth Fix 页数据模型（对应 OC `MKMTBleFixDataModel`）
public class MKMTSwiftBleFixDataModel: NSObject, MKLoRaSwiftBleFixPageProtocol {

    public var pageTitle: String? = "Bluetooth Fix"

    public var timeout: String = ""

    public var number: String = ""

    public var rssi: Int = -127

    public var relationship: Int = 0

    /// Bluetooth Fix Mechanism
    public var priority: Int = 0

    /// Scanning Type/PHY
    public var phy: Int = 0

    private let readQueue = DispatchQueue(label: "BleFixQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public override init() {
        super.init()
        pageTitle = "Bluetooth Fix"
    }

    // MARK: - MKLoRaSwiftBleFixPageProtocol

    public func priorityDataList() -> [String] {
        ["Time Priority", "RSSI Priority"]
    }

    public func phyDataList() -> [String] {
        ["1M PHY (BLE 4.x)",
         "1M PHY (BLE 5)",
         "1M PHY(BLE4.x+BLE5)",
         "Coded PHY(BLE 5)"]
    }

    public func relationshipDataList() -> [String] {
        ["Null",
         "Only MAC",
         "Only ADV Name",
         "Only Raw Data",
         "ADV Name & Raw Data",
         "MAC & ADV Name & Raw Data",
         "ADV Name | Raw Data"]
    }

    public func timeoutTextFieldValueChanged(_ value: String) {
        timeout = value
    }

    public func numberOfMACTextFieldValueChanged(_ value: String) {
        number = value
    }

    public func priorityChanged(_ dataListIndex: Int) {
        priority = dataListIndex
    }

    public func phyChanged(_ dataListIndex: Int) {
        phy = dataListIndex
    }

    public func rssiSliderValueChanged(_ value: Int) {
        rssi = value
    }

    public func relationshipChanged(_ dataListIndex: Int) {
        relationship = dataListIndex
    }

    public func bleFixPagePushFilterByMac(from controller: UIViewController) {
        let vc = MKLoRaSwiftFilterByMacController()
        let model = MKMTSwiftFilterByMacModel()
        model.pageTitle = "Filter by MAC"
        vc.pageProtocol = model
        controller.navigationController?.pushViewController(vc, animated: true)
    }

    public func bleFixPagePushFilterByAdvName(from controller: UIViewController) {
        let vc = MKLoRaSwiftFilterByAdvNameController()
        let model = MKMTSwiftFilterByAdvNameModel()
        model.pageTitle = "Filter by ADV Name"
        vc.pageProtocol = model
        controller.navigationController?.pushViewController(vc, animated: true)
    }

    public func bleFixPagePushFilterByRawData(from controller: UIViewController) {
        let vc = MKLoRaSwiftFilterByRawDataController()
        vc.pageProtocol = MKMTSwiftFilterByRawDataModel()
        controller.navigationController?.pushViewController(vc, animated: true)
    }

    /// MT 不支持 Report Contents
    public func hasPayloadContentsSection() -> Bool {
        false
    }

    public func payloadContentsTitle() -> String? {
        ""
    }

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readBlePositioningTimeout() {
                self.operationFailedBlockWithMsg("Read Timeout Error", block: failedBlock)
                return
            }
            if !self.readBlePositioningMac() {
                self.operationFailedBlockWithMsg("Read Number Error", block: failedBlock)
                return
            }
            if !self.readBlePriority() {
                self.operationFailedBlockWithMsg("Read Ble Priority Error", block: failedBlock)
                return
            }
            if !self.readFilterRssi() {
                self.operationFailedBlockWithMsg("Read Filter Rssi Error", block: failedBlock)
                return
            }
            if !self.readPHYMode() {
                self.operationFailedBlockWithMsg("Read PHY Mode Error", block: failedBlock)
                return
            }
            if !self.readFilterRelationship() {
                self.operationFailedBlockWithMsg("Read Filter Relationship Error", block: failedBlock)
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
            if !self.configBlePositioningTimeout() {
                self.operationFailedBlockWithMsg("Config Timeout Error", block: failedBlock)
                return
            }
            if !self.configBlePositioningMac() {
                self.operationFailedBlockWithMsg("Config Number Error", block: failedBlock)
                return
            }
            if !self.configBlePriority() {
                self.operationFailedBlockWithMsg("Config Ble Priority Error", block: failedBlock)
                return
            }
            if !self.configFilterRssi() {
                self.operationFailedBlockWithMsg("Config Filter Rssi Error", block: failedBlock)
                return
            }
            if !self.configPHYMode() {
                self.operationFailedBlockWithMsg("Config PHY Mode Error", block: failedBlock)
                return
            }
            if !self.configFilterRelationship() {
                self.operationFailedBlockWithMsg("Config Filter Relationship Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readBlePositioningTimeout() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readBlePositioningTimeout(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.timeout = MKMTSwiftValue.string(result?["timeout"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBlePositioningTimeout() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configBlePositioningTimeout(MKMTSwiftValue.int(timeout), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBlePositioningMac() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readBlePositioningNumberOfMac(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.number = MKMTSwiftValue.string(result?["number"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBlePositioningMac() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configBlePositioningNumberOfMac(MKMTSwiftValue.int(number), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBlePriority() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readBluetoothFixMechanism(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.priority = MKMTSwiftValue.int(result?["priority"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBlePriority() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configBluetoothFixMechanism(MKMTSwiftBluetoothFixMechanism(rawValue: priority) ?? .timePriority,
                                                          sucBlock: {
                                                              success = true
                                                              self.semaphore.signal()
                                                          }, failedBlock: { _ in
                                                              self.semaphore.signal()
                                                          })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFilterRssi() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readRssiFilterValue(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.rssi = MKMTSwiftValue.int(result?["rssi"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFilterRssi() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configRssiFilterValue(rssi, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPHYMode() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readScanningPHYType(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.phy = MKMTSwiftValue.int(result?["phyType"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPHYMode() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configScanningPHYType(MKMTSwiftPHYMode(rawValue: phy) ?? .ble4, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFilterRelationship() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readFilterRelationship(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.relationship = MKMTSwiftValue.int(result?["relationship"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFilterRelationship() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configFilterRelationship(MKMTSwiftFilterRelationship(rawValue: relationship) ?? .null,
                                                       sucBlock: {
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
            let error = NSError(domain: "BleFixParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if !MKValid.isStringValid(timeout) || MKMTSwiftValue.int(timeout) < 1 || MKMTSwiftValue.int(timeout) > 10 {
            return false
        }
        if !MKValid.isStringValid(number) || MKMTSwiftValue.int(number) < 1 || MKMTSwiftValue.int(number) > 5 {
            return false
        }
        if rssi < -127 || rssi > 0 {
            return false
        }
        return true
    }
}
