/**
 * 蓝牙鱼缸模拟数据生成器
 * 用于开发和测试时模拟 BLE 设备数据
 */

import { BleStatus, BleDeviceInfo, BleProtocolParser } from '../utils/BleProtocolParser'
import { ScanResult } from '../services/BleManager'

/**
 * BLE 最后状态缓存（本地定义）
 */
export interface MockLastBleStatus {
  temperature: number
  ph: number
  tds: number
  waterLevel: number
  timestamp: number
}

/**
 * 模拟设备配置
 */
export class MockDeviceConfig {
  deviceId: string = ''
  macAddress: string = ''
  deviceName: string = ''
  deviceType: number = 0
  firmwareVersion: string = ''
  baseTemperature: number = 0
  basePh: number = 0
  baseTds: number = 0
  baseWaterLevel: number = 0
  tempVariance: number = 0
  phVariance: number = 0
  tdsVariance: number = 0

  constructor(
    deviceId: string,
    macAddress: string,
    deviceName: string,
    deviceType: number,
    firmwareVersion: string,
    baseTemperature: number,
    basePh: number,
    baseTds: number,
    baseWaterLevel: number,
    tempVariance: number,
    phVariance: number,
    tdsVariance: number
  ) {
    this.deviceId = deviceId
    this.macAddress = macAddress
    this.deviceName = deviceName
    this.deviceType = deviceType
    this.firmwareVersion = firmwareVersion
    this.baseTemperature = baseTemperature
    this.basePh = basePh
    this.baseTds = baseTds
    this.baseWaterLevel = baseWaterLevel
    this.tempVariance = tempVariance
    this.phVariance = phVariance
    this.tdsVariance = tdsVariance
  }
}

/**
 * 蓝牙绑定结果
 */
export class MockBleBinding {
  boundDeviceId: string = ''
  boundDeviceMac: string = ''
  boundDeviceName: string = ''
  lastBleStatus: MockLastBleStatus | null = null

  constructor(deviceId: string, mac: string, name: string, status: MockLastBleStatus) {
    this.boundDeviceId = deviceId
    this.boundDeviceMac = mac
    this.boundDeviceName = name
    this.lastBleStatus = status
  }
}


/**
 * 格式化状态结果
 */
export class FormattedMockStatus {
  temperature: string = ''
  ph: string = ''
  tds: string = ''
  waterLevel: string = ''
  isConnected: boolean = false

  constructor(temp: string, ph: string, tds: string, water: string, connected: boolean) {
    this.temperature = temp
    this.ph = ph
    this.tds = tds
    this.waterLevel = water
    this.isConnected = connected
  }
}

/**
 * 匹配规则
 */
class AquariumMatchRule {
  keywords: string[] = []
  deviceIndex: number = 0

  constructor(keywords: string[], deviceIndex: number) {
    this.keywords = keywords
    this.deviceIndex = deviceIndex
  }
}

// 创建预设的模拟设备
function createMockDevice1(): MockDeviceConfig {
  return new MockDeviceConfig(
    'A1B2C3D4E5F60001',
    '00:11:22:33:44:55',
    'AquaSensor-001',
    BleProtocolParser.DEVICE_TYPE_ALL_IN_ONE,
    '2.1',
    260, 720, 180, 85,
    5, 10, 20
  )
}

function createMockDevice2(): MockDeviceConfig {
  return new MockDeviceConfig(
    'A1B2C3D4E5F60002',
    '00:11:22:33:44:66',
    'AquaSensor-002',
    BleProtocolParser.DEVICE_TYPE_SENSOR,
    '1.5',
    245, 680, 220, 72,
    8, 15, 30
  )
}

function createMockDevice3(): MockDeviceConfig {
  return new MockDeviceConfig(
    'A1B2C3D4E5F60003',
    '00:11:22:33:44:77',
    'AquaHeater-001',
    BleProtocolParser.DEVICE_TYPE_HEATER,
    '1.2',
    280, 750, 150, 90,
    3, 5, 15
  )
}

/**
 * 预设的模拟设备列表
 */
export const MOCK_DEVICES: MockDeviceConfig[] = [
  createMockDevice1(),
  createMockDevice2(),
  createMockDevice3()
]

// 匹配规则列表
const AQUARIUM_MATCH_RULES: AquariumMatchRule[] = [
  new AquariumMatchRule(['热带', '观赏', '孔雀', '神仙', '灯鱼', '斗鱼'], 0),
  new AquariumMatchRule(['草缸', '水草', '生态', '造景'], 1),
  new AquariumMatchRule(['龙鱼', '金龙', '红龙', '银龙', '罗汉', '鹦鹉', '大型'], 2),
  new AquariumMatchRule(['金鱼', '锦鲤', '冷水'], 1),
  new AquariumMatchRule(['海水', '珊瑚', '海缸'], 0)
]


/**
 * 模拟数据生成器
 */
export class BleMockDataGenerator {
  private static instance: BleMockDataGenerator | null = null
  private currentDevice: MockDeviceConfig | null = null
  private statusBits: number = 0x05

  private constructor() {}

  static getInstance(): BleMockDataGenerator {
    if (!BleMockDataGenerator.instance) {
      BleMockDataGenerator.instance = new BleMockDataGenerator()
    }
    return BleMockDataGenerator.instance
  }

  getMockScanResults(): ScanResult[] {
    const results: ScanResult[] = []
    for (let i = 0; i < MOCK_DEVICES.length; i++) {
      const device = MOCK_DEVICES[i]
      const result: ScanResult = {
        macAddress: device.macAddress,
        deviceName: device.deviceName,
        rssi: this.randomInt(-70, -40)
      }
      results.push(result)
    }
    return results
  }

  getDeviceByMac(macAddress: string): MockDeviceConfig | null {
    for (let i = 0; i < MOCK_DEVICES.length; i++) {
      if (MOCK_DEVICES[i].macAddress === macAddress) {
        return MOCK_DEVICES[i]
      }
    }
    return null
  }

  getDeviceByIndex(index: number): MockDeviceConfig {
    return MOCK_DEVICES[index % MOCK_DEVICES.length]
  }

  setCurrentDevice(macAddress: string): boolean {
    const device = this.getDeviceByMac(macAddress)
    if (device) {
      this.currentDevice = device
      return true
    }
    return false
  }

  clearCurrentDevice(): void {
    this.currentDevice = null
  }

  generateDeviceInfo(macAddress?: string): BleDeviceInfo | null {
    const device = macAddress ? this.getDeviceByMac(macAddress) : this.currentDevice
    if (!device) {
      return null
    }
    const info: BleDeviceInfo = {
      deviceId: device.deviceId,
      deviceType: device.deviceType,
      firmwareVersion: device.firmwareVersion,
      deviceName: device.deviceName
    }
    return info
  }

  generateStatus(macAddress?: string): BleStatus | null {
    const device = macAddress ? this.getDeviceByMac(macAddress) : this.currentDevice
    if (!device) {
      return null
    }
    const status: BleStatus = {
      temperature: this.randomVariance(device.baseTemperature, device.tempVariance),
      ph: this.randomVariance(device.basePh, device.phVariance),
      tds: this.randomVariance(device.baseTds, device.tdsVariance),
      waterLevel: Math.min(100, Math.max(0, this.randomVariance(device.baseWaterLevel, 3))),
      statusBits: this.statusBits,
      timestamp: Date.now()
    }
    return status
  }

  generateLastBleStatus(macAddress?: string): MockLastBleStatus | null {
    const status = this.generateStatus(macAddress)
    if (!status) {
      return null
    }
    const lastStatus: MockLastBleStatus = {
      temperature: status.temperature,
      ph: status.ph,
      tds: status.tds,
      waterLevel: status.waterLevel,
      timestamp: status.timestamp
    }
    return lastStatus
  }

  generateStatusFromDevice(device: MockDeviceConfig): MockLastBleStatus {
    const lastStatus: MockLastBleStatus = {
      temperature: this.randomVariance(device.baseTemperature, device.tempVariance),
      ph: this.randomVariance(device.basePh, device.phVariance),
      tds: this.randomVariance(device.baseTds, device.tdsVariance),
      waterLevel: Math.min(100, Math.max(0, this.randomVariance(device.baseWaterLevel, 3))),
      timestamp: Date.now()
    }
    return lastStatus
  }

  private randomInt(min: number, max: number): number {
    return Math.floor(Math.random() * (max - min + 1)) + min
  }

  private randomVariance(base: number, variance: number): number {
    const delta = this.randomInt(-variance, variance)
    return Math.max(0, base + delta)
  }
}

// 导出单例
export const bleMockData = BleMockDataGenerator.getInstance()


/**
 * 为鱼缸生成模拟蓝牙绑定数据
 */
export function generateMockAquariumBleBinding(deviceIndex: number = 0): MockBleBinding {
  const device = MOCK_DEVICES[deviceIndex % MOCK_DEVICES.length]
  const status = bleMockData.generateStatusFromDevice(device)
  return new MockBleBinding(device.deviceId, device.macAddress, device.deviceName, status)
}

/**
 * 生成格式化的状态显示数据
 */
export function generateFormattedMockStatus(deviceIndex: number = 0): FormattedMockStatus {
  const device = MOCK_DEVICES[deviceIndex % MOCK_DEVICES.length]
  const status = bleMockData.generateStatusFromDevice(device)
  return new FormattedMockStatus(
    BleProtocolParser.formatTemperature(status.temperature),
    BleProtocolParser.formatPH(status.ph),
    BleProtocolParser.formatTDS(status.tds),
    status.waterLevel + '%',
    true
  )
}

/**
 * 根据鱼缸名称和类型自动匹配模拟设备
 */
export function matchMockDevice(name: string, type: string): number {
  const searchText = (name + ' ' + type).toLowerCase()

  for (let i = 0; i < AQUARIUM_MATCH_RULES.length; i++) {
    const rule = AQUARIUM_MATCH_RULES[i]
    for (let j = 0; j < rule.keywords.length; j++) {
      if (searchText.includes(rule.keywords[j].toLowerCase())) {
        return rule.deviceIndex
      }
    }
  }
  return 0
}
