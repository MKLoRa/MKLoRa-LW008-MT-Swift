//
//  MKMTSwiftModuleRouter.swift
//  MKLoRaWANMTSwift
//

import UIKit

import MKLoRaSwiftCommonModule

/// 模块页面路由（替代 OC CTMediator 的 `Target_LoRaWANMT_Module`）
///
/// OC 通过 `Action_LoRaWANMT_Module_ScanController:` / `Action_LoRaWANMT_Module_AboutController:`
/// 对外提供页面，Swift 直接用静态方法返回控制器，宿主自行决定 push 还是 present。
@MainActor
public enum MKMTSwiftModuleRouter {

    /// 扫描页面
    public static func scanController() -> UIViewController {
        MKMTSwiftScanController()
    }

    /// 关于页面
    public static func aboutController() -> UIViewController {
        let vc = MKLoRaSwiftAboutController()
        vc.pageProtocol = MKMTSwiftAboutModel()
        return vc
    }
}
