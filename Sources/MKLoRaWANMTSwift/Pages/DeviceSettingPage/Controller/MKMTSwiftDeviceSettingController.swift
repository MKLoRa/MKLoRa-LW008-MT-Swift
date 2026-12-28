//
//  MKMTSwiftDeviceSettingController.swift
//  MKLoRaWANMTSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

/// Device Settings 页（对应 OC `MKMTDeviceSettingController`）
public class MKMTSwiftDeviceSettingController: MKSwiftBaseViewController {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftNormalTextCellModel] = []

    private var section1List: [MKSwiftNormalTextCellModel] = []

    private var section2List: [MKSwiftTextButtonCellModel] = []

    private var section3List: [MKSwiftTextSwitchCellModel] = []

    private var section4List: [MKSwiftNormalTextCellModel] = []

    private var section5List: [MKSwiftNormalTextCellModel] = []

    private var section6List: [MKSwiftTextSwitchCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    private lazy var dataModel: MKMTSwiftDeviceSettingModel = MKMTSwiftDeviceSettingModel()

    private lazy var timeZoneList: [String] = {
        ["UTC-12:00", "UTC-11:30", "UTC-11:00", "UTC-10:30", "UTC-10:00", "UTC-09:30",
         "UTC-09:00", "UTC-08:30", "UTC-08:00", "UTC-07:30", "UTC-07:00", "UTC-06:30",
         "UTC-06:00", "UTC-05:30", "UTC-05:00", "UTC-04:30", "UTC-04:00", "UTC-03:30",
         "UTC-03:00", "UTC-02:30", "UTC-02:00", "UTC-01:30", "UTC-01:00", "UTC-00:30",
         "UTC+00:00", "UTC+00:30", "UTC+01:00", "UTC+01:30", "UTC+02:00", "UTC+02:30",
         "UTC+03:00", "UTC+03:30", "UTC+04:00", "UTC+04:30", "UTC+05:00", "UTC+05:30",
         "UTC+06:00", "UTC+06:30", "UTC+07:00", "UTC+07:30", "UTC+08:00", "UTC+08:30",
         "UTC+09:00", "UTC+09:30", "UTC+10:00", "UTC+10:30", "UTC+11:00", "UTC+11:30",
         "UTC+12:00", "UTC+12:30", "UTC+13:00", "UTC+13:30", "UTC+14:00"]
    }()

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        readDataFromDevice()
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        loadSectionDatas()
    }

    // MARK: - super method

    public override func leftButtonMethod() {
        NotificationCenter.default.post(name: .mk_mt_popToRootViewControllerNotification, object: nil)
    }

    // MARK: - interface

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.updateCellStates()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func configCurrentTimeZone(_ index: Int) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKMTSwiftInterface.mt_configTimeZone(index - 24, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.section2List[0]
            cellModel.dataListIndex = index
            self.dataModel.timeZone = index
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.reloadSections(IndexSet(integer: 2), with: .none)
        })
    }

    private func configShutdownPayload(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKMTSwiftInterface.mt_configShutdownPayloadStatus(isOn, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.section3List[0]
            cellModel.isOn = isOn
            self.dataModel.shutdownPayload = isOn
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.reloadSections(IndexSet(integer: 2), with: .none)
        })
    }

    private func configLowPowerPayload(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKMTSwiftInterface.mt_configLowPowerPayloadStatus(isOn, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.section3List[1]
            cellModel.isOn = isOn
            self.dataModel.lowPowerPayload = isOn
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.reloadRows(at: [IndexPath(row: 1, section: 3)], with: .none)
        })
    }

    private func updateCellStates() {
        let timeZoneModel = section2List[0]
        timeZoneModel.dataListIndex = dataModel.timeZone

        let shutdownModel = section3List[0]
        shutdownModel.isOn = dataModel.shutdownPayload

        let lowPowerPayloadModel = section3List[1]
        lowPowerPayloadModel.isOn = dataModel.lowPowerPayload

        tableView.reloadData()

        // 让 Picker 消失
        NotificationCenter.default.post(name: Notification.Name("mk_swift_dismissPickView"), object: nil)
    }

    // MARK: - 恢复出厂设置

    private func factoryReset() {
        let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: {
        })

        let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            guard let self = self else { return }
            self.sendResetCommandToDevice()
        })
        let msg = "After factory reset,all the data will be reseted to the factory values."
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.addAction(confirmAction)
        alertView.showAlert(title: "Factory Reset",
                            message: msg,
                            notificationName: Notification.Name.mk_mt_needDismissAlert.rawValue)
    }

    private func sendResetCommandToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKMTSwiftInterface.mt_factoryReset(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Factory reset successfully!Please reconnect the device.")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - 开关机

    private func powerOff() {
        let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: { [weak self] in
            guard let self = self else { return }
            self.tableView.reloadSections(IndexSet(integer: 6), with: .none)
        })

        let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            guard let self = self else { return }
            self.commandPowerOff()
        })
        let msg = "Are you sure to turn off the device? Please make sure the device has a button to turn on!"
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.addAction(confirmAction)
        alertView.showAlert(title: "Warning!",
                            message: msg,
                            notificationName: Notification.Name.mk_mt_needDismissAlert.rawValue)
    }

    private func commandPowerOff() {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKMTSwiftInterface.mt_powerOff(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            // 与 OC 一致：刷新 section 7（仅在存在时刷新，避免越界）
            if self.numberOfSections(in: self.tableView) > 7 {
                self.tableView.reloadSections(IndexSet(integer: 7), with: .none)
            }
        })
    }

    // MARK: - loadSections

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        loadSection3Datas()
        loadSection4Datas()
        loadSection5Datas()
        loadSection6Datas()

        for _ in 0 ..< 7 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Local Data Sync"
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Indicator Settings"
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "Current Time Zone"
        cellModel.dataList = timeZoneList
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Shutdown Payload"
        section3List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Low-power Payload"
        section3List.append(cellModel2)
    }

    private func loadSection4Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Device Information"
        section4List.append(cellModel)
    }

    private func loadSection5Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Factory Reset"
        section5List.append(cellModel)
    }

    private func loadSection6Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 2
        cellModel.msg = "Power Off"
        section6List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Device Settings"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-(MKLayout.safeAreaBottom + 49))
        }
    }
}

// MARK: - UITableViewDelegate
extension MKMTSwiftDeviceSettingController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 7 {
            return 0
        }
        return 10
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 0 && indexPath.row == 0 {
            // Local Data Sync
            let vc = MKLoRaSwiftSynDataController()
            vc.pageProtocol = MKMTSwiftSynDataModel()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 1 && indexPath.row == 0 {
            // Indicator Settings
            let vc = MKMTSwiftIndicatorSettingsController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 4 && indexPath.row == 0 {
            // Device Info
            let vc = MKMTSwiftDeviceInfoController.controller()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 5 && indexPath.row == 0 {
            // 恢复出厂设置
            factoryReset()
            return
        }
    }
}

// MARK: - UITableViewDataSource
extension MKMTSwiftDeviceSettingController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return section0List.count
        }
        if section == 1 {
            return section1List.count
        }
        if section == 2 {
            return section2List.count
        }
        if section == 3 {
            return section3List.count
        }
        if section == 4 {
            return section4List.count
        }
        if section == 5 {
            return section5List.count
        }
        if section == 6 {
            return section6List.count
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 2 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 3 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 6 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section6List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        switch indexPath.section {
        case 0:
            cell.dataModel = section0List[indexPath.row]
        case 1:
            cell.dataModel = section1List[indexPath.row]
        default:
            cell.dataModel = section4List[indexPath.row]
        }
        return cell
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
extension MKMTSwiftDeviceSettingController: MKSwiftTextButtonCellDelegate {

    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            // Current Time Zone
            configCurrentTimeZone(dataListIndex)
            return
        }
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
extension MKMTSwiftDeviceSettingController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Shutdown Payload
            configShutdownPayload(isOn)
            return
        }
        if index == 1 {
            // Low-power Payload
            configLowPowerPayload(isOn)
            return
        }
        if index == 2 {
            // Power Off
            powerOff()
            return
        }
    }
}
