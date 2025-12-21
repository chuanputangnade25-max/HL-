# 鱼缸蓝牙连接功能设计文档

## Overview

本设计文档描述鱼缸蓝牙连接功能的技术架构和实现方案。该功能允许用户将 BLE 水质检测设备绑定到鱼缸，实时获取水温、pH、TDS 等数据，并在首页和详情页展示连接状态。

核心设计原则：
- **单活跃连接**：同一时间只连接一个 BLE 设备，确保稳定性和低功耗
- **数据本地化**：所有数据存储在本地，不涉及网络通信
- **协议标准化**：遵循养鱼 BLE 协议规范 V2.0

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        UI Layer                             │
├─────────────────────────────────────────────────────────────┤
│  HomePage          AquariumEditPage    AquariumReportPage   │
│  (鱼缸卡片)         (设备绑定)          (实时数据)           │
│     │                    │                    │             │
│     └────────────────────┼────────────────────┘             │
│                          │                                  │
├──────────────────────────┼──────────────────────────────────┤
│                    Service Layer                            │
├──────────────────────────┼──────────────────────────────────┤
│                          │                                  │
│              ┌───────────▼───────────┐                      │
│              │     BleManager        │                      │
│              │                       │                      │
│              │ - scan()              │                      │
│              │ - connect(deviceId)   │                      │
│              │ - disconnect()        │                      │
│              │ - sendCommand()       │                      │
│              │ - onStatusUpdate      │                      │
│              └───────────┬───────────┘                      │
│                          │                                  │
│              ┌───────────▼───────────┐                      │
│              │   BleProtocolParser   │                      │
│              │                       │                      │
│              │ - parseStatus()       │                      │
│              │ - buildCommand()      │                      │
│              │ - parseDeviceInfo()   │                      │
│              └───────────────────────┘                      │
│                                                             │
├─────────────────────────────────────────────────────────────┤
│                    Data Layer                               │
├─────────────────────────────────────────────────────────────┤
│  AquariumModel (扩展)     BleDeviceModel (新增)             │
│  - boundDeviceId          - deviceId                        │
│  - lastBleStatus          - macAddress                      │
│                           - deviceType                      │
│                           - connectionState                 │
└─────────────────────────────────────────────────────────────┘
```

## Components and Interfaces

### 1. BleManager（蓝牙管理器）

核心单例类，管理所有 BLE 操作。

```typescript
// entry/src/main/ets/services/BleManager.ets

export interface BleStatus {
  temperature: number      // 水温，单位 0.1℃
  ph: number               // pH值，单位 0.01
  tds: number              // TDS，单位 ppm
  waterLevel: number       // 水位，0-100%
  statusBits: number       // 状态位
  timestamp: number        // 时间戳
}

export interface BleDeviceInfo {
  deviceId: string         // 8字节设备ID
  deviceType: number       // 设备类型
  firmwareVersion: string  // 固件版本
  deviceName: string       // 设备名称
}

export type ConnectionState = 'disconnected' | 'connecting' | 'connected'

export interface ScanResult {
  macAddress: string
  deviceName: string
  rssi: number
}

export class BleManager {
  private static instance: BleManager
  
  // 状态
  private _connectionState: ConnectionState = 'disconnected'
  private _connectedDeviceId: string | null = null
  private _currentStatus: BleStatus | null = null
  
  // 回调
  private statusListeners: ((status: BleStatus) => void)[] = []
  private stateListeners: ((state: ConnectionState) => void)[] = []
  
  // 单例获取
  static getInstance(): BleManager
  
  // 扫描
  startScan(onDeviceFound: (device: ScanResult) => void): void
  stopScan(): void
  
  // 连接管理
  connect(macAddress: string): Promise<BleDeviceInfo>
  disconnect(): void
  
  // 数据操作
  readDeviceInfo(): Promise<BleDeviceInfo>
  sendCommand(command: Uint8Array): Promise<void>
  
  // 状态订阅
  addStatusListener(listener: (status: BleStatus) => void): void
  removeStatusListener(listener: (status: BleStatus) => void): void
  addStateListener(listener: (state: ConnectionState) => void): void
  removeStateListener(listener: (state: ConnectionState) => void): void
  
  // Getters
  get connectionState(): ConnectionState
  get connectedDeviceId(): string | null
  get currentStatus(): BleStatus | null
}
```

### 2. BleProtocolParser（协议解析器）

纯函数工具类，负责数据编解码。

```typescript
// entry/src/main/ets/utils/BleProtocolParser.ets

export class BleProtocolParser {
  // 协议常量
  static readonly SERVICE_UUID = '0000FFF0-0000-1000-8000-00805F9B34FB'
  static readonly CHAR_DEVICE_INFO = '0000FFF1-0000-1000-8000-00805F9B34FB'
  static readonly CHAR_STATUS = '0000FFF2-0000-1000-8000-00805F9B34FB'
  static readonly CHAR_CONTROL = '0000FFF3-0000-1000-8000-00805F9B34FB'
  static readonly CHAR_CONFIG = '0000FFF4-0000-1000-8000-00805F9B34FB'
  
  // 命令类型
  static readonly CMD_HEARTBEAT = 0x00
  static readonly CMD_DEVICE_INFO = 0x01
  static readonly CMD_STATUS = 0x02
  static readonly CMD_LIGHT = 0x10
  static readonly CMD_TEMP = 0x11
  static readonly CMD_FEED = 0x12
  static readonly CMD_FILTER = 0x13
  
  // 解析状态数据
  static parseStatus(data: ArrayBuffer): BleStatus
  
  // 解析设备信息
  static parseDeviceInfo(data: ArrayBuffer): BleDeviceInfo
  
  // 构建灯光控制命令
  static buildLightCommand(on: boolean, brightness: number, colorTemp: number): Uint8Array
  
  // 构建温控命令
  static buildTempCommand(on: boolean, targetTemp: number): Uint8Array
  
  // 构建喂食命令
  static buildFeedCommand(amount: number): Uint8Array
  
  // 构建过滤器命令
  static buildFilterCommand(on: boolean, level: number): Uint8Array
  
  // 提取状态位
  static extractStatusBits(statusByte: number): {
    lightOn: boolean
    heaterOn: boolean
    filterOn: boolean
    feeding: boolean
    waterLevelAlarm: boolean
    tempAlarm: boolean
  }
  
  // CRC8 校验
  static crc8(data: Uint8Array): number
}
```

### 3. AquariumModel 扩展

扩展现有鱼缸模型，添加蓝牙相关字段。

```typescript
// 扩展 Aquarium 接口
interface Aquarium {
  // ... 现有字段
  
  // 蓝牙相关（新增）
  boundDeviceId?: string           // 绑定的设备ID
  boundDeviceMac?: string          // 绑定的设备MAC地址
  lastBleStatus?: {                // 最后一次BLE状态（离线时显示）
    temperature: number
    ph: number
    tds: number
    waterLevel: number
    timestamp: number
  }
}
```

### 4. UI 组件

#### 4.1 蓝牙图标组件

```typescript
// entry/src/main/ets/components/BluetoothIcon.ets

@Component
export struct BluetoothIcon {
  @Prop isConnected: boolean = false
  @Prop hasBoundDevice: boolean = false
  
  build() {
    if (this.hasBoundDevice) {
      Image($r('app.media.ic_bluetooth'))
        .width(20)
        .height(20)
        .fillColor(this.isConnected ? '#36e27b' : '#6b7280')
    }
  }
}
```

#### 4.2 设备扫描弹窗

```typescript
// entry/src/main/ets/components/BleDeviceScanDialog.ets

@CustomDialog
export struct BleDeviceScanDialog {
  controller: CustomDialogController
  onDeviceSelected: (device: ScanResult) => void
  
  @State devices: ScanResult[] = []
  @State isScanning: boolean = false
  
  // 扫描逻辑
  // 设备列表展示
  // 选择确认
}
```

## Data Models

### BleDevice 数据模型

```typescript
// entry/src/main/ets/model/BleDeviceModel.ets

export interface BleDevice {
  deviceId: string              // 设备唯一ID（从0xFFF1读取）
  macAddress: string            // BLE MAC地址
  deviceName: string            // 设备名称
  deviceType: number            // 设备类型
  firmwareVersion: string       // 固件版本
  
  // 绑定信息
  boundAquariumId?: number      // 绑定的鱼缸ID
  bindTime?: number             // 绑定时间
  
  // 连接状态（运行时）
  connectionState: ConnectionState
  lastConnectTime?: number
}

// 设备类型枚举
export enum DeviceType {
  SENSOR = 0x01,        // 水质传感器
  HEATER = 0x02,        // 温控器
  LIGHT = 0x03,         // 灯光控制器
  FEEDER = 0x04,        // 自动喂食器
  FILTER = 0x05,        // 过滤器
  ALL_IN_ONE = 0x10     // 一体机
}
```

### 本地存储结构

```typescript
// 使用 preferences 存储设备绑定关系
// key: 'ble_device_bindings'
// value: { [aquariumId: number]: string } // aquariumId -> deviceMac
```

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property 1: Device name filter correctness

*For any* device name string, if it starts with "Aqua" prefix, the filter function should return true; otherwise it should return false.

**Validates: Requirements 1.2**

---

### Property 2: Device binding round-trip

*For any* valid device ID and aquarium ID, saving the binding and then loading it should return the same device ID.

**Validates: Requirements 1.4**

---

### Property 3: Bluetooth icon visibility logic

*For any* aquarium state, the Bluetooth icon should be visible if and only if the aquarium has a bound device ID.

**Validates: Requirements 2.1, 2.2, 2.3**

---

### Property 4: Status data parsing round-trip

*For any* valid BLE status values (temperature 0-500, pH 0-1400, TDS 0-9999, waterLevel 0-100), encoding to bytes and then parsing should produce equivalent values.

**Validates: Requirements 3.2**

---

### Property 5: Alarm bits extraction correctness

*For any* status byte value (0-255), extracting alarm bits should correctly identify water level alarm (bit 4) and temperature alarm (bit 5).

**Validates: Requirements 3.4**

---

### Property 6: Single connection invariant

*For any* sequence of connect operations, the BleManager should maintain at most one connected device at any time.

**Validates: Requirements 4.1**

---

### Property 7: Last known values preservation

*For any* disconnection event, the last received BLE status values should be preserved and accessible.

**Validates: Requirements 5.5**

---

### Property 8: Command encoding correctness

*For any* valid control parameters (light brightness 0-100, temperature 0-500, feed amount 1-10), the encoded command should follow the protocol format: [version][cmdType][length][payload].

**Validates: Requirements 6.1, 6.2, 6.3**

---

## Error Handling

### 连接错误

| 错误场景 | 处理方式 |
|---------|---------|
| 蓝牙未开启 | 提示用户开启蓝牙，提供跳转设置按钮 |
| 扫描超时 | 12秒后自动停止，提示"未发现设备" |
| 连接失败 | 重试3次，失败后提示用户 |
| 连接断开 | 更新状态，显示离线图标，保留最后数据 |

### 数据错误

| 错误场景 | 处理方式 |
|---------|---------|
| 数据解析失败 | 忽略该包，等待下一包 |
| CRC校验失败 | 忽略该包，记录日志 |
| 数据超范围 | 使用边界值，记录警告 |

## Testing Strategy

### 单元测试

使用 Jest 或 HarmonyOS 内置测试框架：

- `BleProtocolParser.parseStatus()` - 测试各种输入的解析结果
- `BleProtocolParser.buildCommand()` - 测试命令构建正确性
- `BleProtocolParser.extractStatusBits()` - 测试位操作正确性
- 设备绑定存储的读写一致性

### 属性测试

使用 fast-check 进行属性测试：

- 状态数据编解码往返测试
- 命令构建格式验证
- 设备过滤逻辑测试
- 状态位提取测试

**Property-based testing requirements:**
- 使用 fast-check 库进行属性测试
- 每个属性测试运行至少 100 次迭代
- 测试注释格式：`**Feature: aquarium-bluetooth, Property {number}: {property_text}**`

### 集成测试

- 使用 nRF Connect 模拟 BLE 设备进行端到端测试
- 测试扫描、连接、数据接收完整流程

---

*Document created: 2025-12-21*
*Status: Draft*
