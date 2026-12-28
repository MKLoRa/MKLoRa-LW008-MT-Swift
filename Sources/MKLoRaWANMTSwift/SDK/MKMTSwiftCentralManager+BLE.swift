//
//  MKMTSwiftCentralManager+BLE.swift
//  MKLoRaWANMTSwiftSDK
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

// MARK: - MKSwiftBleScanProtocol
extension MKMTSwiftCentralManager {

    public func centralManagerDiscoverPeripheral(_ peripheral: CBPeripheral,
                                                 advertisementData: MKBleAdvInfo) {
        let dataModel = parseModel(with: advertisementData, peripheral: peripheral)
        guard !dataModel.isEmpty else {
            return
        }
        if Thread.isMainThread {
            delegate?.mk_mt_receiveDevice(dataModel)
        } else {
            DispatchQueue.main.async { [weak self] in
                self?.delegate?.mk_mt_receiveDevice(dataModel)
            }
        }
    }

    public func centralManagerStartScan() {
        logToLocal("开始扫描")
        delegate?.mk_mt_startScan()
    }

    public func centralManagerStopScan() {
        logToLocal("停止扫描")
        delegate?.mk_mt_stopScan()
    }

    private func parseModel(with advertisementData: MKBleAdvInfo,
                            peripheral: CBPeripheral) -> [String: Any] {
        guard advertisementData.rssi.intValue != 127,
              let serviceData = advertisementData.serviceData?[CBUUID(string: "AA09")],
              serviceData.count == 10 else {
            return [:]
        }
        let content = MKSwiftBleSDKAdopter.hexStringFromData(serviceData)
        let hex = content as NSString
        let deviceType = hex.substring(with: NSRange(location: 0, length: 2))
        let txPower = MKSwiftBleSDKAdopter.signedHexTurnToInt(hex.substring(with: NSRange(location: 2, length: 2)))
        let deviceState = MKSwiftBleSDKAdopter.getDecimalStringWithHex(content,
                                                                        range: NSRange(location: 4, length: 2))

        let tempState = hex.substring(with: NSRange(location: 6, length: 2))
        let binary = MKSwiftBleSDKAdopter.binaryByhex(tempState) as NSString

        let lowPower = binary.substring(with: NSRange(location: 7, length: 1)) == "1"
        let needPassword = binary.substring(with: NSRange(location: 6, length: 1)) == "1"
        let idle = binary.substring(with: NSRange(location: 5, length: 1)) == "1"
        let move = binary.substring(with: NSRange(location: 4, length: 1)) == "1"

        let tempMac = hex.substring(with: NSRange(location: 8, length: 12)).uppercased() as NSString
        let macAddress = String(format: "%@:%@:%@:%@:%@:%@",
                                tempMac.substring(with: NSRange(location: 0, length: 2)),
                                tempMac.substring(with: NSRange(location: 2, length: 2)),
                                tempMac.substring(with: NSRange(location: 4, length: 2)),
                                tempMac.substring(with: NSRange(location: 6, length: 2)),
                                tempMac.substring(with: NSRange(location: 8, length: 2)),
                                tempMac.substring(with: NSRange(location: 10, length: 2)))

        logToLocal("扫描到设备:" + content)

        var model: [String: Any] = [
            "rssi": advertisementData.rssi,
            "peripheral": peripheral,
            "deviceName": advertisementData.localName ?? "",
            "deviceType": deviceType,
            "txPower": txPower,
            "deviceState": deviceState,
            "lowPower": lowPower,
            "needPassword": needPassword,
            "idle": idle,
            "move": move,
            "macAddress": macAddress,
        ]
        if let connectable = advertisementData.isConnectable {
            model["connectable"] = connectable
        }
        return model
    }
}

// MARK: - MKSwiftBleCentralManagerStateProtocol
extension MKMTSwiftCentralManager {

    public func centralManagerStateChanged(_ state: MKSwiftCentralManagerState) {
        logToLocal("蓝牙中心改变:\(state == .enable ? 1 : 0)")
        NotificationCenter.default.post(name: .mk_mt_centralManagerStateChangedNotification, object: nil)
    }

    public func peripheralConnectStateChanged(_ state: MKSwiftPeripheralConnectState) {
        // 连接成功的判断必须是发送密码成功之后
        switch state {
        case .unknown:
            connectStatus = .unknow
        case .connecting:
            connectStatus = .connecting
        case .connectedFailed:
            connectStatus = .connectedFailed
        case .disconnect:
            connectStatus = .disconnect
        case .connected:
            break
        }
        logToLocal("连接状态发生改变:\(connectStatus.rawValue)")
        NotificationCenter.default.post(name: .mk_mt_peripheralConnectStateChangedNotification, object: nil)
    }
}

// MARK: - 数据收发回调
extension MKMTSwiftCentralManager {

    public func peripheral(_ peripheral: CBPeripheral,
                           didUpdateValueFor characteristic: CBCharacteristic,
                           error: Error?) {
        if error != nil {
            logToLocal("+++++++++++++++++接收数据出错")
            return
        }
        guard let value = characteristic.value else { return }
        if characteristic.uuid != CBUUID(string: "AA05") {
            // 非日志
            saveToLogData(MKSwiftBleSDKAdopter.hexStringFromData(value), appToDevice: false)
        }
        if characteristic.uuid == CBUUID(string: "AA01") {
            // 引起设备断开连接的类型
            let content = MKSwiftBleSDKAdopter.hexStringFromData(value) as NSString
            guard content.length >= 12 else { return }
            NotificationCenter.default.post(name: .mk_mt_deviceDisconnectTypeNotification,
                                            object: nil,
                                            userInfo: ["type": content.substring(with: NSRange(location: 8, length: 2))])
            return
        }

        if characteristic.uuid == CBUUID(string: "AA03") {
            // 设备存储的数据
            let content = MKSwiftBleSDKAdopter.hexStringFromData(value)
            guard MKValidator.isValidString(content) else { return }
            dataDelegate?.mk_mt_receiveStorageData(content)
            return
        }

        if characteristic.uuid == CBUUID(string: "AA05") {
            // 日志
            guard let content = String(data: value, encoding: .utf8),
                  MKValidator.isValidString(content) else {
                return
            }
            saveToLogData(content, appToDevice: false)
            logDelegate?.mk_mt_receiveLog(content)
            return
        }
    }

    public func peripheral(_ peripheral: CBPeripheral,
                           didWriteValueFor characteristic: CBCharacteristic,
                           error: Error?) {
        if error != nil {
            logToLocal("发送数据出错")
        }
    }
}
