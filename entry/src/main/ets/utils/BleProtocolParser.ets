/**
 * BLE 协议解析器
 * 遵循养鱼 BLE 协议规范 V2.0
 */

// BLE 状态数据
export interface BleStatus {
  temperature: number      // 水温，单位 0.1℃ (如 250 = 25.0℃)
  ph: number               // pH值，单位 0.01 (如 720 = 7.20)
  tds: number              // TDS，单位 ppm
  waterLevel: number       // 水位，0-100%
  statusBits: number       // 状态位
  timestamp: number        // 时间戳
}

// BLE 设备信息
export interface BleDeviceInfo {
  deviceId: string         // 8字节设备ID (hex string)
  deviceType: number       // 设备类型
  firmwareVersion: string  // 固件版本 (如 "1.0")
  deviceName: string       // 设备名称
}

// 状态位解析结果
export interface StatusBits {
  lightOn: boolean         // 灯光开关
  heaterOn: boolean        // 加热开关
  filterOn: boolean        // 过滤开关
  feeding: boolean         // 喂食中
  waterLevelAlarm: boolean // 水位报警
  tempAlarm: boolean       // 温度报警
}

export class BleProtocolParser {
  // ============ 协议常量 ============
  static readonly SERVICE_UUID = '0000FFF0-0000-1000-8000-00805F9B34FB'
  static readonly CHAR_DEVICE_INFO = '0000FFF1-0000-1000-8000-00805F9B34FB'
  static readonly CHAR_STATUS = '0000FFF2-0000-1000-8000-00805F9B34FB'
  static readonly CHAR_CONTROL = '0000FFF3-0000-1000-8000-00805F9B34FB'
  static readonly CHAR_CONFIG = '0000FFF4-0000-1000-8000-00805F9B34FB'

  // 协议版本
  static readonly PROTOCOL_VERSION = 0x01

  // 命令类型
  static readonly CMD_HEARTBEAT = 0x00
  static readonly CMD_DEVICE_INFO = 0x01
  static readonly CMD_STATUS = 0x02
  static readonly CMD_LIGHT = 0x10
  static readonly CMD_TEMP = 0x11
  static readonly CMD_FEED = 0x12
  static readonly CMD_FILTER = 0x13
  static readonly CMD_CONFIG = 0x20

  // 设备类型
  static readonly DEVICE_TYPE_SENSOR = 0x01
  static readonly DEVICE_TYPE_HEATER = 0x02
  static readonly DEVICE_TYPE_LIGHT = 0x03
  static readonly DEVICE_TYPE_FEEDER = 0x04
  static readonly DEVICE_TYPE_FILTER = 0x05
  static readonly DEVICE_TYPE_ALL_IN_ONE = 0x10


  // ============ 解析方法 ============

  /**
   * 解析状态数据 (0xFFF2 Notify)
   * 数据格式: [版本][命令类型][长度][温度2B][pH2B][TDS2B][水位1B][状态位1B]
   */
  static parseStatus(data: ArrayBuffer): BleStatus | null {
    const view = new DataView(data)
    if (data.byteLength < 11) {
      return null
    }

    const version = view.getUint8(0)
    const cmdType = view.getUint8(1)
    const length = view.getUint8(2)

    // 验证命令类型
    if (cmdType !== BleProtocolParser.CMD_STATUS) {
      return null
    }

    // 验证数据长度
    if (length < 8 || data.byteLength < 3 + length) {
      return null
    }

    // 解析 Payload (从 Byte 3 开始)
    const temperature = view.getUint16(3, false) // Big-endian
    const ph = view.getUint16(5, false)
    const tds = view.getUint16(7, false)
    const waterLevel = view.getUint8(9)
    const statusBits = view.getUint8(10)

    return {
      temperature,
      ph,
      tds,
      waterLevel: Math.min(100, Math.max(0, waterLevel)),
      statusBits,
      timestamp: Date.now()
    }
  }

  /**
   * 解析设备信息 (0xFFF1 Read)
   * 数据格式: [版本][命令类型][长度][设备ID8B][类型1B][主版本1B][次版本1B][名称...]
   */
  static parseDeviceInfo(data: ArrayBuffer): BleDeviceInfo | null {
    const view = new DataView(data)
    if (data.byteLength < 14) {
      return null
    }

    const version = view.getUint8(0)
    const cmdType = view.getUint8(1)
    const length = view.getUint8(2)

    // 验证命令类型
    if (cmdType !== BleProtocolParser.CMD_DEVICE_INFO) {
      return null
    }

    // 解析设备ID (8字节转hex字符串)
    let deviceId = ''
    for (let i = 0; i < 8; i++) {
      const byte = view.getUint8(3 + i)
      deviceId += byte.toString(16).padStart(2, '0')
    }

    const deviceType = view.getUint8(11)
    const majorVersion = view.getUint8(12)
    const minorVersion = view.getUint8(13)
    const firmwareVersion = `${majorVersion}.${minorVersion}`

    // 解析设备名称 (可选) - 手动解码 UTF-8
    let deviceName = ''
    if (data.byteLength > 14) {
      const nameBytes = new Uint8Array(data, 14)
      deviceName = BleProtocolParser.decodeUtf8(nameBytes)
    }

    return {
      deviceId: deviceId.toUpperCase(),
      deviceType,
      firmwareVersion,
      deviceName
    }
  }

  /**
   * 手动解码 UTF-8 字节数组为字符串
   */
  private static decodeUtf8(bytes: Uint8Array): string {
    let result = ''
    for (let i = 0; i < bytes.length; i++) {
      const byte = bytes[i]
      if (byte === 0) break  // 遇到空字符停止
      if (byte < 128) {
        result += String.fromCharCode(byte)
      }
      // 简化处理：只处理 ASCII 字符
    }
    return result
  }

  /**
   * 提取状态位
   * Bit 0: 灯光开关, Bit 1: 加热开关, Bit 2: 过滤开关
   * Bit 3: 喂食中, Bit 4: 水位报警, Bit 5: 温度报警
   */
  static extractStatusBits(statusByte: number): StatusBits {
    return {
      lightOn: (statusByte & 0x01) !== 0,
      heaterOn: (statusByte & 0x02) !== 0,
      filterOn: (statusByte & 0x04) !== 0,
      feeding: (statusByte & 0x08) !== 0,
      waterLevelAlarm: (statusByte & 0x10) !== 0,
      tempAlarm: (statusByte & 0x20) !== 0
    }
  }


  // ============ 命令构建方法 ============

  /**
   * 构建灯光控制命令 (0x10)
   * @param on 开关
   * @param brightness 亮度 0-100
   * @param colorTemp 色温 0-255
   * @param mode 模式 0=常亮, 1=日出日落, 2=雷暴
   */
  static buildLightCommand(on: boolean, brightness: number, colorTemp: number, mode: number = 0): Uint8Array {
    const payload = new Uint8Array([
      on ? 1 : 0,
      Math.min(100, Math.max(0, brightness)),
      Math.min(255, Math.max(0, colorTemp)),
      Math.min(2, Math.max(0, mode))
    ])
    return BleProtocolParser.buildPacket(BleProtocolParser.CMD_LIGHT, payload)
  }

  /**
   * 构建温控命令 (0x11)
   * @param on 开关
   * @param targetTemp 目标温度，单位 0.1℃
   */
  static buildTempCommand(on: boolean, targetTemp: number): Uint8Array {
    const temp = Math.min(500, Math.max(0, targetTemp))
    const payload = new Uint8Array([
      on ? 1 : 0,
      (temp >> 8) & 0xFF,
      temp & 0xFF
    ])
    return BleProtocolParser.buildPacket(BleProtocolParser.CMD_TEMP, payload)
  }

  /**
   * 构建喂食命令 (0x12)
   * @param amount 投喂量 1-10
   */
  static buildFeedCommand(amount: number): Uint8Array {
    const payload = new Uint8Array([
      Math.min(10, Math.max(1, amount))
    ])
    return BleProtocolParser.buildPacket(BleProtocolParser.CMD_FEED, payload)
  }

  /**
   * 构建过滤器命令 (0x13)
   * @param on 开关
   * @param level 档位 1-3
   */
  static buildFilterCommand(on: boolean, level: number): Uint8Array {
    const payload = new Uint8Array([
      on ? 1 : 0,
      Math.min(3, Math.max(1, level))
    ])
    return BleProtocolParser.buildPacket(BleProtocolParser.CMD_FILTER, payload)
  }

  /**
   * 构建心跳命令 (0x00)
   */
  static buildHeartbeatCommand(): Uint8Array {
    return BleProtocolParser.buildPacket(BleProtocolParser.CMD_HEARTBEAT, new Uint8Array(0))
  }

  /**
   * 构建数据包
   * 格式: [版本][命令类型][长度][Payload][CRC8]
   */
  private static buildPacket(cmdType: number, payload: Uint8Array): Uint8Array {
    const length = payload.length
    const packet = new Uint8Array(3 + length + 1) // header + payload + crc

    packet[0] = BleProtocolParser.PROTOCOL_VERSION
    packet[1] = cmdType
    packet[2] = length

    // 复制 payload
    for (let i = 0; i < length; i++) {
      packet[3 + i] = payload[i]
    }

    // 计算 CRC8 (不含 CRC 字节本身)
    const crcData = packet.slice(0, 3 + length)
    packet[3 + length] = BleProtocolParser.crc8(crcData)

    return packet
  }

  /**
   * CRC8 校验计算
   * 多项式: 0x07
   */
  static crc8(data: Uint8Array): number {
    let crc = 0x00
    for (let i = 0; i < data.length; i++) {
      crc ^= data[i]
      for (let j = 0; j < 8; j++) {
        if ((crc & 0x80) !== 0) {
          crc = ((crc << 1) ^ 0x07) & 0xFF
        } else {
          crc = (crc << 1) & 0xFF
        }
      }
    }
    return crc & 0xFF
  }

  // ============ 辅助方法 ============

  /**
   * 检查设备名是否符合协议规范 (以 "Aqua" 开头)
   */
  static isValidDeviceName(name: string): boolean {
    return name.startsWith('Aqua')
  }

  /**
   * 获取设备类型名称
   */
  static getDeviceTypeName(deviceType: number): string {
    switch (deviceType) {
      case BleProtocolParser.DEVICE_TYPE_SENSOR:
        return '水质传感器'
      case BleProtocolParser.DEVICE_TYPE_HEATER:
        return '温控器'
      case BleProtocolParser.DEVICE_TYPE_LIGHT:
        return '灯光控制器'
      case BleProtocolParser.DEVICE_TYPE_FEEDER:
        return '自动喂食器'
      case BleProtocolParser.DEVICE_TYPE_FILTER:
        return '过滤器'
      case BleProtocolParser.DEVICE_TYPE_ALL_IN_ONE:
        return '一体机'
      default:
        return '未知设备'
    }
  }

  /**
   * 格式化温度显示 (0.1℃ -> "25.0℃")
   */
  static formatTemperature(temp: number): string {
    return (temp / 10).toFixed(1) + '℃'
  }

  /**
   * 格式化 pH 显示 (0.01 -> "7.20")
   */
  static formatPH(ph: number): string {
    return (ph / 100).toFixed(2)
  }

  /**
   * 格式化 TDS 显示
   */
  static formatTDS(tds: number): string {
    return tds + ' ppm'
  }
}
