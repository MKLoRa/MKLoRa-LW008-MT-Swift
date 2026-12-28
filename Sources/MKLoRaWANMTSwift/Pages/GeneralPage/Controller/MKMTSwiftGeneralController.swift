//
//  MKMTSwiftGeneralController.swift
//  MKLoRaWANMTSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

/// General Settings 页（对应 OC `MKMTGeneralController`）
public class MKMTSwiftGeneralController: MKSwiftBaseViewController {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftNormalTextCellModel] = []

    private var section1List: [MKSwiftNormalTextCellModel] = []

    private var section2List: [MKSwiftNormalTextCellModel] = []

    private var section3List: [MKSwiftNormalTextCellModel] = []

    private var section4List: [MKSwiftTextFieldCellModel] = []

    private var section5List: [MKSwiftTextSwitchCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    private lazy var dataModel: MKMTSwiftGeneralPageModel = MKMTSwiftGeneralPageModel()

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
        readDatasFromDevice()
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

    public override func rightButtonMethod() {
        saveDataToDevice()
    }

    // MARK: - interface

    private func readDatasFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.updateCellValues()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func saveDataToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        dataModel.configData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func updateCellValues() {
        let intervalModel = section4List[0]
        intervalModel.textFieldValue = dataModel.interval

        let axisStatusModel = section5List[0]
        axisStatusModel.isOn = dataModel.isOn
        tableView.reloadData()
    }

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        loadSection3Datas()
        loadSection4Datas()
        loadSection5Datas()

        for _ in 0 ..< 6 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Device Mode"
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Auxiliary Operation"
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Bluetooth Settings"
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "3-Axis Settings"
        section3List.append(cellModel)
    }

    private func loadSection4Datas() {
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = 0
        cellModel.msg = "Heartbeat Interval"
        cellModel.textPlaceholder = "300~86400"
        cellModel.textFieldType = .realNumberOnly
        cellModel.maxLength = 5
        cellModel.unit = "S"
        section4List.append(cellModel)
    }

    private func loadSection5Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "3-Axis Switch"
        section5List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "General Settings"
        rightButton.setImage(MKMTSwiftResource.icon(name: "mt_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-(MKLayout.safeAreaBottom + 49))
        }
    }
}

// MARK: - UITableViewDelegate
extension MKMTSwiftGeneralController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        10
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 0 && indexPath.row == 0 {
            // Device Mode
            let vc = MKMTSwiftDeviceModeController.controller()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 1 && indexPath.row == 0 {
            // Auxiliary Operation
            let rows = [
                MKLoRaSwiftAuxiliaryRowModel.row(title: "Downlink For Position", tapHandler: { fromViewController in
                    let vc = MKLoRaSwiftDownlinkController()
                    vc.pageProtocol = MKMTSwiftDownlinkModel()
                    fromViewController.navigationController?.pushViewController(vc, animated: true)
                }),
                MKLoRaSwiftAuxiliaryRowModel.row(title: "Shock Detection", tapHandler: { fromViewController in
                    let vc = MKLoRaSwiftVibrationController()
                    vc.pageProtocol = MKMTSwiftVibrationDataModel()
                    fromViewController.navigationController?.pushViewController(vc, animated: true)
                }),
                MKLoRaSwiftAuxiliaryRowModel.row(title: "ManDown Detection", tapHandler: { fromViewController in
                    let vc = MKLoRaSwiftManDownController()
                    vc.pageProtocol = MKMTSwiftManDownDataModel()
                    fromViewController.navigationController?.pushViewController(vc, animated: true)
                }),
                MKLoRaSwiftAuxiliaryRowModel.row(title: "Active State Count", tapHandler: { fromViewController in
                    let vc = MKMTSwiftActiveStateController()
                    fromViewController.navigationController?.pushViewController(vc, animated: true)
                }),
            ]
            let vc = MKLoRaSwiftAuxiliaryController(rows: rows)
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 2 && indexPath.row == 0 {
            // Bluetooth Settings
            let vc = MKLoRaSwiftBleSettingsController()
            let model = MKMTSwiftBleSettingsModel()
            model.settingsController = vc
            vc.pageProtocol = model
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 3 && indexPath.row == 0 {
            // 3-Axis Settings
            let vc = MKLoRaSwiftAxisSettingController()
            vc.pageProtocol = MKMTSwiftAxisSettingDataModel()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
    }
}

// MARK: - UITableViewDataSource
extension MKMTSwiftGeneralController: UITableViewDataSource {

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
            return MKMTSwiftConnectModel.shared.isV109 ? section5List.count : 0
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 4 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section4List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 5 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section5List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        switch indexPath.section {
        case 0:
            cell.dataModel = section0List[indexPath.row]
        case 1:
            cell.dataModel = section1List[indexPath.row]
        case 2:
            cell.dataModel = section2List[indexPath.row]
        default:
            cell.dataModel = section3List[indexPath.row]
        }
        return cell
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
extension MKMTSwiftGeneralController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue value: String) {
        if index == 0 {
            // Heartbeat Interval
            dataModel.interval = value
            let cellModel = section4List[0]
            cellModel.textFieldValue = value
            return
        }
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
extension MKMTSwiftGeneralController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // 3-Axis Switch
            dataModel.isOn = isOn
            let cellModel = section5List[0]
            cellModel.isOn = isOn
            return
        }
    }
}
