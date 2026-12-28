//
//  MKMTSwiftModuleNotification.swift
//  MKLoRaWANMTSwift
//

import Foundation

/// MT 模块内部使用的通知名（SDK 层的通知名见 `MKMTSwiftDefines.swift`）
public extension Notification.Name {

    /// 返回扫描页面
    static let mk_mt_popToRootViewControllerNotification =
        Notification.Name("mk_mt_popToRootViewControllerNotification")

    /// DFU 升级完成后中央管理器被销毁
    static let mk_mt_centralDeallocNotification =
        Notification.Name("mk_mt_centralDeallocNotification")

    /// 进入 Debugger 模式
    static let mk_mt_startDebuggerMode = Notification.Name("mk_mt_startDebuggerMode")

    /// 退出 Debugger 模式
    static let mk_mt_stopDebuggerMode = Notification.Name("mk_mt_stopDebuggerMode")

    /// 需要关闭当前弹窗
    static let mk_mt_needDismissAlert = Notification.Name("mk_mt_needDismissAlert")

    /// DFU 升级开始
    static let mk_mt_startDfuProcessNotification =
        Notification.Name("mk_mt_startDfuProcessNotification")

    /// DFU 升级状态变化（userInfo: isUpdating）
    static let mk_mt_dfuStateChangedNotification =
        Notification.Name("mk_mt_dfuStateChangedNotification")
}
