// 系统提醒服务 - 使用 reminderAgentManager 实现后台提醒
import { reminderAgentManager } from '@kit.BackgroundTasksKit'
import { BusinessError } from '@kit.BasicServicesKit'

// 提醒信息接口
export interface ReminderInfo {
  id: string           // 提醒唯一标识
  title: string        // 提醒标题
  content: string      // 提醒内容
  hour: number         // 小时 (0-23)
  minute: number       // 分钟 (0-59)
  daysOfWeek?: number[] // 重复的星期 (1-7, 1=周一)
  enabled: boolean     // 是否启用
}

// 系统提醒服务类
class SystemReminderService {
  private static instance: SystemReminderService
  // 存储提醒ID映射: 自定义ID -> 系统分配的reminderId
  private reminderIdMap: Map<string, number> = new Map()

  private constructor() {}

  public static getInstance(): SystemReminderService {
    if (!SystemReminderService.instance) {
      SystemReminderService.instance = new SystemReminderService()
    }
    return SystemReminderService.instance
  }

  // 发布闹钟提醒
  async publishAlarmReminder(info: ReminderInfo): Promise<number> {
    // 如果已存在，先取消
    if (this.reminderIdMap.has(info.id)) {
      await this.cancelReminder(info.id)
    }

    // 构建提醒请求
    const alarmReminder: reminderAgentManager.ReminderRequestAlarm = {
      reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_ALARM,
      hour: info.hour,
      minute: info.minute,
      daysOfWeek: info.daysOfWeek || [1, 2, 3, 4, 5, 6, 7],
      title: info.title,
      content: info.content,
      ringDuration: 30,
      snoozeTimes: 2,
      notificationId: this.generateNotificationId(info.id),
      slotType: 3,
    }

    const reminderId = await reminderAgentManager.publishReminder(alarmReminder)
    this.reminderIdMap.set(info.id, reminderId)
    console.info(`[SystemReminder] 提醒已发布: ${info.title}, ID: ${reminderId}`)
    return reminderId
  }


  // 发布日历提醒（指定具体日期时间）
  async publishCalendarReminder(
    id: string,
    title: string,
    content: string,
    year: number,
    month: number,
    day: number,
    hour: number,
    minute: number
  ): Promise<number> {
    // 如果已存在，先取消
    if (this.reminderIdMap.has(id)) {
      await this.cancelReminder(id)
    }

    const calendarReminder: reminderAgentManager.ReminderRequestCalendar = {
      reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_CALENDAR,
      dateTime: {
        year: year,
        month: month,
        day: day,
        hour: hour,
        minute: minute,
        second: 0
      },
      title: title,
      content: content,
      ringDuration: 30,
      snoozeTimes: 2,
      notificationId: this.generateNotificationId(id),
      slotType: 3,
    }

    const reminderId = await reminderAgentManager.publishReminder(calendarReminder)
    this.reminderIdMap.set(id, reminderId)
    console.info(`[SystemReminder] 日历提醒已发布: ${title}, ID: ${reminderId}`)
    return reminderId
  }

  // 取消提醒
  async cancelReminder(id: string): Promise<void> {
    const reminderId = this.reminderIdMap.get(id)
    if (reminderId !== undefined) {
      await reminderAgentManager.cancelReminder(reminderId)
      this.reminderIdMap.delete(id)
      console.info(`[SystemReminder] 提醒已取消: ${id}`)
    }
  }

  // 取消所有提醒
  async cancelAllReminders(): Promise<void> {
    await reminderAgentManager.cancelAllReminders()
    this.reminderIdMap.clear()
    console.info('[SystemReminder] 所有提醒已取消')
  }

  // 获取所有有效提醒
  async getValidReminders(): Promise<reminderAgentManager.ReminderRequest[]> {
    return await reminderAgentManager.getValidReminders()
  }

  // 生成通知ID
  private generateNotificationId(id: string): number {
    let hash = 0
    for (let i = 0; i < id.length; i++) {
      const char = id.charCodeAt(i)
      hash = ((hash << 5) - hash) + char
      hash = hash & hash
    }
    return Math.abs(hash) % 100000
  }

  // 根据频率获取重复的星期
  getRepeatDaysFromFrequency(frequency: string): number[] {
    if (frequency === '每天') {
      return [1, 2, 3, 4, 5, 6, 7]
    }
    return []
  }

  // 检查是否为每天重复的提醒
  isDailyReminder(frequency: string): boolean {
    return frequency === '每天'
  }
}

export const systemReminderService = SystemReminderService.getInstance()
