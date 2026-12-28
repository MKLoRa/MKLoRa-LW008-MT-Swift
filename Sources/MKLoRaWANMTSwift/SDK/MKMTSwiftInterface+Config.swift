//
//  MKMTSwiftInterface+Config.swift
//  MKLoRaWANMTSwiftSDK
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

/// 多帧指令（过滤的广播名称列表）每一帧的最大字节数
private let mtMaxDataLen = 100

// MARK: - 设备配置接口（对应 OC `MKMTInterface (MKMTConfig)`）

public extension MKMTSwiftInterface {

    // MARK: - Battery

    /// 配置LoRa低电判断条件:低电电压值
    /// - Parameters:
    ///   - threshold: 44~64
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configLowPowerLoRaVoltageThreshold(_ threshold: Int,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        if threshold < 44 || threshold > 64 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let commandString = "ed010101" + value
        configData(withTaskID: .configLowPowerLoRaVoltageThreshold,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置LoRa低电判断条件:最小采样间隔
    /// - Parameters:
    ///   - interval: 1~1440
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configLowPowerLoRaMinSampleInterval(_ interval: Int,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 1440 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed010202" + value
        configData(withTaskID: .configLowPowerLoRaMinSampleInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置LoRa低电判断条件:连续采样次数
    /// - Parameters:
    ///   - times: 1~100
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configLowPowerLoRaSampleTimes(_ times: Int,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 100 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed010301" + value
        configData(withTaskID: .configLowPowerLoRaSampleTimes,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置GPS低电判断条件:低电电压值
    /// - Parameters:
    ///   - threshold: 44~64
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configLowPowerGPSVoltageThreshold(_ threshold: Int,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        if threshold < 44 || threshold > 64 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let commandString = "ed010401" + value
        configData(withTaskID: .configLowPowerGPSVoltageThreshold,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置GPS低电判断条件:最小采样间隔
    /// - Parameters:
    ///   - interval: 1~1440
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configLowPowerGPSMinSampleInterval(_ interval: Int,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 1440 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed010502" + value
        configData(withTaskID: .configLowPowerGPSMinSampleInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置GPS低电判断条件:连续采样次数
    /// - Parameters:
    ///   - times: 1~100
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configLowPowerGPSSampleTimes(_ times: Int,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 100 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed010601" + value
        configData(withTaskID: .configLowPowerGPSSampleTimes,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 清除电池电量数据
    static func mt_batteryNewReset(sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .batteryNewReset,
                   data: "ed010700",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - System

    /// 关机
    static func mt_powerOff(sucBlock: @escaping () -> Void,
                            failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .powerOff,
                   data: "ed011000",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置设备重新入网
    static func mt_restartDevice(sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .restartDevice,
                   data: "ed011100",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 设备恢复出厂设置
    static func mt_factoryReset(sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .factoryReset,
                   data: "ed011200",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置时间戳
    /// - Parameters:
    ///   - timestamp: UTC
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configDeviceTime(_ timestamp: UInt,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        let value = String(format: "%1lx", timestamp)
        let commandString = "ed011304" + value
        configData(withTaskID: .configDeviceTime,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置时区
    /// - Parameters:
    ///   - timeZone: -24~28  (The time zone is in units of 30 minutes, UTC-12:00~UTC+14:00)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configTimeZone(_ timeZone: Int,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        if timeZone < -24 || timeZone > 28 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let zoneString = MKSwiftBleSDKAdopter.hexStringFromSignedNumber(timeZone)
        let commandString = "ed011401" + zoneString
        configData(withTaskID: .configTimeZone,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置工作模式
    /// - Parameters:
    ///   - deviceMode: deviceMode
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configWorkMode(_ deviceMode: MKMTSwiftDeviceMode,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        let value = MKMTSwiftSDKDataAdopter.fetchDeviceModeValue(deviceMode)
        let commandString = "ed011501" + value
        configData(withTaskID: .configWorkMode,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置指示灯开关状态
    /// - Parameters:
    ///   - settingsProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configIndicatorSettings(_ settingsProtocol: MKMTSwiftIndicatorSettingsProtocol,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        let value = MKMTSwiftSDKDataAdopter.parseIndicatorSettingsCommand(settingsProtocol)
        if !MKValidator.isValidString(value) {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed011601" + value
        configData(withTaskID: .configIndicatorSettings,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置设备心跳间隔
    /// - Parameters:
    ///   - interval: 300~86400
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configHeartbeatInterval(_ interval: Int,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        if interval < 300 || interval > 86400 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 4)
        let commandString = "ed011704" + value
        configData(withTaskID: .configHeartbeatInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置关机信息上报状态
    static func mt_configShutdownPayloadStatus(_ isOn: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01190101" : "ed01190100")
        configData(withTaskID: .configShutdownPayloadStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置离线定位功能开关状态
    static func mt_configOfflineFix(_ isOn: Bool,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed011a0101" : "ed011a0100")
        configData(withTaskID: .configOfflineFix,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置低电触发心跳开关状态
    static func mt_configLowPowerPayloadStatus(_ isOn: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed011b0101" : "ed011b0100")
        configData(withTaskID: .configLowPowerPayloadStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置低电百分比
    static func mt_configLowPowerPrompt(_ prompt: MKMTSwiftLowPowerPrompt,
                                        sucBlock: @escaping () -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed011c01" + MKSwiftBleSDKAdopter.fetchHexValue(UInt(prompt.rawValue), byteLen: 1)
        configData(withTaskID: .configLowPowerPrompt,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 清除电池电量数据
    static func mt_batteryReset(sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .batteryReset,
                   data: "ed012600",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置三轴功能开关
    static func mt_configAxisSwitchStatus(_ isOn: Bool,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01290101" : "ed01290100")
        configData(withTaskID: .configAxisSwitchStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 蓝牙相关参数

    /// 配置是否需要连接密码
    static func mt_configNeedPassword(_ need: Bool,
                                       sucBlock: @escaping () -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        let commandString = (need ? "ed01300101" : "ed01300100")
        configData(withTaskID: .configNeedPassword,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置连接密码
    /// - Parameters:
    ///   - password: 8 位 ascii 码
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configPassword(_ password: String,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        if !MKValidator.isValidString(password) || password.count != 8 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        var commandData = ""
        for char in password.utf16 {
            commandData += String(format: "%1lx", UInt(char))
        }
        let commandString = "ed013108" + commandData
        configData(withTaskID: .configPassword,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置蓝牙广播超时时间
    /// - Parameters:
    ///   - timeout: 1~60
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configBroadcastTimeout(_ timeout: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if timeout < 1 || timeout > 60 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 1)
        let commandString = "ed013201" + value
        configData(withTaskID: .configBroadcastTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置蓝牙TX Power
    static func mt_configTxPower(_ txPower: MKMTSwiftTxPower,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed013301" + MKMTSwiftSDKDataAdopter.fetchTxPower(txPower)
        configData(withTaskID: .configTxPower,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置蓝牙广播名称
    /// - Parameters:
    ///   - deviceName: 最多 16 个 ascii 字符
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configDeviceName(_ deviceName: String,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        if deviceName.count > 16 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        var tempString = ""
        for char in deviceName.utf16 {
            tempString += String(format: "%1lx", UInt(char))
        }
        var lenString = String(format: "%1lx", deviceName.count)
        if lenString.count == 1 {
            lenString = "0" + lenString
        }
        let commandString = "ed0134" + lenString + tempString
        configData(withTaskID: .configDeviceName,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 模式相关参数

    /// 配置定期模式定位策略
    static func mt_configPeriodicModePositioningStrategy(_ strategy: MKMTSwiftPositioningStrategy,
                                                         sucBlock: @escaping () -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKMTSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        let commandString = "ed014001" + strategyString
        configData(withTaskID: .configPeriodicModePositioningStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置定期模式上报间隔
    /// - Parameters:
    ///   - interval: 30~86400
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configPeriodicModeReportInterval(_ interval: Int,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        if interval < 30 || interval > 86400 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 4)
        let commandString = "ed014104" + value
        configData(withTaskID: .configPeriodicModeReportInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置定时模式定位策略
    static func mt_configTimingModePositioningStrategy(_ strategy: MKMTSwiftPositioningStrategy,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKMTSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        let commandString = "ed014201" + strategyString
        configData(withTaskID: .configTimingModePositioningStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置定时模式时间点
    static func mt_configTimingModeReportingTimePoint(_ dataList: [MKMTSwiftTimingModeReportingTimePointProtocol],
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let dataString = MKMTSwiftSDKDataAdopter.fetchTimingModeReportingTimePoint(dataList)
        if !MKValidator.isValidString(dataString) {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed0143" + dataString
        configData(withTaskID: .configTimingModeReportingTimePoint,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动模式事件
    static func mt_configMotionModeEvents(_ protocol: MKMTSwiftMotionModeEventsProtocol,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        let notifyEventOnStartValue = (`protocol`.notifyEventOnStart ? "1" : "0")
        let fixOnStartValue = (`protocol`.fixOnStart ? "1" : "0")
        let notifyEventInTripValue = (`protocol`.notifyEventInTrip ? "1" : "0")
        let fixInTripValue = (`protocol`.fixInTrip ? "1" : "0")
        let notifyEventOnEndValue = (`protocol`.notifyEventOnEnd ? "1" : "0")
        let fixOnEndValue = (`protocol`.fixOnEnd ? "1" : "0")
        let resultValue = "00" + fixOnEndValue + notifyEventOnEndValue + fixInTripValue
            + notifyEventInTripValue + fixOnStartValue + notifyEventOnStartValue
        let cmdValue = MKSwiftBleSDKAdopter.getHexByBinary(resultValue)
        let commandString = "ed014401" + cmdValue
        configData(withTaskID: .configMotionModeEvents,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动开始定位上报次数
    /// - Parameters:
    ///   - number: 1~255
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configMotionModeNumberOfFixOnStart(_ number: Int,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        if number < 1 || number > 255 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(number), byteLen: 1)
        let commandString = "ed014501" + value
        configData(withTaskID: .configMotionModeNumberOfFixOnStart,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动开始定位策略
    static func mt_configMotionModePosStrategyOnStart(_ strategy: MKMTSwiftPositioningStrategy,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKMTSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        let commandString = "ed014601" + strategyString
        configData(withTaskID: .configMotionModePosStrategyOnStart,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动中定位间隔
    /// - Parameters:
    ///   - interval: 10~86400
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configMotionModeReportIntervalInTrip(_ interval: Int,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        if interval < 10 || interval > 86400 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 4)
        let commandString = "ed014704" + value
        configData(withTaskID: .configMotionModeReportIntervalInTrip,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动中定位策略
    static func mt_configMotionModePosStrategyInTrip(_ strategy: MKMTSwiftPositioningStrategy,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKMTSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        let commandString = "ed014801" + strategyString
        configData(withTaskID: .configMotionModePosStrategyInTrip,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动结束判断时间
    /// - Parameters:
    ///   - time: 3~180
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configMotionModeTripEndTimeout(_ time: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        if time < 3 || time > 180 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(time), byteLen: 1)
        let commandString = "ed014901" + value
        configData(withTaskID: .configMotionModeTripEndTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动结束定位次数
    /// - Parameters:
    ///   - number: 1~255
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configMotionModeNumberOfFixOnEnd(_ number: Int,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        if number < 1 || number > 255 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(number), byteLen: 1)
        let commandString = "ed014a01" + value
        configData(withTaskID: .configMotionModeNumberOfFixOnEnd,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动结束定位间隔
    /// - Parameters:
    ///   - interval: 10~300
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configMotionModeReportIntervalOnEnd(_ interval: Int,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        if interval < 10 || interval > 300 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed014b02" + value
        configData(withTaskID: .configMotionModeReportIntervalOnEnd,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动结束定位策略
    static func mt_configMotionModePosStrategyOnEnd(_ strategy: MKMTSwiftPositioningStrategy,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKMTSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        let commandString = "ed014c01" + strategyString
        configData(withTaskID: .configMotionModePosStrategyOnEnd,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 定位参数

    /// 配置WIFI定位数据格式
    static func mt_configWifiDataType(_ dataType: MKMTSwiftDataFormat,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        let type = MKMTSwiftSDKDataAdopter.fetchDataFormatString(dataType)
        let commandString = "ed015001" + type
        configData(withTaskID: .configWifiDataType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置WIFI扫描超时时间
    /// - Parameters:
    ///   - interval: 1~4
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configWifiPositioningTimeout(_ interval: Int,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 4 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed015101" + value
        configData(withTaskID: .configWifiPositioningTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置WIFI定位成功BSSID数量
    /// - Parameters:
    ///   - number: 1~5
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configWifiNumberOfBSSID(_ number: Int,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        if number < 1 || number > 5 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(number), byteLen: 1)
        let commandString = "ed015201" + value
        configData(withTaskID: .configWifiNumberOfBSSID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置蓝牙定位超时时间
    /// - Parameters:
    ///   - timeout: 1~10
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configBlePositioningTimeout(_ timeout: Int,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        if timeout < 1 || timeout > 10 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 1)
        let commandString = "ed015301" + value
        configData(withTaskID: .configBlePositioningTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置蓝牙定位mac数量
    /// - Parameters:
    ///   - number: 1~5
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configBlePositioningNumberOfMac(_ number: Int,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        if number < 1 || number > 5 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(number), byteLen: 1)
        let commandString = "ed015401" + value
        configData(withTaskID: .configBlePositioningNumberOfMac,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置rssi过滤规则
    /// - Parameters:
    ///   - rssi: -127~0
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configRssiFilterValue(_ rssi: Int,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        if rssi < -127 || rssi > 0 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let rssiValue = MKSwiftBleSDKAdopter.hexStringFromSignedNumber(rssi)
        let commandString = "ed015501" + rssiValue
        configData(withTaskID: .configRssiFilterValue,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置蓝牙扫描PHY选择
    static func mt_configScanningPHYType(_ mode: MKMTSwiftPHYMode,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        let type = MKMTSwiftSDKDataAdopter.fetchPHYTypeString(mode)
        let commandString = "ed015601" + type
        configData(withTaskID: .configScanningPHYType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置广播内容过滤逻辑
    static func mt_configFilterRelationship(_ relationship: MKMTSwiftFilterRelationship,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(relationship.rawValue), byteLen: 1)
        let commandString = "ed015701" + value
        configData(withTaskID: .configFilterRelationship,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置精准过滤MAC开关
    static func mt_configFilterByMacPreciseMatch(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01580101" : "ed01580100")
        configData(withTaskID: .configFilterByMacPreciseMatch,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置反向过滤MAC开关
    static func mt_configFilterByMacReverseFilter(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01590101" : "ed01590100")
        configData(withTaskID: .configFilterByMacReverseFilter,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置MAC过滤规则
    /// - Parameters:
    ///   - macList: mac 列表，最多 10 个
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configFilterMACAddressList(_ macList: [String],
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        if macList.count > 10 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        var macString = ""
        if !macList.isEmpty {
            for mac in macList {
                if (mac.count % 2 != 0) || !MKValidator.isValidString(mac) || mac.count > 12
                    || !MKSwiftBleSDKAdopter.checkHexCharacter(mac) {
                    failedBlock(MKMTSwiftError.operation("Params error"))
                    return
                }
                let tempLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(mac.count / 2), byteLen: 1)
                macString += (tempLen + mac)
            }
        }
        let dataLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(macString.count / 2), byteLen: 1)
        let commandString = "ed015a" + dataLen + macString
        configData(withTaskID: .configFilterMACAddressList,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置精准过滤Adv Name开关
    static func mt_configFilterByAdvNamePreciseMatch(_ isOn: Bool,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed015b0101" : "ed015b0100")
        configData(withTaskID: .configFilterByAdvNamePreciseMatch,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置反向过滤Adv Name开关
    static func mt_configFilterByAdvNameReverseFilter(_ isOn: Bool,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed015c0101" : "ed015c0100")
        configData(withTaskID: .configFilterByAdvNameReverseFilter,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置Adv Name过滤规则（分包协议，多帧下发）
    /// - Parameters:
    ///   - nameList: name 列表，最多 10 个，每个最多 20 个 ascii 字符
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configFilterAdvNameList(_ nameList: [String],
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if nameList.count > 10 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        if nameList.isEmpty {
            // 无列表
            configData(withTaskID: .configFilterAdvNameList,
                       data: "ee015d010000",
                       sucBlock: sucBlock,
                       failedBlock: failedBlock)
            return
        }
        var nameString = ""
        for name in nameList {
            if !MKValidator.isValidString(name) || name.count > 20
                || !MKSwiftBleSDKAdopter.asciiString(name) {
                failedBlock(MKMTSwiftError.operation("Params error"))
                return
            }
            var nameAscii = ""
            for char in name.utf16 {
                nameAscii += String(format: "%1lx", UInt(char))
            }
            let tempLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(nameAscii.count / 2), byteLen: 1)
            nameString += (tempLen + nameAscii)
        }
        let totalLen = nameString.count / 2
        var totalNum = totalLen / mtMaxDataLen
        if totalLen % mtMaxDataLen != 0 {
            totalNum += 1
        }
        var commandList: [String] = []
        for i in 0..<totalNum {
            let tempString: String
            if i == totalNum - 1 {
                // 最后一帧
                tempString = String(nameString.dropFirst(i * 2 * mtMaxDataLen))
            } else {
                tempString = (nameString as NSString).substring(with: NSRange(location: i * 2 * mtMaxDataLen,
                                                                             length: 2 * mtMaxDataLen))
            }
            commandList.append(tempString)
        }
        let totalNumberHex = MKSwiftBleSDKAdopter.fetchHexValue(UInt(totalNum), byteLen: 1)
        // 分帧下发，每 50ms 发送一帧，全部发送完成后等待设备的最终应答
        let queue = DispatchQueue(label: "mk_mt_filterAdvNameListQueue")
        for (commandIndex, tempCommandString) in commandList.enumerated() {
            queue.asyncAfter(deadline: .now() + .milliseconds(50 * commandIndex)) {
                guard let characteristic = MKMTSwiftCentralManager.shared.peripheral()?.mt_custom else {
                    return
                }
                let indexHex = MKSwiftBleSDKAdopter.fetchHexValue(UInt(commandIndex), byteLen: 1)
                let totalLenHex = MKSwiftBleSDKAdopter.fetchHexValue(UInt(tempCommandString.count / 2), byteLen: 1)
                let commandString = "ee015d" + totalNumberHex + indexHex + totalLenHex + tempCommandString
                MKSwiftBleBaseCentralManager.shared.sendDataToPeripheral(commandString,
                                                                         characteristic: characteristic,
                                                                         type: .withResponse)
            }
        }
        queue.asyncAfter(deadline: .now() + .milliseconds(50 * commandList.count)) {
            let operation = MKMTSwiftOperation(operationID: .configFilterAdvNameList, commandBlock: {
            }, completeBlock: { _, returnData in
                let resultDic = returnData as? [String: Any]
                let success = (resultDic?["success"] as? Bool)
                    ?? ((resultDic?["success"] as? NSNumber)?.boolValue ?? false)
                if !success {
                    failedBlock(MKMTSwiftError.operation("Set params error"))
                    return
                }
                sucBlock()
            })
            MKMTSwiftCentralManager.shared.addOperation(operation)
        }
    }

    /// 配置iBeacon类型过滤开关
    static func mt_configFilterByBeaconStatus(_ isOn: Bool,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed015f0101" : "ed015f0100")
        configData(withTaskID: .configFilterByBeaconStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置iBeacon类型过滤的Major范围
    static func mt_configFilterByBeaconMajor(_ isOn: Bool,
                                             minValue: Int,
                                             maxValue: Int,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        if isOn && (minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535) {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed016005" + (isOn ? "01" : "00") + minString + maxString
        configData(withTaskID: .configFilterByBeaconMajor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置iBeacon类型过滤的Minor范围
    static func mt_configFilterByBeaconMinor(_ isOn: Bool,
                                             minValue: Int,
                                             maxValue: Int,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        if isOn && (minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535) {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed016105" + (isOn ? "01" : "00") + minString + maxString
        configData(withTaskID: .configFilterByBeaconMinor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置iBeacon类型过滤的UUID
    /// - Parameters:
    ///   - uuid: 最多 32 个 hex 字符
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configFilterByBeaconUUID(_ uuid: String,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if uuid.count > 32 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        if MKValidator.isValidString(uuid) {
            if !MKSwiftBleSDKAdopter.checkHexCharacter(uuid) || uuid.count % 2 != 0 {
                failedBlock(MKMTSwiftError.operation("Params error"))
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(uuid.count / 2), byteLen: 1)
        let commandString = "ed0162" + lenString + uuid
        configData(withTaskID: .configFilterByBeaconUUID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置BXP-iBeacon类型过滤开关
    static func mt_configFilterByBXPBeaconStatus(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01630101" : "ed01630100")
        configData(withTaskID: .configFilterByBXPBeaconStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置BXP-iBeacon类型过滤的Major范围
    static func mt_configFilterByBXPBeaconMajor(_ isOn: Bool,
                                                minValue: Int,
                                                maxValue: Int,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        if isOn && (minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535) {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed016405" + (isOn ? "01" : "00") + minString + maxString
        configData(withTaskID: .configFilterByBXPBeaconMajor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置BXP-iBeacon类型过滤的Minor范围
    static func mt_configFilterByBXPBeaconMinor(_ isOn: Bool,
                                                minValue: Int,
                                                maxValue: Int,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        if isOn && (minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535) {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed016505" + (isOn ? "01" : "00") + minString + maxString
        configData(withTaskID: .configFilterByBXPBeaconMinor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置BXP-iBeacon类型过滤的UUID
    /// - Parameters:
    ///   - uuid: 最多 32 个 hex 字符
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configFilterByBXPBeaconUUID(_ uuid: String,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        if uuid.count > 32 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        if MKValidator.isValidString(uuid) {
            if !MKSwiftBleSDKAdopter.checkHexCharacter(uuid) || uuid.count % 2 != 0 {
                failedBlock(MKMTSwiftError.operation("Params error"))
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(uuid.count / 2), byteLen: 1)
        let commandString = "ed0166" + lenString + uuid
        configData(withTaskID: .configFilterByBXPBeaconUUID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置BXP-TagID类型过滤开关
    static func mt_configFilterByBXPTagIDStatus(_ isOn: Bool,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01670101" : "ed01670100")
        configData(withTaskID: .configFilterByBXPTagIDStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置BXP-TagID类型精准过滤Tag-ID开关
    static func mt_configPreciseMatchTagIDStatus(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01680101" : "ed01680100")
        configData(withTaskID: .configPreciseMatchTagIDStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置BXP-TagID类型反向过滤Tag-ID开关
    static func mt_configReverseFilterTagIDStatus(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01690101" : "ed01690100")
        configData(withTaskID: .configReverseFilterTagIDStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置BXP-TagID过滤规则
    /// - Parameters:
    ///   - tagIDList: tagID 列表，最多 10 个
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configFilterBXPTagIDList(_ tagIDList: [String],
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if tagIDList.count > 10 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        var tagIDString = ""
        if !tagIDList.isEmpty {
            for tagID in tagIDList {
                if (tagID.count % 2 != 0) || !MKValidator.isValidString(tagID) || tagID.count > 12
                    || !MKSwiftBleSDKAdopter.checkHexCharacter(tagID) {
                    failedBlock(MKMTSwiftError.operation("Params error"))
                    return
                }
                let tempLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(tagID.count / 2), byteLen: 1)
                tagIDString += (tempLen + tagID)
            }
        }
        let dataLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(tagIDString.count / 2), byteLen: 1)
        let commandString = "ed016a" + dataLen + tagIDString
        configData(withTaskID: .configFilterBXPTagIDList,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置UID类型过滤的开关状态
    static func mt_configFilterByUIDStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed016b0101" : "ed016b0100")
        configData(withTaskID: .configFilterByUIDStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置UID类型过滤的Namespace ID
    /// - Parameters:
    ///   - namespaceID: 最多 20 个 hex 字符
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configFilterByUIDNamespaceID(_ namespaceID: String,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        if namespaceID.count > 20 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        if MKValidator.isValidString(namespaceID) {
            if !MKSwiftBleSDKAdopter.checkHexCharacter(namespaceID) || namespaceID.count % 2 != 0 {
                failedBlock(MKMTSwiftError.operation("Params error"))
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(namespaceID.count / 2), byteLen: 1)
        let commandString = "ed016c" + lenString + namespaceID
        configData(withTaskID: .configFilterByUIDNamespaceID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置UID类型过滤的Instance ID
    /// - Parameters:
    ///   - instanceID: 最多 12 个 hex 字符
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configFilterByUIDInstanceID(_ instanceID: String,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        if instanceID.count > 12 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        if MKValidator.isValidString(instanceID) {
            if !MKSwiftBleSDKAdopter.checkHexCharacter(instanceID) || instanceID.count % 2 != 0 {
                failedBlock(MKMTSwiftError.operation("Params error"))
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(instanceID.count / 2), byteLen: 1)
        let commandString = "ed016d" + lenString + instanceID
        configData(withTaskID: .configFilterByUIDInstanceID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置URL类型过滤的开关状态
    static func mt_configFilterByURLStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed016e0101" : "ed016e0100")
        configData(withTaskID: .configFilterByURLStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置URL类型过滤的内容
    /// - Parameters:
    ///   - content: 最多 100 个 ascii 字符
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configFilterByURLContent(_ content: String,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if content.count > 100 || !MKSwiftBleSDKAdopter.asciiString(content) {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        if content.count == 0 {
            configData(withTaskID: .configFilterByURLContent,
                       data: "ed016f00",
                       sucBlock: sucBlock,
                       failedBlock: failedBlock)
            return
        }
        var tempString = ""
        for char in content.utf16 {
            tempString += String(format: "%1lx", UInt(char))
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(content.count), byteLen: 1)
        let commandString = "ed016f" + lenString + tempString
        configData(withTaskID: .configFilterByURLContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置TLM过滤开关
    static func mt_configFilterByTLMStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01700101" : "ed01700100")
        configData(withTaskID: .configFilterByTLMStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置TLM过滤数据类型
    static func mt_configFilterByTLMVersion(_ version: MKMTSwiftFilterByTLMVersion,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        var versionString = "00"
        if version == .version0 {
            versionString = "01"
        } else if version == .version1 {
            versionString = "02"
        }
        let commandString = "ed017101" + versionString
        configData(withTaskID: .configFilterByTLMVersion,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置BeaconX Pro-ACC设备过滤开关
    static func mt_configBXPAccFilterStatus(_ isOn: Bool,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01720101" : "ed01720100")
        configData(withTaskID: .configBXPAccFilterStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置BeaconX Pro-TH设备过滤开关
    static func mt_configBXPTHFilterStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01730101" : "ed01730100")
        configData(withTaskID: .configBXPTHFilterStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置Other过滤关系开关
    static func mt_configFilterByOtherStatus(_ isOn: Bool,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01740101" : "ed01740100")
        configData(withTaskID: .configFilterByOtherStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置Other过滤条件逻辑关系
    static func mt_configFilterByOtherRelationship(_ relationship: MKMTSwiftFilterByOther,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        let type = MKMTSwiftSDKDataAdopter.parseOtherRelationshipToCmd(relationship)
        let commandString = "ed017501" + type
        configData(withTaskID: .configFilterByOtherRelationship,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置Other过滤条件列表
    /// - Parameters:
    ///   - conditions: 最多 3 个条件
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configFilterByOtherConditions(_ conditions: [MKMTSwiftBLEFilterRawDataProtocol],
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        if conditions.count > 3 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        var dataContent = ""
        for rawFilter in conditions {
            if !MKMTSwiftSDKDataAdopter.isConfirmRawFilterProtocol(rawFilter) {
                failedBlock(MKMTSwiftError.operation("Params error"))
                return
            }
            let start = MKSwiftBleSDKAdopter.fetchHexValue(UInt(rawFilter.minIndex), byteLen: 1)
            let end = MKSwiftBleSDKAdopter.fetchHexValue(UInt(rawFilter.maxIndex), byteLen: 1)
            let content = rawFilter.dataType + start + end + rawFilter.rawData
            let tempLenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(content.count / 2), byteLen: 1)
            dataContent += (tempLenString + content)
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(dataContent.count / 2), byteLen: 1)
        let commandString = "ed0176" + lenString + dataContent
        configData(withTaskID: .configFilterByOtherConditions,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置GPS定位超时时间(L76C)
    /// - Parameters:
    ///   - timeout: 60~600
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configLCPositioningTimeout(_ timeout: Int,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        if timeout < 60 || timeout > 600 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 2)
        let commandString = "ed017702" + value
        configData(withTaskID: .configLCPositioningTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置PDOP(L76C)
    /// - Parameters:
    ///   - pdop: 25~100
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configLCPDOP(_ pdop: Int,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if pdop < 25 || pdop > 100 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(pdop), byteLen: 1)
        let commandString = "ed017801" + value
        configData(withTaskID: .configLCPDOP,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置GPS极限上传模式(L76C)
    static func mt_configLCGpsExtrmeModeStatus(_ isOn: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01790101" : "ed01790100")
        configData(withTaskID: .configLCGpsExtrmeModeStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置GPS定位超时时间(LR1110)
    /// - Parameters:
    ///   - timeout: 1~5
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configLRPositioningTimeout(_ timeout: Int,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        if timeout < 1 || timeout > 5 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 1)
        let commandString = "ed017a01" + value
        configData(withTaskID: .configLRPositioningTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置GPS搜星数量(LR1110)
    /// - Parameters:
    ///   - threshold: 4~10
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configLRStatelliteThreshold(_ threshold: Int,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        if threshold < 4 || threshold > 10 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let commandString = "ed017b01" + value
        configData(withTaskID: .configLRStatelliteThreshold,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置GPS定位数据格式(LR1110)
    static func mt_configLRGPSDataType(_ format: MKMTSwiftDataFormat,
                                       sucBlock: @escaping () -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        let type = MKMTSwiftSDKDataAdopter.fetchDataFormatString(format)
        let commandString = "ed017c01" + type
        configData(withTaskID: .configLRGPSDataType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置GPS定位星座(LR1110)
    static func mt_configLRPositioningSystem(_ system: MKMTSwiftPositioningSystem,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        let type = MKMTSwiftSDKDataAdopter.fetchLRPositioningSystemString(system)
        let commandString = "ed017d01" + type
        configData(withTaskID: .configLRPositioningSystem,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置定位方式选择(LR1110)
    static func mt_configLRAutonomousAiding(_ aiding: Bool,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        let commandString = (aiding ? "ed017e0100" : "ed017e0101")
        configData(withTaskID: .configLRAutonomousAiding,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置辅助定位经纬度(LR1110)
    /// - Parameters:
    ///   - latitude: -9000000~9000000
    ///   - longitude: -18000000~18000000
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configLRLatitude(_ latitude: Int,
                                    longitude: Int,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        if latitude < -9000000 || latitude > 9000000 || longitude < -18000000 || longitude > 18000000 {
            return
        }

        let latitudeString = String(format: "%08x", UInt32(bitPattern: Int32(latitude)))
        let longitudeString = String(format: "%08x", UInt32(bitPattern: Int32(longitude)))
        let commandString = "ed017f08" + latitudeString + longitudeString
        configData(withTaskID: .configLRLatitudeLongitude,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置星历开始更新事件开关(LR1110)
    static func mt_configLRNotifyOnEphemerisStartStatus(_ isOn: Bool,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01800101" : "ed01800100")
        configData(withTaskID: .configLRNotifyOnEphemerisStartStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置星历结束更新事件开关(LR1110)
    static func mt_configLRNotifyOnEphemerisEndStatus(_ isOn: Bool,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01810101" : "ed01810100")
        configData(withTaskID: .configLRNotifyOnEphemerisEndStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置BXP-DeviceInfo过滤开关
    static func mt_configFilterByBXPDeviceInfoStatus(_ isOn: Bool,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01820101" : "ed01820100")
        configData(withTaskID: .configFilterByBXPDeviceInfoStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置BXP-Button过滤开关
    static func mt_configFilterByBXPButtonStatus(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01830101" : "ed01830100")
        configData(withTaskID: .configFilterByBXPButtonStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置BXP-Button类型过滤内容
    static func mt_configFilterByBXPButtonAlarmStatus(_ singlePress: Bool,
                                                      doublePress: Bool,
                                                      longPress: Bool,
                                                      abnormalInactivity: Bool,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed018404" + (singlePress ? "01" : "00") + (doublePress ? "01" : "00")
            + (longPress ? "01" : "00") + (abnormalInactivity ? "01" : "00")
        configData(withTaskID: .configFilterByBXPButtonAlarmStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置蓝牙定位机制
    static func mt_configBluetoothFixMechanism(_ priority: MKMTSwiftBluetoothFixMechanism,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let type = MKMTSwiftSDKDataAdopter.fetchBluetoothFixMechanismString(priority)
        let commandString = "ed018501" + type
        configData(withTaskID: .configBluetoothFixMechanism,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 设备lorawan信息设置

    /// 配置LoRaWAN的region
    static func mt_configRegion(_ region: MKMTSwiftLoRaWANRegion,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed019101" + MKMTSwiftSDKDataAdopter.lorawanRegionString(region)
        configData(withTaskID: .configRegion,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置LoRaWAN的入网类型
    static func mt_configModem(_ modem: MKMTSwiftLoRaWANModem,
                               sucBlock: @escaping () -> Void,
                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (modem == .abp) ? "ed01920101" : "ed01920102"
        configData(withTaskID: .configModem,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置LoRaWAN的devEUI
    static func mt_configDEVEUI(_ devEUI: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if !MKValidator.isValidString(devEUI) || devEUI.count != 16
            || !MKSwiftBleSDKAdopter.checkHexCharacter(devEUI) {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed019308" + devEUI
        configData(withTaskID: .configDEVEUI,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置LoRaWAN的appEUI
    static func mt_configAPPEUI(_ appEUI: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if !MKValidator.isValidString(appEUI) || appEUI.count != 16
            || !MKSwiftBleSDKAdopter.checkHexCharacter(appEUI) {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed019408" + appEUI
        configData(withTaskID: .configAPPEUI,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置LoRaWAN的appKey
    static func mt_configAPPKEY(_ appKey: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if !MKValidator.isValidString(appKey) || appKey.count != 32
            || !MKSwiftBleSDKAdopter.checkHexCharacter(appKey) {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed019510" + appKey
        configData(withTaskID: .configAPPKEY,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置LoRaWAN的DevAddr
    static func mt_configDEVADDR(_ devAddr: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if !MKValidator.isValidString(devAddr) || devAddr.count != 8
            || !MKSwiftBleSDKAdopter.checkHexCharacter(devAddr) {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed019604" + devAddr
        configData(withTaskID: .configDEVADDR,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置LoRaWAN的APPSKEY
    static func mt_configAPPSKEY(_ appSkey: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if !MKValidator.isValidString(appSkey) || appSkey.count != 32
            || !MKSwiftBleSDKAdopter.checkHexCharacter(appSkey) {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed019710" + appSkey
        configData(withTaskID: .configAPPSKEY,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置LoRaWAN的NwkSKey
    static func mt_configNWKSKEY(_ nwkSkey: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if !MKValidator.isValidString(nwkSkey) || nwkSkey.count != 32
            || !MKSwiftBleSDKAdopter.checkHexCharacter(nwkSkey) {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed019810" + nwkSkey
        configData(withTaskID: .configNWKSKEY,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置LoRaWAN的message type
    static func mt_configMessageType(_ messageType: MKMTSwiftLoRaWANMessageType,
                                     sucBlock: @escaping () -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        let commandString = (messageType == .unconfirmMessage) ? "ed01990100" : "ed01990101"
        configData(withTaskID: .configMessageType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置LoRaWAN的CH值
    static func mt_configCHL(_ chlValue: Int,
                             CHH chhValue: Int,
                             sucBlock: @escaping () -> Void,
                             failedBlock: @escaping (Error) -> Void) {
        if chlValue < 0 || chlValue > 95 || chhValue < chlValue || chhValue > 95 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let lowValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(chlValue), byteLen: 1)
        let highValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(chhValue), byteLen: 1)
        let commandString = "ed019a02" + lowValue + highValue
        configData(withTaskID: .configCHValue,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置LoRaWAN的DR值
    static func mt_configDR(_ drValue: Int,
                            sucBlock: @escaping () -> Void,
                            failedBlock: @escaping (Error) -> Void) {
        if drValue < 0 || drValue > 5 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(drValue), byteLen: 1)
        let commandString = "ed019b01" + value
        configData(withTaskID: .configDRValue,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置LoRaWAN数据发送策略
    static func mt_configUplinkStrategy(_ isOn: Bool,
                                        transmissions: Int,
                                        DRL: Int,
                                        DRH: Int,
                                        sucBlock: @escaping () -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        if !isOn && (DRL < 0 || DRL > 6 || DRH < DRL || DRH > 6 || transmissions < 1 || transmissions > 2) {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }

        let lowValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(DRL), byteLen: 1)
        let highValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(DRH), byteLen: 1)
        let transmissionsValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(transmissions), byteLen: 1)
        let commandString = "ed019c04" + (isOn ? "01" : "00") + transmissionsValue + lowValue + highValue
        configData(withTaskID: .configUplinkStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置LoRaWAN的duty cycle
    static func mt_configDutyCycleStatus(_ isOn: Bool,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed019d0101" : "ed019d0100")
        configData(withTaskID: .configDutyCycleStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置LoRaWAN的同步指令间隔
    /// - Parameters:
    ///   - interval: 0~255
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configTimeSyncInterval(_ interval: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if interval < 0 || interval > 255 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed019e01" + value
        configData(withTaskID: .configTimeSyncInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置LoRaWAN的LinkCheckReq间隔
    /// - Parameters:
    ///   - interval: 0~255
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configLorawanNetworkCheckInterval(_ interval: Int,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        if interval < 0 || interval > 255 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed019f01" + value
        configData(withTaskID: .configNetworkCheckInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置ADR_ACK_LIMIT
    /// - Parameters:
    ///   - value: 1~255
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configLorawanADRACKLimit(_ value: Int,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if value < 1 || value > 255 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(value), byteLen: 1)
        let commandString = "ed01a001" + valueString
        configData(withTaskID: .configLorawanADRACKLimit,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置ADR_ACK_DELAY
    /// - Parameters:
    ///   - value: 1~255
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configLorawanADRACKDelay(_ value: Int,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if value < 1 || value > 255 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(value), byteLen: 1)
        let commandString = "ed01a101" + valueString
        configData(withTaskID: .configLorawanADRACKDelay,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置LoRaWAN的重传次数
    /// - Parameters:
    ///   - times: 1~4
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configLorawanMaxRetransmissionTimes(_ times: Int,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01a201" + value
        configData(withTaskID: .configMaxRetransmissionTimes,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 辅助功能

    /// 配置下行请求定位策略
    static func mt_configDownlinkPositioningStrategy(_ strategy: MKMTSwiftPositioningStrategy,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKMTSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        let commandString = "ed01b001" + strategyString
        configData(withTaskID: .configDownlinkPositioningStrategyy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置三轴唤醒条件
    /// - Parameters:
    ///   - threshold: 1~20
    ///   - duration: 1~10
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configThreeAxisWakeupConditions(_ threshold: Int,
                                                   duration: Int,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        if threshold < 1 || threshold > 20 || duration < 1 || duration > 10 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let thresholdString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let durationString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(duration), byteLen: 1)
        let commandString = "ed01b102" + thresholdString + durationString
        configData(withTaskID: .configThreeAxisWakeupConditions,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动检测判断
    /// - Parameters:
    ///   - threshold: 10~250
    ///   - duration: 1~50
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configThreeAxisMotionParameters(_ threshold: Int,
                                                   duration: Int,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        if threshold < 10 || threshold > 250 || duration < 1 || duration > 50 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let thresholdString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let durationString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(duration), byteLen: 1)
        let commandString = "ed01b202" + thresholdString + durationString
        configData(withTaskID: .configThreeAxisMotionParameters,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置震动检测使能
    static func mt_configShockDetectionStatus(_ isOn: Bool,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01b30101" : "ed01b30100")
        configData(withTaskID: .configShockDetectionStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置震动检测阈值
    /// - Parameters:
    ///   - threshold: 10~255
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configShockThresholds(_ threshold: Int,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        if threshold < 10 || threshold > 255 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let thresholdString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let commandString = "ed01b401" + thresholdString
        configData(withTaskID: .configShockThresholds,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置震动上发间隔
    /// - Parameters:
    ///   - interval: 3~255
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configShockDetectionReportInterval(_ interval: Int,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        if interval < 3 || interval > 255 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let intervalString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed01b501" + intervalString
        configData(withTaskID: .configShockDetectionReportInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置震动次数判断间隔
    /// - Parameters:
    ///   - interval: 1~20
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configShockTimeout(_ interval: Int,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 20 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let intervalString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed01b601" + intervalString
        configData(withTaskID: .configShockTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置闲置功能使能
    static func mt_configManDownDetectionStatus(_ isOn: Bool,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01b70101" : "ed01b70100")
        configData(withTaskID: .configManDownDetectionStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置闲置超时时间
    /// - Parameters:
    ///   - interval: 1~8760
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configIdleDetectionTimeout(_ interval: Int,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 8760 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let intervalString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01b802" + intervalString
        configData(withTaskID: .configIdleDetectionTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 闲置状态清除
    static func mt_configIdleStutasReset(sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .configIdleStutasReset,
                   data: "ed01b900",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置活动记录使能
    static func mt_configActiveStateCountStatus(_ isOn: Bool,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01ba0101" : "ed01ba0100")
        configData(withTaskID: .configActiveStateCountStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置活动判定间隔
    /// - Parameters:
    ///   - interval: 1~86400
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_configActiveStateTimeout(_ interval: Int,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 86400 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let intervalString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 4)
        let commandString = "ed01bb04" + intervalString
        configData(withTaskID: .configActiveStateTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 存储数据协议

    /// 读取多少天本地存储的数据
    /// - Parameters:
    ///   - days: 1~65535
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func mt_readNumberOfDaysStoredData(_ days: Int,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        if days < 1 || days > 65535 {
            failedBlock(MKMTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(days), byteLen: 2)
        let commandString = "ed01c002" + value
        configData(withTaskID: .readNumberOfDaysStoredData,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 清除存储的所有数据
    static func mt_clearAllDatas(sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .clearAllDatas,
                   data: "ed01c100",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 暂停/恢复数据传输
    static func mt_pauseSendLocalData(_ pause: Bool,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = (pause ? "ed01c20100" : "ed01c20101")
        configData(withTaskID: .pauseSendLocalData,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - Private method

    static func configData(withTaskID taskID: MKMTSwiftTaskOperationID,
                           data: String,
                           sucBlock: (() -> Void)?,
                           failedBlock: @escaping (Error) -> Void) {
        let characteristic = MKMTSwiftCentralManager.shared.peripheral()?.mt_custom
        MKMTSwiftCentralManager.shared.addTaskWithTaskID(taskID,
                                                         characteristic: characteristic,
                                                         commandData: data,
                                                         successBlock: { returnData in
            let result = returnData["result"] as? [String: Any]
            let success = (result?["success"] as? Bool)
                ?? ((result?["success"] as? NSNumber)?.boolValue ?? false)
            if !success {
                failedBlock(MKMTSwiftError.operation("Set params error"))
                return
            }
            sucBlock?()
        }, failureBlock: failedBlock)
    }
}
