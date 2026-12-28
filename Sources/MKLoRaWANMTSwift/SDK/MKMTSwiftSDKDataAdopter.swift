//
//  MKMTSwiftSDKDataAdopter.swift
//  MKLoRaWANMTSwiftSDK
//

import Foundation

import MKSwiftBleModule

/// 指令/数据转换（对应 OC `MKMTSDKDataAdopter`）
public enum MKMTSwiftSDKDataAdopter {

    // MARK: - Public method

    /// LoRaWAN 频段（对应 OC `lorawanRegionString:`）
    public static func lorawanRegionString(_ region: MKMTSwiftLoRaWANRegion) -> String {
        switch region {
        case .as923:
            return "00"
        case .au915:
            return "01"
        case .cn470:
            return "02"
        case .cn779:
            return "03"
        case .eu433:
            return "04"
        case .eu868:
            return "05"
        case .kr920:
            return "06"
        case .in865:
            return "07"
        case .us915:
            return "08"
        case .ru864:
            return "09"
        }
    }

    /// 蓝牙发射功率指令值（对应 OC `fetchTxPower:`）
    public static func fetchTxPower(_ txPower: MKMTSwiftTxPower) -> String {
        switch txPower {
        case .eight8dBm:
            return "08"
        case .seven7dBm:
            return "07"
        case .six6dBm:
            return "06"
        case .five5dBm:
            return "05"
        case .four4dBm:
            return "04"
        case .three3dBm:
            return "03"
        case .two2dBm:
            return "02"
        case .zero0dBm:
            return "00"
        case .neg4dBm:
            return "fc"
        case .neg8dBm:
            return "f8"
        case .neg12dBm:
            return "f4"
        case .neg16dBm:
            return "f0"
        case .neg20dBm:
            return "ec"
        case .neg40dBm:
            return "d8"
        }
    }

    /// 实际值转换为 0dBm、4dBm 等（对应 OC `fetchTxPowerValueString:`）
    public static func fetchTxPowerValueString(_ content: String) -> String {
        if content == "08" {
            return "8dBm"
        }
        if content == "07" {
            return "7dBm"
        }
        if content == "06" {
            return "6dBm"
        }
        if content == "05" {
            return "5dBm"
        }
        if content == "04" {
            return "4dBm"
        }
        if content == "03" {
            return "3dBm"
        }
        if content == "02" {
            return "2dBm"
        }
        if content == "00" {
            return "0dBm"
        }
        if content == "fc" {
            return "-4dBm"
        }
        if content == "f8" {
            return "-8dBm"
        }
        if content == "f4" {
            return "-12dBm"
        }
        if content == "f0" {
            return "-16dBm"
        }
        if content == "ec" {
            return "-20dBm"
        }
        if content == "d8" {
            return "-40dBm"
        }
        return "0dBm"
    }

    /// 数据格式（对应 OC `fetchDataFormatString:`）
    public static func fetchDataFormatString(_ dataType: MKMTSwiftDataFormat) -> String {
        switch dataType {
        case .das:
            return "00"
        case .customer:
            return "01"
        }
    }

    /// 扫描 PHY（对应 OC `fetchPHYTypeString:`）
    public static func fetchPHYTypeString(_ mode: MKMTSwiftPHYMode) -> String {
        switch mode {
        case .ble4:
            return "00"
        case .ble5:
            return "01"
        case .ble4AndBle5:
            return "02"
        case .codedBle5:
            return "03"
        }
    }

    /// 过滤的 MAC 列表（对应 OC `parseFilterMacList:`）
    public static func parseFilterMacList(_ content: String) -> [String] {
        if !MKValidator.isValidString(content) || content.count < 4 {
            return []
        }
        var index = 0
        var dataList: [String] = []
        for _ in 0..<content.count {
            if index >= content.count {
                break
            }
            let subLen = MKSwiftBleSDKAdopter.getDecimalWithHex(content,
                                                               range: NSRange(location: index, length: 2))
            index += 2
            if content.count < (index + subLen * 2) {
                break
            }
            let subContent = (content as NSString).substring(with: NSRange(location: index, length: subLen * 2))
            index += subLen * 2
            dataList.append(subContent)
        }
        return dataList
    }

    /// 过滤的 Adv Name 列表（对应 OC `parseFilterAdvNameList:`）
    public static func parseFilterAdvNameList(_ contentList: [Data]) -> [String] {
        if contentList.isEmpty {
            return []
        }
        var contentData = Data()
        for tempData in contentList {
            contentData.append(tempData)
        }
        if contentData.isEmpty {
            return []
        }
        var index = 0
        var advNameList: [String] = []
        for _ in 0..<contentData.count {
            if index >= contentData.count {
                break
            }
            let lenData = contentData.subdata(in: index..<(index + 1))
            let lenString = MKSwiftBleSDKAdopter.hexStringFromData(lenData)
            let subLen = MKSwiftBleSDKAdopter.getDecimalWithHex(lenString,
                                                               range: NSRange(location: 0, length: lenString.count))
            guard index + 1 + subLen <= contentData.count else {
                break
            }
            let subData = contentData.subdata(in: (index + 1)..<(index + 1 + subLen))
            if let advName = String(data: subData, encoding: .utf8) {
                advNameList.append(advName)
            }
            index += (subLen + 1)
        }
        return advNameList
    }

    /// 过滤的 url（对应 OC `parseFilterUrlContent:`）
    public static func parseFilterUrlContent(_ contentList: [Data]) -> String {
        if contentList.isEmpty {
            return ""
        }
        var contentData = Data()
        for tempData in contentList {
            contentData.append(tempData)
        }
        if contentData.isEmpty {
            return ""
        }
        let url = String(data: contentData, encoding: .utf8)
        return MKValidator.isValidString(url) ? (url ?? "") : ""
    }

    /// 将协议中的数值对应到原型中去（对应 OC `parseOtherRelationship:`）
    public static func parseOtherRelationship(_ other: String) -> String {
        if !MKValidator.isValidString(other) {
            return "0"
        }
        if other == "00" {
            // A
            return "0"
        }
        if other == "01" {
            // A&B
            return "1"
        }
        if other == "02" {
            // A|B
            return "2"
        }
        if other == "03" {
            // A & B & C
            return "3"
        }
        if other == "04" {
            // (A & B) | C
            return "4"
        }
        if other == "05" {
            // A | B | C
            return "5"
        }
        return "0"
    }

    /// 解析 Other 当前过滤条件列表（对应 OC `parseOtherFilterConditionList:`）
    public static func parseOtherFilterConditionList(_ content: String) -> [[String: Any]] {
        if !MKValidator.isValidString(content) || content.count < 4 {
            return []
        }
        var index = 0
        var dataList: [[String: Any]] = []
        for _ in 0..<content.count {
            if index >= content.count {
                break
            }
            let subLen = MKSwiftBleSDKAdopter.getDecimalWithHex(content,
                                                               range: NSRange(location: index, length: 2))
            index += 2
            if content.count < (index + subLen * 2) {
                break
            }
            let subContent = (content as NSString).substring(with: NSRange(location: index, length: subLen * 2))

            let type = (subContent as NSString).substring(with: NSRange(location: 0, length: 2))
            let start = MKSwiftBleSDKAdopter.getDecimalStringWithHex(subContent,
                                                                     range: NSRange(location: 2, length: 2))
            let end = MKSwiftBleSDKAdopter.getDecimalStringWithHex(subContent,
                                                                   range: NSRange(location: 4, length: 2))
            let data = (subContent as NSString).substring(from: 6)

            let dataDic: [String: Any] = [
                "type": type,
                "start": start,
                "end": end,
                "data": data,
            ]

            index += subLen * 2
            dataList.append(dataDic)
        }
        return dataList
    }

    /// 过滤条件逻辑关系指令（对应 OC `parseOtherRelationshipToCmd:`）
    public static func parseOtherRelationshipToCmd(_ relationship: MKMTSwiftFilterByOther) -> String {
        switch relationship {
        case .a:
            return "00"
        case .ab:
            return "01"
        case .aOrB:
            return "02"
        case .abc:
            return "03"
        case .abOrC:
            return "04"
        case .aOrBOrC:
            return "05"
        }
    }

    /// 校验 Other 过滤条件（对应 OC `isConfirmRawFilterProtocol:`）
    public static func isConfirmRawFilterProtocol(_ rawFilter: MKMTSwiftBLEFilterRawDataProtocol) -> Bool {
        if !MKValidator.isValidString(rawFilter.dataType) {
            // 新需求，DataType 为空等同于 00
            rawFilter.dataType = "00"
        }
        if rawFilter.dataType == "00" {
            rawFilter.minIndex = 0
            rawFilter.maxIndex = 0
        }
        if !MKValidator.isValidString(rawFilter.dataType) || rawFilter.dataType.count != 2
            || !MKSwiftBleSDKAdopter.checkHexCharacter(rawFilter.dataType) {
            return false
        }
        if rawFilter.minIndex == 0 && rawFilter.maxIndex == 0 {
            if !MKValidator.isValidString(rawFilter.rawData) || rawFilter.rawData.count > 58
                || !MKSwiftBleSDKAdopter.checkHexCharacter(rawFilter.rawData)
                || (rawFilter.rawData.count % 2 != 0) {
                return false
            }
            return true
        }
        if rawFilter.minIndex < 0 || rawFilter.minIndex > 29 || rawFilter.maxIndex < 0 || rawFilter.maxIndex > 29 {
            return false
        }
        if rawFilter.minIndex == 0 && rawFilter.maxIndex != 0 {
            return false
        }
        if rawFilter.maxIndex < rawFilter.minIndex {
            return false
        }
        if !MKValidator.isValidString(rawFilter.rawData) || rawFilter.rawData.count > 58
            || !MKSwiftBleSDKAdopter.checkHexCharacter(rawFilter.rawData) {
            return false
        }
        let totalLen = (rawFilter.maxIndex - rawFilter.minIndex + 1) * 2
        if rawFilter.rawData.count != totalLen {
            return false
        }
        return true
    }

    /// 工作模式指令值（对应 OC `fetchDeviceModeValue:`）
    public static func fetchDeviceModeValue(_ deviceMode: MKMTSwiftDeviceMode) -> String {
        switch deviceMode {
        case .standbyMode:
            return "01"
        case .timingMode:
            return "02"
        case .periodicMode:
            return "03"
        case .motionMode:
            return "04"
        }
    }

    /// 定位策略指令值（对应 OC `fetchPositioningStrategyCommand:`）
    public static func fetchPositioningStrategyCommand(_ strategy: MKMTSwiftPositioningStrategy) -> String {
        switch strategy {
        case .wifi:
            return "00"
        case .ble:
            return "01"
        case .gps:
            return "02"
        case .wifiAndGps:
            return "03"
        case .bleAndGps:
            return "04"
        case .wifiAndBle:
            return "05"
        case .wifiAndBleAndGps:
            return "06"
        }
    }

    /// 定时模式上报时间点指令内容（对应 OC `fetchTimingModeReportingTimePoint:`）
    public static func fetchTimingModeReportingTimePoint(_ dataList: [MKMTSwiftTimingModeReportingTimePointProtocol]) -> String {
        if dataList.count > 10 {
            return ""
        }
        if dataList.isEmpty {
            return "00"
        }
        let len = MKSwiftBleSDKAdopter.fetchHexValue(UInt(dataList.count), byteLen: 1)
        var resultString = len
        for data in dataList {
            if data.hour < 0 || data.hour > 23 || data.minuteGear < 0 || data.minuteGear > 3 {
                return ""
            }
            let timeValue: Int
            if data.hour == 0 && data.minuteGear == 0 {
                timeValue = 96
            } else {
                timeValue = 4 * data.hour + data.minuteGear
            }
            let timeString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeValue), byteLen: 1)
            resultString += timeString
        }
        return resultString
    }

    /// 解析定时模式上报时间点（对应 OC `parseTimingModeReportingTimePoint:`）
    public static func parseTimingModeReportingTimePoint(_ content: String) -> [[String: Any]] {
        if !MKValidator.isValidString(content) || content.count < 2 {
            return []
        }
        if content == "00" {
            return []
        }
        let totalByte = content.count / 2
        var tempList: [[String: Any]] = []

        for i in 0..<totalByte {
            let tempString = (content as NSString).substring(with: NSRange(location: i * 2, length: 2))
            let tempValue = MKSwiftBleSDKAdopter.getDecimalWithHex(tempString,
                                                                  range: NSRange(location: 0, length: tempString.count))
            var hour = 0
            var minuteGear = 0
            if tempValue < 96 {
                // 如果是96，表示00:00
                hour = tempValue / 4
                minuteGear = tempValue % 4
            }
            tempList.append([
                "hour": hour,
                "minuteGear": minuteGear,
            ])
        }

        return tempList
    }

    /// 解析指示灯状态（对应 OC `fetchIndicatorSettings:`）
    public static func fetchIndicatorSettings(_ content: String) -> [String: Any] {
        let binary = MKSwiftBleSDKAdopter.binaryByhex((content as NSString).substring(with: NSRange(location: 0, length: 2)))
        let lowPower = (binary as NSString).substring(with: NSRange(location: 7, length: 1)) == "1"
        let networkCheck = (binary as NSString).substring(with: NSRange(location: 6, length: 1)) == "1"
        let inFix = (binary as NSString).substring(with: NSRange(location: 5, length: 1)) == "1"
        let fixSuccessful = (binary as NSString).substring(with: NSRange(location: 4, length: 1)) == "1"
        let failToFix = (binary as NSString).substring(with: NSRange(location: 3, length: 1)) == "1"
        return [
            "lowPower": lowPower,
            "networkCheck": networkCheck,
            "inFix": inFix,
            "fixSuccessful": fixSuccessful,
            "failToFix": failToFix,
        ]
    }

    /// 指示灯状态指令（对应 OC `parseIndicatorSettingsCommand:`）
    public static func parseIndicatorSettingsCommand(_ settingsProtocol: MKMTSwiftIndicatorSettingsProtocol) -> String {
        let LowPower = (settingsProtocol.LowPower ? "1" : "0")
        let NetworkCheck = (settingsProtocol.NetworkCheck ? "1" : "0")
        let InFix = (settingsProtocol.InFix ? "1" : "0")
        let FixSuccessful = (settingsProtocol.FixSuccessful ? "1" : "0")
        let FailToFix = (settingsProtocol.FailToFix ? "1" : "0")

        let string = "000" + FailToFix + FixSuccessful + InFix + NetworkCheck + LowPower

        return MKSwiftBleSDKAdopter.getHexByBinary(string)
    }

    /// 定位系统指令值（对应 OC `fetchLRPositioningSystemString:`）
    public static func fetchLRPositioningSystemString(_ system: MKMTSwiftPositioningSystem) -> String {
        switch system {
        case .gps:
            return "00"
        case .beidou:
            return "01"
        case .gpsAndBeidou:
            return "02"
        }
    }

    /// 蓝牙定位机制指令值（对应 OC `fetchBluetoothFixMechanismString:`）
    public static func fetchBluetoothFixMechanismString(_ priority: MKMTSwiftBluetoothFixMechanism) -> String {
        switch priority {
        case .timePriority:
            return "00"
        case .rssiPriority:
            return "01"
        }
    }
}
