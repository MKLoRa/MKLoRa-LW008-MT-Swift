//
//  MKMTSwiftBleSettingsModel.swift
//  MKLoRaWANMTSwift
//

import UIKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

/// Bluetooth Settings 页数据模型（对应 OC `MKMTBleSettingsModel`）
public class MKMTSwiftBleSettingsModel: NSObject, MKLoRaSwiftBleSettingsPageProtocol {

    public var advName: String = ""

    /// Tx Power 档位索引
    public var txPower: Int = 0

    /// MT 不支持 ADV Interval
    public var interval: String = ""

    /// MT 不支持 Beacon Mode
    public var beaconMode: Bool = false

    /// 1~60
    public var timeout: String = ""

    public var needPassword: Bool = false

    /// 设置密码、Toast 需要页面视图，由 General 页面在 push 时赋值
    public weak var settingsController: UIViewController?

    private var passwordAsciiStr: String = ""

    private var confirmAsciiStr: String = ""

    private let readQueue = DispatchQueue(label: "BleSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - MKLoRaSwiftBleSettingsPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readAdvName() {
                self.operationFailedBlockWithMsg("Read Device Name Error", block: failedBlock)
                return
            }
            if !self.readBroadcastTimeout() {
                self.operationFailedBlockWithMsg("Read Broadcast Timeout Error", block: failedBlock)
                return
            }
            if !self.readNeedPassword() {
                self.operationFailedBlockWithMsg("Read Need Password Error", block: failedBlock)
                return
            }
            if !self.readTxPower() {
                self.operationFailedBlockWithMsg("Read Tx Power Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlockWithMsg("Opps！Save failed. Please check the input characters and try again.",
                                                 block: failedBlock)
                return
            }
            if !self.configAdvName() {
                self.operationFailedBlockWithMsg("Config Device Name Error", block: failedBlock)
                return
            }
            if !self.configBroadcastTimeout() {
                self.operationFailedBlockWithMsg("Config Broadcast Timeout Error", block: failedBlock)
                return
            }
            if !self.configNeedPassword() {
                self.operationFailedBlockWithMsg("Config Need Password Error", block: failedBlock)
                return
            }
            if !self.configTxPower() {
                self.operationFailedBlockWithMsg("Config Tx Power Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public var hasLoginPassword: Bool {
        MKMTSwiftConnectModel.shared.hasPassword
    }

    public func bleSettingsPageDidSelectChangePassword() {
        Task { @MainActor in
            self.configPassword()
        }
    }

    public func bleSettingsPageTxPowerValues() -> [String] {
        txPowerValues()
    }

    public var bleSettingsPageHideBeaconMode: Bool { true }

    // MARK: - interface

    private func readAdvName() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readDeviceName(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.advName = MKMTSwiftValue.string(result?["deviceName"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAdvName() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configDeviceName(advName, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBroadcastTimeout() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readBroadcastTimeout(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.timeout = MKMTSwiftValue.string(result?["timeout"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBroadcastTimeout() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configBroadcastTimeout(MKMTSwiftValue.int(timeout), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNeedPassword() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readConnectationNeedPassword(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.needPassword = MKMTSwiftValue.bool(result?["need"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNeedPassword() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configNeedPassword(needPassword, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readTxPower() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_readTxPower(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.txPower = self.fetchTxPowerValueString(MKMTSwiftValue.string(result?["txPower"]))
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTxPower() -> Bool {
        var success = false
        MKMTSwiftInterface.mt_configTxPower(MKMTSwiftTxPower(rawValue: txPower) ?? .neg4dBm, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - private method

    private func txPowerValues() -> [String] {
        ["-40dBm", "-20dBm", "-16dBm", "-12dBm", "-8dBm", "-4dBm",
         "0dBm", "2dBm", "3dBm", "4dBm", "5dBm", "6dBm", "7dBm", "8dBm"]
    }

    private func configPassword() {
        let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: {
        })

        let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            Task { @MainActor in
                self?.setPasswordToDevice()
            }
        })
        let passwordField = MKSwiftAlertViewTextField(textValue: "",
                                                      placeholder: "Enter new password",
                                                      textFieldType: .normal,
                                                      maxLength: 8,
                                                      handler: { [weak self] text in
                                                          guard let self = self else { return }
                                                          self.passwordAsciiStr = text
                                                      })

        let confirmField = MKSwiftAlertViewTextField(textValue: "",
                                                     placeholder: "Enter new password again",
                                                     textFieldType: .normal,
                                                     maxLength: 8,
                                                     handler: { [weak self] text in
                                                         guard let self = self else { return }
                                                         self.confirmAsciiStr = text
                                                     })

        let msg = "Note:The password should be 8 characters."
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.addAction(confirmAction)
        alertView.addTextField(passwordField)
        alertView.addTextField(confirmField)
        alertView.showAlert(title: "Change Password",
                            message: msg,
                            notificationName: Notification.Name.mk_mt_needDismissAlert.rawValue)
    }

    private func setPasswordToDevice() {
        Task { @MainActor in
            let password = passwordAsciiStr
            let confirmpassword = confirmAsciiStr
            guard let settingView = settingsController?.view else { return }
            if !MKValid.isStringValid(password) || !MKValid.isStringValid(confirmpassword)
                || password.count != 8 || confirmpassword.count != 8 {
                settingView.showCentralToast("The password should be 8 characters.Please try again.")
                return
            }
            if password != confirmpassword {
                settingView.showCentralToast("Password do not match! Please try again.")
                return
            }
            MKSwiftHudManager.shared.showHUD(with: "Setting...", in: settingView, isPenetration: false)
            MKMTSwiftInterface.mt_configPassword(password, sucBlock: { [weak self] in
                Task { @MainActor in
                    MKSwiftHudManager.shared.hide()
                    self?.settingsController?.view.showCentralToast("Success")
                }
            }, failedBlock: { [weak self] error in
                Task { @MainActor in
                    MKSwiftHudManager.shared.hide()
                    self?.settingsController?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
                }
            })
        }
    }

    private func operationFailedBlockWithMsg(_ msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "BleSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if advName.count > 16 {
            return false
        }
        if !MKValid.isStringValid(timeout)
            || MKMTSwiftValue.int(timeout) < 1
            || MKMTSwiftValue.int(timeout) > 60 {
            return false
        }
        return true
    }

    private func fetchTxPowerValueString(_ txPower: String) -> Int {
        switch txPower {
        case "-40dBm": return 0
        case "-20dBm": return 1
        case "-16dBm": return 2
        case "-12dBm": return 3
        case "-8dBm": return 4
        case "-4dBm": return 5
        case "0dBm": return 6
        case "2dBm": return 7
        case "3dBm": return 8
        case "4dBm": return 9
        case "5dBm": return 10
        case "6dBm": return 11
        case "7dBm": return 12
        case "8dBm": return 13
        default: return 5
        }
    }
}
