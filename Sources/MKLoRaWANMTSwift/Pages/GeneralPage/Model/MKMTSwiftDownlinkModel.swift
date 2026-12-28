//
//  MKMTSwiftDownlinkModel.swift
//  MKLoRaWANMTSwift
//

import Foundation

import MKLoRaSwiftCommonModule

/// Downlink Positioning Strategy 模型（对应 OC `MKMTDownlinkModel`）
public class MKMTSwiftDownlinkModel: NSObject, MKLoRaSwiftDownlinkPageProtocol {

    public var positioningStrategy: Int = 0

    public var strategyDataList: [String] {
        ["WIFI", "BLE", "GPS", "WIFI+GPS", "BLE+GPS", "WIFI+BLE", "WIFI+BLE+GPS"]
    }

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        MKMTSwiftInterface.mt_readDownlinkPositioningStrategy(sucBlock: { returnData in
            let result = returnData["result"] as? [String: Any]
            self.positioningStrategy = MKMTSwiftValue.int(result?["strategy"])
            sucBlock()
        }, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        MKMTSwiftInterface.mt_configDownlinkPositioningStrategy(MKMTSwiftPositioningStrategy(rawValue: positioningStrategy) ?? .wifi,
                                                                sucBlock: {
                                                                    sucBlock()
                                                                }, failedBlock: { error in
                                                                    failedBlock(error as NSError)
                                                                })
    }
}
