// 蓝牙测试页面 - BLE 设备扫描、连接、数据读写测试
import { router } from '@kit.ArkUI'
import { access, ble, connection } from '@kit.ConnectivityKit'
import { BusinessError } from '@kit.BasicServicesKit'
import { abilityAccessCtrl, Permissions, common } from '@kit.AbilityKit'
import { bleManager, ConnectionState, ScanResult } from '../../services/BleManager'
import { BleStatus, BleDeviceInfo, BleProtocolParser, StatusBits } from '../../utils/BleProtocolParser'

// 已配对设备信息
interface PairedDevice {
  deviceId: string
  deviceName: string
  deviceClass: number
}

// 日志条目
class LogEntry {
  time: string = ''
  message: string = ''
  type: 'info' | 'success' | 'error' | 'warn' = 'info'

  constructor(message: string, type: 'info' | 'success' | 'error' | 'warn' = 'info') {
    const now = new Date()
    this.time = `${now.getHours().toString().padStart(2, '0')}:${now.getMinutes().toString().padStart(2, '0')}:${now.getSeconds().toString().padStart(2, '0')}`
    this.message = message
    this.type = type
  }
}

@Entry
@Component
struct BluetoothTestPage {
  // 蓝牙基础状态
  @State bluetoothState: string = '未知'
  @State hasPermission: boolean = false

  // BLE 扫描状态
  @State isScanning: boolean = false
  @State discoveredDevices: ScanResult[] = []
  @State scanMode: 'all' | 'aqua' = 'all'  // 扫描模式：all=所有设备, aqua=仅养鱼设备

  // 已配对设备列表
  @State pairedDevices: PairedDevice[] = []

  // 已发现的设备地址集合（用于去重）
  private discoveredAddresses: Set<string> = new Set()

  // BLE 连接状态
  @State connectionState: ConnectionState = 'disconnected'
  @State connectedDeviceInfo: BleDeviceInfo | null = null

  // 实时数据
  @State currentStatus: BleStatus | null = null
  @State statusBits: StatusBits | null = null

  // 调试日志
  @State logs: LogEntry[] = []
  private maxLogs: number = 50

  // 监听器引用
  private statusListener: (status: BleStatus) => void = () => {}
  private stateListener: (state: ConnectionState) => void = () => {}

  aboutToAppear(): void {
    this.checkPermission()
    this.checkBluetoothState()
    this.setupListeners()
    this.addLog('页面初始化完成', 'info')
  }

  aboutToDisappear(): void {
    this.stopScan()
    ble.off('BLEDeviceFind')  // 确保取消订阅
    bleManager.removeStatusListener(this.statusListener)
    bleManager.removeStateListener(this.stateListener)
    this.addLog('页面退出，清理资源', 'info')
  }

  // 设置监听器
  setupListeners(): void {
    this.statusListener = (status: BleStatus) => {
      this.currentStatus = status
      this.statusBits = BleProtocolParser.extractStatusBits(status.statusBits)
    }

    this.stateListener = (state: ConnectionState) => {
      this.connectionState = state
      if (state === 'connected') {
        this.addLog('设备已连接', 'success')
      } else if (state === 'disconnected') {
        this.addLog('设备已断开', 'warn')
        this.connectedDeviceInfo = null
        this.currentStatus = null
        this.statusBits = null
      }
    }

    bleManager.addStatusListener(this.statusListener)
    bleManager.addStateListener(this.stateListener)

    // 同步当前状态
    this.connectionState = bleManager.connectionState
    this.currentStatus = bleManager.currentStatus
    if (this.currentStatus) {
      this.statusBits = BleProtocolParser.extractStatusBits(this.currentStatus.statusBits)
    }
  }

  // 添加日志
  addLog(message: string, type: 'info' | 'success' | 'error' | 'warn' = 'info'): void {
    const entry = new LogEntry(message, type)
    this.logs = [entry, ...this.logs.slice(0, this.maxLogs - 1)]
  }

  // 检查蓝牙权限（包括位置权限，BLE扫描需要）
  async checkPermission(): Promise<void> {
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
        this.addLog('蓝牙和位置权限已授予', 'success')
      } else {
        // 详细显示哪些权限被拒绝
        if (result.authResults[0] !== 0) {
          this.addLog('蓝牙权限被拒绝', 'error')
        }
        if (result.authResults[1] !== 0) {
          this.addLog('位置权限被拒绝（BLE扫描需要）', 'error')
        }
      }
    } catch (err) {
      const error = err as BusinessError
      this.addLog(`权限检查失败: ${error.message}`, 'error')
    }
  }

  // 检查蓝牙状态
  checkBluetoothState(): void {
    try {
      const state = access.getState()
      switch (state) {
        case access.BluetoothState.STATE_OFF:
          this.bluetoothState = '已关闭'
          break
        case access.BluetoothState.STATE_ON:
          this.bluetoothState = '已开启'
          break
        default:
          this.bluetoothState = '未知'
      }
      this.addLog(`蓝牙状态: ${this.bluetoothState}`, 'info')
    } catch (err) {
      this.bluetoothState = '获取失败'
      this.addLog('获取蓝牙状态失败', 'error')
    }
  }

  // 开启蓝牙
  enableBluetooth(): void {
    try {
      const state = access.getState()
      if (state === access.BluetoothState.STATE_OFF) {
        access.enableBluetooth()
        this.addLog('正在开启蓝牙...', 'info')
        setTimeout(() => this.checkBluetoothState(), 2000)
      } else {
        this.addLog('蓝牙已开启', 'info')
      }
    } catch (err) {
      const error = err as BusinessError
      this.addLog(`开启蓝牙失败: ${error.message}`, 'error')
    }
  }

  // 获取系统已配对的蓝牙设备
  getPairedDevices(): void {
    try {
      const devices = connection.getPairedDevices()
      this.pairedDevices = devices.map(deviceId => {
        let deviceName = '未知设备'
        let deviceClass = 0
        try {
          deviceName = connection.getRemoteDeviceName(deviceId)
          deviceClass = connection.getRemoteDeviceClass(deviceId).majorClass
        } catch (e) {
          // 忽略获取名称失败的情况
        }
        return {
          deviceId: deviceId,
          deviceName: deviceName,
          deviceClass: deviceClass
        } as PairedDevice
      })
      
      this.addLog(`获取到 ${this.pairedDevices.length} 个已配对设备`, 'success')
      
      // 将已配对设备也添加到发现列表（方便测试连接）
      for (const device of this.pairedDevices) {
        const scanResult: ScanResult = {
          macAddress: device.deviceId,
          deviceName: device.deviceName,
          rssi: 0  // 已配对设备没有 RSSI
        }
        
        if (!this.discoveredAddresses.has(device.deviceId)) {
          this.discoveredAddresses.add(device.deviceId)
          this.discoveredDevices = [...this.discoveredDevices, scanResult]
          this.addLog(`已配对: ${device.deviceName}`, 'info')
        }
      }
    } catch (err) {
      const error = err as BusinessError
      this.addLog(`获取已配对设备失败: ${error.code} - ${error.message}`, 'error')
    }
  }

  // 开始 BLE 扫描（使用常见 Service UUID 扫描大部分 BLE 设备）
  startBleScan(): void {
    if (!this.hasPermission) {
      this.addLog('请先授予蓝牙权限', 'warn')
      return
    }
    if (this.bluetoothState !== '已开启') {
      this.addLog('请先开启蓝牙', 'warn')
      return
    }

    this.discoveredDevices = []
    this.discoveredAddresses.clear()
    this.isScanning = true
    this.addLog('开始 BLE 扫描...', 'info')

    try {
      // 注册扫描回调
      ble.on('BLEDeviceFind', (results: ble.ScanResult[]) => {
        this.handleScanResults(results)
      })

      // 使用常见的 BLE Service UUID 进行扫描
      // 这些是标准的 BLE 服务，大部分 BLE 设备都会广播其中之一
      const filters: ble.ScanFilter[] = [
        { serviceUuid: '00001800-0000-1000-8000-00805f9b34fb' },  // Generic Access
        { serviceUuid: '00001801-0000-1000-8000-00805f9b34fb' },  // Generic Attribute
        { serviceUuid: '0000180a-0000-1000-8000-00805f9b34fb' },  // Device Information
        { serviceUuid: '0000180f-0000-1000-8000-00805f9b34fb' },  // Battery Service
        { serviceUuid: '0000fff0-0000-1000-8000-00805f9b34fb' },  // 养鱼设备自定义服务
        { serviceUuid: '0000ffe0-0000-1000-8000-00805f9b34fb' },  // 常见的透传服务
      ]

      ble.startBLEScan(filters)

      // 15秒后自动停止
      setTimeout(() => {
        if (this.isScanning) {
          this.stopScan()
          this.addLog(`扫描完成，共发现 ${this.discoveredDevices.length} 个设备`, 'info')
        }
      }, 15000)

    } catch (err) {
      const error = err as BusinessError
      this.addLog(`扫描启动失败: ${error.code} - ${error.message}`, 'error')
      this.isScanning = false
    }
  }

  // 处理扫描结果
  handleScanResults(results: ble.ScanResult[]): void {
    for (const result of results) {
      const macAddress = result.deviceId
      
      // 去重
      if (this.discoveredAddresses.has(macAddress)) {
        continue
      }
      this.discoveredAddresses.add(macAddress)

      const deviceName = result.deviceName || '未知设备'
      const rssi = result.rssi

      const device: ScanResult = {
        macAddress: macAddress,
        deviceName: deviceName,
        rssi: rssi
      }

      this.discoveredDevices = [...this.discoveredDevices, device]
      this.addLog(`发现: ${deviceName} (${rssi} dBm)`, 'success')
    }
  }

  // 停止扫描
  stopScan(): void {
    if (this.isScanning) {
      try {
        ble.off('BLEDeviceFind')
        ble.stopBLEScan()
      } catch (err) {
        console.error('停止扫描失败:', err)
      }
      this.isScanning = false
      this.addLog('扫描已停止', 'info')
    }
  }

  // 连接设备
  async connectDevice(device: ScanResult): Promise<void> {
    this.stopScan()
    this.addLog(`正在连接 ${device.deviceName}...`, 'info')

    const deviceInfo = await bleManager.connect(device.macAddress)
    if (deviceInfo) {
      this.connectedDeviceInfo = deviceInfo
      this.addLog(`连接成功! 设备ID: ${deviceInfo.deviceId}`, 'success')
      this.addLog(`设备类型: ${BleProtocolParser.getDeviceTypeName(deviceInfo.deviceType)}`, 'info')
      this.addLog(`固件版本: ${deviceInfo.firmwareVersion}`, 'info')
    } else {
      this.addLog('连接失败', 'error')
    }
  }

  // 断开连接
  disconnectDevice(): void {
    bleManager.disconnect()
    this.addLog('已断开连接', 'info')
  }

  // 控制灯光
  async controlLight(on: boolean): Promise<void> {
    const success = await bleManager.controlLight(on, 100, 128)
    this.addLog(success ? `灯光已${on ? '开启' : '关闭'}` : '灯光控制失败', success ? 'success' : 'error')
  }

  // 控制加热
  async controlHeater(on: boolean): Promise<void> {
    const success = await bleManager.controlTemperature(on, 260) // 26.0℃
    this.addLog(success ? `加热已${on ? '开启' : '关闭'}` : '加热控制失败', success ? 'success' : 'error')
  }

  // 手动喂食
  async feedFish(): Promise<void> {
    const success = await bleManager.feed(5)
    this.addLog(success ? '喂食指令已发送' : '喂食失败', success ? 'success' : 'error')
  }

  // 控制过滤器
  async controlFilter(on: boolean): Promise<void> {
    const success = await bleManager.controlFilter(on, 2)
    this.addLog(success ? `过滤器已${on ? '开启' : '关闭'}` : '过滤器控制失败', success ? 'success' : 'error')
  }

  // 获取连接状态颜色
  getConnectionStateColor(): string {
    switch (this.connectionState) {
      case 'connected': return '#36e27b'
      case 'connecting': return '#eab308'
      default: return '#9eb7a8'
    }
  }

  // 获取连接状态文字
  getConnectionStateText(): string {
    switch (this.connectionState) {
      case 'connected': return '已连接'
      case 'connecting': return '连接中...'
      default: return '未连接'
    }
  }

  // 获取日志颜色
  getLogColor(type: string): string {
    switch (type) {
      case 'success': return '#36e27b'
      case 'error': return '#ef4444'
      case 'warn': return '#eab308'
      default: return '#9eb7a8'
    }
  }

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Row() {
          Text('←')
            .fontSize(24)
            .fontColor($r('app.color.text_primary'))
        }
        .width(40)
        .height(40)
        .justifyContent(FlexAlign.Center)
        .onClick(() => router.back())

        Text('蓝牙测试')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))

        Blank()

        // 连接状态指示
        Row() {
          Circle()
            .width(8)
            .height(8)
            .fill(this.getConnectionStateColor())
          Text(this.getConnectionStateText())
            .fontSize(12)
            .fontColor(this.getConnectionStateColor())
            .margin({ left: 4 })
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 56, bottom: 12 })

      Scroll() {
        Column() {
          // 状态卡片
          this.StatusCard()

          // 操作按钮
          this.ActionButtons()

          // 已连接设备信息
          if (this.connectionState === 'connected' && this.connectedDeviceInfo) {
            this.ConnectedDeviceCard()
          }

          // 实时数据卡片
          if (this.currentStatus) {
            this.RealtimeDataCard()
          }

          // 设备控制卡片
          if (this.connectionState === 'connected') {
            this.ControlCard()
          }

          // 发现的设备列表
          this.DeviceListCard()

          // 调试日志
          this.LogCard()
        }
        .width('100%')
        .padding(16)
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }

  // 状态卡片
  @Builder
  StatusCard() {
    Column() {
      Row() {
        Text('蓝牙状态')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
        Blank()
        Text(this.bluetoothState)
          .fontSize(14)
          .fontColor(this.bluetoothState === '已开启' ? '#36e27b' : '#9eb7a8')
      }
      .width('100%')
      .margin({ bottom: 8 })

      Row() {
        Text('权限状态')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
        Blank()
        Text(this.hasPermission ? '已授权' : '未授权')
          .fontSize(14)
          .fontColor(this.hasPermission ? '#36e27b' : '#ef4444')
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .margin({ bottom: 12 })
  }

  // 操作按钮
  @Builder
  ActionButtons() {
    Column() {
      Row() {
        Button('开启蓝牙')
          .fontSize(13)
          .fontColor('#ffffff')
          .backgroundColor('#3b82f6')
          .borderRadius(12)
          .height(36)
          .layoutWeight(1)
          .onClick(() => this.enableBluetooth())

        Button('刷新状态')
          .fontSize(13)
          .fontColor('#ffffff')
          .backgroundColor('#6b7280')
          .borderRadius(12)
          .height(36)
          .layoutWeight(1)
          .margin({ left: 8 })
          .onClick(() => this.checkBluetoothState())
      }
      .width('100%')
      .margin({ bottom: 8 })

      Row() {
        Button('已配对设备')
          .fontSize(13)
          .fontColor('#ffffff')
          .backgroundColor('#a855f7')
          .borderRadius(12)
          .height(36)
          .layoutWeight(1)
          .onClick(() => this.getPairedDevices())

        Button(this.isScanning ? '停止扫描' : 'BLE 扫描')
          .fontSize(13)
          .fontColor('#ffffff')
          .backgroundColor(this.isScanning ? '#ef4444' : '#36e27b')
          .borderRadius(12)
          .height(36)
          .layoutWeight(1)
          .margin({ left: 8 })
          .onClick(() => {
            if (this.isScanning) {
              this.stopScan()
            } else {
              this.startBleScan()
            }
          })
      }
      .width('100%')
      .margin({ bottom: 8 })

      if (this.connectionState === 'connected') {
        Row() {
          Button('断开连接')
            .fontSize(13)
            .fontColor('#ffffff')
            .backgroundColor('#ef4444')
            .borderRadius(12)
            .height(36)
            .layoutWeight(1)
            .onClick(() => this.disconnectDevice())
        }
        .width('100%')
      }
    }
    .margin({ bottom: 12 })
  }

  // 已连接设备信息卡片
  @Builder
  ConnectedDeviceCard() {
    Column() {
      Text('已连接设备')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 12 })

      Row() {
        Column() {
          Text('🐟')
            .fontSize(24)
        }
        .width(48)
        .height(48)
        .backgroundColor('#36e27b20')
        .borderRadius(24)
        .justifyContent(FlexAlign.Center)

        Column() {
          Text(this.connectedDeviceInfo?.deviceName || '养鱼设备')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
          Text(`ID: ${this.connectedDeviceInfo?.deviceId || '-'}`)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 2 })
          Row() {
            Text(BleProtocolParser.getDeviceTypeName(this.connectedDeviceInfo?.deviceType || 0))
              .fontSize(11)
              .fontColor('#36e27b')
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .backgroundColor('#36e27b20')
              .borderRadius(4)
            Text(`v${this.connectedDeviceInfo?.firmwareVersion || '0.0'}`)
              .fontSize(11)
              .fontColor('#9eb7a8')
              .margin({ left: 8 })
          }
          .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 })
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .margin({ bottom: 12 })
  }

  // 实时数据卡片
  @Builder
  RealtimeDataCard() {
    Column() {
      Text('实时数据')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 12 })

      // 数据网格
      Row() {
        this.DataItem('🌡️', '水温', BleProtocolParser.formatTemperature(this.currentStatus?.temperature || 0), '#f97316')
        this.DataItem('💧', 'pH', BleProtocolParser.formatPH(this.currentStatus?.ph || 0), '#3b82f6')
      }
      .width('100%')
      .margin({ bottom: 8 })

      Row() {
        this.DataItem('📊', 'TDS', BleProtocolParser.formatTDS(this.currentStatus?.tds || 0), '#a855f7')
        this.DataItem('🌊', '水位', `${this.currentStatus?.waterLevel || 0}%`, '#14b8a6')
      }
      .width('100%')
      .margin({ bottom: 12 })

      // 状态位
      if (this.statusBits) {
        Row() {
          this.StatusBitItem('💡', '灯光', this.statusBits.lightOn)
          this.StatusBitItem('🔥', '加热', this.statusBits.heaterOn)
          this.StatusBitItem('🌀', '过滤', this.statusBits.filterOn)
          this.StatusBitItem('🍽️', '喂食', this.statusBits.feeding)
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .margin({ bottom: 12 })
  }

  @Builder
  DataItem(icon: string, label: string, value: string, color: string) {
    Column() {
      Row() {
        Text(icon)
          .fontSize(16)
        Text(label)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .margin({ left: 4 })
      }
      Text(value)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)
        .margin({ top: 4 })
    }
    .layoutWeight(1)
    .padding(12)
    .backgroundColor($r('app.color.card_highlight'))
    .borderRadius(12)
    .margin({ right: 8 })
  }

  @Builder
  StatusBitItem(icon: string, label: string, isOn: boolean) {
    Column() {
      Text(icon)
        .fontSize(20)
      Text(label)
        .fontSize(10)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 2 })
      Text(isOn ? '开' : '关')
        .fontSize(11)
        .fontColor(isOn ? '#36e27b' : '#9eb7a8')
        .fontWeight(FontWeight.Medium)
    }
    .padding(8)
  }

  // 设备控制卡片
  @Builder
  ControlCard() {
    Column() {
      Text('设备控制')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 12 })

      Row() {
        Button('💡 开灯')
          .fontSize(13)
          .fontColor('#ffffff')
          .backgroundColor('#eab308')
          .borderRadius(12)
          .height(40)
          .layoutWeight(1)
          .onClick(() => this.controlLight(true))

        Button('💡 关灯')
          .fontSize(13)
          .fontColor('#ffffff')
          .backgroundColor('#6b7280')
          .borderRadius(12)
          .height(40)
          .layoutWeight(1)
          .margin({ left: 8 })
          .onClick(() => this.controlLight(false))
      }
      .width('100%')
      .margin({ bottom: 8 })

      Row() {
        Button('🔥 开加热')
          .fontSize(13)
          .fontColor('#ffffff')
          .backgroundColor('#f97316')
          .borderRadius(12)
          .height(40)
          .layoutWeight(1)
          .onClick(() => this.controlHeater(true))

        Button('🔥 关加热')
          .fontSize(13)
          .fontColor('#ffffff')
          .backgroundColor('#6b7280')
          .borderRadius(12)
          .height(40)
          .layoutWeight(1)
          .margin({ left: 8 })
          .onClick(() => this.controlHeater(false))
      }
      .width('100%')
      .margin({ bottom: 8 })

      Row() {
        Button('🍽️ 喂食')
          .fontSize(13)
          .fontColor('#ffffff')
          .backgroundColor('#36e27b')
          .borderRadius(12)
          .height(40)
          .layoutWeight(1)
          .onClick(() => this.feedFish())

        Button('🌀 过滤器')
          .fontSize(13)
          .fontColor('#ffffff')
          .backgroundColor('#3b82f6')
          .borderRadius(12)
          .height(40)
          .layoutWeight(1)
          .margin({ left: 8 })
          .onClick(() => this.controlFilter(true))
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .margin({ bottom: 12 })
  }

  // 设备列表卡片
  @Builder
  DeviceListCard() {
    Column() {
      Row() {
        Text('发现的设备')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Blank()
        Text(`${this.discoveredDevices.length} 个`)
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
      }
      .width('100%')
      .margin({ bottom: 12 })

      if (this.isScanning) {
        Row() {
          LoadingProgress()
            .width(20)
            .height(20)
            .color($r('app.color.primary'))
          Text('正在扫描...')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .margin({ left: 8 })
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .padding(16)
      }

      if (this.discoveredDevices.length === 0 && !this.isScanning) {
        Column() {
          Text('📡')
            .fontSize(40)
          Text('暂无发现设备')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 8 })
          Text('点击"BLE 扫描"搜索养鱼设备')
            .fontSize(12)
            .fontColor('#9eb7a8')
            .margin({ top: 4 })
        }
        .width('100%')
        .padding(24)
        .justifyContent(FlexAlign.Center)
      } else {
        ForEach(this.discoveredDevices, (device: ScanResult) => {
          Row() {
            Column() {
              Text('🐟')
                .fontSize(18)
            }
            .width(40)
            .height(40)
            .backgroundColor('#3b82f620')
            .borderRadius(20)
            .justifyContent(FlexAlign.Center)

            Column() {
              Text(device.deviceName)
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
              Text(device.macAddress)
                .fontSize(11)
                .fontColor($r('app.color.text_secondary'))
                .margin({ top: 2 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            .margin({ left: 12 })

            Column() {
              Text(`${device.rssi} dBm`)
                .fontSize(11)
                .fontColor('#9eb7a8')
              Button('连接')
                .fontSize(12)
                .fontColor('#ffffff')
                .backgroundColor('#36e27b')
                .borderRadius(8)
                .height(28)
                .margin({ top: 4 })
                .onClick(() => this.connectDevice(device))
            }
            .alignItems(HorizontalAlign.End)
          }
          .width('100%')
          .padding(12)
          .backgroundColor($r('app.color.card_highlight'))
          .borderRadius(12)
          .margin({ bottom: 8 })
        })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .margin({ bottom: 12 })
  }

  // 调试日志卡片
  @Builder
  LogCard() {
    Column() {
      Row() {
        Text('调试日志')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Blank()
        Text('清空')
          .fontSize(12)
          .fontColor('#9eb7a8')
          .onClick(() => {
            this.logs = []
          })
      }
      .width('100%')
      .margin({ bottom: 12 })

      Column() {
        ForEach(this.logs, (log: LogEntry, index: number) => {
          Row() {
            Text(`[${log.time}]`)
              .fontSize(11)
              .fontColor('#6b7280')
              .fontFamily('monospace')
            Text(log.message)
              .fontSize(12)
              .fontColor(this.getLogColor(log.type))
              .margin({ left: 8 })
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .width('100%')
          .padding({ top: 4, bottom: 4 })
        })
      }
      .width('100%')
      .constraintSize({ maxHeight: 200 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
  }
}
