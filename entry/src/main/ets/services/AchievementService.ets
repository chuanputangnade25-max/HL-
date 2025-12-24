/**
 * 成绩检测服务
 * 负责检测和更新用户成绩进度
 */

import { achievementStore, AchievementDefinition } from '../model/AchievementModel'
import { activityLogStore, ActivityLog } from '../model/ActivityLogModel'
import { aquariumStore } from '../model/AquariumModel'
import { reminderStore } from '../model/ReminderModel'

// 新达成的成绩回调
type AchievementUnlockedCallback = (definition: AchievementDefinition) => void

class AchievementServiceClass {
  private static instance: AchievementServiceClass
  private onAchievementUnlocked: AchievementUnlockedCallback | null = null

  private constructor() {}

  public static getInstance(): AchievementServiceClass {
    if (!AchievementServiceClass.instance) {
      AchievementServiceClass.instance = new AchievementServiceClass()
    }
    return AchievementServiceClass.instance
  }

  // 设置成绩解锁回调
  setOnAchievementUnlocked(callback: AchievementUnlockedCallback): void {
    this.onAchievementUnlocked = callback
  }

  // 通知成绩解锁
  private notifyUnlocked(id: string): void {
    if (this.onAchievementUnlocked) {
      const definition = achievementStore.getDefinition(id)
      if (definition) {
        this.onAchievementUnlocked(definition)
      }
    }
  }

  // 每日检测
  async dailyCheck(): Promise<void> {
    await this.checkExperienceAchievements()
    await this.checkMaintenanceStreaks()
    await this.checkStabilityAchievements()
  }


  // 检测：初次记录
  async checkFirstRecord(): Promise<void> {
    const logs = activityLogStore.getAllLogs()
    if (logs.length >= 1) {
      const unlocked = await achievementStore.updateProgress('first_record', 1)
      if (unlocked) this.notifyUnlocked('first_record')
    }
  }

  // 检测：换水达人（累计）
  async checkWaterChangeCount(): Promise<void> {
    const logs = activityLogStore.getAllLogs()
    let count = 0
    for (let i = 0; i < logs.length; i++) {
      if (logs[i].type === 'water_change') {
        count++
      }
    }
    const unlocked = await achievementStore.updateProgress('water_change_10', count)
    if (unlocked) this.notifyUnlocked('water_change_10')
  }

  // 检测：长期记录者（累计）
  async checkTotalRecords(): Promise<void> {
    const logs = activityLogStore.getAllLogs()
    const unlocked = await achievementStore.updateProgress('records_100', logs.length)
    if (unlocked) this.notifyUnlocked('records_100')
  }

  // 检测：连续维护天数
  async checkMaintenanceStreaks(): Promise<void> {
    const consecutiveDays = this.calculateConsecutiveMaintenanceDays()

    let unlocked = await achievementStore.updateProgress('maintenance_7', Math.min(consecutiveDays, 7))
    if (unlocked) this.notifyUnlocked('maintenance_7')

    unlocked = await achievementStore.updateProgress('maintenance_30', Math.min(consecutiveDays, 30))
    if (unlocked) this.notifyUnlocked('maintenance_30')
  }

  // 计算连续维护天数
  private calculateConsecutiveMaintenanceDays(): number {
    const logs = activityLogStore.getAllLogs()
    if (logs.length === 0) return 0

    const daySet = new Set<string>()
    for (let i = 0; i < logs.length; i++) {
      const log = logs[i]
      const date = new Date(log.timestamp)
      const dateStr = `${date.getFullYear()}-${date.getMonth() + 1}-${date.getDate()}`
      daySet.add(dateStr)
    }

    let consecutiveDays = 0
    const today = new Date()

    for (let i = 0; i < 365; i++) {
      const checkDate = new Date(today.getTime() - i * 24 * 60 * 60 * 1000)
      const dateStr = `${checkDate.getFullYear()}-${checkDate.getMonth() + 1}-${checkDate.getDate()}`

      if (daySet.has(dateStr)) {
        consecutiveDays++
      } else if (i > 0) {
        break
      }
    }

    return consecutiveDays
  }


  // 检测：喂食规律
  async checkFeedingStreak(): Promise<void> {
    const consecutiveDays = this.calculateConsecutiveFeedingDays()
    const unlocked = await achievementStore.updateProgress('feeding_14', Math.min(consecutiveDays, 14))
    if (unlocked) this.notifyUnlocked('feeding_14')
  }

  // 计算连续喂食天数
  private calculateConsecutiveFeedingDays(): number {
    const logs = activityLogStore.getAllLogs()
    const daySet = new Set<string>()

    for (let i = 0; i < logs.length; i++) {
      if (logs[i].type === 'feeding') {
        const date = new Date(logs[i].timestamp)
        const dateStr = `${date.getFullYear()}-${date.getMonth() + 1}-${date.getDate()}`
        daySet.add(dateStr)
      }
    }

    if (daySet.size === 0) return 0

    let consecutiveDays = 0
    const today = new Date()

    for (let i = 0; i < 30; i++) {
      const checkDate = new Date(today.getTime() - i * 24 * 60 * 60 * 1000)
      const dateStr = `${checkDate.getFullYear()}-${checkDate.getMonth() + 1}-${checkDate.getDate()}`

      if (daySet.has(dateStr)) {
        consecutiveDays++
      } else if (i > 0) {
        break
      }
    }

    return consecutiveDays
  }

  // 检测：计划执行者
  async checkPlanExecutor(): Promise<void> {
    const overdueTasks = reminderStore.getOverdueTasks()
    if (overdueTasks.length > 0) {
      await achievementStore.resetProgress('plan_executor_4w')
      return
    }

    const achievement = achievementStore.getAchievement('plan_executor_4w')
    let currentDays = achievement?.currentValue || 0

    const today = new Date()
    const todayStr = `${today.getFullYear()}-${today.getMonth() + 1}-${today.getDate()}`
    const lastUpdate = achievement?.lastUpdatedAt || 0
    const lastDate = new Date(lastUpdate)
    const lastDateStr = `${lastDate.getFullYear()}-${lastDate.getMonth() + 1}-${lastDate.getDate()}`

    if (todayStr !== lastDateStr) {
      currentDays++
    }

    const unlocked = await achievementStore.updateProgress('plan_executor_4w', Math.min(currentDays, 28))
    if (unlocked) this.notifyUnlocked('plan_executor_4w')
  }


  // 检测稳定型成绩
  async checkStabilityAchievements(): Promise<void> {
    const aquariums = aquariumStore.getAquariums()
    if (aquariums.length === 0) return

    // 多鱼缸管理
    let unlocked = await achievementStore.updateProgress('multi_aquarium', aquariums.length)
    if (unlocked) this.notifyUnlocked('multi_aquarium')

    // 检测每个鱼缸的稳定性
    for (let i = 0; i < aquariums.length; i++) {
      const aquarium = aquariums[i]
      let score = 0
      if (aquarium.status === '优秀') score = 92
      else if (aquarium.status === '良好') score = 80
      else if (aquarium.status === '一般') score = 65
      else if (aquarium.status === '较差') score = 50
      else if (aquarium.status === '危险') score = 30

      if (score >= 70) {
        unlocked = await achievementStore.updateProgress('stability_first_70', score)
        if (unlocked) this.notifyUnlocked('stability_first_70')
      }
    }
  }

  // 检测稳定性评分持续达标
  async checkStabilityStreak(score: number): Promise<void> {
    if (score >= 80) {
      const achievement = achievementStore.getAchievement('stability_80_7')
      let currentDays = achievement?.currentValue || 0
      currentDays++
      const unlocked = await achievementStore.updateProgress('stability_80_7', Math.min(currentDays, 7))
      if (unlocked) this.notifyUnlocked('stability_80_7')
    } else {
      await achievementStore.resetProgress('stability_80_7')
    }

    if (score >= 85) {
      const achievement = achievementStore.getAchievement('stability_85_30')
      let currentDays = achievement?.currentValue || 0
      currentDays++
      const unlocked = await achievementStore.updateProgress('stability_85_30', Math.min(currentDays, 30))
      if (unlocked) this.notifyUnlocked('stability_85_30')
    } else {
      await achievementStore.resetProgress('stability_85_30')
    }
  }

  // 检测风险恢复
  async checkRiskRecovery(previousStatus: string, currentStatus: string): Promise<void> {
    const riskStatuses = ['较差', '危险', '警告', '异常']
    const normalStatuses = ['优秀', '良好', '正常']

    const wasRisk = riskStatuses.includes(previousStatus)
    const isNormal = normalStatuses.includes(currentStatus)

    if (wasRisk && isNormal) {
      const unlocked = await achievementStore.completeAchievement('risk_recovery')
      if (unlocked) this.notifyUnlocked('risk_recovery')
    }
  }


  // 检测经验型成绩
  async checkExperienceAchievements(): Promise<void> {
    const firstUseDate = achievementStore.getFirstUseDate()
    if (firstUseDate === 0) {
      await achievementStore.setFirstUseDate(Date.now())
      return
    }

    const daysSinceFirstUse = Math.floor((Date.now() - firstUseDate) / (24 * 60 * 60 * 1000))

    let unlocked = await achievementStore.updateProgress('experience_30', Math.min(daysSinceFirstUse, 30))
    if (unlocked) this.notifyUnlocked('experience_30')

    unlocked = await achievementStore.updateProgress('experience_100', Math.min(daysSinceFirstUse, 100))
    if (unlocked) this.notifyUnlocked('experience_100')
  }

  // 检测合理换水
  async checkWaterChangeQuality(): Promise<void> {
    const logs = activityLogStore.getAllLogs()
    const waterChangeLogs: ActivityLog[] = []

    for (let i = 0; i < logs.length && waterChangeLogs.length < 3; i++) {
      if (logs[i].type === 'water_change') {
        waterChangeLogs.push(logs[i])
      }
    }

    if (waterChangeLogs.length < 3) return

    let allQualified = true
    for (let i = 0; i < waterChangeLogs.length; i++) {
      const log = waterChangeLogs[i]
      const percentage = log.waterChangePercent
      // 推荐换水比例 20%-30%
      if (percentage < 20 || percentage > 30) {
        allQualified = false
        break
      }
    }

    if (allQualified) {
      const unlocked = await achievementStore.updateProgress('water_change_quality', 3)
      if (unlocked) this.notifyUnlocked('water_change_quality')
    }
  }

  // 检测稳定喂养
  async checkFeedingQuality(): Promise<void> {
    const logs = activityLogStore.getAllLogs()
    const feedingLogs: ActivityLog[] = []

    for (let i = 0; i < logs.length && feedingLogs.length < 10; i++) {
      if (logs[i].type === 'feeding') {
        feedingLogs.push(logs[i])
      }
    }

    if (feedingLogs.length < 10) {
      await achievementStore.updateProgress('feeding_quality', feedingLogs.length)
      return
    }

    let allNormal = true
    for (let i = 0; i < feedingLogs.length; i++) {
      const log = feedingLogs[i]
      const notes = log.notes || ''
      const feedType = log.feedType || ''
      // 检查是否有异常标记
      if (notes.includes('异常') || notes.includes('超量') ||
          feedType.includes('异常') || feedType.includes('超量')) {
        allNormal = false
        break
      }
    }

    if (allNormal) {
      const unlocked = await achievementStore.updateProgress('feeding_quality', 10)
      if (unlocked) this.notifyUnlocked('feeding_quality')
    }
  }

  // 记录活动后触发检测
  async onActivityLogged(log: ActivityLog): Promise<void> {
    await this.checkFirstRecord()
    await this.checkTotalRecords()

    if (log.type === 'feeding') {
      await this.checkFeedingStreak()
      await this.checkFeedingQuality()
    } else if (log.type === 'water_change') {
      await this.checkWaterChangeCount()
      await this.checkWaterChangeQuality()
    }

    await this.checkMaintenanceStreaks()
  }

  // 任务完成后触发检测
  async onTaskCompleted(): Promise<void> {
    await this.checkPlanExecutor()
  }

  // 稳定性评分更新后触发检测
  async onStabilityScoreUpdated(score: number, previousStatus: string, currentStatus: string): Promise<void> {
    await this.checkStabilityAchievements()
    await this.checkStabilityStreak(score)
    await this.checkRiskRecovery(previousStatus, currentStatus)
  }
}

export const achievementService = AchievementServiceClass.getInstance()
