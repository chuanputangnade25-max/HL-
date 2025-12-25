# HarmonyOS 本地存储Preferences如何实现数据持久化？轻量存储指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要保存用户设置、登录状态等简单数据
- 不清楚Preferences的正确使用方式
- 希望了解数据的读取、写入和删除操作

## 期望获取的帮助

希望了解HarmonyOS Preferences轻量级存储的完整使用方法

---

## 解决方案

### 1. 基础使用

```typescript
import { preferences } from '@kit.ArkData'

// 获取Preferences实例
async function getPrefs(context: Context): Promise<preferences.Preferences> {
  return await preferences.getPreferences(context, { name: 'app_settings' })
}

// 写入数据
async function saveData(context: Context, key: string, value: preferences.ValueType): Promise<void> {
  const prefs = await getPrefs(context)
  await prefs.put(key, value)
  await prefs.flush()  // 持久化到磁盘
}

// 读取数据
async function getData(context: Context, key: string, defaultValue: preferences.ValueType): Promise<preferences.ValueType> {
  const prefs = await getPrefs(context)
  return await prefs.get(key, defaultValue)
}

// 删除数据
async function removeData(context: Context, key: string): Promise<void> {
  const prefs = await getPrefs(context)
  await prefs.delete(key)
  await prefs.flush()
}
```

### 2. 封装存储工具类

```typescript
import { preferences } from '@kit.ArkData'

export class StorageUtil {
  private static prefs: preferences.Preferences | null = null
  
  static async init(context: Context): Promise<void> {
    this.prefs = await preferences.getPreferences(context, { name: 'app_data' })
  }
  
  static async getString(key: string, defaultValue: string = ''): Promise<string> {
    return await this.prefs?.get(key, defaultValue) as string
  }
  
  static async setString(key: string, value: string): Promise<void> {
    await this.prefs?.put(key, value)
    await this.prefs?.flush()
  }
  
  static async getNumber(key: string, defaultValue: number = 0): Promise<number> {
    return await this.prefs?.get(key, defaultValue) as number
  }
  
  static async setNumber(key: string, value: number): Promise<void> {
    await this.prefs?.put(key, value)
    await this.prefs?.flush()
  }
  
  static async getBoolean(key: string, defaultValue: boolean = false): Promise<boolean> {
    return await this.prefs?.get(key, defaultValue) as boolean
  }
  
  static async setBoolean(key: string, value: boolean): Promise<void> {
    await this.prefs?.put(key, value)
    await this.prefs?.flush()
  }
  
  // 存储对象（转JSON）
  static async setObject<T>(key: string, value: T): Promise<void> {
    await this.prefs?.put(key, JSON.stringify(value))
    await this.prefs?.flush()
  }
  
  static async getObject<T>(key: string, defaultValue: T): Promise<T> {
    const json = await this.prefs?.get(key, '') as string
    if (json) {
      return JSON.parse(json) as T
    }
    return defaultValue
  }
  
  static async remove(key: string): Promise<void> {
    await this.prefs?.delete(key)
    await this.prefs?.flush()
  }
  
  static async clear(): Promise<void> {
    await this.prefs?.clear()
    await this.prefs?.flush()
  }
}
```

### 3. 使用示例

```typescript
// 在EntryAbility中初始化
async onCreate(): Promise<void> {
  await StorageUtil.init(this.context)
}

// 在页面中使用
@Entry
@Component
struct SettingsPage {
  @State darkMode: boolean = false
  @State username: string = ''
  
  async aboutToAppear(): Promise<void> {
    this.darkMode = await StorageUtil.getBoolean('darkMode', false)
    this.username = await StorageUtil.getString('username', '')
  }
  
  build() {
    Column({ space: 16 }) {
      Row() {
        Text('深色模式')
        Toggle({ type: ToggleType.Switch, isOn: this.darkMode })
          .onChange(async (isOn: boolean) => {
            this.darkMode = isOn
            await StorageUtil.setBoolean('darkMode', isOn)
          })
      }
      
      TextInput({ text: this.username, placeholder: '用户名' })
        .onChange(async (value: string) => {
          this.username = value
          await StorageUtil.setString('username', value)
        })
    }
    .padding(16)
  }
}
```

### 4. 支持的数据类型

| 类型 | 说明 |
|------|------|
| number | 数字 |
| string | 字符串 |
| boolean | 布尔值 |
| Array<number> | 数字数组 |
| Array<string> | 字符串数组 |
| Array<boolean> | 布尔数组 |

---

**关键点：** 写入数据后必须调用flush()才能持久化，复杂对象需要转JSON字符串存储
