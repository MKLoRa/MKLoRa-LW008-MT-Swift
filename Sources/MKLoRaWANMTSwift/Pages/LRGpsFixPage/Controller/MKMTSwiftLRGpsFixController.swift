//
//  MKMTSwiftLRGpsFixController.swift
//  MKLoRaWANMTSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

/// GPS Fix（LR1110）页（对应 OC `MKMTLRGpsFixController`）
public class MKMTSwiftLRGpsFixController: MKSwiftBaseViewController {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextFieldCellModel] = []

    private var section1List: [MKSwiftTextButtonCellModel] = []

    private var section2List: [MKSwiftTextSwitchCellModel] = []

    private var section3List: [MKMTSwiftAutonomousValueCellModel] = []

    private var section4List: [MKSwiftTextSwitchCellModel] = []

    private lazy var dataModel: MKMTSwiftLRGpsFixModel = MKMTSwiftLRGpsFixModel()

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDatasFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        saveDataToDevice()
    }

    // MARK: - interface

    private func readDatasFromDevice() {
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

    // MARK: - loadSections

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        loadSection3Datas()
        loadSection4Datas()

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Positioning Times"
        cellModel1.textFieldValue = dataModel.timeout
        cellModel1.textPlaceholder = "1 ~ 5"
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.unit = " "
        cellModel1.maxLength = 1
        section0List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Statellite Threshold"
        cellModel2.textFieldValue = dataModel.threshold
        cellModel2.textPlaceholder = "4 ~ 10"
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.unit = " "
        cellModel2.maxLength = 2
        section0List.append(cellModel2)
    }

    private func loadSection1Datas() {
        let cellModel1 = MKSwiftTextButtonCellModel()
        cellModel1.index = 0
        cellModel1.msg = "GPS Data Type"
        cellModel1.dataList = ["DAS", "Customer"]
        cellModel1.dataListIndex = dataModel.dataType
        section1List.append(cellModel1)

        let cellModel2 = MKSwiftTextButtonCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Positioning System"
        cellModel2.dataList = ["GPS", "Beidou", "GPS&Beidou"]
        cellModel2.dataListIndex = dataModel.postionSystem
        section1List.append(cellModel2)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "Autonomous Aiding"
        cellModel.isOn = dataModel.aiding
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel1 = MKMTSwiftAutonomousValueCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Autonomous Latitude"
        cellModel1.value = dataModel.latitude
        cellModel1.placeholder = "-9000000~9000000"
        cellModel1.maxLength = 8
        section3List.append(cellModel1)

        let cellModel2 = MKMTSwiftAutonomousValueCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Autonomous Longitude"
        cellModel2.value = dataModel.longitude
        cellModel2.placeholder = "-18000000~18000000"
        cellModel2.maxLength = 9
        section3List.append(cellModel2)
    }

    private func loadSection4Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 1
        cellModel1.msg = "Notify On Ephemeris Start"
        cellModel1.isOn = dataModel.start
        section4List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 2
        cellModel2.msg = "Notify On Ephemeris End"
        cellModel2.isOn = dataModel.end
        section4List.append(cellModel2)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "GPS Fix"
        rightButton.setImage(MKMTSwiftResource.icon(name: "mt_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKMTSwiftLRGpsFixController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }
}

// MARK: - UITableViewDataSource
extension MKMTSwiftLRGpsFixController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        5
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
            return dataModel.aiding ? section3List.count : 0
        }
        if section == 4 {
            return dataModel.aiding ? section4List.count : 0
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 2 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 3 {
            let cell = MKMTSwiftAutonomousValueCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
        cell.dataModel = section4List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
extension MKMTSwiftLRGpsFixController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue value: String) {
        if index == 0 {
            // Positioning Times
            dataModel.timeout = value
            let cellModel = section0List[0]
            cellModel.textFieldValue = value
            return
        }
        if index == 1 {
            // Statellite Threshold
            dataModel.threshold = value
            let cellModel = section0List[1]
            cellModel.textFieldValue = value
            return
        }
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
extension MKMTSwiftLRGpsFixController: MKSwiftTextButtonCellDelegate {

    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            // GPS Data Type
            dataModel.dataType = dataListIndex
            let cellModel = section1List[0]
            cellModel.dataListIndex = dataListIndex
            return
        }
        if index == 1 {
            // Positioning System
            dataModel.postionSystem = dataListIndex
            let cellModel = section1List[1]
            cellModel.dataListIndex = dataListIndex
            return
        }
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
extension MKMTSwiftLRGpsFixController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Autonomous Aiding
            dataModel.aiding = isOn
            let cellModel = section2List[0]
            cellModel.isOn = isOn
            tableView.reloadData()
            return
        }
        if index == 1 {
            // Notify On Ephemeris Start
            dataModel.start = isOn
            let cellModel = section4List[0]
            cellModel.isOn = isOn
            return
        }
        if index == 2 {
            // Notify On Ephemeris End
            dataModel.end = isOn
            let cellModel = section4List[1]
            cellModel.isOn = isOn
            return
        }
    }
}

// MARK: - MKMTSwiftAutonomousValueCellDelegate
extension MKMTSwiftLRGpsFixController: MKMTSwiftAutonomousValueCellDelegate {

    public func mt_autonomousValueCellValueChanged(_ value: String, index: Int) {
        if index == 0 {
            // Autonomous Latitude
            dataModel.latitude = value
            let cellModel = section3List[0]
            cellModel.value = value
            return
        }
        if index == 1 {
            // Autonomous Longitude
            dataModel.longitude = value
            let cellModel = section3List[1]
            cellModel.value = value
            return
        }
    }
}
