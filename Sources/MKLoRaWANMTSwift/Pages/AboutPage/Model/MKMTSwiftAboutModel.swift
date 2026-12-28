//
//  MKMTSwiftAboutModel.swift
//  MKLoRaWANMTSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// About 页面数据模型（对应 OC `MKMTAboutModel`）
public class MKMTSwiftAboutModel: MKLoRaSwiftAboutPageProtocol {

    public var appName = ""

    public var appVersionLabel = ""

    public var firmwareLabel = ""

    public init() {
        appName = "LW008-MT"
        // 与 OC 一致：App 版本号写死在模型里
        appVersionLabel = "APP Version:1.0.4"
        firmwareLabel = "FW Version:V1.0"
    }

    public var aboutIcon: UIImage? {
        MKMTSwiftResource.icon(name: "mt_aboutIcon")
    }

    public var bottomIcon: UIImage? {
        MKMTSwiftResource.icon(name: "mt_aboutBottomIcon")
    }
}
