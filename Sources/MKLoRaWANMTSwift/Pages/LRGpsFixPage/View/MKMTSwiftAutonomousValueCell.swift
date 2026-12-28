//
//  MKMTSwiftAutonomousValueCell.swift
//  MKLoRaWANMTSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

/// 经纬度输入 cell 模型（对应 OC `MKMTAutonomousValueCellModel`）
public class MKMTSwiftAutonomousValueCellModel {

    public var index: Int = 0

    public var msg: String = ""

    public var value: String = ""

    public var placeholder: String = ""

    public var maxLength: Int = 0

    public init() {}
}

/// 经纬度输入 cell（对应 OC `MKMTAutonomousValueCell`）
public protocol MKMTSwiftAutonomousValueCellDelegate: NSObjectProtocol {
    func mt_autonomousValueCellValueChanged(_ value: String, index: Int)
}

public class MKMTSwiftAutonomousValueCell: MKSwiftBaseCell {

    public weak var delegate: MKMTSwiftAutonomousValueCellDelegate?

    public var dataModel: MKMTSwiftAutonomousValueCellModel? {
        didSet {
            updateContent()
        }
    }

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(13)
        return label
    }()

    private lazy var textField: MKSwiftTextField = {
        let textField = MKSwiftTextField(textFieldType: .normal)
        textField.font = MKFont.font(13)
        textField.borderStyle = .none
        textField.textAlignment = .right
        textField.textChangedBlock = { [weak self] text in
            guard let self = self else { return }
            self.textFieldValueChanged(text)
        }
        return textField
    }()

    private lazy var unitLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .right
        label.font = MKFont.font(10)
        label.text = "x0.00001"
        return label
    }()

    public class func initCellWithTableView(_ tableView: UITableView) -> MKMTSwiftAutonomousValueCell {
        let identifier = "MKMTSwiftAutonomousValueCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKMTSwiftAutonomousValueCell {
            return cell
        }
        return MKMTSwiftAutonomousValueCell(style: .default, reuseIdentifier: identifier)
    }

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(textField)
        contentView.addSubview(unitLabel)
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()

        unitLabel.snp.makeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(50)
            make.centerY.equalTo(contentView)
            make.height.equalTo(MKFont.font(10).lineHeight)
        }
        textField.snp.makeConstraints { make in
            make.right.equalTo(unitLabel.snp.left).offset(-5)
            make.width.equalTo(110)
            make.centerY.equalTo(contentView)
            make.height.equalTo(30)
        }
        msgLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(textField.snp.left).offset(-5)
            make.centerY.equalTo(contentView)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
    }

    // MARK: - event method

    private func textFieldValueChanged(_ text: String) {
        let inputValue = text
        if !MKValid.isStringValid(inputValue) {
            textField.text = ""
            delegate?.mt_autonomousValueCellValueChanged(textField.text ?? "", index: dataModel?.index ?? 0)
            return
        }
        let string = String(inputValue.suffix(1))
        var next = false
        if string.range(of: "^[0-9]*$", options: .regularExpression) != nil {
            next = true
        } else {
            // 非数字，如果是第一个字符，可以为负号，其余字符一律不对
            if inputValue.count == 1 && string == "-" {
                next = true
            }
        }
        if !next {
            textField.text = String(inputValue.dropLast())
            delegate?.mt_autonomousValueCellValueChanged(textField.text ?? "", index: dataModel?.index ?? 0)
            return
        }
        let maxLength = dataModel?.maxLength ?? 0
        if maxLength > 0 && inputValue.count > maxLength {
            textField.text = String(inputValue.prefix(maxLength))
            delegate?.mt_autonomousValueCellValueChanged(textField.text ?? "", index: dataModel?.index ?? 0)
            return
        }
        textField.text = inputValue
        delegate?.mt_autonomousValueCellValueChanged(textField.text ?? "", index: dataModel?.index ?? 0)
    }

    // MARK: - setter

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        msgLabel.text = MKValid.safeString(dataModel.msg)
        textField.text = MKValid.safeString(dataModel.value)
        textField.attributedPlaceholder = NSAttributedString(string: MKValid.safeString(dataModel.placeholder),
                                                            attributes: [
                                                                .font: MKFont.font(12),
                                                                .foregroundColor: MKColor.rgb(53, 53, 53),
                                                            ])
        textField.maxLength = dataModel.maxLength
    }
}
