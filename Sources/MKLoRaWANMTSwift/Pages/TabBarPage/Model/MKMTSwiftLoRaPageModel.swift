//
//  MKMTSwiftLoRaPageModel.swift
//  MKLoRaWANMTSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// LoRa 页面数据模型（对应 OC `MKMTLoRaPageModel`）
public class MKMTSwiftLoRaPageModel: MKLoRaSwiftPageProtocol {

    public var modem = ""

    public var region = ""

    public var classType = ""

    /// 网络连接状态
    public var networkStatus = ""

    private let readQueue = DispatchQueue(label: "LoRaQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    // MARK: - MKLoRaSwiftPageProtocol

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
            if !self.readClassType() {
                self.operationFailedBlockWithMsg("Read Class Type Error", block: failedBlock)
                return
            }
            if !self.readNetworkStatus() {
                self.operationFailedBlockWithMsg("Read Network Status Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func loraPagePushToLoRaSetting(from controller: UIViewController) -> Bool {
        MainActor.assumeIsolated {
            let vc = MKLoRaSwiftFullSettingController(pageProtocol: MKMTSwiftLoRaSettingModel())
            controller.navigationController?.pushViewController(vc, animated: true)
        }
        return true
    }

    public func loraPagePushToLoRaApplication(from controller: UIViewController) -> Bool {
        MainActor.assumeIsolated {
            let vc = MKLoRaSwiftApplicationController()
            vc.pageProtocol = MKMTSwiftLoRaAppSettingModel()
            controller.navigationController?.pushViewController(vc, animated: true)
        }
        return true
    }

    public func loraPageHandleLeftButtonTap(from controller: UIViewController) -> Bool {
        NotificationCenter.default.post(name: .mk_mt_popToRootViewControllerNotification, object: nil)
        return true
    }

    // MARK: - interface

    private func readModem() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLorawanModem(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.modem = (MKMTSwiftValue.int(result?["modem"]) == 1) ? "ABP" : "OTAA"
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
            let regionDic = self.regionDic()
            self.region = regionDic[MKMTSwiftValue.int(result?["region"])] ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readClassType() -> Bool {
        classType = "ClassA"
        return true
    }

    private func readNetworkStatus() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLorawanNetworkStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let type = MKMTSwiftValue.int(result?["status"])
            if type == 0 {
                self.networkStatus = "Connecting"
            } else {
                self.networkStatus = "Connected"
            }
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

    private func regionDic() -> [Int: String] {
        [
            0: "AS923",
            1: "AU915",
            2: "CN470",
            3: "CN779",
            4: "EU433",
            5: "EU868",
            6: "KR920",
            7: "IN865",
            8: "US915",
            9: "RU864",
        ]
    }
}
