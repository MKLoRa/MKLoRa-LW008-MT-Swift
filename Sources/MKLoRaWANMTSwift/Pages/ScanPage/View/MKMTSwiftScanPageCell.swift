//
//  MKMTSwiftScanPageCell.swift
//  MKLoRaWANMTSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

private let mtScanOffsetX: CGFloat = 15
private let mtScanRssiIconWidth: CGFloat = 20
private let mtScanRssiIconHeight: CGFloat = 14
private let mtScanConnectButtonWidth: CGFloat = 80
private let mtScanConnectButtonHeight: CGFloat = 30
private let mtScanBatteryIconWidth: CGFloat = 20
private let mtScanBatteryIconHeight: CGFloat = 12

/// 扫描设备 cell 代理（对应 OC `MKMTScanPageCellDelegate`）
public protocol MKMTSwiftScanPageCellDelegate: NSObjectProtocol {
    func mt_scanCellConnectButtonPressed(_ index: Int)
}

/// 扫描设备 cell（对应 OC `MKMTScanPageCell`）
public class MKMTSwiftScanPageCell: MKSwiftBaseCell {

    public weak var delegate: MKMTSwiftScanPageCellDelegate?

    public var dataModel: MKMTSwiftScanPageModel? {
        didSet {
            updateContent()
        }
    }

    private lazy var rssiIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = MKMTSwiftResource.icon(name: "mt_scan_rssiIcon")
        return imageView
    }()

    private lazy var rssiLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.rgb(102, 102, 102)
        label.textAlignment = .center
        label.font = MKFont.font(10)
        return label
    }()

    private lazy var deviceNameLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .left
        label.font = MKFont.font(15)
        label.textColor = MKColor.defaultText
        return label
    }()

    private lazy var macLabel: UILabel = createLabel(font: MKFont.font(12))

    private lazy var connectButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = MKColor.navBar
        button.setTitle("CONNECT", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = MKFont.font(15)
        button.layer.masksToBounds = true
        button.layer.cornerRadius = 10
        button.addTarget(self, action: #selector(connectButtonPressed), for: .touchUpInside)
        return button
    }()

    private lazy var txPowerLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(12)
        return label
    }()

    private lazy var timeLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(10)
        label.text = "N/A"
        return label
    }()

    private lazy var batteryIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = MKMTSwiftResource.icon(name: "mt_scan_batteryIcon")
        return imageView
    }()

    private lazy var batteryLabel: UILabel = {
        let label = createLabel(font: MKFont.font(10))
        label.textAlignment = .center
        return label
    }()

    public class func initCellWithTableView(_ tableView: UITableView) -> MKMTSwiftScanPageCell {
        let identifier = "MKMTSwiftScanPageCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKMTSwiftScanPageCell {
            return cell
        }
        return MKMTSwiftScanPageCell(style: .default, reuseIdentifier: identifier)
    }

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(rssiIcon)
        contentView.addSubview(rssiLabel)
        contentView.addSubview(deviceNameLabel)
        contentView.addSubview(macLabel)
        contentView.addSubview(connectButton)
        contentView.addSubview(txPowerLabel)
        contentView.addSubview(timeLabel)
        contentView.addSubview(batteryIcon)
        contentView.addSubview(batteryLabel)
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()

        rssiIcon.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.top.equalTo(10)
            make.width.equalTo(mtScanRssiIconWidth)
            make.height.equalTo(mtScanRssiIconHeight)
        }
        rssiLabel.snp.makeConstraints { make in
            make.centerX.equalTo(rssiIcon)
            make.width.equalTo(40)
            make.top.equalTo(rssiIcon.snp.bottom).offset(5)
            make.height.equalTo(MKFont.font(10).lineHeight)
        }
        connectButton.snp.makeConstraints { make in
            make.right.equalTo(-mtScanOffsetX)
            make.width.equalTo(mtScanConnectButtonWidth)
            make.top.equalTo(5)
            make.height.equalTo(mtScanConnectButtonHeight)
        }
        let nameWidth = (MKScreen.width - 2 * mtScanOffsetX - mtScanRssiIconWidth - 10 - 8 - mtScanConnectButtonWidth)
        let nameSize = deviceNameLabel.text?.size(withAttributes: [.font: deviceNameLabel.font as Any]) ?? .zero
        deviceNameLabel.snp.remakeConstraints { make in
            make.left.equalTo(rssiIcon.snp.right).offset(15)
            make.centerY.equalTo(rssiIcon)
            make.right.equalTo(connectButton.snp.left).offset(-8)
            make.height.equalTo(min(nameSize.width, nameWidth) > 0 ? MKFont.font(15).lineHeight : 0)
        }
        macLabel.snp.makeConstraints { make in
            make.left.equalTo(deviceNameLabel)
            make.right.equalTo(connectButton.snp.left).offset(-5)
            make.top.equalTo(deviceNameLabel.snp.bottom).offset(3)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        batteryIcon.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.width.equalTo(mtScanBatteryIconWidth)
            make.top.equalTo(macLabel.snp.bottom).offset(15)
            make.height.equalTo(mtScanBatteryIconHeight)
        }
        batteryLabel.snp.makeConstraints { make in
            make.centerX.equalTo(batteryIcon)
            make.width.equalTo(50)
            make.top.equalTo(batteryIcon.snp.bottom).offset(2)
            make.height.equalTo(MKFont.font(10).lineHeight)
        }
        txPowerLabel.snp.makeConstraints { make in
            make.left.equalTo(batteryIcon.snp.right).offset(5)
            make.width.equalTo(120)
            make.centerY.equalTo(batteryIcon.snp.bottom).offset(2)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        timeLabel.snp.makeConstraints { make in
            make.left.equalTo(connectButton)
            make.right.equalTo(-15)
            make.centerY.equalTo(txPowerLabel)
            make.height.equalTo(MKFont.font(10).lineHeight)
        }
    }

    // MARK: - event method

    @objc private func connectButtonPressed() {
        delegate?.mt_scanCellConnectButtonPressed(dataModel?.index ?? 0)
    }

    // MARK: - setter

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        // 顶部
        rssiLabel.text = "\(dataModel.rssi)dBm"
        deviceNameLabel.text = MKValid.isStringValid(dataModel.deviceName) ? dataModel.deviceName : "N/A"
        macLabel.text = "MAC: " + (MKValid.isStringValid(dataModel.macAddress) ? dataModel.macAddress : "N/A")
        timeLabel.text = dataModel.scanTime
        txPowerLabel.text = "Tx Power:  " + "\(dataModel.txPower?.intValue ?? 0)" + "dBm"
        batteryLabel.text = dataModel.lowPower ? "Low" : "Full"
        connectButton.isHidden = !dataModel.connectable
    }

    private func createLabel(font: UIFont) -> UILabel {
        let msgLabel = UILabel()
        msgLabel.textColor = MKColor.rgb(102, 102, 102)
        msgLabel.textAlignment = .left
        msgLabel.font = font
        return msgLabel
    }
}
