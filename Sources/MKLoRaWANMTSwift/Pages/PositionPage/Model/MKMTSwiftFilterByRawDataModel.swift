//
//  MKMTSwiftFilterByRawDataModel.swift
//  MKLoRaWANMTSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Filter by Raw Data 页数据模型（对应 OC `MKMTFilterByRawDataModel`）
public class MKMTSwiftFilterByRawDataModel: NSObject, MKLoRaSwiftFilterByRawDataPageProtocol {

    public var pageTitle: String? = "Filter by Raw Data"

    public var iBeacon: Bool = false

    public var uid: Bool = false

    public var url: Bool = false

    public var tlm: Bool = false

    public var bxpBeacon: Bool = false

    public var bxpDeviceInfo: Bool = false

    public var bxpAcc: Bool = false

    public var bxpTH: Bool = false

    public var bxpButton: Bool = false

    public var bxpTag: Bool = false

    public var pir: Bool = false

    public var tof: Bool = false

    public var nanoBeacon: Bool = false

    public var other: Bool = false

    private let readQueue = DispatchQueue(label: "FilterByRawDataQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public override init() {
        super.init()
        pageTitle = "Filter by Raw Data"
    }

    // MARK: - MKLoRaSwiftFilterByRawDataPageProtocol

    /// MT 硬件 section2 支持 3 种
    public func supportedRawDataTypesForSection2() -> [MKLoRaSwiftFilterByRawDataType] {
        [.bxpButton, .bxpTag, .other]
    }

    public func pushFilterController(forRawType rawType: MKLoRaSwiftFilterByRawDataType,
                                     navController: UINavigationController?) {
        switch rawType {
        case .iBeacon:
            let vc = MKLoRaSwiftFilterByBeaconController()
            let model = MKMTSwiftFilterByBeaconModel()
            model.pageType = .beacon
            model.pageTitle = "iBeacon Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
        case .eddystoneUID:
            let vc = MKLoRaSwiftFilterByUIDController()
            let model = MKMTSwiftFilterByUIDModel()
            model.pageTitle = "Eddystone-UID Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
        case .eddystoneURL:
            let vc = MKLoRaSwiftFilterByURLController()
            let model = MKMTSwiftFilterByURLModel()
            model.pageTitle = "Eddystone-URL Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
        case .eddystoneTLM:
            let vc = MKLoRaSwiftFilterByTLMController()
            let model = MKMTSwiftFilterByTLMModel()
            model.pageTitle = "Eddystone-TLM Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
        case .bxpBeacon:
            let vc = MKLoRaSwiftFilterByBeaconController()
            let model = MKMTSwiftFilterByBeaconModel()
            model.pageType = .bxpBeacon
            model.pageTitle = "BXP-iBeacon Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
        case .bxpButton:
            let vc = MKLoRaSwiftFilterByBXPButtonController()
            let model = MKMTSwiftFilterByBXPButtonModel()
            model.pageTitle = "BXP-Button Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
        case .bxpTag:
            let vc = MKLoRaSwiftFilterByBXPTagController()
            let model = MKMTSwiftFilterByBXPTagModel()
            model.pageTitle = "BXP-T&S"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
        case .other:
            let vc = MKLoRaSwiftFilterByOtherController()
            let model = MKMTSwiftFilterByOtherModel()
            model.pageTitle = "Other Type Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
        default:
            break
        }
    }

    public func configBXPDeviceInfoStatus(_ isOn: Bool,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (NSError) -> Void) {
        MKMTSwiftInterface.mt_configFilterByBXPDeviceInfoStatus(isOn, sucBlock: {
            self.bxpDeviceInfo = isOn
            DispatchQueue.main.async {
                sucBlock()
            }
        }, failedBlock: { error in
            DispatchQueue.main.async {
                failedBlock(error as NSError)
            }
        })
    }

    public func configBXPAccStatus(_ isOn: Bool,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (NSError) -> Void) {
        MKMTSwiftInterface.mt_configBXPAccFilterStatus(isOn, sucBlock: {
            self.bxpAcc = isOn
            DispatchQueue.main.async {
                sucBlock()
            }
        }, failedBlock: { error in
            DispatchQueue.main.async {
                failedBlock(error as NSError)
            }
        })
    }

    public func configBXPTHStatus(_ isOn: Bool,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (NSError) -> Void) {
        MKMTSwiftInterface.mt_configBXPTHFilterStatus(isOn, sucBlock: {
            self.bxpTH = isOn
            DispatchQueue.main.async {
                sucBlock()
            }
        }, failedBlock: { error in
            DispatchQueue.main.async {
                failedBlock(error as NSError)
            }
        })
    }

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFilterByRawDataStatus() {
                self.operationFailedBlockWithMsg("Read Data Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - private method

    private func readFilterByRawDataStatus() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readFilterTypeStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.iBeacon = MKMTSwiftValue.bool(result?["iBeacon"])
            self.uid = MKMTSwiftValue.bool(result?["uid"])
            self.url = MKMTSwiftValue.bool(result?["url"])
            self.tlm = MKMTSwiftValue.bool(result?["tlm"])
            self.bxpBeacon = MKMTSwiftValue.bool(result?["bxp_beacon"])
            self.bxpDeviceInfo = MKMTSwiftValue.bool(result?["bxp_deviceInfo"])
            self.bxpAcc = MKMTSwiftValue.bool(result?["bxp_acc"])
            self.bxpTH = MKMTSwiftValue.bool(result?["bxp_th"])
            self.bxpButton = MKMTSwiftValue.bool(result?["bxp_button"])
            self.bxpTag = MKMTSwiftValue.bool(result?["bxp_tag"])
            self.other = MKMTSwiftValue.bool(result?["other"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlockWithMsg(_ msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "FilterByRawDataParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
