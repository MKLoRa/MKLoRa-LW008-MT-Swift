//
//  MKMTSwiftSelftestNewModel.swift
//  MKLoRaWANMTSwift
//

import Foundation

import MKBaseSwiftModule

/// Selftest（V1.0.9）页数据模型（对应 OC `MKMTSelftestNewModel`）
public class MKMTSwiftSelftestNewModel: NSObject {

    public var pcbaStatus: String = ""

    public var gps: String = ""

    public var acceData: String = ""

    public var flash: String = ""

    /// 0~20
    public var voltageThreshold1: Int = 0

    /// 1~1440
    public var sampleInterval1: String = ""

    /// 1~100
    public var sampleTimes1: String = ""

    /// 0~20
    public var voltageThreshold2: Int = 0

    /// 1~1440
    public var sampleInterval2: String = ""

    /// 1~100
    public var sampleTimes2: String = ""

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
            if !self.readLowPowerLoRaVoltageThreshold() {
                self.operationFailedBlockWithMsg("Read LoRa Voltage Threshold Error", block: failedBlock)
                return
            }
            if !self.readLowPowerLoRaMinSampleInterval() {
                self.operationFailedBlockWithMsg("Read LoRa Sample Interval Error", block: failedBlock)
                return
            }
            if !self.readLowPowerLoRaSampleTimes() {
                self.operationFailedBlockWithMsg("Read LoRa Sample Times Error", block: failedBlock)
                return
            }
            if !self.readLowPowerGPSVoltageThreshold() {
                self.operationFailedBlockWithMsg("Read GPS Voltage Threshold Error", block: failedBlock)
                return
            }
            if !self.readLowPowerGPSMinSampleInterval() {
                self.operationFailedBlockWithMsg("Read GPS Sample Interval Error", block: failedBlock)
                return
            }
            if !self.readLowPowerGPSSampleTimes() {
                self.operationFailedBlockWithMsg("Read GPS Sample Times Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlockWithMsg("Opps！Save failed. Please check the input characters and try again.",
                                                 block: failedBlock)
                return
            }
            if !self.configLowPowerLoRaVoltageThreshold() {
                self.operationFailedBlockWithMsg("Config LoRa Voltage Threshold Error", block: failedBlock)
                return
            }
            if !self.configLowPowerLoRaMinSampleInterval() {
                self.operationFailedBlockWithMsg("Config LoRa Sample Interval Error", block: failedBlock)
                return
            }
            if !self.configLowPowerLoRaSampleTimes() {
                self.operationFailedBlockWithMsg("Config LoRa Sample Times Error", block: failedBlock)
                return
            }
            if !self.configLowPowerGPSVoltageThreshold() {
                self.operationFailedBlockWithMsg("Config GPS Voltage Threshold Error", block: failedBlock)
                return
            }
            if !self.configLowPowerGPSMinSampleInterval() {
                self.operationFailedBlockWithMsg("Config GPS Sample Interval Error", block: failedBlock)
                return
            }
            if !self.configLowPowerGPSSampleTimes() {
                self.operationFailedBlockWithMsg("Config GPS Sample Times Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    private func validParams() -> Bool {
        if voltageThreshold1 < 0 || voltageThreshold1 > 20 {
            return false
        }
        if !MKValid.isStringValid(sampleInterval1)
            || MKMTSwiftValue.int(sampleInterval1) < 1 || MKMTSwiftValue.int(sampleInterval1) > 1440 {
            return false
        }
        if !MKValid.isStringValid(sampleTimes1)
            || MKMTSwiftValue.int(sampleTimes1) < 1 || MKMTSwiftValue.int(sampleTimes1) > 100 {
            return false
        }

        if voltageThreshold2 < 0 || voltageThreshold2 > 20 {
            return false
        }
        if !MKValid.isStringValid(sampleInterval2)
            || MKMTSwiftValue.int(sampleInterval2) < 1 || MKMTSwiftValue.int(sampleInterval2) > 1440 {
            return false
        }
        if !MKValid.isStringValid(sampleTimes2)
            || MKMTSwiftValue.int(sampleTimes2) < 1 || MKMTSwiftValue.int(sampleTimes2) > 100 {
            return false
        }
        return true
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

    private func readLowPowerLoRaVoltageThreshold() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLowPowerLoRaVoltageThreshold(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.voltageThreshold1 = MKMTSwiftValue.int(result?["threshold"]) - 44
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLowPowerLoRaVoltageThreshold() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configLowPowerLoRaVoltageThreshold(voltageThreshold1 + 44, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerLoRaMinSampleInterval() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLowPowerLoRaMinSampleInterval(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.sampleInterval1 = MKMTSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLowPowerLoRaMinSampleInterval() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configLowPowerLoRaMinSampleInterval(MKMTSwiftValue.int(sampleInterval1), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerLoRaSampleTimes() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLowPowerLoRaSampleTimes(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.sampleTimes1 = MKMTSwiftValue.string(result?["times"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLowPowerLoRaSampleTimes() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configLowPowerLoRaSampleTimes(MKMTSwiftValue.int(sampleTimes1), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerGPSVoltageThreshold() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLowPowerGPSVoltageThreshold(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.voltageThreshold2 = MKMTSwiftValue.int(result?["threshold"]) - 44
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLowPowerGPSVoltageThreshold() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configLowPowerGPSVoltageThreshold(voltageThreshold2 + 44, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerGPSMinSampleInterval() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLowPowerGPSMinSampleInterval(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.sampleInterval2 = MKMTSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLowPowerGPSMinSampleInterval() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configLowPowerGPSMinSampleInterval(MKMTSwiftValue.int(sampleInterval2), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerGPSSampleTimes() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLowPowerGPSSampleTimes(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.sampleTimes2 = MKMTSwiftValue.string(result?["times"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLowPowerGPSSampleTimes() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configLowPowerGPSSampleTimes(MKMTSwiftValue.int(sampleTimes2), sucBlock: {
            success = true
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
