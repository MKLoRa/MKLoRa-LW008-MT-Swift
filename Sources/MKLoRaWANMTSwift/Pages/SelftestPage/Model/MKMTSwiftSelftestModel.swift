//
//  MKMTSwiftSelftestModel.swift
//  MKLoRaWANMTSwift
//

import Foundation

import MKBaseSwiftModule

/// Selftest 页数据模型（对应 OC `MKMTSelftestModel`）
public class MKMTSwiftSelftestModel: NSObject {

    /// PCBA Status
    public var pcbaStatus: String = ""

    public var gps: String = ""

    public var acceData: String = ""

    public var flash: String = ""

    public var workTimes: String = ""

    public var advCount: String = ""

    public var flashOperationCount: String = ""

    public var axisWakeupTimes: String = ""

    public var blePostionTimes: String = ""

    public var wifiPostionTimes: String = ""

    public var gpsPostionTimes: String = ""

    public var loraSendCount: String = ""

    public var loraPowerConsumption: String = ""

    public var batteryPower: String = ""

    private let readQueue = DispatchQueue(label: "selftestQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readPCBAStatus() {
                self.operationFailedBlockWithMsg("Read PCBA Status Error", block: failedBlock)
                return
            }
            if !self.readSelftestStatus() {
                self.operationFailedBlockWithMsg("Read Self Test Status Error", block: failedBlock)
                return
            }
            if !self.readBatteryDatas() {
                self.operationFailedBlockWithMsg("Read Battery Datas Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readPCBAStatus() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readPCBAStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.pcbaStatus = MKMTSwiftValue.string(result?["status"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readSelftestStatus() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readSelftestStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let binary = self.binaryByhex(MKMTSwiftValue.string(result?["status"]))
            if binary.count >= 8 {
                self.gps = String(Array(binary)[7])
                self.acceData = String(Array(binary)[6])
                self.flash = String(Array(binary)[5])
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBatteryDatas() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readBatteryInformation(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.workTimes = MKMTSwiftValue.string(result?["workTimes"])
            self.advCount = MKMTSwiftValue.string(result?["advCount"])
            self.flashOperationCount = MKMTSwiftValue.string(result?["flashOperationCount"])
            self.axisWakeupTimes = MKMTSwiftValue.string(result?["axisWakeupTimes"])
            self.blePostionTimes = MKMTSwiftValue.string(result?["blePostionTimes"])
            self.wifiPostionTimes = MKMTSwiftValue.string(result?["wifiPostionTimes"])
            self.gpsPostionTimes = MKMTSwiftValue.string(result?["gpsPostionTimes"])
            self.loraPowerConsumption = MKMTSwiftValue.string(result?["loraPowerConsumption"])
            self.loraSendCount = MKMTSwiftValue.string(result?["loraSendCount"])
            self.batteryPower = MKMTSwiftValue.string(result?["batteryPower"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - private method

    private func binaryByhex(_ hex: String) -> String {
        let hexDic: [Character: String] = [
            "0": "0000", "1": "0001", "2": "0010", "3": "0011", "4": "0100",
            "5": "0101", "6": "0110", "7": "0111", "8": "1000", "9": "1001",
            "A": "1010", "a": "1010", "B": "1011", "b": "1011", "C": "1100",
            "c": "1100", "D": "1101", "d": "1101", "E": "1110", "e": "1110",
            "F": "1111", "f": "1111",
        ]
        var binaryString = ""
        for char in hex {
            binaryString += hexDic[char] ?? ""
        }
        return binaryString
    }

    private func operationFailedBlockWithMsg(_ msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "selftest",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
