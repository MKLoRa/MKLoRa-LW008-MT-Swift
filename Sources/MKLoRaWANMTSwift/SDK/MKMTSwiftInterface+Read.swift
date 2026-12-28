//
//  MKMTSwiftInterface+Read.swift
//  MKLoRaWANMTSwiftSDK
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

// MARK: - 读取接口（对应 OC `MKMTInterface`）

public extension MKMTSwiftInterface {

    /// mt_readDeviceModel
    static func mt_readDeviceModel(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        MKMTSwiftCentralManager.shared.addReadTaskWithTaskID(.readDeviceModel,
                                                             characteristic: MKMTSwiftCentralManager.shared.peripheral()?.mt_deviceModel,
                                                             successBlock: sucBlock,
                                                             failureBlock: failedBlock)
    }

    /// mt_readFirmware
    static func mt_readFirmware(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        MKMTSwiftCentralManager.shared.addReadTaskWithTaskID(.readFirmware,
                                                             characteristic: MKMTSwiftCentralManager.shared.peripheral()?.mt_firmware,
                                                             successBlock: sucBlock,
                                                             failureBlock: failedBlock)
    }

    /// mt_readHardware
    static func mt_readHardware(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        MKMTSwiftCentralManager.shared.addReadTaskWithTaskID(.readHardware,
                                                             characteristic: MKMTSwiftCentralManager.shared.peripheral()?.mt_hardware,
                                                             successBlock: sucBlock,
                                                             failureBlock: failedBlock)
    }

    /// mt_readSoftware
    static func mt_readSoftware(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        MKMTSwiftCentralManager.shared.addReadTaskWithTaskID(.readSoftware,
                                                             characteristic: MKMTSwiftCentralManager.shared.peripheral()?.mt_software,
                                                             successBlock: sucBlock,
                                                             failureBlock: failedBlock)
    }

    /// mt_readManufacturer
    static func mt_readManufacturer(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        MKMTSwiftCentralManager.shared.addReadTaskWithTaskID(.readManufacturer,
                                                             characteristic: MKMTSwiftCentralManager.shared.peripheral()?.mt_manufacturer,
                                                             successBlock: sucBlock,
                                                             failureBlock: failedBlock)
    }

    /// mt_readLowPowerLoRaVoltageThreshold
    static func mt_readLowPowerLoRaVoltageThreshold(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerLoRaVoltageThreshold, cmdFlag: "01", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLowPowerLoRaMinSampleInterval
    static func mt_readLowPowerLoRaMinSampleInterval(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerLoRaMinSampleInterval, cmdFlag: "02", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLowPowerLoRaSampleTimes
    static func mt_readLowPowerLoRaSampleTimes(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerLoRaSampleTimes, cmdFlag: "03", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLowPowerGPSVoltageThreshold
    static func mt_readLowPowerGPSVoltageThreshold(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerGPSVoltageThreshold, cmdFlag: "04", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLowPowerGPSMinSampleInterval
    static func mt_readLowPowerGPSMinSampleInterval(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerGPSMinSampleInterval, cmdFlag: "05", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLowPowerGPSSampleTimes
    static func mt_readLowPowerGPSSampleTimes(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerGPSSampleTimes, cmdFlag: "06", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readNewBatteryInformation
    static func mt_readNewBatteryInformation(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readNewBatteryInformation, cmdFlag: "08", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readNewLastCycleBatteryInformation
    static func mt_readNewLastCycleBatteryInformation(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readNewLastCycleBatteryInformation, cmdFlag: "09", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readNewAllCycleBatteryInformation
    static func mt_readNewAllCycleBatteryInformation(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readNewAllCycleBatteryInformation, cmdFlag: "0a", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readTimeZone
    static func mt_readTimeZone(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTimeZone, cmdFlag: "14", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readWorkMode
    static func mt_readWorkMode(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readWorkMode, cmdFlag: "15", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readIndicatorSettings
    static func mt_readIndicatorSettings(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readIndicatorSettings, cmdFlag: "16", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readHeartbeatInterval
    static func mt_readHeartbeatInterval(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readHeartbeatInterval, cmdFlag: "17", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readShutdownPayloadStatus
    static func mt_readShutdownPayloadStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readShutdownPayloadStatus, cmdFlag: "19", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readOfflineFixStatus
    static func mt_readOfflineFixStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readOfflineFixStatus, cmdFlag: "1a", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLowPowerPayloadStatus
    static func mt_readLowPowerPayloadStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerPayloadStatus, cmdFlag: "1b", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLowPowerPrompt
    static func mt_readLowPowerPrompt(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerPrompt, cmdFlag: "1c", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readBatteryVoltage
    static func mt_readBatteryVoltage(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBatteryVoltage, cmdFlag: "20", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readMacAddress
    static func mt_readMacAddress(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMacAddress, cmdFlag: "21", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readPCBAStatus
    static func mt_readPCBAStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPCBAStatus, cmdFlag: "22", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readSelftestStatus
    static func mt_readSelftestStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readSelftestStatus, cmdFlag: "23", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readBatteryInformation
    static func mt_readBatteryInformation(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBatteryInformation, cmdFlag: "25", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readAxisSwitchStatus
    static func mt_readAxisSwitchStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readAxisSwitchStatus, cmdFlag: "29", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readConnectationNeedPassword
    static func mt_readConnectationNeedPassword(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readConnectationNeedPassword, cmdFlag: "30", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readPassword
    static func mt_readPassword(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPassword, cmdFlag: "31", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readBroadcastTimeout
    static func mt_readBroadcastTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBroadcastTimeout, cmdFlag: "32", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readTxPower
    static func mt_readTxPower(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTxPower, cmdFlag: "33", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readDeviceName
    static func mt_readDeviceName(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readDeviceName, cmdFlag: "34", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readPeriodicModePositioningStrategy
    static func mt_readPeriodicModePositioningStrategy(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPeriodicModePositioningStrategy, cmdFlag: "40", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readPeriodicModeReportInterval
    static func mt_readPeriodicModeReportInterval(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPeriodicModeReportInterval, cmdFlag: "41", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readTimingModePositioningStrategy
    static func mt_readTimingModePositioningStrategy(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTimingModePositioningStrategy, cmdFlag: "42", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readTimingModeReportingTimePoint
    static func mt_readTimingModeReportingTimePoint(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTimingModeReportingTimePoint, cmdFlag: "43", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readMotionModeEvents
    static func mt_readMotionModeEvents(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeEvents, cmdFlag: "44", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readMotionModeNumberOfFixOnStart
    static func mt_readMotionModeNumberOfFixOnStart(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeNumberOfFixOnStart, cmdFlag: "45", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readMotionModePosStrategyOnStart
    static func mt_readMotionModePosStrategyOnStart(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModePosStrategyOnStart, cmdFlag: "46", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readMotionModeReportIntervalInTrip
    static func mt_readMotionModeReportIntervalInTrip(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeReportIntervalInTrip, cmdFlag: "47", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readMotionModePosStrategyInTrip
    static func mt_readMotionModePosStrategyInTrip(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModePosStrategyInTrip, cmdFlag: "48", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readMotionModeTripEndTimeout
    static func mt_readMotionModeTripEndTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeTripEndTimeout, cmdFlag: "49", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readMotionModeNumberOfFixOnEnd
    static func mt_readMotionModeNumberOfFixOnEnd(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeNumberOfFixOnEnd, cmdFlag: "4a", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readMotionModeReportIntervalOnEnd
    static func mt_readMotionModeReportIntervalOnEnd(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeReportIntervalOnEnd, cmdFlag: "4b", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readMotionModePosStrategyOnEnd
    static func mt_readMotionModePosStrategyOnEnd(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModePosStrategyOnEnd, cmdFlag: "4c", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readWifiDataType
    static func mt_readWifiDataType(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readWifiDataType, cmdFlag: "50", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readWifiPositioningTimeout
    static func mt_readWifiPositioningTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readWifiPositioningTimeout, cmdFlag: "51", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readWifiNumberOfBSSID
    static func mt_readWifiNumberOfBSSID(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readWifiNumberOfBSSID, cmdFlag: "52", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readBlePositioningTimeout
    static func mt_readBlePositioningTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBlePositioningTimeout, cmdFlag: "53", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readBlePositioningNumberOfMac
    static func mt_readBlePositioningNumberOfMac(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBlePositioningNumberOfMac, cmdFlag: "54", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readRssiFilterValue
    static func mt_readRssiFilterValue(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readRssiFilterValue, cmdFlag: "55", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readScanningPHYType
    static func mt_readScanningPHYType(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readScanningPHYType, cmdFlag: "56", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterRelationship
    static func mt_readFilterRelationship(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterRelationship, cmdFlag: "57", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterByMacPreciseMatch
    static func mt_readFilterByMacPreciseMatch(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByMacPreciseMatch, cmdFlag: "58", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterByMacReverseFilter
    static func mt_readFilterByMacReverseFilter(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByMacReverseFilter, cmdFlag: "59", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterMACAddressList
    static func mt_readFilterMACAddressList(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterMACAddressList, cmdFlag: "5a", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterByAdvNamePreciseMatch
    static func mt_readFilterByAdvNamePreciseMatch(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByAdvNamePreciseMatch, cmdFlag: "5b", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterByAdvNameReverseFilter
    static func mt_readFilterByAdvNameReverseFilter(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByAdvNameReverseFilter, cmdFlag: "5c", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterTypeStatus
    static func mt_readFilterTypeStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterTypeStatus, cmdFlag: "5e", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterByBeaconStatus
    static func mt_readFilterByBeaconStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBeaconStatus, cmdFlag: "5f", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterByBeaconMajorRange
    static func mt_readFilterByBeaconMajorRange(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBeaconMajorRange, cmdFlag: "60", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterByBeaconMinorRange
    static func mt_readFilterByBeaconMinorRange(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBeaconMinorRange, cmdFlag: "61", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterByBeaconUUID
    static func mt_readFilterByBeaconUUID(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBeaconUUID, cmdFlag: "62", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterByBXPBeaconStatus
    static func mt_readFilterByBXPBeaconStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBXPBeaconStatus, cmdFlag: "63", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterByBXPBeaconMajorRange
    static func mt_readFilterByBXPBeaconMajorRange(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBXPBeaconMajorRange, cmdFlag: "64", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterByBXPBeaconMinorRange
    static func mt_readFilterByBXPBeaconMinorRange(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBXPBeaconMinorRange, cmdFlag: "65", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterByBXPBeaconUUID
    static func mt_readFilterByBXPBeaconUUID(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBXPBeaconUUID, cmdFlag: "66", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterByBXPTagIDStatus
    static func mt_readFilterByBXPTagIDStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBXPTagIDStatus, cmdFlag: "67", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readPreciseMatchTagIDStatus
    static func mt_readPreciseMatchTagIDStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPreciseMatchTagIDStatus, cmdFlag: "68", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readReverseFilterTagIDStatus
    static func mt_readReverseFilterTagIDStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readReverseFilterTagIDStatus, cmdFlag: "69", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterBXPTagIDList
    static func mt_readFilterBXPTagIDList(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterBXPTagIDList, cmdFlag: "6a", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterByUIDStatus
    static func mt_readFilterByUIDStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByUIDStatus, cmdFlag: "6b", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterByUIDNamespaceID
    static func mt_readFilterByUIDNamespaceID(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByUIDNamespaceID, cmdFlag: "6c", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterByUIDInstanceID
    static func mt_readFilterByUIDInstanceID(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByUIDInstanceID, cmdFlag: "6d", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterByURLStatus
    static func mt_readFilterByURLStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByURLStatus, cmdFlag: "6e", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterByURLContent
    static func mt_readFilterByURLContent(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByURLContent, cmdFlag: "6f", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterByTLMStatus
    static func mt_readFilterByTLMStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByTLMStatus, cmdFlag: "70", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterByTLMVersion
    static func mt_readFilterByTLMVersion(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByTLMVersion, cmdFlag: "71", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readBXPAccFilterStatus
    static func mt_readBXPAccFilterStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPAccFilterStatus, cmdFlag: "72", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readBXPTHFilterStatus
    static func mt_readBXPTHFilterStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPTHFilterStatus, cmdFlag: "73", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterByOtherStatus
    static func mt_readFilterByOtherStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByOtherStatus, cmdFlag: "74", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterByOtherRelationship
    static func mt_readFilterByOtherRelationship(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByOtherRelationship, cmdFlag: "75", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterByOtherConditions
    static func mt_readFilterByOtherConditions(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByOtherConditions, cmdFlag: "76", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLCPositioningTimeout
    static func mt_readLCPositioningTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLCPositioningTimeout, cmdFlag: "77", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLCPDOP
    static func mt_readLCPDOP(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLCPDOP, cmdFlag: "78", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLCGpsExtrmeModeStatus
    static func mt_readLCGpsExtrmeModeStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLCGpsExtrmeModeStatus, cmdFlag: "79", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLRPositioningTimeout
    static func mt_readLRPositioningTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLRPositioningTimeout, cmdFlag: "7a", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLRStatelliteThreshold
    static func mt_readLRStatelliteThreshold(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLRStatelliteThreshold, cmdFlag: "7b", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLRGPSDataType
    static func mt_readLRGPSDataType(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLRGPSDataType, cmdFlag: "7c", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLRPositioningSystem
    static func mt_readLRPositioningSystem(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLRPositioningSystem, cmdFlag: "7d", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLRAutonomousAiding
    static func mt_readLRAutonomousAiding(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLRAutonomousAiding, cmdFlag: "7e", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLRLatitudeLongitude
    static func mt_readLRLatitudeLongitude(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLRLatitudeLongitude, cmdFlag: "7f", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLRNotifyOnEphemerisStartStatus
    static func mt_readLRNotifyOnEphemerisStartStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLRNotifyOnEphemerisStartStatus, cmdFlag: "80", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLRNotifyOnEphemerisEndStatus
    static func mt_readLRNotifyOnEphemerisEndStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLRNotifyOnEphemerisEndStatus, cmdFlag: "81", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readBXPDeviceInfoFilterStatus
    static func mt_readBXPDeviceInfoFilterStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPDeviceInfoFilterStatus, cmdFlag: "82", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readBXPButtonFilterStatus
    static func mt_readBXPButtonFilterStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPButtonFilterStatus, cmdFlag: "83", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readBXPButtonAlarmFilterStatus
    static func mt_readBXPButtonAlarmFilterStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPButtonAlarmFilterStatus, cmdFlag: "84", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readBluetoothFixMechanism
    static func mt_readBluetoothFixMechanism(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBluetoothFixMechanism, cmdFlag: "85", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLorawanNetworkStatus
    static func mt_readLorawanNetworkStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanNetworkStatus, cmdFlag: "90", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLorawanRegion
    static func mt_readLorawanRegion(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanRegion, cmdFlag: "91", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLorawanModem
    static func mt_readLorawanModem(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanModem, cmdFlag: "92", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLorawanDEVEUI
    static func mt_readLorawanDEVEUI(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDEVEUI, cmdFlag: "93", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLorawanAPPEUI
    static func mt_readLorawanAPPEUI(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanAPPEUI, cmdFlag: "94", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLorawanAPPKEY
    static func mt_readLorawanAPPKEY(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanAPPKEY, cmdFlag: "95", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLorawanDEVADDR
    static func mt_readLorawanDEVADDR(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDEVADDR, cmdFlag: "96", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLorawanAPPSKEY
    static func mt_readLorawanAPPSKEY(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanAPPSKEY, cmdFlag: "97", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLorawanNWKSKEY
    static func mt_readLorawanNWKSKEY(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanNWKSKEY, cmdFlag: "98", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLorawanMessageType
    static func mt_readLorawanMessageType(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanMessageType, cmdFlag: "99", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLorawanCH
    static func mt_readLorawanCH(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanCH, cmdFlag: "9a", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLorawanDR
    static func mt_readLorawanDR(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDR, cmdFlag: "9b", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLorawanUplinkStrategy
    static func mt_readLorawanUplinkStrategy(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanUplinkStrategy, cmdFlag: "9c", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLorawanDutyCycleStatus
    static func mt_readLorawanDutyCycleStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDutyCycleStatus, cmdFlag: "9d", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLorawanTimeSyncInterval
    static func mt_readLorawanTimeSyncInterval(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDevTimeSyncInterval, cmdFlag: "9e", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLorawanNetworkCheckInterval
    static func mt_readLorawanNetworkCheckInterval(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanNetworkCheckInterval, cmdFlag: "9f", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLorawanADRACKLimit
    static func mt_readLorawanADRACKLimit(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanADRACKLimit, cmdFlag: "a0", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLorawanADRACKDelay
    static func mt_readLorawanADRACKDelay(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanADRACKDelay, cmdFlag: "a1", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readLorawanMaxRetransmissionTimes
    static func mt_readLorawanMaxRetransmissionTimes(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanMaxRetransmissionTimes, cmdFlag: "a2", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readDownlinkPositioningStrategy
    static func mt_readDownlinkPositioningStrategy(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readDownlinkPositioningStrategy, cmdFlag: "b0", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readThreeAxisWakeupConditions
    static func mt_readThreeAxisWakeupConditions(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readThreeAxisWakeupConditions, cmdFlag: "b1", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readThreeAxisMotionParameters
    static func mt_readThreeAxisMotionParameters(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readThreeAxisMotionParameters, cmdFlag: "b2", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readShockDetectionStatus
    static func mt_readShockDetectionStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readShockDetectionStatus, cmdFlag: "b3", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readShockThresholds
    static func mt_readShockThresholds(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readShockThresholds, cmdFlag: "b4", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readShockDetectionReportInterval
    static func mt_readShockDetectionReportInterval(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readShockDetectionReportInterval, cmdFlag: "b5", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readShockTimeout
    static func mt_readShockTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readShockTimeout, cmdFlag: "b6", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readManDownDetection
    static func mt_readManDownDetection(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readManDownDetection, cmdFlag: "b7", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readIdleDetectionTimeout
    static func mt_readIdleDetectionTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readIdleDetectionTimeout, cmdFlag: "b8", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readActiveStateCountStatus
    static func mt_readActiveStateCountStatus(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readActiveStateCountStatus, cmdFlag: "ba", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readActiveStateTimeout
    static func mt_readActiveStateTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readActiveStateTimeout, cmdFlag: "bb", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// mt_readFilterAdvNameList
    /// 读取Adv Name过滤规则（分包协议，多帧回包）
    static func mt_readFilterAdvNameList(sucBlock: @escaping ([String: Any]) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        let commandString = "ee005d00"
        MKMTSwiftCentralManager.shared.addTaskWithTaskID(.readFilterAdvNameList,
                                                         characteristic: MKMTSwiftCentralManager.shared.peripheral()?.mt_custom,
                                                         commandData: commandString,
                                                         successBlock: { returnData in
            let contentList = (returnData["result"] as? [Data]) ?? []
            let advList = MKMTSwiftSDKDataAdopter.parseFilterAdvNameList(contentList)
            let resultDic: [String: Any] = [
                "msg": "success",
                "code": "1",
                "result": [
                    "nameList": advList,
                ],
            ]
            DispatchQueue.main.async {
                sucBlock(resultDic)
            }
        }, failureBlock: failedBlock)
    }

    // MARK: - Private method

    private static func readData(withTaskID taskID: MKMTSwiftTaskOperationID,
                                 cmdFlag: String,
                                 sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed00" + cmdFlag + "00"
        MKMTSwiftCentralManager.shared.addTaskWithTaskID(taskID,
                                                         characteristic: MKMTSwiftCentralManager.shared.peripheral()?.mt_custom,
                                                         commandData: commandString,
                                                         successBlock: sucBlock,
                                                         failureBlock: failedBlock)
    }
}
