//
//  MKMTSwiftDeviceModeController.swift
//  MKLoRaWANMTSwift
//

import UIKit

import MKLoRaSwiftCommonModule

/// Device Mode 页（对应 OC `MKMTDeviceModeController`）
@MainActor
public enum MKMTSwiftDeviceModeController {

    public static func controller() -> UIViewController {
        let vc = MKLoRaSwiftDeviceModeController()
        vc.pageProtocol = MKMTSwiftDeviceModeModel()
        return vc
    }
}
