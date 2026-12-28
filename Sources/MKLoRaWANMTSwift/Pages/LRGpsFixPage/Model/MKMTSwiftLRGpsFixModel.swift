//
//  MKMTSwiftLRGpsFixModel.swift
//  MKLoRaWANMTSwift
//

import Foundation

import MKBaseSwiftModule

/// GPS Fix（LR1110）页数据模型（对应 OC `MKMTLRGpsFixModel`）
public class MKMTSwiftLRGpsFixModel: NSObject {

    /// Positioning Times 1~5
    public var timeout: String = ""

    /// Statellite Threshold 4~10
    public var threshold: String = ""

    /// 0:DAS 1:Customer
    public var dataType: Int = 0

    /// 0:GPS 1:Beidou 2:GPS&Beidou
    public var postionSystem: Int = 0

    public var aiding = false

    public var latitude: String = ""

    public var longitude: String = ""

    public var start = false

    public var end = false

    private let readQueue = DispatchQueue(label: "LRGpsFixQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readPositioningTimeout() {
                self.operationFailedBlockWithMsg("Read Positioning Timeout Error", block: failedBlock)
                return
            }
            if !self.readStatelliteThreshold() {
                self.operationFailedBlockWithMsg("Read Statellite Threshold Error", block: failedBlock)
                return
            }
            if !self.readGPSDataType() {
                self.operationFailedBlockWithMsg("Read GPS Data Type Error", block: failedBlock)
                return
            }
            if !self.readPositioningSystem() {
                self.operationFailedBlockWithMsg("Read Positioning System Error", block: failedBlock)
                return
            }
            if !self.readAiding() {
                self.operationFailedBlockWithMsg("Read Autonomous Aiding Error", block: failedBlock)
                return
            }
            if !self.readLatitudeLongitude() {
                self.operationFailedBlockWithMsg("Read Latitude Longitude Error", block: failedBlock)
                return
            }
            if !self.readEphemerisStart() {
                self.operationFailedBlockWithMsg("Read Notify On Ephemeris Start Error", block: failedBlock)
                return
            }
            if !self.readEphemerisEnd() {
                self.operationFailedBlockWithMsg("Read Notify On Ephemeris End Error", block: failedBlock)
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
            if !self.configPositioningTimeout() {
                self.operationFailedBlockWithMsg("Config Positioning Timeout Error", block: failedBlock)
                return
            }
            if !self.configStatelliteThreshold() {
                self.operationFailedBlockWithMsg("Config Statellite Threshold Error", block: failedBlock)
                return
            }
            if !self.configGPSDataType() {
                self.operationFailedBlockWithMsg("Config GPS Data Type Error", block: failedBlock)
                return
            }
            if !self.configPositioningSystem() {
                self.operationFailedBlockWithMsg("Config Positioning System Error", block: failedBlock)
                return
            }
            if !self.configAiding() {
                self.operationFailedBlockWithMsg("Config Autonomous Aiding Error", block: failedBlock)
                return
            }
            if self.aiding {
                if !self.configLatitudeLongitude() {
                    self.operationFailedBlockWithMsg("Config Latitude Longitude Error", block: failedBlock)
                    return
                }
                if !self.configEphemerisStart() {
                    self.operationFailedBlockWithMsg("Config Notify On Ephemeris Start Error", block: failedBlock)
                    return
                }
                if !self.configEphemerisEnd() {
                    self.operationFailedBlockWithMsg("Config Notify On Ephemeris End Error", block: failedBlock)
                    return
                }
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readPositioningTimeout() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLRPositioningTimeout(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.timeout = MKMTSwiftValue.string(result?["timeout"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPositioningTimeout() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configLRPositioningTimeout(MKMTSwiftValue.int(timeout), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readStatelliteThreshold() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLRStatelliteThreshold(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.threshold = MKMTSwiftValue.string(result?["number"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configStatelliteThreshold() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configLRStatelliteThreshold(MKMTSwiftValue.int(threshold), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readGPSDataType() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLRGPSDataType(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.dataType = MKMTSwiftValue.int(result?["dataType"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configGPSDataType() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configLRGPSDataType(MKMTSwiftDataFormat(rawValue: dataType) ?? .das, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPositioningSystem() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLRPositioningSystem(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.postionSystem = MKMTSwiftValue.int(result?["type"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPositioningSystem() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configLRPositioningSystem(MKMTSwiftPositioningSystem(rawValue: postionSystem) ?? .gps, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAiding() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLRAutonomousAiding(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.aiding = MKMTSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAiding() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configLRAutonomousAiding(aiding, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLatitudeLongitude() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLRLatitudeLongitude(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.longitude = MKMTSwiftValue.string(result?["longitude"])
            self.latitude = MKMTSwiftValue.string(result?["latitude"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLatitudeLongitude() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configLRLatitude(MKMTSwiftValue.int(latitude),
                                               longitude: MKMTSwiftValue.int(longitude),
                                               sucBlock: {
                                                   success = true
                                                   self.semaphore.signal()
                                               }, failedBlock: { _ in
                                                   self.semaphore.signal()
                                               })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readEphemerisStart() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLRNotifyOnEphemerisStartStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.start = MKMTSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configEphemerisStart() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configLRNotifyOnEphemerisStartStatus(start, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readEphemerisEnd() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readLRNotifyOnEphemerisEndStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.end = MKMTSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configEphemerisEnd() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configLRNotifyOnEphemerisEndStatus(end, sucBlock: {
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
            let error = NSError(domain: "LRGpsFixParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if !MKValid.isStringValid(timeout)
            || MKMTSwiftValue.int(timeout) < 1 || MKMTSwiftValue.int(timeout) > 5 {
            return false
        }
        if !MKValid.isStringValid(threshold)
            || MKMTSwiftValue.int(threshold) < 4 || MKMTSwiftValue.int(threshold) > 10 {
            return false
        }
        if aiding {
            if !MKValid.isStringValid(latitude)
                || MKMTSwiftValue.int(latitude) < -9000000 || MKMTSwiftValue.int(latitude) > 9000000 {
                return false
            }
            if !MKValid.isStringValid(longitude)
                || MKMTSwiftValue.int(longitude) < -18000000 || MKMTSwiftValue.int(longitude) > 18000000 {
                return false
            }
        }
        return true
    }
}
