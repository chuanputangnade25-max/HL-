// ReminderRequestBuilder - 提醒请求构建工具类
// 用于构建不同类型的系统提醒请求

import { reminderAgentManager } from '@kit.BackgroundTasksKit'

// ==================== 通知配置类 ====================

/**
 * 通知配置类
 * Requirements: 4.3
 */
export class NotificationConfig {
  /** 响铃时长（秒） */
  ringDuration: number = 10
  /** 贪睡次数 */
  snoozeTimes: number = 2
  /** 贪睡间隔（秒）- 5分钟 */
  snoozeInterval: number = 5 * 60
  /** 通知槽类型 - 服务提醒（状态栏显示图标） */
  slotType: number = 1
}

/**
 * 通知配置常量实例
 */
export const NOTIFICATION_CONFIG: NotificationConfig = new NotificationConfig()

/**
 * 动作按钮类型类
 * Requirements: 4.3
 */
export class ActionButtonTypes {
  /** 关闭按钮 - 用于"完成"操作 */
  CLOSE: reminderAgentManager.ActionButtonType = reminderAgentManager.ActionButtonType.ACTION_BUTTON_TYPE_CLOSE
  /** 贪睡按钮 - 用于"稍后"操作 */
  SNOOZE: reminderAgentManager.ActionButtonType = reminderAgentManager.ActionButtonType.ACTION_BUTTON_TYPE_SNOOZE
}

/**
 * 动作按钮类型常量实例
 */
export const ACTION_BUTTON_TYPES: ActionButtonTypes = new ActionButtonTypes()

/**
 * 默认动作按钮 - 完成按钮
 */
const DEFAULT_BUTTON_CLOSE: reminderAgentManager.ActionButton = {
  title: '完成',
  type: reminderAgentManager.ActionButtonType.ACTION_BUTTON_TYPE_CLOSE
}

/**
 * 默认动作按钮 - 稍后按钮
 */
const DEFAULT_BUTTON_SNOOZE: reminderAgentManager.ActionButton = {
  title: '稍后',
  type: reminderAgentManager.ActionButtonType.ACTION_BUTTON_TYPE_SNOOZE
}

/**
 * 默认动作按钮配置（导出供外部使用）
 * Requirements: 4.3
 */
export const DEFAULT_ACTION_BUTTONS: [reminderAgentManager.ActionButton?, reminderAgentManager.ActionButton?, reminderAgentManager.ActionButton?] = [
  DEFAULT_BUTTON_CLOSE,
  DEFAULT_BUTTON_SNOOZE
]

/**
 * 星期映射类
 */
class WeekdayMappingClass {
  private mapping: Map<number, number> = new Map([
    [0, 7], // 周日
    [1, 1], // 周一
    [2, 2], // 周二
    [3, 3], // 周三
    [4, 4], // 周四
    [5, 5], // 周五
    [6, 6]  // 周六
  ])

  get(key: number): number {
    return this.mapping.get(key) ?? 1
  }
}

/**
 * 星期映射：JS Date (0=周日) -> HarmonyOS reminderAgent (1=周一, 7=周日)
 */
export const WEEKDAY_MAPPING: WeekdayMappingClass = new WeekdayMappingClass()

/**
 * 每日提醒的星期配置（每天都触发）
 */
export const DAILY_WEEKDAYS: number[] = [1, 2, 3, 4, 5, 6, 7]



// ==================== 通知内容格式化方法 ====================

/**
 * 格式化通知标题
 * 格式: "icon name"
 * Requirements: 4.1
 *
 * @param icon - 提醒图标 emoji
 * @param name - 提醒名称
 * @returns 格式化后的标题
 */
export function formatNotificationTitle(icon: string, name: string): string {
  return `${icon} ${name}`
}

/**
 * 格式化通知内容
 * 格式: "aquariumName - reminderName"
 * Requirements: 4.2
 *
 * @param aquariumName - 鱼缸名称
 * @param reminderName - 提醒名称
 * @returns 格式化后的内容
 */
export function formatNotificationContent(aquariumName: string, reminderName: string): string {
  return `${aquariumName} - ${reminderName}`
}

/**
 * 格式化逾期通知内容
 * 格式: "[逾期] aquariumName - reminderName"
 * Requirements: 4.4
 *
 * @param aquariumName - 鱼缸名称
 * @param reminderName - 提醒名称
 * @returns 格式化后的逾期内容
 */
export function formatOverdueNotificationContent(aquariumName: string, reminderName: string): string {
  return `[逾期] ${aquariumName} - ${reminderName}`
}


// ==================== 提醒请求构建方法 ====================

/**
 * 构建每日提醒请求（ALARM 类型）
 * 每天在指定时间触发
 * Requirements: 2.1
 *
 * @param hour - 小时 (0-23)
 * @param minute - 分钟 (0-59)
 * @param title - 通知标题
 * @param content - 通知内容
 * @param notificationId - 通知ID
 * @param actionButtons - 动作按钮配置
 * @returns ALARM 类型的提醒请求
 */
export function buildDailyReminder(
  hour: number,
  minute: number,
  title: string,
  content: string,
  notificationId: number,
  actionButtons?: [reminderAgentManager.ActionButton?, reminderAgentManager.ActionButton?, reminderAgentManager.ActionButton?]
): reminderAgentManager.ReminderRequestAlarm {
  const buttons: [reminderAgentManager.ActionButton?, reminderAgentManager.ActionButton?, reminderAgentManager.ActionButton?] = actionButtons ?? DEFAULT_ACTION_BUTTONS
  return {
    reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_ALARM,
    hour: hour,
    minute: minute,
    daysOfWeek: DAILY_WEEKDAYS, // [1,2,3,4,5,6,7] 每天都触发
    title: title,
    content: content,
    ringDuration: NOTIFICATION_CONFIG.ringDuration,
    snoozeTimes: NOTIFICATION_CONFIG.snoozeTimes,
    timeInterval: NOTIFICATION_CONFIG.snoozeInterval,
    notificationId: notificationId,
    slotType: NOTIFICATION_CONFIG.slotType,
    actionButton: buttons
  }
}


/**
 * 将 JS Date 星期格式 (0-6, 0=周日) 转换为 HarmonyOS 格式 (1-7, 1=周一, 7=周日)
 * Requirements: 2.3
 *
 * @param jsWeekDay - JS Date 格式的星期 (0-6)
 * @returns HarmonyOS 格式的星期 (1-7)
 */
export function convertWeekDay(jsWeekDay: number): number {
  return WEEKDAY_MAPPING.get(jsWeekDay)
}

/**
 * 将 JS Date 星期数组转换为 HarmonyOS 格式
 * Requirements: 2.3
 *
 * @param jsWeekDays - JS Date 格式的星期数组 (0-6)
 * @returns HarmonyOS 格式的星期数组 (1-7)
 */
export function convertWeekDays(jsWeekDays: number[]): number[] {
  return jsWeekDays.map((day: number): number => convertWeekDay(day))
}

/**
 * 构建每周提醒请求（ALARM 类型）
 * 在指定的星期几触发
 * Requirements: 2.3
 *
 * @param hour - 小时 (0-23)
 * @param minute - 分钟 (0-59)
 * @param weekDays - 星期数组，使用 JS Date 格式 (0-6, 0=周日)
 * @param title - 通知标题
 * @param content - 通知内容
 * @param notificationId - 通知ID
 * @param actionButtons - 动作按钮配置
 * @returns ALARM 类型的提醒请求
 */
export function buildWeeklyReminder(
  hour: number,
  minute: number,
  weekDays: number[],
  title: string,
  content: string,
  notificationId: number,
  actionButtons?: [reminderAgentManager.ActionButton?, reminderAgentManager.ActionButton?, reminderAgentManager.ActionButton?]
): reminderAgentManager.ReminderRequestAlarm {
  // 转换星期格式：JS (0-6) -> HarmonyOS (1-7)
  const harmonyWeekDays = convertWeekDays(weekDays)
  const buttons: [reminderAgentManager.ActionButton?, reminderAgentManager.ActionButton?, reminderAgentManager.ActionButton?] = actionButtons ?? DEFAULT_ACTION_BUTTONS

  return {
    reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_ALARM,
    hour: hour,
    minute: minute,
    daysOfWeek: harmonyWeekDays,
    title: title,
    content: content,
    ringDuration: NOTIFICATION_CONFIG.ringDuration,
    snoozeTimes: NOTIFICATION_CONFIG.snoozeTimes,
    timeInterval: NOTIFICATION_CONFIG.snoozeInterval,
    notificationId: notificationId,
    slotType: NOTIFICATION_CONFIG.slotType,
    actionButton: buttons
  }
}


/**
 * 计算下次触发日期（间隔频率）
 * 从起始日期开始，按间隔天数计算下一个触发日期
 * Requirements: 2.2
 *
 * @param startDate - 起始日期字符串 (YYYY-MM-DD 格式)
 * @param interval - 间隔天数 (1-365)
 * @returns 下次触发的 Date 对象
 */
export function calculateNextTriggerDate(startDate: string, interval: number): Date {
  const today = new Date()
  today.setHours(0, 0, 0, 0)

  // 解析起始日期
  const parts = startDate.split('-')
  const start = new Date(
    parseInt(parts[0]),
    parseInt(parts[1]) - 1, // 月份从 0 开始
    parseInt(parts[2])
  )
  start.setHours(0, 0, 0, 0)

  // 如果起始日期在今天之后，直接返回起始日期
  if (start.getTime() >= today.getTime()) {
    return start
  }

  // 计算从起始日期到今天经过的天数
  const daysDiff = Math.floor((today.getTime() - start.getTime()) / (24 * 60 * 60 * 1000))

  // 计算下一个触发日期
  // 找到大于等于今天的最近一个触发日期
  const cyclesPassed = Math.floor(daysDiff / interval)
  let nextTrigger = new Date(start.getTime() + cyclesPassed * interval * 24 * 60 * 60 * 1000)

  // 如果计算出的日期在今天之前，加一个周期
  if (nextTrigger.getTime() < today.getTime()) {
    nextTrigger = new Date(nextTrigger.getTime() + interval * 24 * 60 * 60 * 1000)
  }

  return nextTrigger
}

/**
 * 构建间隔提醒请求（CALENDAR 类型）
 * 在计算出的下次触发日期触发
 * Requirements: 2.2
 *
 * @param startDate - 起始日期字符串 (YYYY-MM-DD 格式)
 * @param interval - 间隔天数 (1-365)
 * @param hour - 小时 (0-23)
 * @param minute - 分钟 (0-59)
 * @param title - 通知标题
 * @param content - 通知内容
 * @param notificationId - 通知ID
 * @param actionButtons - 动作按钮配置
 * @returns CALENDAR 类型的提醒请求
 */
export function buildIntervalReminder(
  startDate: string,
  interval: number,
  hour: number,
  minute: number,
  title: string,
  content: string,
  notificationId: number,
  actionButtons?: [reminderAgentManager.ActionButton?, reminderAgentManager.ActionButton?, reminderAgentManager.ActionButton?]
): reminderAgentManager.ReminderRequestCalendar {
  const nextTrigger = calculateNextTriggerDate(startDate, interval)
  const buttons: [reminderAgentManager.ActionButton?, reminderAgentManager.ActionButton?, reminderAgentManager.ActionButton?] = actionButtons ?? DEFAULT_ACTION_BUTTONS

  return {
    reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_CALENDAR,
    dateTime: {
      year: nextTrigger.getFullYear(),
      month: nextTrigger.getMonth() + 1, // HarmonyOS 月份从 1 开始
      day: nextTrigger.getDate(),
      hour: hour,
      minute: minute,
      second: 0
    },
    title: title,
    content: content,
    ringDuration: NOTIFICATION_CONFIG.ringDuration,
    snoozeTimes: NOTIFICATION_CONFIG.snoozeTimes,
    timeInterval: NOTIFICATION_CONFIG.snoozeInterval,
    notificationId: notificationId,
    slotType: NOTIFICATION_CONFIG.slotType,
    actionButton: buttons
  }
}


/**
 * 计算下次每月触发日期
 * 如果本月的指定日期已过，则返回下个月的日期
 * Requirements: 2.4
 *
 * @param monthDay - 每月的第几天 (1-31)
 * @returns 下次触发的 Date 对象
 */
export function calculateNextMonthlyTriggerDate(monthDay: number): Date {
  const today = new Date()
  const currentYear = today.getFullYear()
  const currentMonth = today.getMonth()
  const currentDay = today.getDate()

  // 尝试本月的指定日期
  let targetDate = new Date(currentYear, currentMonth, monthDay)

  // 处理月份天数不足的情况（如 2 月没有 30 日）
  // 如果设置的日期超出了该月的天数，Date 会自动调整到下个月
  // 我们需要检查并调整
  if (targetDate.getMonth() !== currentMonth) {
    // 日期溢出到下个月，使用该月最后一天
    targetDate = new Date(currentYear, currentMonth + 1, 0) // 获取本月最后一天
  }

  // 如果本月的目标日期已过，移到下个月
  if (targetDate.getDate() <= currentDay && targetDate.getMonth() === currentMonth) {
    const nextMonth = currentMonth + 1
    const nextYear = nextMonth > 11 ? currentYear + 1 : currentYear
    const adjustedMonth = nextMonth > 11 ? 0 : nextMonth

    targetDate = new Date(nextYear, adjustedMonth, monthDay)

    // 再次检查日期溢出
    if (targetDate.getMonth() !== adjustedMonth) {
      targetDate = new Date(nextYear, adjustedMonth + 1, 0)
    }
  }

  return targetDate
}

/**
 * 构建每月提醒请求（CALENDAR 类型）
 * 在每月指定日期触发
 * Requirements: 2.4
 *
 * @param monthDay - 每月的第几天 (1-31)
 * @param hour - 小时 (0-23)
 * @param minute - 分钟 (0-59)
 * @param title - 通知标题
 * @param content - 通知内容
 * @param notificationId - 通知ID
 * @param actionButtons - 动作按钮配置
 * @returns CALENDAR 类型的提醒请求
 */
export function buildMonthlyReminder(
  monthDay: number,
  hour: number,
  minute: number,
  title: string,
  content: string,
  notificationId: number,
  actionButtons?: [reminderAgentManager.ActionButton?, reminderAgentManager.ActionButton?, reminderAgentManager.ActionButton?]
): reminderAgentManager.ReminderRequestCalendar {
  const nextTrigger = calculateNextMonthlyTriggerDate(monthDay)
  const buttons: [reminderAgentManager.ActionButton?, reminderAgentManager.ActionButton?, reminderAgentManager.ActionButton?] = actionButtons ?? DEFAULT_ACTION_BUTTONS

  return {
    reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_CALENDAR,
    dateTime: {
      year: nextTrigger.getFullYear(),
      month: nextTrigger.getMonth() + 1, // HarmonyOS 月份从 1 开始
      day: nextTrigger.getDate(),
      hour: hour,
      minute: minute,
      second: 0
    },
    title: title,
    content: content,
    ringDuration: NOTIFICATION_CONFIG.ringDuration,
    snoozeTimes: NOTIFICATION_CONFIG.snoozeTimes,
    timeInterval: NOTIFICATION_CONFIG.snoozeInterval,
    notificationId: notificationId,
    slotType: NOTIFICATION_CONFIG.slotType,
    actionButton: buttons
  }
}


// ==================== 逾期检测方法 ====================

/**
 * 检测提醒是否逾期
 * 如果提醒时间在当前时间之前（同一天），则为逾期
 * Requirements: 4.4
 *
 * @param reminderTime - 提醒时间字符串 (HH:mm 格式)
 * @param currentTime - 当前时间字符串 (HH:mm 格式)，可选，默认使用当前时间
 * @returns true 如果逾期，false 如果未逾期
 */
export function isOverdue(reminderTime: string, currentTime?: string): boolean {
  // 解析提醒时间
  const reminderParts = reminderTime.split(':')
  const reminderHour = parseInt(reminderParts[0])
  const reminderMinute = parseInt(reminderParts[1])

  // 获取当前时间
  let currentHour: number
  let currentMinute: number

  if (currentTime) {
    const currentParts = currentTime.split(':')
    currentHour = parseInt(currentParts[0])
    currentMinute = parseInt(currentParts[1])
  } else {
    const now = new Date()
    currentHour = now.getHours()
    currentMinute = now.getMinutes()
  }

  // 将时间转换为分钟数进行比较
  const reminderTotalMinutes = reminderHour * 60 + reminderMinute
  const currentTotalMinutes = currentHour * 60 + currentMinute

  // 如果提醒时间小于当前时间，则为逾期
  return reminderTotalMinutes < currentTotalMinutes
}

/**
 * 检测提醒是否逾期（使用 Date 对象）
 * Requirements: 4.4
 *
 * @param reminderDate - 提醒日期时间
 * @param currentDate - 当前日期时间，可选，默认使用当前时间
 * @returns true 如果逾期，false 如果未逾期
 */
export function isOverdueDate(reminderDate: Date, currentDate?: Date): boolean {
  const current = currentDate || new Date()
  return reminderDate.getTime() < current.getTime()
}

