// 活动日志数据模型
import { preferences } from '@kit.ArkData'
import { common } from '@kit.AbilityKit'

// 活动类型
export type ActivityType = 'water_change' | 'feeding' | 'water_test' | 'add_fish' | 'remove_fish' | 'maintenance' | 'medication' | 'ble_sync' | 'note'

// 活动日志记录
export class ActivityLog {
  id: number = 0
  aquariumId: number = 0
  type: ActivityType = 'note'
  timestamp: number = 0
  title: string = ''
  description: string = ''
  icon: string = ''
  iconBgColor: string = ''
  // 换水相关
  waterChangePercent: number = 0
  // 喂食相关
  feedType: string = ''
  feedAmount: string = ''
  // 水质测试相关
  temperature: number = 0
  ph: number = 0
  ammonia: number = 0
  nitrite: number = 0
  // 鱼只相关
  fishName: string = ''
  fishCount: number = 0
  // 备注
  notes: string = ''

  constructor() {}
}

// 活动类型配置
export class ActivityTypeConfig {
  type: ActivityType
  name: string
  icon: string
  iconBgColor: string

  constructor(type: ActivityType, name: string, icon: string, iconBgColor: string) {
    this.type = type
    this.name = name
    this.icon = icon
    this.iconBgColor = iconBgColor
  }
}

// 活动类型配置列表
export const ACTIVITY_CONFIGS: ActivityTypeConfig[] = [
  new ActivityTypeConfig('water_change', '换水', '💧', '#14b8a6'),
  new ActivityTypeConfig('feeding', '喂食', '🍽️', '#f97316'),
  new ActivityTypeConfig('water_test', '水质测试', '🧪', '#a855f7'),
  new ActivityTypeConfig('add_fish', '添加鱼只', '🐟', '#36e27b'),
  new ActivityTypeConfig('remove_fish', '移除鱼只', '🐟', '#ef4444'),
  new ActivityTypeConfig('maintenance', '设备维护', '🔧', '#6b7280'),
  new ActivityTypeConfig('medication', '用药治疗', '💊', '#ec4899'),
  new ActivityTypeConfig('ble_sync', '蓝牙同步', '📶', '#3b82f6'),
  new ActivityTypeConfig('note', '备注', '📝', '#3b82f6')
]


// 活动日志存储管理
class ActivityLogStore {
  private static instance: ActivityLogStore
  private logs: ActivityLog[] = []
  private nextId: number = 1
  private dataStore: preferences.Preferences | null = null
  private isInitialized: boolean = false
  private static readonly STORE_NAME = 'activity_log_store'
  private static readonly KEY_LOGS = 'logs'
  private static readonly KEY_NEXT_ID = 'next_id'

  private constructor() {
    this.initSampleData()
  }

  // 初始化样品数据
  private initSampleData(): void {
    const now = Date.now()
    const dayMs = 24 * 60 * 60 * 1000

    // 样品鱼缸的示例日志
    const log1 = new ActivityLog()
    log1.id = 1
    log1.aquariumId = 1
    log1.type = 'water_change'
    log1.timestamp = now - 0 * dayMs + 10 * 60 * 60 * 1000 // 今天10:00
    log1.title = '换水 (20%)'
    log1.description = '参数稳定'
    log1.icon = '💧'
    log1.iconBgColor = '#14b8a6'
    log1.waterChangePercent = 20

    const log2 = new ActivityLog()
    log2.id = 2
    log2.aquariumId = 1
    log2.type = 'feeding'
    log2.timestamp = now - 1 * dayMs + 18.5 * 60 * 60 * 1000 // 昨天18:30
    log2.title = '喂食'
    log2.description = '薄片 & 血虫'
    log2.icon = '🍽️'
    log2.iconBgColor = '#f97316'
    log2.feedType = '薄片 & 血虫'

    const log3 = new ActivityLog()
    log3.id = 3
    log3.aquariumId = 1
    log3.type = 'water_test'
    log3.timestamp = now - 3 * dayMs + 16.25 * 60 * 60 * 1000 // 3天前16:15
    log3.title = '水质测试'
    log3.description = '氨: 0ppm, 亚硝酸盐: 0ppm'
    log3.icon = '🧪'
    log3.iconBgColor = '#a855f7'
    log3.ammonia = 0
    log3.nitrite = 0

    this.logs = [log1, log2, log3]
    this.nextId = 4
  }

  public static getInstance(): ActivityLogStore {
    if (!ActivityLogStore.instance) {
      ActivityLogStore.instance = new ActivityLogStore()
    }
    return ActivityLogStore.instance
  }

  // 初始化存储
  public async initStorage(context: common.UIAbilityContext): Promise<void> {
    if (this.isInitialized) return

    try {
      this.dataStore = await preferences.getPreferences(context, ActivityLogStore.STORE_NAME)
      await this.loadFromStorage()
      this.isInitialized = true
    } catch (err) {
      console.error('ActivityLogStore: Failed to init storage', err)
    }
  }

  // 从存储加载数据
  private async loadFromStorage(): Promise<void> {
    if (!this.dataStore) return

    try {
      const logsJson = await this.dataStore.get(ActivityLogStore.KEY_LOGS, '') as string
      const nextId = await this.dataStore.get(ActivityLogStore.KEY_NEXT_ID, 1) as number

      if (logsJson && logsJson.length > 0) {
        const parsed = JSON.parse(logsJson) as ActivityLog[]
        this.logs = parsed
        this.nextId = nextId
      }
    } catch (err) {
      console.error('ActivityLogStore: Failed to load from storage', err)
    }
  }

  // 保存到存储
  private async saveToStorage(): Promise<void> {
    if (!this.dataStore) return

    try {
      await this.dataStore.put(ActivityLogStore.KEY_LOGS, JSON.stringify(this.logs))
      await this.dataStore.put(ActivityLogStore.KEY_NEXT_ID, this.nextId)
      await this.dataStore.flush()
    } catch (err) {
      console.error('ActivityLogStore: Failed to save to storage', err)
    }
  }

  // 获取活动类型配置
  public getActivityConfig(type: ActivityType): ActivityTypeConfig {
    const config = ACTIVITY_CONFIGS.find((c: ActivityTypeConfig) => c.type === type)
    return config || new ActivityTypeConfig('note', '备注', '📝', '#3b82f6')
  }

  // 添加活动日志
  public async addLog(
    aquariumId: number,
    type: ActivityType,
    title: string,
    description: string,
    extraData?: Partial<ActivityLog>
  ): Promise<ActivityLog> {
    const config = this.getActivityConfig(type)
    const log = new ActivityLog()
    log.id = this.nextId++
    log.aquariumId = aquariumId
    log.type = type
    log.timestamp = Date.now()
    log.title = title
    log.description = description
    log.icon = config.icon
    log.iconBgColor = config.iconBgColor

    // 应用额外数据
    if (extraData) {
      if (extraData.waterChangePercent) log.waterChangePercent = extraData.waterChangePercent
      if (extraData.feedType) log.feedType = extraData.feedType
      if (extraData.feedAmount) log.feedAmount = extraData.feedAmount
      if (extraData.temperature) log.temperature = extraData.temperature
      if (extraData.ph) log.ph = extraData.ph
      if (extraData.ammonia) log.ammonia = extraData.ammonia
      if (extraData.nitrite) log.nitrite = extraData.nitrite
      if (extraData.fishName) log.fishName = extraData.fishName
      if (extraData.fishCount) log.fishCount = extraData.fishCount
      if (extraData.notes) log.notes = extraData.notes
    }

    this.logs.unshift(log) // 添加到开头
    await this.saveToStorage()
    return log
  }

  // 记录换水
  public async logWaterChange(aquariumId: number, percent: number): Promise<ActivityLog> {
    return this.addLog(
      aquariumId,
      'water_change',
      `换水 (${percent}%)`,
      '已完成',
      { waterChangePercent: percent }
    )
  }

  // 记录喂食
  public async logFeeding(aquariumId: number, feedType: string, amount: string = ''): Promise<ActivityLog> {
    return this.addLog(
      aquariumId,
      'feeding',
      '喂食',
      feedType,
      { feedType: feedType, feedAmount: amount }
    )
  }

  // 记录水质测试
  public async logWaterTest(
    aquariumId: number,
    temperature: number,
    ph: number,
    ammonia: number = 0,
    nitrite: number = 0
  ): Promise<ActivityLog> {
    let desc = `温度: ${temperature}°C, pH: ${ph}`
    if (ammonia > 0 || nitrite > 0) {
      desc = `氨: ${ammonia}ppm, 亚硝酸盐: ${nitrite}ppm`
    }
    return this.addLog(
      aquariumId,
      'water_test',
      '水质测试',
      desc,
      { temperature: temperature, ph: ph, ammonia: ammonia, nitrite: nitrite }
    )
  }

  // 记录添加鱼只
  public async logAddFish(aquariumId: number, fishName: string, count: number): Promise<ActivityLog> {
    return this.addLog(
      aquariumId,
      'add_fish',
      '添加鱼只',
      `${fishName} × ${count}`,
      { fishName: fishName, fishCount: count }
    )
  }

  // 记录移除鱼只
  public async logRemoveFish(aquariumId: number, fishName: string, count: number, reason: string = ''): Promise<ActivityLog> {
    const desc = reason ? `${fishName} × ${count} (${reason})` : `${fishName} × ${count}`
    return this.addLog(
      aquariumId,
      'remove_fish',
      '移除鱼只',
      desc,
      { fishName: fishName, fishCount: count, notes: reason }
    )
  }

  // 记录设备维护
  public async logMaintenance(aquariumId: number, description: string): Promise<ActivityLog> {
    return this.addLog(aquariumId, 'maintenance', '设备维护', description)
  }

  // 记录蓝牙同步
  public async logBleSync(aquariumId: number, deviceName: string): Promise<ActivityLog> {
    return this.addLog(aquariumId, 'ble_sync', '蓝牙同步', `已同步 ${deviceName}`)
  }

  // 获取指定鱼缸的活动日志
  public getLogsByAquarium(aquariumId: number, limit: number = 50): ActivityLog[] {
    return this.logs
      .filter((log: ActivityLog) => log.aquariumId === aquariumId)
      .slice(0, limit)
  }

  // 获取所有鱼缸的最近日志（按时间排序）
  public getRecentLogs(limit: number = 3): ActivityLog[] {
    return this.logs.slice(0, limit)
  }

  // 获取指定时间范围的日志
  public getLogsByTimeRange(aquariumId: number, startTime: number, endTime: number): ActivityLog[] {
    return this.logs.filter((log: ActivityLog) =>
      log.aquariumId === aquariumId &&
      log.timestamp >= startTime &&
      log.timestamp <= endTime
    )
  }

  // 获取最近N天的换水次数
  public getWaterChangeCount(aquariumId: number, days: number): number {
    const startTime = Date.now() - days * 24 * 60 * 60 * 1000
    return this.logs.filter((log: ActivityLog) =>
      log.aquariumId === aquariumId &&
      log.type === 'water_change' &&
      log.timestamp >= startTime
    ).length
  }

  // 获取最近N天的喂食次数
  public getFeedingCount(aquariumId: number, days: number): number {
    const startTime = Date.now() - days * 24 * 60 * 60 * 1000
    return this.logs.filter((log: ActivityLog) =>
      log.aquariumId === aquariumId &&
      log.type === 'feeding' &&
      log.timestamp >= startTime
    ).length
  }

  // 获取上次换水时间
  public getLastWaterChangeTime(aquariumId: number): number {
    const waterChangeLogs = this.logs.filter((log: ActivityLog) =>
      log.aquariumId === aquariumId && log.type === 'water_change'
    )
    if (waterChangeLogs.length > 0) {
      return waterChangeLogs[0].timestamp
    }
    return 0
  }

  // 获取上次喂食时间
  public getLastFeedingTime(aquariumId: number): number {
    const feedingLogs = this.logs.filter((log: ActivityLog) =>
      log.aquariumId === aquariumId && log.type === 'feeding'
    )
    if (feedingLogs.length > 0) {
      return feedingLogs[0].timestamp
    }
    return 0
  }

  // 获取所有鱼缸的喂食总次数
  public getTotalFeedingCount(): number {
    return this.logs.filter((log: ActivityLog) => log.type === 'feeding').length
  }

  // 获取所有鱼缸的换水总次数
  public getTotalWaterChangeCount(): number {
    return this.logs.filter((log: ActivityLog) => log.type === 'water_change').length
  }

  // 获取所有移除的鱼只总数
  public getTotalRemovedFishCount(): number {
    let total = 0
    this.logs.filter((log: ActivityLog) => log.type === 'remove_fish').forEach((log: ActivityLog) => {
      total += log.fishCount || 0
    })
    return total
  }

  // 获取所有添加的鱼只总数
  public getTotalAddedFishCount(): number {
    let total = 0
    this.logs.filter((log: ActivityLog) => log.type === 'add_fish').forEach((log: ActivityLog) => {
      total += log.fishCount || 0
    })
    return total
  }

  // 删除日志
  public async deleteLog(logId: number): Promise<void> {
    this.logs = this.logs.filter((log: ActivityLog) => log.id !== logId)
    await this.saveToStorage()
  }

  // 清空指定鱼缸的日志
  public async clearLogsByAquarium(aquariumId: number): Promise<void> {
    this.logs = this.logs.filter((log: ActivityLog) => log.aquariumId !== aquariumId)
    await this.saveToStorage()
  }
}

export const activityLogStore = ActivityLogStore.getInstance()
