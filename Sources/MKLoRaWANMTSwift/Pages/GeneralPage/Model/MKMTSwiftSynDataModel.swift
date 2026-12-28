//
//  MKMTSwiftSynDataModel.swift
//  MKLoRaWANMTSwift
//

import UIKit

import MKBaseSwiftModule
import MKSwiftBleModule
import MKLoRaSwiftCommonModule

/// 本地数据同步页数据模型（对应 OC `MKMTSynDataModel`）
public class MKMTSwiftSynDataModel: NSObject, MKLoRaSwiftSynDataPageProtocol, MKMTSwiftStorageDataDelegate {

    private var receiveHandler: ((String) -> Void)?

    private lazy var formatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "YYYY/MM/dd hh:mm:ss"
        return formatter
    }()

    // MARK: - 设备通信

    public func readNumberOfDaysStoredData(days: Int,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (NSError) -> Void) {
        MKMTSwiftInterface.mt_readNumberOfDaysStoredData(days, sucBlock: sucBlock, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    public func pauseSendLocalData(_ pause: Bool,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (NSError) -> Void) {
        MKMTSwiftInterface.mt_pauseSendLocalData(pause, sucBlock: sucBlock, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    public func clearAllDatas(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        MKMTSwiftInterface.mt_clearAllDatas(sucBlock: sucBlock, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    public func startReceiveStorageData(handler: @escaping (String) -> Void) {
        receiveHandler = handler
        _ = MKMTSwiftCentralManager.shared.notifyStorageData(true)
        MKMTSwiftCentralManager.shared.dataDelegate = self
    }

    public func stopReceiveStorageData() {
        _ = MKMTSwiftCentralManager.shared.notifyStorageData(false)
    }

    public func keepAlive() {
        MKMTSwiftInterface.mt_readThreeAxisWakeupConditions(sucBlock: { _ in
        }, failedBlock: { _ in
        })
    }

    // MARK: - 数据解析

    public func parseSynDataSummary(_ content: String) -> [String: Any] {
        let number = MKSwiftBleSDKAdopter.getDecimalWithHex(content, range: NSRange(location: 8, length: 2))
        let totalSum = MKSwiftBleSDKAdopter.getDecimalStringWithHex(content,
                                                                    range: NSRange(location: 10, length: 4))
        return [
            "dataNumber": NSNumber(value: number),
            "totalSum": MKValid.safeString(totalSum),
        ]
    }

    public func parseSynDataContent(_ content: String) -> [[String: Any]] {
        let content = String(content.dropFirst(10))
        var index = 0
        var dataList: [[String: Any]] = []
        let date = formatter.string(from: Date())
        while index < content.count {
            if index >= content.count {
                break
            }
            let subLen = MKSwiftBleSDKAdopter.getDecimalWithHex(content, range: NSRange(location: index, length: 2))
            index += 2
            if content.count < (index + subLen * 2) {
                break
            }
            let subContent = (content as NSString).substring(with: NSRange(location: index, length: subLen * 2))
            index += subLen * 2
            let dic: [String: Any] = [
                "date": date,
                "rawData": subContent,
            ]
            dataList.append(dic)
        }
        return dataList
    }

    // MARK: - 本地缓存

    public func readLocalData(sucBlock: @escaping ([[String: Any]]) -> Void,
                              failedBlock: @escaping (NSError) -> Void) {
        MKLoRaSwiftSyncDatabaseManager.readDataList(databaseName: "LoRaWANMTDB",
                                                   tableName: "LoRaWANMTTable",
                                                   sucBlock: sucBlock,
                                                   failedBlock: failedBlock)
    }

    @discardableResult
    public func clearLocalData() -> Bool {
        MKLoRaSwiftSyncDatabaseManager.clearDataTable(databaseName: "LoRaWANMTDB",
                                                     tableName: "LoRaWANMTTable")
    }

    public func saveLocalDataList(_ dataList: [[String: Any]],
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (NSError) -> Void) {
        MKLoRaSwiftSyncDatabaseManager.insertDataList(dataList,
                                                     databaseName: "LoRaWANMTDB",
                                                     tableName: "LoRaWANMTTable",
                                                     sucBlock: sucBlock,
                                                     failedBlock: failedBlock)
    }

    // MARK: - 页面配置

    public var synDataPageTitle: String { "Local Data Sync" }

    public var synDataPageExportFileName: String { "LoRaWAN-MT Data.txt" }

    public var synDataPageDaysKey: String { "mt_readRecordDataDayNumKey" }

    public var synDataPageTotalSumKey: String { "mt_recordDataTotalSumKey" }

    public var synDataPageShowMacAddress: Bool { false }

    public var synDataPageShowRSSI: Bool { false }

    public var synDataPageShowDeviceType: Bool { false }

    public var synDataPageExportDetail: Bool { false }

    public var synDataPagePauseOnBack: Bool { true }

    public func synDataPageIcon(type: MKLoRaSwiftSynDataPageIconType) -> UIImage? {
        switch type {
        case .syncEnable:
            return MKMTSwiftResource.icon(name: "mt_sync_enableIcon")
        case .syncDisable:
            return MKMTSwiftResource.icon(name: "mt_sync_disableIcon")
        case .deleteEnable:
            return MKMTSwiftResource.icon(name: "mt_delete_enableIcon")
        case .deleteDisable:
            return MKMTSwiftResource.icon(name: "mt_delete_disableIcon")
        case .exportEnable:
            return MKMTSwiftResource.icon(name: "mt_export_enableIcon")
        case .exportDisable:
            return MKMTSwiftResource.icon(name: "mt_export_disableIcon")
        }
    }

    // MARK: - MKMTSwiftStorageDataDelegate

    public func mk_mt_receiveStorageData(_ content: String) {
        receiveHandler?(content)
    }
}
