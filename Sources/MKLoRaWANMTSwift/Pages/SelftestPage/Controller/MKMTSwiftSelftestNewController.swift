//
//  MKMTSwiftSelftestNewController.swift
//  MKLoRaWANMTSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

/// Selftest Interface 页（V1.0.9，对应 OC `MKMTSelftestNewController`）
public class MKMTSwiftSelftestNewController: MKSwiftBaseViewController {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKMTSwiftSelftestCellModel] = []

    private var section1List: [MKMTSwiftPCBAStatusCellModel] = []

    private var section2List: [MKMTSwiftSelftestVoltageThresholdCellModel] = []

    private var section3List: [MKSwiftTextFieldCellModel] = []

    private var section4List: [MKMTSwiftSelftestVoltageThresholdCellModel] = []

    private var section5List: [MKSwiftTextFieldCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    private lazy var dataModel: MKMTSwiftSelftestNewModel = MKMTSwiftSelftestNewModel()

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDataFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        saveDataToDevice()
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
        loadSection5Datas()

        for _ in 0 ..< 6 {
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
        let cellModel = MKMTSwiftSelftestVoltageThresholdCellModel()
        cellModel.index = 0
        cellModel.msg = "Condition 1 Voltage Threshold"
        cellModel.threshold = dataModel.voltageThreshold1
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Min. Sample Interval"
        cellModel1.textPlaceholder = "1~1440"
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.maxLength = 4
        cellModel1.unit = "Mins"
        cellModel1.textFieldValue = dataModel.sampleInterval1
        section3List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Sample Times"
        cellModel2.textPlaceholder = "1~100"
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.maxLength = 3
        cellModel2.unit = "Times"
        cellModel2.textFieldValue = dataModel.sampleTimes1
        section3List.append(cellModel2)
    }

    private func loadSection4Datas() {
        let cellModel = MKMTSwiftSelftestVoltageThresholdCellModel()
        cellModel.index = 1
        cellModel.msg = "Condition 2 Voltage Threshold"
        cellModel.threshold = dataModel.voltageThreshold2
        section4List.append(cellModel)
    }

    private func loadSection5Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 2
        cellModel1.msg = "Min. Sample Interval"
        cellModel1.textPlaceholder = "1~1440"
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.maxLength = 4
        cellModel1.unit = "Mins"
        cellModel1.textFieldValue = dataModel.sampleInterval2
        section5List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 3
        cellModel2.msg = "Sample Times"
        cellModel2.textPlaceholder = "1~100"
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.maxLength = 3
        cellModel2.unit = "Times"
        cellModel2.textFieldValue = dataModel.sampleTimes2
        section5List.append(cellModel2)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Selftest Interface"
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
extension MKMTSwiftSelftestNewController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            return 60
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
extension MKMTSwiftSelftestNewController: UITableViewDataSource {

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
            let cell = MKMTSwiftSelftestVoltageThresholdCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 3 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 4 {
            let cell = MKMTSwiftSelftestVoltageThresholdCell.initCellWithTableView(tableView)
            cell.dataModel = section4List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
        cell.dataModel = section5List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
extension MKMTSwiftSelftestNewController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue value: String) {
        if index == 0 {
            // Low-Power Min. Sample Interval
            dataModel.sampleInterval1 = value
            let cellModel = section3List[0]
            cellModel.textFieldValue = value
            return
        }
        if index == 1 {
            // Low-Power Sample Times
            dataModel.sampleTimes1 = value
            let cellModel = section3List[1]
            cellModel.textFieldValue = value
            return
        }
        if index == 2 {
            // Low-Power Min. Sample Interval
            dataModel.sampleInterval2 = value
            let cellModel = section5List[0]
            cellModel.textFieldValue = value
            return
        }
        if index == 3 {
            // Low-Power Sample Times
            dataModel.sampleTimes2 = value
            let cellModel = section5List[1]
            cellModel.textFieldValue = value
            return
        }
    }
}

// MARK: - MKMTSwiftSelftestVoltageThresholdCellDelegate
extension MKMTSwiftSelftestNewController: MKMTSwiftSelftestVoltageThresholdCellDelegate {

    public func mt_selftestVoltageThresholdCell_thresholdChanged(_ index: Int, threshold: Int) {
        if index == 0 {
            // Low-Power Voltage Threshold
            dataModel.voltageThreshold1 = threshold
            let cellModel = section2List[0]
            cellModel.threshold = threshold
            return
        }
        if index == 1 {
            // Low-Power Voltage Threshold
            dataModel.voltageThreshold2 = threshold
            let cellModel = section4List[0]
            cellModel.threshold = threshold
            return
        }
    }
}
