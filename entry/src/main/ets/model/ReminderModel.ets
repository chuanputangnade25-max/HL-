// 提醒数据模型 - 重构版本 V2
// 主要变更：aquariumIds[] -> aquariumId (1:1 关系)
import { aquariumStore } from './AquariumModel'
import { systemReminderService, LegacyAlarmReminderInfo } from '../service/SystemReminderService'
import { preferences } from '@kit.ArkData'
import { common } from '@kit.AbilityKit'
import { FrequencyRule, TaskInstance, ClassifiedTasks, TaskCompletionData } from './ReminderTypes'
import { taskGenerator } from '../services/TaskGenerator'
import { taskClassifier } from '../services/TaskClassifier'
import { achievementStore } from './AchievementModel'
import { activityLogStore, ActivityType } from './ActivityLogModel'

// 数据版本号
const DATA_VERSION = 2

// 任务类型到活动日志类型的映射 (Requirements: 4.1, 4.2)
// 用于在任务完成时创建对应类型的活动日志
export const TASK_TO_ACTIVITY_MAP: Record<string, ActivityType> = {
  'feeding': 'feeding',           // 喂食
  'water_change': 'water_change', // 换水
  'water_test': 'water_test',     // 水质测试
  'filter_clean': 'maintenance',  // 过滤器清洁 -> 设备维护
  'clean_filter': 'maintenance',  // 清洗滤材 -> 设备维护
  'filter_media': 'maintenance',  // 更换滤棉 -> 设备维护
  'glass_clean': 'maintenance',   // 玻璃清洁 -> 设备维护
  'clean_glass': 'maintenance',   // 清洗缸壁 -> 设备维护
  'clean_sand': 'maintenance',    // 清洗底砂 -> 设备维护
  'trim_plants': 'maintenance',   // 修剪水草 -> 设备维护
  'medication': 'medication',     // 用药
  'health_check': 'note',         // 健康检查 -> 备注
  'light': 'note',                // 灯光开关 -> 备注
  'air_pump': 'maintenance',      // 气泵检查 -> 设备维护
  'temperature': 'water_test',    // 水温检测 -> 水质测试
  'bacteria': 'maintenance',      // 硝化细菌 -> 设备维护
  'quarantine': 'note',           // 检疫期 -> 备注
  'fertilizer': 'maintenance',    // 施肥 -> 设备维护
  'co2_check': 'maintenance'      // CO2检查 -> 设备维护
}

// 获取任务类型对应的活动日志类型
export function getActivityTypeForTask(taskTypeId: string): ActivityType {
  const activityType = TASK_TO_ACTIVITY_MAP[taskTypeId]
  return activityType !== undefined ? activityType : 'note' // 默认为备注类型
}

// 计划任务（用于日程显示）
export class ScheduledTask {
  icon: string = ''
  title: string = ''
  time: string = ''
  iconColor: string = ''
  completed: boolean = false
  aquariumName: string = ''

  constructor(icon: string, title: string, time: string, iconColor: string, completed: boolean, aquariumName: string) {
    this.icon = icon
    this.title = title
    this.time = time
    this.iconColor = iconColor
    this.completed = completed
    this.aquariumName = aquariumName
  }
}

// 提醒类型定义（系统预设的提醒类型）
export class ReminderType {
  id: string = ''
  icon: string = ''
  name: string = ''
  category: string = ''
  defaultFrequency: string = ''
  description: string = ''
  iconColor: string = ''

  constructor(
    id: string,
    icon: string,
    name: string,
    category: string,
    defaultFrequency: string,
    description: string,
    iconColor: string
  ) {
    this.id = id
    this.icon = icon
    this.name = name
    this.category = category
    this.defaultFrequency = defaultFrequency
    this.description = description
    this.iconColor = iconColor
  }
}

// 用户配置的提醒 - 重构版本
// 重要变更：aquariumIds 改为 aquariumId（单个值）
export class UserReminder {
  id: number = 0
  typeId: string = ''
  icon: string = ''
  name: string = ''
  enabled: boolean = true
  // V2: 改为单个鱼缸ID（1:1 关系）
  aquariumId: number = 0
  // 兼容旧代码：保留 aquariumIds getter
  get aquariumIds(): number[] {
    return this.aquariumId > 0 ? [this.aquariumId] : []
  }
  set aquariumIds(ids: number[]) {
    this.aquariumId = ids.length > 0 ? ids[0] : 0
  }
  frequency: string = ''
  frequencyRule: FrequencyRule = new FrequencyRule()
  times: string[] = []
  weekDays: number[] = []
  advanceMinutes: number = 5
  repeatCount: number = 1
  repeatInterval: number = 10
  notes: string = ''
  iconColor: string = ''
  createdAt: string = ''
  updatedAt: string = ''
  // 系统提醒相关字段 (Requirements: 5.2)
  systemReminderIds: number[] = []  // 关联的系统提醒ID列表
  lastSyncTime: string = ''         // 最后同步时间

  constructor(
    id: number,
    typeId: string,
    icon: string,
    name: string,
    enabled: boolean,
    aquariumIdOrIds: number | number[],
    frequency: string,
    times: string[],
    iconColor: string
  ) {
    this.id = id
    this.typeId = typeId
    this.icon = icon
    this.name = name
    this.enabled = enabled
    // 兼容旧代码：支持传入数组或单个值
    if (Array.isArray(aquariumIdOrIds)) {
      this.aquariumId = aquariumIdOrIds.length > 0 ? aquariumIdOrIds[0] : 0
    } else {
      this.aquariumId = aquariumIdOrIds
    }
    this.frequency = frequency
    this.frequencyRule = FrequencyRule.fromLegacyString(frequency)
    this.times = times
    this.iconColor = iconColor
  }
}

// 提醒任务（生成的具体任务）
export class ReminderTask {
  id: number = 0
  icon: string = ''
  title: string = ''
  description: string = ''
  iconColor: string = ''
  isCompleted: boolean = false
  isOverdue: boolean = false
  dueDate: string = ''
  dueTime: string = ''
  aquariumId: number = 0
  aquariumName: string = ''
  category: string = ''

  constructor(
    id: number,
    icon: string,
    title: string,
    description: string,
    iconColor: string,
    isCompleted: boolean,
    isOverdue: boolean,
    dueDate: string,
    dueTime: string,
    aquariumId: number,
    aquariumName: string,
    category: string
  ) {
    this.id = id
    this.icon = icon
    this.title = title
    this.description = description
    this.iconColor = iconColor
    this.isCompleted = isCompleted
    this.isOverdue = isOverdue
    this.dueDate = dueDate
    this.dueTime = dueTime
    this.aquariumId = aquariumId
    this.aquariumName = aquariumName
    this.category = category
  }
}

// 兼容旧代码的别名
export class ReminderSetting extends UserReminder {}


// 任务完成记录 - 用于持久化
export class TaskCompletionRecord {
  taskKey: string = '' // 格式: date_reminderId_time_aquariumId
  completedAt: string = ''
  reminderId: number = 0
  date: string = ''
  time: string = ''
  aquariumId: number = 0

  constructor(taskKey: string, completedAt: string, reminderId: number, date: string, time: string, aquariumId: number) {
    this.taskKey = taskKey
    this.completedAt = completedAt
    this.reminderId = reminderId
    this.date = date
    this.time = time
    this.aquariumId = aquariumId
  }
}

// 临时任务 - 当日一次性任务，不计入计划
export class TempTask {
  id: number = 0
  icon: string = ''
  title: string = ''
  date: string = ''
  time: string = ''
  aquariumId: number = 0
  aquariumName: string = ''
  isCompleted: boolean = false
  iconColor: string = ''

  constructor(id: number, icon: string, title: string, date: string, time: string,
    aquariumId: number, aquariumName: string, iconColor: string) {
    this.id = id
    this.icon = icon
    this.title = title
    this.date = date
    this.time = time
    this.aquariumId = aquariumId
    this.aquariumName = aquariumName
    this.iconColor = iconColor
  }
}

// 频率规则存储数据类
class FrequencyRuleStorageData {
  type: string = 'daily'
  interval: number = 1
  weekDays: number[] = []
  monthDay: number = 1
  startDate: string = ''

  constructor(type: string = 'daily', interval: number = 1, weekDays: number[] = [], monthDay: number = 1, startDate: string = '') {
    this.type = type
    this.interval = interval
    this.weekDays = weekDays
    this.monthDay = monthDay
    this.startDate = startDate
  }
}

// 用于存储的数据类 - V2 版本
class UserReminderStorageDataV2 {
  id: number = 0
  typeId: string = ''
  icon: string = ''
  name: string = ''
  enabled: boolean = true
  aquariumId: number = 0  // V2: 单个鱼缸ID
  frequency: string = ''
  frequencyRule: FrequencyRuleStorageData | null = null
  times: string[] = []
  weekDays: number[] = []
  advanceMinutes: number = 5
  repeatCount: number = 1
  repeatInterval: number = 10
  notes: string = ''
  iconColor: string = ''
  createdAt: string = ''
  updatedAt: string = ''
  // 系统提醒相关字段 (Requirements: 5.2)
  systemReminderIds: number[] = []  // 关联的系统提醒ID列表
  lastSyncTime: string = ''         // 最后同步时间

  constructor() {}
}

// 旧版存储格式（用于迁移）
class UserReminderStorageDataV1 {
  id: number = 0
  typeId: string = ''
  icon: string = ''
  name: string = ''
  enabled: boolean = true
  aquariumIds: number[] = []  // V1: 鱼缸ID数组
  frequency: string = ''
  times: string[] = []
  weekDays: number[] = []
  advanceMinutes: number = 5
  repeatCount: number = 1
  repeatInterval: number = 10
  notes: string = ''
  iconColor: string = ''

  constructor() {}
}

// 存储根结构
interface ReminderStorageSchema {
  version: number
  userReminders: UserReminderStorageDataV2[]
  nextReminderId: number
  nextTempTaskId: number
}

// 全局提醒数据存储
class ReminderStore {
  private static instance: ReminderStore
  private reminderTypes: ReminderType[] = []
  private userReminders: UserReminder[] = []
  private tasks: ReminderTask[] = []
  private tempTasks: TempTask[] = []
  private completedTasks: Map<string, TaskCompletionRecord> = new Map()
  private nextReminderId: number = 1
  private nextTaskId: number = 1
  private nextTempTaskId: number = 1
  private listeners: (() => void)[] = []
  // 持久化存储
  private dataStore: preferences.Preferences | null = null
  private isInitialized: boolean = false
  private static readonly STORE_NAME = 'reminder_store'
  private static readonly KEY_USER_REMINDERS = 'user_reminders'
  private static readonly KEY_NEXT_ID = 'next_reminder_id'
  private static readonly KEY_COMPLETED_TASKS = 'completed_tasks'
  private static readonly KEY_DATA_VERSION = 'data_version'

  private constructor() {
    this.initData()
  }

  public static getInstance(): ReminderStore {
    if (!ReminderStore.instance) {
      ReminderStore.instance = new ReminderStore()
    }
    return ReminderStore.instance
  }

  // 初始化持久化存储
  public async initStorage(context: common.UIAbilityContext): Promise<void> {
    if (this.isInitialized) {
      return
    }
    try {
      this.dataStore = await preferences.getPreferences(context, ReminderStore.STORE_NAME)
      await this.loadFromStorage()
      this.isInitialized = true
      console.info('[ReminderStore] Storage initialized')

      // 初始化系统提醒服务并同步所有提醒 (Requirements: 3.5)
      try {
        await systemReminderService.init(context)
        await this.syncAllRemindersToSystemService()
        console.info('[ReminderStore] System reminders synced')
      } catch (err) {
        console.error('[ReminderStore] Failed to sync system reminders', err)
      }

      // 通知监听器数据已加载
      this.notifyListeners()
    } catch (err) {
      console.error('[ReminderStore] Failed to init storage', err)
    }
  }

  // 同步所有提醒到系统提醒服务 (Requirements: 3.5)
  private async syncAllRemindersToSystemService(): Promise<void> {
    const enabledReminders = this.getEnabledReminders()

    // 定义获取鱼缸名称的函数
    const getAquariumName = (aquariumId: number): string => {
      const aquarium = aquariumStore.getAquariumById(aquariumId)
      return aquarium ? aquarium.name : ''
    }

    // 调用系统提醒服务同步
    await systemReminderService.syncAllReminders(enabledReminders, getAquariumName)

    // 更新本地提醒的系统ID映射
    for (let i = 0; i < enabledReminders.length; i++) {
      const reminder = enabledReminders[i]
      const mapping = systemReminderService.getIdMapping(reminder.id)
      if (mapping) {
        reminder.systemReminderIds = mapping.systemReminderIds
        reminder.lastSyncTime = mapping.lastUpdated
      }
    }

    // 保存更新后的数据
    await this.saveToStorage()
  }

  // 从存储加载数据 - 支持数据迁移
  private async loadFromStorage(): Promise<void> {
    if (!this.dataStore) {
      return
    }
    try {
      // 检查数据版本
      const version = await this.dataStore.get(ReminderStore.KEY_DATA_VERSION, 1) as number
      console.info(`[ReminderStore] loadFromStorage: data version=${version}`)

      // 加载用户提醒
      const remindersJson = await this.dataStore.get(ReminderStore.KEY_USER_REMINDERS, '') as string
      console.info(`[ReminderStore] loadFromStorage: remindersJson length=${remindersJson ? remindersJson.length : 0}`)

      if (remindersJson && remindersJson.length > 0) {
        if (version < DATA_VERSION) {
          // 执行数据迁移：V1 -> V2
          console.info('[ReminderStore] Migrating data from V1 to V2...')
          await this.migrateV1ToV2(remindersJson)
        } else {
          // 直接加载 V2 格式数据
          await this.loadV2Data(remindersJson)
        }
      }

      // 加载下一个ID
      const nextId = await this.dataStore.get(ReminderStore.KEY_NEXT_ID, 0) as number
      if (nextId > this.nextReminderId) {
        this.nextReminderId = nextId
      }

      // 加载已完成任务记录
      const completedJson = await this.dataStore.get(ReminderStore.KEY_COMPLETED_TASKS, '') as string
      if (completedJson && completedJson.length > 0) {
        const parsed = JSON.parse(completedJson) as TaskCompletionRecord[]
        this.completedTasks.clear()
        for (let i = 0; i < parsed.length; i++) {
          const record = parsed[i]
          this.completedTasks.set(record.taskKey, record)
        }
      }

      console.info(`[ReminderStore] Loaded ${this.userReminders.length} reminders from storage, nextReminderId=${this.nextReminderId}`)
    } catch (err) {
      console.error('[ReminderStore] Failed to load from storage', err)
    }
  }

  // 加载 V2 格式数据
  private async loadV2Data(remindersJson: string): Promise<void> {
    const parsed = JSON.parse(remindersJson) as UserReminderStorageDataV2[]
    this.userReminders = parsed.map((obj: UserReminderStorageDataV2): UserReminder => {
      const reminder = new UserReminder(
        obj.id, obj.typeId, obj.icon, obj.name, obj.enabled,
        obj.aquariumId, obj.frequency, obj.times, obj.iconColor
      )
      reminder.weekDays = obj.weekDays || []
      reminder.advanceMinutes = obj.advanceMinutes || 5
      reminder.repeatCount = obj.repeatCount || 1
      reminder.repeatInterval = obj.repeatInterval || 10
      reminder.notes = obj.notes || ''
      reminder.createdAt = obj.createdAt || ''
      reminder.updatedAt = obj.updatedAt || ''
      // 加载系统提醒相关字段 (Requirements: 5.2)
      reminder.systemReminderIds = obj.systemReminderIds || []
      reminder.lastSyncTime = obj.lastSyncTime || ''
      // 加载频率规则
      if (obj.frequencyRule) {
        reminder.frequencyRule = new FrequencyRule(
          obj.frequencyRule.type as 'daily' | 'interval' | 'weekly' | 'monthly',
          obj.frequencyRule.interval,
          obj.frequencyRule.weekDays,
          obj.frequencyRule.monthDay,
          obj.frequencyRule.startDate
        )
      }
      return reminder
    })
    this.updateNextReminderId()
  }

  // 数据迁移：V1 -> V2
  // 将 aquariumIds[] 拆分为多个独立的提醒（每个鱼缸一个）
  private async migrateV1ToV2(remindersJson: string): Promise<void> {
    const oldData = JSON.parse(remindersJson) as UserReminderStorageDataV1[]
    const newReminders: UserReminder[] = []
    let newId = 1

    for (let i = 0; i < oldData.length; i++) {
      const old = oldData[i]

      // 如果没有关联鱼缸，跳过（清理幽灵数据）
      if (!old.aquariumIds || old.aquariumIds.length === 0) {
        console.info(`[ReminderStore] Migration: skipping reminder "${old.name}" - no aquariums`)
        continue
      }

      // 为每个鱼缸创建独立的提醒
      for (let j = 0; j < old.aquariumIds.length; j++) {
        const aquariumId = old.aquariumIds[j]

        // 验证鱼缸是否存在
        const aquarium = aquariumStore.getAquariumById(aquariumId)
        if (!aquarium) {
          console.info(`[ReminderStore] Migration: skipping invalid aquarium ${aquariumId}`)
          continue
        }

        const now = new Date().toISOString()
        const reminder = new UserReminder(
          newId++,
          old.typeId,
          old.icon,
          old.name,
          old.enabled,
          aquariumId,  // 单个鱼缸ID
          old.frequency,
          old.times,
          old.iconColor
        )
        reminder.weekDays = old.weekDays || []
        reminder.advanceMinutes = old.advanceMinutes || 5
        reminder.repeatCount = old.repeatCount || 1
        reminder.repeatInterval = old.repeatInterval || 10
        reminder.notes = old.notes || ''
        reminder.createdAt = now
        reminder.updatedAt = now
        // 转换频率规则
        reminder.frequencyRule = FrequencyRule.fromLegacyString(old.frequency, aquarium.createdAt || '')

        newReminders.push(reminder)
        console.info(`[ReminderStore] Migration: created reminder "${old.name}" for aquarium ${aquariumId}`)
      }
    }

    this.userReminders = newReminders
    this.nextReminderId = newId

    // 保存迁移后的数据
    await this.saveToStorage()
    console.info(`[ReminderStore] Migration complete: ${newReminders.length} reminders`)
  }

  // 更新 nextReminderId
  private updateNextReminderId(): void {
    let maxId = 0
    for (let i = 0; i < this.userReminders.length; i++) {
      if (this.userReminders[i].id > maxId) {
        maxId = this.userReminders[i].id
      }
    }
    if (maxId >= this.nextReminderId) {
      this.nextReminderId = maxId + 1
    }
  }

  // 保存数据到存储
  private async saveToStorage(): Promise<void> {
    if (!this.dataStore) {
      console.info('[ReminderStore] saveToStorage: dataStore not initialized, skipping')
      return
    }
    try {
      // 保存用户提醒 - V2 格式
      const remindersData: UserReminderStorageDataV2[] = this.userReminders.map((r: UserReminder): UserReminderStorageDataV2 => {
        const data = new UserReminderStorageDataV2()
        data.id = r.id
        data.typeId = r.typeId
        data.icon = r.icon
        data.name = r.name
        data.enabled = r.enabled
        data.aquariumId = r.aquariumId
        data.frequency = r.frequency
        data.frequencyRule = new FrequencyRuleStorageData(
          r.frequencyRule.type,
          r.frequencyRule.interval,
          r.frequencyRule.weekDays,
          r.frequencyRule.monthDay,
          r.frequencyRule.startDate
        )
        data.times = r.times
        data.weekDays = r.weekDays
        data.advanceMinutes = r.advanceMinutes
        data.repeatCount = r.repeatCount
        data.repeatInterval = r.repeatInterval
        data.notes = r.notes
        data.iconColor = r.iconColor
        data.createdAt = r.createdAt
        data.updatedAt = r.updatedAt
        // 保存系统提醒相关字段 (Requirements: 5.2)
        data.systemReminderIds = r.systemReminderIds
        data.lastSyncTime = r.lastSyncTime
        return data
      })
      await this.dataStore.put(ReminderStore.KEY_USER_REMINDERS, JSON.stringify(remindersData))

      // 保存数据版本
      await this.dataStore.put(ReminderStore.KEY_DATA_VERSION, DATA_VERSION)

      // 保存下一个ID
      await this.dataStore.put(ReminderStore.KEY_NEXT_ID, this.nextReminderId)

      // 保存已完成任务记录
      const completedRecords: TaskCompletionRecord[] = []
      this.completedTasks.forEach((value: TaskCompletionRecord) => {
        completedRecords.push(value)
      })
      await this.dataStore.put(ReminderStore.KEY_COMPLETED_TASKS, JSON.stringify(completedRecords))

      await this.dataStore.flush()
      console.info(`[ReminderStore] Data saved to storage: ${this.userReminders.length} reminders`)
    } catch (err) {
      console.error('[ReminderStore] Failed to save to storage', err)
    }
  }

  private initData(): void {
    // 初始化系统预设提醒类型
    this.reminderTypes = [
      // 日常护理
      new ReminderType('feeding', '🍽️', '喂食提醒', '日常护理', '每天', '定时喂食，保持鱼只健康', '#36e27b'),
      new ReminderType('light', '💡', '灯光开关', '日常护理', '每天', '模拟日夜周期，定时开关灯', '#eab308'),
      new ReminderType('air_pump', '🫧', '气泵检查', '日常护理', '每天', '检查增氧设备是否正常', '#06b6d4'),
      new ReminderType('temperature', '🌡️', '水温检测', '日常护理', '每天', '检查水温是否在适宜范围', '#ef4444'),
      // 周期维护
      new ReminderType('water_change', '💧', '换水提醒', '周期维护', '每7天', '定期换水保持水质', '#3b82f6'),
      new ReminderType('clean_glass', '🧽', '清洗缸壁', '周期维护', '每7天', '定期刮藻清洁缸壁', '#8b5cf6'),
      new ReminderType('filter_media', '🔄', '更换滤棉', '周期维护', '每30天', '过滤器耗材更换', '#f97316'),
      new ReminderType('bacteria', '🧫', '硝化细菌', '周期维护', '每14天', '新缸或换水后补充', '#10b981'),
      new ReminderType('clean_sand', '🪨', '清洗底砂', '周期维护', '每30天', '定期翻砂清理', '#78716c'),
      new ReminderType('trim_plants', '🌿', '修剪水草', '周期维护', '每14天', '草缸定期修剪', '#22c55e'),
      new ReminderType('clean_filter', '🧹', '清洗滤材', '周期维护', '每30天', '清洗过滤器滤材', '#64748b'),
      // 健康监测
      new ReminderType('water_test', '🧪', '水质测试', '健康监测', '每3天', 'pH、氨氮、亚硝酸盐检测', '#a855f7'),
      new ReminderType('health_check', '🩺', '健康检查', '健康监测', '每天', '定期观察鱼只状态', '#ec4899'),
      new ReminderType('medication', '💊', '药物疗程', '健康监测', '自定义', '治疗期间的用药提醒', '#f43f5e'),
      new ReminderType('quarantine', '🦠', '检疫期', '健康监测', '自定义', '新鱼入缸前的隔离期', '#fbbf24'),
      new ReminderType('fertilizer', '💊', '施肥提醒', '健康监测', '每7天', '草缸定期施肥', '#84cc16'),
      new ReminderType('co2_check', '🔬', 'CO2检查', '健康监测', '每天', '检查CO2供应是否正常', '#0ea5e9')
    ]

    // 初始化用户已启用的提醒 - 默认为空
    // 所有提醒都需要用户手动设置，不再预设任何提醒
    this.userReminders = []
    this.nextReminderId = 1

    // 示例任务已清空，任务会根据提醒配置动态生成
    this.tasks = []
    this.nextTaskId = 1
  }

  // 提醒类型相关方法
  public getAllReminderTypes(): ReminderType[] {
    return this.reminderTypes
  }

  public getReminderTypesByCategory(category: string): ReminderType[] {
    return this.reminderTypes.filter((t: ReminderType) => t.category === category)
  }

  public getReminderTypeById(id: string): ReminderType | undefined {
    return this.reminderTypes.find((t: ReminderType) => t.id === id)
  }

  public getReminderCategories(): string[] {
    const result: string[] = []
    for (let i = 0; i < this.reminderTypes.length; i++) {
      const cat = this.reminderTypes[i].category
      if (result.indexOf(cat) === -1) {
        result.push(cat)
      }
    }
    return result
  }

  // 用户提醒相关方法
  public getAllUserReminders(): UserReminder[] {
    return this.userReminders
  }

  public getEnabledReminders(): UserReminder[] {
    return this.userReminders.filter((r: UserReminder) => r.enabled)
  }

  public getDisabledReminders(): UserReminder[] {
    return this.userReminders.filter((r: UserReminder) => !r.enabled)
  }

  public getUserReminderById(id: number): UserReminder | undefined {
    return this.userReminders.find((r: UserReminder) => r.id === id)
  }

  public isTypeEnabled(typeId: string): boolean {
    const reminder = this.userReminders.find((r: UserReminder) => r.typeId === typeId)
    return reminder !== undefined && reminder.enabled
  }

  public hasTypeConfigured(typeId: string): boolean {
    return this.userReminders.some((r: UserReminder) => r.typeId === typeId)
  }

  public async addUserReminder(reminder: UserReminder): Promise<void> {
    reminder.id = this.nextReminderId++
    // 设置创建时间
    const now = new Date()
    const todayStr = `${now.getFullYear()}-${(now.getMonth() + 1).toString().padStart(2, '0')}-${now.getDate().toString().padStart(2, '0')}`
    if (!reminder.createdAt) {
      reminder.createdAt = now.toISOString()
    }
    if (!reminder.updatedAt) {
      reminder.updatedAt = now.toISOString()
    }
    // 确保 frequencyRule.startDate 使用提醒创建日期（而非鱼缸创建日期）
    if (reminder.frequencyRule && reminder.frequencyRule.type === 'interval' && !reminder.frequencyRule.startDate) {
      reminder.frequencyRule.startDate = todayStr
    }
    this.userReminders.push(reminder)
    console.info(`[ReminderStore] addUserReminder: id=${reminder.id}, name=${reminder.name}, times=${JSON.stringify(reminder.times)}, aquariumIds=${JSON.stringify(reminder.aquariumIds)}, startDate=${reminder.frequencyRule?.startDate}, total=${this.userReminders.length}`)

    // 发布系统提醒 (Requirements: 1.1, 3.3)
    if (reminder.enabled && reminder.times.length > 0 && reminder.aquariumId > 0) {
      try {
        const aquarium = aquariumStore.getAquariumById(reminder.aquariumId)
        if (aquarium) {
          const systemIds = await systemReminderService.publishReminder(reminder, aquarium.name)
          if (systemIds.length > 0) {
            reminder.systemReminderIds = systemIds
            reminder.lastSyncTime = now.toISOString()
            console.info(`[ReminderStore] Published system reminders: ${systemIds.join(', ')}`)
          }
        }
      } catch (err) {
        console.error('[ReminderStore] Failed to publish system reminder', err)
      }
    }

    await this.saveToStorage()
    this.notifyListeners()
  }

  public async updateUserReminder(id: number, reminder: UserReminder): Promise<void> {
    const index = this.userReminders.findIndex((r: UserReminder) => r.id === id)
    if (index !== -1) {
      const oldReminder = this.userReminders[index]

      // 取消旧的系统提醒 (Requirements: 3.1)
      if (oldReminder.systemReminderIds.length > 0) {
        try {
          await systemReminderService.cancelReminder(id)
          console.info(`[ReminderStore] Cancelled old system reminders for id=${id}`)
        } catch (err) {
          console.error('[ReminderStore] Failed to cancel old system reminder', err)
        }
      }

      // 更新提醒
      reminder.updatedAt = new Date().toISOString()
      this.userReminders[index] = reminder
      console.info(`[ReminderStore] updateUserReminder: id=${id}, name=${reminder.name}, times=${JSON.stringify(reminder.times)}, aquariumIds=${JSON.stringify(reminder.aquariumIds)}`)

      // 发布新的系统提醒 (Requirements: 3.1)
      if (reminder.enabled && reminder.times.length > 0 && reminder.aquariumId > 0) {
        try {
          const aquarium = aquariumStore.getAquariumById(reminder.aquariumId)
          if (aquarium) {
            const systemIds = await systemReminderService.publishReminder(reminder, aquarium.name)
            if (systemIds.length > 0) {
              reminder.systemReminderIds = systemIds
              reminder.lastSyncTime = new Date().toISOString()
              console.info(`[ReminderStore] Published new system reminders: ${systemIds.join(', ')}`)
            }
          }
        } catch (err) {
          console.error('[ReminderStore] Failed to publish new system reminder', err)
        }
      } else {
        // 如果提醒被禁用或没有时间点，清空系统提醒ID
        reminder.systemReminderIds = []
      }

      await this.saveToStorage()
      this.notifyListeners()
    } else {
      console.info(`[ReminderStore] updateUserReminder: reminder id=${id} not found`)
    }
  }

  public async toggleReminderEnabled(id: number): Promise<void> {
    const reminder = this.userReminders.find((r: UserReminder) => r.id === id)
    if (reminder) {
      reminder.enabled = !reminder.enabled
      reminder.updatedAt = new Date().toISOString()

      if (reminder.enabled) {
        // 启用时发布系统提醒 (Requirements: 3.3)
        if (reminder.times.length > 0 && reminder.aquariumId > 0) {
          try {
            const aquarium = aquariumStore.getAquariumById(reminder.aquariumId)
            if (aquarium) {
              const systemIds = await systemReminderService.publishReminder(reminder, aquarium.name)
              if (systemIds.length > 0) {
                reminder.systemReminderIds = systemIds
                reminder.lastSyncTime = new Date().toISOString()
                console.info(`[ReminderStore] Enabled reminder ${id}, published system reminders: ${systemIds.join(', ')}`)
              }
            }
          } catch (err) {
            console.error('[ReminderStore] Failed to publish system reminder on enable', err)
          }
        }
      } else {
        // 禁用时取消系统提醒 (Requirements: 3.2)
        if (reminder.systemReminderIds.length > 0) {
          try {
            await systemReminderService.cancelReminder(id)
            reminder.systemReminderIds = []
            console.info(`[ReminderStore] Disabled reminder ${id}, cancelled system reminders`)
          } catch (err) {
            console.error('[ReminderStore] Failed to cancel system reminder on disable', err)
          }
        }
      }

      await this.saveToStorage()
      this.notifyListeners()
    }
  }

  public async deleteUserReminder(id: number): Promise<void> {
    // 取消关联的系统提醒 (Requirements: 3.4)
    const reminder = this.userReminders.find((r: UserReminder) => r.id === id)
    if (reminder && reminder.systemReminderIds.length > 0) {
      try {
        await systemReminderService.cancelReminder(id)
        console.info(`[ReminderStore] Cancelled system reminders for deleted reminder id=${id}`)
      } catch (err) {
        console.error('[ReminderStore] Failed to cancel system reminder on delete', err)
      }
    }

    this.userReminders = this.userReminders.filter((r: UserReminder) => r.id !== id)
    await this.saveToStorage()
    this.notifyListeners()
  }

  // 清理无效鱼缸关联的提醒
  // 当鱼缸被删除时调用此方法
  public async cleanupInvalidAquariumReminders(deletedAquariumId: number): Promise<void> {
    let hasChanges = false

    // 遍历所有提醒，移除已删除鱼缸的关联
    // V2: 直接删除关联该鱼缸的提醒（1:1 关系）
    for (let i = this.userReminders.length - 1; i >= 0; i--) {
      const reminder = this.userReminders[i]
      if (reminder.aquariumId === deletedAquariumId) {
        console.info(`[ReminderStore] Deleting reminder "${reminder.name}" (id=${reminder.id}) - aquarium deleted`)
        this.userReminders.splice(i, 1)
        hasChanges = true
      }
    }

    // 清理临时任务中关联该鱼缸的任务
    const tempTasksBefore = this.tempTasks.length
    this.tempTasks = this.tempTasks.filter((t: TempTask) => t.aquariumId !== deletedAquariumId)
    if (this.tempTasks.length < tempTasksBefore) {
      hasChanges = true
      console.info(`[ReminderStore] Removed ${tempTasksBefore - this.tempTasks.length} temp tasks for aquarium ${deletedAquariumId}`)
    }

    // 清理已完成任务记录中关联该鱼缸的记录
    const keysToDelete: string[] = []
    this.completedTasks.forEach((record: TaskCompletionRecord, key: string) => {
      if (record.aquariumId === deletedAquariumId) {
        keysToDelete.push(key)
      }
    })
    for (let i = 0; i < keysToDelete.length; i++) {
      this.completedTasks.delete(keysToDelete[i])
      hasChanges = true
    }
    if (keysToDelete.length > 0) {
      console.info(`[ReminderStore] Removed ${keysToDelete.length} completed task records for aquarium ${deletedAquariumId}`)
    }

    // 清除任务缓存
    taskGenerator.invalidateCache()

    if (hasChanges) {
      await this.saveToStorage()
      this.notifyListeners()
    }
  }

  // 验证并清理所有无效的鱼缸关联
  public async validateAndCleanupAquariums(): Promise<void> {
    let hasChanges = false

    // V2: 直接检查每个提醒的 aquariumId 是否有效
    for (let i = this.userReminders.length - 1; i >= 0; i--) {
      const reminder = this.userReminders[i]

      // 检查鱼缸是否存在
      if (reminder.aquariumId <= 0) {
        console.info(`[ReminderStore] Deleting reminder "${reminder.name}" - no aquarium`)
        this.userReminders.splice(i, 1)
        hasChanges = true
        continue
      }

      const aquarium = aquariumStore.getAquariumById(reminder.aquariumId)
      if (!aquarium) {
        console.info(`[ReminderStore] Deleting reminder "${reminder.name}" - aquarium ${reminder.aquariumId} invalid`)
        this.userReminders.splice(i, 1)
        hasChanges = true
      }
    }

    if (hasChanges) {
      taskGenerator.invalidateCache()
      await this.saveToStorage()
      this.notifyListeners()
    }
  }

  // 获取指定鱼缸的提醒列表（V2 新增）
  public getRemindersForAquarium(aquariumId: number): UserReminder[] {
    return this.userReminders.filter((r: UserReminder): boolean => r.aquariumId === aquariumId)
  }

  public enableReminderType(typeId: string, aquariumId?: number): void {
    const type = this.getReminderTypeById(typeId)
    if (type && !this.hasTypeConfigured(typeId)) {
      const effectiveAquariumId = aquariumId !== undefined && aquariumId > 0 ? aquariumId : 0
      const newReminder = new UserReminder(
        0, typeId, type.icon, type.name, true, effectiveAquariumId,
        type.defaultFrequency, [], type.iconColor
      )
      this.addUserReminder(newReminder)
    } else {
      const reminder = this.userReminders.find((r: UserReminder) => r.typeId === typeId)
      if (reminder) {
        reminder.enabled = true
        // V2: 如果指定了水族箱且当前没有关联，更新关联
        if (aquariumId !== undefined && aquariumId > 0 && reminder.aquariumId !== aquariumId) {
          reminder.aquariumIds.push(aquariumId)
        }
        this.notifyListeners()
      }
    }
  }

  // 兼容旧代码的方法
  public getAllSettings(): UserReminder[] {
    return this.userReminders
  }

  public getSettingsByCategory(category: string): UserReminder[] {
    return this.userReminders.filter((r: UserReminder) => {
      const type = this.getReminderTypeById(r.typeId)
      return type && type.category === category
    })
  }

  public toggleSettingEnabled(id: number): void {
    this.toggleReminderEnabled(id)
  }

  // ==================== 临时任务管理 ====================

  // 添加临时任务
  public addTempTask(icon: string, title: string, time: string, aquariumId: number, iconColor: string): TempTask | null {
    // 验证鱼缸是否有效
    if (aquariumId <= 0) {
      console.info('[ReminderStore] addTempTask: invalid aquariumId <= 0')
      return null
    }

    const aquarium = aquariumStore.getAquariumById(aquariumId)
    if (!aquarium) {
      console.info(`[ReminderStore] addTempTask: aquarium ${aquariumId} not found`)
      return null
    }

    const now = new Date()
    const dateStr = `${now.getFullYear()}-${(now.getMonth() + 1).toString().padStart(2, '0')}-${now.getDate().toString().padStart(2, '0')}`

    const task = new TempTask(
      this.nextTempTaskId++,
      icon,
      title,
      dateStr,
      time,
      aquariumId,
      aquarium.name,
      iconColor
    )
    this.tempTasks.push(task)
    this.notifyListeners()
    return task
  }

  // 获取今日临时任务
  public getTodayTempTasks(): TempTask[] {
    const now = new Date()
    const todayStr = `${now.getFullYear()}-${(now.getMonth() + 1).toString().padStart(2, '0')}-${now.getDate().toString().padStart(2, '0')}`
    return this.tempTasks.filter((t: TempTask) => t.date === todayStr)
  }

  // 获取即将待办的临时任务（1小时内）
  public getUpcomingTempTasks(): TempTask[] {
    const now = new Date()
    const currentHour = now.getHours()
    const currentMinute = now.getMinutes()
    const currentTimeStr = `${currentHour.toString().padStart(2, '0')}:${currentMinute.toString().padStart(2, '0')}`

    // 计算1小时后的时间
    const oneHourLater = new Date(now.getTime() + 60 * 60 * 1000)
    const laterHour = oneHourLater.getHours()
    const laterMinute = oneHourLater.getMinutes()
    const laterTimeStr = `${laterHour.toString().padStart(2, '0')}:${laterMinute.toString().padStart(2, '0')}`

    const todayTempTasks = this.getTodayTempTasks()
    return todayTempTasks.filter((t: TempTask): boolean => {
      // 任务时间在当前时间到1小时后之间，且未完成
      return t.time >= currentTimeStr && t.time <= laterTimeStr && !t.isCompleted
    })
  }

  // 获取今日待办的临时任务（不包括即将待办和逾期）
  public getTodayLaterTempTasks(): TempTask[] {
    const now = new Date()
    const currentHour = now.getHours()
    const currentMinute = now.getMinutes()
    const currentTimeStr = `${currentHour.toString().padStart(2, '0')}:${currentMinute.toString().padStart(2, '0')}`

    // 计算1小时后的时间
    const oneHourLater = new Date(now.getTime() + 60 * 60 * 1000)
    const laterHour = oneHourLater.getHours()
    const laterMinute = oneHourLater.getMinutes()
    const laterTimeStr = `${laterHour.toString().padStart(2, '0')}:${laterMinute.toString().padStart(2, '0')}`

    const todayTempTasks = this.getTodayTempTasks()
    return todayTempTasks.filter((t: TempTask): boolean => {
      // 任务时间在1小时后，或者已完成（不包括逾期的）
      return (t.time > laterTimeStr || t.isCompleted) && t.time >= currentTimeStr
    })
  }

  // 获取逾期的临时任务
  public getOverdueTempTasks(): TempTask[] {
    const now = new Date()
    const currentHour = now.getHours()
    const currentMinute = now.getMinutes()
    const currentTimeStr = `${currentHour.toString().padStart(2, '0')}:${currentMinute.toString().padStart(2, '0')}`

    const todayTempTasks = this.getTodayTempTasks()
    return todayTempTasks.filter((t: TempTask): boolean => {
      // 任务时间已过且未完成
      return t.time < currentTimeStr && !t.isCompleted
    })
  }

  // 完成临时任务
  public completeTempTask(id: number): void {
    const task = this.tempTasks.find((t: TempTask) => t.id === id)
    if (task) {
      task.isCompleted = true

      // 创建活动日志记录 (Requirements: 4.2, 4.3)
      const activityType = this.inferActivityTypeFromTitle(task.title)
      activityLogStore.addLog(
        task.aquariumId,
        activityType,
        task.title,
        `${task.time} · ${task.aquariumName}`
      ).catch((err: Error) => {
        console.error('[ReminderStore] Failed to add activity log for temp task completion', err)
      })

      this.notifyListeners()
    }
  }

  // 取消完成临时任务
  public uncompleteTempTask(id: number): void {
    const task = this.tempTasks.find((t: TempTask) => t.id === id)
    if (task) {
      task.isCompleted = false
      this.notifyListeners()
    }
  }

  // 删除临时任务
  public deleteTempTask(id: number): void {
    this.tempTasks = this.tempTasks.filter((t: TempTask) => t.id !== id)
    this.notifyListeners()
  }

  // 删除常规任务（将任务标记为已删除，从当日任务列表中移除）
  public deleteTask(taskId: number): void {
    // 常规任务是根据提醒规则动态生成的，无法真正删除
    // 这里通过将任务标记为已完成来实现"删除"效果
    const allTasks = this.getTodayTasks()
    const task = allTasks.find((t: ReminderTask) => t.id === taskId)
    if (task) {
      // 将任务标记为已完成（相当于从待办列表中移除）
      this.completeTask(task)
    }
    this.notifyListeners()

  }

  // 清理过期的临时任务（非今日的）
  public cleanOldTempTasks(): void {
    const now = new Date()
    const todayStr = `${now.getFullYear()}-${(now.getMonth() + 1).toString().padStart(2, '0')}-${now.getDate().toString().padStart(2, '0')}`
    this.tempTasks = this.tempTasks.filter((t: TempTask) => t.date === todayStr)
  }

  // 任务相关方法
  public getAllTasks(): ReminderTask[] {
    return this.tasks
  }

  public getOverdueTasks(): ReminderTask[] {
    const now = new Date()
    const currentHour = now.getHours()
    const currentMinute = now.getMinutes()
    const currentTimeStr = `${currentHour.toString().padStart(2, '0')}:${currentMinute.toString().padStart(2, '0')}`

    // 获取今日所有任务
    const todayTasks = this.generateTasksForDate(now.getFullYear(), now.getMonth() + 1, now.getDate())

    // 筛选出已过期但未完成的任务
    const overdueTasks: ReminderTask[] = []
    for (let i = 0; i < todayTasks.length; i++) {
      const task = todayTasks[i]
      // 任务时间已过且未完成
      if (task.dueTime < currentTimeStr && !task.isCompleted) {
        task.isOverdue = true
        // 计算逾期时间
        const taskTimeParts = task.dueTime.split(':')
        const taskHour = parseInt(taskTimeParts[0])
        const taskMinute = parseInt(taskTimeParts[1])
        const overdueMinutes = (currentHour - taskHour) * 60 + (currentMinute - taskMinute)
        if (overdueMinutes >= 60) {
          const hours = Math.floor(overdueMinutes / 60)
          task.description = `逾期${hours}小时 · ${task.aquariumName}`
        } else {
          task.description = `逾期${overdueMinutes}分钟 · ${task.aquariumName}`
        }
        overdueTasks.push(task)
      }
    }

    return overdueTasks
  }

  // 获取即将待办任务（1小时内）
  public getUpcomingTasks(): ReminderTask[] {
    const now = new Date()
    const currentHour = now.getHours()
    const currentMinute = now.getMinutes()
    const currentTimeStr = `${currentHour.toString().padStart(2, '0')}:${currentMinute.toString().padStart(2, '0')}`

    // 计算1小时后的时间
    const oneHourLater = new Date(now.getTime() + 60 * 60 * 1000)
    const laterHour = oneHourLater.getHours()
    const laterMinute = oneHourLater.getMinutes()
    const laterTimeStr = `${laterHour.toString().padStart(2, '0')}:${laterMinute.toString().padStart(2, '0')}`

    // 获取今日所有任务
    const allTasks = this.generateTasksForDate(now.getFullYear(), now.getMonth() + 1, now.getDate())

    // 筛选出1小时内的未完成任务
    const upcomingTasks: ReminderTask[] = []
    for (let i = 0; i < allTasks.length; i++) {
      const task = allTasks[i]
      // 任务时间在当前时间到1小时后之间，且未完成
      if (task.dueTime >= currentTimeStr && task.dueTime <= laterTimeStr && !task.isCompleted) {
        // 计算剩余时间
        const taskTimeParts = task.dueTime.split(':')
        const taskHour = parseInt(taskTimeParts[0])
        const taskMinute = parseInt(taskTimeParts[1])
        const remainMinutes = (taskHour - currentHour) * 60 + (taskMinute - currentMinute)
        if (remainMinutes <= 0) {
          task.description = `即将开始 · ${task.aquariumName}`
        } else {
          task.description = `${remainMinutes}分钟后 · ${task.aquariumName}`
        }
        upcomingTasks.push(task)
      }
    }

    return upcomingTasks
  }

  // 获取今日所有待办任务（不包括逾期和即将待办）
  public getTodayTasks(): ReminderTask[] {
    const now = new Date()
    const currentHour = now.getHours()
    const currentMinute = now.getMinutes()
    const currentTimeStr = `${currentHour.toString().padStart(2, '0')}:${currentMinute.toString().padStart(2, '0')}`

    // 计算1小时后的时间
    const oneHourLater = new Date(now.getTime() + 60 * 60 * 1000)
    const laterHour = oneHourLater.getHours()
    const laterMinute = oneHourLater.getMinutes()
    const laterTimeStr = `${laterHour.toString().padStart(2, '0')}:${laterMinute.toString().padStart(2, '0')}`

    // 获取今日所有任务
    const allTasks = this.generateTasksForDate(now.getFullYear(), now.getMonth() + 1, now.getDate())

    // 筛选出1小时后的任务（不包括逾期和即将待办）
    const todayTasks: ReminderTask[] = []
    for (let i = 0; i < allTasks.length; i++) {
      const task = allTasks[i]
      // 任务时间在1小时后，且未完成
      if (task.dueTime > laterTimeStr && !task.isCompleted) {
        todayTasks.push(task)
      }
    }

    return todayTasks
  }

  // 获取今日已完成的任务
  public getTodayCompletedTasks(): ReminderTask[] {
    const now = new Date()
    // 获取今日所有任务
    const allTasks = this.generateTasksForDate(now.getFullYear(), now.getMonth() + 1, now.getDate())

    // 筛选出已完成的任务
    const completedTasks: ReminderTask[] = []
    for (let i = 0; i < allTasks.length; i++) {
      const task = allTasks[i]
      if (task.isCompleted) {
        task.description = `${task.dueTime} · ${task.aquariumName}`
        completedTasks.push(task)
      }
    }

    // 按完成时间排序（最近完成的在前）
    completedTasks.sort((a: ReminderTask, b: ReminderTask): number => {
      return b.dueTime.localeCompare(a.dueTime)
    })

    return completedTasks
  }

  public getTomorrowTasks(): ReminderTask[] {
    const tomorrow = new Date()
    tomorrow.setDate(tomorrow.getDate() + 1)
    return this.generateTasksForDate(tomorrow.getFullYear(), tomorrow.getMonth() + 1, tomorrow.getDate())
  }

  // 根据日期生成 ReminderTask 列表 - V2 版本
  private generateTasksForDate(year: number, month: number, day: number): ReminderTask[] {
    const tasks: ReminderTask[] = []
    const enabledReminders = this.getEnabledReminders()
    let taskId = 1000
    const dateStr = `${year}-${month.toString().padStart(2, '0')}-${day.toString().padStart(2, '0')}`

    console.info(`[ReminderStore] generateTasksForDate: ${dateStr}, enabledReminders=${enabledReminders.length}`)

    for (let i = 0; i < enabledReminders.length; i++) {
      const reminder = enabledReminders[i]

      // V2: 检查单个鱼缸ID
      if (reminder.aquariumId <= 0) {
        console.info(`[ReminderStore] Skipping reminder "${reminder.name}" - no aquarium`)
        continue
      }

      const aquarium = aquariumStore.getAquariumById(reminder.aquariumId)
      if (!aquarium) {
        console.info(`[ReminderStore] Skipping reminder "${reminder.name}" - invalid aquarium ${reminder.aquariumId}`)
        continue
      }

      const isOnDate = this.isReminderOnDate(reminder, year, month, day)
      console.info(`[ReminderStore] Checking reminder: ${reminder.name}, times=${reminder.times.length}, isOnDate=${isOnDate}`)

      if (isOnDate) {
        const aquariumName = aquarium.name
        const type = this.getReminderTypeById(reminder.typeId)
        const category = type ? type.category : ''

        // 为每个时间点创建任务
        for (let j = 0; j < reminder.times.length; j++) {
          const time = reminder.times[j]
          const description = `${time} · ${aquariumName}`

          // 生成任务唯一标识
          const taskKey = this.generateTaskKey(dateStr, reminder.id, time, reminder.aquariumId)
          const isCompleted = this.completedTasks.has(taskKey)

          const task = new ReminderTask(
            taskId++,
            reminder.icon,
            reminder.name,
            description,
            reminder.iconColor,
            isCompleted,
            false,
            dateStr,
            time,
            reminder.aquariumId,
            aquariumName,
            category
          )
          task.id = taskId - 1
          tasks.push(task)
        }
      }
    }

    // 按时间排序
    tasks.sort((a: ReminderTask, b: ReminderTask): number => {
      return a.dueTime.localeCompare(b.dueTime)
    })

    return tasks
  }

  // 生成任务唯一标识
  private generateTaskKey(date: string, reminderId: number, time: string, aquariumId: number): string {
    return `${date}_${reminderId}_${time}_${aquariumId}`
  }

  // 根据任务信息完成任务
  public completeTaskByInfo(date: string, reminderId: number, time: string, aquariumId: number): void {
    const taskKey = this.generateTaskKey(date, reminderId, time, aquariumId)
    const now = new Date()
    const completedAt = now.toISOString()

    const record = new TaskCompletionRecord(taskKey, completedAt, reminderId, date, time, aquariumId)
    this.completedTasks.set(taskKey, record)

    // 更新成就进度
    this.updateAchievementProgress(reminderId)

    this.saveToStorage()
    this.notifyListeners()
  }

  // 根据任务对象完成任务
  public completeTask(task: ReminderTask): void {
    // 找到对应的 reminder
    const reminders = this.userReminders.filter((r: UserReminder): boolean => {
      return r.name === task.title && r.aquariumIds.indexOf(task.aquariumId) !== -1
    })

    if (reminders.length > 0) {
      this.completeTaskByInfo(task.dueDate, reminders[0].id, task.dueTime, task.aquariumId)

      // 创建活动日志记录 (Requirements: 4.1, 4.3)
      const reminder = reminders[0]
      const activityType = getActivityTypeForTask(reminder.typeId)
      activityLogStore.addLog(
        task.aquariumId,
        activityType,
        task.title,
        `${task.dueTime} · ${task.aquariumName}`
      ).catch((err: Error) => {
        console.error('[ReminderStore] Failed to add activity log for task completion', err)
      })
    } else {
      // 如果找不到精确匹配，使用任务信息生成 key
      const taskKey = `${task.dueDate}_${task.title}_${task.dueTime}_${task.aquariumId}`
      const now = new Date()
      const record = new TaskCompletionRecord(taskKey, now.toISOString(), 0, task.dueDate, task.dueTime, task.aquariumId)
      this.completedTasks.set(taskKey, record)

      // 根据任务标题尝试更新成就
      this.updateAchievementByTaskTitle(task.title)

      // 创建活动日志记录 (Requirements: 4.1, 4.3)
      // 根据任务标题推断活动类型
      const activityType = this.inferActivityTypeFromTitle(task.title)
      activityLogStore.addLog(
        task.aquariumId,
        activityType,
        task.title,
        `${task.dueTime} · ${task.aquariumName}`
      ).catch((err: Error) => {
        console.error('[ReminderStore] Failed to add activity log for task completion', err)
      })

      this.saveToStorage()
      this.notifyListeners()
    }
  }

  // 根据任务标题推断活动类型 (Requirements: 4.1)
  private inferActivityTypeFromTitle(title: string): ActivityType {
    if (title.includes('喂食')) {
      return 'feeding'
    } else if (title.includes('换水')) {
      return 'water_change'
    } else if (title.includes('水质') || title.includes('测试') || title.includes('水温')) {
      return 'water_test'
    } else if (title.includes('用药') || title.includes('药物')) {
      return 'medication'
    } else if (title.includes('清洗') || title.includes('清洁') || title.includes('维护') ||
               title.includes('滤') || title.includes('修剪') || title.includes('施肥') ||
               title.includes('气泵') || title.includes('CO2') || title.includes('细菌')) {
      return 'maintenance'
    }
    return 'note' // 默认为备注类型
  }

  // 根据任务标题更新成就（用于找不到 reminder 的情况）
  private updateAchievementByTaskTitle(title: string): void {
    // 根据标题关键词判断任务类型
    if (title.includes('喂食')) {
      this.updateFeedingAchievement()
    } else if (title.includes('换水')) {
      this.updateWaterChangeAchievement()
    } else if (title.includes('水质') || title.includes('测试')) {
      this.updateWaterQualityAchievement()
    }

    // 通用成就更新
    this.updateMaintenanceAchievement()
    this.updateReminderAchievement()
    this.updateFirstRecordAchievement()
  }

  // 取消完成任务
  public uncompleteTask(task: ReminderTask): void {
    const reminders = this.userReminders.filter((r: UserReminder): boolean => {
      return r.name === task.title && r.aquariumIds.indexOf(task.aquariumId) !== -1
    })

    if (reminders.length > 0) {
      const taskKey = this.generateTaskKey(task.dueDate, reminders[0].id, task.dueTime, task.aquariumId)
      this.completedTasks.delete(taskKey)
    } else {
      const taskKey = `${task.dueDate}_${task.title}_${task.dueTime}_${task.aquariumId}`
      this.completedTasks.delete(taskKey)
    }
    this.saveToStorage()
    this.notifyListeners()
  }

  // 检查任务是否已完成
  public isTaskCompleted(date: string, reminderId: number, time: string, aquariumId: number): boolean {
    const taskKey = this.generateTaskKey(date, reminderId, time, aquariumId)
    return this.completedTasks.has(taskKey)
  }

  // 获取所有已完成任务记录
  public getCompletedTaskRecords(): TaskCompletionRecord[] {
    const records: TaskCompletionRecord[] = []
    this.completedTasks.forEach((value: TaskCompletionRecord) => {
      records.push(value)
    })
    return records
  }

  // 更新成就进度 - 根据完成的任务类型
  private updateAchievementProgress(reminderId: number): void {
    // 找到对应的提醒
    const reminder = this.userReminders.find((r: UserReminder) => r.id === reminderId)
    if (!reminder) return

    const typeId = reminder.typeId

    // 根据任务类型更新对应成就
    // 喂食相关
    if (typeId === 'feeding') {
      this.updateFeedingAchievement()
    }
    // 换水相关
    else if (typeId === 'water_change') {
      this.updateWaterChangeAchievement()
    }
    // 水质测试相关
    else if (typeId === 'water_test') {
      this.updateWaterQualityAchievement()
    }

    // 更新通用维护成就
    this.updateMaintenanceAchievement()

    // 更新提醒完成成就
    this.updateReminderAchievement()

    // 首次记录成就
    this.updateFirstRecordAchievement()
  }

  // 更新喂食成就 - feeding_14: 连续14天完成喂食
  private updateFeedingAchievement(): void {
    const consecutiveDays = this.getConsecutiveDaysForType('feeding')
    achievementStore.updateProgress('feeding_14', consecutiveDays)
  }

  // 更新换水成就 - water_change_10: 累计10次换水
  private updateWaterChangeAchievement(): void {
    const totalCount = this.getTotalCompletedCountForType('water_change')
    achievementStore.updateProgress('water_change_10', totalCount)
  }

  // 更新水质记录成就 - water_quality_7: 连续7天记录水质
  private updateWaterQualityAchievement(): void {
    const consecutiveDays = this.getConsecutiveDaysForType('water_test')
    achievementStore.updateProgress('water_quality_7', consecutiveDays)
  }

  // 更新维护成就 - maintenance_7/30: 连续维护天数
  private updateMaintenanceAchievement(): void {
    const consecutiveDays = this.getConsecutiveMaintenanceDays()
    achievementStore.updateProgress('maintenance_7', consecutiveDays)
    achievementStore.updateProgress('maintenance_30', consecutiveDays)
  }

  // 更新提醒完成成就 - reminder_10: 连续10个提醒按时完成
  private updateReminderAchievement(): void {
    const consecutiveCount = this.getConsecutiveOnTimeCompletions()
    achievementStore.updateProgress('reminder_10', consecutiveCount)
  }

  // 更新首次记录成就
  private updateFirstRecordAchievement(): void {
    achievementStore.updateProgress('first_record', 1)
  }

  // 获取某类型任务的连续完成天数
  private getConsecutiveDaysForType(typeId: string): number {
    const remindersOfType = this.userReminders.filter((r: UserReminder) => r.typeId === typeId)
    if (remindersOfType.length === 0) return 0

    const today = new Date()
    today.setHours(0, 0, 0, 0)
    let consecutiveDays = 0

    for (let i = 0; i < 365; i++) {
      const checkDate = new Date(today)
      checkDate.setDate(checkDate.getDate() - i)
      const dateStr = `${checkDate.getFullYear()}-${String(checkDate.getMonth() + 1).padStart(2, '0')}-${String(checkDate.getDate()).padStart(2, '0')}`

      let hasCompletedOnDate = false
      for (let j = 0; j < remindersOfType.length; j++) {
        const reminder = remindersOfType[j]
        // 检查该日期是否有该提醒的已完成任务
        let found = false
        this.completedTasks.forEach((record: TaskCompletionRecord) => {
          if (record.reminderId === reminder.id && record.date === dateStr) {
            found = true
          }
        })
        if (found) {
          hasCompletedOnDate = true
          break
        }
      }

      if (hasCompletedOnDate) {
        consecutiveDays++
      } else if (i > 0) {
        // 如果不是今天且没有完成，中断连续
        break
      }
    }

    return consecutiveDays
  }

  // 获取某类型任务的累计完成次数
  private getTotalCompletedCountForType(typeId: string): number {
    const remindersOfType = this.userReminders.filter((r: UserReminder) => r.typeId === typeId)
    if (remindersOfType.length === 0) return 0

    let count = 0
    this.completedTasks.forEach((record: TaskCompletionRecord) => {
      for (let i = 0; i < remindersOfType.length; i++) {
        if (record.reminderId === remindersOfType[i].id) {
          count++
          break
        }
      }
    })

    return count
  }

  // 获取连续维护天数（任意维护任务）
  private getConsecutiveMaintenanceDays(): number {
    const today = new Date()
    today.setHours(0, 0, 0, 0)
    let consecutiveDays = 0

    for (let i = 0; i < 365; i++) {
      const checkDate = new Date(today)
      checkDate.setDate(checkDate.getDate() - i)
      const dateStr = `${checkDate.getFullYear()}-${String(checkDate.getMonth() + 1).padStart(2, '0')}-${String(checkDate.getDate()).padStart(2, '0')}`

      let hasCompletedOnDate = false
      this.completedTasks.forEach((record: TaskCompletionRecord) => {
        if (record.date === dateStr) {
          hasCompletedOnDate = true
        }
      })

      if (hasCompletedOnDate) {
        consecutiveDays++
      } else if (i > 0) {
        break
      }
    }

    return consecutiveDays
  }

  // 获取连续按时完成的提醒数量
  private getConsecutiveOnTimeCompletions(): number {
    // 简化实现：统计最近完成的任务数量
    const records: TaskCompletionRecord[] = []
    this.completedTasks.forEach((record: TaskCompletionRecord) => {
      records.push(record)
    })

    // 按完成时间排序
    records.sort((a: TaskCompletionRecord, b: TaskCompletionRecord) => {
      return new Date(b.completedAt).getTime() - new Date(a.completedAt).getTime()
    })

    // 统计连续按时完成的数量（简化：只要完成就算按时）
    return Math.min(records.length, 10)
  }

  // 根据频率字符串获取天数间隔
  public getFrequencyDays(frequency: string): number {
    if (frequency === '每天') return 1
    if (frequency === '每2天') return 2
    if (frequency === '每3天') return 3
    if (frequency === '每7天') return 7
    if (frequency === '每14天') return 14
    if (frequency === '每30天') return 30
    return 1 // 默认每天
  }

  // 检查指定日期是否有某个提醒的任务 - V2 版本
  public isReminderOnDate(reminder: UserReminder, year: number, month: number, day: number): boolean {
    if (!reminder.enabled) {
      console.info(`[ReminderStore] isReminderOnDate: ${reminder.name} is disabled`)
      return false
    }

    // 如果没有设置时间，返回false
    if (reminder.times.length === 0) {
      console.info(`[ReminderStore] isReminderOnDate: ${reminder.name} has no times`)
      return false
    }

    const targetDate = new Date(year, month - 1, day)

    // V2: 优先使用 frequencyRule
    if (reminder.frequencyRule && reminder.frequencyRule.type) {
      return this.shouldTriggerOnDateV2(reminder.frequencyRule, targetDate, reminder.aquariumId)
    }

    // 兼容旧格式
    const frequencyDays = this.getFrequencyDays(reminder.frequency)

    // V2: 使用单个 aquariumId
    let startDate: Date
    if (reminder.aquariumId > 0) {
      const aquarium = aquariumStore.getAquariumById(reminder.aquariumId)
      if (aquarium && aquarium.createdAt) {
        const parts = aquarium.createdAt.split('-')
        startDate = new Date(parseInt(parts[0]), parseInt(parts[1]) - 1, parseInt(parts[2]))
        console.info(`[ReminderStore] isReminderOnDate: ${reminder.name}, aquariumId=${reminder.aquariumId}, createdAt=${aquarium.createdAt}`)
      } else {
        startDate = new Date()
        startDate.setHours(0, 0, 0, 0)
        console.info(`[ReminderStore] isReminderOnDate: ${reminder.name}, aquarium has no createdAt, using today`)
      }
    } else {
      startDate = new Date()
      startDate.setHours(0, 0, 0, 0)
      console.info(`[ReminderStore] isReminderOnDate: ${reminder.name}, no aquariumId, using today`)
    }

    // 计算从开始日期到目标日期的天数差
    const diffTime = targetDate.getTime() - startDate.getTime()
    const diffDays = Math.floor(diffTime / (1000 * 60 * 60 * 24))

    // 如果目标日期在开始日期之前，返回false
    if (diffDays < 0) {
      console.info(`[ReminderStore] isReminderOnDate: ${reminder.name}, diffDays=${diffDays} < 0, return false`)
      return false
    }

    // 检查是否是频率的整数倍
    const result = diffDays % frequencyDays === 0
    console.info(`[ReminderStore] isReminderOnDate: ${reminder.name}, diffDays=${diffDays}, frequencyDays=${frequencyDays}, result=${result}`)
    return result
  }

  // V2: 使用 FrequencyRule 判断是否触发
  private shouldTriggerOnDateV2(freq: FrequencyRule, targetDate: Date, aquariumId: number): boolean {
    // 首先获取开始日期（所有频率类型都需要检查）
    let startDate: Date
    if (freq.startDate) {
      const parts = freq.startDate.split('-')
      startDate = new Date(parseInt(parts[0]), parseInt(parts[1]) - 1, parseInt(parts[2]))
    } else if (aquariumId > 0) {
      const aquarium = aquariumStore.getAquariumById(aquariumId)
      if (aquarium && aquarium.createdAt) {
        const parts = aquarium.createdAt.split('-')
        startDate = new Date(parseInt(parts[0]), parseInt(parts[1]) - 1, parseInt(parts[2]))
      } else {
        startDate = new Date()
        startDate.setHours(0, 0, 0, 0)
      }
    } else {
      startDate = new Date()
      startDate.setHours(0, 0, 0, 0)
    }

    // 计算目标日期与开始日期的天数差
    const diffTime = targetDate.getTime() - startDate.getTime()
    const diffDays = Math.floor(diffTime / (1000 * 60 * 60 * 24))

    // 如果目标日期在开始日期之前，不触发
    if (diffDays < 0) {
      return false
    }

    switch (freq.type) {
      case 'daily':
        return true  // 已经检查过 diffDays >= 0

      case 'interval':
        return diffDays % freq.interval === 0

      case 'weekly':
        const dayOfWeek = targetDate.getDay()
        return freq.weekDays.indexOf(dayOfWeek) !== -1

      case 'monthly':
        return targetDate.getDate() === freq.monthDay

      default:
        return false
    }
  }

  // 获取指定日期的所有任务 - V2 版本
  public getTasksForDate(year: number, month: number, day: number): ScheduledTask[] {
    const tasks: ScheduledTask[] = []
    const enabledReminders = this.getEnabledReminders()
    const dateStr = `${year}-${month.toString().padStart(2, '0')}-${day.toString().padStart(2, '0')}`

    for (let i = 0; i < enabledReminders.length; i++) {
      const reminder = enabledReminders[i]

      // V2: 检查单个鱼缸ID
      if (reminder.aquariumId <= 0) {
        continue
      }

      const aquarium = aquariumStore.getAquariumById(reminder.aquariumId)
      if (!aquarium) {
        continue
      }

      if (this.isReminderOnDate(reminder, year, month, day)) {
        const aquariumName = aquarium.name

        // 为每个时间点创建任务
        for (let j = 0; j < reminder.times.length; j++) {
          const time = reminder.times[j]
          const taskKey = this.generateTaskKey(dateStr, reminder.id, time, reminder.aquariumId)
          const isCompleted = this.completedTasks.has(taskKey)

          const task = new ScheduledTask(
            reminder.icon,
            reminder.name,
            time,
            reminder.iconColor,
            isCompleted,
            aquariumName
          )
          tasks.push(task)
        }
      }
    }

    // 按时间排序
    tasks.sort((a: ScheduledTask, b: ScheduledTask): number => {
      return a.time.localeCompare(b.time)
    })

    return tasks
  }

  // 检查指定日期是否有任务
  public hasTasksOnDate(year: number, month: number, day: number): boolean {
    const enabledReminders = this.getEnabledReminders()
    for (let i = 0; i < enabledReminders.length; i++) {
      if (this.isReminderOnDate(enabledReminders[i], year, month, day)) {
        return true
      }
    }
    return false
  }

  // 辅助方法
  private getTodayDateString(): string {
    const today = new Date()
    return this.formatDate(today)
  }

  private getTomorrowDateString(): string {
    const tomorrow = new Date()
    tomorrow.setDate(tomorrow.getDate() + 1)
    return this.formatDate(tomorrow)
  }

  private formatDate(date: Date): string {
    const year = date.getFullYear()
    const month = (date.getMonth() + 1).toString().padStart(2, '0')
    const day = date.getDate().toString().padStart(2, '0')
    return `${year}-${month}-${day}`
  }

  public formatDisplayDate(dateStr: string): string {
    const date = new Date(dateStr)
    const month = date.getMonth() + 1
    const day = date.getDate()
    return `${month}月${day}日`
  }

  // ==================== 系统提醒同步 ====================

  // 同步所有启用的提醒到系统
  public async syncAllRemindersToSystem(): Promise<void> {
    const enabledReminders = this.getEnabledReminders()

    for (let i = 0; i < enabledReminders.length; i++) {
      const reminder = enabledReminders[i]
      await this.syncReminderToSystem(reminder)
    }
    console.info(`[ReminderStore] 已同步 ${enabledReminders.length} 个提醒到系统`)
  }

  // 同步单个提醒到系统 - V2 版本
  public async syncReminderToSystem(reminder: UserReminder): Promise<void> {
    if (!reminder.enabled || reminder.times.length === 0) {
      return
    }

    // V2: 检查单个鱼缸ID
    if (reminder.aquariumId <= 0) {
      return
    }

    const aquarium = aquariumStore.getAquariumById(reminder.aquariumId)
    if (!aquarium) {
      return
    }

    const aquariumName = aquarium.name

    // 为每个时间点创建系统提醒
    for (let i = 0; i < reminder.times.length; i++) {
      const time = reminder.times[i]
      const timeParts = time.split(':')
      const hour = parseInt(timeParts[0])
      const minute = parseInt(timeParts[1])

      const reminderId = `${reminder.id}_${time}_${reminder.aquariumId}`
      const content = `${aquariumName} - ${time}`

      // 每天重复的提醒使用闹钟类型
      if (systemReminderService.isDailyReminder(reminder.frequency)) {
        const alarmInfo: LegacyAlarmReminderInfo = {
          id: reminderId,
          title: reminder.name,
          content: content,
          hour: hour,
          minute: minute,
          daysOfWeek: [1, 2, 3, 4, 5, 6, 7],
          enabled: true
        }
        await systemReminderService.publishAlarmReminder(alarmInfo)
      } else {
        // 非每天的提醒，计算下一次触发日期
        const nextDate = this.getNextReminderDate(reminder)
        if (nextDate) {
          await systemReminderService.publishCalendarReminder(
            reminderId,
            reminder.name,
            content,
            nextDate.getFullYear(),
            nextDate.getMonth() + 1,
            nextDate.getDate(),
            hour,
            minute
          )
        }
      }
    }
  }

  // 取消提醒的系统通知 - V2 版本
  public async cancelReminderFromSystem(reminder: UserReminder): Promise<void> {
    // 使用新的 cancelReminder 方法，传入用户提醒ID（number类型）
    await systemReminderService.cancelReminder(reminder.id)
  }

  // 获取下一次提醒日期
  private getNextReminderDate(reminder: UserReminder): Date | null {
    const now = new Date()
    const frequencyDays = this.getFrequencyDays(reminder.frequency)

    // 从今天开始查找下一个符合频率的日期
    for (let i = 0; i <= frequencyDays; i++) {
      const checkDate = new Date(now)
      checkDate.setDate(now.getDate() + i)

      if (this.isReminderOnDate(reminder, checkDate.getFullYear(), checkDate.getMonth() + 1, checkDate.getDate())) {
        return checkDate
      }
    }
    return null
  }

  // 监听器
  public addListener(listener: () => void): void {
    this.listeners.push(listener)
  }

  public removeListener(listener: () => void): void {
    this.listeners = this.listeners.filter((l: () => void) => l !== listener)
  }

  private notifyListeners(): void {
    for (let i = 0; i < this.listeners.length; i++) {
      this.listeners[i]()
    }
  }
}

export const reminderStore = ReminderStore.getInstance()
