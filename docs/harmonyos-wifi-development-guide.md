# HarmonyOS WiFi 开发指南

> 本文档整理了 HarmonyOS 中 WLAN 通信的核心功能，包括 WiFi 管理、网络连接、Socket 通信等完整开发流程。

## 目录

1. [核心模块与导入](#1-核心模块与导入)
2. [权限配置](#2-权限配置)
3. [WiFi 基础操作](#3-wifi-基础操作)
4. [连接 WiFi 网络](#4-连接-wifi-网络)
5. [扫描 WiFi 网络](#5-扫描-wifi-网络)
6. [HTTP 网络请求](#6-http-网络请求)
7. [TCP Socket 通信](#7-tcp-socket-通信)
8. [UDP Socket 通信](#8-udp-socket-通信)
9. [WebSocket 通信](#9-websocket-通信)
10. [设备发现与连接](#10-设备发现与连接)
11. [错误码说明](#11-错误码说明)
12. [完整示例：WiFi 设备管理器](#12-完整示例wifi-设备管理器)

---

## 1. 核心模块与导入

```typescript
// WiFi 管理模块
import { wifiManager } from '@kit.ConnectivityKit'

// 网络请求模块
import { http } from '@kit.NetworkKit'

// Socket 通信模块
import { socket } from '@kit.NetworkKit'

// WebSocket 模块
import { webSocket } from '@kit.NetworkKit'

// 错误处理
import { BusinessError } from '@kit.BasicServicesKit'
```

---

## 2. 权限配置

在 `module.json5` 中添加所需权限：

```json5
{
  "requestPermissions": [
    {
      "name": "ohos.permission.INTERNET",
      "reason": "$string:internet_permission_reason",
      "usedScene": {
        "abilities": ["EntryAbility"],
        "when": "always"
      }
    },
    {
      "name": "ohos.permission.GET_WIFI_INFO",
      "reason": "$string:wifi_info_permission_reason",
      "usedScene": {
        "abilities": ["EntryAbility"],
        "when": "inuse"
      }
    },
    {
      "name": "ohos.permission.SET_WIFI_INFO",
      "reason": "$string:wifi_config_permission_reason",
      "usedScene": {
        "abilities": ["EntryAbility"],
        "when": "inuse"
      }
    },
    {
      "name": "ohos.permission.GET_WIFI_LOCAL_MAC",
      "reason": "$string:wifi_mac_permission_reason",
      "usedScene": {
        "abilities": ["EntryAbility"],
        "when": "inuse"
      }
    }
  ]
}
```

### 权限说明

| 权限名称 | 用途 | 权限级别 |
|----------|------|----------|
| `ohos.permission.INTERNET` | 网络访问 | normal |
| `ohos.permission.GET_WIFI_INFO` | 获取 WiFi 信息 | normal |
| `ohos.permission.SET_WIFI_INFO` | 配置 WiFi | system_basic |
| `ohos.permission.GET_WIFI_LOCAL_MAC` | 获取本机 MAC 地址 | system_basic |
| `ohos.permission.MANAGE_WIFI_CONNECTION` | 管理 WiFi 连接 | system_basic |
| `ohos.permission.MANAGE_WIFI_HOTSPOT` | 管理热点 | system_basic |

> **注意**：`system_basic` 级别权限需要系统应用或企业应用才能申请。

---

## 3. WiFi 基础操作

### 3.1 检查 WiFi 状态

```typescript
import { wifiManager } from '@kit.ConnectivityKit'

function checkWifiStatus(): boolean {
  try {
    const isActive = wifiManager.isWifiActive()
    console.info('WiFi 状态:', isActive ? '已开启' : '已关闭')
    return isActive
  } catch (error) {
    console.error('获取 WiFi 状态失败:', JSON.stringify(error))
    return false
  }
}
```

### 3.2 启用/禁用 WiFi（需系统权限）

```typescript
// 启用 WiFi（需要 ohos.permission.SET_WIFI_INFO）
function enableWifi(): boolean {
  try {
    wifiManager.enableWifi()
    console.info('WiFi 已启用')
    return true
  } catch (error) {
    console.error('启用 WiFi 失败:', JSON.stringify(error))
    return false
  }
}

// 禁用 WiFi
function disableWifi(): boolean {
  try {
    wifiManager.disableWifi()
    console.info('WiFi 已禁用')
    return true
  } catch (error) {
    console.error('禁用 WiFi 失败:', JSON.stringify(error))
    return false
  }
}
```

### 3.3 获取当前连接信息

```typescript
async function getConnectedWifiInfo(): Promise<wifiManager.WifiLinkedInfo | null> {
  try {
    const linkedInfo = await wifiManager.getLinkedInfo()
    console.info('当前连接:', linkedInfo.ssid)
    console.info('信号强度:', linkedInfo.rssi, 'dBm')
    console.info('IP 地址:', linkedInfo.ipAddress)
    return linkedInfo
  } catch (error) {
    console.error('获取连接信息失败:', JSON.stringify(error))
    return null
  }
}
```

---

## 4. 连接 WiFi 网络

### 4.1 配置并连接 WiFi

```typescript
// WiFi 安全类型
enum WifiSecurityType {
  OPEN = 0,           // 开放网络
  WEP = 1,            // WEP 加密
  WPA_PSK = 2,        // WPA-PSK
  WPA2_PSK = 3,       // WPA2-PSK
  WPA_EAP = 4,        // WPA-EAP
  WPA2_EAP = 5,       // WPA2-EAP
  WAPI_CERT = 6,      // WAPI 证书
  WAPI_PSK = 7,       // WAPI-PSK
  SAE = 8,            // WPA3-SAE
  OWE = 9             // OWE
}

// 连接 WiFi 网络
async function connectToWifi(ssid: string, password: string): Promise<boolean> {
  try {
    const config: wifiManager.WifiDeviceConfig = {
      ssid: ssid,
      preSharedKey: password,
      securityType: WifiSecurityType.WPA2_PSK,
      isHiddenSsid: false
    }

    // 添加候选配置
    const networkId = await wifiManager.addCandidateConfig(config)
    console.info('配置已添加，网络ID:', networkId)

    // 连接到候选配置
    await wifiManager.connectToCandidateConfig(networkId)
    console.info('正在连接到:', ssid)
    
    return true
  } catch (error) {
    console.error('连接 WiFi 失败:', JSON.stringify(error))
    return false
  }
}
```

### 4.2 断开 WiFi 连接

```typescript
function disconnectWifi(): boolean {
  try {
    wifiManager.disconnect()
    console.info('已断开 WiFi 连接')
    return true
  } catch (error) {
    console.error('断开连接失败:', JSON.stringify(error))
    return false
  }
}
```

---

## 5. 扫描 WiFi 网络

### 5.1 启动扫描

```typescript
// 启动 WiFi 扫描（API 10+）
function startWifiScan(): boolean {
  try {
    wifiManager.startScan()
    console.info('开始扫描 WiFi 网络')
    return true
  } catch (error) {
    console.error('启动扫描失败:', JSON.stringify(error))
    return false
  }
}
```

### 5.2 获取扫描结果

```typescript
interface WifiScanInfo {
  ssid: string
  bssid: string
  rssi: number
  securityType: number
  frequency: number
}

function getScanResults(): WifiScanInfo[] {
  try {
    const results = wifiManager.getScanResults()
    console.info('扫描到', results.length, '个网络')
    
    return results.map(r => ({
      ssid: r.ssid,
      bssid: r.bssid,
      rssi: r.rssi,
      securityType: r.securityType,
      frequency: r.frequency
    }))
  } catch (error) {
    console.error('获取扫描结果失败:', JSON.stringify(error))
    return []
  }
}
```

### 5.3 监听扫描状态变化

```typescript
// 注册扫描状态回调
function registerScanCallback(onScanComplete: () => void): void {
  wifiManager.on('wifiScanStateChange', (state: number) => {
    if (state === 1) {
      console.info('扫描完成')
      onScanComplete()
    } else if (state === 0) {
      console.info('扫描失败')
    }
  })
}

// 取消注册
function unregisterScanCallback(): void {
  wifiManager.off('wifiScanStateChange')
}
```

---

## 6. HTTP 网络请求

### 6.1 GET 请求

```typescript
import { http } from '@kit.NetworkKit'

interface DeviceStatus {
  temperature: number
  ph: number
  tds: number
  waterLevel: number
}

async function httpGet(url: string): Promise<string | null> {
  const httpRequest = http.createHttp()
  
  try {
    const response = await httpRequest.request(url, {
      method: http.RequestMethod.GET,
      header: {
        'Content-Type': 'application/json'
      },
      connectTimeout: 10000,
      readTimeout: 10000
    })
    
    if (response.responseCode === 200) {
      return response.result as string
    }
    console.error('HTTP 错误:', response.responseCode)
    return null
  } catch (error) {
    console.error('请求失败:', JSON.stringify(error))
    return null
  } finally {
    httpRequest.destroy()
  }
}

// 获取设备状态
async function getDeviceStatus(deviceIp: string): Promise<DeviceStatus | null> {
  const result = await httpGet(`http://${deviceIp}/api/status`)
  if (result) {
    return JSON.parse(result) as DeviceStatus
  }
  return null
}
```

### 6.2 POST 请求

```typescript
interface CommandResult {
  success: boolean
  message: string
}

async function httpPost(url: string, data: object): Promise<CommandResult | null> {
  const httpRequest = http.createHttp()
  
  try {
    const response = await httpRequest.request(url, {
      method: http.RequestMethod.POST,
      header: {
        'Content-Type': 'application/json'
      },
      extraData: JSON.stringify(data),
      connectTimeout: 10000,
      readTimeout: 10000
    })
    
    if (response.responseCode === 200) {
      return JSON.parse(response.result as string) as CommandResult
    }
    return null
  } catch (error) {
    console.error('POST 请求失败:', JSON.stringify(error))
    return null
  } finally {
    httpRequest.destroy()
  }
}

// 发送控制命令
async function sendCommand(deviceIp: string, command: string, params: object): Promise<boolean> {
  const result = await httpPost(`http://${deviceIp}/api/command`, {
    cmd: command,
    ...params
  })
  return result?.success ?? false
}
```

---


## 7. TCP Socket 通信

### 7.1 创建 TCP 连接

```typescript
import { socket } from '@kit.NetworkKit'

class TcpClient {
  private tcpSocket: socket.TCPSocket | null = null
  private isConnected: boolean = false

  // 连接到服务器
  async connect(host: string, port: number): Promise<boolean> {
    try {
      this.tcpSocket = socket.constructTCPSocketInstance()
      
      // 绑定本地端口（可选）
      await this.tcpSocket.bind({ address: '0.0.0.0', port: 0 })
      
      // 连接到服务器
      await this.tcpSocket.connect({
        address: { address: host, port: port },
        timeout: 10000
      })
      
      this.isConnected = true
      this.setupListeners()
      console.info(`已连接到 ${host}:${port}`)
      return true
    } catch (error) {
      console.error('TCP 连接失败:', JSON.stringify(error))
      return false
    }
  }

  // 设置监听器
  private setupListeners(): void {
    if (!this.tcpSocket) return

    // 接收数据
    this.tcpSocket.on('message', (data: socket.SocketMessageInfo) => {
      const message = this.arrayBufferToString(data.message)
      console.info('收到数据:', message)
      this.onMessage?.(message)
    })

    // 连接关闭
    this.tcpSocket.on('close', () => {
      console.info('连接已关闭')
      this.isConnected = false
      this.onClose?.()
    })

    // 错误处理
    this.tcpSocket.on('error', (err) => {
      console.error('Socket 错误:', JSON.stringify(err))
      this.onError?.(err)
    })
  }

  // 发送数据
  async send(data: string): Promise<boolean> {
    if (!this.tcpSocket || !this.isConnected) {
      console.error('未连接')
      return false
    }

    try {
      await this.tcpSocket.send({ data: data })
      return true
    } catch (error) {
      console.error('发送失败:', JSON.stringify(error))
      return false
    }
  }

  // 关闭连接
  close(): void {
    if (this.tcpSocket) {
      this.tcpSocket.off('message')
      this.tcpSocket.off('close')
      this.tcpSocket.off('error')
      this.tcpSocket.close()
      this.tcpSocket = null
      this.isConnected = false
    }
  }

  // ArrayBuffer 转字符串
  private arrayBufferToString(buffer: ArrayBuffer): string {
    const uint8Array = new Uint8Array(buffer)
    let result = ''
    for (let i = 0; i < uint8Array.length; i++) {
      result += String.fromCharCode(uint8Array[i])
    }
    return result
  }

  // 回调函数
  onMessage?: (data: string) => void
  onClose?: () => void
  onError?: (err: object) => void
}
```

### 7.2 使用示例

```typescript
const tcpClient = new TcpClient()

// 设置回调
tcpClient.onMessage = (data) => {
  console.info('收到设备数据:', data)
  // 解析数据并更新 UI
}

tcpClient.onClose = () => {
  console.info('设备断开连接')
}

// 连接设备
await tcpClient.connect('192.168.1.100', 8080)

// 发送命令
await tcpClient.send('GET_STATUS')

// 关闭连接
tcpClient.close()
```

---

## 8. UDP Socket 通信

### 8.1 创建 UDP Socket

```typescript
class UdpClient {
  private udpSocket: socket.UDPSocket | null = null

  // 初始化
  async init(localPort: number = 0): Promise<boolean> {
    try {
      this.udpSocket = socket.constructUDPSocketInstance()
      
      // 绑定本地端口
      await this.udpSocket.bind({ address: '0.0.0.0', port: localPort })
      
      this.setupListeners()
      console.info('UDP Socket 已初始化')
      return true
    } catch (error) {
      console.error('UDP 初始化失败:', JSON.stringify(error))
      return false
    }
  }

  // 设置监听器
  private setupListeners(): void {
    if (!this.udpSocket) return

    this.udpSocket.on('message', (data: socket.SocketMessageInfo) => {
      const message = this.arrayBufferToString(data.message)
      const remoteInfo = data.remoteInfo
      console.info(`收到来自 ${remoteInfo.address}:${remoteInfo.port} 的数据:`, message)
      this.onMessage?.(message, remoteInfo)
    })
  }

  // 发送数据
  async send(host: string, port: number, data: string): Promise<boolean> {
    if (!this.udpSocket) return false

    try {
      await this.udpSocket.send({
        data: data,
        address: { address: host, port: port }
      })
      return true
    } catch (error) {
      console.error('UDP 发送失败:', JSON.stringify(error))
      return false
    }
  }

  // 广播发现设备
  async broadcast(port: number, data: string): Promise<boolean> {
    return this.send('255.255.255.255', port, data)
  }

  // 关闭
  close(): void {
    if (this.udpSocket) {
      this.udpSocket.off('message')
      this.udpSocket.close()
      this.udpSocket = null
    }
  }

  private arrayBufferToString(buffer: ArrayBuffer): string {
    const uint8Array = new Uint8Array(buffer)
    let result = ''
    for (let i = 0; i < uint8Array.length; i++) {
      result += String.fromCharCode(uint8Array[i])
    }
    return result
  }

  onMessage?: (data: string, remoteInfo: socket.SocketRemoteInfo) => void
}
```

### 8.2 UDP 广播发现设备

```typescript
// 发现局域网内的养鱼设备
async function discoverDevices(): Promise<string[]> {
  const devices: string[] = []
  const udpClient = new UdpClient()
  
  await udpClient.init(12345)
  
  udpClient.onMessage = (data, remoteInfo) => {
    if (data.startsWith('AQUA_DEVICE:')) {
      devices.push(remoteInfo.address)
      console.info('发现设备:', remoteInfo.address)
    }
  }
  
  // 发送广播
  await udpClient.broadcast(8888, 'DISCOVER_AQUA_DEVICE')
  
  // 等待响应
  await new Promise<void>(resolve => setTimeout(resolve, 3000))
  
  udpClient.close()
  return devices
}
```

---

## 9. WebSocket 通信

### 9.1 创建 WebSocket 连接

```typescript
import { webSocket } from '@kit.NetworkKit'

class WsClient {
  private ws: webSocket.WebSocket | null = null
  private isConnected: boolean = false

  // 连接
  async connect(url: string): Promise<boolean> {
    try {
      this.ws = webSocket.createWebSocket()
      
      this.setupListeners()
      
      await this.ws.connect(url, {
        header: {
          'Origin': 'app://aquarium'
        }
      })
      
      return true
    } catch (error) {
      console.error('WebSocket 连接失败:', JSON.stringify(error))
      return false
    }
  }

  // 设置监听器
  private setupListeners(): void {
    if (!this.ws) return

    this.ws.on('open', () => {
      console.info('WebSocket 已连接')
      this.isConnected = true
      this.onOpen?.()
    })

    this.ws.on('message', (err, data) => {
      if (!err) {
        console.info('收到消息:', data)
        this.onMessage?.(data as string)
      }
    })

    this.ws.on('close', (err, data) => {
      console.info('WebSocket 已关闭')
      this.isConnected = false
      this.onClose?.()
    })

    this.ws.on('error', (err) => {
      console.error('WebSocket 错误:', JSON.stringify(err))
      this.onError?.(err)
    })
  }

  // 发送消息
  send(data: string): boolean {
    if (!this.ws || !this.isConnected) return false

    try {
      this.ws.send(data)
      return true
    } catch (error) {
      console.error('发送失败:', JSON.stringify(error))
      return false
    }
  }

  // 关闭连接
  close(): void {
    if (this.ws) {
      this.ws.off('open')
      this.ws.off('message')
      this.ws.off('close')
      this.ws.off('error')
      this.ws.close()
      this.ws = null
      this.isConnected = false
    }
  }

  // 回调
  onOpen?: () => void
  onMessage?: (data: string) => void
  onClose?: () => void
  onError?: (err: object) => void
}
```

### 9.2 使用示例

```typescript
const wsClient = new WsClient()

wsClient.onOpen = () => {
  console.info('已连接到设备')
  // 订阅实时数据
  wsClient.send(JSON.stringify({ action: 'subscribe', topic: 'status' }))
}

wsClient.onMessage = (data) => {
  const status = JSON.parse(data)
  console.info('实时数据:', status)
  // 更新 UI
}

// 连接设备
await wsClient.connect('ws://192.168.1.100:8080/ws')
```

---


## 10. 设备发现与连接

### 10.1 mDNS 服务发现（推荐）

```typescript
// mDNS 可以自动发现局域网内的设备，无需知道 IP 地址
// 设备需要广播 mDNS 服务，如 _aquarium._tcp.local

import { mdns } from '@kit.NetworkKit'

interface DiscoveredDevice {
  name: string
  host: string
  port: number
}

async function discoverMdnsDevices(serviceType: string): Promise<DiscoveredDevice[]> {
  const devices: DiscoveredDevice[] = []
  
  try {
    const discoveryService = mdns.createDiscoveryService(
      getContext(this),
      serviceType  // 如 '_aquarium._tcp'
    )
    
    discoveryService.on('serviceFound', (service) => {
      console.info('发现服务:', service.serviceName)
    })
    
    discoveryService.on('serviceFoundWithResolve', (service) => {
      devices.push({
        name: service.serviceName,
        host: service.host?.address || '',
        port: service.port
      })
      console.info(`发现设备: ${service.serviceName} @ ${service.host?.address}:${service.port}`)
    })
    
    discoveryService.startSearchingMDNS()
    
    // 搜索 5 秒
    await new Promise<void>(resolve => setTimeout(resolve, 5000))
    
    discoveryService.stopSearchingMDNS()
    
  } catch (error) {
    console.error('mDNS 发现失败:', JSON.stringify(error))
  }
  
  return devices
}
```

### 10.2 扫描二维码连接 WiFi

```typescript
import { scanBarcode } from '@kit.ScanKit'

interface WifiQrInfo {
  ssid: string
  password: string
  securityType: string
}

// 解析 WiFi 二维码
function parseWifiQrCode(qrContent: string): WifiQrInfo | null {
  // WiFi 二维码格式: WIFI:T:WPA;S:SSID;P:PASSWORD;;
  const match = qrContent.match(/WIFI:T:(\w+);S:([^;]+);P:([^;]*);/)
  if (match) {
    return {
      securityType: match[1],
      ssid: match[2],
      password: match[3]
    }
  }
  return null
}

// 扫描二维码并连接 WiFi
async function scanAndConnectWifi(): Promise<boolean> {
  try {
    // 启动扫码
    const result = await scanBarcode.startScanForResult(getContext(this), {
      scanTypes: [scanBarcode.ScanType.QR_CODE],
      enableMultiMode: false,
      enableAlbum: true
    })
    
    if (result.originalValue) {
      const wifiInfo = parseWifiQrCode(result.originalValue)
      if (wifiInfo) {
        console.info('扫描到 WiFi:', wifiInfo.ssid)
        return await connectToWifi(wifiInfo.ssid, wifiInfo.password)
      }
    }
    
    return false
  } catch (error) {
    console.error('扫码失败:', JSON.stringify(error))
    return false
  }
}
```

---

## 11. 错误码说明

### WiFi 错误码

| 错误码 | 说明 | 解决方案 |
|--------|------|----------|
| 801 | 设备不支持 WLAN 能力 | 检查设备是否支持 WiFi |
| 2501000 | 操作失败（硬件故障） | 重启 WiFi 或设备 |
| 2501001 | WiFi 未开启 | 先调用 enableWifi() |
| 201 | 权限不足 | 检查权限配置 |
| 401 | 参数错误 | 检查传入参数 |

### Socket 错误码

| 错误码 | 说明 | 解决方案 |
|--------|------|----------|
| 2301 | 连接超时 | 检查网络和目标地址 |
| 2302 | 连接被拒绝 | 检查目标端口是否开放 |
| 2303 | 网络不可达 | 检查网络连接 |

---

## 12. 完整示例：WiFi 设备管理器

```typescript
import { http } from '@kit.NetworkKit'
import { socket } from '@kit.NetworkKit'

// 设备状态接口
interface AquariumStatus {
  temperature: number    // 水温 (°C)
  ph: number            // pH 值
  tds: number           // TDS (ppm)
  waterLevel: number    // 水位 (%)
  lightOn: boolean      // 灯光状态
  filterOn: boolean     // 过滤器状态
  heaterOn: boolean     // 加热器状态
}

// WiFi 设备管理器
class WifiDeviceManager {
  private deviceIp: string = ''
  private devicePort: number = 80
  private tcpClient: TcpClient | null = null
  private isConnected: boolean = false

  // 状态监听器
  private statusListeners: ((status: AquariumStatus) => void)[] = []

  // 设置设备地址
  setDevice(ip: string, port: number = 80): void {
    this.deviceIp = ip
    this.devicePort = port
  }

  // HTTP 方式获取状态
  async getStatus(): Promise<AquariumStatus | null> {
    if (!this.deviceIp) return null

    const httpRequest = http.createHttp()
    try {
      const response = await httpRequest.request(
        `http://${this.deviceIp}:${this.devicePort}/api/status`,
        {
          method: http.RequestMethod.GET,
          connectTimeout: 5000,
          readTimeout: 5000
        }
      )

      if (response.responseCode === 200) {
        const status = JSON.parse(response.result as string) as AquariumStatus
        this.notifyStatusListeners(status)
        return status
      }
    } catch (error) {
      console.error('获取状态失败:', JSON.stringify(error))
    } finally {
      httpRequest.destroy()
    }
    return null
  }

  // 发送控制命令
  async sendCommand(command: string, params?: object): Promise<boolean> {
    if (!this.deviceIp) return false

    const httpRequest = http.createHttp()
    try {
      const response = await httpRequest.request(
        `http://${this.deviceIp}:${this.devicePort}/api/command`,
        {
          method: http.RequestMethod.POST,
          header: { 'Content-Type': 'application/json' },
          extraData: JSON.stringify({ cmd: command, ...params }),
          connectTimeout: 5000,
          readTimeout: 5000
        }
      )

      return response.responseCode === 200
    } catch (error) {
      console.error('发送命令失败:', JSON.stringify(error))
      return false
    } finally {
      httpRequest.destroy()
    }
  }

  // 控制灯光
  async controlLight(on: boolean, brightness?: number): Promise<boolean> {
    return this.sendCommand('light', { on, brightness })
  }

  // 控制加热器
  async controlHeater(on: boolean, targetTemp?: number): Promise<boolean> {
    return this.sendCommand('heater', { on, targetTemp })
  }

  // 控制过滤器
  async controlFilter(on: boolean): Promise<boolean> {
    return this.sendCommand('filter', { on })
  }

  // 手动喂食
  async feed(amount: number = 1): Promise<boolean> {
    return this.sendCommand('feed', { amount })
  }

  // 添加状态监听器
  addStatusListener(listener: (status: AquariumStatus) => void): void {
    this.statusListeners.push(listener)
  }

  // 移除状态监听器
  removeStatusListener(listener: (status: AquariumStatus) => void): void {
    this.statusListeners = this.statusListeners.filter(l => l !== listener)
  }

  // 通知监听器
  private notifyStatusListeners(status: AquariumStatus): void {
    this.statusListeners.forEach(l => l(status))
  }

  // 开始轮询状态
  private pollingTimer: number = -1
  
  startPolling(intervalMs: number = 5000): void {
    this.stopPolling()
    this.pollingTimer = setInterval(async () => {
      await this.getStatus()
    }, intervalMs)
  }

  stopPolling(): void {
    if (this.pollingTimer !== -1) {
      clearInterval(this.pollingTimer)
      this.pollingTimer = -1
    }
  }
}

// 导出单例
export const wifiDeviceManager = new WifiDeviceManager()
```

### 使用示例

```typescript
import { wifiDeviceManager } from '../services/WifiDeviceManager'

// 设置设备地址
wifiDeviceManager.setDevice('192.168.1.100', 80)

// 添加状态监听
wifiDeviceManager.addStatusListener((status) => {
  console.info('水温:', status.temperature, '°C')
  console.info('pH:', status.ph)
  // 更新 UI
})

// 获取状态
const status = await wifiDeviceManager.getStatus()

// 控制设备
await wifiDeviceManager.controlLight(true, 80)
await wifiDeviceManager.controlHeater(true, 26)
await wifiDeviceManager.feed(2)

// 开始轮询（每 5 秒获取一次状态）
wifiDeviceManager.startPolling(5000)

// 停止轮询
wifiDeviceManager.stopPolling()
```

---

## 13. BLE vs WiFi 对比

| 特性 | BLE | WiFi |
|------|-----|------|
| 功耗 | 低 | 高 |
| 传输速度 | 1-2 Mbps | 数十 Mbps |
| 距离 | 10-30米 | 取决于路由器 |
| 配置复杂度 | 需要配对 | 需要知道 IP |
| 实时性 | 一般 | 好 |
| 权限要求 | 蓝牙+位置 | 仅网络权限 |
| 适用场景 | 低功耗设备 | 需要高速传输 |

---

## 14. API 速查表

| 功能 | 模块 | 关键方法 |
|------|------|----------|
| WiFi 状态 | `wifiManager` | `isWifiActive()` |
| 启用 WiFi | `wifiManager` | `enableWifi()` |
| 连接 WiFi | `wifiManager` | `addCandidateConfig()`, `connectToCandidateConfig()` |
| 扫描 WiFi | `wifiManager` | `startScan()`, `getScanResults()` |
| HTTP 请求 | `http` | `createHttp()`, `request()` |
| TCP 连接 | `socket` | `constructTCPSocketInstance()`, `connect()` |
| UDP 通信 | `socket` | `constructUDPSocketInstance()`, `send()` |
| WebSocket | `webSocket` | `createWebSocket()`, `connect()` |
| mDNS 发现 | `mdns` | `createDiscoveryService()` |

---

> 文档版本: 1.0  
> 更新日期: 2025-12-23  
> 整理自 HarmonyOS 官方文档和养鱼宝项目开发实践