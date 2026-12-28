//
//  MKMTSwiftDefines.swift
//  MKLoRaWANMTSwiftSDK
//

import Foundation

// MARK: - 通知名

public extension Notification.Name {

    /// 设备连接状态变化通知
    static let mk_mt_peripheralConnectStateChangedNotification =
        Notification.Name("mk_mt_peripheralConnectStateChangedNotification")

    /// 蓝牙中心状态变化通知
    static let mk_mt_centralManagerStateChangedNotification =
        Notification.Name("mk_mt_centralManagerStateChangedNotification")

    /// 设备断开连接的类型通知
    ///
    /// After connecting the device, if no password is entered within one minute, it returns 0x01.
    /// After successful password change, it returns 0x02, the device has no data communication
    /// for three consecutive minutes, it returns 0x03, and the shutdown protocol is sent to make
    /// the device shut down and return 0x04. Reset the device, return 0x05.
    static let mk_mt_deviceDisconnectTypeNotification =
        Notification.Name("mk_mt_deviceDisconnectTypeNotification")
}

// MARK: - 枚举

/// 设备连接状态（对应 OC `mk_mt_centralConnectStatus`）
public enum MKMTSwiftCentralConnectStatus: Int, Sendable {
    /// 未知状态
    case unknow = 0
    /// 正在连接
    case connecting
    /// 连接成功
    case connected
    /// 连接失败
    case connectedFailed
    case disconnect
}

/// 蓝牙中心状态（对应 OC `mk_mt_centralManagerStatus`）
public enum MKMTSwiftCentralManagerStatus: Int, Sendable {
    /// 不可用
    case unable = 0
    /// 可用状态
    case enable
}

/// 设备工作模式（对应 OC `mk_mt_deviceMode`）
public enum MKMTSwiftDeviceMode: Int, Sendable {
    /// Standby mode
    case standbyMode = 0
    /// Timing mode
    case timingMode
    /// Periodic mode
    case periodicMode
    /// Motion Mode
    case motionMode
}

/// 低电百分比（对应 OC `mk_mt_lowPowerPrompt`）
public enum MKMTSwiftLowPowerPrompt: Int, Sendable {
    case fivePercent = 0
    case tenPercent
}

/// 定位策略（对应 OC `mk_mt_positioningStrategy`）
public enum MKMTSwiftPositioningStrategy: Int, Sendable {
    case wifi = 0
    case ble
    case gps
    case wifiAndGps
    case bleAndGps
    case wifiAndBle
    case wifiAndBleAndGps
}

/// 过滤条件之间的关系（对应 OC `mk_mt_filterRelationship`）
public enum MKMTSwiftFilterRelationship: Int, Sendable {
    case null = 0
    case mac
    case advName
    case rawData
    case advNameAndRawData
    case macAndadvNameAndRawData
    case advNameOrRawData
}

/// 按 TLM 版本过滤（对应 OC `mk_mt_filterByTLMVersion`）
public enum MKMTSwiftFilterByTLMVersion: Int, Sendable {
    /// Do not filter data.
    case null = 0
    /// Unencrypted TLM data.
    case version0
    /// Encrypted TLM data.
    case version1
}

/// 按其他条件过滤（对应 OC `mk_mt_filterByOther`）
public enum MKMTSwiftFilterByOther: Int, Sendable {
    /// Filter by A condition.
    case a = 0
    /// Filter by A & B condition.
    case ab
    /// Filter by A | B condition.
    case aOrB
    /// Filter by A & B & C condition.
    case abc
    /// Filter by (A & B) | C condition.
    case abOrC
    /// Filter by A | B | C condition.
    case aOrBOrC
}

/// 数据格式（对应 OC `mk_mt_dataFormat`）
public enum MKMTSwiftDataFormat: Int, Sendable {
    case das = 0
    case customer
}

/// 定位系统（对应 OC `mk_mt_positioningSystem`）
public enum MKMTSwiftPositioningSystem: Int, Sendable {
    case gps = 0
    case beidou
    case gpsAndBeidou
}

/// 蓝牙扫描 PHY 模式（对应 OC `mk_mt_PHYMode`）
public enum MKMTSwiftPHYMode: Int, Sendable {
    /// 1M PHY (BLE 4.x)
    case ble4 = 0
    /// 1M PHY (BLE 5)
    case ble5
    /// 1M PHY (BLE 4.x + BLE 5)
    case ble4AndBle5
    /// Coded PHY(BLE 5)
    case codedBle5
}

/// LoRaWAN 频段（对应 OC `mk_mt_loraWanRegion`）
public enum MKMTSwiftLoRaWANRegion: Int, Sendable {
    case as923 = 0
    case au915
    case cn470
    case cn779
    case eu433
    case eu868
    case kr920
    case in865
    case us915
    case ru864
}

/// LoRaWAN 入网方式（对应 OC `mk_mt_loraWanModem`）
public enum MKMTSwiftLoRaWANModem: Int, Sendable {
    case abp = 0
    case otaa
}

/// LoRaWAN 消息类型（对应 OC `mk_mt_loraWanMessageType`）
public enum MKMTSwiftLoRaWANMessageType: Int, Sendable {
    /// Non-acknowledgement frame.
    case unconfirmMessage = 0
    /// Confirm the frame.
    case confirmMessage
}

/// 蓝牙发射功率（对应 OC `mk_mt_txPower`）
public enum MKMTSwiftTxPower: Int, Sendable {
    /// -40dBm
    case neg40dBm = 0
    /// -20dBm
    case neg20dBm
    /// -16dBm
    case neg16dBm
    /// -12dBm
    case neg12dBm
    /// -8dBm
    case neg8dBm
    /// -4dBm
    case neg4dBm
    /// 0dBm
    case zero0dBm
    /// 2dBm
    case two2dBm
    /// 3dBm
    case three3dBm
    /// 4dBm
    case four4dBm
    /// 5dBm
    case five5dBm
    /// 6dBm
    case six6dBm
    /// 7dBm
    case seven7dBm
    /// 8dBm
    case eight8dBm
}

/// 蓝牙定位机制（对应 OC `mk_mt_bluetoothFixMechanism`）
public enum MKMTSwiftBluetoothFixMechanism: Int, Sendable {
    case timePriority = 0
    case rssiPriority
}

// MARK: - 协议

/// 指示灯开关状态（对应 OC `mk_mt_indicatorSettingsProtocol`）
public protocol MKMTSwiftIndicatorSettingsProtocol: AnyObject {
    var LowPower: Bool { get set }
    var NetworkCheck: Bool { get set }
    var InFix: Bool { get set }
    var FixSuccessful: Bool { get set }
    var FailToFix: Bool { get set }
}

/// 定时模式上报时间点（对应 OC `mk_mt_timingModeReportingTimePointProtocol`）
public protocol MKMTSwiftTimingModeReportingTimePointProtocol: AnyObject {
    /// 0~23
    var hour: Int { get set }
    /// 0:00   1:15   2:30   3:45
    var minuteGear: Int { get set }
}

/// 运动模式事件（对应 OC `mk_mt_motionModeEventsProtocol`）
public protocol MKMTSwiftMotionModeEventsProtocol: AnyObject {
    var notifyEventOnStart: Bool { get set }
    var fixOnStart: Bool { get set }
    var notifyEventInTrip: Bool { get set }
    var fixInTrip: Bool { get set }
    var notifyEventOnEnd: Bool { get set }
    var fixOnEnd: Bool { get set }
}

/// BLE 过滤原始数据（对应 OC `mk_mt_BLEFilterRawDataProtocol`）
public protocol MKMTSwiftBLEFilterRawDataProtocol: AnyObject {
    /// The currently filtered data type, refer to the definition of different Bluetooth data types by the
    /// International Bluetooth Organization, 1 byte of hexadecimal data
    var dataType: String { get set }
    /// Data location to start filtering.
    var minIndex: Int { get set }
    /// Data location to end filtering.
    var maxIndex: Int { get set }
    /// The currently filtered content. If minIndex==0,maxIndex must be 0.The data length should be
    /// maxIndex-minIndex, if maxIndex=0&&minIndex==0, the item length is not checked whether it meets the
    /// requirements.MAX length:29 Bytes
    var rawData: String { get set }
}

// MARK: - Delegate

/// 扫描代理（对应 OC `mk_mt_centralManagerScanDelegate`）
public protocol MKMTSwiftCentralManagerScanDelegate: AnyObject {

    /// 扫描到新设备
    ///
    /// ```
    /// [
    ///   "rssi": -55,
    ///   "peripheral": CBPeripheral,
    ///   "deviceName": "LW008-MT",
    ///   "deviceType": "00",           // "00":LR1110  "10":L76
    ///   "txPower": -55,               // dBm
    ///   "deviceState": "0",           // 0 (Standby Mode), 1 (Timing Mode), 2 (Periodic Mode), 3 (Motion Mode)
    ///   "lowPower": false,            // Whether the device is in a low battery state.
    ///   "needPassword": true,
    ///   "idle": false,                // Whether the device is idle.
    ///   "move": true,
    ///   "macAddress": "AA:BB:CC:DD:EE:FF",
    ///   "connectable": true
    /// ]
    /// ```
    func mk_mt_receiveDevice(_ deviceModel: [String: Any])
}

public extension MKMTSwiftCentralManagerScanDelegate {

    /// Starts scanning equipment.
    func mk_mt_startScan() {}

    /// Stops scanning equipment.
    func mk_mt_stopScan() {}
}

/// 设备存储数据代理（对应 OC `mk_mt_storageDataDelegate`）
public protocol MKMTSwiftStorageDataDelegate: AnyObject {
    func mk_mt_receiveStorageData(_ content: String)
}

/// 日志代理（对应 OC `mk_mt_centralManagerLogDelegate`）
public protocol MKMTSwiftCentralManagerLogDelegate: AnyObject {
    func mk_mt_receiveLog(_ deviceLog: String)
}

// MARK: - 错误构造

public enum MKMTSwiftError {

    /// 中心管理器错误（domain: com.moko.MPCentralManager）
    public static func centralManager(_ message: String) -> NSError {
        NSError(domain: "com.moko.MPCentralManager",
                code: -999,
                userInfo: ["errorInfo": message])
    }

    /// 通信任务超时错误（domain: com.moko.operationError）
    public static func operation(_ message: String) -> NSError {
        NSError(domain: "com.moko.operationError",
                code: -999,
                userInfo: ["errorInfo": message])
    }
}
