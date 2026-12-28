//
//  MKMTSwiftDeviceInfoController.swift
//  MKLoRaWANMTSwift
//

import UIKit

import MKLoRaSwiftCommonModule

/// Device Information 页（对应 OC `MKMTDeviceInfoController`）
///
/// 公共库的 `MKLoRaSwiftDeviceInfoController` 未开放继承，这里通过工厂方法
/// 组装控制器和数据模型，页面行为与 OC 子类一致。
@MainActor
public enum MKMTSwiftDeviceInfoController {

    public static func controller() -> UIViewController {
        let vc = MKLoRaSwiftDeviceInfoController()
        let model = MKMTSwiftDeviceInfoModel()
        model.controller = vc
        vc.pageProtocol = model
        return vc
    }
}
