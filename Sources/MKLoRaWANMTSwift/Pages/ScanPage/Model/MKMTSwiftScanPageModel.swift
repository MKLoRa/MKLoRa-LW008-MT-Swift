//
//  MKMTSwiftScanPageModel.swift
//  MKLoRaWANMTSwift
//

import Foundation
@preconcurrency import CoreBluetooth

/// 扫描到的设备模型（对应 OC `MKMTScanPageModel`）
public class MKMTSwiftScanPageModel: NSObject {

    /// 当前 model 所在的 row
    public var index: Int = 0

    public var rssi: Int = 0

    public var peripheral: CBPeripheral?

    public var deviceName: String = ""

    /// 设备类型 @"00":LR1110    @"10":L76
    public var deviceType: String = ""

    public var macAddress: String = ""

    /// 电压，v
    public var voltage: String = ""

    /// 低电模式
    public var lowPower = false

    /// 是否需要密码连接
    public var needPassword = false

    /// 是否可连接
    public var connectable = false

    public var txPower: NSNumber?

    /// cell 上面显示的时间
    public var scanTime: String = ""

    /// 上一次扫描到的时间
    public var lastScanDate: String = ""

    public override init() {}

    /// 对应 OC 的 `mk_modelWithJSON:`
    public class func scanModel(withJSON dic: [String: Any]) -> MKMTSwiftScanPageModel {
        let model = MKMTSwiftScanPageModel()
        model.peripheral = dic["peripheral"] as? CBPeripheral
        model.deviceName = MKMTSwiftValue.string(dic["deviceName"])
        model.deviceType = MKMTSwiftValue.string(dic["deviceType"])
        model.macAddress = MKMTSwiftValue.string(dic["macAddress"])
        model.voltage = MKMTSwiftValue.string(dic["voltage"])
        model.lowPower = MKMTSwiftValue.bool(dic["lowPower"])
        model.needPassword = MKMTSwiftValue.bool(dic["needPassword"])
        model.connectable = MKMTSwiftValue.bool(dic["connectable"])
        model.rssi = MKMTSwiftValue.int(dic["rssi"])
        model.txPower = dic["txPower"] as? NSNumber
        return model
    }
}
