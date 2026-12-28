//
//  MKMTSwiftNewBatteryInfoCell.swift
//  MKLoRaWANMTSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

/// 电池信息 cell 模型（对应 OC `MKMTNewBatteryInfoCellModel`）
public class MKMTSwiftNewBatteryInfoCellModel {

    public var msg: String = ""

    public var workTimes: String = ""

    public var advCount: String = ""

    public var axisWakeupTimes: String = ""

    public var bleScanTime: String = ""

    public var wifiScanTime: String = ""

    public var gpsL76PositionTime: String = ""

    public var gpsLR1110PositionTime: String = ""

    public var stationaryTotalTime: String = ""

    public var motionPositionTime: String = ""

    public var loraSendCount: String = ""

    public var loraPowerConsumption: String = ""

    public var batteryPower: String = ""

    public init() {}

    /// 对应 OC 的 `mk_modelSetWithJSON:`
    public func update(with dic: [String: Any]) {
        workTimes = MKMTSwiftValue.string(dic["workTimes"])
        advCount = MKMTSwiftValue.string(dic["advCount"])
        axisWakeupTimes = MKMTSwiftValue.string(dic["axisWakeupTimes"])
        bleScanTime = MKMTSwiftValue.string(dic["bleScanTime"])
        wifiScanTime = MKMTSwiftValue.string(dic["wifiScanTime"])
        gpsL76PositionTime = MKMTSwiftValue.string(dic["gpsL76PositionTime"])
        gpsLR1110PositionTime = MKMTSwiftValue.string(dic["gpsLR1110PositionTime"])
        stationaryTotalTime = MKMTSwiftValue.string(dic["stationaryTotalTime"])
        motionPositionTime = MKMTSwiftValue.string(dic["motionPositionTime"])
        loraSendCount = MKMTSwiftValue.string(dic["loraSendCount"])
        loraPowerConsumption = MKMTSwiftValue.string(dic["loraPowerConsumption"])
        batteryPower = MKMTSwiftValue.string(dic["batteryPower"])
    }
}

/// 电池信息 cell（对应 OC `MKMTNewBatteryInfoCell`）
public class MKMTSwiftNewBatteryInfoCell: MKSwiftBaseCell {

    public var dataModel: MKMTSwiftNewBatteryInfoCellModel? {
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

    private lazy var workTimeLabel: UILabel = fetchValueLabel()

    private lazy var advCountLabel: UILabel = fetchValueLabel()

    private lazy var axisWakeupTimesLabel: UILabel = fetchValueLabel()

    private lazy var bleScanTimeLabel: UILabel = fetchValueLabel()

    private lazy var wifiScanTimeLabel: UILabel = fetchValueLabel()

    private lazy var gpsL76PositionTimeLabel: UILabel = fetchValueLabel()

    private lazy var gpsLR1110PositionTimeLabel: UILabel = fetchValueLabel()

    private lazy var stationaryTotalTimeLabel: UILabel = fetchValueLabel()

    private lazy var motionPositionTimeLabel: UILabel = fetchValueLabel()

    private lazy var loraSendCountLabel: UILabel = fetchValueLabel()

    private lazy var loraPowerLabel: UILabel = fetchValueLabel()

    private lazy var batteryPowerLabel: UILabel = fetchValueLabel()

    public class func initCellWithTableView(_ tableView: UITableView) -> MKMTSwiftNewBatteryInfoCell {
        let identifier = "MKMTSwiftNewBatteryInfoCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKMTSwiftNewBatteryInfoCell {
            return cell
        }
        return MKMTSwiftNewBatteryInfoCell(style: .default, reuseIdentifier: identifier)
    }

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(workTimeLabel)
        contentView.addSubview(advCountLabel)
        contentView.addSubview(bleScanTimeLabel)
        contentView.addSubview(wifiScanTimeLabel)
        contentView.addSubview(axisWakeupTimesLabel)
        contentView.addSubview(gpsL76PositionTimeLabel)
        contentView.addSubview(gpsLR1110PositionTimeLabel)
        contentView.addSubview(stationaryTotalTimeLabel)
        contentView.addSubview(motionPositionTimeLabel)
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
        axisWakeupTimesLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(advCountLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        bleScanTimeLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(axisWakeupTimesLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        wifiScanTimeLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(bleScanTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        gpsL76PositionTimeLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(wifiScanTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        gpsLR1110PositionTimeLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(gpsL76PositionTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        stationaryTotalTimeLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(gpsLR1110PositionTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        motionPositionTimeLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(stationaryTotalTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        loraSendCountLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(motionPositionTimeLabel.snp.bottom).offset(10)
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
        msgLabel.text = MKValid.safeString(dataModel.msg)
        workTimeLabel.text = MKValid.safeString(dataModel.workTimes) + " s"
        advCountLabel.text = MKValid.safeString(dataModel.advCount) + " times"
        axisWakeupTimesLabel.text = MKValid.safeString(dataModel.axisWakeupTimes) + "s"
        bleScanTimeLabel.text = MKValid.safeString(dataModel.bleScanTime) + "s"
        wifiScanTimeLabel.text = MKValid.safeString(dataModel.wifiScanTime) + "s"
        gpsL76PositionTimeLabel.text = MKValid.safeString(dataModel.gpsL76PositionTime) + "s"
        gpsLR1110PositionTimeLabel.text = MKValid.safeString(dataModel.gpsLR1110PositionTime) + "s"
        stationaryTotalTimeLabel.text = MKValid.safeString(dataModel.stationaryTotalTime) + "s"
        motionPositionTimeLabel.text = MKValid.safeString(dataModel.motionPositionTime) + "s"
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
