# HarmonyOS 蓝牙BLE开发如何扫描连接设备？低功耗蓝牙开发指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要实现蓝牙BLE设备的扫描和连接功能
- 不清楚如何申请蓝牙权限
- 希望了解完整的BLE开发流程

## 期望获取的帮助

希望了解HarmonyOS蓝牙BLE开发的完整实现，包括权限申请、设备扫描、连接和数据通信

---

## 解决方案

### 1. 权限配置

在 `module.json5` 中添加权限：

```json5
{
  "requestPermissions": [
    {
      "name": "ohos.permission.ACCESS_BLUETOOTH",
      "reason": "$string:bluetooth_permission_reason",
      "usedScene": { "abilities": ["EntryAbility"], "when": "inuse" }
    },
    {
      "name": "ohos.permission.APPROXIMATELY_LOCATION",
      "reason": "$string:location_permission_reason",
      "usedScene": { "abilities": ["EntryAbility"], "when": "inuse" }
    }
  ]
}
```

### 2. BLE扫描实现

```typescript
import { ble, access } from '@kit.ConnectivityKit'
import { abilityAccessCtrl, Permissions } from '@kit.AbilityKit'
import { BusinessError } from '@kit.BasicServicesKit'

@Observed
class BLEDevice {
  deviceId: string
  deviceName: string
  rssi: number
  
  constructor(deviceId: string, deviceName: string, rssi: number) {
    this.deviceId = deviceId
    this.deviceName = deviceName || '未知设备'
    this.rssi = rssi
  }
}

@Entry
@Component
struct BLEPage {
  @State devices: BLEDevice[] = []
  @State isScanning: boolean = false
  @State connectedDevice: string = ''
  
  private gattClient: ble.GattClientDevice | null = null
  
  aboutToAppear(): void {
    this.requestPermissions()
  }
  
  // 请求权限
  async requestPermissions(): Promise<void> {
    const permissions: Permissions[] = [
      'ohos.permission.ACCESS_BLUETOOTH',
      'ohos.permission.APPROXIMATELY_LOCATION'
    ]
    
    const atManager = abilityAccessCtrl.createAtManager()
    try {
      await atManager.requestPermissionsFromUser(getContext(this), permissions)
    } catch (err) {
      console.error('权限请求失败:', err)
    }
  }
  
  // 开始扫描
  startScan(): void {
    if (this.isScanning) return
    
    // 检查蓝牙状态
    const state = access.getState()
    if (state !== access.BluetoothState.STATE_ON) {
      console.error('蓝牙未开启')
      return
    }
    
    this.devices = []
    this.isScanning = true
    
    // 设置扫描过滤器
    const filters: ble.ScanFilter[] = []
    const options: ble.ScanOptions = {
      interval: 0,
      dutyMode: ble.ScanDuty.SCAN_MODE_LOW_LATENCY,
      matchMode: ble.MatchMode.MATCH_MODE_AGGRESSIVE
    }
    
    try {
      // 注册扫描回调
      ble.on('BLEDeviceFind', (results: ble.ScanResult[]) => {
        results.forEach(result => {
          const exists = this.devices.some(d => d.deviceId === result.deviceId)
          if (!exists) {
            this.devices.push(new BLEDevice(
              result.deviceId,
              result.deviceName,
              result.rssi
            ))
          }
        })
      })
      
      ble.startBLEScan(filters, options)
      
      // 10秒后自动停止
      setTimeout(() => this.stopScan(), 10000)
      
    } catch (err) {
      console.error('扫描失败:', err)
      this.isScanning = false
    }
  }
  
  // 停止扫描
  stopScan(): void {
    if (!this.isScanning) return
    
    try {
      ble.off('BLEDeviceFind')
      ble.stopBLEScan()
    } catch (err) {
      console.error('停止扫描失败:', err)
    }
    
    this.isScanning = false
  }
  
  // 连接设备
  async connectDevice(deviceId: string): Promise<void> {
    this.stopScan()
    
    try {
      this.gattClient = ble.createGattClientDevice(deviceId)
      
      // 注册连接状态回调
      this.gattClient.on('BLEConnectionStateChange', (state) => {
        if (state.state === ble.ProfileConnectionState.STATE_CONNECTED) {
          this.connectedDevice = deviceId
          console.info('设备已连接')
        } else {
          this.connectedDevice = ''
          console.info('设备已断开')
        }
      })
      
      await this.gattClient.connect()
      
    } catch (err) {
      console.error('连接失败:', err)
    }
  }
  
  // 断开连接
  disconnectDevice(): void {
    if (this.gattClient) {
      try {
        this.gattClient.disconnect()
        this.gattClient.close()
        this.gattClient = null
        this.connectedDevice = ''
      } catch (err) {
        console.error('断开失败:', err)
      }
    }
  }
  
  build() {
    Column({ space: 16 }) {
      // 扫描按钮
      Button(this.isScanning ? '停止扫描' : '开始扫描')
        .width('100%')
        .height(48)
        .backgroundColor(this.isScanning ? '#ef4444' : '#36e27b')
        .onClick(() => {
          if (this.isScanning) {
            this.stopScan()
          } else {
            this.startScan()
          }
        })
      
      // 设备列表
      List({ space: 8 }) {
        ForEach(this.devices, (device: BLEDevice) => {
          ListItem() {
            Row() {
              Column({ space: 4 }) {
                Text(device.deviceName)
                  .fontSize(16)
                  .fontColor($r('app.color.text_primary'))
                Text(device.deviceId)
                  .fontSize(12)
                  .fontColor($r('app.color.text_secondary'))
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              
              Text(`${device.rssi} dBm`)
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
            }
            .padding(12)
            .backgroundColor($r('app.color.surface'))
            .borderRadius(12)
            .onClick(() => this.connectDevice(device.deviceId))
          }
        }, (device: BLEDevice) => device.deviceId)
      }
      .layoutWeight(1)
    }
    .padding(16)
    .backgroundColor($r('app.color.background'))
  }
}
```

### 3. 读写特征值

```typescript
// 发现服务
async discoverServices(): Promise<void> {
  if (!this.gattClient) return
  
  const services = await this.gattClient.getServices()
  services.forEach(service => {
    console.info(`服务UUID: ${service.serviceUuid}`)
  })
}

// 写入数据
async writeData(serviceUuid: string, charUuid: string, data: ArrayBuffer): Promise<void> {
  if (!this.gattClient) return
  
  const characteristic: ble.BLECharacteristic = {
    serviceUuid: serviceUuid,
    characteristicUuid: charUuid,
    characteristicValue: data
  }
  
  await this.gattClient.writeCharacteristicValue(characteristic, ble.GattWriteType.WRITE)
}
```

---

**关键点：** BLE扫描需要蓝牙和位置权限，连接前需要停止扫描，使用完毕记得关闭连接
