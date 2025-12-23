# 系统推送提醒功能设计文档

## Overview

本设计文档描述系统推送提醒功能的技术架构和实现方案。该功能利用 HarmonyOS 的 reminderAgentManager API 实现后台代理提醒，确保用户设置的提醒在指定时间触发系统通知，即使 App 处于后台或关闭状态。

核心设计原则：
- **后台可靠性**：使用系统级提醒服务，不依赖 App 进程
- **数据同步**：保持 App 内提醒配置与系统提醒一致
- **用户体验**：提供清晰的通知内容和便捷的操作按钮

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        UI Layer                             │
├─────────────────────────────────────────────────────────────┤
│  ReminderPage          ReminderSettingsPage                 │
│  (提醒列表)             (提醒设置)                           │
│     │                       │                               │
│     └───────────────────────┘                               │
│                    │                                        │
├────────────────────┼────────────────────────────────────────┤
│              Service Layer                                  │
├────────────────────┼────────────────────────────────────────┤
│                    │                                        │
│     ┌──────────────▼──────────────┐                         │
│     │      ReminderStore          │                         │
│     │  (提醒数据管理)              │                         │
│     └──────────────┬──────────────┘                         │
│                    │                                        │
│     ┌──────────────▼──────────────┐                         │
│     │  SystemReminderService      │                         │
│     │                             │                         │
│     │  - publishReminder()        │                         │
│     │  - cancelReminder()         │                         │
│     │  - syncAllReminders()       │                         │
│     │  - buildReminderRequest()   │                         │
│     └──────────────┬──────────────┘                         │
│                    │                                        │
├────────────────────┼────────────────────────────────────────┤
│              System Layer (HarmonyOS)                       │
├────────────────────┼────────────────────────────────────────┤
│                    │                                        │
│     ┌──────────────▼──────────────┐                         │
│     │   reminderAgentManager      │                         │
│     │                             │                         │
│     │  - publishReminder()        │                         │
│     │  - cancelReminder()         │                         │
│     │  - cancelAllReminders()     │                         │
│     └─────────────────────────────┘                         │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

## Components and Interfaces

### 1. SystemReminderService（系统提醒服务）

核心服务类，封装 HarmonyOS reminderAgentManager API。

```typescript
// entry/src/main/ets/services/SystemReminderService.ets

import { reminderAgentManager } from '@kit.BackgroundTasksKit'
import { wantAgent, WantAgent } from '@kit.AbilityKit'

// 系统提醒ID映射
export interface ReminderIdMapping {
  userReminderId: number      // App 内提醒ID
  systemReminderIds: number[] // 系统提醒ID列表（每个时间点一个）
  times: string[]             // 对应的时间点
}

export class SystemReminderService {
  private static instance: SystemReminderService
  
  // ID 映射存储
  private idMappings: Map<number, ReminderIdMapping> = new Map()
  
  // 单例获取
  static getInstance(): SystemReminderService
  
  // 发布提醒（为每个时间点创建系统提醒）
  async publishReminder(reminder: UserReminder, aquariumName: string): Promise<number[]>
  
  // 取消提醒（取消所有关联的系统提醒）
  async cancelReminder(userReminderId: number): Promise<void>
  
  // 同步所有提醒（App 启动时调用）
  async syncAllReminders(reminders: UserReminder[]): Promise<void>
  
  // 构建提醒请求
  buildReminderRequest(
    reminder: UserReminder,
    time: string,
    aquariumName: string
  ): reminderAgentManager.ReminderRequestAlarm | reminderAgentManager.ReminderRequestCalendar
  
  // 构建 WantAgent（点击通知打开 App）
  private buildWantAgent(): Promise<WantAgent>
  
  // 获取 ID 映射
  getIdMapping(userReminderId: number): ReminderIdMapping | undefined
  
  // 保存/加载映射数据
  async saveIdMappings(): Promise<void>
  async loadIdMappings(): Promise<void>
  
  // 检查权限
  async checkPermission(): Promise<boolean>
  
  // 请求权限
  async requestPermission(): Promise<boolean>
}
```

### 2. ReminderRequestBuilder（提醒请求构建器）

工具类，根据频率规则构建不同类型的提醒请求。

```typescript
// entry/src/main/ets/utils/ReminderRequestBuilder.ets

import { reminderAgentManager } from '@kit.BackgroundTasksKit'
import { FrequencyRule } from '../model/ReminderTypes'

export class ReminderRequestBuilder {
  // 构建每日提醒（ALARM 类型）
  static buildDailyReminder(
    hour: number,
    minute: number,
    title: string,
    content: string,
    notificationId: number,
    wantAgent: WantAgent
  ): reminderAgentManager.ReminderRequestAlarm
  
  // 构建每周提醒（ALARM 类型，指定星期几）
  static buildWeeklyReminder(
    hour: number,
    minute: number,
    weekDays: number[],
    title: string,
    content: string,
    notificationId: number,
    wantAgent: WantAgent
  ): reminderAgentManager.ReminderRequestAlarm
  
  // 构建间隔提醒（CALENDAR 类型）
  static buildIntervalReminder(
    nextTriggerDate: Date,
    hour: number,
    minute: number,
    title: string,
    content: string,
    notificationId: number,
    wantAgent: WantAgent
  ): reminderAgentManager.ReminderRequestCalendar
  
  // 构建每月提醒（CALENDAR 类型）
  static buildMonthlyReminder(
    monthDay: number,
    hour: number,
    minute: number,
    title: string,
    content: string,
    notificationId: number,
    wantAgent: WantAgent
  ): reminderAgentManager.ReminderRequestCalendar
  
  // 计算下次触发日期（间隔频率）
  static calculateNextTriggerDate(
    startDate: string,
    interval: number
  ): Date
  
  // 格式化通知标题
  static formatNotificationTitle(icon: string, name: string): string
  
  // 格式化通知内容
  static formatNotificationContent(aquariumName: string, reminderName: string): string
}
```

### 3. UserReminder 扩展

扩展现有 UserReminder 模型，添加系统提醒相关字段。

```typescript
// 扩展 UserReminder 类
export class UserReminder {
  // ... 现有字段
  
  // 系统提醒相关（新增）
  systemReminderIds: number[] = []  // 关联的系统提醒ID列表
  lastSyncTime: string = ''         // 最后同步时间
}
```

## Data Models

### ReminderIdMapping 数据模型

```typescript
// 用于持久化存储的映射数据
interface ReminderIdMappingData {
  userReminderId: number
  systemReminderIds: number[]
  times: string[]
  lastUpdated: string
}

// 存储结构
interface SystemReminderStorageSchema {
  version: number
  mappings: ReminderIdMappingData[]
}
```

### 通知配置

```typescript
// 通知动作按钮
interface NotificationAction {
  title: string
  type: reminderAgentManager.ActionButtonType
}

// 默认动作按钮配置
const DEFAULT_ACTIONS: NotificationAction[] = [
  { title: '完成', type: reminderAgentManager.ActionButtonType.ACTION_BUTTON_TYPE_CLOSE },
  { title: '稍后', type: reminderAgentManager.ActionButtonType.ACTION_BUTTON_TYPE_SNOOZE }
]

// 通知配置
const NOTIFICATION_CONFIG = {
  ringDuration: 10,           // 响铃时长（秒）
  snoozeTimes: 2,             // 贪睡次数
  snoozeInterval: 5 * 60,     // 贪睡间隔（秒）
  slotType: 'SOCIAL_COMMUNICATION'
}
```

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property 1: Notification content formatting

*For any* valid UserReminder with icon, name, and associated aquarium name, the formatted notification title should contain the icon emoji and reminder name, and the content should contain the aquarium name.

**Validates: Requirements 4.1, 4.2**

---

### Property 2: Daily frequency request building

*For any* UserReminder with daily frequency and valid time (HH:mm format), the built reminder request should have daysOfWeek set to all 7 days [1,2,3,4,5,6,7].

**Validates: Requirements 2.1**

---

### Property 3: Weekly frequency weekday mapping

*For any* UserReminder with weekly frequency and weekDays array (values 0-6), the built reminder request should have daysOfWeek correctly mapped (Sunday=7, Monday=1, etc.).

**Validates: Requirements 2.3**

---

### Property 4: Interval frequency next date calculation

*For any* valid start date and interval (1-365 days), the calculated next trigger date should be on or after today and the difference from start date should be divisible by interval.

**Validates: Requirements 2.2**

---

### Property 5: Monthly frequency day setting

*For any* UserReminder with monthly frequency and monthDay (1-31), the built calendar reminder request should have the correct day set.

**Validates: Requirements 2.4**

---

### Property 6: ID mapping round-trip consistency

*For any* UserReminder ID and associated system reminder IDs, saving the mapping and then loading it should return the same IDs.

**Validates: Requirements 5.2**

---

### Property 7: Overdue detection correctness

*For any* reminder time and current time, if the reminder time is before current time on the same day, the overdue flag should be true.

**Validates: Requirements 4.4**

---

## Error Handling

### 权限错误

| 错误场景 | 处理方式 |
|---------|---------|
| 权限未授予 | 提示用户授权，提供跳转设置按钮 |
| 权限被撤销 | 检测到后提示用户重新授权 |

### 系统限制

| 错误场景 | 处理方式 |
|---------|---------|
| 超出提醒数量限制 | 提示用户减少提醒数量，优先保留最近的提醒 |
| 发布失败 | 重试3次，失败后记录日志并提示用户 |

### 同步错误

| 错误场景 | 处理方式 |
|---------|---------|
| 同步失败 | 记录失败的提醒，下次启动时重试 |
| ID 映射丢失 | 重新发布所有提醒 |

## Testing Strategy

### 单元测试

- `ReminderRequestBuilder.formatNotificationTitle()` - 测试标题格式化
- `ReminderRequestBuilder.formatNotificationContent()` - 测试内容格式化
- `ReminderRequestBuilder.calculateNextTriggerDate()` - 测试日期计算
- `ReminderRequestBuilder.buildDailyReminder()` - 测试每日提醒构建
- `ReminderRequestBuilder.buildWeeklyReminder()` - 测试每周提醒构建

### 属性测试

使用 fast-check 进行属性测试：

- 通知内容格式化正确性
- 频率到请求参数的转换正确性
- 日期计算正确性
- ID 映射存储一致性

**Property-based testing requirements:**
- 使用 fast-check 库进行属性测试
- 每个属性测试运行至少 100 次迭代
- 测试注释格式：`**Feature: system-reminder-notification, Property {number}: {property_text}**`

### 集成测试

- 使用真机测试通知触发
- 测试 App 关闭后通知是否正常触发
- 测试通知点击后 App 跳转

---

*Document created: 2025-12-23*
*Status: Draft*
