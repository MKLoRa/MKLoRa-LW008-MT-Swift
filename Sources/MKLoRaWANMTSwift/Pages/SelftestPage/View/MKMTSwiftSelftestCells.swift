//
//  MKMTSwiftSelftestCells.swift
//  MKLoRaWANMTSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Selftest 状态 cell

/// Selftest 状态 cell 模型（对应 OC `MKMTSelftestCellModel`）
public class MKMTSwiftSelftestCellModel {

    public var value0: String = ""

    public var value1: String = ""

    public var value2: String = ""

    public var value3: String = ""

    public var value4: String = ""

    public var value5: String = ""

    public var value6: String = ""

    public var value7: String = ""

    public init() {}
}

/// Selftest 状态 cell（对应 OC `MKMTSelftestCell`）
public class MKMTSwiftSelftestCell: MKSwiftBaseCell {

    public var dataModel: MKMTSwiftSelftestCellModel? {
        didSet {
            updateContent()
        }
    }

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(15)
        label.text = "Selftest Status:"
        return label
    }()

    private var valueLabels: [UILabel] = []

    public class func initCellWithTableView(_ tableView: UITableView) -> MKMTSwiftSelftestCell {
        let identifier = "MKMTSwiftSelftestCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKMTSwiftSelftestCell {
            return cell
        }
        return MKMTSwiftSelftestCell(style: .default, reuseIdentifier: identifier)
    }

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        for _ in 0 ..< 8 {
            let label = UILabel()
            label.textColor = MKColor.defaultText
            label.textAlignment = .center
            label.font = MKFont.font(13)
            contentView.addSubview(label)
            valueLabels.append(label)
        }
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()

        msgLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(120)
            make.top.equalTo(10)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        valueLabels[0].snp.makeConstraints { make in
            make.left.equalTo(msgLabel.snp.right).offset(5)
            make.width.equalTo(30)
            make.centerY.equalTo(msgLabel)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        let labelWidth = (contentView.frame.size.width - 8 * 15) / 7
        for i in 1 ..< 8 {
            let label = valueLabels[i]
            label.snp.makeConstraints { make in
                make.width.equalTo(labelWidth)
                make.height.equalTo(MKFont.font(13).lineHeight)
                if i == 1 {
                    make.left.equalTo(15)
                    make.top.equalTo(msgLabel.snp.bottom).offset(10)
                } else {
                    make.left.equalTo(valueLabels[i - 1].snp.right).offset(15)
                    make.centerY.equalTo(valueLabels[1])
                }
            }
        }
    }

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        let values = [dataModel.value0, dataModel.value1, dataModel.value2, dataModel.value3,
                      dataModel.value4, dataModel.value5, dataModel.value6, dataModel.value7]
        for (index, label) in valueLabels.enumerated() {
            label.text = MKValid.safeString(values[index])
        }
    }
}

// MARK: - PCBA 状态 cell

/// PCBA 状态 cell 模型（对应 OC `MKMTPCBAStatusCellModel`）
public class MKMTSwiftPCBAStatusCellModel {

    public var value0: String = ""

    public var value1: String = ""

    public var value2: String = ""

    public init() {}
}

/// PCBA 状态 cell（对应 OC `MKMTPCBAStatusCell`）
public class MKMTSwiftPCBAStatusCell: MKSwiftBaseCell {

    public var dataModel: MKMTSwiftPCBAStatusCellModel? {
        didSet {
            updateContent()
        }
    }

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(15)
        label.text = "PCBA Status:"
        return label
    }()

    private var valueLabels: [UILabel] = []

    public class func initCellWithTableView(_ tableView: UITableView) -> MKMTSwiftPCBAStatusCell {
        let identifier = "MKMTSwiftPCBAStatusCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKMTSwiftPCBAStatusCell {
            return cell
        }
        return MKMTSwiftPCBAStatusCell(style: .default, reuseIdentifier: identifier)
    }

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        for _ in 0 ..< 3 {
            let label = UILabel()
            label.textColor = MKColor.defaultText
            label.textAlignment = .center
            label.font = MKFont.font(13)
            contentView.addSubview(label)
            valueLabels.append(label)
        }
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()

        msgLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(120)
            make.centerY.equalTo(contentView)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        valueLabels[0].snp.makeConstraints { make in
            make.left.equalTo(msgLabel.snp.right).offset(5)
            make.width.equalTo(30)
            make.centerY.equalTo(msgLabel)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        valueLabels[1].snp.makeConstraints { make in
            make.left.equalTo(valueLabels[0].snp.right).offset(20)
            make.width.equalTo(30)
            make.centerY.equalTo(msgLabel)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        valueLabels[2].snp.makeConstraints { make in
            make.left.equalTo(valueLabels[1].snp.right).offset(20)
            make.width.equalTo(30)
            make.centerY.equalTo(msgLabel)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
    }

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        let values = [dataModel.value0, dataModel.value1, dataModel.value2]
        for (index, label) in valueLabels.enumerated() {
            label.text = MKValid.safeString(values[index])
        }
    }
}

// MARK: - 电池信息 cell（Selftest 页）

/// 电池信息 cell 模型（对应 OC `MKMTBatteryInfoCellModel`）
public class MKMTSwiftBatteryInfoCellModel {

    public var workTimes: String = ""

    public var advCount: String = ""

    public var flashOperationCount: String = ""

    public var axisWakeupTimes: String = ""

    public var blePostionTimes: String = ""

    public var wifiPostionTimes: String = ""

    public var gpsPostionTimes: String = ""

    public var loraSendCount: String = ""

    public var loraPowerConsumption: String = ""

    public var batteryPower: String = ""

    public init() {}
}

/// 电池信息 cell（对应 OC `MKMTBatteryInfoCell`）
public class MKMTSwiftBatteryInfoCell: MKSwiftBaseCell {

    public var dataModel: MKMTSwiftBatteryInfoCellModel? {
        didSet {
            updateContent()
        }
    }

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(15)
        label.text = "Battery information:"
        return label
    }()

    private lazy var workTimeLabel: UILabel = fetchValueLabel()

    private lazy var advCountLabel: UILabel = fetchValueLabel()

    private lazy var flashCountLabel: UILabel = fetchValueLabel()

    private lazy var axisPostionLabel: UILabel = fetchValueLabel()

    private lazy var blePostionLabel: UILabel = fetchValueLabel()

    private lazy var wifiPostionLabel: UILabel = fetchValueLabel()

    private lazy var gpsPostionLabel: UILabel = fetchValueLabel()

    private lazy var loraSendCountLabel: UILabel = fetchValueLabel()

    private lazy var loraPowerLabel: UILabel = fetchValueLabel()

    private lazy var batteryPowerLabel: UILabel = fetchValueLabel()

    public class func initCellWithTableView(_ tableView: UITableView) -> MKMTSwiftBatteryInfoCell {
        let identifier = "MKMTSwiftBatteryInfoCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKMTSwiftBatteryInfoCell {
            return cell
        }
        return MKMTSwiftBatteryInfoCell(style: .default, reuseIdentifier: identifier)
    }

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(workTimeLabel)
        contentView.addSubview(advCountLabel)
        contentView.addSubview(flashCountLabel)
        contentView.addSubview(axisPostionLabel)
        contentView.addSubview(blePostionLabel)
        contentView.addSubview(wifiPostionLabel)
        contentView.addSubview(gpsPostionLabel)
        contentView.addSubview(loraPowerLabel)
        contentView.addSubview(loraSendCountLabel)
        contentView.addSubview(batteryPowerLabel)
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()

        msgLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(10)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        workTimeLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(msgLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        advCountLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(workTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        flashCountLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(advCountLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        axisPostionLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(flashCountLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        blePostionLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(axisPostionLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        wifiPostionLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(blePostionLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        gpsPostionLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(wifiPostionLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        loraSendCountLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(gpsPostionLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        loraPowerLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(loraSendCountLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        batteryPowerLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(loraPowerLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
    }

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        workTimeLabel.text = MKValid.safeString(dataModel.workTimes) + " s"
        advCountLabel.text = MKValid.safeString(dataModel.advCount) + " times"
        flashCountLabel.text = MKValid.safeString(dataModel.flashOperationCount) + " times"
        axisPostionLabel.text = MKValid.safeString(dataModel.axisWakeupTimes) + "ms"
        blePostionLabel.text = MKValid.safeString(dataModel.blePostionTimes) + "ms"
        wifiPostionLabel.text = MKValid.safeString(dataModel.wifiPostionTimes) + "ms"
        gpsPostionLabel.text = MKValid.safeString(dataModel.gpsPostionTimes) + "s"
        loraPowerLabel.text = MKValid.safeString(dataModel.loraPowerConsumption) + " mAS"
        loraSendCountLabel.text = MKValid.safeString(dataModel.loraSendCount) + " times"
        batteryPowerLabel.text = String(format: "%.3f %@",
                                        Double(MKMTSwiftValue.int(dataModel.batteryPower)) * 0.001,
                                        "mAH")
    }

    private func fetchValueLabel() -> UILabel {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(13)
        return label
    }
}

// MARK: - 电压阈值 cell

/// 电压阈值 cell 模型（对应 OC `MKMTSelftestVoltageThresholdCellModel`）
public class MKMTSwiftSelftestVoltageThresholdCellModel {

    public var index: Int = 0

    public var msg: String = ""

    public var threshold: Int = 0

    public init() {}
}

public protocol MKMTSwiftSelftestVoltageThresholdCellDelegate: NSObjectProtocol {
    func mt_selftestVoltageThresholdCell_thresholdChanged(_ index: Int, threshold: Int)
}

/// 电压阈值 cell（对应 OC `MKMTSelftestVoltageThresholdCell`）
public class MKMTSwiftSelftestVoltageThresholdCell: MKSwiftBaseCell {

    public weak var delegate: MKMTSwiftSelftestVoltageThresholdCellDelegate?

    public var dataModel: MKMTSwiftSelftestVoltageThresholdCellModel? {
        didSet {
            updateContent()
        }
    }

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(15)
        return label
    }()

    private lazy var selectedButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = MKColor.navBar
        button.layer.masksToBounds = true
        button.layer.cornerRadius = 6
        button.titleLabel?.font = MKFont.font(13)
        button.addTarget(self, action: #selector(selectedButtonPressed), for: .touchUpInside)
        return button
    }()

    private lazy var unitLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(13)
        label.text = "V"
        return label
    }()

    private lazy var thresholdList: [String] = {
        ["2.2", "2.25", "2.3", "2.35", "2.4",
         "2.45", "2.5", "2.55", "2.6", "2.65",
         "2.7", "2.75", "2.8", "2.85", "2.9",
         "2.95", "3.0", "3.05", "3.1", "3.15",
         "3.2"]
    }()

    public class func initCellWithTableView(_ tableView: UITableView) -> MKMTSwiftSelftestVoltageThresholdCell {
        let identifier = "MKMTSwiftSelftestVoltageThresholdCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKMTSwiftSelftestVoltageThresholdCell {
            return cell
        }
        return MKMTSwiftSelftestVoltageThresholdCell(style: .default, reuseIdentifier: identifier)
    }

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(selectedButton)
        contentView.addSubview(unitLabel)
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()

        msgLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(selectedButton.snp.left).offset(-10)
            make.centerY.equalTo(contentView)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        unitLabel.snp.makeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(15)
            make.centerY.equalTo(contentView)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        selectedButton.snp.makeConstraints { make in
            make.right.equalTo(unitLabel.snp.left).offset(-5)
            make.width.equalTo(50)
            make.centerY.equalTo(msgLabel)
            make.height.equalTo(30)
        }
    }

    // MARK: - event method

    @objc private func selectedButtonPressed() {
        // 隐藏其他 cell 里面的输入框键盘
        NotificationCenter.default.post(name: Notification.Name("MKTextFieldNeedHiddenKeyboard"), object: nil)
        var row = 0
        for (index, value) in thresholdList.enumerated() where selectedButton.titleLabel?.text == value {
            row = index
            break
        }
        let pickView = MKSwiftPickerView()
        pickView.showPickView(with: thresholdList, selectedRow: row) { [weak self] currentRow in
            guard let self = self else { return }
            self.selectedButton.setTitle(self.thresholdList[currentRow], for: .normal)
            self.delegate?.mt_selftestVoltageThresholdCell_thresholdChanged(self.dataModel?.index ?? 0,
                                                                           threshold: currentRow)
        }
    }

    private func updateContent() {
        guard let dataModel = dataModel, dataModel.threshold <= 20 else { return }
        msgLabel.text = MKValid.safeString(dataModel.msg)
        selectedButton.setTitle(thresholdList[dataModel.threshold], for: .normal)
    }
}
