// 提醒系统类型定义

// ==================== 频率类型 ====================
export type FrequencyType = 'daily' | 'interval' | 'weekly' | 'monthly'

// ==================== 任务状态 ====================
export type TaskStatus = 'pending' | 'completed' | 'overdue' | 'skipped'

// ==================== 频率规则 ====================
export class FrequencyRule {
  type: FrequencyType = 'daily'
  interval: number = 1
  weekDays: number[] = []
  monthDay: number = 1
  startDate: string = ''

  constructor(
    type: FrequencyType = 'daily',
    interval: number = 1,
    weekDays: number[] = [],
    monthDay: number = 1,
    startDate: string = ''
  ) {
    this.type = type
    this.interval = interval
    this.weekDays = weekDays
    this.monthDay = monthDay
    this.startDate = startDate
  }

  // 从旧格式字符串转换
  static fromLegacyString(freq: string, startDate: string = ''): FrequencyRule {
    const today = new Date()
    const todayStr = `${today.getFullYear()}-${(today.getMonth() + 1).toString().padStart(2, '0')}-${today.getDate().toString().padStart(2, '0')}`
    const effectiveStartDate = startDate || todayStr

    switch (freq) {
      case '每天':
        return new FrequencyRule('daily', 1, [], 1, effectiveStartDate)  // daily 也需要 startDate
      case '每2天':
        return new FrequencyRule('interval', 2, [], 1, effectiveStartDate)
      case '每3天':
        return new FrequencyRule('interval', 3, [], 1, effectiveStartDate)
      case '每7天':
        return new FrequencyRule('interval', 7, [], 1, effectiveStartDate)
      case '每14天':
        return new FrequencyRule('interval', 14, [], 1, effectiveStartDate)
      case '每30天':
        return new FrequencyRule('interval', 30, [], 1, effectiveStartDate)
      default:
        return new FrequencyRule('daily', 1, [], 1, effectiveStartDate)  // 默认也需要 startDate
    }
  }

  // 转换为旧格式字符串（兼容性）
  toLegacyString(): string {
    if (this.type === 'daily') {
      return '每天'
    } else if (this.type === 'interval') {
      return `每${this.interval}天`
    } else if (this.type === 'weekly') {
      return '每周'
    } else if (this.type === 'monthly') {
      return '每月'
    }
    return '每天'
  }

  // 深拷贝
  clone(): FrequencyRule {
    return new FrequencyRule(
      this.type,
      this.interval,
      [...this.weekDays],
      this.monthDay,
      this.startDate
    )
  }
}

// ==================== 任务实例 ====================
export class TaskInstance {
  id: string = ''
  reminderId: number = 0
  aquariumId: number = 0
  aquariumName: string = ''
  date: string = ''
  time: string = ''
  status: TaskStatus = 'pending'
  completedAt: string | null = null
  icon: string = ''
  title: string = ''
  iconColor: string = ''
  category: string = ''

  constructor(
    id: string,
    reminderId: number,
    aquariumId: number,
    aquariumName: string,
    date: string,
    time: string,
    icon: string,
    title: string,
    iconColor: string,
    category: string
  ) {
    this.id = id
    this.reminderId = reminderId
    this.aquariumId = aquariumId
    this.aquariumName = aquariumName
    this.date = date
    this.time = time
    this.icon = icon
    this.title = title
    this.iconColor = iconColor
    this.category = category
  }
}

// ==================== 分类后的任务 ====================
export class ClassifiedTasks {
  overdue: TaskInstance[] = []
  upcoming: TaskInstance[] = []
  later: TaskInstance[] = []
  completed: TaskInstance[] = []

  constructor() {
    this.overdue = []
    this.upcoming = []
    this.later = []
    this.completed = []
  }
}

// ==================== 任务完成记录（存储用）====================
export class TaskCompletionData {
  taskId: string = ''
  status: 'completed' | 'skipped' = 'completed'
  timestamp: string = ''

  constructor(taskId: string, status: 'completed' | 'skipped', timestamp: string) {
    this.taskId = taskId
    this.status = status
    this.timestamp = timestamp
  }
}
