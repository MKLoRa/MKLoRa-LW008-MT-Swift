//
//  MKMTSwiftDeviceModeModel.swift
//  MKLoRaWANMTSwift
//

import UIKit

import MKLoRaSwiftCommonModule

/// Device Mode 页数据模型（对应 OC `MKMTDeviceModeController` 内的下拉与跳转）
public class MKMTSwiftDeviceModeModel: NSObject, MKLoRaSwiftDeviceModePageProtocol {

    /// 与 OC 一致：读取前下拉默认显示第 3 项（Periodic Mode）
    public var mode: Int = 2

    private let readQueue = DispatchQueue(label: "DeviceModeQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readWorkMode() {
                self.operationFailedBlockWithMsg("Read Device Mode Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configWorkMode() {
                self.operationFailedBlockWithMsg("Config Device Mode Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func deviceModeDataList() -> [String] {
        ["Standby Mode", "Timing Mode", "Periodic Mode", "Motion Mode"]
    }

    public func deviceModeSubPageTitles() -> [String]? {
        ["Timing Mode", "Periodic Mode", "Motion Mode"]
    }

    public func deviceModeSubPageViewControllers() -> [UIViewController]? {
        let timing = MKLoRaSwiftTimingModeController()
        timing.pageProtocol = MKMTSwiftTimingModeModel()

        let periodic = MKLoRaSwiftPeriodicModeController()
        periodic.pageProtocol = MKMTSwiftPeriodicModeModel()

        let motion = MKLoRaSwiftMotionModeController()
        motion.pageProtocol = MKMTSwiftMotionModeModel()

        return [timing, periodic, motion]
    }

    // MARK: - interface

    private func readWorkMode() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readWorkMode(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.mode = MKMTSwiftValue.int(result?["mode"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configWorkMode() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configWorkMode(MKMTSwiftDeviceMode(rawValue: mode) ?? .standbyMode, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlockWithMsg(_ msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "DeviceModeParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
