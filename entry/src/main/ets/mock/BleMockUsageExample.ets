/**
 * 蓝牙模拟数据使用示例
 * 展示如何在开发和测试中使用模拟数据
 */

import { bleMockData, MOCK_DEVICES, generateMockAquariumBleBinding, generateFormattedMockStatus, FormattedMockStatus } from './BleMockData'
import { AquariumData, aquariumStore } from '../model/AquariumModel'
import { BleProtocolParser } from '../utils/BleProtocolParser'

/**
 * 示例1：为现有鱼缸绑定模拟蓝牙设备
 */
export function bindMockDeviceToAquarium(aquariumId: number, deviceIndex: number = 0): boolean {
  const aquarium = aquariumStore.getAquariumById(aquariumId)
  if (!aquarium) {
    console.error('鱼缸不存在:', aquariumId)
    return false
  }

  const binding = generateMockAquariumBleBinding(deviceIndex)

  aquarium.boundDeviceId = binding.boundDeviceId
  aquarium.boundDeviceMac = binding.boundDeviceMac
  aquarium.boundDeviceName = binding.boundDeviceName
  aquarium.lastBleStatus = binding.lastBleStatus

  aquariumStore.updateAquarium(aquariumId, aquarium)

  console.info(`已为鱼缸 ${aquarium.name} 绑定模拟设备: ${binding.boundDeviceName}`)
  return true
}

/**
 * 示例2：创建带模拟蓝牙设备的新鱼缸
 */
export function createAquariumWithMockDevice(
  name: string,
  volume: string,
  type: string,
  deviceIndex: number = 0
): AquariumData {
  const aquarium = new AquariumData(0, name, volume, 0, '26.0℃', '正常', '#36e27b', type)

  const binding = generateMockAquariumBleBinding(deviceIndex)
  aquarium.boundDeviceId = binding.boundDeviceId
  aquarium.boundDeviceMac = binding.boundDeviceMac
  aquarium.boundDeviceName = binding.boundDeviceName
  aquarium.lastBleStatus = binding.lastBleStatus

  if (binding.lastBleStatus) {
    aquarium.temperature = BleProtocolParser.formatTemperature(binding.lastBleStatus.temperature)
  }

  aquariumStore.addAquarium(aquarium)

  console.info(`创建鱼缸成功: ${name}, 绑定设备: ${binding.boundDeviceName}`)
  return aquarium
}

/**
 * 示例3：模拟扫描设备列表
 */
export function simulateBleDeviceScan(): void {
  console.info('开始模拟扫描...')

  const devices = bleMockData.getMockScanResults()
  for (let i = 0; i < devices.length; i++) {
    const device = devices[i]
    console.info(`发现设备 ${i + 1}:`)
    console.info(`  名称: ${device.deviceName}`)
    console.info(`  MAC: ${device.macAddress}`)
    console.info(`  信号: ${device.rssi} dBm`)
  }

  console.info(`扫描完成，共发现 ${devices.length} 个设备`)
}

/**
 * 示例4：模拟连接设备并获取状态
 */
export function simulateDeviceConnection(macAddress: string): void {
  if (!bleMockData.setCurrentDevice(macAddress)) {
    console.error('设备不存在:', macAddress)
    return
  }

  const deviceInfo = bleMockData.generateDeviceInfo()
  if (deviceInfo) {
    console.info('设备信息:')
    console.info(`  ID: ${deviceInfo.deviceId}`)
    console.info(`  名称: ${deviceInfo.deviceName}`)
    console.info(`  类型: ${BleProtocolParser.getDeviceTypeName(deviceInfo.deviceType)}`)
    console.info(`  固件: v${deviceInfo.firmwareVersion}`)
  }

  const status = bleMockData.generateStatus()
  if (status) {
    console.info('状态数据:')
    console.info(`  温度: ${BleProtocolParser.formatTemperature(status.temperature)}`)
    console.info(`  pH: ${BleProtocolParser.formatPH(status.ph)}`)
    console.info(`  TDS: ${BleProtocolParser.formatTDS(status.tds)}`)
    console.info(`  水位: ${status.waterLevel}%`)

    const bits = BleProtocolParser.extractStatusBits(status.statusBits)
    console.info('设备状态:')
    console.info(`  灯光: ${bits.lightOn ? '开' : '关'}`)
    console.info(`  加热: ${bits.heaterOn ? '开' : '关'}`)
    console.info(`  过滤: ${bits.filterOn ? '开' : '关'}`)
    console.info(`  水位报警: ${bits.waterLevelAlarm ? '是' : '否'}`)
    console.info(`  温度报警: ${bits.tempAlarm ? '是' : '否'}`)
  }
}

/**
 * 示例5：获取格式化的显示数据（用于 UI）
 */
export function getDisplayData(deviceIndex: number = 0): FormattedMockStatus {
  return generateFormattedMockStatus(deviceIndex)
}

/**
 * 快速初始化：为所有鱼缸绑定模拟设备
 */
export function bindMockDevicesToAllAquariums(): void {
  const aquariums = aquariumStore.getAquariums()

  for (let i = 0; i < aquariums.length; i++) {
    const aquarium = aquariums[i]
    if (!aquarium.hasBoundDevice()) {
      bindMockDeviceToAquarium(aquarium.id, i)
    }
  }

  console.info(`已为 ${aquariums.length} 个鱼缸绑定模拟设备`)
}

/**
 * 获取所有模拟设备的状态摘要（用于调试）
 */
export function getMockDevicesSummary(): string[] {
  const summaries: string[] = []
  for (let i = 0; i < MOCK_DEVICES.length; i++) {
    const device = MOCK_DEVICES[i]
    const status = bleMockData.generateStatusFromDevice(device)
    const summary = `[${i}] ${device.deviceName} (${BleProtocolParser.getDeviceTypeName(device.deviceType)}): ` +
      `温度=${BleProtocolParser.formatTemperature(status.temperature)}, ` +
      `pH=${BleProtocolParser.formatPH(status.ph)}, ` +
      `TDS=${BleProtocolParser.formatTDS(status.tds)}`
    summaries.push(summary)
  }
  return summaries
}
