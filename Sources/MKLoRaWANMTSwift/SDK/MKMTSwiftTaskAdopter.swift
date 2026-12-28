//
//  MKMTSwiftTaskAdopter.swift
//  MKLoRaWANMTSwiftSDK
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

/// 通信数据解析（对应 OC `MKMTTaskAdopter`）
public enum MKMTSwiftTaskAdopter {

    // MARK: - Public method

    /// 解析读特征返回的数据
    public static func parseReadData(with characteristic: CBCharacteristic) -> [String: Any] {
        guard let readData = characteristic.value else {
            return [:]
        }
        switch characteristic.uuid.uuidString.uppercased() {
        case "2A24":
            // 产品型号
            return dataParserGetDataSuccess(["modeID": utf8String(readData)], .readDeviceModel)
        case "2A26":
            // firmware
            return dataParserGetDataSuccess(["firmware": utf8String(readData)], .readFirmware)
        case "2A27":
            // hardware
            return dataParserGetDataSuccess(["hardware": utf8String(readData)], .readHardware)
        case "2A28":
            // soft ware
            return dataParserGetDataSuccess(["software": utf8String(readData)], .readSoftware)
        case "2A29":
            // manufacturerKey
            return dataParserGetDataSuccess(["manufacturer": utf8String(readData)], .readManufacturer)
        case "AA00":
            // 密码相关
            let content = MKSwiftBleSDKAdopter.hexStringFromData(readData)
            let state = content.count == 10 ? hexSubstring(content, 8, 2) : ""
            return dataParserGetDataSuccess(["state": state], .connectPassword)
        case "AA02":
            return parseCustomData(readData)
        default:
            return [:]
        }
    }

    /// 解析写特征返回的数据
    public static func parseWriteData(with characteristic: CBCharacteristic) -> [String: Any] {
        [:]
    }

    // MARK: - 数据解析

    /// 解析自定义特征（AA02）返回的数据
    private static func parseCustomData(_ readData: Data) -> [String: Any] {
        let readString = MKSwiftBleSDKAdopter.hexStringFromData(readData)
        let headerString = hexSubstring(readString, 0, 2)
        if headerString == "ee" {
            // 分包协议
            return parsePacketData(readData)
        }
        if headerString != "ed" {
            return [:]
        }
        let dataLen = MKSwiftBleSDKAdopter.getDecimalWithHex(readString, range: NSRange(location: 6, length: 2))
        if readData.count != dataLen + 4 {
            return [:]
        }
        let flag = hexSubstring(readString, 2, 2)
        let cmd = hexSubstring(readString, 4, 2)
        let content = hexSubstring(readString, 8, dataLen * 2)
        // 不分包协议
        if flag == "00" {
            // 读取
            return parseCustomReadData(content, cmd: cmd, data: readData)
        }
        if flag == "01" {
            return parseCustomConfigData(content, cmd: cmd)
        }
        return [:]
    }

    /// 解析分包数据
    private static func parsePacketData(_ readData: Data) -> [String: Any] {
        let readString = MKSwiftBleSDKAdopter.hexStringFromData(readData)
        let flag = hexSubstring(readString, 2, 2)
        let cmd = hexSubstring(readString, 4, 2)
        if flag == "00" {
            // 读取
            let totalNum = decimalString(readString, 6, 2)
            let index = decimalString(readString, 8, 2)
            let len = MKSwiftBleSDKAdopter.getDecimalWithHex(readString, range: NSRange(location: 10, length: 2))
            if (Int(index) ?? 0) >= (Int(totalNum) ?? 0) {
                return [:]
            }
            var operationID: MKMTSwiftTaskOperationID = .default

            var subData = Data()
            if 6 + len <= readData.count {
                subData = readData.subdata(in: 6..<(6 + len))
            }
            let resultDic: [String: Any] = [
                MKMTSwiftTaskAdopterKey.totalNum: totalNum,
                MKMTSwiftTaskAdopterKey.totalIndex: index,
                MKMTSwiftTaskAdopterKey.content: subData,
            ]
            if cmd == "5d" {
                // 读取Adv Name过滤规则
                operationID = .readFilterAdvNameList
            }
            return dataParserGetDataSuccess(resultDic, operationID)
        }
        if flag == "01" {
            // 配置
            var operationID: MKMTSwiftTaskOperationID = .default
            let content = hexSubstring(readString, 8, 2)
            let success = (content == "01")

            if cmd == "5d" {
                // 配置Adv Name过滤规则
                operationID = .configFilterAdvNameList
            }
            return dataParserGetDataSuccess(["success": success], operationID)
        }
        return [:]
    }

    /// 解析不分包的读取数据
    private static func parseCustomReadData(_ content: String, cmd: String, data: Data) -> [String: Any] {
        switch cmd {
        case "01":
            // 读取LORA低电判定条件-电压值
            return dataParserGetDataSuccess(["threshold": decimalString(content)], .readLowPowerLoRaVoltageThreshold)
        case "02":
            // 读取LORA低电判定条件-最小采样间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readLowPowerLoRaMinSampleInterval)
        case "03":
            // 读取LORA低电判定条件-连续采样次数
            return dataParserGetDataSuccess(["times": decimalString(content)], .readLowPowerLoRaSampleTimes)
        case "04":
            // 读取GPS低电判定条件-电压值
            return dataParserGetDataSuccess(["threshold": decimalString(content)], .readLowPowerGPSVoltageThreshold)
        case "05":
            // 读取GPS低电判定条件-最小采样间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readLowPowerGPSMinSampleInterval)
        case "06":
            // 读取GPS低电判定条件-连续采样次数
            return dataParserGetDataSuccess(["times": decimalString(content)], .readLowPowerGPSSampleTimes)
        case "08":
            // 读取电池信息
            return dataParserGetDataSuccess(newBatteryInformation(content), .readNewBatteryInformation)
        case "09":
            // 读取上一周期电池电量消耗
            return dataParserGetDataSuccess(newBatteryInformation(content), .readNewLastCycleBatteryInformation)
        case "0a":
            // 读取所有周期电池电量消耗
            return dataParserGetDataSuccess(newBatteryInformation(content), .readNewAllCycleBatteryInformation)
        case "14":
            // 读取时区
            return dataParserGetDataSuccess(["timeZone": MKSwiftBleSDKAdopter.signedHexTurnToInt(content)], .readTimeZone)
        case "15":
            // 读取工作模式
            let mode = MKSwiftBleSDKAdopter.getDecimalWithHex(content, range: NSRange(location: 0, length: content.count))
            return dataParserGetDataSuccess(["mode": String(format: "%ld", mode - 1)], .readWorkMode)
        case "16":
            // 读取指示灯功能
            let indicatorSettings = MKMTSwiftSDKDataAdopter.fetchIndicatorSettings(content)
            return dataParserGetDataSuccess(["indicatorSettings": indicatorSettings], .readIndicatorSettings)
        case "17":
            // 读取设备心跳间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readHeartbeatInterval)
        case "19":
            // 读取关机信息上报
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readShutdownPayloadStatus)
        case "1a":
            // 读取离线定位功能开关状态
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readOfflineFixStatus)
        case "1b":
            // 读取低电触发心跳开关状态
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readLowPowerPayloadStatus)
        case "1c":
            // 读取低电百分比
            return dataParserGetDataSuccess(["prompt": decimalString(content)], .readLowPowerPrompt)
        case "20":
            // 读取电池电压
            return dataParserGetDataSuccess(["voltage": decimalString(content)], .readBatteryVoltage)
        case "21":
            // 读取MAC地址
            let macAddress = [
                hexSubstring(content, 0, 2),
                hexSubstring(content, 2, 2),
                hexSubstring(content, 4, 2),
                hexSubstring(content, 6, 2),
                hexSubstring(content, 8, 2),
                hexSubstring(content, 10, 2),
            ].joined(separator: ":")
            return dataParserGetDataSuccess(["macAddress": macAddress.uppercased()], .readMacAddress)
        case "22":
            // 读取产测状态
            return dataParserGetDataSuccess(["status": decimalString(content)], .readPCBAStatus)
        case "23":
            // 读取自检故障原因
            return dataParserGetDataSuccess(["status": content], .readSelftestStatus)
        case "25":
            // 读取电池信息
            let resultDic: [String: Any] = [
                "workTimes": decimalString(content, 0, 8),
                "advCount": decimalString(content, 8, 8),
                "flashOperationCount": decimalString(content, 16, 8),
                "axisWakeupTimes": decimalString(content, 24, 8),
                "blePostionTimes": decimalString(content, 32, 8),
                "wifiPostionTimes": decimalString(content, 40, 8),
                "gpsPostionTimes": decimalString(content, 48, 8),
                "loraSendCount": decimalString(content, 56, 8),
                "loraPowerConsumption": decimalString(content, 64, 8),
                "batteryPower": decimalString(content, 72, 8),
            ]
            return dataParserGetDataSuccess(resultDic, .readBatteryInformation)
        case "29":
            // 读取三轴功能开关
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readAxisSwitchStatus)
        case "30":
            // 读取密码开关
            return dataParserGetDataSuccess(["need": isOn(content)], .readConnectationNeedPassword)
        case "31":
            // 读取密码
            let password = data.count >= 4 ? utf8String(data, offset: 4) : ""
            return dataParserGetDataSuccess(["password": password], .readPassword)
        case "32":
            // 读取广播超时时长
            return dataParserGetDataSuccess(["timeout": decimalString(content)], .readBroadcastTimeout)
        case "33":
            // 读取设备Tx Power
            let txPower = MKMTSwiftSDKDataAdopter.fetchTxPowerValueString(content)
            return dataParserGetDataSuccess(["txPower": txPower], .readTxPower)
        case "34":
            // 读取设备广播名称
            let deviceName = data.count >= 4 ? utf8String(data, offset: 4) : ""
            return dataParserGetDataSuccess(["deviceName": deviceName], .readDeviceName)
        case "40":
            // 读取定期模式定位策略
            return dataParserGetDataSuccess(["strategy": decimalString(content)], .readPeriodicModePositioningStrategy)
        case "41":
            // 读取定期模式上报间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readPeriodicModeReportInterval)
        case "42":
            // 读取定时模式定位策略
            return dataParserGetDataSuccess(["strategy": decimalString(content)], .readTimingModePositioningStrategy)
        case "43":
            // 读取定时模式时间点
            let list = MKMTSwiftSDKDataAdopter.parseTimingModeReportingTimePoint(content)
            return dataParserGetDataSuccess(["pointList": list], .readTimingModeReportingTimePoint)
        case "44":
            // 读取运动模式事件
            let binaryHex = MKSwiftBleSDKAdopter.binaryByhex(content)
            let resultDic: [String: Any] = [
                "notifyEventOnStart": (binaryHex as NSString).substring(with: NSRange(location: 7, length: 1)) == "1",
                "fixOnStart": (binaryHex as NSString).substring(with: NSRange(location: 6, length: 1)) == "1",
                "notifyEventInTrip": (binaryHex as NSString).substring(with: NSRange(location: 5, length: 1)) == "1",
                "fixInTrip": (binaryHex as NSString).substring(with: NSRange(location: 4, length: 1)) == "1",
                "notifyEventOnEnd": (binaryHex as NSString).substring(with: NSRange(location: 3, length: 1)) == "1",
                "fixOnEnd": (binaryHex as NSString).substring(with: NSRange(location: 2, length: 1)) == "1",
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModeEvents)
        case "45":
            // 读取运动开始定位上报次数
            return dataParserGetDataSuccess(["number": decimalString(content)], .readMotionModeNumberOfFixOnStart)
        case "46":
            // 读取运动开始定位策略
            return dataParserGetDataSuccess(["strategy": decimalString(content)], .readMotionModePosStrategyOnStart)
        case "47":
            // 读取运动中定位间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readMotionModeReportIntervalInTrip)
        case "48":
            // 读取运动中定位策略
            return dataParserGetDataSuccess(["strategy": decimalString(content)], .readMotionModePosStrategyInTrip)
        case "49":
            // 读取运动结束判断时间
            return dataParserGetDataSuccess(["time": decimalString(content)], .readMotionModeTripEndTimeout)
        case "4a":
            // 读取运动结束判断时间
            return dataParserGetDataSuccess(["number": decimalString(content)], .readMotionModeNumberOfFixOnEnd)
        case "4b":
            // 读取运动结束定位间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readMotionModeReportIntervalOnEnd)
        case "4c":
            // 读取运动结束定位策略
            return dataParserGetDataSuccess(["strategy": decimalString(content)], .readMotionModePosStrategyOnEnd)
        case "50":
            // 读取WIFI定位数据格式
            return dataParserGetDataSuccess(["dataType": decimalString(content)], .readWifiDataType)
        case "51":
            // 读取WIFI定位超时时间
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readWifiPositioningTimeout)
        case "52":
            // 读取WIFI定位成功BSSID数量
            return dataParserGetDataSuccess(["number": decimalString(content)], .readWifiNumberOfBSSID)
        case "53":
            // 读取蓝牙定位超时时间
            return dataParserGetDataSuccess(["timeout": decimalString(content)], .readBlePositioningTimeout)
        case "54":
            // 读取蓝牙定位MAC数量
            return dataParserGetDataSuccess(["number": decimalString(content)], .readBlePositioningNumberOfMac)
        case "55":
            // 读取RSSI过滤规则
            let rssi = MKSwiftBleSDKAdopter.signedHexTurnToInt(content)
            return dataParserGetDataSuccess(["rssi": String(format: "%ld", rssi)], .readRssiFilterValue)
        case "56":
            // 读取蓝牙扫描phy选择
            return dataParserGetDataSuccess(["phyType": decimalString(content)], .readScanningPHYType)
        case "57":
            // 读取广播内容过滤逻辑
            return dataParserGetDataSuccess(["relationship": decimalString(content)], .readFilterRelationship)
        case "58":
            // 读取精准过滤MAC开关
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readFilterByMacPreciseMatch)
        case "59":
            // 读取反向过滤MAC开关
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readFilterByMacReverseFilter)
        case "5a":
            // 读取MAC过滤列表
            let macList = MKMTSwiftSDKDataAdopter.parseFilterMacList(content)
            return dataParserGetDataSuccess(["macList": macList], .readFilterMACAddressList)
        case "5b":
            // 读取精准过滤Adv Name开关
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readFilterByAdvNamePreciseMatch)
        case "5c":
            // 读取反向过滤Adv Name开关
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readFilterByAdvNameReverseFilter)
        case "5e":
            // 读取过滤设备类型开关
            let resultDic: [String: Any] = [
                "iBeacon": hexSubstring(content, 0, 2) == "01",
                "uid": hexSubstring(content, 2, 2) == "01",
                "url": hexSubstring(content, 4, 2) == "01",
                "tlm": hexSubstring(content, 6, 2) == "01",
                "bxp_beacon": hexSubstring(content, 8, 2) == "01",
                "bxp_deviceInfo": hexSubstring(content, 10, 2) == "01",
                "bxp_acc": hexSubstring(content, 12, 2) == "01",
                "bxp_th": hexSubstring(content, 14, 2) == "01",
                "bxp_button": hexSubstring(content, 16, 2) == "01",
                "bxp_tag": hexSubstring(content, 18, 2) == "01",
                "other": hexSubstring(content, 20, 2) == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterTypeStatus)
        case "5f":
            // 读取iBeacon类型过滤开关
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readFilterByBeaconStatus)
        case "60":
            // 读取iBeacon类型过滤的Major范围
            return dataParserGetDataSuccess(minMaxValues(content), .readFilterByBeaconMajorRange)
        case "61":
            // 读取iBeacon类型过滤的Minor范围
            return dataParserGetDataSuccess(minMaxValues(content), .readFilterByBeaconMinorRange)
        case "62":
            // 读取iBeacon类型过滤的UUID
            return dataParserGetDataSuccess(["uuid": content], .readFilterByBeaconUUID)
        case "63":
            // 读取BXP-iBeacon类型过滤开关
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readFilterByBXPBeaconStatus)
        case "64":
            // 读取BXP-iBeacon类型过滤的Major范围
            return dataParserGetDataSuccess(minMaxValues(content), .readFilterByBXPBeaconMajorRange)
        case "65":
            // 读取iBeacon类型过滤的Minor范围
            return dataParserGetDataSuccess(minMaxValues(content), .readFilterByBXPBeaconMinorRange)
        case "66":
            // 读取iBeacon类型过滤的UUID
            return dataParserGetDataSuccess(["uuid": content], .readFilterByBXPBeaconUUID)
        case "67":
            // 读取BXP-TagID类型开关
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readFilterByBXPTagIDStatus)
        case "6f":
            // 读取URL类型过滤内容
            var url = ""
            if content.count > 0 && data.count >= 4 {
                url = utf8String(data, offset: 4)
            }
            return dataParserGetDataSuccess(["url": url], .readFilterByURLContent)
        case "68":
            // 读取BXP-TagID类型精准过滤tagID开关
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readPreciseMatchTagIDStatus)
        case "69":
            // 读取读取BXP-TagID类型反向过滤tagID开关
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readReverseFilterTagIDStatus)
        case "6a":
            // 读取BXP-TagID过滤规则
            let tagIDList = MKMTSwiftSDKDataAdopter.parseFilterMacList(content)
            return dataParserGetDataSuccess(["tagIDList": tagIDList], .readFilterBXPTagIDList)
        case "6b":
            // 读取UID类型过滤开关
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readFilterByUIDStatus)
        case "6c":
            // 读取UID类型过滤的Namespace ID
            return dataParserGetDataSuccess(["namespaceID": content], .readFilterByUIDNamespaceID)
        case "6d":
            // 读取UID类型过滤的Instance ID
            return dataParserGetDataSuccess(["instanceID": content], .readFilterByUIDInstanceID)
        case "6e":
            // 读取URL类型过滤开关
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readFilterByURLStatus)
        case "70":
            // 读取TLM类型过滤开关
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readFilterByTLMStatus)
        case "71":
            // 读取TLM过滤数据类型
            return dataParserGetDataSuccess(["version": decimalString(content)], .readFilterByTLMVersion)
        case "72":
            // 读取BeaconX Pro-ACC设备过滤开关
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readBXPAccFilterStatus)
        case "73":
            // 读取BeaconX Pro-T&H设备过滤开关
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readBXPTHFilterStatus)
        case "74":
            // 读取Other过滤条件开关
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readFilterByOtherStatus)
        case "75":
            // 读取Other过滤条件的逻辑关系
            let relationship = MKMTSwiftSDKDataAdopter.parseOtherRelationship(content)
            return dataParserGetDataSuccess(["relationship": relationship], .readFilterByOtherRelationship)
        case "76":
            // 读取Other的过滤条件列表
            let conditionList = MKMTSwiftSDKDataAdopter.parseOtherFilterConditionList(content)
            return dataParserGetDataSuccess(["conditionList": conditionList], .readFilterByOtherConditions)
        case "77":
            // 读取GPS定位超时时间(L76C)
            return dataParserGetDataSuccess(["timeout": decimalString(content)], .readLCPositioningTimeout)
        case "78":
            // 读取GPS定位超时时间(L76C)
            return dataParserGetDataSuccess(["pdop": decimalString(content)], .readLCPDOP)
        case "79":
            // 读取GPS极限上传模式
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readLCGpsExtrmeModeStatus)
        case "7a":
            // 读取GPS定位超时时间(LR1110)
            return dataParserGetDataSuccess(["timeout": decimalString(content)], .readLRPositioningTimeout)
        case "7b":
            // 读取GPS定位超时时间(LR1110)
            return dataParserGetDataSuccess(["number": decimalString(content)], .readLRStatelliteThreshold)
        case "7c":
            // 读取GPS定位数据格式(LR1110)
            return dataParserGetDataSuccess(["dataType": decimalString(content)], .readLRGPSDataType)
        case "7d":
            // 读取定位系统(LR1110)
            return dataParserGetDataSuccess(["type": decimalString(content)], .readLRPositioningSystem)
        case "7e":
            // 读取定位方式选择(LR1110)
            return dataParserGetDataSuccess(["isOn": content == "00"], .readLRAutonomousAiding)
        case "7f":
            // 读取定位方式选择(LR1110)
            let latitude = MKSwiftBleSDKAdopter.signedHexTurnToInt(hexSubstring(content, 0, 8))
            let longitude = MKSwiftBleSDKAdopter.signedHexTurnToInt(hexSubstring(content, 8, 8))
            let resultDic: [String: Any] = [
                "latitude": String(format: "%@", String(latitude)),
                "longitude": String(format: "%@", String(longitude)),
            ]
            return dataParserGetDataSuccess(resultDic, .readLRLatitudeLongitude)
        case "80":
            // 读取星历开始更新事件开关(LR1110)
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readLRNotifyOnEphemerisStartStatus)
        case "81":
            // 读取星历结束更新事件开关(LR1110)
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readLRNotifyOnEphemerisEndStatus)
        case "82":
            // 读取BXP-DeviceInfo过滤条件开关
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readBXPDeviceInfoFilterStatus)
        case "83":
            // 读取BXP-Button过滤条件开关
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readBXPButtonFilterStatus)
        case "84":
            // 读取BXP-Button报警过滤开关
            let resultDic: [String: Any] = [
                "singlePresse": hexSubstring(content, 0, 2) == "01",
                "doublePresse": hexSubstring(content, 2, 2) == "01",
                "longPresse": hexSubstring(content, 4, 2) == "01",
                "abnormal": hexSubstring(content, 6, 2) == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPButtonAlarmFilterStatus)
        case "85":
            // 读取蓝牙定位机制选择
            return dataParserGetDataSuccess(["priority": decimalString(content)], .readBluetoothFixMechanism)
        case "90":
            // 读取LoRaWAN网络状态
            return dataParserGetDataSuccess(["status": decimalString(content)], .readLorawanNetworkStatus)
        case "91":
            // 读取LoRaWAN频段
            return dataParserGetDataSuccess(["region": decimalString(content)], .readLorawanRegion)
        case "92":
            // 读取LoRaWAN入网类型
            return dataParserGetDataSuccess(["modem": decimalString(content)], .readLorawanModem)
        case "93":
            // 读取LoRaWAN DEVEUI
            return dataParserGetDataSuccess(["devEUI": content], .readLorawanDEVEUI)
        case "94":
            // 读取LoRaWAN APPEUI
            return dataParserGetDataSuccess(["appEUI": content], .readLorawanAPPEUI)
        case "95":
            // 读取LoRaWAN APPKEY
            return dataParserGetDataSuccess(["appKey": content], .readLorawanAPPKEY)
        case "96":
            // 读取LoRaWAN DEVADDR
            return dataParserGetDataSuccess(["devAddr": content], .readLorawanDEVADDR)
        case "97":
            // 读取LoRaWAN APPSKEY
            return dataParserGetDataSuccess(["appSkey": content], .readLorawanAPPSKEY)
        case "98":
            // 读取LoRaWAN nwkSkey
            return dataParserGetDataSuccess(["nwkSkey": content], .readLorawanNWKSKEY)
        case "99":
            // 读取LoRaWAN 上行数据类型
            return dataParserGetDataSuccess(["messageType": decimalString(content)], .readLorawanMessageType)
        case "9a":
            // 读取LoRaWAN CH
            let resultDic: [String: Any] = [
                "CHL": decimalString(content, 0, 2),
                "CHH": decimalString(content, 2, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanCH)
        case "9b":
            // 读取LoRaWAN DR
            return dataParserGetDataSuccess(["DR": decimalString(content)], .readLorawanDR)
        case "9c":
            // 读取LoRaWAN 数据发送策略
            let resultDic: [String: Any] = [
                "isOn": hexSubstring(content, 0, 2) == "01",
                "transmissions": decimalString(content, 2, 2),
                "DRL": decimalString(content, 4, 2),
                "DRH": decimalString(content, 6, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanUplinkStrategy)
        case "9d":
            // 读取LoRaWAN duty cycle
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readLorawanDutyCycleStatus)
        case "9e":
            // 读取LoRaWAN devtime指令同步间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readLorawanDevTimeSyncInterval)
        case "9f":
            // 读取LoRaWAN LinkCheckReq指令间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readLorawanNetworkCheckInterval)
        case "a0":
            // 读取ADR_ACK_LIMIT
            return dataParserGetDataSuccess(["value": decimalString(content)], .readLorawanADRACKLimit)
        case "a1":
            // 读取ADR_ACK_DELAY
            return dataParserGetDataSuccess(["value": decimalString(content)], .readLorawanADRACKDelay)
        case "a2":
            // 读取LoRaWAN 重传次数
            return dataParserGetDataSuccess(["number": decimalString(content)], .readLorawanMaxRetransmissionTimes)
        case "b0":
            // 读取下行请求定位策略
            return dataParserGetDataSuccess(["strategy": decimalString(content)], .readDownlinkPositioningStrategy)
        case "b1":
            // 读取三轴唤醒条件
            let resultDic: [String: Any] = [
                "threshold": decimalString(content, 0, 2),
                "duration": decimalString(content, 2, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readThreeAxisWakeupConditions)
        case "b2":
            // 读取运动检测判断
            let resultDic: [String: Any] = [
                "threshold": decimalString(content, 0, 2),
                "duration": decimalString(content, 2, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readThreeAxisMotionParameters)
        case "b3":
            // 读取震动检测开关状态
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readShockDetectionStatus)
        case "b4":
            // 读取震动检测阈值
            return dataParserGetDataSuccess(["threshold": decimalString(content)], .readShockThresholds)
        case "b5":
            // 读取震动上发间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readShockDetectionReportInterval)
        case "b6":
            // 读取震动次数判断间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readShockTimeout)
        case "b7":
            // 读取闲置功能使能
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readManDownDetection)
        case "b8":
            // 读取闲置超时时间
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readIdleDetectionTimeout)
        case "ba":
            // 读取活动记录使能
            return dataParserGetDataSuccess(["isOn": isOn(content)], .readActiveStateCountStatus)
        case "bb":
            // 读取活动判定间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readActiveStateTimeout)
        default:
            return dataParserGetDataSuccess([:], .default)
        }
    }

    /// 解析不分包的配置数据
    private static func parseCustomConfigData(_ content: String, cmd: String) -> [String: Any] {
        let operationID: MKMTSwiftTaskOperationID
        switch cmd {
        case "01":
            // 配置LoRa低电判断条件:低电电压值
            operationID = .configLowPowerLoRaVoltageThreshold
        case "02":
            // 配置LoRa低电判断条件:最小采样间隔
            operationID = .configLowPowerLoRaMinSampleInterval
        case "03":
            // 配置LoRa低电判断条件:连续采样次数
            operationID = .configLowPowerLoRaSampleTimes
        case "04":
            // 配置GPS低电判断条件:低电电压值
            operationID = .configLowPowerGPSVoltageThreshold
        case "05":
            // 配置GPS低电判断条件:最小采样间隔
            operationID = .configLowPowerGPSMinSampleInterval
        case "06":
            // 配置GPS低电判断条件:连续采样次数
            operationID = .configLowPowerGPSSampleTimes
        case "07":
            // 清除电池电量数据
            operationID = .batteryNewReset
        case "10":
            // 关机
            operationID = .powerOff
        case "11":
            // 配置LoRaWAN 入网
            operationID = .restartDevice
        case "12":
            // 恢复出厂设置
            operationID = .factoryReset
        case "13":
            // 配置时间戳
            operationID = .configDeviceTime
        case "14":
            // 配置时区
            operationID = .configTimeZone
        case "15":
            // 配置工作模式
            operationID = .configWorkMode
        case "16":
            // 配置指示灯开关状态
            operationID = .configIndicatorSettings
        case "17":
            // 配置设备心跳间隔
            operationID = .configHeartbeatInterval
        case "19":
            // 配置关机信息上报状态
            operationID = .configShutdownPayloadStatus
        case "1a":
            // 配置离线定位功能开关
            operationID = .configOfflineFix
        case "1b":
            // 配置低电触发心跳开关状态
            operationID = .configLowPowerPayloadStatus
        case "1c":
            // 配置低电百分比
            operationID = .configLowPowerPrompt
        case "26":
            // 清除电池电量数据
            operationID = .batteryReset
        case "29":
            // 配置三轴功能开关
            operationID = .configAxisSwitchStatus
        case "30":
            // 配置是否需要连接密码
            operationID = .configNeedPassword
        case "31":
            // 配置连接密码
            operationID = .configPassword
        case "32":
            // 配置蓝牙广播超时时间
            operationID = .configBroadcastTimeout
        case "33":
            // 配置蓝牙TX Power
            operationID = .configTxPower
        case "34":
            // 配置蓝牙广播名称
            operationID = .configDeviceName
        case "40":
            // 设置定期模式定位策略
            operationID = .configPeriodicModePositioningStrategy
        case "41":
            // 设置定期模式上报间隔
            operationID = .configPeriodicModeReportInterval
        case "42":
            // 设置定时模式定位策略
            operationID = .configTimingModePositioningStrategy
        case "43":
            // 设置定时模式时间点
            operationID = .configTimingModeReportingTimePoint
        case "44":
            // 设置运动模式事件
            operationID = .configMotionModeEvents
        case "45":
            // 设置运动开始定位上报次数
            operationID = .configMotionModeNumberOfFixOnStart
        case "46":
            // 设置运动开始定位策略
            operationID = .configMotionModePosStrategyOnStart
        case "47":
            // 设置运动中定位间隔
            operationID = .configMotionModeReportIntervalInTrip
        case "48":
            // 设置运动中定位策略
            operationID = .configMotionModePosStrategyInTrip
        case "49":
            // 设置运动结束判断时间
            operationID = .configMotionModeTripEndTimeout
        case "4a":
            // 设置运动结束定位次数
            operationID = .configMotionModeNumberOfFixOnEnd
        case "4b":
            // 设置运动结束定位间隔
            operationID = .configMotionModeReportIntervalOnEnd
        case "4c":
            // 设置运动结束定位策略
            operationID = .configMotionModePosStrategyOnEnd
        case "50":
            // 配置WIFI定位数据格式
            operationID = .configWifiDataType
        case "51":
            // 配置WIFI扫描超时时间
            operationID = .configWifiPositioningTimeout
        case "52":
            // 配置WIFI定位成功BSSID数量
            operationID = .configWifiNumberOfBSSID
        case "53":
            // 配置蓝牙定位超时时间
            operationID = .configBlePositioningTimeout
        case "54":
            // 配置蓝牙定位mac数量
            operationID = .configBlePositioningNumberOfMac
        case "55":
            // 配置rssi过滤规则
            operationID = .configRssiFilterValue
        case "56":
            // 配置蓝牙扫描PHY选择
            operationID = .configScanningPHYType
        case "57":
            // 配置广播内容过滤逻辑
            operationID = .configFilterRelationship
        case "58":
            // 配置精准过滤MAC开关
            operationID = .configFilterByMacPreciseMatch
        case "59":
            // 配置反向过滤MAC开关
            operationID = .configFilterByMacReverseFilter
        case "5a":
            // 配置MAC过滤规则
            operationID = .configFilterMACAddressList
        case "5b":
            // 配置精准过滤Adv Name开关
            operationID = .configFilterByAdvNamePreciseMatch
        case "5c":
            // 配置反向过滤Adv Name开关
            operationID = .configFilterByAdvNameReverseFilter
        case "5f":
            // 配置iBeacon类型过滤开关
            operationID = .configFilterByBeaconStatus
        case "60":
            // 配置iBeacon类型过滤Major范围
            operationID = .configFilterByBeaconMajor
        case "61":
            // 配置iBeacon类型过滤Minor范围
            operationID = .configFilterByBeaconMinor
        case "62":
            // 配置iBeacon类型过滤UUID
            operationID = .configFilterByBeaconUUID
        case "63":
            // 配置BXP-iBeacon类型过滤开关
            operationID = .configFilterByBXPBeaconStatus
        case "64":
            // 配置BXP-iBeacon类型过滤Major范围
            operationID = .configFilterByBXPBeaconMajor
        case "65":
            // 配置BXP-iBeacon类型过滤Minor范围
            operationID = .configFilterByBXPBeaconMinor
        case "66":
            // 配置BXP-iBeacon类型过滤UUID
            operationID = .configFilterByBXPBeaconUUID
        case "67":
            // 配置BXP-TagID类型过滤开关
            operationID = .configFilterByBXPTagIDStatus
        case "68":
            // 配置BXP-TagID类型精准过滤Tag-ID开关
            operationID = .configPreciseMatchTagIDStatus
        case "69":
            // 配置BXP-TagID类型反向过滤Tag-ID开关
            operationID = .configReverseFilterTagIDStatus
        case "6a":
            // 配置BXP-TagID过滤规则
            operationID = .configFilterBXPTagIDList
        case "6b":
            // 配置UID类型过滤开关
            operationID = .configFilterByUIDStatus
        case "6c":
            // 配置UID类型过滤Namespace ID.
            operationID = .configFilterByUIDNamespaceID
        case "6d":
            // 配置UID类型过滤Instace ID.
            operationID = .configFilterByUIDInstanceID
        case "6e":
            // 配置URL类型过滤开关
            operationID = .configFilterByURLStatus
        case "6f":
            // 配置URL类型过滤的内容
            operationID = .configFilterByURLContent
        case "70":
            // 配置TLM类型开关
            operationID = .configFilterByTLMStatus
        case "71":
            // 配置TLM过滤数据类型
            operationID = .configFilterByTLMVersion
        case "72":
            // 配置BeaconX Pro-ACC设备过滤开关
            operationID = .configBXPAccFilterStatus
        case "73":
            // 配置BeaconX Pro-TH设备过滤开关
            operationID = .configBXPTHFilterStatus
        case "74":
            // 配置Other过滤关系开关
            operationID = .configFilterByOtherStatus
        case "75":
            // 配置Other过滤条件逻辑关系
            operationID = .configFilterByOtherRelationship
        case "76":
            // 配置Other过滤条件列表
            operationID = .configFilterByOtherConditions
        case "77":
            // 配置GPS定位超时时间(L76C)
            operationID = .configLCPositioningTimeout
        case "78":
            // 配置PDOP(L76C)
            operationID = .configLCPDOP
        case "79":
            // 配置GPS极限上传模式(L76C)
            operationID = .configLCGpsExtrmeModeStatus
        case "7a":
            // 配置GPS定位超时时间(LR1110)
            operationID = .configLRPositioningTimeout
        case "7b":
            // 配置GPS搜星数量(LR1110)
            operationID = .configLRStatelliteThreshold
        case "7c":
            // 配置GPS定位数据格式(LR1110)
            operationID = .configLRGPSDataType
        case "7d":
            // 配置GPS定位星座(LR1110)
            operationID = .configLRPositioningSystem
        case "7e":
            // 配置定位方式选择(LR1110)
            operationID = .configLRAutonomousAiding
        case "7f":
            // 配置辅助定位经纬度(LR1110)
            operationID = .configLRLatitudeLongitude
        case "80":
            // 配置星历开始更新事件开关(LR1110)
            operationID = .configLRNotifyOnEphemerisStartStatus
        case "81":
            // 配置星历结束更新事件开关(LR1110)
            operationID = .configLRNotifyOnEphemerisEndStatus
        case "82":
            // 配置BXP-DeviceInfo过滤开关
            operationID = .configFilterByBXPDeviceInfoStatus
        case "83":
            // 配置BXP-Button过滤开关
            operationID = .configFilterByBXPButtonStatus
        case "84":
            // 配置BXP-Button类型过滤内容
            operationID = .configFilterByBXPButtonAlarmStatus
        case "85":
            // 配置蓝牙定位机制
            operationID = .configBluetoothFixMechanism
        case "91":
            // 配置LoRaWAN频段
            operationID = .configRegion
        case "92":
            // 配置LoRaWAN入网类型
            operationID = .configModem
        case "93":
            // 配置LoRaWAN DEVEUI
            operationID = .configDEVEUI
        case "94":
            // 配置LoRaWAN APPEUI
            operationID = .configAPPEUI
        case "95":
            // 配置LoRaWAN APPKEY
            operationID = .configAPPKEY
        case "96":
            // 配置LoRaWAN DEVADDR
            operationID = .configDEVADDR
        case "97":
            // 配置LoRaWAN APPSKEY
            operationID = .configAPPSKEY
        case "98":
            // 配置LoRaWAN nwkSkey
            operationID = .configNWKSKEY
        case "99":
            // 配置LoRaWAN 上行数据类型
            operationID = .configMessageType
        case "9a":
            // 配置LoRaWAN CH
            operationID = .configCHValue
        case "9b":
            // 配置LoRaWAN DR
            operationID = .configDRValue
        case "9c":
            // 配置LoRaWAN 数据发送策略
            operationID = .configUplinkStrategy
        case "9d":
            // 配置LoRaWAN duty cycle
            operationID = .configDutyCycleStatus
        case "9e":
            // 配置LoRaWAN devtime指令同步间隔
            operationID = .configTimeSyncInterval
        case "9f":
            // 配置LoRaWAN LinkCheckReq指令间隔
            operationID = .configNetworkCheckInterval
        case "a0":
            // 配置ADR_ACK_LIMIT
            operationID = .configLorawanADRACKLimit
        case "a1":
            // 配置ADR_ACK_DELAY
            operationID = .configLorawanADRACKDelay
        case "a2":
            // 配置LoRaWAN 重传次数
            operationID = .configMaxRetransmissionTimes
        case "b0":
            // 配置下行请求定位策略
            operationID = .configDownlinkPositioningStrategyy
        case "b1":
            // 配置三轴唤醒条件
            operationID = .configThreeAxisWakeupConditions
        case "b2":
            // 配置运动检测判断
            operationID = .configThreeAxisMotionParameters
        case "b3":
            // 配置震动检测使能
            operationID = .configShockDetectionStatus
        case "b4":
            // 配置震动检测阈值
            operationID = .configShockThresholds
        case "b5":
            // 配置震动上发间隔
            operationID = .configShockDetectionReportInterval
        case "b6":
            // 配置震动次数判断间隔
            operationID = .configShockTimeout
        case "b7":
            // 配置闲置功能使能
            operationID = .configManDownDetectionStatus
        case "b8":
            // 配置闲置超时时间
            operationID = .configIdleDetectionTimeout
        case "b9":
            // 闲置状态清除
            operationID = .configIdleStutasReset
        case "ba":
            // 配置活动记录使能
            operationID = .configActiveStateCountStatus
        case "bb":
            // 配置活动判定间隔
            operationID = .configActiveStateTimeout
        case "c0":
            // 读取多少天本地存储的数据
            operationID = .readNumberOfDaysStoredData
        case "c1":
            // 清除存储的所有数据
            operationID = .clearAllDatas
        case "c2":
            // 暂停/恢复数据传输
            operationID = .pauseSendLocalData
        default:
            operationID = .default
        }

        return dataParserGetDataSuccess(["success": content == "01"], operationID)
    }

    // MARK: - 辅助解析

    /// 当前周期 / 上一周期 / 所有周期电池信息（12 个字段）
    private static func newBatteryInformation(_ content: String) -> [String: Any] {
        [
            "workTimes": decimalString(content, 0, 8),
            "advCount": decimalString(content, 8, 8),
            "axisWakeupTimes": decimalString(content, 16, 8),
            "bleScanTime": decimalString(content, 24, 8),
            "wifiScanTime": decimalString(content, 32, 8),
            "gpsL76PositionTime": decimalString(content, 40, 8),
            "gpsLR1110PositionTime": decimalString(content, 48, 8),
            "stationaryTotalTime": decimalString(content, 56, 8),
            "motionPositionTime": decimalString(content, 64, 8),
            "loraSendCount": decimalString(content, 72, 8),
            "loraPowerConsumption": decimalString(content, 80, 8),
            "batteryPower": decimalString(content, 88, 8),
        ]
    }

    /// Major / Minor 过滤范围
    private static func minMaxValues(_ content: String) -> [String: Any] {
        [
            "isOn": hexSubstring(content, 0, 2) == "01",
            "maxValue": decimalString(content, 6, 4),
            "minValue": decimalString(content, 2, 4),
        ]
    }

    // MARK: - Private method

    /// 取十六进制字符串指定位置的子串（对应 OC `substringWithRange:`），越界返回空字符串
    private static func hexSubstring(_ content: String, _ location: Int, _ length: Int) -> String {
        guard location >= 0, length >= 0, location + length <= content.count else {
            return ""
        }
        let start = content.index(content.startIndex, offsetBy: location)
        let end = content.index(start, offsetBy: length)
        return String(content[start..<end])
    }

    /// 整个十六进制字符串转十进制字符串（对应 OC `getDecimalStringWithHex:range:`）
    private static func decimalString(_ content: String) -> String {
        MKSwiftBleSDKAdopter.getDecimalStringWithHex(content,
                                                     range: NSRange(location: 0, length: content.count))
    }

    /// 指定范围的十六进制字符串转十进制字符串
    private static func decimalString(_ content: String, _ location: Int, _ length: Int) -> String {
        MKSwiftBleSDKAdopter.getDecimalStringWithHex(content,
                                                     range: NSRange(location: location, length: length))
    }

    /// 内容是否为 01（对应 OC `[content isEqualToString:@"01"]`）
    private static func isOn(_ content: String) -> Bool {
        content == "01"
    }

    /// Data 转 UTF8 字符串（对应 OC `initWithData:encoding:`）
    private static func utf8String(_ data: Data, offset: Int = 0) -> String {
        guard offset >= 0, offset <= data.count else {
            return ""
        }
        let subData = data.subdata(in: offset..<data.count)
        guard let string = String(data: subData, encoding: .utf8), !string.isEmpty else {
            return ""
        }
        return string
    }

    /// 组装最终返回结果（对应 OC `dataParserGetDataSuccess:operationID:`）
    private static func dataParserGetDataSuccess(_ returnData: [String: Any],
                                                 _ operationID: MKMTSwiftTaskOperationID) -> [String: Any] {
        if returnData.isEmpty {
            return [:]
        }
        return [
            "returnData": returnData,
            "operationID": operationID.rawValue,
        ]
    }
}
