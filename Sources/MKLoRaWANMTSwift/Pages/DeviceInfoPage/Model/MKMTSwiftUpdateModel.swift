//
//  MKMTSwiftUpdateModel.swift
//  MKLoRaWANMTSwift
//

import Foundation
import CoreBluetooth

import MKLoRaSwiftCommonModule

/// OTA 升级页数据模型（对应 OC `MKMTUpdateModel`）
public class MKMTSwiftUpdateModel: NSObject, MKLoRaSwiftUpdatePageProtocol {

    public func mk_lora_update_useDFUWapper() -> Bool {
        false
    }

    public func mk_lora_update_peripheral() -> CBPeripheral? {
        MKMTSwiftCentralManager.shared.peripheral()
    }

    public func mk_lora_update_startDfuNotificationName() -> String? {
        Notification.Name.mk_mt_startDfuProcessNotification.rawValue
    }

    public func mk_lora_update_centralManagerDealloc() {
        MKMTSwiftCentralManager.sharedDealloc()
    }

    public func mk_lora_update_cleanUpAfterUpdate() {
        MKMTSwiftCentralManager.sharedDealloc()
        NotificationCenter.default.post(name: .mk_mt_centralDeallocNotification, object: nil)
    }
}
