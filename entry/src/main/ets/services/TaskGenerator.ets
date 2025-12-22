// 任务生成服务
import { FrequencyRule, TaskInstance, FrequencyType } from '../model/ReminderTypes'
import { aquariumStore } from '../model/AquariumModel'

// 用户提醒接口（避免循环依赖）
interface ReminderData {
  id: number
  typeId: string
  aquariumId: number
  enabled: boolean
  frequency: FrequencyRule
  times: string[]
  icon: string
  name: string
  iconColor: string
}

// 提醒类型接口
interface ReminderTypeData {
  category: string
}

// 类型查找函数类型
type TypeLookupFn = (typeId: string) => ReminderTypeData | undefined

export class TaskGenerator {
  private cache: Map<string, TaskInstance[]> = new Map()
  private lastRemindersHash: string = ''

  // 生成指定日期的任务列表
  generateTasksForDate(
    date: string,
    reminders: ReminderData[],
    getTypeById: TypeLookupFn
  ): TaskInstance[] {
    const cacheKey = `${date}_${this.getRemindersHash(reminders)}`

    if (this.cache.has(cacheKey)) {
      const cached = this.cache.get(cacheKey)
      if (cached) {
        return cached
      }
    }

    const tasks: TaskInstance[] = []

    for (let i = 0; i < reminders.length; i++) {
      const reminder = reminders[i]

      if (!reminder.enabled) continue
      if (!this.isValidAquarium(reminder.aquariumId)) continue
      if (!this.shouldTriggerOnDate(reminder.frequency, date)) continue

      const aquarium = aquariumStore.getAquariumById(reminder.aquariumId)
      if (!aquarium) continue

      const type = getTypeById(reminder.typeId)
      const category = type ? type.category : ''

      for (let j = 0; j < reminder.times.length; j++) {
        const time = reminder.times[j]
        const task = this.createTaskInstance(
          reminder,
          date,
          time,
          aquarium.name,
          category
        )
        tasks.push(task)
      }
    }

    // 按时间排序
    tasks.sort((a: TaskInstance, b: TaskInstance): number => {
      return a.time.localeCompare(b.time)
    })

    this.cache.set(cacheKey, tasks)
    return tasks
  }

  // 判断提醒是否应该在指定日期触发
  shouldTriggerOnDate(freq: FrequencyRule, date: string): boolean {
    const targetDate = this.parseDate(date)

    // 首先检查开始日期（所有频率类型都需要检查）
    let startDate: Date
    if (freq.startDate) {
      startDate = this.parseDate(freq.startDate)
    } else {
      // 如果没有 startDate，使用今天作为默认值
      startDate = new Date()
      startDate.setHours(0, 0, 0, 0)
    }

    const diffDays = this.daysBetween(startDate, targetDate)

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

  // 清除缓存
  invalidateCache(): void {
    this.cache.clear()
    this.lastRemindersHash = ''
  }

  // 验证鱼缸是否有效
  private isValidAquarium(aquariumId: number): boolean {
    if (aquariumId <= 0) return false
    const aquarium = aquariumStore.getAquariumById(aquariumId)
    return aquarium !== undefined
  }

  // 创建任务实例
  private createTaskInstance(
    reminder: ReminderData,
    date: string,
    time: string,
    aquariumName: string,
    category: string
  ): TaskInstance {
    const taskId = `${date}_${reminder.id}_${time}_${reminder.aquariumId}`
    return new TaskInstance(
      taskId,
      reminder.id,
      reminder.aquariumId,
      aquariumName,
      date,
      time,
      reminder.icon,
      reminder.name,
      reminder.iconColor,
      category
    )
  }

  // 解析日期字符串
  private parseDate(dateStr: string): Date {
    const parts = dateStr.split('-')
    return new Date(
      parseInt(parts[0]),
      parseInt(parts[1]) - 1,
      parseInt(parts[2])
    )
  }

  // 计算两个日期之间的天数差
  private daysBetween(start: Date, end: Date): number {
    const diffTime = end.getTime() - start.getTime()
    return Math.floor(diffTime / (1000 * 60 * 60 * 24))
  }

  // 生成提醒数据的哈希值（用于缓存判断）
  private getRemindersHash(reminders: ReminderData[]): string {
    let hash = ''
    for (let i = 0; i < reminders.length; i++) {
      const r = reminders[i]
      hash += `${r.id}_${r.enabled}_${r.aquariumId}_${r.times.join(',')}_`
    }
    return hash
  }
}

export const taskGenerator = new TaskGenerator()
