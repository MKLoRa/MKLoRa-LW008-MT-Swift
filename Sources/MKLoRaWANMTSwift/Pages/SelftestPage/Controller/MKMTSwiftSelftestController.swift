//
//  MKMTSwiftSelftestController.swift
//  MKLoRaWANMTSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

/// Selftest Interface 页（对应 OC `MKMTSelftestController`）
public class MKMTSwiftSelftestController: MKSwiftBaseViewController {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKMTSwiftSelftestCellModel] = []

    private var section1List: [MKMTSwiftPCBAStatusCellModel] = []

    private var section2List: [MKMTSwiftBatteryInfoCellModel] = []

    private var section3List: [MKSwiftButtonMsgCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    private lazy var dataModel: MKMTSwiftSelftestModel = MKMTSwiftSelftestModel()

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDataFromDevice()
    }

    // MARK: - interface

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.loadSectionDatas()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - 清除电池数据

    private func batteryReset() {
        let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: {
        })

        let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            guard let self = self else { return }
            self.sendBatteryResetCommandToDevice()
        })
        let msg = "Are you sure to reset battery?"
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.addAction(confirmAction)
        alertView.showAlert(title: "Warning!",
                            message: msg,
                            notificationName: Notification.Name.mk_mt_needDismissAlert.rawValue)
    }

    private func sendBatteryResetCommandToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKMTSwiftInterface.mt_batteryReset(sucBlock: { [weak self] in
            MKSwiftHudManager.shared.hide()
            self?.reloadBatteryDatas()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func reloadBatteryDatas() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.section2List[0]
            cellModel.workTimes = self.dataModel.workTimes
            cellModel.advCount = self.dataModel.advCount
            cellModel.flashOperationCount = self.dataModel.flashOperationCount
            cellModel.axisWakeupTimes = self.dataModel.axisWakeupTimes
            cellModel.blePostionTimes = self.dataModel.blePostionTimes
            cellModel.wifiPostionTimes = self.dataModel.wifiPostionTimes
            cellModel.gpsPostionTimes = self.dataModel.gpsPostionTimes
            cellModel.loraSendCount = self.dataModel.loraSendCount
            cellModel.loraPowerConsumption = self.dataModel.loraPowerConsumption
            cellModel.batteryPower = self.dataModel.batteryPower

            self.tableView.reloadSections(IndexSet(integer: 2), with: .none)
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - loadSections

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        loadSection3Datas()

        for _ in 0 ..< 4 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKMTSwiftSelftestCellModel()
        if MKMTSwiftValue.int(dataModel.gps) == 0
            && MKMTSwiftValue.int(dataModel.acceData) == 0
            && MKMTSwiftValue.int(dataModel.flash) == 0 {
            cellModel.value0 = "0"
        }
        cellModel.value1 = MKMTSwiftValue.int(dataModel.flash) == 1 ? "1" : ""
        cellModel.value2 = MKMTSwiftValue.int(dataModel.acceData) == 1 ? "2" : ""
        cellModel.value3 = MKMTSwiftValue.int(dataModel.gps) == 1 ? "3" : ""
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKMTSwiftPCBAStatusCellModel()
        cellModel.value0 = MKMTSwiftValue.int(dataModel.pcbaStatus) == 0 ? "0" : ""
        cellModel.value1 = MKMTSwiftValue.int(dataModel.pcbaStatus) == 1 ? "1" : ""
        cellModel.value2 = MKMTSwiftValue.int(dataModel.pcbaStatus) == 2 ? "2" : ""
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKMTSwiftBatteryInfoCellModel()
        cellModel.workTimes = dataModel.workTimes
        cellModel.advCount = dataModel.advCount
        cellModel.flashOperationCount = dataModel.flashOperationCount
        cellModel.axisWakeupTimes = dataModel.axisWakeupTimes
        cellModel.blePostionTimes = dataModel.blePostionTimes
        cellModel.wifiPostionTimes = dataModel.wifiPostionTimes
        cellModel.gpsPostionTimes = dataModel.gpsPostionTimes
        cellModel.loraSendCount = dataModel.loraSendCount
        cellModel.loraPowerConsumption = dataModel.loraPowerConsumption
        cellModel.batteryPower = dataModel.batteryPower
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKSwiftButtonMsgCellModel()
        cellModel.index = 0
        cellModel.msg = "Battery Reset"
        cellModel.buttonTitle = "Reset"
        cellModel.noteMsg = "*After replace with the new battery, need to click \"Reset\", otherwise the low power prompt will be unnormal."
        cellModel.noteMsgColor = MKColor.rgb(102, 102, 102)
        section3List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Selftest Interface"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKMTSwiftSelftestController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            return 60
        }
        if indexPath.section == 2 {
            return 300
        }
        if indexPath.section == 3 {
            let cellModel = section3List[indexPath.row]
            return cellModel.cellHeightWithContentWidth(MKScreen.width)
        }
        return 44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        10
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }
}

// MARK: - UITableViewDataSource
extension MKMTSwiftSelftestController: UITableViewDataSource {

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
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKMTSwiftSelftestCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKMTSwiftPCBAStatusCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            return cell
        }
        if indexPath.section == 2 {
            let cell = MKMTSwiftBatteryInfoCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            return cell
        }
        let cell = MKSwiftButtonMsgCell.initCellWithTableView(tableView)
        cell.dataModel = section3List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftButtonMsgCellDelegate
extension MKMTSwiftSelftestController: MKSwiftButtonMsgCellDelegate {

    public func mk_buttonMsgCellButtonPressed(_ index: Int) {
        if index == 0 {
            // Battery Reset
            batteryReset()
            return
        }
    }
}
