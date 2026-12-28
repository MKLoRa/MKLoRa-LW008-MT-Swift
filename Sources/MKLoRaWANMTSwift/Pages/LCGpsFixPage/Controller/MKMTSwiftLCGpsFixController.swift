//
//  MKMTSwiftLCGpsFixController.swift
//  MKLoRaWANMTSwift
//

import UIKit

import MKLoRaSwiftCommonModule

/// GPS Fix（L76C）页（对应 OC `MKMTLCGpsFixController`）
@MainActor
public enum MKMTSwiftLCGpsFixController {

    public static func controller() -> UIViewController {
        let vc = MKLoRaSwiftLCGpsFixController()
        vc.pageProtocol = MKMTSwiftLCGpsFixModel()
        return vc
    }
}
