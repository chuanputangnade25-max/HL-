/**
 * 模拟 BLE 设备扫描弹窗
 * 用于模拟器测试，不需要真实蓝牙功能
 * 只有特定关键词的鱼缸才能扫描到设备
 */

import { MOCK_DEVICES } from '../mock/BleMockData'
import { BleProtocolParser } from '../utils/BleProtocolParser'

// 可连接蓝牙的鱼缸关键词
const BLE_KEYWORDS: string[] = ['热带', '观赏', '草缸', '水草', '金龙', '罗汉']

// 模拟扫描结果
class MockScanDevice {
  macAddress: string = ''
  deviceName: string = ''
  rssi: number = 0
  deviceType: number = 0

  constructor(mac: string, name: string, rssi: number, type: number) {
    this.macAddress = mac
    this.deviceName = name
    this.rssi = rssi
    this.deviceType = type
  }
}

@CustomDialog
export struct MockBleDeviceScanDialog {
  controller: CustomDialogController
  onDeviceSelected: (device: MockScanDevice) => void = () => {}
  boundDeviceMac: string = ''
  aquariumName: string = ''  // 鱼缸名称，用于判断是否能扫描到设备

  @State devices: MockScanDevice[] = []
  @State isScanning: boolean = false
  @State selectedDevice: MockScanDevice | null = null
  @State isConnecting: boolean = false
  @State scanProgress: number = 0
  @State canFindDevices: boolean = false  // 是否能发现设备

  aboutToAppear(): void {
    // 检查鱼缸名称是否包含关键词
    this.canFindDevices = this.checkCanFindDevices()
    this.startMockScan()
  }

  // 检查鱼缸名称是否包含可连接蓝牙的关键词
  private checkCanFindDevices(): boolean {
    const name = this.aquariumName.toLowerCase()
    for (let i = 0; i < BLE_KEYWORDS.length; i++) {
      if (name.includes(BLE_KEYWORDS[i].toLowerCase())) {
        return true
      }
    }
    return false
  }

  // 模拟扫描过程
  private startMockScan(): void {
    this.devices = []
    this.isScanning = true
    this.scanProgress = 0

    // 模拟扫描动画
    const progressInterval = setInterval(() => {
      this.scanProgress += 2
      if (this.scanProgress >= 100) {
        clearInterval(progressInterval)
      }
    }, 60)

    // 只有符合条件的鱼缸才能发现设备
    if (this.canFindDevices) {
      const mockDevices = this.getMockDevices()
      let index = 0

      const deviceInterval = setInterval(() => {
        if (index < mockDevices.length) {
          this.devices = [...this.devices, mockDevices[index]]
          index++
        } else {
          clearInterval(deviceInterval)
          this.isScanning = false
        }
      }, 800)

      setTimeout(() => {
        this.isScanning = false
        clearInterval(progressInterval)
        clearInterval(deviceInterval)
        this.scanProgress = 100
      }, 3000)
    } else {
      // 不符合条件，扫描完成但没有设备
      setTimeout(() => {
        this.isScanning = false
        clearInterval(progressInterval)
        this.scanProgress = 100
      }, 3000)
    }
  }

  // 获取模拟设备列表（根据鱼缸名称匹配对应设备）
  private getMockDevices(): MockScanDevice[] {
    const devices: MockScanDevice[] = []
    const name = this.aquariumName.toLowerCase()

    // 根据关键词匹配对应的设备
    if (name.includes('热带') || name.includes('观赏')) {
      // 热带/观赏 -> AquaSensor-001
      const config = MOCK_DEVICES[0]
      devices.push(new MockScanDevice(
        config.macAddress,
        config.deviceName,
        -40 - Math.floor(Math.random() * 20),
        config.deviceType
      ))
    }

    if (name.includes('草缸') || name.includes('水草')) {
      // 草缸/水草 -> AquaSensor-002
      const config = MOCK_DEVICES[1]
      devices.push(new MockScanDevice(
        config.macAddress,
        config.deviceName,
        -45 - Math.floor(Math.random() * 20),
        config.deviceType
      ))
    }

    if (name.includes('金龙') || name.includes('罗汉')) {
      // 金龙/罗汉 -> AquaHeater-001
      const config = MOCK_DEVICES[2]
      devices.push(new MockScanDevice(
        config.macAddress,
        config.deviceName,
        -50 - Math.floor(Math.random() * 20),
        config.deviceType
      ))
    }

    return devices
  }

  // 选择设备
  private selectDevice(device: MockScanDevice): void {
    this.selectedDevice = device
    this.isConnecting = true

    setTimeout(() => {
      this.isConnecting = false
      this.onDeviceSelected(device)
      this.controller.close()
    }, 1500)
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
          Row({ space: 8 }) {
            LoadingProgress()
              .width(20)
              .height(20)
              .color('#36e27b')
            Text('扫描中...')
              .fontSize(14)
              .fontColor('#36e27b')
          }
        } else {
          Button('重新扫描')
            .fontSize(14)
            .fontColor('#36e27b')
            .backgroundColor('transparent')
            .onClick(() => this.startMockScan())
        }
      }
      .width('100%')

      // 扫描进度条
      if (this.isScanning) {
        Column({ space: 4 }) {
          Progress({ value: this.scanProgress, total: 100, type: ProgressType.Linear })
            .width('100%')
            .height(4)
            .color('#36e27b')
            .backgroundColor('#1a3d2a')

          Text(`正在搜索附近的设备... ${this.scanProgress}%`)
            .fontSize(12)
            .fontColor('#9ca3af')
        }
        .width('100%')
      }

      // 设备列表或无设备提示
      if (this.devices.length > 0) {
        List({ space: 8 }) {
          ForEach(this.devices, (device: MockScanDevice) => {
            ListItem() {
              this.DeviceItem(device)
            }
          }, (device: MockScanDevice) => device.macAddress)
        }
        .width('100%')
        .height(280)
        .scrollBar(BarState.Auto)
      } else if (this.isScanning) {
        Column({ space: 12 }) {
          LoadingProgress()
            .width(48)
            .height(48)
            .color('#36e27b')

          Text('正在搜索附近的设备...')
            .fontSize(14)
            .fontColor('#9ca3af')
        }
        .width('100%')
        .height(200)
        .justifyContent(FlexAlign.Center)
      } else {
        // 扫描完成但没有发现设备
        Column({ space: 12 }) {
          Image($r('app.media.ic_bluetooth'))
            .width(48)
            .height(48)
            .fillColor('#6b7280')

          Text('未发现可用设备')
            .fontSize(16)
            .fontColor('#9ca3af')

          Text('请确保蓝牙设备已开启并在附近')
            .fontSize(12)
            .fontColor('#6b7280')
        }
        .width('100%')
        .height(200)
        .justifyContent(FlexAlign.Center)
      }

      // 取消按钮
      Button('取消')
        .width('100%')
        .height(44)
        .fontSize(16)
        .fontColor('#9ca3af')
        .backgroundColor('#1a3d2a')
        .borderRadius(8)
        .onClick(() => {
          this.controller.close()
        })
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#1C2E24')
    .borderRadius(16)
  }

  @Builder
  DeviceItem(device: MockScanDevice) {
    Row({ space: 12 }) {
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

      Column({ space: 4 }) {
        Row({ space: 8 }) {
          Text(device.deviceName)
            .fontSize(16)
            .fontColor('#ffffff')
            .fontWeight(FontWeight.Medium)

          if (device.macAddress === this.boundDeviceMac) {
            Text('已绑定')
              .fontSize(10)
              .fontColor('#36e27b')
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .backgroundColor('#36e27b20')
              .borderRadius(4)
          }
        }

        Row({ space: 8 }) {
          Text(device.macAddress)
            .fontSize(12)
            .fontColor('#9ca3af')

          Text(BleProtocolParser.getDeviceTypeName(device.deviceType))
            .fontSize(10)
            .fontColor('#60a5fa')
            .padding({ left: 4, right: 4, top: 1, bottom: 1 })
            .backgroundColor('#60a5fa20')
            .borderRadius(4)
        }
      }
      .alignItems(HorizontalAlign.Start)

      Blank()

      Column({ space: 2 }) {
        Text(this.getRssiLabel(device.rssi))
          .fontSize(10)
          .fontColor('#9ca3af')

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
