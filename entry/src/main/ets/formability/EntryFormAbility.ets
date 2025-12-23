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

      // 返回默认数据 - 使用 JSON 字符串
      const defaultData = '{"aquariumId":0,"aquariumName":"加载中...","aquariumType":"--","volume":"--","fishCount":0,"temperature":"--","status":"--","totalAquariums":1}'
      return formBindingData.createFormBindingData(defaultData)
    }

    // 今日提醒卡片默认数据
    const reminderData = '{"totalCount":0,"completedCount":0,"nextTaskIcon":"🐟","nextTaskName":"加载中...","nextTaskTime":"--:--"}'
    return formBindingData.createFormBindingData(reminderData)
  }

  onUpdateForm(formId: string): void {
    console.info(`[EntryFormAbility] onUpdateForm: formId=${formId}`)
    this.loadAndUpdateAquariumCard(formId, -1)
  }

  onFormEvent(formId: string, message: string): void {
    console.info(`[EntryFormAbility] ========== onFormEvent START ==========`)
    console.info(`[EntryFormAbility] onFormEvent: formId=${formId}, message=${message}`)

    try {
      const params = JSON.parse(message) as Record<string, string>
      console.info(`[EntryFormAbility] Parsed params: action=${params.action}`)
      if (params.action === 'switchAquarium') {
        console.info(`[EntryFormAbility] Calling switchToNextAquarium...`)
        this.switchToNextAquarium(formId)
      }
    } catch (err) {
      console.error('[EntryFormAbility] Failed to parse message', err)
    }
    console.info(`[EntryFormAbility] ========== onFormEvent END ==========`)
  }

  onRemoveForm(formId: string): void {
    console.info(`[EntryFormAbility] onRemoveForm: formId=${formId}`)
    this.removeFormIndex(formId)
  }

  private async switchToNextAquarium(formId: string): Promise<void> {
    console.info(`[EntryFormAbility] switchToNextAquarium: formId=${formId}`)
    try {
      const pref = await preferences.getPreferences(this.context, EntryFormAbility.WIDGET_PREF_NAME)
      const indexJson = await pref.get(EntryFormAbility.KEY_FORM_INDEX, '[]') as string
      const indexList = FormIndexList.fromJson(indexJson)

      const aquariums = await this.loadAquariumList()
      console.info(`[EntryFormAbility] Loaded ${aquariums.length} aquariums`)

      if (aquariums.length === 0) {
        console.info('[EntryFormAbility] No aquariums, cannot switch')
        return
      }

      const currentIndex = indexList.getIndex(formId)
      const nextIndex = (currentIndex + 1) % aquariums.length
      console.info(`[EntryFormAbility] Switching from index ${currentIndex} to ${nextIndex}`)

      indexList.setIndex(formId, nextIndex)
      await pref.put(EntryFormAbility.KEY_FORM_INDEX, indexList.toJson())
      await pref.flush()

      await this.updateAquariumCard(formId, aquariums[nextIndex], aquariums.length)
      console.info(`[EntryFormAbility] Switched to aquarium: ${aquariums[nextIndex].name}`)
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
    // 使用 JSON 字符串构建数据
    const temp = aquarium.temperature.replace('°C', '')
    const jsonData = `{"aquariumId":${aquarium.id},"aquariumName":"${aquarium.name}","aquariumType":"${aquarium.type}","volume":"${aquarium.volume}","fishCount":${aquarium.fishCount},"temperature":"${temp}","status":"${aquarium.status}","totalAquariums":${totalCount}}`

    const formData = formBindingData.createFormBindingData(jsonData)

    try {
      await formProvider.updateForm(formId, formData)
      console.info(`[EntryFormAbility] Updated card for aquarium: ${aquarium.name}`)
    } catch (err) {
      console.error('[EntryFormAbility] Failed to update form', err)
    }
  }

  private async updateEmptyAquariumCard(formId: string): Promise<void> {
    const jsonData = '{"aquariumId":0,"aquariumName":"暂无鱼缸","aquariumType":"--","volume":"--","fishCount":0,"temperature":"--","status":"--","totalAquariums":0}'
    const formData = formBindingData.createFormBindingData(jsonData)

    try {
      await formProvider.updateForm(formId, formData)
    } catch (err) {
      console.error('[EntryFormAbility] Failed to update empty form', err)
    }
  }

  private async loadAquariumList(): Promise<AquariumInfo[]> {
    try {
      // 使用应用级别的 preferences，确保与主应用共享数据
      // FormExtensionAbility 需要使用 getPreferencesSync 并指定完整路径
      const options: preferences.Options = {
        name: 'aquarium_store'
      }
      const pref = await preferences.getPreferences(this.context, options)
      const aquariumsJson = await pref.get('aquariums', '') as string

      console.info(`[EntryFormAbility] loadAquariumList: aquariumsJson length=${aquariumsJson.length}`)

      if (!aquariumsJson || aquariumsJson.length === 0) {
        console.info('[EntryFormAbility] No aquariums found in storage')
        return []
      }

      const parsed = JSON.parse(aquariumsJson) as AquariumStorageItem[]
      console.info(`[EntryFormAbility] Parsed ${parsed.length} aquariums`)

      const result: AquariumInfo[] = []
      for (let i = 0; i < parsed.length; i++) {
        const item = parsed[i]
        const info = new AquariumInfo()
        info.id = item.id
        info.name = item.name
        info.type = item.type || '淡水缸'
        info.volume = item.volume || '--'
        info.fishCount = item.fishCount
        info.temperature = item.temperature
        info.status = item.status || '良好'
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

// 鱼缸信息类
class AquariumInfo {
  id: number = 0
  name: string = ''
  type: string = ''
  volume: string = ''
  fishCount: number = 0
  temperature: string = ''
  status: string = ''
}

// 存储项接口
interface AquariumStorageItem {
  id: number
  name: string
  type: string
  volume: string
  fishCount: number
  temperature: string
  status: string
}
