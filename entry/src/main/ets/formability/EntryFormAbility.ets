// 卡片扩展能力
import { formBindingData, FormExtensionAbility, formInfo, formProvider } from '@kit.FormKit'
import { Want } from '@kit.AbilityKit'
import { preferences } from '@kit.ArkData'

// 卡片索引项
class FormIndexItem {
  formId: string = ''
  aquariumIndex: number = 0

  constructor(formId: string, index: number) {
    this.formId = formId
    this.aquariumIndex = index
  }
}

// 卡片索引列表
class FormIndexList {
  items: FormIndexItem[] = []

  getIndex(formId: string): number {
    for (let i = 0; i < this.items.length; i++) {
      if (this.items[i].formId === formId) {
        return this.items[i].aquariumIndex
      }
    }
    return 0
  }

  setIndex(formId: string, index: number): void {
    for (let i = 0; i < this.items.length; i++) {
      if (this.items[i].formId === formId) {
        this.items[i].aquariumIndex = index
        return
      }
    }
    this.items.push(new FormIndexItem(formId, index))
  }

  removeForm(formId: string): void {
    this.items = this.items.filter((item: FormIndexItem) => item.formId !== formId)
  }

  toJson(): string {
    return JSON.stringify(this.items)
  }

  static fromJson(json: string): FormIndexList {
    const list = new FormIndexList()
    try {
      const parsed = JSON.parse(json) as FormIndexItem[]
      list.items = parsed.map((item: FormIndexItem) => new FormIndexItem(item.formId, item.aquariumIndex))
    } catch (e) {
      list.items = []
    }
    return list
  }
}

export default class EntryFormAbility extends FormExtensionAbility {
  private static readonly WIDGET_PREF_NAME = 'widget_aquarium_pref'
  private static readonly KEY_FORM_INDEX = 'form_aquarium_index'

  onAddForm(want: Want): formBindingData.FormBindingData {
    const formId = want.parameters?.[formInfo.FormParam.IDENTITY_KEY] as string
    const formName = want.parameters?.[formInfo.FormParam.NAME_KEY] as string
    console.info(`[EntryFormAbility] onAddForm: formId=${formId}, formName=${formName}`)

    if (formName === 'AquariumStatus') {
      // 异步加载真实数据
      this.loadAndUpdateAquariumCard(formId, 0)

      // 返回默认数据
      return formBindingData.createFormBindingData(this.getDefaultAquariumData())
    }

    return formBindingData.createFormBindingData(this.getDefaultReminderData())
  }

  onUpdateForm(formId: string): void {
    console.info(`[EntryFormAbility] onUpdateForm: formId=${formId}`)
    this.loadAndUpdateAquariumCard(formId, -1)
  }

  onFormEvent(formId: string, message: string): void {
    console.info(`[EntryFormAbility] onFormEvent: formId=${formId}, message=${message}`)

    try {
      const params = JSON.parse(message) as Record<string, string>
      if (params.action === 'switchAquarium') {
        this.switchToNextAquarium(formId)
      }
    } catch (err) {
      console.error('[EntryFormAbility] Failed to parse message', err)
    }
  }

  onRemoveForm(formId: string): void {
    console.info(`[EntryFormAbility] onRemoveForm: formId=${formId}`)
    this.removeFormIndex(formId)
  }

  private getDefaultAquariumData(): AquariumCardData {
    const data = new AquariumCardData()
    data.aquariumId = 0
    data.aquariumName = '加载中...'
    data.fishCount = 0
    data.temperature = '--'
    data.lastFeedTime = '--:--'
    data.stabilityScore = 0
    data.taskCount = 0
    data.completedCount = 0
    data.totalAquariums = 1
    return data
  }

  private getDefaultReminderData(): ReminderCardData {
    const data = new ReminderCardData()
    data.totalCount = 0
    data.completedCount = 0
    data.nextTaskIcon = '🐟'
    data.nextTaskName = '加载中...'
    data.nextTaskTime = '--:--'
    return data
  }

  private async switchToNextAquarium(formId: string): Promise<void> {
    try {
      const pref = await preferences.getPreferences(this.context, EntryFormAbility.WIDGET_PREF_NAME)
      const indexJson = await pref.get(EntryFormAbility.KEY_FORM_INDEX, '[]') as string
      const indexList = FormIndexList.fromJson(indexJson)

      const aquariums = await this.loadAquariumList()
      if (aquariums.length === 0) return

      const currentIndex = indexList.getIndex(formId)
      const nextIndex = (currentIndex + 1) % aquariums.length

      indexList.setIndex(formId, nextIndex)
      await pref.put(EntryFormAbility.KEY_FORM_INDEX, indexList.toJson())
      await pref.flush()

      await this.updateAquariumCard(formId, aquariums[nextIndex], aquariums.length)
      console.info(`[EntryFormAbility] Switched to aquarium index ${nextIndex}`)
    } catch (err) {
      console.error('[EntryFormAbility] Failed to switch aquarium', err)
    }
  }

  private async loadAndUpdateAquariumCard(formId: string, requestedIndex: number): Promise<void> {
    try {
      const pref = await preferences.getPreferences(this.context, EntryFormAbility.WIDGET_PREF_NAME)
      const indexJson = await pref.get(EntryFormAbility.KEY_FORM_INDEX, '[]') as string
      const indexList = FormIndexList.fromJson(indexJson)

      const aquariums = await this.loadAquariumList()
      if (aquariums.length === 0) {
        await this.updateEmptyAquariumCard(formId)
        return
      }

      let targetIndex: number
      if (requestedIndex === -1) {
        targetIndex = indexList.getIndex(formId)
      } else {
        targetIndex = requestedIndex
      }

      if (targetIndex >= aquariums.length) {
        targetIndex = 0
      }

      indexList.setIndex(formId, targetIndex)
      await pref.put(EntryFormAbility.KEY_FORM_INDEX, indexList.toJson())
      await pref.flush()

      await this.updateAquariumCard(formId, aquariums[targetIndex], aquariums.length)
    } catch (err) {
      console.error('[EntryFormAbility] Failed to load aquarium data', err)
    }
  }

  private async updateAquariumCard(formId: string, aquarium: AquariumInfo, totalCount: number): Promise<void> {
    const data = new AquariumCardData()
    data.aquariumId = aquarium.id
    data.aquariumName = aquarium.name
    data.fishCount = aquarium.fishCount
    data.temperature = aquarium.temperature.replace('°C', '')
    data.lastFeedTime = '08:00'
    data.stabilityScore = 85
    data.taskCount = 3
    data.completedCount = 1
    data.totalAquariums = totalCount

    const formData = formBindingData.createFormBindingData(data)

    try {
      await formProvider.updateForm(formId, formData)
      console.info(`[EntryFormAbility] Updated card for aquarium: ${aquarium.name}`)
    } catch (err) {
      console.error('[EntryFormAbility] Failed to update form', err)
    }
  }

  private async updateEmptyAquariumCard(formId: string): Promise<void> {
    const data = new AquariumCardData()
    data.aquariumId = 0
    data.aquariumName = '暂无鱼缸'
    data.fishCount = 0
    data.temperature = '--'
    data.lastFeedTime = '--:--'
    data.stabilityScore = 0
    data.taskCount = 0
    data.completedCount = 0
    data.totalAquariums = 0

    const formData = formBindingData.createFormBindingData(data)

    try {
      await formProvider.updateForm(formId, formData)
    } catch (err) {
      console.error('[EntryFormAbility] Failed to update empty form', err)
    }
  }

  private async loadAquariumList(): Promise<AquariumInfo[]> {
    try {
      const pref = await preferences.getPreferences(this.context, 'aquarium_store')
      const aquariumsJson = await pref.get('aquariums', '') as string

      if (!aquariumsJson || aquariumsJson.length === 0) {
        return []
      }

      const parsed = JSON.parse(aquariumsJson) as AquariumStorageItem[]
      const result: AquariumInfo[] = []
      for (let i = 0; i < parsed.length; i++) {
        const item = parsed[i]
        const info = new AquariumInfo()
        info.id = item.id
        info.name = item.name
        info.fishCount = item.fishCount
        info.temperature = item.temperature
        result.push(info)
      }
      return result
    } catch (err) {
      console.error('[EntryFormAbility] Failed to load aquarium list', err)
      return []
    }
  }

  private async removeFormIndex(formId: string): Promise<void> {
    try {
      const pref = await preferences.getPreferences(this.context, EntryFormAbility.WIDGET_PREF_NAME)
      const indexJson = await pref.get(EntryFormAbility.KEY_FORM_INDEX, '[]') as string
      const indexList = FormIndexList.fromJson(indexJson)

      indexList.removeForm(formId)

      await pref.put(EntryFormAbility.KEY_FORM_INDEX, indexList.toJson())
      await pref.flush()
    } catch (err) {
      console.error('[EntryFormAbility] Failed to remove form index', err)
    }
  }
}

// 鱼缸卡片数据类
class AquariumCardData {
  aquariumId: number = 0
  aquariumName: string = ''
  fishCount: number = 0
  temperature: string = ''
  lastFeedTime: string = ''
  stabilityScore: number = 0
  taskCount: number = 0
  completedCount: number = 0
  totalAquariums: number = 0
}

// 提醒卡片数据类
class ReminderCardData {
  totalCount: number = 0
  completedCount: number = 0
  nextTaskIcon: string = ''
  nextTaskName: string = ''
  nextTaskTime: string = ''
}

// 鱼缸信息类
class AquariumInfo {
  id: number = 0
  name: string = ''
  fishCount: number = 0
  temperature: string = ''
}

// 存储项接口
interface AquariumStorageItem {
  id: number
  name: string
  fishCount: number
  temperature: string
}
