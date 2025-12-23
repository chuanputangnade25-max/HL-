// 卡片数据同步服务
import { common } from '@kit.AbilityKit'
import { preferences } from '@kit.ArkData'
import { formBindingData, formProvider } from '@kit.FormKit'

// 今日提醒数据
interface TodayReminderData {
  totalCount: number
  completedCount: number
  nextTaskIcon: string
  nextTaskName: string
  nextTaskTime: string
  hasNextTask: boolean
}

// 任务项
interface TaskItem {
  icon: string
  name: string
  time: string
  completed: boolean
}

// 鱼缸状态数据
interface AquariumStatusData {
  aquariumName: string
  fishCount: number
  temperature: string
  lastFeedTime: string
  stabilityScore: number
  todayTasks: TaskItem[]
}

class WidgetDataService {
  private context: common.UIAbilityContext | null = null
  private static readonly STORE_NAME = 'widget_data'

  /**
   * 初始化服务
   */
  init(context: common.UIAbilityContext): void {
    this.context = context
    console.info('[WidgetDataService] Initialized')
  }

  /**
   * 更新今日提醒卡片数据
   */
  async updateTodayReminder(data: TodayReminderData): Promise<void> {
    if (!this.context) {
      console.error('[WidgetDataService] Context not initialized')
      return
    }

    try {
      const pref = preferences.getPreferencesSync(this.context, { name: WidgetDataService.STORE_NAME })

      // 保存数据
      pref.putSync('totalCount', data.totalCount)
      pref.putSync('completedCount', data.completedCount)
      pref.putSync('nextTaskIcon', data.nextTaskIcon)
      pref.putSync('nextTaskName', data.nextTaskName)
      pref.putSync('nextTaskTime', data.nextTaskTime)
      pref.putSync('hasNextTask', data.hasNextTask)

      await pref.flush()

      // 更新所有卡片
      await this.updateAllWidgets(data)

      console.info('[WidgetDataService] Today reminder data updated')
    } catch (err) {
      console.error('[WidgetDataService] Failed to update today reminder', err)
    }
  }

  /**
   * 更新鱼缸状态卡片数据
   */
  async updateAquariumStatus(data: AquariumStatusData): Promise<void> {
    if (!this.context) {
      console.error('[WidgetDataService] Context not initialized')
      return
    }

    try {
      const pref = preferences.getPreferencesSync(this.context, { name: WidgetDataService.STORE_NAME })

      // 保存数据
      pref.putSync('aquariumName', data.aquariumName)
      pref.putSync('fishCount', data.fishCount)
      pref.putSync('temperature', data.temperature)
      pref.putSync('lastFeedTime', data.lastFeedTime)
      pref.putSync('stabilityScore', data.stabilityScore)
      pref.putSync('todayTasks', JSON.stringify(data.todayTasks))

      await pref.flush()

      // 更新所有卡片
      await this.updateAllWidgets(data)

      console.info('[WidgetDataService] Aquarium status data updated')
    } catch (err) {
      console.error('[WidgetDataService] Failed to update aquarium status', err)
    }
  }

  /**
   * 更新所有卡片
   */
  private async updateAllWidgets(data: TodayReminderData | AquariumStatusData): Promise<void> {
    if (!this.context) return

    try {
      const pref = preferences.getPreferencesSync(this.context, { name: WidgetDataService.STORE_NAME })
      const formIdsStr = pref.getSync('formIds', '') as string

      if (!formIdsStr) return

      const formIds = formIdsStr.split(',').filter((id: string) => id.length > 0)
      const formData = formBindingData.createFormBindingData(data)

      for (let i = 0; i < formIds.length; i++) {
        const formId = formIds[i]
        try {
          await formProvider.updateForm(formId, formData)
          console.info(`[WidgetDataService] Updated form ${formId}`)
        } catch (err) {
          console.error(`[WidgetDataService] Failed to update form ${formId}`, err)
        }
      }
    } catch (err) {
      console.error('[WidgetDataService] Failed to update all widgets', err)
    }
  }

  /**
   * 从提醒数据生成今日提醒卡片数据
   */
  generateTodayReminderData(
    tasks: Array<{ icon: string; name: string; time: string; completed: boolean }>
  ): TodayReminderData {
    const totalCount = tasks.length
    const completedCount = tasks.filter((t) => t.completed).length

    // 找到下一个未完成的任务
    const now = new Date()
    const currentTime = `${now.getHours().toString().padStart(2, '0')}:${now.getMinutes().toString().padStart(2, '0')}`

    let nextTask: { icon: string; name: string; time: string } | null = null

    for (let i = 0; i < tasks.length; i++) {
      const task = tasks[i]
      if (!task.completed && task.time >= currentTime) {
        nextTask = task
        break
      }
    }

    // 如果没有找到当前时间之后的任务，取第一个未完成的
    if (!nextTask) {
      for (let i = 0; i < tasks.length; i++) {
        if (!tasks[i].completed) {
          nextTask = tasks[i]
          break
        }
      }
    }

    return {
      totalCount,
      completedCount,
      nextTaskIcon: nextTask ? nextTask.icon : '🎉',
      nextTaskName: nextTask ? nextTask.name : '今日任务已完成',
      nextTaskTime: nextTask ? nextTask.time : '--:--',
      hasNextTask: nextTask !== null
    }
  }
}

export const widgetDataService = new WidgetDataService()
