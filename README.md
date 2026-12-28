# LW008-MT iOS SDK & UI Guide (Swift)

* This package only supports devices based on LW008-MT.
* It is the Swift version of the Objective-C module `MKLoRaWAN-MT`, and contains **both the SDK layer and the UI layer**.

## Contents

| Folder | Description |
| --- | --- |
| `Sources/MKLoRaWANMTSwift/SDK` | SDK layer: scanning, connection, data reading and device configuration |
| `Sources/MKLoRaWANMTSwift/Common` | Shared objects: bundle resource, connect model, cloud service injection point, notification names |
| `Sources/MKLoRaWANMTSwift/Pages` | UI layer: scan page, tab bar page, general/device/LoRa settings pages |
| `Sources/MKLoRaWANMTSwift/Assets` | Image resources (`mt_*`) |

## Design instructions

* We divide the communications between SDK and devices into two stages: Scanning stage, Connection stage.
* For ease of understanding, let's take a look at the related classes and the relationships between them.

`MKMTSwiftCentralManager`: global manager, check system's bluetooth status, listen status changes, the most important is scan and connect to devices;

`MKMTSwiftInterface` (Read): when the device is successfully connected, the device data can be read through the interfaces in `MKMTSwiftInterface+Read.swift`;

`MKMTSwiftInterface` (Config): when the device is successfully connected, you can configure the device through the interfaces in `MKMTSwiftInterface+Config.swift`.

## Scanning Stage

In this stage, `MKMTSwiftCentralManager` will scan and analyze the advertisement data of LW008-MT devices.
Each scanned device is reported as a dictionary, all the keys and the parsing rules are documented in `MKMTSwiftCentralManager+BLE.swift`.

## Connection Stage

The device broadcast information includes whether a password is required when connecting.

1. Enter the password to connect, then call the following method to connect:
   `connectPeripheral(_:password:sucBlock:failedBlock:)`
2. You do not need to enter a password to connect, call the following method to connect:
   `connectPeripheral(_:sucBlock:failedBlock:)`

# Get Started

### Development environment

* Xcode 16 or higher;
* iOS 18.0 or higher (the package declares `platforms: [.iOS(.v18)]`).

### Import to Project

Swift Package Manager

`MKLoRaWANMTSwift` is available through Swift Package Manager. Add the following line to your `Package.swift` dependencies:

```swift
.package(url: "https://github.com/MKLoRa/MKLoRa-LW008-MT-Swift.git", branch: "main")
```

Or add it via Xcode: File -> Add Package Dependencies... and enter the repository URL.

Then import the module:

```swift
import MKLoRaWANMTSwift
```

Add the bluetooth usage description to your `Info.plist`:

```xml
<key>NSBluetoothAlwaysUsageDescription</key>
<string>Bluetooth is required to communicate with the device.</string>
```

## Dependencies

| Package | Purpose |
| --- | --- |
| `MKSwiftBleModule` | BLE base central manager |
| `MKBaseSwiftModule` | Macros / helpers (font, color, layout, validation) |
| `MKSwiftCustomUI` | Base view controller, base table view, cells, alert, picker, HUD |
| `MKLoRaSwiftCommonModule` | Shared LoRa pages (LoRa settings, BLE settings, device info, debugger, OTA, about) |
| `SnapKit` | Auto layout |
| `IQKeyboardManagerSwift` | Keyboard avoiding |

## Start Developing (SDK)

### Get the shared instance of the manager

```swift
let manager = MKMTSwiftCentralManager.shared
```

#### 1. Start scanning task to find devices around you

```swift
manager.delegate = self
manager.startScan()
```

```swift
extension ViewController: MKMTSwiftCentralManagerScanDelegate {

    func mk_mt_receiveDevice(_ deviceModel: [String: Any]) {
        // deviceModel keys are documented in MKMTSwiftCentralManager+BLE.swift
    }
}
```

#### 2. Connect to device

```swift
let peripheral = deviceModel["peripheral"] as? CBPeripheral
MKMTSwiftCentralManager.shared.connectPeripheral(peripheral,
                                            password: "12345678",
                                            sucBlock: { peripheral in
    // connected
}, failedBlock: { error in
    // (error as NSError).userInfo["errorInfo"]
})
```

Disconnect the device:

```swift
MKMTSwiftCentralManager.shared.disconnect()
```

#### 3. Get state

```swift
let status = MKMTSwiftCentralManager.shared.centralStatus()
let connectStatus = MKMTSwiftCentralManager.shared.connectStatus
```

Notifications:

* `mk_mt_centralManagerStateChangedNotification` - the bluetooth status of the phone changes.
* `mk_mt_peripheralConnectStateChangedNotification` - the device connection status changes.
* `mk_mt_deviceDisconnectTypeNotification` - the disconnect reason, read `userInfo["type"]`.

#### 4. Read data from the device

All read interfaces are declared in `MKMTSwiftInterface+Read.swift`, every interface uses the same callback style:

```swift
MKMTSwiftInterface.mt_readDeviceModel(sucBlock: { returnData in
    if let result = returnData as? [String: Any],
       let data = result["result"] as? [String: Any] {
        print(data)
    }
}, failedBlock: { error in
    // handle error
})
```

#### 5. Configure the device

All configuration interfaces are declared in `MKMTSwiftInterface+Config.swift`:

```swift
MKMTSwiftInterface.mt_configDeviceName("LW008-MT", sucBlock: {
    // success
}, failedBlock: { error in
    // failure
})
```

## Start Developing (UI)

### Entry point

`MKMTSwiftModuleRouter` replaces the Objective-C `CTMediator` target:

```swift
let scanController = MKMTSwiftModuleRouter.scanController()
let aboutController = MKMTSwiftModuleRouter.aboutController()
```

Or create it directly:

```swift
let controller = MKMTSwiftScanController()
let navController = MKSwiftBaseNavigationController(rootViewController: controller)
window?.rootViewController = navController
```

### Pages implemented in this package

| Page | Controller |
| --- | --- |
| ActiveStatePage | `MKMTSwiftActiveStateController` |
| BatteryConsumptionPage | `MKMTSwiftBatteryConsumptionController` |
| DeviceInfoPage | `MKMTSwiftDeviceInfoController` |
| DeviceModePage | `MKMTSwiftDeviceModeController` |
| DeviceSettingPage | `MKMTSwiftDeviceSettingController` |
| GeneralPage | `MKMTSwiftGeneralController` |
| IndicatorSettingsPage | `MKMTSwiftIndicatorSettingsController` |
| LCGpsFixPage | `MKMTSwiftLCGpsFixController` |
| LRGpsFixPage | `MKMTSwiftLRGpsFixController` |
| PositionPage | `MKMTSwiftPositionController` |
| ScanPage | `MKMTSwiftScanController` |
| SelftestPage | `MKMTSwiftSelftestController`, `MKMTSwiftSelftestNewController` |
| TabBarPage | `MKMTSwiftTabBarController` |
| WifiFixPage | `MKMTSwiftWifiFixController` |

Pages shared with other LoRa products come from `MKLoRaSwiftCommonModule` (for example `MKLoRaSwiftController`,
`MKLoRaSwiftFullSettingController`, `MKLoRaSwiftBleSettingsController`, `MKLoRaSwiftDeviceInfoController`,
`MKLoRaSwiftDebuggerController`, `MKLoRaSwiftUpdateController` and the `MKLoRaSwiftFilterBy*` pages).
Each of them accepts a `pageProtocol` object that is implemented by this package.

### Cloud service (MOKO IoT DM)

The Objective-C module depends on `MKIoTDM_iOS` for login and for creating devices on the cloud.
The Swift package does not bundle that module; instead the capability is injected:

```swift
MKMTSwiftCloudService.shared.service = MyCloudService()
```

When no implementation is injected, the LoRa settings page works in "not logged in" mode.

### Keyboard handling

`MLInputDodger` is replaced by `IQKeyboardManagerSwift`. Pages that contain text fields call
`MKLoRaSwiftKeyboardManager.registerDodgeView(view)` in `viewDidLoad`.

## Migration notes (Objective-C -> Swift)

| Objective-C | Swift |
| --- | --- |
| `MKMTCentralManager` | `MKMTSwiftCentralManager` |
| `MKMTInterface` / `MKMTInterface+MKMTConfig` | `MKMTSwiftInterface` / `MKMTSwiftInterface+Config` |
| `MKMTXxxController` / `Model` / `Cell` | `MKMTSwiftXxxController` / `Model` / `Cell` |
| `protocol` property of a controller | `pageProtocol` |
| `LOADICON(@"MKLoRaWAN-MT", ..., @"mt_xxxIcon.png")` | `MKMTSwiftResource.icon(name: "mt_xxxIcon")` |
| `CTMediator` target `Target_LoRaWANMT_Module` | `MKMTSwiftModuleRouter` |
| `MKIoTDM_iOS` | `MKMTSwiftCloudService` injection point |
| `MLInputDodger` | `IQKeyboardManagerSwift` |
| Masonry | SnapKit |

## Changelog

### 1.0.0

* First Swift release, converted from the Objective-C module `MKLoRaWAN-MT`.
* SDK layer and UI layer are both included, the behavior is aligned with the Objective-C implementation.
