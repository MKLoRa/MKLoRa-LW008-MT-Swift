//
//  MKMTSwiftOperationID.swift
//  MKLoRaWANMTSwiftSDK
//

import Foundation

/// 通信任务 ID（对应 OC `mk_mt_taskOperationID`）
public enum MKMTSwiftTaskOperationID: Int, CaseIterable, Sendable {
    case `default` = 0

    // MARK: - Read
    /// 读取产品型号
    case readDeviceModel = 1
    /// 读取固件版本
    case readFirmware = 2
    /// 读取硬件类型
    case readHardware = 3
    /// 读取软件版本
    case readSoftware = 4
    /// 读取厂商信息
    case readManufacturer = 5
    /// 读取产品类型
    case readDeviceType = 6

    // MARK: - Battery
    /// 读取LORA低电判定条件-电压值
    case readLowPowerLoRaVoltageThreshold = 7
    /// 读取LORA低电判定条件-最小采样间隔
    case readLowPowerLoRaMinSampleInterval = 8
    /// 读取LORA低电判定条件-连续采样次数
    case readLowPowerLoRaSampleTimes = 9
    /// 读取GPS低电判定条件-电压值
    case readLowPowerGPSVoltageThreshold = 10
    /// 读取GPS低电判定条件-最小采样间隔
    case readLowPowerGPSMinSampleInterval = 11
    /// 读取GPS低电判定条件-连续采样次数
    case readLowPowerGPSSampleTimes = 12
    /// 读取当前周期电池电量消耗
    case readNewBatteryInformation = 13
    /// 读取上一周期电池电量消耗
    case readNewLastCycleBatteryInformation = 14
    /// 读取所有周期电池电量消耗
    case readNewAllCycleBatteryInformation = 15

    // MARK: - 系统参数读取
    /// 读取时区
    case readTimeZone = 16
    /// 读取工作模式
    case readWorkMode = 17
    /// 读取指示灯开关状态
    case readIndicatorSettings = 18
    /// 读取设备心跳间隔
    case readHeartbeatInterval = 19
    /// 读取关机信息上报状态
    case readShutdownPayloadStatus = 20
    /// 读取离线定位功能开关状态
    case readOfflineFixStatus = 21
    /// 读取低电触发心跳开关状态
    case readLowPowerPayloadStatus = 22
    /// 读取低电百分比
    case readLowPowerPrompt = 23
    /// 读取电池电量
    case readBatteryVoltage = 24
    /// 读取mac地址
    case readMacAddress = 25
    /// 读取产测状态
    case readPCBAStatus = 26
    /// 读取自检故障原因
    case readSelftestStatus = 27
    /// 读取电池电量消耗
    case readBatteryInformation = 28
    /// 读取三轴功能开关
    case readAxisSwitchStatus = 29

    // MARK: - 蓝牙参数读取
    /// 读取连接是否需要密码
    case readConnectationNeedPassword = 30
    /// 读取连接密码
    case readPassword = 31
    /// 读取蓝牙广播超时时间
    case readBroadcastTimeout = 32
    /// 读取蓝牙TX Power
    case readTxPower = 33
    /// 读取广播名称
    case readDeviceName = 34

    // MARK: - 模式相关参数读取
    /// 读取定期模式定位策略
    case readPeriodicModePositioningStrategy = 35
    /// 读取定期模式上报间隔
    case readPeriodicModeReportInterval = 36
    /// 读取定时模式定位策略
    case readTimingModePositioningStrategy = 37
    /// 读取定时模式时间点
    case readTimingModeReportingTimePoint = 38
    /// 读取运动模式事件
    case readMotionModeEvents = 39
    /// 读取运动开始定位上报次数
    case readMotionModeNumberOfFixOnStart = 40
    /// 读取运动开始定位策略
    case readMotionModePosStrategyOnStart = 41
    /// 读取运动中定位间隔
    case readMotionModeReportIntervalInTrip = 42
    /// 读取运动中定位策略
    case readMotionModePosStrategyInTrip = 43
    /// 读取运动结束判断时间
    case readMotionModeTripEndTimeout = 44
    /// 读取运动结束定位次数
    case readMotionModeNumberOfFixOnEnd = 45
    /// 读取运动结束定位间隔
    case readMotionModeReportIntervalOnEnd = 46
    /// 读取运动结束定位策略
    case readMotionModePosStrategyOnEnd = 47
    /// 读取下行请求定位策略
    case readDownlinkForPositioningStrategy = 48

    // MARK: - 定位参数读取
    /// 读取WIFI定位数据格式
    case readWifiDataType = 49
    /// 读取WIFI扫描超时时间
    case readWifiPositioningTimeout = 50
    /// 读取WIFI定位成功BSSID数量
    case readWifiNumberOfBSSID = 51
    /// 读取蓝牙定位超时时间
    case readBlePositioningTimeout = 52
    /// 读取蓝牙定位成功MAC数量
    case readBlePositioningNumberOfMac = 53
    /// 读取RSSI过滤规则
    case readRssiFilterValue = 54
    /// 读取蓝牙扫描PHY选择
    case readScanningPHYType = 55
    /// 读取广播内容过滤逻辑
    case readFilterRelationship = 56
    /// 读取精准过滤MAC开关
    case readFilterByMacPreciseMatch = 57
    /// 读取反向过滤MAC开关
    case readFilterByMacReverseFilter = 58
    /// 读取MAC过滤列表
    case readFilterMACAddressList = 59
    /// 读取精准过滤ADV Name开关
    case readFilterByAdvNamePreciseMatch = 60
    /// 读取反向过滤ADV Name开关
    case readFilterByAdvNameReverseFilter = 61
    /// 读取ADV Name过滤列表
    case readFilterAdvNameList = 62
    /// 读取过滤设备类型开关
    case readFilterTypeStatus = 63
    /// 读取iBeacon类型过滤开关
    case readFilterByBeaconStatus = 64
    /// 读取iBeacon类型Major范围
    case readFilterByBeaconMajorRange = 65
    /// 读取iBeacon类型Minor范围
    case readFilterByBeaconMinorRange = 66
    /// 读取iBeacon类型UUID
    case readFilterByBeaconUUID = 67
    /// 读取BXP-iBeacon类型过滤开关
    case readFilterByBXPBeaconStatus = 68
    /// 读取BXP-iBeacon类型Major范围
    case readFilterByBXPBeaconMajorRange = 69
    /// 读取BXP-iBeacon类型Minor范围
    case readFilterByBXPBeaconMinorRange = 70
    /// 读取BXP-iBeacon类型UUID
    case readFilterByBXPBeaconUUID = 71
    /// 读取BXP-TagID类型开关
    case readFilterByBXPTagIDStatus = 72
    /// 读取BXP-TagID类型精准过滤tagID开关
    case readPreciseMatchTagIDStatus = 73
    /// 读取读取BXP-TagID类型反向过滤tagID开关
    case readReverseFilterTagIDStatus = 74
    /// 读取BXP-TagID过滤规则
    case readFilterBXPTagIDList = 75
    /// 读取UID类型过滤开关
    case readFilterByUIDStatus = 76
    /// 读取UID类型过滤的Namespace ID
    case readFilterByUIDNamespaceID = 77
    /// 读取UID类型过滤的Instance ID
    case readFilterByUIDInstanceID = 78
    /// 读取URL类型过滤开关
    case readFilterByURLStatus = 79
    /// 读取URL过滤的内容
    case readFilterByURLContent = 80
    /// 读取TLM过滤开关
    case readFilterByTLMStatus = 81
    /// 读取TLM过滤类型
    case readFilterByTLMVersion = 82
    /// 读取BeaconX Pro-ACC设备过滤开关
    case readBXPAccFilterStatus = 83
    /// 读取BeaconX Pro-T&H设备过滤开关
    case readBXPTHFilterStatus = 84
    /// 读取Other过滤条件开关
    case readFilterByOtherStatus = 85
    /// 读取Other过滤条件的逻辑关系
    case readFilterByOtherRelationship = 86
    /// 读取Other的过滤条件列表
    case readFilterByOtherConditions = 87
    /// 读取GPS定位超时时间(L76C)
    case readLCPositioningTimeout = 88
    /// 读取GPSPDOP配置(L76C)
    case readLCPDOP = 89
    /// 读取GPS极限上传模式
    case readLCGpsExtrmeModeStatus = 90
    /// 读取GPS定位超时时间(LR1110)
    case readLRPositioningTimeout = 91
    /// 读取GPS搜星数量(LR1110)
    case readLRStatelliteThreshold = 92
    /// 读取GPS定位数据格式(LR1110)
    case readLRGPSDataType = 93
    /// 读取定位系统(LR1110)
    case readLRPositioningSystem = 94
    /// 读取定位方式选择(LR1110)
    case readLRAutonomousAiding = 95
    /// 读取辅助定位经纬度(LR1110)
    case readLRLatitudeLongitude = 96
    /// 读取星历开始更新事件开关(LR1110)
    case readLRNotifyOnEphemerisStartStatus = 97
    /// 读取星历结束更新事件开关(LR1110)
    case readLRNotifyOnEphemerisEndStatus = 98
    /// 读取BXP-DeviceInfo过滤条件开关
    case readBXPDeviceInfoFilterStatus = 99
    /// 读取BXP-Button过滤条件开关
    case readBXPButtonFilterStatus = 100
    /// 读取BXP-Button报警过滤开关
    case readBXPButtonAlarmFilterStatus = 101
    /// 读取蓝牙定位机制选择
    case readBluetoothFixMechanism = 102

    // MARK: - Battery（配置）
    /// 配置LoRa低电判断条件:低电电压值
    case configLowPowerLoRaVoltageThreshold = 103
    /// 配置LoRa低电判断条件:最小采样间隔
    case configLowPowerLoRaMinSampleInterval = 104
    /// 配置LoRa低电判断条件:连续采样次数
    case configLowPowerLoRaSampleTimes = 105
    /// 配置GPS低电判断条件:低电电压值
    case configLowPowerGPSVoltageThreshold = 106
    /// 配置GPS低电判断条件:最小采样间隔
    case configLowPowerGPSMinSampleInterval = 107
    /// 配置GPS低电判断条件:连续采样次数
    case configLowPowerGPSSampleTimes = 108
    /// 清除电池电量数据
    case batteryNewReset = 109

    // MARK: - 设备控制参数配置
    /// 关机
    case powerOff = 110
    /// 配置设备重新入网
    case restartDevice = 111
    /// 设备恢复出厂设置
    case factoryReset = 112
    /// 配置时间戳
    case configDeviceTime = 113
    /// 配置时区
    case configTimeZone = 114
    /// 配置工作模式
    case configWorkMode = 115
    /// 配置指示灯开关状态
    case configIndicatorSettings = 116
    /// 配置设备心跳间隔
    case configHeartbeatInterval = 117
    /// 配置关机信息上报状态
    case configShutdownPayloadStatus = 118
    /// 配置离线定位功能开关状态
    case configOfflineFix = 119
    /// 配置低电触发心跳开关状态
    case configLowPowerPayloadStatus = 120
    /// 配置低电百分比
    case configLowPowerPrompt = 121
    /// 清除电池电量数据
    case batteryReset = 122
    /// 配置三轴功能开关
    case configAxisSwitchStatus = 123

    // MARK: - 蓝牙参数配置
    /// 配置是否需要连接密码
    case configNeedPassword = 124
    /// 配置连接密码
    case configPassword = 125
    /// 配置蓝牙广播超时时间
    case configBroadcastTimeout = 126
    /// 配置蓝牙TX Power
    case configTxPower = 127
    /// 配置蓝牙广播名称
    case configDeviceName = 128

    // MARK: - 配置模式相关参数
    /// 配置定期模式定位策略
    case configPeriodicModePositioningStrategy = 129
    /// 配置定期模式上报间隔
    case configPeriodicModeReportInterval = 130
    /// 配置定时模式定位策略
    case configTimingModePositioningStrategy = 131
    /// 配置定时模式时间点
    case configTimingModeReportingTimePoint = 132
    /// 配置运动模式事件
    case configMotionModeEvents = 133
    /// 配置运动开始定位上报次数
    case configMotionModeNumberOfFixOnStart = 134
    /// 配置运动开始定位策略
    case configMotionModePosStrategyOnStart = 135
    /// 配置运动中定位间隔
    case configMotionModeReportIntervalInTrip = 136
    /// 配置运动中定位策略
    case configMotionModePosStrategyInTrip = 137
    /// 配置运动结束判断时间
    case configMotionModeTripEndTimeout = 138
    /// 配置运动结束定位次数
    case configMotionModeNumberOfFixOnEnd = 139
    /// 配置运动结束定位间隔
    case configMotionModeReportIntervalOnEnd = 140
    /// 配置运动结束定位策略
    case configMotionModePosStrategyOnEnd = 141
    /// 配置下行请求定位策略
    case configDownlinkForPositioningStrategy = 142

    // MARK: - 定位参数配置
    /// 配置WIFI定位数据格式
    case configWifiDataType = 143
    /// 配置WIFI扫描超时时间
    case configWifiPositioningTimeout = 144
    /// 配置WIFI定位成功BSSID数量
    case configWifiNumberOfBSSID = 145
    /// 配置蓝牙定位超时时间
    case configBlePositioningTimeout = 146
    /// 配置蓝牙定位mac数量
    case configBlePositioningNumberOfMac = 147
    /// 配置rssi过滤规则
    case configRssiFilterValue = 148
    /// 配置蓝牙扫描PHY选择
    case configScanningPHYType = 149
    /// 配置广播内容过滤逻辑
    case configFilterRelationship = 150
    /// 配置精准过滤MAC开关
    case configFilterByMacPreciseMatch = 151
    /// 配置反向过滤MAC开关
    case configFilterByMacReverseFilter = 152
    /// 配置MAC过滤规则
    case configFilterMACAddressList = 153
    /// 配置精准过滤Adv Name开关
    case configFilterByAdvNamePreciseMatch = 154
    /// 配置反向过滤Adv Name开关
    case configFilterByAdvNameReverseFilter = 155
    /// 配置Adv Name过滤规则
    case configFilterAdvNameList = 156
    /// 配置iBeacon类型过滤开关
    case configFilterByBeaconStatus = 157
    /// 配置iBeacon类型过滤的Major范围
    case configFilterByBeaconMajor = 158
    /// 配置iBeacon类型过滤的Minor范围
    case configFilterByBeaconMinor = 159
    /// 配置iBeacon类型过滤的UUID
    case configFilterByBeaconUUID = 160
    /// 配置BXP-iBeacon类型过滤开关
    case configFilterByBXPBeaconStatus = 161
    /// 配置BXP-iBeacon类型过滤的Major范围
    case configFilterByBXPBeaconMajor = 162
    /// 配置BXP-iBeacon类型过滤的Minor范围
    case configFilterByBXPBeaconMinor = 163
    /// 配置BXP-iBeacon类型过滤的UUID
    case configFilterByBXPBeaconUUID = 164
    /// 配置BXP-TagID类型过滤开关
    case configFilterByBXPTagIDStatus = 165
    /// 配置BXP-TagID类型精准过滤Tag-ID开关
    case configPreciseMatchTagIDStatus = 166
    /// 配置BXP-TagID类型反向过滤Tag-ID开关
    case configReverseFilterTagIDStatus = 167
    /// 配置BXP-TagID过滤规则
    case configFilterBXPTagIDList = 168
    /// 配置UID类型过滤的开关状态
    case configFilterByUIDStatus = 169
    /// 配置UID类型过滤的Namespace ID
    case configFilterByUIDNamespaceID = 170
    /// 配置UID类型过滤的Instance ID
    case configFilterByUIDInstanceID = 171
    /// 配置URL类型过滤的开关状态
    case configFilterByURLStatus = 172
    /// 配置URL类型过滤的内容
    case configFilterByURLContent = 173
    /// 配置TLM过滤开关
    case configFilterByTLMStatus = 174
    /// 配置TLM过滤数据类型
    case configFilterByTLMVersion = 175
    /// 配置BeaconX Pro-ACC设备过滤开关
    case configBXPAccFilterStatus = 176
    /// 配置BeaconX Pro-TH设备过滤开关
    case configBXPTHFilterStatus = 177
    /// 配置Other过滤关系开关
    case configFilterByOtherStatus = 178
    /// 配置Other过滤条件逻辑关系
    case configFilterByOtherRelationship = 179
    /// 配置Other过滤条件列表
    case configFilterByOtherConditions = 180
    /// 配置GPS定位超时时间(L76C)
    case configLCPositioningTimeout = 181
    /// 配置PDOP(L76C)
    case configLCPDOP = 182
    /// 配置GPS极限上传模式(L76C)
    case configLCGpsExtrmeModeStatus = 183
    /// 配置GPS定位超时时间(LR1110)
    case configLRPositioningTimeout = 184
    /// 配置GPS搜星数量(LR1110)
    case configLRStatelliteThreshold = 185
    /// 配置GPS定位数据格式(LR1110)
    case configLRGPSDataType = 186
    /// 配置GPS定位星座(LR1110)
    case configLRPositioningSystem = 187
    /// 配置定位方式选择(LR1110)
    case configLRAutonomousAiding = 188
    /// 配置辅助定位经纬度(LR1110)
    case configLRLatitudeLongitude = 189
    /// 配置星历开始更新事件开关(LR1110)
    case configLRNotifyOnEphemerisStartStatus = 190
    /// 配置星历结束更新事件开关(LR1110)
    case configLRNotifyOnEphemerisEndStatus = 191
    /// 配置BXP-DeviceInfo过滤开关
    case configFilterByBXPDeviceInfoStatus = 192
    /// 配置BXP-Button过滤开关
    case configFilterByBXPButtonStatus = 193
    /// 配置BXP-Button类型过滤内容
    case configFilterByBXPButtonAlarmStatus = 194
    /// 配置蓝牙定位机制
    case configBluetoothFixMechanism = 195

    // MARK: - 密码特征
    /// 连接设备时候发送密码
    case connectPassword = 196

    // MARK: - 设备LoRa参数读取
    /// 读取LoRaWAN网络状态
    case readLorawanNetworkStatus = 197
    /// 读取LoRaWAN频段
    case readLorawanRegion = 198
    /// 读取LoRaWAN入网类型
    case readLorawanModem = 199
    /// 读取LoRaWAN DEVEUI
    case readLorawanDEVEUI = 200
    /// 读取LoRaWAN APPEUI
    case readLorawanAPPEUI = 201
    /// 读取LoRaWAN APPKEY
    case readLorawanAPPKEY = 202
    /// 读取LoRaWAN DEVADDR
    case readLorawanDEVADDR = 203
    /// 读取LoRaWAN APPSKEY
    case readLorawanAPPSKEY = 204
    /// 读取LoRaWAN NWKSKEY
    case readLorawanNWKSKEY = 205
    /// 读取上行数据类型
    case readLorawanMessageType = 206
    /// 读取LoRaWAN CH
    case readLorawanCH = 207
    /// 读取LoRaWAN DR
    case readLorawanDR = 208
    /// 读取LoRaWAN数据发送策略
    case readLorawanUplinkStrategy = 209
    /// 读取dutycyle
    case readLorawanDutyCycleStatus = 210
    /// 读取同步时间同步间隔
    case readLorawanDevTimeSyncInterval = 211
    /// 读取网络确认间隔
    case readLorawanNetworkCheckInterval = 212
    /// 读取ADR_ACK_LIMIT
    case readLorawanADRACKLimit = 213
    /// 读取ADR_ACK_DELAY
    case readLorawanADRACKDelay = 214
    /// 读取LoRaWAN重传次数
    case readLorawanMaxRetransmissionTimes = 215

    // MARK: - 辅助功能读取
    /// 读取下行请求定位策略
    case readDownlinkPositioningStrategy = 216
    /// 读取三轴唤醒条件
    case readThreeAxisWakeupConditions = 217
    /// 读取运动检测判断条件
    case readThreeAxisMotionParameters = 218
    /// 读取震动检测状态
    case readShockDetectionStatus = 219
    /// 读取震动检测阈值
    case readShockThresholds = 220
    /// 读取震动上法间隔
    case readShockDetectionReportInterval = 221
    /// 读取震动次数判断间隔
    case readShockTimeout = 222
    /// 读取闲置功能使能
    case readManDownDetection = 223
    /// 读取闲置超时时间
    case readIdleDetectionTimeout = 224
    /// 读取活动记录使能
    case readActiveStateCountStatus = 225
    /// 读取活动判定间隔
    case readActiveStateTimeout = 226

    // MARK: - 设备LoRa参数配置
    /// 配置LoRaWAN的region
    case configRegion = 227
    /// 配置LoRaWAN的入网类型
    case configModem = 228
    /// 配置LoRaWAN的devEUI
    case configDEVEUI = 229
    /// 配置LoRaWAN的appEUI
    case configAPPEUI = 230
    /// 配置LoRaWAN的appKey
    case configAPPKEY = 231
    /// 配置LoRaWAN的DevAddr
    case configDEVADDR = 232
    /// 配置LoRaWAN的APPSKEY
    case configAPPSKEY = 233
    /// 配置LoRaWAN的NwkSKey
    case configNWKSKEY = 234
    /// 配置LoRaWAN的message type
    case configMessageType = 235
    /// 配置LoRaWAN的CH值
    case configCHValue = 236
    /// 配置LoRaWAN的DR值
    case configDRValue = 237
    /// 配置LoRaWAN数据发送策略
    case configUplinkStrategy = 238
    /// 配置LoRaWAN的duty cycle
    case configDutyCycleStatus = 239
    /// 配置LoRaWAN的同步指令间隔
    case configTimeSyncInterval = 240
    /// 配置LoRaWAN的LinkCheckReq间隔
    case configNetworkCheckInterval = 241
    /// 配置ADR_ACK_LIMIT
    case configLorawanADRACKLimit = 242
    /// 配置ADR_ACK_DELAY
    case configLorawanADRACKDelay = 243
    /// 配置LoRaWAN的重传次数
    case configMaxRetransmissionTimes = 244

    // MARK: - 辅助功能配置
    /// 配置下行请求定位策略
    case configDownlinkPositioningStrategyy = 245
    /// 配置三轴唤醒条件
    case configThreeAxisWakeupConditions = 246
    /// 配置运动检测判断
    case configThreeAxisMotionParameters = 247
    /// 配置震动检测使能
    case configShockDetectionStatus = 248
    /// 配置震动检测阈值
    case configShockThresholds = 249
    /// 配置震动上发间隔
    case configShockDetectionReportInterval = 250
    /// 配置震动次数判断间隔
    case configShockTimeout = 251
    /// 配置闲置功能使能
    case configManDownDetectionStatus = 252
    /// 配置闲置超时时间
    case configIdleDetectionTimeout = 253
    /// 闲置状态清除
    case configIdleStutasReset = 254
    /// 配置活动记录使能
    case configActiveStateCountStatus = 255
    /// 配置活动判定间隔
    case configActiveStateTimeout = 256

    // MARK: - 存储数据协议
    /// 读取多少天本地存储的数据
    case readNumberOfDaysStoredData = 257
    /// 清除存储的所有数据
    case clearAllDatas = 258
    /// 暂停/恢复数据传输
    case pauseSendLocalData = 259
}
