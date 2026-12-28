//
//  CBPeripheral+MKMTSwiftAdd.swift
//  MKLoRaWANMTSwiftSDK
//

import Foundation
@preconcurrency import CoreBluetooth

// MARK: - 关联对象 key

private var mt_manufacturerKey: UInt8 = 0
private var mt_deviceModelKey: UInt8 = 0
private var mt_hardwareKey: UInt8 = 0
private var mt_softwareKey: UInt8 = 0
private var mt_firmwareKey: UInt8 = 0

private var mt_passwordKey: UInt8 = 0
private var mt_disconnectTypeKey: UInt8 = 0
private var mt_customKey: UInt8 = 0
private var mt_storageDataKey: UInt8 = 0
private var mt_logKey: UInt8 = 0

private var mt_passwordNotifySuccessKey: UInt8 = 0
private var mt_disconnectTypeNotifySuccessKey: UInt8 = 0
private var mt_customNotifySuccessKey: UInt8 = 0

// MARK: - CBPeripheral + MT 特征管理

public extension CBPeripheral {

    // MARK: - 系统信息特征（R）

    /// 厂商信息
    var mt_manufacturer: CBCharacteristic? {
        objc_getAssociatedObject(self, &mt_manufacturerKey) as? CBCharacteristic
    }

    /// 产品型号
    var mt_deviceModel: CBCharacteristic? {
        objc_getAssociatedObject(self, &mt_deviceModelKey) as? CBCharacteristic
    }

    /// 硬件版本
    var mt_hardware: CBCharacteristic? {
        objc_getAssociatedObject(self, &mt_hardwareKey) as? CBCharacteristic
    }

    /// 软件版本
    var mt_software: CBCharacteristic? {
        objc_getAssociatedObject(self, &mt_softwareKey) as? CBCharacteristic
    }

    /// 固件版本
    var mt_firmware: CBCharacteristic? {
        objc_getAssociatedObject(self, &mt_firmwareKey) as? CBCharacteristic
    }

    // MARK: - 自定义特征

    /// 密码特征（W/N）
    var mt_password: CBCharacteristic? {
        objc_getAssociatedObject(self, &mt_passwordKey) as? CBCharacteristic
    }

    /// 设备断开连接类型（N）
    var mt_disconnectType: CBCharacteristic? {
        objc_getAssociatedObject(self, &mt_disconnectTypeKey) as? CBCharacteristic
    }

    /// 自定义数据（W/N）
    var mt_custom: CBCharacteristic? {
        objc_getAssociatedObject(self, &mt_customKey) as? CBCharacteristic
    }

    /// 设备存储数据（N）
    var mt_storageData: CBCharacteristic? {
        objc_getAssociatedObject(self, &mt_storageDataKey) as? CBCharacteristic
    }

    /// 日志特征（N）
    var mt_log: CBCharacteristic? {
        objc_getAssociatedObject(self, &mt_logKey) as? CBCharacteristic
    }

    // MARK: - 特征更新

    /// 发现服务后，更新对应服务下的特征
    func mt_updateCharacter(with service: CBService) {
        guard let characteristicList = service.characteristics else { return }
        if service.uuid == CBUUID(string: "180A") {
            // 设备信息
            for characteristic in characteristicList {
                switch characteristic.uuid {
                case CBUUID(string: "2A24"):
                    objc_setAssociatedObject(self, &mt_deviceModelKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A26"):
                    objc_setAssociatedObject(self, &mt_firmwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A27"):
                    objc_setAssociatedObject(self, &mt_hardwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A28"):
                    objc_setAssociatedObject(self, &mt_softwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A29"):
                    objc_setAssociatedObject(self, &mt_manufacturerKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                default:
                    break
                }
            }
            return
        }
        if service.uuid == CBUUID(string: "AA00") {
            // 自定义
            for characteristic in characteristicList {
                switch characteristic.uuid {
                case CBUUID(string: "AA00"):
                    objc_setAssociatedObject(self, &mt_passwordKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case CBUUID(string: "AA01"):
                    objc_setAssociatedObject(self, &mt_disconnectTypeKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case CBUUID(string: "AA02"):
                    objc_setAssociatedObject(self, &mt_customKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case CBUUID(string: "AA03"):
                    objc_setAssociatedObject(self, &mt_storageDataKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "AA05"):
                    objc_setAssociatedObject(self, &mt_logKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                default:
                    break
                }
            }
            return
        }
    }

    /// 监听通知成功的回调
    func mt_updateCurrentNotifySuccess(_ characteristic: CBCharacteristic) {
        switch characteristic.uuid {
        case CBUUID(string: "AA00"):
            objc_setAssociatedObject(self, &mt_passwordNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        case CBUUID(string: "AA01"):
            objc_setAssociatedObject(self, &mt_disconnectTypeNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        case CBUUID(string: "AA02"):
            objc_setAssociatedObject(self, &mt_customNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        default:
            break
        }
    }

    /// 是否已经可以正常通信
    func mt_connectSuccess() -> Bool {
        let passwordSuccess = (objc_getAssociatedObject(self, &mt_passwordNotifySuccessKey) as? Bool) ?? false
        let disconnectTypeSuccess = (objc_getAssociatedObject(self, &mt_disconnectTypeNotifySuccessKey) as? Bool) ?? false
        let customSuccess = (objc_getAssociatedObject(self, &mt_customNotifySuccessKey) as? Bool) ?? false
        guard passwordSuccess, disconnectTypeSuccess, customSuccess else {
            return false
        }
        guard mt_manufacturer != nil,
              mt_deviceModel != nil,
              mt_hardware != nil,
              mt_software != nil,
              mt_firmware != nil else {
            return false
        }
        guard mt_password != nil,
              mt_disconnectType != nil,
              mt_custom != nil,
              mt_log != nil,
              mt_storageData != nil else {
            return false
        }
        return true
    }

    /// 断开连接后清空缓存的特征
    func mt_setNil() {
        objc_setAssociatedObject(self, &mt_manufacturerKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mt_deviceModelKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mt_hardwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mt_softwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mt_firmwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)

        objc_setAssociatedObject(self, &mt_passwordKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mt_disconnectTypeKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mt_customKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mt_storageDataKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mt_logKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)

        objc_setAssociatedObject(self, &mt_passwordNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mt_disconnectTypeNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mt_customNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }
}
