// 系统提醒服务 - 使用 reminderAgentManager 实现后台提醒
// Requirements: 5.1, 5.2, 5.3, 5.4

import { reminderAgentManager } from '@kit.BackgroundTasksKit'
import { wantAgent, WantAgent, Want } from '@kit.AbilityKit'
import { BusinessError } from '@kit.BasicServicesKit'
import { preferences } from '@kit.ArkData'
import { common, abilityAccessCtrl, Permissions } from '@kit.AbilityKit'
import { UserReminder } from '../model/ReminderModel'
import {
  formatNotificationTitle,
  formatNotificationContent,
  buildDailyReminder,
  buildWeeklyReminder,
  buildIntervalReminder,
  buildMonthlyReminder,
  DEFAULT_ACTION_BUTTONS
} from '../utils/ReminderRequestBuilder'

// ==================== 错误类型定义 (Requirements: 5.3) ====================

/**
 * 系统提醒错误类型
 */
export enum ReminderErrorType {
  /** 权限未授予 */
  PERMISSION_DENIED = 'PERMISSION_DENIED',
  /** 超出系统限制 */
  LIMIT_EXCEEDED = 'LIMIT_EXCEEDED',
  /** 发布失败 */
  PUBLISH_FAILED = 'PUBLISH_FAILED',
  /** 取消失败 */
  CANCEL_FAILED = 'CANCEL_FAILED',
  /** 存储失败 */
  STORAGE_FAILED = 'STORAGE_FAILED',
  /** 未知错误 */
  UNKNOWN = 'UNKNOWN'
}

/**
 * 系统提醒错误信息
 */
export interface ReminderError {
  type: ReminderErrorType
  code: number
  message: string
  details?: string
}

/**
 * 发布结果
 */
export interface PublishResult {
  success: boolean
  systemReminderIds: number[]
  errors: ReminderError[]
}

/**
 * 错误详情
 */
interface ErrorDetails {
  time?: string
  reminderName?: string
}

/**
 * 旧版闹钟提醒信息接口
 */
export interface LegacyAlarmReminderInfo {
  id: string
  title: string
  content: string
  hour: number
  minute: number
  daysOfWeek?: number[]
  enabled: boolean
}

// ==================== 接口定义 ====================

/**
 * 系统提醒ID映射接口
 * 用于存储用户提醒ID与系统提醒ID的对应关系
 * Requirements: 5.1
 */
export interface ReminderIdMapping {
  /** App 内用户提醒ID */
  userReminderId: number
  /** 系统提醒ID列表（每个时间点一个） */
  systemReminderIds: number[]
  /** 对应的时间点列表 */
  times: string[]
  /** 最后更新时间 */
  lastUpdated: string
}

/**
 * 用于持久化存储的映射数据
 */
interface ReminderIdMappingData {
  userReminderId: number
  systemReminderIds: number[]
  times: string[]
  lastUpdated: string
}

/**
 * 存储结构
 */
interface SystemReminderStorageSchema {
  version: number
  mappings: ReminderIdMappingData[]
}

/**
 * 提醒限制检查结果
 */
export interface ReminderLimitCheckResult {
  withinLimit: boolean
  currentCount: number
  maxLimit: number
}

// ==================== 常量定义 ====================

/** 存储名称 */
const STORE_NAME = 'system_reminder_mappings'
/** 存储键 - 映射数据 */
const KEY_MAPPINGS = 'id_mappings'
/** 存储键 - 数据版本 */
const KEY_VERSION = 'data_version'
/** 当前数据版本 */
const DATA_VERSION = 1
/** 权限名称 */
const REMINDER_PERMISSION: Permissions = 'ohos.permission.PUBLISH_AGENT_REMINDER'
/** 系统提醒数量限制 (Requirements: 5.4) */
const MAX_REMINDERS_LIMIT = 30
/** 日志标签 */
const LOG_TAG = '[SystemReminderService]'

// ==================== 服务类 ====================

/**
 * 系统提醒服务类
 * 封装 HarmonyOS reminderAgentManager API
 * Requirements: 5.1
 */
class SystemReminderService {
  private static instance: SystemReminderService

  /** ID 映射存储 Map<userReminderId, ReminderIdMapping> */
  private idMappings: Map<number, ReminderIdMapping> = new Map()

  /** 持久化存储 */
  private dataStore: preferences.Preferences | null = null

  /** 是否已初始化 */
  private isInitialized: boolean = false

  /** 应用上下文 */
  private context: common.UIAbilityContext | null = null

  /** 下一个通知ID（用于生成唯一的 notificationId） */
  private nextNotificationId: number = 1000

  /** 最后一次错误 (Requirements: 5.3) */
  private lastError: ReminderError | null = null

  /** 错误监听器列表 */
  private errorListeners: ((error: ReminderError) => void)[] = []

  private constructor() {}

  /**
   * 获取单例实例
   * Requirements: 5.1
   */
  public static getInstance(): SystemReminderService {
    if (!SystemReminderService.instance) {
      SystemReminderService.instance = new SystemReminderService()
    }
    return SystemReminderService.instance
  }

  /**
   * 初始化服务
   * @param context - 应用上下文
   */
  public async init(context: common.UIAbilityContext): Promise<void> {
    if (this.isInitialized) {
      return
    }

    this.context = context

    try {
      this.dataStore = await preferences.getPreferences(context, STORE_NAME)
      await this.loadIdMappings()
      this.isInitialized = true
      console.info(`${LOG_TAG} Service initialized`)
    } catch (err) {
      const error = this.createError(ReminderErrorType.STORAGE_FAILED, -1, 'Failed to init service', err)
      this.logError(error)
    }
  }

  // ==================== 错误处理方法 (Requirements: 5.3) ====================

  /**
   * 创建错误对象
   */
  private createError(type: ReminderErrorType, code: number, message: string, details?: object): ReminderError {
    return {
      type,
      code,
      message,
      details: details ? JSON.stringify(details) : undefined
    }
  }

  /**
   * 记录错误日志 (Requirements: 5.3)
   */
  private logError(error: ReminderError): void {
    this.lastError = error
    console.error(`${LOG_TAG} Error [${error.type}] code=${error.code}: ${error.message}`, error.details || '')

    // 通知错误监听器
    this.errorListeners.forEach(listener => {
      try {
        listener(error)
      } catch (e) {
        console.error(`${LOG_TAG} Error listener threw exception`, e)
      }
    })
  }

  /**
   * 获取最后一次错误
   */
  public getLastError(): ReminderError | null {
    return this.lastError
  }

  /**
   * 添加错误监听器
   */
  public addErrorListener(listener: (error: ReminderError) => void): void {
    this.errorListeners.push(listener)
  }

  /**
   * 移除错误监听器
   */
  public removeErrorListener(listener: (error: ReminderError) => void): void {
    const index = this.errorListeners.indexOf(listener)
    if (index >= 0) {
      this.errorListeners.splice(index, 1)
    }
  }

  /**
   * 检查是否超出系统限制 (Requirements: 5.4)
   */
  public async checkReminderLimit(): Promise<ReminderLimitCheckResult> {
    try {
      const validReminders = await this.getValidReminders()
      const currentCount = validReminders.length
      const result: ReminderLimitCheckResult = {
        withinLimit: currentCount < MAX_REMINDERS_LIMIT,
        currentCount: currentCount,
        maxLimit: MAX_REMINDERS_LIMIT
      }
      return result
    } catch (err) {
      console.error(`${LOG_TAG} Failed to check reminder limit`, err)
      const defaultResult: ReminderLimitCheckResult = {
        withinLimit: true, // 默认允许，避免阻塞用户
        currentCount: 0,
        maxLimit: MAX_REMINDERS_LIMIT
      }
      return defaultResult
    }
  }

  /**
   * 获取 ID 映射
   * Requirements: 5.2
   * @param userReminderId - 用户提醒ID
   * @returns 映射数据或 undefined
   */
  public getIdMapping(userReminderId: number): ReminderIdMapping | undefined {
    return this.idMappings.get(userReminderId)
  }

  /**
   * 获取所有 ID 映射
   * @returns 所有映射数据的数组
   */
  public getAllIdMappings(): ReminderIdMapping[] {
    const result: ReminderIdMapping[] = []
    this.idMappings.forEach((mapping: ReminderIdMapping) => {
      result.push(mapping)
    })
    return result
  }


  // ==================== ID 映射存储方法 ====================

  /**
   * 保存 ID 映射到 preferences
   * Requirements: 5.2
   */
  public async saveIdMappings(): Promise<void> {
    if (!this.dataStore) {
      console.warn(`${LOG_TAG} saveIdMappings: dataStore not initialized`)
      return
    }

    try {
      const mappingsData: ReminderIdMappingData[] = []
      this.idMappings.forEach((mapping: ReminderIdMapping) => {
        mappingsData.push({
          userReminderId: mapping.userReminderId,
          systemReminderIds: mapping.systemReminderIds,
          times: mapping.times,
          lastUpdated: mapping.lastUpdated
        })
      })

      await this.dataStore.put(KEY_MAPPINGS, JSON.stringify(mappingsData))
      await this.dataStore.put(KEY_VERSION, DATA_VERSION)
      await this.dataStore.flush()

      console.info(`${LOG_TAG} Saved ${mappingsData.length} ID mappings`)
    } catch (err) {
      const error = this.createError(ReminderErrorType.STORAGE_FAILED, -1, 'Failed to save ID mappings', err as object)
      this.logError(error)
    }
  }

  /**
   * 从 preferences 加载 ID 映射
   * Requirements: 5.2
   */
  public async loadIdMappings(): Promise<void> {
    if (!this.dataStore) {
      console.warn(`${LOG_TAG} loadIdMappings: dataStore not initialized`)
      return
    }

    try {
      const mappingsJson = await this.dataStore.get(KEY_MAPPINGS, '') as string

      if (mappingsJson && mappingsJson.length > 0) {
        const mappingsData = JSON.parse(mappingsJson) as ReminderIdMappingData[]

        this.idMappings.clear()
        for (let i = 0; i < mappingsData.length; i++) {
          const data = mappingsData[i]
          this.idMappings.set(data.userReminderId, {
            userReminderId: data.userReminderId,
            systemReminderIds: data.systemReminderIds,
            times: data.times,
            lastUpdated: data.lastUpdated
          })

          // 更新 nextNotificationId
          for (let j = 0; j < data.systemReminderIds.length; j++) {
            if (data.systemReminderIds[j] >= this.nextNotificationId) {
              this.nextNotificationId = data.systemReminderIds[j] + 1
            }
          }
        }

        console.info(`${LOG_TAG} Loaded ${this.idMappings.size} ID mappings`)
      }
    } catch (err) {
      const error = this.createError(ReminderErrorType.STORAGE_FAILED, -1, 'Failed to load ID mappings', err as object)
      this.logError(error)
    }
  }

  /**
   * 设置 ID 映射（用于测试）
   * @param userReminderId - 用户提醒ID
   * @param mapping - 映射数据
   */
  public setIdMapping(userReminderId: number, mapping: ReminderIdMapping): void {
    this.idMappings.set(userReminderId, mapping)
  }

  /**
   * 清除所有 ID 映射（用于测试）
   */
  public clearIdMappings(): void {
    this.idMappings.clear()
  }

  // ==================== WantAgent 构建 ====================

  /**
   * 构建 WantAgent（点击通知打开 App）
   * Requirements: 1.3
   * @returns WantAgent 对象
   */
  private async buildWantAgent(): Promise<WantAgent> {
    const want: Want = {
      bundleName: 'com.example.fishkeeper',
      abilityName: 'EntryAbility'
    }
    const wantAgentInfo: wantAgent.WantAgentInfo = {
      wants: [want],
      actionType: wantAgent.OperationType.START_ABILITY,
      requestCode: 0,
      wantAgentFlags: [wantAgent.WantAgentFlags.UPDATE_PRESENT_FLAG]
    }

    return await wantAgent.getWantAgent(wantAgentInfo)
  }

  /**
   * 生成唯一的通知ID
   * @returns 通知ID
   */
  private generateNotificationId(): number {
    return this.nextNotificationId++
  }


  // ==================== 发布提醒方法 ====================

  /**
   * 发布提醒（为每个时间点创建系统提醒）
   * Requirements: 1.1, 1.2, 5.3, 5.4
   * @param reminder - 用户提醒配置
   * @param aquariumName - 鱼缸名称
   * @returns 系统提醒ID列表
   */
  public async publishReminder(reminder: UserReminder, aquariumName: string): Promise<number[]> {
    // 检查权限 (Requirements: 5.3)
    const hasPermission = await this.checkPermission()
    if (!hasPermission) {
      const error = this.createError(
        ReminderErrorType.PERMISSION_DENIED,
        -1,
        '没有发布提醒的权限，请在设置中授权'
      )
      this.logError(error)
      return []
    }

    // 检查系统限制 (Requirements: 5.4)
    const limitCheck = await this.checkReminderLimit()
    if (!limitCheck.withinLimit) {
      const error = this.createError(
        ReminderErrorType.LIMIT_EXCEEDED,
        -1,
        `已达到系统提醒数量上限 (${limitCheck.currentCount}/${limitCheck.maxLimit})，请删除一些提醒后重试`
      )
      this.logError(error)
      return []
    }

    // 如果已存在映射，先取消旧的提醒
    const existingMapping = this.idMappings.get(reminder.id)
    if (existingMapping) {
      await this.cancelReminderByMapping(existingMapping)
    }

    const systemReminderIds: number[] = []
    const times: string[] = []
    const errors: ReminderError[] = []

    // 为每个时间点创建系统提醒
    for (let i = 0; i < reminder.times.length; i++) {
      const time = reminder.times[i]
      const timeParts = time.split(':')
      const hour = parseInt(timeParts[0])
      const minute = parseInt(timeParts[1])

      const title = formatNotificationTitle(reminder.icon, reminder.name)
      const content = formatNotificationContent(aquariumName, reminder.name)
      const notificationId = this.generateNotificationId()

      try {
        let reminderRequest: reminderAgentManager.ReminderRequestAlarm | reminderAgentManager.ReminderRequestCalendar

        // 根据频率类型构建不同的提醒请求
        switch (reminder.frequencyRule.type) {
          case 'daily':
            reminderRequest = buildDailyReminder(hour, minute, title, content, notificationId)
            break

          case 'weekly':
            reminderRequest = buildWeeklyReminder(
              hour, minute, reminder.frequencyRule.weekDays,
              title, content, notificationId
            )
            break

          case 'interval':
            reminderRequest = buildIntervalReminder(
              reminder.frequencyRule.startDate,
              reminder.frequencyRule.interval,
              hour, minute, title, content, notificationId
            )
            break

          case 'monthly':
            reminderRequest = buildMonthlyReminder(
              reminder.frequencyRule.monthDay,
              hour, minute, title, content, notificationId
            )
            break

          default:
            reminderRequest = buildDailyReminder(hour, minute, title, content, notificationId)
        }

        // 发布提醒
        const systemReminderId = await reminderAgentManager.publishReminder(reminderRequest)
        systemReminderIds.push(systemReminderId)
        times.push(time)

        console.info(`${LOG_TAG} Published reminder: ${title} at ${time}, systemId=${systemReminderId}`)
      } catch (err) {
        const businessError = err as BusinessError
        // Requirements: 5.3 - 记录错误但继续处理其他时间点
        const errorDetails: ErrorDetails = {
          time: time,
          reminderName: reminder.name
        }
        const error = this.createError(
          ReminderErrorType.PUBLISH_FAILED,
          businessError.code,
          `发布提醒失败 (${time}): ${businessError.message}`,
          errorDetails
        )
        this.logError(error)
        errors.push(error)
      }
    }

    // 保存 ID 映射
    if (systemReminderIds.length > 0) {
      const mapping: ReminderIdMapping = {
        userReminderId: reminder.id,
        systemReminderIds: systemReminderIds,
        times: times,
        lastUpdated: new Date().toISOString()
      }
      this.idMappings.set(reminder.id, mapping)
      await this.saveIdMappings()
    }

    // 如果有部分失败，记录警告
    if (errors.length > 0 && systemReminderIds.length > 0) {
      console.warn(`${LOG_TAG} Partial publish: ${systemReminderIds.length} success, ${errors.length} failed`)
    }

    return systemReminderIds
  }


  // ==================== 取消提醒方法 ====================

  /**
   * 取消提醒（取消所有关联的系统提醒）
   * Requirements: 3.2, 3.4
   * @param userReminderId - 用户提醒ID
   */
  public async cancelReminder(userReminderId: number): Promise<void> {
    const mapping = this.idMappings.get(userReminderId)
    if (!mapping) {
      console.info(`${LOG_TAG} No mapping found for userReminderId=${userReminderId}`)
      return
    }

    await this.cancelReminderByMapping(mapping)

    // 清除 ID 映射
    this.idMappings.delete(userReminderId)
    await this.saveIdMappings()

    console.info(`${LOG_TAG} Cancelled all reminders for userReminderId=${userReminderId}`)
  }

  /**
   * 根据映射取消系统提醒
   * @param mapping - ID 映射
   */
  private async cancelReminderByMapping(mapping: ReminderIdMapping): Promise<void> {
    for (let i = 0; i < mapping.systemReminderIds.length; i++) {
      const systemReminderId = mapping.systemReminderIds[i]
      try {
        await reminderAgentManager.cancelReminder(systemReminderId)
        console.info(`${LOG_TAG} Cancelled systemReminderId=${systemReminderId}`)
      } catch (err) {
        const businessError = err as BusinessError
        // 提醒可能已经不存在，记录警告但不报错
        console.warn(`${LOG_TAG} Failed to cancel systemReminderId=${systemReminderId}, code=${businessError.code}`)
      }
    }
  }

  /**
   * 取消所有系统提醒
   */
  public async cancelAllReminders(): Promise<void> {
    try {
      console.info(`${LOG_TAG} 开始取消所有提醒...`)
      await reminderAgentManager.cancelAllReminders()
      this.idMappings.clear()
      await this.saveIdMappings()
      console.info(`${LOG_TAG} ✅ 已取消所有提醒`)
    } catch (err) {
      const businessError = err as BusinessError
      console.error(`${LOG_TAG} ❌ 取消提醒失败: ${businessError.message}`)
      const error = this.createError(
        ReminderErrorType.CANCEL_FAILED,
        businessError.code,
        `取消所有提醒失败: ${businessError.message}`
      )
      this.logError(error)
    }
  }

  // ==================== 同步所有提醒方法 ====================

  /**
   * 同步所有提醒（App 启动时调用）
   * Requirements: 3.5
   * @param reminders - 所有启用的用户提醒列表
   * @param getAquariumName - 获取鱼缸名称的函数
   */
  public async syncAllReminders(
    reminders: UserReminder[],
    getAquariumName: (aquariumId: number) => string
  ): Promise<void> {
    console.info(`${LOG_TAG} Syncing ${reminders.length} reminders...`)

    // 检查权限
    const hasPermission = await this.checkPermission()
    if (!hasPermission) {
      const error = this.createError(
        ReminderErrorType.PERMISSION_DENIED,
        -1,
        '没有发布提醒的权限，无法同步提醒'
      )
      this.logError(error)
      return
    }

    // 取消所有现有系统提醒
    await this.cancelAllReminders()

    // 重新发布所有启用的提醒
    let successCount = 0
    let failCount = 0

    for (let i = 0; i < reminders.length; i++) {
      const reminder = reminders[i]

      // 只处理启用的提醒
      if (!reminder.enabled) {
        continue
      }

      // 获取鱼缸名称
      const aquariumName = getAquariumName(reminder.aquariumId)
      if (!aquariumName) {
        console.warn(`${LOG_TAG} Skipping reminder ${reminder.id}: aquarium not found`)
        failCount++
        continue
      }

      try {
        const systemIds = await this.publishReminder(reminder, aquariumName)
        if (systemIds.length > 0) {
          successCount++
        } else {
          failCount++
        }
      } catch (err) {
        console.error(`${LOG_TAG} Failed to sync reminder ${reminder.id}`, err)
        failCount++
      }
    }

    console.info(`${LOG_TAG} Sync complete: ${successCount} success, ${failCount} failed`)
  }


  // ==================== 权限检查和请求 ====================

  /**
   * 检查是否有发布提醒的权限
   * Requirements: 6.1
   * @returns true 如果有权限
   */
  public async checkPermission(): Promise<boolean> {
    if (!this.context) {
      console.warn(`${LOG_TAG} checkPermission: context not initialized`)
      return false
    }

    try {
      const atManager = abilityAccessCtrl.createAtManager()
      const tokenId = this.context.applicationInfo.accessTokenId
      const grantStatus = atManager.checkAccessTokenSync(tokenId, REMINDER_PERMISSION)

      return grantStatus === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED
    } catch (err) {
      console.error(`${LOG_TAG} Failed to check permission`, err)
      return false
    }
  }

  /**
   * 请求发布提醒的权限
   * Requirements: 6.1, 6.3
   * @returns true 如果权限被授予
   */
  public async requestPermission(): Promise<boolean> {
    if (!this.context) {
      console.warn(`${LOG_TAG} requestPermission: context not initialized`)
      return false
    }

    try {
      const atManager = abilityAccessCtrl.createAtManager()
      const result = await atManager.requestPermissionsFromUser(this.context, [REMINDER_PERMISSION])

      // 检查授权结果
      if (result.authResults.length > 0 && result.authResults[0] === 0) {
        console.info(`${LOG_TAG} Permission granted`)
        return true
      } else {
        console.warn(`${LOG_TAG} Permission denied`)
        return false
      }
    } catch (err) {
      console.error(`${LOG_TAG} Failed to request permission`, err)
      return false
    }
  }

  // ==================== 辅助方法 ====================

  /**
   * 获取所有有效的系统提醒
   * @returns 系统提醒列表
   */
  public async getValidReminders(): Promise<reminderAgentManager.ReminderRequest[]> {
    try {
      return await reminderAgentManager.getValidReminders()
    } catch (err) {
      console.error(`${LOG_TAG} Failed to get valid reminders`, err)
      return []
    }
  }

  /**
   * 检查服务是否已初始化
   * @returns true 如果已初始化
   */
  public isServiceInitialized(): boolean {
    return this.isInitialized
  }

  // ==================== 兼容旧代码的方法 ====================

  /**
   * 发布闹钟提醒（兼容旧接口）
   * @deprecated 使用 publishReminder 代替
   */
  async publishAlarmReminder(info: LegacyAlarmReminderInfo): Promise<number> {
    const alarmReminder: reminderAgentManager.ReminderRequestAlarm = {
      reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_ALARM,
      hour: info.hour,
      minute: info.minute,
      daysOfWeek: info.daysOfWeek || [1, 2, 3, 4, 5, 6, 7],
      title: info.title,
      content: info.content,
      ringDuration: 30,
      snoozeTimes: 2,
      notificationId: this.generateNotificationId(),
      slotType: 3,
    }

    const reminderId = await reminderAgentManager.publishReminder(alarmReminder)
    console.info(`${LOG_TAG} Legacy alarm published: ${info.title}, ID: ${reminderId}`)
    return reminderId
  }

  /**
   * 发布日历提醒（兼容旧接口）
   * @deprecated 使用 publishReminder 代替
   */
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
    const notificationId = this.generateNotificationId()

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
      notificationId: notificationId,
      slotType: 1,  // 服务提醒类型，会在状态栏显示图标
    }

    try {
      const reminderId = await reminderAgentManager.publishReminder(calendarReminder)
      console.info(`${LOG_TAG} 提醒已发布: ${title}, ID=${reminderId}`)
      return reminderId
    } catch (err) {
      const businessError = err as BusinessError
      console.error(`${LOG_TAG} 发布失败: ${businessError.message}`)
      throw new Error(`发布提醒失败: ${businessError.message}`)
    }
  }

  /**
   * 根据频率获取重复的星期（兼容旧接口）
   * @deprecated
   */
  getRepeatDaysFromFrequency(frequency: string): number[] {
    if (frequency === '每天') {
      return [1, 2, 3, 4, 5, 6, 7]
    }
    return []
  }

  /**
   * 检查是否为每天重复的提醒（兼容旧接口）
   * @deprecated
   */
  isDailyReminder(frequency: string): boolean {
    return frequency === '每天'
  }
}

// 导出单例实例
export const systemReminderService = SystemReminderService.getInstance()
