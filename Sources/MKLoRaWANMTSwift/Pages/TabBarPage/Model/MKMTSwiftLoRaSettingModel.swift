//
//  MKMTSwiftLoRaSettingModel.swift
//  MKLoRaWANMTSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// 全功能设置页支持项（对应 OC `MKMTLoRaSettingConfigModel`）
public class MKMTSwiftLoRaSettingConfigModel: NSObject {

    public var supportClassType = false

    public var supportMessageType = true

    public var supportServerPlatform = true

    public var supportMaxRetransmissionTimes = true

    public var supportADRACK = true
}

/// Connection Settings 页数据模型（对应 OC `MKMTLoRaSettingModel`）
public class MKMTSwiftLoRaSettingModel: NSObject, MKLoRaSwiftFullSettingPageProtocol {

    public let configModel = MKMTSwiftLoRaSettingConfigModel()

    // 1:ABP,2:OTAA
    public var modem: Int = 1

    public var devEUI: String = ""

    public var appEUI: String = ""

    public var appKey: String = ""

    public var devAddr: String = ""

    public var nwkSKey: String = ""

    public var appSKey: String = ""

    /// 0:AS923 ... 9:RU864（platform=1 时是 MOKO IoT DM 的 region 列表下标）
    public var region: Int = 0

    /// 0:非确认帧，1:确认帧
    public var messageType: Int = 0

    /// 0：classA,1:classC,  目前不支持
    public var classType: Int = 0

    /// 0:Third Party NS    1:MOKO IoT DM
    public var platform: Int? = 0

    /// Gateway ID
    public var gatewayEUI: String? = ""

    /// 底部是否需要高级选项
    public var needAdvanceSetting: Bool = true

    /// 底部高级选项是否打开(needAdvanceSetting == YES情况下)
    public var advancedStatus: Bool = false

    /// 当频段选择为US915, AU915和CN470时，CH设置项显示
    public var CHL: Int = 0

    public var CHH: Int = 0

    /// EU868,CN779, EU433,RU864
    public var dutyIsOn: Bool = false

    /// It is only used for CN470, CN779, EU433, EU868,KR920, IN865, RU864
    public var join: Int? = 0

    public var adrIsOn: Bool = false

    /// 1/2
    public var transmissions: Int? = 0

    public var DRL: Int? = 0

    public var DRH: Int? = 0

    /// 0~3
    public var retransmission: Int? = 0

    /// 1~255
    public var ackLimit: String? = ""

    /// 1~255
    public var ackDelay: String? = ""

    private let readQueue = DispatchQueue(label: "loraParamsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public override init() {
        super.init()
        needAdvanceSetting = true
        modem = 1
    }

    // MARK: - MKLoRaSwiftSettingPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readModem() {
                self.operationFailedBlockWithMsg("Read Modem Error", block: failedBlock)
                return
            }
            if !self.readRegion() {
                self.operationFailedBlockWithMsg("Read Region Error", block: failedBlock)
                return
            }
            if !self.readDevEUI() {
                self.operationFailedBlockWithMsg("Read DevEUI Error", block: failedBlock)
                return
            }
            if !self.readAppEUI() {
                self.operationFailedBlockWithMsg("Read AppEUI Error", block: failedBlock)
                return
            }
            if !self.readAppKey() {
                self.operationFailedBlockWithMsg("Read AppKey Error", block: failedBlock)
                return
            }
            if !self.readDevAddr() {
                self.operationFailedBlockWithMsg("Read Region Error", block: failedBlock)
                return
            }
            if !self.readAppSkey() {
                self.operationFailedBlockWithMsg("Read AppSKEY Error", block: failedBlock)
                return
            }
            if !self.readNwkSkey() {
                self.operationFailedBlockWithMsg("Read NWKSKEY Error", block: failedBlock)
                return
            }
            if !self.readMessageType() {
                self.operationFailedBlockWithMsg("Read Message Type Error", block: failedBlock)
                return
            }
            if !self.readRetransmission() {
                self.operationFailedBlockWithMsg("Read Max retransmission times Error", block: failedBlock)
                return
            }
            if !self.needAdvanceSetting {
                DispatchQueue.main.async {
                    sucBlock()
                }
                return
            }
            if self.currentRegion() == 1 || self.currentRegion() == 2 || self.currentRegion() == 8 {
                // US915、AU915、CN470
                if !self.readCHValue() {
                    self.operationFailedBlockWithMsg("Read CH Error", block: failedBlock)
                    return
                }
            }
            // Duty-cycle
            if self.currentRegion() == 3 || self.currentRegion() == 4
                || self.currentRegion() == 5 || self.currentRegion() == 9 {
                // EU868,CN779, EU433,RU864
                if !self.readDutyStatus() {
                    self.operationFailedBlockWithMsg("Read Duty Cycle Error", block: failedBlock)
                    return
                }
            }
            if self.currentRegion() == 2 || self.currentRegion() == 3
                || self.currentRegion() == 4 || self.currentRegion() == 5 || self.currentRegion() == 6
                || self.currentRegion() == 7 || self.currentRegion() == 9 {
                // CN470, CN779, EU433, EU868,KR920, IN865, RU864
                if !self.readJoinValue() {
                    self.operationFailedBlockWithMsg("Read Dr For Join Error", block: failedBlock)
                    return
                }
            }
            if !self.readUplinkStrategy() {
                self.operationFailedBlockWithMsg("Read Uplink  Strategy Error", block: failedBlock)
                return
            }
            if !self.readACKLimit() {
                self.operationFailedBlockWithMsg("Read ADR ACK LIMIT Error", block: failedBlock)
                return
            }
            if !self.readACKDelay() {
                self.operationFailedBlockWithMsg("Read ADR ACK DELAY Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.checkParams() {
                self.operationFailedBlockWithMsg("Opps！Save failed. Please check the input characters and try again.",
                                                 block: failedBlock)
                return
            }
            if !self.configModem() {
                self.operationFailedBlockWithMsg("Config Modem Error", block: failedBlock)
                return
            }
            if !self.configRegion() {
                self.operationFailedBlockWithMsg("Config Region Error", block: failedBlock)
                return
            }
            if !self.configDevEUI() {
                self.operationFailedBlockWithMsg("Config DevEUI Error", block: failedBlock)
                return
            }
            if !self.configAppEUI() {
                self.operationFailedBlockWithMsg("Config AppEUI Error", block: failedBlock)
                return
            }
            if self.modem == 1 {
                // ABP
                if !self.configDevAddr() {
                    self.operationFailedBlockWithMsg("Config Region Error", block: failedBlock)
                    return
                }
                if !self.configAppSkey() {
                    self.operationFailedBlockWithMsg("Config AppSKEY Error", block: failedBlock)
                    return
                }
                if !self.configNwkSkey() {
                    self.operationFailedBlockWithMsg("Config NWKSKEY Error", block: failedBlock)
                    return
                }
            } else if self.modem == 2 {
                // OTAA
                if !self.configAppKey() {
                    self.operationFailedBlockWithMsg("Config AppKey Error", block: failedBlock)
                    return
                }
            }

            if !self.configMessageType() {
                self.operationFailedBlockWithMsg("Config Message Type Error", block: failedBlock)
                return
            }
            if !self.needAdvanceSetting {
                if !self.restartDevice() {
                    self.operationFailedBlockWithMsg("Connect network error", block: failedBlock)
                    return
                }
                DispatchQueue.main.async {
                    sucBlock()
                }
                return
            }
            if self.currentRegion() == 1 || self.currentRegion() == 2 || self.currentRegion() == 8 {
                // AU915、CN470、US915
                if !self.configCHValue() {
                    self.operationFailedBlockWithMsg("Config CH Error", block: failedBlock)
                    return
                }
            }
            if self.currentRegion() == 3 || self.currentRegion() == 4
                || self.currentRegion() == 5 || self.currentRegion() == 9 {
                // EU868,CN779, EU433,RU864
                if !self.configDutyStatus() {
                    self.operationFailedBlockWithMsg("Config Duty Cycle Error", block: failedBlock)
                    return
                }
            }

            if self.currentRegion() == 2 || self.currentRegion() == 3
                || self.currentRegion() == 4 || self.currentRegion() == 5 || self.currentRegion() == 6
                || self.currentRegion() == 7 || self.currentRegion() == 9 {
                // CN470, CN779, EU433, EU868,KR920, IN865, RU864
                if !self.configJoinValue() {
                    self.operationFailedBlockWithMsg("Config DR For Join Error", block: failedBlock)
                    return
                }
            }
            if !self.configUplinkStrategy() {
                self.operationFailedBlockWithMsg("Config Uplink  Strategy Error", block: failedBlock)
                return
            }
            if !self.configRetransmission() {
                self.operationFailedBlockWithMsg("Config Max retransmission times Error", block: failedBlock)
                return
            }
            if !self.configACKLimit() {
                self.operationFailedBlockWithMsg("Config ADR ACK LIMIT Error", block: failedBlock)
                return
            }
            if !self.configACKDelay() {
                self.operationFailedBlockWithMsg("Config ADR ACK DELAY Error", block: failedBlock)
                return
            }
            if !self.restartDevice() {
                self.operationFailedBlockWithMsg("Connect network error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configAdvanceSettingDefaultParams() {
        CHL = 0

        if (platform ?? 0) == 0 {
            // Third Party NS
            if currentRegion() == 1 || currentRegion() == 8 {
                // AU915、US915
                CHL = 8
                CHH = 15
            } else if currentRegion() == 2 {
                // CN470
                CHH = 7
            } else if currentRegion() == 3 || currentRegion() == 4
                || currentRegion() == 5 || currentRegion() == 6 || currentRegion() == 7 {
                // CN779、EU433、EU868、KR920、IN865
                CHH = 2
            } else if currentRegion() == 0 || currentRegion() == 9 {
                // RU864、AS923
                CHH = 1
            }
        } else {
            if region == 2 || region == 4 {
                // MOKO IoT DM
                // US915 FSB1、AU915 FSB1
                CHL = 0
                CHH = 7
            } else if region == 3 || region == 5 {
                // MOKO IoT DM
                // US915 FSB2、AU915 FSB2
                CHL = 8
                CHH = 15
            }
        }

        dutyIsOn = false
        adrIsOn = true
        if currentRegion() == 0 || currentRegion() == 1 {
            // AS923、AU915
            join = 2
            DRL = 2
            DRH = 2
        } else {
            join = 0
            DRL = 0
            DRH = 0
        }
    }

    public func currentRegion() -> Int {
        if (platform ?? 0) == 0 {
            // Third Party NS
            return region
        }
        // MOKO IoT DM
        if region == 0 {
            // AS923
            return 0
        }
        if region == 1 {
            // EU868
            return 5
        }
        if region == 2 || region == 3 {
            // US915 FSB1、US915 FSB2
            return 8
        }
        // AU915 FSB1、AU915 FSB2
        return 1
    }

    public func regionListIndex() -> Int {
        // region 即 RegionList 的下标（DM 模式下为 DM 列表下标）
        region
    }

    public func regionList() -> [String] {
        if (platform ?? 0) == 0 {
            // Third Party NS
            return ["AS923", "AU915", "CN470", "CN779", "EU433", "EU868", "KR920", "IN865", "US915", "RU864"]
        }
        // MOKO IoT DM
        return ["AS923", "EU868", "US915 FSB1", "US915 FSB2", "AU915 FSB1", "AU915 FSB2"]
    }

    public func CHLValueList() -> [String] {
        let currentRegion = currentRegion()
        if currentRegion == 1 || currentRegion == 8 {
            // AU915、US915
            return loadStringWithMaxValue(63)
        }
        if currentRegion == 2 {
            // CN470
            return loadStringWithMaxValue(95)
        }
        if currentRegion == 3 || currentRegion == 4
            || currentRegion == 5 || currentRegion == 6 || currentRegion == 7 {
            // CN779、EU433、EU868、KR920、IN865
            return loadStringWithMaxValue(2)
        }
        // RU864、AS923
        return loadStringWithMaxValue(1)
    }

    public func CHHValueList() -> [String] {
        let chlList = CHLValueList()
        guard CHL >= 0, CHL < chlList.count else { return chlList }
        return Array(chlList[CHL...])
    }

    public func DRValueList() -> [String] {
        switch currentRegion() {
        case 0:
            // AS923
            return ["2", "3", "4", "5"]
        case 1:
            // AU915
            return ["2", "3", "4", "5", "6"]
        case 8:
            // US915
            return loadStringWithMaxValue(4)
        default:
            return loadStringWithMaxValue(5)
        }
    }

    public func DRLValueList() -> [String] {
        DRValueList()
    }

    public func DRHValueList() -> [String] {
        let drlList = DRLValueList()
        var lowIndex = 0
        for (index, value) in drlList.enumerated() where DRL == MKMTSwiftValue.int(value) {
            lowIndex = index
            break
        }
        guard lowIndex < drlList.count else { return drlList }
        return Array(drlList[lowIndex...])
    }

    // MARK: - MKLoRaSwiftFullSettingPageProtocol

    public var supportClassType: Bool { configModel.supportClassType }

    public var supportMessageType: Bool { configModel.supportMessageType }

    public var supportServerPlatform: Bool { configModel.supportServerPlatform }

    public var supportMaxRetransmissionTimes: Bool { configModel.supportMaxRetransmissionTimes }

    public var supportADRACK: Bool { configModel.supportADRACK }

    public var mokoDevEUI: String {
        let macAddress = MKMTSwiftConnectModel.shared.macAddress.replacingOccurrences(of: ":", with: "")
        guard macAddress.count >= 6 else { return "" }
        let eui = String(macAddress.prefix(6)) + "FFFF" + String(macAddress.dropFirst(6))
        return eui.uppercased()
    }

    public var account: String {
        MKMTSwiftCloudService.shared.service?.account ?? ""
    }

    public var isLoggedIn: Bool {
        MKMTSwiftCloudService.shared.service?.isLoggedIn ?? false
    }

    public func showLogin(from viewController: UIViewController, completion: @escaping () -> Void) {
        MKMTSwiftCloudService.shared.service?.showLogin(from: viewController, completion: completion)
    }

    public func showLogout(from viewController: UIViewController, completion: @escaping () -> Void) {
        MKMTSwiftCloudService.shared.service?.showLogout(from: viewController, completion: completion)
    }

    public func addDeviceToCloud(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        let createModel = MKMTSwiftCreateLoRaDeviceModel()
        createModel.macAddress = MKMTSwiftConnectModel.shared.macAddress
        createModel.gwId = gatewayEUI ?? ""
        createModel.region = region
        createModel.username = account

        let params = createModel.params()
        if let error = params["error"] as? String, MKValid.isStringValid(error) {
            operationFailedBlockWithMsg(error, block: failedBlock)
            return
        }
        guard let service = MKMTSwiftCloudService.shared.service else {
            operationFailedBlockWithMsg("", block: failedBlock)
            return
        }
        service.addLoRaDevice(params: params, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    // MARK: - interface

    private func readModem() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLorawanModem(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.modem = MKMTSwiftValue.int(result?["modem"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configModem() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configModem(MKMTSwiftLoRaWANModem(rawValue: modem - 1) ?? .abp, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readRegion() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLorawanRegion(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            var region = MKMTSwiftValue.int(result?["region"])
            if (self.platform ?? 0) == 1 {
                // MOKO IoT DM：设备返回通用 region，需要换算成 DM 列表下标
                if region == 5 {
                    region = 1
                } else if region == 8 {
                    region = 2
                } else if region == 1 {
                    region = 4
                } else if region != 0 {
                    region = 0
                }
            }
            self.region = region
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configRegion() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configRegion(MKMTSwiftLoRaWANRegion(rawValue: currentRegion()) ?? .as923, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDevEUI() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLorawanDEVEUI(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.devEUI = MKMTSwiftValue.string(result?["devEUI"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDevEUI() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configDEVEUI(devEUI, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAppEUI() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLorawanAPPEUI(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.appEUI = MKMTSwiftValue.string(result?["appEUI"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAppEUI() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configAPPEUI(appEUI, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAppKey() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLorawanAPPKEY(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.appKey = MKMTSwiftValue.string(result?["appKey"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAppKey() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configAPPKEY(appKey, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDevAddr() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLorawanDEVADDR(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.devAddr = MKMTSwiftValue.string(result?["devAddr"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDevAddr() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configDEVADDR(devAddr, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAppSkey() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLorawanAPPSKEY(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.appSKey = MKMTSwiftValue.string(result?["appSkey"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAppSkey() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configAPPSKEY(appSKey, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMessageType() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLorawanMessageType(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.messageType = MKMTSwiftValue.int(result?["messageType"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMessageType() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configMessageType(MKMTSwiftLoRaWANMessageType(rawValue: messageType) ?? .unconfirmMessage,
                                                sucBlock: {
                                                    success = true
                                                    self.semaphore.signal()
                                                }, failedBlock: { _ in
                                                    self.semaphore.signal()
                                                })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNwkSkey() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLorawanNWKSKEY(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.nwkSKey = MKMTSwiftValue.string(result?["nwkSkey"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNwkSkey() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configNWKSKEY(nwkSKey, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readCHValue() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLorawanCH(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.CHL = MKMTSwiftValue.int(result?["CHL"])
            self.CHH = MKMTSwiftValue.int(result?["CHH"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configCHValue() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configCHL(CHL, CHH: CHH, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDutyStatus() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLorawanDutyCycleStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.dutyIsOn = MKMTSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDutyStatus() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configDutyCycleStatus(dutyIsOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readJoinValue() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLorawanDR(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.join = MKMTSwiftValue.int(result?["DR"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configJoinValue() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configDR(join ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readUplinkStrategy() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLorawanUplinkStrategy(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.adrIsOn = MKMTSwiftValue.bool(result?["isOn"])
            self.DRL = MKMTSwiftValue.int(result?["DRL"])
            self.DRH = MKMTSwiftValue.int(result?["DRH"])
            self.transmissions = MKMTSwiftValue.int(result?["transmissions"]) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configUplinkStrategy() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configUplinkStrategy(adrIsOn,
                                                   transmissions: (transmissions ?? 0) + 1,
                                                   DRL: DRL ?? 0,
                                                   DRH: DRH ?? 0,
                                                   sucBlock: {
                                                       success = true
                                                       self.semaphore.signal()
                                                   }, failedBlock: { _ in
                                                       self.semaphore.signal()
                                                   })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readRetransmission() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLorawanMaxRetransmissionTimes(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.retransmission = MKMTSwiftValue.int(result?["number"]) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configRetransmission() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configLorawanMaxRetransmissionTimes((retransmission ?? 0) + 1, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readACKLimit() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLorawanADRACKLimit(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.ackLimit = MKMTSwiftValue.string(result?["value"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configACKLimit() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configLorawanADRACKLimit(MKMTSwiftValue.int(ackLimit), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readACKDelay() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLorawanADRACKDelay(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.ackDelay = MKMTSwiftValue.string(result?["value"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configACKDelay() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configLorawanADRACKDelay(MKMTSwiftValue.int(ackDelay), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func restartDevice() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_restartDevice(sucBlock: {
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
            let error = NSError(domain: "loraParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func checkParams() -> Bool {
        // 1:ABP,2:OTAA
        if modem != 1 && modem != 2 {
            return false
        }
        if !MKValid.isStringValid(devEUI) || devEUI.count != 16 {
            return false
        }
        if !MKValid.isStringValid(appEUI) || appEUI.count != 16 {
            return false
        }
        if modem == 1 {
            // ABP
            if !MKValid.isStringValid(devAddr) || devAddr.count != 8 {
                return false
            }
            if !MKValid.isStringValid(nwkSKey) || nwkSKey.count != 32 {
                return false
            }
            if !MKValid.isStringValid(appSKey) || appSKey.count != 32 {
                return false
            }
        } else {
            // OTAA
            if !MKValid.isStringValid(appKey) || appKey.count != 32 {
                return false
            }
        }
        if currentRegion() < 0 || currentRegion() > 9 {
            return false
        }

        if messageType != 0 && messageType != 1 {
            return false
        }
        if needAdvanceSetting {
            if currentRegion() == 1 || currentRegion() == 2 || currentRegion() == 8 {
                if CHL < 0 || CHL > 95 || CHH < CHL || CHH > 95 {
                    return false
                }
            }
            if currentRegion() == 0 || currentRegion() == 2 || currentRegion() == 3
                || currentRegion() == 4 || currentRegion() == 5 || currentRegion() == 6
                || currentRegion() == 7 {
                // CN470, CN779, EU433, EU868,KR920, IN865, RU864
                if (join ?? 0) < 0 || (join ?? 0) > 5 {
                    return false
                }
            }
            if (retransmission ?? 0) < 0 && (retransmission ?? 0) > 3 {
                return false
            }
            if (DRL ?? 0) < 0 || (DRL ?? 0) > 6 || (DRH ?? 0) < (DRL ?? 0) || (DRH ?? 0) > 6 {
                return false
            }
            if (transmissions ?? 0) < 0 || (transmissions ?? 0) > 1 {
                return false
            }
            if !MKValid.isStringValid(ackLimit) || MKMTSwiftValue.int(ackLimit) < 1
                || MKMTSwiftValue.int(ackLimit) > 255 {
                return false
            }
            if !MKValid.isStringValid(ackDelay) || MKMTSwiftValue.int(ackDelay) < 1
                || MKMTSwiftValue.int(ackDelay) > 255 {
                return false
            }
        }
        return true
    }

    private func loadStringWithMaxValue(_ max: Int) -> [String] {
        var list: [String] = []
        for i in 0 ... max {
            list.append("\(i)")
        }
        return list
    }
}
