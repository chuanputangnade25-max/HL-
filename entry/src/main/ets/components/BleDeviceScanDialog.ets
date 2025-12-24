/**
 * BLE 设备扫描弹窗
 * 用于扫描和选择蓝牙设备
 */

import { bleManager, ScanResult, ConnectionState } from '../services/BleManager'
import { abilityAccessCtrl, Permissions, common } from '@kit.AbilityKit'
import { access } from '@kit.ConnectivityKit'

@CustomDialog
export struct BleDeviceScanDialog {
  controller: CustomDialogController
  onDeviceSelected: (device: ScanResult) => void = () => {}
  boundDeviceMac?: string  // 已绑定的设备MAC，用于高亮显示

  @State devices: ScanResult[] = []
  @State isScanning: boolean = false
  @State selectedDevice: ScanResult | null = null
  @State isConnecting: boolean = false
  @State errorMessage: string = ''
  @State hasPermission: boolean = false

  aboutToAppear(): void {
    this.checkPermissionAndScan()
  }

  // 检查权限并开始扫描
  private async checkPermissionAndScan(): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext
      const atManager = abilityAccessCtrl.createAtManager()

      // BLE 扫描需要蓝牙权限和位置权限
      const permissions: Permissions[] = [
        'ohos.permission.ACCESS_BLUETOOTH',
        'ohos.permission.APPROXIMATELY_LOCATION'
      ]

      const result = await atManager.requestPermissionsFromUser(context, permissions)

      // 检查所有权限是否都已授予
      const allGranted = result.authResults.every(r => r === 0)
      this.hasPermission = allGranted

      if (allGranted) {
        // 检查蓝牙是否开启
        const state = access.getState()
        if (state === access.BluetoothState.STATE_OFF) {
          this.errorMessage = '蓝牙未开启，请先开启蓝牙'
          return
        }
        // 权限已授予，开始扫描
        this.startScan()
      } else {
        // 权限被拒绝
        if (result.authResults[0] !== 0) {
          this.errorMessage = '蓝牙权限被拒绝，无法扫描设备'
        } else if (result.authResults[1] !== 0) {
          this.errorMessage = '位置权限被拒绝，BLE扫描需要位置权限'
        }
      }
    } catch (err) {
      console.error('BleDeviceScanDialog: Permission check failed', err)
      this.errorMessage = '权限检查失败，请重试'
    }
  }

  aboutToDisappear(): void {
    bleManager.stopScan()
  }

  private startScan(): void {
    this.devices = []
    this.isScanning = true
    this.errorMessage = ''

    bleManager.startScan((device: ScanResult) => {
      // 去重
      const exists = this.devices.some(d => d.macAddress === device.macAddress)
      if (!exists) {
        this.devices = [...this.devices, device]
      }
    })

    // 12秒后停止扫描
    setTimeout(() => {
      this.isScanning = false
      if (this.devices.length === 0) {
        this.errorMessage = '未发现设备，请确保设备已开启'
      }
    }, 12000)
  }

  private async selectDevice(device: ScanResult): Promise<void> {
    this.selectedDevice = device
    this.isConnecting = true
    this.errorMessage = ''

    // 停止扫描
    bleManager.stopScan()
    this.isScanning = false

    // 尝试连接以验证设备
    const deviceInfo = await bleManager.connect(device.macAddress)

    this.isConnecting = false

    if (deviceInfo) {
      // 连接成功，回调并关闭弹窗
      this.onDeviceSelected(device)
      this.controller.close()
    } else {
      this.errorMessage = '连接失败，请重试'
      this.selectedDevice = null
    }
  }


  build() {
    Column({ space: 16 }) {
      // 标题栏
      Row() {
        Text('扫描蓝牙设备')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#ffffff')

        Blank()

        if (this.isScanning) {
          LoadingProgress()
            .width(24)
            .height(24)
            .color('#36e27b')
        } else {
          Button('重新扫描')
            .fontSize(14)
            .fontColor('#36e27b')
            .backgroundColor('transparent')
            .onClick(() => this.checkPermissionAndScan())
        }
      }
      .width('100%')

      // 错误提示
      if (this.errorMessage) {
        Row({ space: 8 }) {
          Image($r('app.media.ic_warning'))
            .width(16)
            .height(16)
            .fillColor('#ef4444')

          Text(this.errorMessage)
            .fontSize(14)
            .fontColor('#ef4444')
        }
        .width('100%')
        .padding(12)
        .backgroundColor('#ef444420')
        .borderRadius(8)
      }

      // 设备列表
      if (this.devices.length > 0) {
        List({ space: 8 }) {
          ForEach(this.devices, (device: ScanResult) => {
            ListItem() {
              this.DeviceItem(device)
            }
          }, (device: ScanResult) => device.macAddress)
        }
        .width('100%')
        .height(280)
        .scrollBar(BarState.Auto)
      } else if (!this.isScanning && !this.errorMessage) {
        Column({ space: 12 }) {
          Image($r('app.media.ic_bluetooth'))
            .width(48)
            .height(48)
            .fillColor('#6b7280')

          Text('正在搜索附近的设备...')
            .fontSize(14)
            .fontColor('#9ca3af')
        }
        .width('100%')
        .height(200)
        .justifyContent(FlexAlign.Center)
      }

      // 提示文字
      Text('请确保设备已开启并处于可发现状态')
        .fontSize(12)
        .fontColor('#6b7280')
        .width('100%')
        .textAlign(TextAlign.Center)

      // 取消按钮
      Button('取消')
        .width('100%')
        .height(44)
        .fontSize(16)
        .fontColor('#9ca3af')
        .backgroundColor('#1a3d2a')
        .borderRadius(8)
        .onClick(() => {
          bleManager.stopScan()
          this.controller.close()
        })
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#1C2E24')
    .borderRadius(16)
  }

  @Builder
  DeviceItem(device: ScanResult) {
    Row({ space: 12 }) {
      // 蓝牙图标
      Stack() {
        Circle()
          .width(40)
          .height(40)
          .fill('#36e27b20')

        Image($r('app.media.ic_bluetooth'))
          .width(20)
          .height(20)
          .fillColor('#36e27b')
      }

      // 设备信息
      Column({ space: 4 }) {
        Row({ space: 8 }) {
          Text(device.deviceName)
            .fontSize(16)
            .fontColor('#ffffff')
            .fontWeight(FontWeight.Medium)

          // 已绑定标识
          if (device.macAddress === this.boundDeviceMac) {
            Text('已绑定')
              .fontSize(10)
              .fontColor('#36e27b')
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .backgroundColor('#36e27b20')
              .borderRadius(4)
          }
        }

        Text(device.macAddress)
          .fontSize(12)
          .fontColor('#9ca3af')
      }
      .alignItems(HorizontalAlign.Start)

      Blank()

      // 信号强度
      Column({ space: 2 }) {
        Text(this.getRssiLabel(device.rssi))
          .fontSize(10)
          .fontColor('#9ca3af')

        // 信号图标
        Row({ space: 2 }) {
          ForEach([1, 2, 3, 4], (level: number) => {
            Rect()
              .width(4)
              .height(4 + level * 3)
              .fill(this.getRssiLevel(device.rssi) >= level ? '#36e27b' : '#374151')
              .borderRadius(1)
          })
        }
        .alignItems(VerticalAlign.Bottom)
      }
      .alignItems(HorizontalAlign.End)

      // 连接中指示
      if (this.selectedDevice?.macAddress === device.macAddress && this.isConnecting) {
        LoadingProgress()
          .width(20)
          .height(20)
          .color('#36e27b')
      }
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.selectedDevice?.macAddress === device.macAddress ? '#36e27b20' : '#112117')
    .borderRadius(12)
    .onClick(() => {
      if (!this.isConnecting) {
        this.selectDevice(device)
      }
    })
  }

  private getRssiLevel(rssi: number): number {
    if (rssi >= -50) return 4
    if (rssi >= -60) return 3
    if (rssi >= -70) return 2
    return 1
  }

  private getRssiLabel(rssi: number): string {
    if (rssi >= -50) return '极强'
    if (rssi >= -60) return '强'
    if (rssi >= -70) return '中'
    return '弱'
  }
}
