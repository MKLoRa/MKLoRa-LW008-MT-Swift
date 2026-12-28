//
//  MKMTSwiftCreateLoRaDeviceModel.swift
//  MKLoRaWANMTSwift
//

import Foundation

import MKBaseSwiftModule
import MKSwiftBleModule

/// 云端创建设备参数（对应 OC `MKMTCreateLoRaDeviceModel`）
public class MKMTSwiftCreateLoRaDeviceModel: NSObject {

    public var macAddress: String = ""

    /// 是否是正式环境
    public var isHome: Bool = false

    /// 网关ID，空或者八个字节
    public var gwId: String = ""

    /*
     0:AS923
     1:EU868
     2:US915-0
     3:US915-1
     4:AU915-0
     5:AU915-1
     */
    public var region: Int = 0

    /// 登录用户名
    public var username: String = ""

    public func params() -> [String: Any] {
        let valid = self.valid()
        if MKValid.isStringValid(valid) {
            return ["error": valid]
        }
        let macAddress = self.macAddress
        let devEui = String(macAddress.prefix(6)) + "ffff" + String(macAddress.dropFirst(6))
        let model = "60"
        let applicationIdFull = "LW008"
        let profilesType = "008"
        let devName = applicationIdFull + "_" + String(devEui.suffix(4)).uppercased()
        let gwId = self.gwId.lowercased()
        var gwName = ""
        if MKValid.isStringValid(self.gwId) {
            gwName = username + "_" + String(gwId.suffix(4)).uppercased()
        }
        let joinEui = "70b3d57ed0026b87"
        let nwkKey = "2b7e151628aed2a6abf7" + macAddress
        var regionString = "AS923"
        if region == 1 {
            regionString = "EU868"
        } else if region == 2 {
            regionString = "US915_0"
        } else if region == 3 {
            regionString = "US915_1"
        } else if region == 4 {
            regionString = "AU915_0"
        } else if region == 5 {
            regionString = "AU915_1"
        }
        let devProfilesSearch = regionString + "_" + profilesType

        return [
            "devEui": devEui,
            "model": model,
            "applicationIdFull": applicationIdFull,
            "devName": devName,
            "devDesc": username,
            "gwId": gwId,
            "gwName": gwName,
            "gwSearch": gwName,
            "gwDesc": gwName,
            "joinEui": joinEui,
            "nwkKey": nwkKey,
            "devProfilesSearch": devProfilesSearch,
        ]
    }

    // MARK: - private method

    private func valid() -> String {
        macAddress = macAddress.replacingOccurrences(of: ":", with: "")
        if !MKSwiftBleSDKAdopter.checkHexCharacter(macAddress) || macAddress.count != 12 {
            return "Mac error"
        }
        macAddress = macAddress.lowercased()
        if MKValid.isStringValid(gwId) && !MKSwiftBleSDKAdopter.checkHexCharacter(gwId) && gwId.count != 16 {
            return "gwId error"
        }
        if region < 0 || region > 5 {
            return "Region error"
        }
        if !MKValid.isStringValid(username) {
            return "Username cannot be empty"
        }
        return ""
    }
}
