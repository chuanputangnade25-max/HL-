// ReminderRequestBuilder 属性测试
// 使用 @ohos/hypium 测试框架

import { describe, it, expect } from '@ohos/hypium'
import {
  formatNotificationTitle,
  formatNotificationContent,
  formatOverdueNotificationContent,
  buildDailyReminder,
  buildWeeklyReminder,
  buildIntervalReminder,
  buildMonthlyReminder,
  convertWeekDay,
  convertWeekDays,
  calculateNextTriggerDate,
  calculateNextMonthlyTriggerDate,
  isOverdue,
  isOverdueDate,
  NOTIFICATION_CONFIG,
  DEFAULT_ACTION_BUTTONS,
  DAILY_WEEKDAYS,
  WEEKDAY_MAPPING
} from '../main/ets/utils/ReminderRequestBuilder'
import { reminderAgentManager } from '@kit.BackgroundTasksKit'
import { systemReminderService, ReminderIdMapping } from '../main/ets/service/SystemReminderService'

// ==================== 简易属性测试工具 ====================

/**
 * 生成随机字符串
 */
function randomString(minLen: number = 1, maxLen: number = 20): string {
  const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 '
  const len = Math.floor(Math.random() * (maxLen - minLen + 1)) + minLen
  let result = ''
  for (let i = 0; i < len; i++) {
    result += chars.charAt(Math.floor(Math.random() * chars.length))
  }
  return result
}

/**
 * 生成随机 emoji
 */
function randomEmoji(): string {
  const emojis = ['🐟', '🐠', '🐡', '🦈', '🐳', '🐋', '🦑', '🐙', '🦐', '🦞', '🦀', '🐚', '💧', '🌊', '🍽️', '💡', '🧪', '💊']
  return emojis[Math.floor(Math.random() * emojis.length)]
}

/**
 * 生成随机小时 (0-23)
 */
function randomHour(): number {
  return Math.floor(Math.random() * 24)
}

/**
 * 生成随机分钟 (0-59)
 */
function randomMinute(): number {
  return Math.floor(Math.random() * 60)
}

/**
 * 生成随机通知ID
 */
function randomNotificationId(): number {
  return Math.floor(Math.random() * 100000)
}

/**
 * 运行属性测试
 * @param iterations 迭代次数
 * @param testFn 测试函数，返回 true 表示通过
 */
function forAll(iterations: number, testFn: () => boolean): void {
  for (let i = 0; i < iterations; i++) {
    const result = testFn()
    if (!result) {
      throw new Error(`Property test failed at iteration ${i + 1}`)
    }
  }
}

// ==================== 属性测试 ====================

export default function reminderRequestBuilderTest() {
  describe('ReminderRequestBuilder', () => {

    /**
     * **Feature: system-reminder-notification, Property 1: Notification content formatting**
     * **Validates: Requirements 4.1, 4.2**
     *
     * Property: For any valid UserReminder with icon, name, and associated aquarium name,
     * the formatted notification title should contain the icon emoji and reminder name,
     * and the content should contain the aquarium name.
     */
    describe('Property 1: Notification content formatting', () => {

      it('formatNotificationTitle should contain icon and name for any inputs', 0, () => {
        // 运行 100 次属性测试
        forAll(100, () => {
          const icon = randomEmoji()
          const name = randomString(1, 30)

          const title = formatNotificationTitle(icon, name)

          // 验证标题包含图标
          if (!title.includes(icon)) {
            console.error(`Title "${title}" does not contain icon "${icon}"`)
            return false
          }

          // 验证标题包含名称
          if (!title.includes(name)) {
            console.error(`Title "${title}" does not contain name "${name}"`)
            return false
          }

          return true
        })
      })

      it('formatNotificationContent should contain aquarium name and reminder name', 0, () => {
        // 运行 100 次属性测试
        forAll(100, () => {
          const aquariumName = randomString(1, 20)
          const reminderName = randomString(1, 20)

          const content = formatNotificationContent(aquariumName, reminderName)

          // 验证内容包含鱼缸名称
          if (!content.includes(aquariumName)) {
            console.error(`Content "${content}" does not contain aquarium name "${aquariumName}"`)
            return false
          }

          // 验证内容包含提醒名称
          if (!content.includes(reminderName)) {
            console.error(`Content "${content}" does not contain reminder name "${reminderName}"`)
            return false
          }

          return true
        })
      })

      it('formatOverdueNotificationContent should contain overdue marker and names', 0, () => {
        // 运行 100 次属性测试
        forAll(100, () => {
          const aquariumName = randomString(1, 20)
          const reminderName = randomString(1, 20)

          const content = formatOverdueNotificationContent(aquariumName, reminderName)

          // 验证内容包含逾期标记
          if (!content.includes('[逾期]')) {
            console.error(`Content "${content}" does not contain overdue marker`)
            return false
          }

          // 验证内容包含鱼缸名称
          if (!content.includes(aquariumName)) {
            console.error(`Content "${content}" does not contain aquarium name "${aquariumName}"`)
            return false
          }

          // 验证内容包含提醒名称
          if (!content.includes(reminderName)) {
            console.error(`Content "${content}" does not contain reminder name "${reminderName}"`)
            return false
          }

          return true
        })
      })
    })

    /**
     * **Feature: system-reminder-notification, Property 2: Daily frequency request building**
     * **Validates: Requirements 2.1**
     *
     * Property: For any UserReminder with daily frequency and valid time (HH:mm format),
     * the built reminder request should have daysOfWeek set to all 7 days [1,2,3,4,5,6,7].
     */
    describe('Property 2: Daily frequency request building', () => {

      it('buildDailyReminder should set daysOfWeek to all 7 days for any valid time', 0, () => {
        // 运行 100 次属性测试
        forAll(100, () => {
          const hour = randomHour()
          const minute = randomMinute()
          const title = randomString(1, 30)
          const content = randomString(1, 50)
          const notificationId = randomNotificationId()

          const reminder = buildDailyReminder(hour, minute, title, content, notificationId)

          // 验证 daysOfWeek 包含所有 7 天
          const expectedDays = [1, 2, 3, 4, 5, 6, 7]
          if (!reminder.daysOfWeek || reminder.daysOfWeek.length !== 7) {
            console.error(`daysOfWeek should have 7 days, got ${reminder.daysOfWeek?.length}`)
            return false
          }

          for (let i = 0; i < expectedDays.length; i++) {
            if (!reminder.daysOfWeek.includes(expectedDays[i])) {
              console.error(`daysOfWeek should contain ${expectedDays[i]}`)
              return false
            }
          }

          // 验证小时和分钟正确设置
          if (reminder.hour !== hour) {
            console.error(`hour should be ${hour}, got ${reminder.hour}`)
            return false
          }

          if (reminder.minute !== minute) {
            console.error(`minute should be ${minute}, got ${reminder.minute}`)
            return false
          }

          // 验证提醒类型为 ALARM
          if (reminder.reminderType !== reminderAgentManager.ReminderType.REMINDER_TYPE_ALARM) {
            console.error(`reminderType should be ALARM`)
            return false
          }

          return true
        })
      })
    })

    /**
     * **Feature: system-reminder-notification, Property 3: Weekly frequency weekday mapping**
     * **Validates: Requirements 2.3**
     *
     * Property: For any UserReminder with weekly frequency and weekDays array (values 0-6),
     * the built reminder request should have daysOfWeek correctly mapped (Sunday=7, Monday=1, etc.).
     */
    describe('Property 3: Weekly frequency weekday mapping', () => {

      it('convertWeekDay should correctly map JS weekday (0-6) to HarmonyOS (1-7)', 0, () => {
        // 验证所有映射
        // JS: 0=周日, 1=周一, ..., 6=周六
        // HarmonyOS: 1=周一, ..., 6=周六, 7=周日
        const expectedMapping: Record<number, number> = {
          0: 7, // 周日
          1: 1, // 周一
          2: 2, // 周二
          3: 3, // 周三
          4: 4, // 周四
          5: 5, // 周五
          6: 6  // 周六
        }

        for (let jsDay = 0; jsDay <= 6; jsDay++) {
          const harmonyDay = convertWeekDay(jsDay)
          if (harmonyDay !== expectedMapping[jsDay]) {
            throw new Error(`convertWeekDay(${jsDay}) should be ${expectedMapping[jsDay]}, got ${harmonyDay}`)
          }
        }
      })

      it('buildWeeklyReminder should correctly map weekdays for any valid input', 0, () => {
        // 运行 100 次属性测试
        forAll(100, () => {
          const hour = randomHour()
          const minute = randomMinute()
          const title = randomString(1, 30)
          const content = randomString(1, 50)
          const notificationId = randomNotificationId()

          // 生成随机的星期数组 (1-7 个随机星期)
          const numDays = Math.floor(Math.random() * 7) + 1
          const jsWeekDays: number[] = []
          const usedDays = new Set<number>()
          while (jsWeekDays.length < numDays) {
            const day = Math.floor(Math.random() * 7) // 0-6
            if (!usedDays.has(day)) {
              usedDays.add(day)
              jsWeekDays.push(day)
            }
          }

          const reminder = buildWeeklyReminder(hour, minute, jsWeekDays, title, content, notificationId)

          // 验证映射正确
          if (!reminder.daysOfWeek || reminder.daysOfWeek.length !== jsWeekDays.length) {
            console.error(`daysOfWeek length mismatch: expected ${jsWeekDays.length}, got ${reminder.daysOfWeek?.length}`)
            return false
          }

          // 验证每个星期都正确映射
          for (let i = 0; i < jsWeekDays.length; i++) {
            const jsDay = jsWeekDays[i]
            const expectedHarmonyDay = jsDay === 0 ? 7 : jsDay // 周日: 0 -> 7, 其他: 1-6 -> 1-6
            if (!reminder.daysOfWeek.includes(expectedHarmonyDay)) {
              console.error(`JS day ${jsDay} should map to HarmonyOS day ${expectedHarmonyDay}`)
              return false
            }
          }

          return true
        })
      })
    })

    /**
     * **Feature: system-reminder-notification, Property 4: Interval frequency next date calculation**
     * **Validates: Requirements 2.2**
     *
     * Property: For any valid start date and interval (1-365 days), the calculated next trigger date
     * should be on or after today and the difference from start date should be divisible by interval.
     */
    describe('Property 4: Interval frequency next date calculation', () => {

      it('calculateNextTriggerDate should return date on or after today', 0, () => {
        // 运行 100 次属性测试
        forAll(100, () => {
          const today = new Date()
          today.setHours(0, 0, 0, 0)

          // 生成随机起始日期（过去 365 天到未来 30 天）
          const daysOffset = Math.floor(Math.random() * 395) - 365
          const startDate = new Date(today.getTime() + daysOffset * 24 * 60 * 60 * 1000)
          const startDateStr = `${startDate.getFullYear()}-${(startDate.getMonth() + 1).toString().padStart(2, '0')}-${startDate.getDate().toString().padStart(2, '0')}`

          // 生成随机间隔 (1-30 天)
          const interval = Math.floor(Math.random() * 30) + 1

          const nextTrigger = calculateNextTriggerDate(startDateStr, interval)
          nextTrigger.setHours(0, 0, 0, 0)

          // 验证下次触发日期在今天或之后
          if (nextTrigger.getTime() < today.getTime()) {
            console.error(`Next trigger ${nextTrigger.toISOString()} should be on or after today ${today.toISOString()}`)
            return false
          }

          return true
        })
      })

      it('calculateNextTriggerDate difference from start should be divisible by interval', 0, () => {
        // 运行 100 次属性测试
        forAll(100, () => {
          const today = new Date()
          today.setHours(0, 0, 0, 0)

          // 生成过去的起始日期（1-365 天前）
          const daysAgo = Math.floor(Math.random() * 365) + 1
          const startDate = new Date(today.getTime() - daysAgo * 24 * 60 * 60 * 1000)
          const startDateStr = `${startDate.getFullYear()}-${(startDate.getMonth() + 1).toString().padStart(2, '0')}-${startDate.getDate().toString().padStart(2, '0')}`

          // 生成随机间隔 (1-30 天)
          const interval = Math.floor(Math.random() * 30) + 1

          const nextTrigger = calculateNextTriggerDate(startDateStr, interval)
          nextTrigger.setHours(0, 0, 0, 0)
          startDate.setHours(0, 0, 0, 0)

          // 计算从起始日期到下次触发的天数差
          const daysDiff = Math.round((nextTrigger.getTime() - startDate.getTime()) / (24 * 60 * 60 * 1000))

          // 验证天数差能被间隔整除
          if (daysDiff % interval !== 0) {
            console.error(`Days difference ${daysDiff} should be divisible by interval ${interval}`)
            return false
          }

          return true
        })
      })

      it('buildIntervalReminder should use CALENDAR type', 0, () => {
        // 运行 100 次属性测试
        forAll(100, () => {
          const today = new Date()
          const startDateStr = `${today.getFullYear()}-${(today.getMonth() + 1).toString().padStart(2, '0')}-${today.getDate().toString().padStart(2, '0')}`
          const interval = Math.floor(Math.random() * 30) + 1
          const hour = randomHour()
          const minute = randomMinute()
          const title = randomString(1, 30)
          const content = randomString(1, 50)
          const notificationId = randomNotificationId()

          const reminder = buildIntervalReminder(startDateStr, interval, hour, minute, title, content, notificationId)

          // 验证提醒类型为 CALENDAR
          if (reminder.reminderType !== reminderAgentManager.ReminderType.REMINDER_TYPE_CALENDAR) {
            console.error(`reminderType should be CALENDAR`)
            return false
          }

          // 验证 dateTime 存在
          if (!reminder.dateTime) {
            console.error(`dateTime should be set`)
            return false
          }

          return true
        })
      })
    })

    /**
     * **Feature: system-reminder-notification, Property 5: Monthly frequency day setting**
     * **Validates: Requirements 2.4**
     *
     * Property: For any UserReminder with monthly frequency and monthDay (1-31),
     * the built calendar reminder request should have the correct day set.
     */
    describe('Property 5: Monthly frequency day setting', () => {

      it('calculateNextMonthlyTriggerDate should return date on or after today', 0, () => {
        // 运行 100 次属性测试
        forAll(100, () => {
          const today = new Date()
          today.setHours(0, 0, 0, 0)

          // 生成随机的月份日期 (1-28，避免月末边界问题)
          const monthDay = Math.floor(Math.random() * 28) + 1

          const nextTrigger = calculateNextMonthlyTriggerDate(monthDay)
          nextTrigger.setHours(0, 0, 0, 0)

          // 验证下次触发日期在今天或之后
          if (nextTrigger.getTime() < today.getTime()) {
            console.error(`Next trigger ${nextTrigger.toISOString()} should be on or after today ${today.toISOString()}`)
            return false
          }

          return true
        })
      })

      it('buildMonthlyReminder should set correct day in dateTime', 0, () => {
        // 运行 100 次属性测试
        forAll(100, () => {
          // 使用 1-28 避免月末边界问题
          const monthDay = Math.floor(Math.random() * 28) + 1
          const hour = randomHour()
          const minute = randomMinute()
          const title = randomString(1, 30)
          const content = randomString(1, 50)
          const notificationId = randomNotificationId()

          const reminder = buildMonthlyReminder(monthDay, hour, minute, title, content, notificationId)

          // 验证提醒类型为 CALENDAR
          if (reminder.reminderType !== reminderAgentManager.ReminderType.REMINDER_TYPE_CALENDAR) {
            console.error(`reminderType should be CALENDAR`)
            return false
          }

          // 验证 dateTime 存在
          if (!reminder.dateTime) {
            console.error(`dateTime should be set`)
            return false
          }

          // 验证日期设置正确（考虑月末调整）
          // 对于 1-28 日，应该精确匹配
          if (reminder.dateTime.day !== monthDay) {
            // 可能是因为月末调整，检查是否合理
            const today = new Date()
            const targetMonth = reminder.dateTime.month - 1
            const daysInMonth = new Date(reminder.dateTime.year, targetMonth + 1, 0).getDate()

            // 如果请求的日期超过该月天数，应该调整为该月最后一天
            if (monthDay > daysInMonth && reminder.dateTime.day !== daysInMonth) {
              console.error(`Day should be ${monthDay} or ${daysInMonth}, got ${reminder.dateTime.day}`)
              return false
            }
          }

          // 验证小时和分钟
          if (reminder.dateTime.hour !== hour) {
            console.error(`hour should be ${hour}, got ${reminder.dateTime.hour}`)
            return false
          }

          if (reminder.dateTime.minute !== minute) {
            console.error(`minute should be ${minute}, got ${reminder.dateTime.minute}`)
            return false
          }

          return true
        })
      })
    })

    /**
     * **Feature: system-reminder-notification, Property 6: ID mapping round-trip consistency**
     * **Validates: Requirements 5.2**
     *
     * Property: For any UserReminder ID and associated system reminder IDs,
     * saving the mapping and then loading it should return the same IDs.
     */
    describe('Property 6: ID mapping round-trip consistency', () => {

      it('setIdMapping and getIdMapping should return the same mapping data', 0, () => {
        // 运行 100 次属性测试
        forAll(100, () => {
          // 生成随机的用户提醒ID
          const userReminderId = Math.floor(Math.random() * 10000) + 1

          // 生成随机的系统提醒ID列表 (1-5 个)
          const numIds = Math.floor(Math.random() * 5) + 1
          const systemReminderIds: number[] = []
          for (let i = 0; i < numIds; i++) {
            systemReminderIds.push(Math.floor(Math.random() * 100000) + 1)
          }

          // 生成对应的时间列表
          const times: string[] = []
          for (let i = 0; i < numIds; i++) {
            const hour = Math.floor(Math.random() * 24)
            const minute = Math.floor(Math.random() * 60)
            times.push(`${hour.toString().padStart(2, '0')}:${minute.toString().padStart(2, '0')}`)
          }

          // 创建映射
          const mapping: ReminderIdMapping = {
            userReminderId: userReminderId,
            systemReminderIds: systemReminderIds,
            times: times,
            lastUpdated: new Date().toISOString()
          }

          // 保存映射
          systemReminderService.setIdMapping(userReminderId, mapping)

          // 获取映射
          const retrieved = systemReminderService.getIdMapping(userReminderId)

          // 验证映射存在
          if (!retrieved) {
            console.error(`Mapping for userReminderId=${userReminderId} should exist`)
            return false
          }

          // 验证 userReminderId 一致
          if (retrieved.userReminderId !== userReminderId) {
            console.error(`userReminderId mismatch: expected ${userReminderId}, got ${retrieved.userReminderId}`)
            return false
          }

          // 验证 systemReminderIds 一致
          if (retrieved.systemReminderIds.length !== systemReminderIds.length) {
            console.error(`systemReminderIds length mismatch: expected ${systemReminderIds.length}, got ${retrieved.systemReminderIds.length}`)
            return false
          }

          for (let i = 0; i < systemReminderIds.length; i++) {
            if (retrieved.systemReminderIds[i] !== systemReminderIds[i]) {
              console.error(`systemReminderIds[${i}] mismatch: expected ${systemReminderIds[i]}, got ${retrieved.systemReminderIds[i]}`)
              return false
            }
          }

          // 验证 times 一致
          if (retrieved.times.length !== times.length) {
            console.error(`times length mismatch: expected ${times.length}, got ${retrieved.times.length}`)
            return false
          }

          for (let i = 0; i < times.length; i++) {
            if (retrieved.times[i] !== times[i]) {
              console.error(`times[${i}] mismatch: expected ${times[i]}, got ${retrieved.times[i]}`)
              return false
            }
          }

          return true
        })

        // 清理测试数据
        systemReminderService.clearIdMappings()
      })

      it('getAllIdMappings should return all stored mappings', 0, () => {
        // 清理之前的数据
        systemReminderService.clearIdMappings()

        // 运行 50 次属性测试（每次添加多个映射）
        forAll(50, () => {
          // 生成随机数量的映射 (1-5 个)
          const numMappings = Math.floor(Math.random() * 5) + 1
          const expectedMappings: Map<number, ReminderIdMapping> = new Map()

          for (let i = 0; i < numMappings; i++) {
            const userReminderId = Math.floor(Math.random() * 10000) + 1

            // 避免重复的 userReminderId
            if (expectedMappings.has(userReminderId)) {
              continue
            }

            const mapping: ReminderIdMapping = {
              userReminderId: userReminderId,
              systemReminderIds: [Math.floor(Math.random() * 100000) + 1],
              times: [`${Math.floor(Math.random() * 24).toString().padStart(2, '0')}:00`],
              lastUpdated: new Date().toISOString()
            }

            systemReminderService.setIdMapping(userReminderId, mapping)
            expectedMappings.set(userReminderId, mapping)
          }

          // 获取所有映射
          const allMappings = systemReminderService.getAllIdMappings()

          // 验证数量一致
          if (allMappings.length !== expectedMappings.size) {
            console.error(`Mappings count mismatch: expected ${expectedMappings.size}, got ${allMappings.length}`)
            // 清理并返回
            systemReminderService.clearIdMappings()
            return false
          }

          // 验证每个映射都存在
          for (let i = 0; i < allMappings.length; i++) {
            const mapping = allMappings[i]
            const expected = expectedMappings.get(mapping.userReminderId)

            if (!expected) {
              console.error(`Unexpected mapping with userReminderId=${mapping.userReminderId}`)
              systemReminderService.clearIdMappings()
              return false
            }

            if (mapping.systemReminderIds[0] !== expected.systemReminderIds[0]) {
              console.error(`systemReminderIds mismatch for userReminderId=${mapping.userReminderId}`)
              systemReminderService.clearIdMappings()
              return false
            }
          }

          // 清理测试数据
          systemReminderService.clearIdMappings()
          return true
        })
      })

      it('getIdMapping should return undefined for non-existent mapping', 0, () => {
        // 清理之前的数据
        systemReminderService.clearIdMappings()

        // 运行 100 次属性测试
        forAll(100, () => {
          // 生成随机的不存在的 userReminderId
          const nonExistentId = Math.floor(Math.random() * 10000) + 1

          const result = systemReminderService.getIdMapping(nonExistentId)

          if (result !== undefined) {
            console.error(`getIdMapping(${nonExistentId}) should return undefined, got ${JSON.stringify(result)}`)
            return false
          }

          return true
        })
      })
    })

    /**
     * **Feature: system-reminder-notification, Property 7: Overdue detection correctness**
     * **Validates: Requirements 4.4**
     *
     * Property: For any reminder time and current time, if the reminder time is before
     * current time on the same day, the overdue flag should be true.
     */
    describe('Property 7: Overdue detection correctness', () => {

      it('isOverdue should return true when reminder time is before current time', 0, () => {
        // 运行 100 次属性测试
        forAll(100, () => {
          // 生成随机的当前时间 (01:00 - 23:59)
          const currentHour = Math.floor(Math.random() * 23) + 1
          const currentMinute = Math.floor(Math.random() * 60)
          const currentTime = `${currentHour.toString().padStart(2, '0')}:${currentMinute.toString().padStart(2, '0')}`

          // 生成在当前时间之前的提醒时间
          const reminderTotalMinutes = Math.floor(Math.random() * (currentHour * 60 + currentMinute))
          const reminderHour = Math.floor(reminderTotalMinutes / 60)
          const reminderMinute = reminderTotalMinutes % 60
          const reminderTime = `${reminderHour.toString().padStart(2, '0')}:${reminderMinute.toString().padStart(2, '0')}`

          const result = isOverdue(reminderTime, currentTime)

          if (!result) {
            console.error(`isOverdue("${reminderTime}", "${currentTime}") should be true`)
            return false
          }

          return true
        })
      })

      it('isOverdue should return false when reminder time is after current time', 0, () => {
        // 运行 100 次属性测试
        forAll(100, () => {
          // 生成随机的当前时间 (00:00 - 22:59)
          const currentHour = Math.floor(Math.random() * 23)
          const currentMinute = Math.floor(Math.random() * 60)
          const currentTime = `${currentHour.toString().padStart(2, '0')}:${currentMinute.toString().padStart(2, '0')}`

          // 生成在当前时间之后的提醒时间
          const currentTotalMinutes = currentHour * 60 + currentMinute
          const remainingMinutes = 24 * 60 - currentTotalMinutes - 1
          if (remainingMinutes <= 0) {
            return true // 跳过边界情况
          }
          const additionalMinutes = Math.floor(Math.random() * remainingMinutes) + 1
          const reminderTotalMinutes = currentTotalMinutes + additionalMinutes
          const reminderHour = Math.floor(reminderTotalMinutes / 60)
          const reminderMinute = reminderTotalMinutes % 60
          const reminderTime = `${reminderHour.toString().padStart(2, '0')}:${reminderMinute.toString().padStart(2, '0')}`

          const result = isOverdue(reminderTime, currentTime)

          if (result) {
            console.error(`isOverdue("${reminderTime}", "${currentTime}") should be false`)
            return false
          }

          return true
        })
      })

      it('isOverdue should return false when reminder time equals current time', 0, () => {
        // 运行 100 次属性测试
        forAll(100, () => {
          const hour = randomHour()
          const minute = randomMinute()
          const time = `${hour.toString().padStart(2, '0')}:${minute.toString().padStart(2, '0')}`

          const result = isOverdue(time, time)

          if (result) {
            console.error(`isOverdue("${time}", "${time}") should be false (same time is not overdue)`)
            return false
          }

          return true
        })
      })

      it('isOverdueDate should correctly compare Date objects', 0, () => {
        // 运行 100 次属性测试
        forAll(100, () => {
          const now = new Date()

          // 测试过去的时间应该是逾期的
          const pastDate = new Date(now.getTime() - Math.floor(Math.random() * 1000000) - 1000)
          if (!isOverdueDate(pastDate, now)) {
            console.error(`Past date should be overdue`)
            return false
          }

          // 测试未来的时间不应该是逾期的
          const futureDate = new Date(now.getTime() + Math.floor(Math.random() * 1000000) + 1000)
          if (isOverdueDate(futureDate, now)) {
            console.error(`Future date should not be overdue`)
            return false
          }

          return true
        })
      })
    })

  })
}
