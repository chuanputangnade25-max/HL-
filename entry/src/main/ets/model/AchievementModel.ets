/**
 * 成绩系统数据模型
 * 用于记录用户养鱼过程中的长期维护表现和养护成果
 */

import { preferences } from '@kit.ArkData'
import { common } from '@kit.AbilityKit'

// 成绩类型
export type AchievementType = 'maintenance' | 'stability' | 'experience' | 'quality'

// 成绩状态
export type AchievementStatus = 'locked' | 'in_progress' | 'completed'

// 检测类型
export type CheckType = 'cumulative' | 'consecutive' | 'threshold' | 'consecutive_threshold' | 'duration' | 'event'

// 成绩定义类
export class AchievementDefinition {
  id: string = ''
  title: string = ''
  description: string = ''
  type: AchievementType = 'maintenance'
  icon: string = ''
  targetValue: number = 0
  unit: string = ''
  checkType: CheckType = 'cumulative'
  thresholdValue: number = 0

  constructor(
    id: string,
    title: string,
    description: string,
    type: AchievementType,
    icon: string,
    targetValue: number,
    unit: string,
    checkType: CheckType,
    thresholdValue: number = 0
  ) {
    this.id = id
    this.title = title
    this.description = description
    this.type = type
    this.icon = icon
    this.targetValue = targetValue
    this.unit = unit
    this.checkType = checkType
    this.thresholdValue = thresholdValue
  }
}

// 用户成绩记录
export class UserAchievement {
  id: string = ''
  status: AchievementStatus = 'locked'
  currentValue: number = 0
  targetValue: number = 0
  startedAt: number = 0
  achievedAt: number = 0
  aquariumId: number = 0
  lastUpdatedAt: number = 0

  constructor(id: string = '', targetValue: number = 0) {
    this.id = id
    this.targetValue = targetValue
    this.lastUpdatedAt = Date.now()
  }
}

// 成绩统计数据类
export class AchievementStats {
  totalCompleted: number = 0
  monthlyCompleted: number = 0
  inProgress: number = 0
  firstUseDate: number = 0
}

// 成绩与用户数据组合类
export class AchievementWithUser {
  definition: AchievementDefinition
  userAchievement: UserAchievement

  constructor(definition: AchievementDefinition, userAchievement: UserAchievement) {
    this.definition = definition
    this.userAchievement = userAchievement
  }
}

// 成绩类型配色
export class AchievementTypeColors {
  static readonly maintenance: string = '#3b82f6'
  static readonly stability: string = '#14b8a6'
  static readonly experience: string = '#36e27b'
  static readonly quality: string = '#f97316'

  static getColor(type: AchievementType): string {
    if (type === 'maintenance') return AchievementTypeColors.maintenance
    if (type === 'stability') return AchievementTypeColors.stability
    if (type === 'experience') return AchievementTypeColors.experience
    return AchievementTypeColors.quality
  }
}


// 创建成绩定义的辅助函数
function createDefinition(
  id: string,
  title: string,
  description: string,
  type: AchievementType,
  icon: string,
  targetValue: number,
  unit: string,
  checkType: CheckType,
  thresholdValue: number = 0
): AchievementDefinition {
  return new AchievementDefinition(id, title, description, type, icon, targetValue, unit, checkType, thresholdValue)
}

// 获取所有成绩定义
export function getAchievementDefinitions(): AchievementDefinition[] {
  const definitions: AchievementDefinition[] = []

  // 维护型成绩（8 项）
  definitions.push(createDefinition('first_record', '初次记录', '完成第一次养鱼记录', 'maintenance', '📝', 1, '次', 'cumulative'))
  definitions.push(createDefinition('maintenance_7', '连续 7 天维护', '连续 7 天完成至少 1 项维护任务', 'maintenance', '💪', 7, '天', 'consecutive'))
  definitions.push(createDefinition('maintenance_30', '连续 30 天维护', '连续 30 天保持日常养护', 'maintenance', '🏆', 30, '天', 'consecutive'))
  definitions.push(createDefinition('reminder_10', '提醒不漏', '连续 10 个提醒任务按时完成', 'maintenance', '⏰', 10, '次', 'consecutive'))
  definitions.push(createDefinition('water_change_10', '换水达人', '累计完成 10 次换水', 'maintenance', '🚿', 10, '次', 'cumulative'))
  definitions.push(createDefinition('feeding_14', '喂食规律', '连续 14 天完成喂食记录', 'maintenance', '🍽️', 14, '天', 'consecutive'))
  definitions.push(createDefinition('water_quality_7', '水质记录习惯', '连续 7 天记录水质参数', 'maintenance', '📊', 7, '天', 'consecutive'))
  definitions.push(createDefinition('plan_executor_4w', '计划执行者', '连续 4 周无维护任务逾期', 'maintenance', '✅', 28, '天', 'consecutive'))

  // 稳定型成绩（6 项）
  definitions.push(createDefinition('stability_first_70', '稳定起步', '鱼缸稳定性评分首次达到 70 分', 'stability', '🌱', 70, '分', 'threshold'))
  definitions.push(createDefinition('stability_80_7', '稳定养护', '稳定性评分 ≥ 80 分持续 7 天', 'stability', '💧', 7, '天', 'consecutive_threshold', 80))
  definitions.push(createDefinition('stability_85_30', '长期稳定', '稳定性评分 ≥ 85 分持续 30 天', 'stability', '🏅', 30, '天', 'consecutive_threshold', 85))
  definitions.push(createDefinition('risk_recovery', '风险恢复', '鱼缸从"警告/异常"状态恢复至"正常"', 'stability', '🔄', 1, '次', 'event'))
  definitions.push(createDefinition('temp_stable_7', '水温稳定', '水温连续 7 天保持在安全范围', 'stability', '🌡️', 7, '天', 'consecutive'))
  definitions.push(createDefinition('ph_stable_7', '水质平衡', 'pH 连续 7 天在推荐区间', 'stability', '⚖️', 7, '天', 'consecutive'))

  // 经验型成绩（4 项）
  definitions.push(createDefinition('experience_30', '养鱼满月', '开始养鱼满 30 天', 'experience', '🐟', 30, '天', 'duration'))
  definitions.push(createDefinition('experience_100', '养鱼百日', '坚持养鱼 100 天', 'experience', '🐠', 100, '天', 'duration'))
  definitions.push(createDefinition('multi_aquarium', '多鱼缸管理', '同时管理 2 个及以上鱼缸', 'experience', '🏠', 2, '个', 'threshold'))
  definitions.push(createDefinition('records_100', '长期记录者', '累计维护记录达到 100 条', 'experience', '📚', 100, '条', 'cumulative'))

  // 质量型成绩（2 项）
  definitions.push(createDefinition('water_change_quality', '合理换水', '连续 3 次换水比例处于推荐区间', 'quality', '💎', 3, '次', 'consecutive'))
  definitions.push(createDefinition('feeding_quality', '稳定喂养', '连续 10 次喂食无异常标记', 'quality', '⭐', 10, '次', 'consecutive'))

  return definitions
}

// 用户成绩存储数据
class UserAchievementData {
  id: string = ''
  status: string = 'locked'
  currentValue: number = 0
  targetValue: number = 0
  startedAt: number = 0
  achievedAt: number = 0
  aquariumId: number = 0
  lastUpdatedAt: number = 0
}

// 统计数据存储
class StatsData {
  totalCompleted: number = 0
  monthlyCompleted: number = 0
  inProgress: number = 0
  firstUseDate: number = 0
}

// ========== 成绩存储类 ==========
class AchievementStoreClass {
  private static instance: AchievementStoreClass
  private achievements: Map<string, UserAchievement> = new Map()
  private stats: AchievementStats = new AchievementStats()
  private initialized: boolean = false
  private listeners: Array<() => void> = []
  private achievementListeners: Array<(definition: AchievementDefinition) => void> = []
  private preferencesInstance: preferences.Preferences | null = null
  private definitions: AchievementDefinition[] = []

  private constructor() {
    this.definitions = getAchievementDefinitions()
  }

  public static getInstance(): AchievementStoreClass {
    if (!AchievementStoreClass.instance) {
      AchievementStoreClass.instance = new AchievementStoreClass()
    }
    return AchievementStoreClass.instance
  }

  // 初始化
  async init(context: common.UIAbilityContext): Promise<void> {
    if (this.initialized) return

    try {
      this.preferencesInstance = await preferences.getPreferences(context, 'achievement_store')
      await this.loadFromStorage()
      this.initialized = true
    } catch (err) {
      console.error('AchievementStore init failed:', JSON.stringify(err))
    }
  }

  // 从存储加载
  private async loadFromStorage(): Promise<void> {
    if (!this.preferencesInstance) return

    try {
      const achievementsJson = await this.preferencesInstance.get('achievements', '[]') as string
      const statsJson = await this.preferencesInstance.get('stats', '{}') as string

      const achievementsArr = JSON.parse(achievementsJson) as UserAchievementData[]
      for (let i = 0; i < achievementsArr.length; i++) {
        const data = achievementsArr[i]
        const achievement = new UserAchievement(data.id, data.targetValue)
        achievement.status = data.status as AchievementStatus
        achievement.currentValue = data.currentValue
        achievement.startedAt = data.startedAt
        achievement.achievedAt = data.achievedAt
        achievement.aquariumId = data.aquariumId
        achievement.lastUpdatedAt = data.lastUpdatedAt
        this.achievements.set(data.id, achievement)
      }

      const statsObj = JSON.parse(statsJson) as StatsData
      if (statsObj.firstUseDate) {
        this.stats.totalCompleted = statsObj.totalCompleted
        this.stats.monthlyCompleted = statsObj.monthlyCompleted
        this.stats.inProgress = statsObj.inProgress
        this.stats.firstUseDate = statsObj.firstUseDate
      }
    } catch (err) {
      console.error('AchievementStore loadFromStorage failed:', JSON.stringify(err))
    }
  }

  // 保存到存储
  private async saveToStorage(): Promise<void> {
    if (!this.preferencesInstance) return

    try {
      const achievementsArr: UserAchievementData[] = []
      this.achievements.forEach((value: UserAchievement) => {
        const data = new UserAchievementData()
        data.id = value.id
        data.status = value.status
        data.currentValue = value.currentValue
        data.targetValue = value.targetValue
        data.startedAt = value.startedAt
        data.achievedAt = value.achievedAt
        data.aquariumId = value.aquariumId
        data.lastUpdatedAt = value.lastUpdatedAt
        achievementsArr.push(data)
      })

      await this.preferencesInstance.put('achievements', JSON.stringify(achievementsArr))

      const statsData = new StatsData()
      statsData.totalCompleted = this.stats.totalCompleted
      statsData.monthlyCompleted = this.stats.monthlyCompleted
      statsData.inProgress = this.stats.inProgress
      statsData.firstUseDate = this.stats.firstUseDate
      await this.preferencesInstance.put('stats', JSON.stringify(statsData))

      await this.preferencesInstance.flush()
    } catch (err) {
      console.error('AchievementStore saveToStorage failed:', JSON.stringify(err))
    }
  }

  // 获取成绩定义
  getDefinition(id: string): AchievementDefinition | null {
    for (let i = 0; i < this.definitions.length; i++) {
      if (this.definitions[i].id === id) {
        return this.definitions[i]
      }
    }
    return null
  }

  // 获取用户成绩
  getAchievement(id: string): UserAchievement | null {
    return this.achievements.get(id) || null
  }

  // 获取或创建用户成绩
  getOrCreateAchievement(id: string): UserAchievement {
    let achievement = this.achievements.get(id)
    if (!achievement) {
      const definition = this.getDefinition(id)
      if (definition) {
        achievement = new UserAchievement(id, definition.targetValue)
      } else {
        achievement = new UserAchievement(id, 0)
      }
      this.achievements.set(id, achievement)
    }
    return achievement
  }

  // 更新成绩进度
  async updateProgress(id: string, currentValue: number): Promise<boolean> {
    const achievement = this.getOrCreateAchievement(id)
    const wasCompleted = achievement.status === 'completed'
    achievement.currentValue = currentValue
    achievement.lastUpdatedAt = Date.now()

    if (achievement.status === 'locked' && currentValue > 0) {
      achievement.status = 'in_progress'
      achievement.startedAt = Date.now()
    }

    // 检查是否达成
    if (!wasCompleted && currentValue >= achievement.targetValue) {
      achievement.status = 'completed'
      achievement.achievedAt = Date.now()
      this.stats.totalCompleted++
      this.updateMonthlyCompleted()
      await this.saveToStorage()
      this.notifyListeners()

      // 通知成就达成
      const definition = this.getDefinition(id)
      if (definition) {
        this.notifyAchievementUnlocked(definition)
      }

      return true
    }

    await this.saveToStorage()
    this.notifyListeners()
    return false
  }

  // 直接完成成绩
  async completeAchievement(id: string): Promise<boolean> {
    const achievement = this.getOrCreateAchievement(id)
    if (achievement.status === 'completed') return false

    achievement.status = 'completed'
    achievement.currentValue = achievement.targetValue
    achievement.achievedAt = Date.now()
    achievement.lastUpdatedAt = Date.now()

    this.stats.totalCompleted++
    this.updateMonthlyCompleted()
    await this.saveToStorage()
    this.notifyListeners()
    return true
  }

  // 重置进度
  async resetProgress(id: string): Promise<void> {
    const achievement = this.achievements.get(id)
    if (achievement && achievement.status !== 'completed') {
      achievement.currentValue = 0
      achievement.status = 'locked'
      achievement.startedAt = 0
      achievement.lastUpdatedAt = Date.now()
      await this.saveToStorage()
      this.notifyListeners()
    }
  }

  // 更新本月完成数
  private updateMonthlyCompleted(): void {
    const now = new Date()
    const monthStart = new Date(now.getFullYear(), now.getMonth(), 1).getTime()

    let count = 0
    this.achievements.forEach((achievement: UserAchievement) => {
      if (achievement.status === 'completed' && achievement.achievedAt >= monthStart) {
        count++
      }
    })
    this.stats.monthlyCompleted = count
  }

  // 获取所有成绩
  getAllAchievements(): AchievementWithUser[] {
    const result: AchievementWithUser[] = []
    for (let i = 0; i < this.definitions.length; i++) {
      const definition = this.definitions[i]
      const userAchievement = this.getOrCreateAchievement(definition.id)
      result.push(new AchievementWithUser(definition, userAchievement))
    }
    return result
  }

  // 获取已完成成绩
  getCompletedAchievements(): AchievementWithUser[] {
    return this.getAllAchievements().filter((item: AchievementWithUser) => item.userAchievement.status === 'completed')
  }

  // 获取进行中成绩
  getInProgressAchievements(): AchievementWithUser[] {
    return this.getAllAchievements().filter((item: AchievementWithUser) => item.userAchievement.status === 'in_progress')
  }

  // 获取统计数据
  getStats(): AchievementStats {
    this.stats.inProgress = this.getInProgressAchievements().length
    const result = new AchievementStats()
    result.totalCompleted = this.stats.totalCompleted
    result.monthlyCompleted = this.stats.monthlyCompleted
    result.inProgress = this.stats.inProgress
    result.firstUseDate = this.stats.firstUseDate
    return result
  }

  // 设置首次使用日期
  async setFirstUseDate(date: number): Promise<void> {
    if (this.stats.firstUseDate === 0) {
      this.stats.firstUseDate = date
      await this.saveToStorage()
    }
  }

  // 获取首次使用日期
  getFirstUseDate(): number {
    return this.stats.firstUseDate
  }

  // 添加监听器
  addListener(listener: () => void): void {
    if (!this.listeners.includes(listener)) {
      this.listeners.push(listener)
    }
  }

  // 移除监听器
  removeListener(listener: () => void): void {
    const index = this.listeners.indexOf(listener)
    if (index !== -1) {
      this.listeners.splice(index, 1)
    }
  }

  // 通知监听器
  private notifyListeners(): void {
    for (let i = 0; i < this.listeners.length; i++) {
      try {
        this.listeners[i]()
      } catch (err) {
        console.error('AchievementStore listener error:', JSON.stringify(err))
      }
    }
  }

  // 添加成就达成监听器
  addAchievementListener(listener: (definition: AchievementDefinition) => void): void {
    if (!this.achievementListeners.includes(listener)) {
      this.achievementListeners.push(listener)
    }
  }

  // 移除成就达成监听器
  removeAchievementListener(listener: (definition: AchievementDefinition) => void): void {
    const index = this.achievementListeners.indexOf(listener)
    if (index !== -1) {
      this.achievementListeners.splice(index, 1)
    }
  }

  // 通知成就达成
  private notifyAchievementUnlocked(definition: AchievementDefinition): void {
    for (let i = 0; i < this.achievementListeners.length; i++) {
      try {
        this.achievementListeners[i](definition)
      } catch (err) {
        console.error('AchievementStore achievement listener error:', JSON.stringify(err))
      }
    }
  }
}

export const achievementStore = AchievementStoreClass.getInstance()
