# HarmonyOS 系统提醒通知ReminderAgent如何使用？定时提醒开发指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要实现定时提醒功能，即使应用关闭也能提醒
- 不清楚ReminderAgent的使用方法
- 希望了解闹钟、日历、倒计时提醒的实现

## 期望获取的帮助

希望了解HarmonyOS系统提醒通知的完整实现，包括权限配置、提醒创建和管理

---

## 解决方案

### 1. 权限配置

在 `module.json5` 中添加权限：

```json5
{
  "requestPermissions": [
    {
      "name": "ohos.permission.PUBLISH_AGENT_REMINDER",
      "reason": "$string:reminder_permission_reason",
      "usedScene": { "abilities": ["EntryAbility"], "when": "always" }
    }
  ]
}
```

### 2. 闹钟提醒（每天固定时间）

```typescript
import { reminderAgentManager } from '@kit.BackgroundTasksKit'
import { BusinessError } from '@kit.BasicServicesKit'

// 创建每天8:00的喂食提醒
async createDailyReminder(): Promise<number> {
  const reminder: reminderAgentManager.ReminderRequestAlarm = {
    reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_ALARM,
    hour: 8,
    minute: 0,
    daysOfWeek: [1, 2, 3, 4, 5, 6, 7],  // 每天
    title: '喂食提醒',
    content: '该给鱼儿喂食啦！',
    expiredContent: '已错过喂食时间',
    snoozeContent: '稍后提醒',
    notificationId: 1001,
    slotType: reminderAgentManager.SlotType.SOCIAL_COMMUNICATION,
    snoozeTimes: 2,
    timeInterval: 5 * 60,  // 5分钟后再次提醒
    actionButton: [
      { title: '完成', type: reminderAgentManager.ActionButtonType.ACTION_BUTTON_TYPE_CLOSE },
      { title: '稍后', type: reminderAgentManager.ActionButtonType.ACTION_BUTTON_TYPE_SNOOZE }
    ],
    wantAgent: {
      pkgName: 'com.example.fishapp',
      abilityName: 'EntryAbility'
    }
  }
  
  try {
    const reminderId = await reminderAgentManager.publishReminder(reminder)
    console.info('提醒创建成功，ID:', reminderId)
    return reminderId
  } catch (err) {
    const error = err as BusinessError
    console.error(`创建提醒失败: ${error.code} - ${error.message}`)
    return -1
  }
}
```

### 3. 日历提醒（指定日期时间）

```typescript
// 创建指定日期的提醒
async createCalendarReminder(year: number, month: number, day: number, 
                              hour: number, minute: number): Promise<number> {
  const reminder: reminderAgentManager.ReminderRequestCalendar = {
    reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_CALENDAR,
    dateTime: {
      year: year,
      month: month,
      day: day,
      hour: hour,
      minute: minute,
      second: 0
    },
    title: '换水提醒',
    content: '今天该换水了',
    notificationId: 1002,
    slotType: reminderAgentManager.SlotType.SOCIAL_COMMUNICATION,
    actionButton: [
      { title: '知道了', type: reminderAgentManager.ActionButtonType.ACTION_BUTTON_TYPE_CLOSE }
    ],
    wantAgent: {
      pkgName: 'com.example.fishapp',
      abilityName: 'EntryAbility'
    }
  }
  
  try {
    return await reminderAgentManager.publishReminder(reminder)
  } catch (err) {
    console.error('创建日历提醒失败:', err)
    return -1
  }
}
```

### 4. 倒计时提醒

```typescript
// 创建30分钟后的提醒
async createTimerReminder(seconds: number): Promise<number> {
  const reminder: reminderAgentManager.ReminderRequestTimer = {
    reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_TIMER,
    triggerTimeInSeconds: seconds,
    title: '定时提醒',
    content: '倒计时结束',
    notificationId: 1003,
    slotType: reminderAgentManager.SlotType.SOCIAL_COMMUNICATION,
    actionButton: [
      { title: '确定', type: reminderAgentManager.ActionButtonType.ACTION_BUTTON_TYPE_CLOSE }
    ]
  }
  
  try {
    return await reminderAgentManager.publishReminder(reminder)
  } catch (err) {
    console.error('创建倒计时提醒失败:', err)
    return -1
  }
}
```

### 5. 管理提醒

```typescript
// 取消单个提醒
async cancelReminder(reminderId: number): Promise<void> {
  try {
    await reminderAgentManager.cancelReminder(reminderId)
    console.info('提醒已取消')
  } catch (err) {
    console.error('取消提醒失败:', err)
  }
}

// 取消所有提醒
async cancelAllReminders(): Promise<void> {
  try {
    await reminderAgentManager.cancelAllReminders()
    console.info('所有提醒已取消')
  } catch (err) {
    console.error('取消所有提醒失败:', err)
  }
}

// 获取所有有效提醒
async getValidReminders(): Promise<reminderAgentManager.ReminderInfo[]> {
  try {
    return await reminderAgentManager.getValidReminders()
  } catch (err) {
    console.error('获取提醒列表失败:', err)
    return []
  }
}
```

### 6. 提醒类型对比

| 类型 | 用途 | 特点 |
|------|------|------|
| ALARM | 闹钟 | 支持重复，按星期设置 |
| CALENDAR | 日历 | 指定具体日期时间 |
| TIMER | 倒计时 | 从当前开始计时 |

---

**关键点：** 系统提醒即使应用关闭也会触发，需要PUBLISH_AGENT_REMINDER权限
