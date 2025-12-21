# 养鱼 BLE 协议规范

## 版本信息

| 版本 | 日期 | 说明 |
|------|------|------|
| V1.0 | 2024-12 | 基础协议，单设备连接 |
| V2.0 | 2024-12 | 多设备管理，单活跃连接 |

---

## 一、设计目标

### ✅ 必须做到
- 不依赖官方 App / 不需要白名单
- 不做加密（V3 再加）
- 低功耗、低复杂度
- 纯本地化，不联网
- 多设备管理，单活跃连接

### ✅ 适用场景
- 水温监测
- 灯光控制
- 自动喂食
- 水质传感器

### ❌ 不适用
- 音视频传输
- 大数据同步
- 实时多设备并发控制

---

## 二、BLE 角色定义

| 角色 | 说明 | 设备 |
|------|------|------|
| Peripheral（外设） | 被连接方 | 鱼缸设备 |
| Central（中心） | 发起连接方 | 养鱼 App |

**核心原则**：外设只认"协议格式"，不认"你是谁"

---

## 三、BLE 服务结构

### Primary Service

```
Service UUID: 0000FFF0-0000-1000-8000-00805F9B34FB
```

### Characteristic 列表

| 名称 | UUID | 权限 | 用途 |
|------|------|------|------|
| Device Info | 0xFFF1 | Read | 设备基础信息 |
| Status Notify | 0xFFF2 | Notify | 实时状态推送 |
| Control Command | 0xFFF3 | Write | 控制设备 |
| Config Data | 0xFFF4 | Read/Write | 参数配置 |

---

## 四、数据包格式

所有 Characteristic 的 Value 统一格式：

```
┌─────────┬─────────┬─────────┬────────────┬─────────┐
│ Byte 0  │ Byte 1  │ Byte 2  │ Byte 3~N+2 │ Byte N+3│
├─────────┼─────────┼─────────┼────────────┼─────────┤
│ 版本号  │ 命令类型 │ 数据长度 │  Payload   │  CRC8   │
│  0x01   │  0xXX   │    N    │   N字节    │ (可选)  │
└─────────┴─────────┴─────────┴────────────┴─────────┘
```

### 字段说明

| 字段 | 长度 | 说明 |
|------|------|------|
| 版本号 | 1 byte | 协议版本，当前 0x01 |
| 命令类型 | 1 byte | 见命令定义 |
| 数据长度 | 1 byte | Payload 字节数 |
| Payload | N bytes | 实际数据 |
| CRC8 | 1 byte | 校验码（V1.0 可选） |

---

## 五、命令类型定义

### 0x00 — 心跳

**方向**：双向  
**Characteristic**：0xFFF2 / 0xFFF3

```
Payload: 无
示例: [01][00][00]
```

用于检测设备是否在线。

---

### 0x01 — 设备信息（Device Info）

**方向**：设备 → App  
**Characteristic**：0xFFF1（Read）

```
Payload:
  Byte 0-7  : 设备ID（8字节，唯一标识）
  Byte 8    : 设备类型
  Byte 9    : 固件版本（主版本）
  Byte 10   : 固件版本（次版本）
  Byte 11-N : 设备名称（UTF-8，可选）
```

**设备类型定义**：

| 值 | 类型 |
|----|------|
| 0x01 | 水质传感器 |
| 0x02 | 温控器 |
| 0x03 | 灯光控制器 |
| 0x04 | 自动喂食器 |
| 0x05 | 过滤器 |
| 0x10 | 一体机（多功能） |

---

### 0x02 — 状态上报（Status Notify）

**方向**：设备 → App  
**Characteristic**：0xFFF2（Notify）

```
Payload:
  Byte 0-1  : 水温（int16，单位 0.1℃，如 250 = 25.0℃）
  Byte 2-3  : pH值（int16，单位 0.01，如 720 = 7.20）
  Byte 4-5  : TDS（int16，单位 ppm）
  Byte 6    : 水位（0~100%）
  Byte 7    : 设备状态位（见下表）
```

**状态位定义**（Byte 7）：

| Bit | 说明 |
|-----|------|
| 0 | 灯光开关（1=开） |
| 1 | 加热开关（1=开） |
| 2 | 过滤开关（1=开） |
| 3 | 喂食中（1=是） |
| 4 | 水位报警（1=异常） |
| 5 | 温度报警（1=异常） |
| 6-7 | 保留 |

**示例**：
```
[01][02][08][00FA][02D0][012C][64][03]
版本1, 状态上报, 8字节, 水温25.0℃, pH7.20, TDS300, 水位100%, 灯+加热开
```

---

### 0x10 — 灯光控制

**方向**：App → 设备  
**Characteristic**：0xFFF3（Write）

```
Payload:
  Byte 0 : 开关（0=关, 1=开）
  Byte 1 : 亮度（0~100%）
  Byte 2 : 色温（0~255，0=冷白, 255=暖白）
  Byte 3 : 模式（0=常亮, 1=日出日落, 2=雷暴）
```

---

### 0x11 — 温控设置

**方向**：App → 设备  
**Characteristic**：0xFFF3（Write）

```
Payload:
  Byte 0   : 开关（0=关, 1=开）
  Byte 1-2 : 目标温度（int16，单位 0.1℃）
```

---

### 0x12 — 手动喂食

**方向**：App → 设备  
**Characteristic**：0xFFF3（Write）

```
Payload:
  Byte 0 : 投喂量（1~10 档）
```

---

### 0x13 — 过滤器控制

**方向**：App → 设备  
**Characteristic**：0xFFF3（Write）

```
Payload:
  Byte 0 : 开关（0=关, 1=开）
  Byte 1 : 档位（1~3）
```

---

### 0x20 — 配置读取/写入

**方向**：双向  
**Characteristic**：0xFFF4（Read/Write）

```
Payload:
  Byte 0 : 参数ID
  Byte 1~N : 参数值
```

**参数ID定义**：

| ID | 参数 | 值类型 |
|----|------|--------|
| 0x01 | 喂食时间1 | HH:MM (2字节) |
| 0x02 | 喂食时间2 | HH:MM (2字节) |
| 0x03 | 灯光开启时间 | HH:MM (2字节) |
| 0x04 | 灯光关闭时间 | HH:MM (2字节) |
| 0x10 | 温度上限报警 | int16 (0.1℃) |
| 0x11 | 温度下限报警 | int16 (0.1℃) |
| 0x12 | 水位下限报警 | 0~100 |

---

## 六、多设备管理策略（V2.0）

### 核心原则

```
多设备 ≠ 多连接
多设备 = 多设备管理 + 单活跃连接
```

### 设备数据模型

```typescript
interface BleDevice {
  deviceId: string          // 设备唯一标识（从 0xFFF1 读取）
  macAddress: string        // BLE MAC 地址
  deviceName: string        // 设备名称
  deviceType: number        // 设备类型
  
  // 连接状态
  connectionState: 'disconnected' | 'connecting' | 'connected'
  
  // 缓存的最近状态（离线也能看）
  lastStatus?: {
    temperature: number
    ph: number
    tds: number
    waterLevel: number
    statusBits: number
    timestamp: number
  }
  
  // 绑定信息
  bindTime: number          // 首次绑定时间
  lastConnectTime: number   // 最近连接时间
  aquariumId?: string       // 关联的鱼缸ID
}
```

### 连接策略

#### 1. 扫描阶段

```
扫描 BLE 广播
    ↓
解析设备名 / manufacturer data
    ↓
识别是否已绑定设备
    ↓
设备列表分类展示：
  ① 已添加设备（在线）
  ② 已添加设备（离线）
  ③ 附近新设备
```

#### 2. 连接切换

```
用户点击设备
    ↓
检查当前是否有活跃连接
    ↓
[有] → 断开当前设备 → 连接新设备
[无] → 直接连接新设备
```

#### 3. 生命周期管理

| 场景 | 行为 |
|------|------|
| 进入后台 | 立即断开 BLE |
| 切换到其他设备 | 主动断开当前设备 |
| 锁屏 | 断开连接 |
| App 前台 | 按需重连（用户主动） |

**原则**：不要偷偷重连，用户不点设备，App 不擅自连接

---

## 七、通信时序

### 标准连接流程

```
App 扫描设备
    ↓
发现目标设备（通过广播名或 Service UUID）
    ↓
建立 BLE 连接
    ↓
发现 Service 0xFFF0
    ↓
读取 Device Info（0xFFF1）获取设备ID
    ↓
订阅 Status Notify（0xFFF2）
    ↓
设备周期性 Notify 状态数据
    ↓
App 按需 Write 控制指令（0xFFF3）
    ↓
设备执行并 Notify 新状态
```

### 断开流程

```
App 主动断开 / 切换设备 / 进入后台
    ↓
取消订阅 0xFFF2
    ↓
断开 GATT 连接
    ↓
释放资源
```

---

## 八、设备端实现建议

### MCU 推荐

| 芯片 | 特点 | 适用场景 |
|------|------|---------|
| ESP32 | 性价比高，WiFi+BLE | 一体机 |
| nRF52832 | 低功耗，稳定 | 传感器 |
| nRF52840 | 功能强，USB | 高端设备 |

### BLE 参数建议

| 参数 | 建议值 | 说明 |
|------|--------|------|
| Notify 间隔 | 1000ms | 状态上报频率 |
| MTU | 23 (默认) | 兼容性最好 |
| 连接数 | 1 | 单连接 |
| 广播间隔 | 100~500ms | 省电与发现速度平衡 |
| 广播名称 | `AquaXXXX` | XXXX 为设备ID后4位 |

### 广播数据建议

```
Flags: 0x06 (LE General Discoverable)
Complete Local Name: "AquaXXXX"
Complete List of 16-bit Service UUIDs: 0xFFF0
Manufacturer Specific Data:
  Company ID: 0xFFFF (自定义)
  Data: [设备类型][设备ID后4字节]
```

---

## 九、错误处理

### 错误码定义

| 码 | 说明 |
|----|------|
| 0x00 | 成功 |
| 0x01 | 命令不支持 |
| 0x02 | 参数错误 |
| 0x03 | 设备忙 |
| 0x04 | 执行失败 |

### App 端处理

| 场景 | 处理 |
|------|------|
| 连接超时 | 提示用户，3次重试后放弃 |
| 连接断开 | 更新状态，不自动重连 |
| 写入失败 | 提示用户，可重试 |
| 数据解析失败 | 忽略该包，等待下一包 |

---

## 十、版本演进规划

| 版本 | 特性 |
|------|------|
| V1.0 | 基础协议，单设备 |
| V2.0 | 多设备管理 ✅ 当前 |
| V3.0 | 加密通信（AES） |
| V4.0 | OTA 固件升级 |

---

## 十一、App 功能与 BLE 数据映射

本章节定义 App 各功能模块需要从 BLE 设备获取的数据，确保协议设计满足业务需求。

### 1. 混养检测（CompatibilityCheckPage）

**功能**：检测多种鱼类混养的兼容性，判断当前水质是否适合所选鱼种。

**需要的 BLE 数据**：

| 数据 | 来源 | 字段 | 用途 |
|------|------|------|------|
| 水温 | 0xFFF2 | Byte 0-1 | 与鱼种 `temperatureRange` 对比 |
| pH 值 | 0xFFF2 | Byte 2-3 | 与鱼种 `phRange` 对比 |
| TDS | 0xFFF2 | Byte 4-5 | 水质硬度参考 |
| 水位 | 0xFFF2 | Byte 6 | 实际水量估算 |

**业务逻辑**：

```typescript
// 从 BLE 获取实时水质
const currentTemp = bleStatus.temperature / 10  // 25.0℃
const currentPH = bleStatus.ph / 100            // 7.20

// 鱼种需求（从 FishModel 获取）
const fishTempRange = parseRange("22-28°C")     // {min: 22, max: 28}
const fishPHRange = parseRange("6.0-7.5")       // {min: 6.0, max: 7.5}

// 判断当前水质是否适合
const tempOK = currentTemp >= fishTempRange.min && currentTemp <= fishTempRange.max
const phOK = currentPH >= fishPHRange.min && currentPH <= fishPHRange.max

// 结果
if (tempOK && phOK) {
  // ✅ 当前水质适合该鱼种
} else {
  // ⚠️ 水质不匹配，显示具体问题
}
```

---

### 2. 鱼缸详情页（AquariumReportPage）

**功能**：展示鱼缸实时状态和历史数据。

**需要的 BLE 数据**：

| 数据 | 来源 | 用途 |
|------|------|------|
| 水温 | 0xFFF2 Byte 0-1 | 实时温度显示 |
| pH 值 | 0xFFF2 Byte 2-3 | 实时 pH 显示 |
| TDS | 0xFFF2 Byte 4-5 | 实时 TDS 显示 |
| 水位 | 0xFFF2 Byte 6 | 水位百分比显示 |
| 设备状态 | 0xFFF2 Byte 7 | 灯光/加热/过滤状态 |
| 温度报警 | 0xFFF2 Byte 7 Bit 5 | 异常提醒 |
| 水位报警 | 0xFFF2 Byte 7 Bit 4 | 异常提醒 |

---

### 3. 设备控制（工具详情页）

**功能**：控制灯光、温控、喂食、过滤器。

**需要的 BLE 命令**：

| 功能 | 命令 | Characteristic |
|------|------|----------------|
| 灯光控制 | 0x10 | 0xFFF3 Write |
| 温控设置 | 0x11 | 0xFFF3 Write |
| 手动喂食 | 0x12 | 0xFFF3 Write |
| 过滤器控制 | 0x13 | 0xFFF3 Write |

---

### 4. 定时任务配置

**功能**：设置喂食时间、灯光开关时间、报警阈值。

**需要的 BLE 命令**：

| 功能 | 参数ID | Characteristic |
|------|--------|----------------|
| 喂食时间1 | 0x01 | 0xFFF4 Read/Write |
| 喂食时间2 | 0x02 | 0xFFF4 Read/Write |
| 灯光开启时间 | 0x03 | 0xFFF4 Read/Write |
| 灯光关闭时间 | 0x04 | 0xFFF4 Read/Write |
| 温度上限报警 | 0x10 | 0xFFF4 Read/Write |
| 温度下限报警 | 0x11 | 0xFFF4 Read/Write |
| 水位下限报警 | 0x12 | 0xFFF4 Read/Write |

---

### 5. 设备管理

**功能**：设备列表、绑定、切换。

**需要的 BLE 数据**：

| 数据 | 来源 | 用途 |
|------|------|------|
| 设备ID | 0xFFF1 Byte 0-7 | 唯一标识 |
| 设备类型 | 0xFFF1 Byte 8 | 区分传感器/灯/喂食器 |
| 固件版本 | 0xFFF1 Byte 9-10 | 版本显示 |
| 设备名称 | 0xFFF1 Byte 11-N | 列表显示 |
| 广播名称 | 广播数据 | 扫描发现 |

---

### 数据流向总览

```
┌─────────────────────────────────────────────────────────────┐
│                        养鱼 App                             │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  ┌─────────────┐    ┌─────────────┐    ┌─────────────┐     │
│  │  混养检测   │    │  鱼缸详情   │    │  设备控制   │     │
│  │             │    │             │    │             │     │
│  │ 温度/pH/TDS │    │ 实时状态    │    │ 灯/温/喂食  │     │
│  └──────┬──────┘    └──────┬──────┘    └──────┬──────┘     │
│         │                  │                  │             │
│         └──────────────────┼──────────────────┘             │
│                            │                                │
│                    ┌───────▼───────┐                        │
│                    │  BLE 管理器   │                        │
│                    │               │                        │
│                    │ - 扫描设备    │                        │
│                    │ - 连接管理    │                        │
│                    │ - 数据解析    │                        │
│                    │ - 命令发送    │                        │
│                    └───────┬───────┘                        │
│                            │                                │
└────────────────────────────┼────────────────────────────────┘
                             │ BLE
                    ┌────────▼────────┐
                    │   鱼缸设备      │
                    │                 │
                    │ Service: 0xFFF0 │
                    │ - 0xFFF1 Info   │
                    │ - 0xFFF2 Status │
                    │ - 0xFFF3 Ctrl   │
                    │ - 0xFFF4 Config │
                    └─────────────────┘
```

---

## 附录 A：CRC8 计算（可选）

```typescript
function crc8(data: Uint8Array): number {
  let crc = 0x00
  for (let i = 0; i < data.length; i++) {
    crc ^= data[i]
    for (let j = 0; j < 8; j++) {
      if (crc & 0x80) {
        crc = (crc << 1) ^ 0x07
      } else {
        crc <<= 1
      }
    }
  }
  return crc & 0xFF
}
```
