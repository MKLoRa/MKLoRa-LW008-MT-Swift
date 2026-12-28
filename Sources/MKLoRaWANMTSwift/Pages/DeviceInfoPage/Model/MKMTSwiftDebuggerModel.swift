//
//  MKMTSwiftDebuggerModel.swift
//  MKLoRaWANMTSwift
//

import Foundation

import MKLoRaSwiftCommonModule

/// Debugger 页数据模型（对应 OC `MKMTDebuggerModel`）
public class MKMTSwiftDebuggerModel: NSObject, MKLoRaSwiftDebuggerPageProtocol, MKMTSwiftCentralManagerLogDelegate {

    /// 设备 mac 地址，由控制器赋值
    public var macAddress: String = ""

    private var logBlock: ((String) -> Void)?

    public var isDeviceConnected: Bool {
        MKMTSwiftCentralManager.shared.connectStatus == .connected
    }

    // MARK: - MKLoRaSwiftDebuggerPageProtocol

    public func fetchLogData(sucBlock: @escaping ([[String: Any]]) -> Void,
                             failedBlock: @escaping (NSError) -> Void) {
        MKLoRaSwiftLogDatabaseManager.readLocalLogs(macAddress: macAddress,
                                                    databaseName: "MKMTLogDB",
                                                    tableName: "MKMTLogDataTable",
                                                    sucBlock: sucBlock,
                                                    failedBlock: failedBlock)
    }

    public func deleteAllLogs(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        MKLoRaSwiftLogDatabaseManager.deleteDatas(macAddress: macAddress,
                                                  databaseName: "MKMTLogDB",
                                                  tableName: "MKMTLogDataTable",
                                                  sucBlock: sucBlock,
                                                  failedBlock: failedBlock)
    }

    public func insertLogDatas(_ logList: [[String: Any]],
                               macAddress: String,
                               sucBlock: @escaping () -> Void,
                               failedBlock: @escaping (NSError) -> Void) {
        MKLoRaSwiftLogDatabaseManager.insertLogDatas(logList,
                                                     macAddress: macAddress,
                                                     databaseName: "MKMTLogDB",
                                                     tableName: "MKMTLogDataTable",
                                                     sucBlock: sucBlock,
                                                     failedBlock: failedBlock)
    }

    public func startDebuggerMode(logBlock: @escaping (String) -> Void) {
        self.logBlock = logBlock
        MKMTSwiftCentralManager.shared.logDelegate = self
        _ = MKMTSwiftCentralManager.shared.notifyLogData(true)
    }

    public func stopDebuggerMode() {
        logBlock = nil
        _ = MKMTSwiftCentralManager.shared.notifyLogData(false)
    }

    public func debuggerModeStartNotificationName() -> String? {
        Notification.Name.mk_mt_startDebuggerMode.rawValue
    }

    public func debuggerModeStopNotificationName() -> String? {
        Notification.Name.mk_mt_stopDebuggerMode.rawValue
    }

    public func popToRootViewControllerNotificationName() -> String? {
        Notification.Name.mk_mt_popToRootViewControllerNotification.rawValue
    }

    public func peripheralConnectStateChangedNotificationName() -> String? {
        Notification.Name.mk_mt_peripheralConnectStateChangedNotification.rawValue
    }

    // MARK: - MKMTSwiftCentralManagerLogDelegate

    public func mk_mt_receiveLog(_ deviceLog: String) {
        guard let logBlock = logBlock, !deviceLog.isEmpty else {
            return
        }
        logBlock(deviceLog)
    }
}
