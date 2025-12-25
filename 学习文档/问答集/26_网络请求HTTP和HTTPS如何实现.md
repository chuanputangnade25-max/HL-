# HarmonyOS 网络请求HTTP和HTTPS如何实现？网络开发指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要实现网络请求获取服务器数据
- 不清楚如何配置网络权限
- 希望了解GET、POST请求的实现方法

## 期望获取的帮助

希望了解HarmonyOS网络请求的完整实现，包括权限配置、请求封装和错误处理

---

## 解决方案

### 1. 权限配置

在 `module.json5` 中添加网络权限：

```json5
{
  "requestPermissions": [
    {
      "name": "ohos.permission.INTERNET"
    }
  ]
}
```

### 2. 基础HTTP请求

```typescript
import { http } from '@kit.NetworkKit'

// GET请求
async function getData(url: string): Promise<string> {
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
    } else {
      throw new Error(`请求失败: ${response.responseCode}`)
    }
  } finally {
    httpRequest.destroy()
  }
}

// POST请求
async function postData(url: string, data: object): Promise<string> {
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
      return response.result as string
    } else {
      throw new Error(`请求失败: ${response.responseCode}`)
    }
  } finally {
    httpRequest.destroy()
  }
}
```

### 3. 封装请求工具类

```typescript
import { http } from '@kit.NetworkKit'

interface ApiResponse<T> {
  code: number
  message: string
  data: T
}

class HttpClient {
  private baseUrl: string
  
  constructor(baseUrl: string) {
    this.baseUrl = baseUrl
  }
  
  async get<T>(path: string, params?: Record<string, string>): Promise<T> {
    let url = this.baseUrl + path
    if (params) {
      const query = Object.entries(params)
        .map(([k, v]) => `${k}=${encodeURIComponent(v)}`)
        .join('&')
      url += '?' + query
    }
    
    const httpRequest = http.createHttp()
    try {
      const response = await httpRequest.request(url, {
        method: http.RequestMethod.GET,
        header: { 'Content-Type': 'application/json' }
      })
      
      const result = JSON.parse(response.result as string) as ApiResponse<T>
      if (result.code === 0) {
        return result.data
      }
      throw new Error(result.message)
    } finally {
      httpRequest.destroy()
    }
  }
  
  async post<T>(path: string, data: object): Promise<T> {
    const httpRequest = http.createHttp()
    try {
      const response = await httpRequest.request(this.baseUrl + path, {
        method: http.RequestMethod.POST,
        header: { 'Content-Type': 'application/json' },
        extraData: JSON.stringify(data)
      })
      
      const result = JSON.parse(response.result as string) as ApiResponse<T>
      if (result.code === 0) {
        return result.data
      }
      throw new Error(result.message)
    } finally {
      httpRequest.destroy()
    }
  }
}

// 使用
const api = new HttpClient('https://api.example.com')
const data = await api.get<UserInfo>('/user/info')
```

### 4. 使用示例

```typescript
@Entry
@Component
struct NetworkPage {
  @State loading: boolean = false
  @State result: string = ''
  
  async fetchData(): Promise<void> {
    this.loading = true
    try {
      const data = await getData('https://api.example.com/data')
      this.result = data
    } catch (err) {
      this.result = `错误: ${err}`
    } finally {
      this.loading = false
    }
  }
  
  build() {
    Column({ space: 16 }) {
      Button(this.loading ? '加载中...' : '获取数据')
        .enabled(!this.loading)
        .onClick(() => this.fetchData())
      
      Text(this.result)
        .fontSize(14)
    }
    .padding(16)
  }
}
```

---

**关键点：** 使用完httpRequest后必须调用destroy()释放资源，避免内存泄漏
