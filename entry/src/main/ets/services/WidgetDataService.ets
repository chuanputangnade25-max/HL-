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

// 任务输入项接口
interface TaskInputItem {
  icon: string
  name: string
  time: string
  completed: boolean
}

// 下一个任务接口
interface NextTaskInfo {
  icon: string
  name: string
  time: string
}

// 鱼缸状态数据
interface AquariumStatusData {
  aquariumName: string
  fishCount: number
  temperature: string
  lastFeedTime: string
  stabilityScore: number
  todayTasks: TaskInputItem[]
}

// 鱼缸卡片数据
interface AquariumCardData {
  aquariumId: number
  aquariumName: string
  aquariumType: string
  volume: string
  fishCount: number
  temperature: string
  status: string
  currentIndex: number
  totalAquariums: number
}

// 鱼缸简要信息
interface AquariumBrief {
  id: number
  name: string
  type: string
  volume: string
  fishCount: number
  temperature: string
  status: string
}

class WidgetDataService {
  private context: common.UIAbilityContext | null = null
  private static readonly STORE_NAME = 'widget_data'
  private static readonly AQUARIUM_CARD_STORE = 'aquarium_card_store'
  private static readonly KEY_AQUARIUM_CARDS = 'aquarium_card_form_ids'
  private static readonly KEY_CARD_INDEX = 'card_aquarium_index'

  /**
   * 初始化服务
   */
  init(context: common.UIAbilityContext): void {
    this.context = context
    console.info('[WidgetDataService] Initialized')
  }

  /**
   * 注册鱼缸状态卡片
   */
  async registerAquariumCard(formId: string): Promise<void> {
    if (!this.context) return

    try {
      const pref = preferences.getPreferencesSync(this.context, { name: WidgetDataService.AQUARIUM_CARD_STORE })
      const existingIds = pref.getSync(WidgetDataService.KEY_AQUARIUM_CARDS, '') as string
      const ids = existingIds ? existingIds.split(',').filter((id: string) => id.length > 0) : []

      if (!ids.includes(formId)) {
        ids.push(formId)
        pref.putSync(WidgetDataService.KEY_AQUARIUM_CARDS, ids.join(','))
        // 初始化该卡片的鱼缸索引为0
        pref.putSync(`index_${formId}`, 0)
        await pref.flush()
        console.info(`[WidgetDataService] Registered aquarium card: ${formId}`)
      }
    } catch (err) {
      console.error('[WidgetDataService] Failed to register aquarium card', err)
    }
  }

  /**
   * 注销鱼缸状态卡片
   */
  async unregisterAquariumCard(formId: string): Promise<void> {
    if (!this.context) return

    try {
      const pref = preferences.getPreferencesSync(this.context, { name: WidgetDataService.AQUARIUM_CARD_STORE })
      const existingIds = pref.getSync(WidgetDataService.KEY_AQUARIUM_CARDS, '') as string
      const ids = existingIds.split(',').filter((id: string) => id.length > 0 && id !== formId)
      pref.putSync(WidgetDataService.KEY_AQUARIUM_CARDS, ids.join(','))
      pref.deleteSync(`index_${formId}`)
      await pref.flush()
      console.info(`[WidgetDataService] Unregistered aquarium card: ${formId}`)
    } catch (err) {
      console.error('[WidgetDataService] Failed to unregister aquarium card', err)
    }
  }

  /**
   * 切换卡片显示的鱼缸
   */
  async switchAquariumCard(formId: string, aquariums: AquariumBrief[]): Promise<void> {
    if (!this.context || aquariums.length === 0) return

    try {
      const pref = preferences.getPreferencesSync(this.context, { name: WidgetDataService.AQUARIUM_CARD_STORE })
      const currentIndex = pref.getSync(`index_${formId}`, 0) as number
      const nextIndex = (currentIndex + 1) % aquariums.length

      pref.putSync(`index_${formId}`, nextIndex)
      await pref.flush()

      // 更新卡片显示
      const aquarium = aquariums[nextIndex]
      await this.updateSingleAquariumCard(formId, aquarium, aquariums.length)

      console.info(`[WidgetDataService] Switched card ${formId} to aquarium: ${aquarium.name}`)
    } catch (err) {
      console.error('[WidgetDataService] Failed to switch aquarium card', err)
    }
  }

  /**
   * 更新单个鱼缸卡片
   */
  async updateSingleAquariumCard(formId: string, aquarium: AquariumBrief, totalCount: number, currentIdx: number = 1): Promise<void> {
    try {
      const temp = aquarium.temperature.replace('°C', '')
      const cardData: AquariumCardData = {
        aquariumId: aquarium.id,
        aquariumName: aquarium.name,
        aquariumType: aquarium.type,
        volume: aquarium.volume,
        fishCount: aquarium.fishCount,
        temperature: temp,
        status: aquarium.status,
        currentIndex: currentIdx,
        totalAquariums: totalCount
      }

      const formData = formBindingData.createFormBindingData(JSON.stringify(cardData))
      await formProvider.updateForm(formId, formData)
      console.info(`[WidgetDataService] Updated aquarium card: ${formId}, index: ${currentIdx}/${totalCount}`)
    } catch (err) {
      console.error(`[WidgetDataService] Failed to update aquarium card ${formId}`, err)
    }
  }

  /**
   * 同步所有鱼缸卡片数据
   */
  async syncAllAquariumCards(aquariums: AquariumBrief[]): Promise<void> {
    if (!this.context) return

    try {
      const pref = preferences.getPreferencesSync(this.context, { name: WidgetDataService.AQUARIUM_CARD_STORE })
      const existingIds = pref.getSync(WidgetDataService.KEY_AQUARIUM_CARDS, '') as string
      const formIds = existingIds.split(',').filter((id: string) => id.length > 0)

      for (let i = 0; i < formIds.length; i++) {
        const formId = formIds[i]
        let index = pref.getSync(`index_${formId}`, 0) as number

        if (aquariums.length === 0) {
          // 没有鱼缸，显示空状态
          const emptyData: AquariumCardData = {
            aquariumId: 0,
            aquariumName: '暂无鱼缸',
            aquariumType: '--',
            volume: '--',
            fishCount: 0,
            temperature: '--',
            status: '--',
            currentIndex: 0,
            totalAquariums: 0
          }
          const formData = formBindingData.createFormBindingData(JSON.stringify(emptyData))
          await formProvider.updateForm(formId, formData)
        } else {
          // 确保索引有效
          if (index >= aquariums.length) {
            index = 0
            pref.putSync(`index_${formId}`, index)
          }
          // 传递 currentIndex (1-based 显示)
          await this.updateSingleAquariumCard(formId, aquariums[index], aquariums.length, index + 1)
        }
      }

      await pref.flush()
      console.info(`[WidgetDataService] Synced ${formIds.length} aquarium cards`)
    } catch (err) {
      console.error('[WidgetDataService] Failed to sync aquarium cards', err)
    }
  }

  /**
   * 获取卡片当前显示的鱼缸索引
   */
  getCardAquariumIndex(formId: string): number {
    if (!this.context) return 0

    try {
      const pref = preferences.getPreferencesSync(this.context, { name: WidgetDataService.AQUARIUM_CARD_STORE })
      return pref.getSync(`index_${formId}`, 0) as number
    } catch (err) {
      return 0
    }
  }

  /**
   * 切换所有鱼缸卡片到下一个鱼缸
   */
  async switchAllAquariumCards(aquariums: AquariumBrief[]): Promise<void> {
    if (!this.context || aquariums.length === 0) return

    try {
      const pref = preferences.getPreferencesSync(this.context, { name: WidgetDataService.AQUARIUM_CARD_STORE })
      const existingIds = pref.getSync(WidgetDataService.KEY_AQUARIUM_CARDS, '') as string
      const formIds = existingIds.split(',').filter((id: string) => id.length > 0)

      console.info(`[WidgetDataService] switchAllAquariumCards: found ${formIds.length} registered cards`)

      if (formIds.length === 0) {
        console.info('[WidgetDataService] No registered aquarium cards found')
        return
      }

      for (let i = 0; i < formIds.length; i++) {
        const formId = formIds[i]
        const currentIndex = pref.getSync(`index_${formId}`, 0) as number
        const nextIndex = (currentIndex + 1) % aquariums.length

        console.info(`[WidgetDataService] Switching form ${formId}: ${currentIndex} -> ${nextIndex}`)

        pref.putSync(`index_${formId}`, nextIndex)
        // 传递 currentIndex (1-based 显示)
        await this.updateSingleAquariumCard(formId, aquariums[nextIndex], aquariums.length, nextIndex + 1)
      }

      await pref.flush()
      console.info(`[WidgetDataService] Switched all ${formIds.length} aquarium cards`)
    } catch (err) {
      console.error('[WidgetDataService] Failed to switch all aquarium cards', err)
    }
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
  generateTodayReminderData(tasks: TaskInputItem[]): TodayReminderData {
    const totalCount = tasks.length
    let completedCount = 0
    for (let i = 0; i < tasks.length; i++) {
      if (tasks[i].completed) {
        completedCount++
      }
    }

    // 找到下一个未完成的任务
    const now = new Date()
    const currentTime = `${now.getHours().toString().padStart(2, '0')}:${now.getMinutes().toString().padStart(2, '0')}`

    let nextTask: NextTaskInfo | null = null

    for (let i = 0; i < tasks.length; i++) {
      const task = tasks[i]
      if (!task.completed && task.time >= currentTime) {
        nextTask = {
          icon: task.icon,
          name: task.name,
          time: task.time
        }
        break
      }
    }

    // 如果没有找到当前时间之后的任务，取第一个未完成的
    if (!nextTask) {
      for (let i = 0; i < tasks.length; i++) {
        if (!tasks[i].completed) {
          nextTask = {
            icon: tasks[i].icon,
            name: tasks[i].name,
            time: tasks[i].time
          }
          break
        }
      }
    }

    const result: TodayReminderData = {
      totalCount: totalCount,
      completedCount: completedCount,
      nextTaskIcon: nextTask ? nextTask.icon : '🎉',
      nextTaskName: nextTask ? nextTask.name : '今日任务已完成',
      nextTaskTime: nextTask ? nextTask.time : '--:--',
      hasNextTask: nextTask !== null
    }
    return result
  }
}

export const widgetDataService = new WidgetDataService()
