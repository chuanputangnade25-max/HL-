/**
 * BLE 蓝牙管理器
 * 单例模式，管理所有 BLE 操作
 * 遵循养鱼 BLE 协议规范 V2.0
 */

import { ble } from '@kit.ConnectivityKit'
import { BusinessError } from '@kit.BasicServicesKit'
import { BleProtocolParser, BleStatus, BleDeviceInfo, StatusBits } from '../utils/BleProtocolParser'

// 连接状态类型
export type ConnectionState = 'disconnected' | 'connecting' | 'connected'

// 扫描结果
export interface ScanResult {
  macAddress: string
  deviceName: string
  rssi: number
}

// 格式化状态结果
export interface FormattedStatus {
  temperature: string
  ph: string
  tds: string
  waterLevel: string
}

// 状态监听器类型
type StatusListener = (status: BleStatus) => void
type StateListener = (state: ConnectionState) => void
type ScanListener = (device: ScanResult) => void

export class BleManager {
  private static instance: BleManager | null = null

  // 状态
  private _connectionState: ConnectionState = 'disconnected'
  private _connectedDeviceMac: string | null = null
  private _connectedDeviceId: string | null = null
  private _currentStatus: BleStatus | null = null
  private _lastStatus: BleStatus | null = null  // 离线时保留最后状态

  // GATT 客户端
  private gattClient: ble.GattClientDevice | null = null

  // 监听器
  private statusListeners: StatusListener[] = []
  private stateListeners: StateListener[] = []
  private scanListener: ScanListener | null = null

  // 扫描状态
  private isScanning: boolean = false

  private constructor() {}

  // ============ 单例获取 ============
  static getInstance(): BleManager {
    if (!BleManager.instance) {
      BleManager.instance = new BleManager()
    }
    return BleManager.instance
  }


  // ============ Getters ============
  get connectionState(): ConnectionState {
    return this._connectionState
  }

  get connectedDeviceId(): string | null {
    return this._connectedDeviceId
  }

  get connectedDeviceMac(): string | null {
    return this._connectedDeviceMac
  }

  get currentStatus(): BleStatus | null {
    return this._currentStatus
  }

  get lastStatus(): BleStatus | null {
    return this._lastStatus
  }

  get isConnected(): boolean {
    return this._connectionState === 'connected'
  }

  // ============ 扫描功能 ============

  /**
   * 开始扫描 BLE 设备
   * 只返回符合协议的设备 (名称以 "Aqua" 开头)
   */
  startScan(onDeviceFound: ScanListener): void {
    if (this.isScanning) {
      this.stopScan()
    }

    this.scanListener = onDeviceFound
    this.isScanning = true

    try {
      // 设置扫描过滤器
      const filters: ble.ScanFilter[] = [{
        serviceUuid: BleProtocolParser.SERVICE_UUID
      }]

      const options: ble.ScanOptions = {
        interval: 0,
        dutyMode: ble.ScanDuty.SCAN_MODE_LOW_LATENCY,
        matchMode: ble.MatchMode.MATCH_MODE_AGGRESSIVE
      }

      // 注册扫描回调
      ble.on('BLEDeviceFind', (results: ble.ScanResult[]) => {
        this.handleScanResults(results)
      })

      // 开始扫描
      ble.startBLEScan(filters, options)
      console.info('BleManager: Scan started')

      // 12秒后自动停止扫描
      setTimeout(() => {
        if (this.isScanning) {
          this.stopScan()
        }
      }, 12000)

    } catch (err) {
      console.error('BleManager: Failed to start scan', err)
      this.isScanning = false
    }
  }

  /**
   * 停止扫描
   */
  stopScan(): void {
    if (!this.isScanning) {
      return
    }

    try {
      ble.off('BLEDeviceFind')
      ble.stopBLEScan()
      this.isScanning = false
      this.scanListener = null
      console.info('BleManager: Scan stopped')
    } catch (err) {
      console.error('BleManager: Failed to stop scan', err)
    }
  }

  /**
   * 处理扫描结果
   */
  private handleScanResults(results: ble.ScanResult[]): void {
    for (const result of results) {
      const deviceName = result.deviceName || ''

      // 过滤：只接受 "Aqua" 开头的设备
      if (BleProtocolParser.isValidDeviceName(deviceName)) {
        const scanResult: ScanResult = {
          macAddress: result.deviceId,
          deviceName: deviceName,
          rssi: result.rssi
        }

        if (this.scanListener) {
          this.scanListener(scanResult)
        }
      }
    }
  }


  // ============ 连接管理 ============

  /**
   * 连接到 BLE 设备
   * 如果已有连接，会先断开
   */
  async connect(macAddress: string): Promise<BleDeviceInfo | null> {
    // 单连接策略：先断开现有连接
    if (this._connectionState !== 'disconnected') {
      this.disconnect()
      // 等待断开完成
      await new Promise<void>(resolve => setTimeout(resolve, 500))
    }

    this.updateConnectionState('connecting')
    this._connectedDeviceMac = macAddress

    try {
      // 创建 GATT 客户端
      this.gattClient = ble.createGattClientDevice(macAddress)

      // 注册连接状态回调
      this.gattClient.on('BLEConnectionStateChange', (state: ble.BLEConnectionChangeState) => {
        this.handleConnectionStateChange(state)
      })

      // 发起连接
      await this.gattClient.connect()
      console.info('BleManager: Connected to', macAddress)

      // 发现服务
      const services = await this.gattClient.getServices()
      const targetService = services.find(s => s.serviceUuid === BleProtocolParser.SERVICE_UUID)

      if (!targetService) {
        console.error('BleManager: Target service not found')
        this.disconnect()
        return null
      }

      // 读取设备信息
      const deviceInfo = await this.readDeviceInfo()
      if (deviceInfo) {
        this._connectedDeviceId = deviceInfo.deviceId
      }

      // 订阅状态通知
      await this.subscribeStatusNotify()

      this.updateConnectionState('connected')
      return deviceInfo

    } catch (err) {
      console.error('BleManager: Connection failed', err)
      this.disconnect()
      return null
    }
  }

  /**
   * 断开连接
   */
  disconnect(): void {
    // 保存最后状态
    if (this._currentStatus) {
      this._lastStatus = this.copyBleStatus(this._currentStatus)
    }

    if (this.gattClient) {
      try {
        this.gattClient.off('BLEConnectionStateChange')
        this.gattClient.off('BLECharacteristicChange')
        this.gattClient.disconnect()
        this.gattClient.close()
      } catch (err) {
        console.error('BleManager: Disconnect error', err)
      }
      this.gattClient = null
    }

    this._connectedDeviceMac = null
    this._connectedDeviceId = null
    this._currentStatus = null
    this.updateConnectionState('disconnected')
    console.info('BleManager: Disconnected')
  }

  /**
   * 复制 BleStatus 对象
   */
  private copyBleStatus(status: BleStatus): BleStatus {
    return {
      temperature: status.temperature,
      ph: status.ph,
      tds: status.tds,
      waterLevel: status.waterLevel,
      statusBits: status.statusBits,
      timestamp: status.timestamp
    }
  }

  /**
   * 处理连接状态变化
   */
  private handleConnectionStateChange(state: ble.BLEConnectionChangeState): void {
    if (state.state === 0) {  // STATE_DISCONNECTED = 0
      // 保存最后状态
      if (this._currentStatus) {
        this._lastStatus = this.copyBleStatus(this._currentStatus)
      }
      this._currentStatus = null
      this.updateConnectionState('disconnected')
      console.info('BleManager: Connection lost')
    }
  }


  // ============ 数据操作 ============

  /**
   * 读取设备信息 (0xFFF1)
   */
  async readDeviceInfo(): Promise<BleDeviceInfo | null> {
    if (!this.gattClient) {
      return null
    }

    try {
      const characteristic: ble.BLECharacteristic = {
        serviceUuid: BleProtocolParser.SERVICE_UUID,
        characteristicUuid: BleProtocolParser.CHAR_DEVICE_INFO,
        characteristicValue: new ArrayBuffer(0),
        descriptors: []
      }

      const result = await this.gattClient.readCharacteristicValue(characteristic)
      if (result.characteristicValue) {
        return BleProtocolParser.parseDeviceInfo(result.characteristicValue)
      }
      return null
    } catch (err) {
      console.error('BleManager: Failed to read device info', err)
      return null
    }
  }

  /**
   * 订阅状态通知 (0xFFF2)
   */
  private async subscribeStatusNotify(): Promise<void> {
    if (!this.gattClient) {
      return
    }

    try {
      // 注册特征值变化回调
      this.gattClient.on('BLECharacteristicChange', (char: ble.BLECharacteristic) => {
        if (char.characteristicUuid === BleProtocolParser.CHAR_STATUS) {
          this.handleStatusNotify(char.characteristicValue)
        }
      })

      // 启用通知
      const notifyChar: ble.BLECharacteristic = {
        serviceUuid: BleProtocolParser.SERVICE_UUID,
        characteristicUuid: BleProtocolParser.CHAR_STATUS,
        characteristicValue: new ArrayBuffer(0),
        descriptors: []
      }
      await this.gattClient.setCharacteristicChangeNotification(notifyChar, true)

      console.info('BleManager: Status notify subscribed')
    } catch (err) {
      console.error('BleManager: Failed to subscribe status notify', err)
    }
  }

  /**
   * 处理状态通知数据
   */
  private handleStatusNotify(data: ArrayBuffer): void {
    const status = BleProtocolParser.parseStatus(data)
    if (status) {
      this._currentStatus = status
      this._lastStatus = this.copyBleStatus(status)  // 同时更新最后状态
      this.notifyStatusListeners(status)
    }
  }

  /**
   * 发送控制命令 (0xFFF3)
   */
  async sendCommand(command: Uint8Array): Promise<boolean> {
    if (!this.gattClient || this._connectionState !== 'connected') {
      console.warn('BleManager: Cannot send command, not connected')
      return false
    }

    try {
      const characteristic: ble.BLECharacteristic = {
        serviceUuid: BleProtocolParser.SERVICE_UUID,
        characteristicUuid: BleProtocolParser.CHAR_CONTROL,
        characteristicValue: command.buffer as ArrayBuffer,
        descriptors: []
      }

      await this.gattClient.writeCharacteristicValue(characteristic, ble.GattWriteType.WRITE)
      console.info('BleManager: Command sent')
      return true
    } catch (err) {
      console.error('BleManager: Failed to send command', err)
      return false
    }
  }

  // ============ 便捷控制方法 ============

  /**
   * 控制灯光
   */
  async controlLight(on: boolean, brightness: number = 100, colorTemp: number = 128): Promise<boolean> {
    const cmd = BleProtocolParser.buildLightCommand(on, brightness, colorTemp)
    return this.sendCommand(cmd)
  }

  /**
   * 控制温度
   */
  async controlTemperature(on: boolean, targetTemp: number): Promise<boolean> {
    const cmd = BleProtocolParser.buildTempCommand(on, targetTemp)
    return this.sendCommand(cmd)
  }

  /**
   * 手动喂食
   */
  async feed(amount: number = 5): Promise<boolean> {
    const cmd = BleProtocolParser.buildFeedCommand(amount)
    return this.sendCommand(cmd)
  }

  /**
   * 控制过滤器
   */
  async controlFilter(on: boolean, level: number = 2): Promise<boolean> {
    const cmd = BleProtocolParser.buildFilterCommand(on, level)
    return this.sendCommand(cmd)
  }


  // ============ 监听器管理 ============

  /**
   * 添加状态监听器
   */
  addStatusListener(listener: StatusListener): void {
    if (!this.statusListeners.includes(listener)) {
      this.statusListeners.push(listener)
    }
  }

  /**
   * 移除状态监听器
   */
  removeStatusListener(listener: StatusListener): void {
    const index = this.statusListeners.indexOf(listener)
    if (index !== -1) {
      this.statusListeners.splice(index, 1)
    }
  }

  /**
   * 添加连接状态监听器
   */
  addStateListener(listener: StateListener): void {
    if (!this.stateListeners.includes(listener)) {
      this.stateListeners.push(listener)
    }
  }

  /**
   * 移除连接状态监听器
   */
  removeStateListener(listener: StateListener): void {
    const index = this.stateListeners.indexOf(listener)
    if (index !== -1) {
      this.stateListeners.splice(index, 1)
    }
  }

  /**
   * 通知状态监听器
   */
  private notifyStatusListeners(status: BleStatus): void {
    for (const listener of this.statusListeners) {
      try {
        listener(status)
      } catch (err) {
        console.error('BleManager: Status listener error', err)
      }
    }
  }

  /**
   * 更新连接状态并通知监听器
   */
  private updateConnectionState(state: ConnectionState): void {
    if (this._connectionState !== state) {
      this._connectionState = state
      for (const listener of this.stateListeners) {
        try {
          listener(state)
        } catch (err) {
          console.error('BleManager: State listener error', err)
        }
      }
    }
  }

  // ============ 辅助方法 ============

  /**
   * 获取格式化的当前状态
   */
  getFormattedStatus(): FormattedStatus | null {
    const status = this._currentStatus || this._lastStatus
    if (!status) {
      return null
    }

    const result: FormattedStatus = {
      temperature: BleProtocolParser.formatTemperature(status.temperature),
      ph: BleProtocolParser.formatPH(status.ph),
      tds: BleProtocolParser.formatTDS(status.tds),
      waterLevel: status.waterLevel + '%'
    }
    return result
  }

  /**
   * 获取状态位信息
   */
  getStatusBits(): StatusBits | null {
    const status = this._currentStatus || this._lastStatus
    if (!status) {
      return null
    }
    return BleProtocolParser.extractStatusBits(status.statusBits)
  }

  /**
   * 检查是否有报警
   */
  hasAlarm(): boolean {
    const bits = this.getStatusBits()
    if (!bits) {
      return false
    }
    return bits.waterLevelAlarm || bits.tempAlarm
  }
}

// 导出单例
export const bleManager = BleManager.getInstance()
