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
  // 共享存储，用于 UIAbility 读取已注册的卡片
  private static readonly AQUARIUM_CARD_STORE = 'aquarium_card_store'
  private static readonly KEY_AQUARIUM_CARDS = 'aquarium_card_form_ids'

  onAddForm(want: Want): formBindingData.FormBindingData {
    const formId = want.parameters?.[formInfo.FormParam.IDENTITY_KEY] as string
    const formName = want.parameters?.[formInfo.FormParam.NAME_KEY] as string
    console.info(`[EntryFormAbility] onAddForm: formId=${formId}, formName=${formName}`)

    if (formName === 'AquariumStatus') {
      // 注册卡片到共享存储
      this.registerAquariumCard(formId)

      // 异步加载真实数据
      this.loadAndUpdateAquariumCard(formId, 0)

      // 返回默认数据 - 包含 formId
      const defaultData = `{"formId":"${formId}","aquariumId":0,"aquariumName":"加载中...","aquariumType":"--","volume":"--","fishCount":0,"temperature":"--","status":"--","currentIndex":1,"totalAquariums":1}`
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
    console.info(`[EntryFormAbility] ========== onFormEvent ==========`)
    console.info(`[EntryFormAbility] formId=${formId}`)
    console.info(`[EntryFormAbility] message=${message}`)

    try {
      // message 格式: {"action":"switchAquarium","params":{"action":"switchAquarium"},"action":"message"}
      // 系统会把 postCardAction 的参数包装，真正的 action 在 params 里面
      const parsed = JSON.parse(message) as Record<string, Object>

      // 优先从 params 中获取 action
      let action: string = ''
      if (parsed['params']) {
        const innerParams = parsed['params'] as Record<string, string>
        action = innerParams['action'] || ''
      }

      // 如果 params 中没有，尝试从顶层获取（兼容旧格式）
      if (!action && parsed['action'] && parsed['action'] !== 'message') {
        action = parsed['action'] as string
      }

      console.info(`[EntryFormAbility] Parsed action: ${action}`)

      if (action === 'switchAquarium') {
        console.info(`[EntryFormAbility] Triggering switchToNextAquarium for formId=${formId}`)
        this.switchToNextAquarium(formId)
      }
    } catch (err) {
      console.error(`[EntryFormAbility] Failed to parse message: ${message}`, err)
    }
  }

  onRemoveForm(formId: string): void {
    console.info(`[EntryFormAbility] onRemoveForm: formId=${formId}`)
    this.removeFormIndex(formId)
    // 从共享存储中移除卡片注册
    this.unregisterAquariumCard(formId)
  }

  /**
   * 注册鱼缸卡片到共享存储
   */
  private async registerAquariumCard(formId: string): Promise<void> {
    try {
      const pref = await preferences.getPreferences(this.context, EntryFormAbility.AQUARIUM_CARD_STORE)
      const existingIds = await pref.get(EntryFormAbility.KEY_AQUARIUM_CARDS, '') as string
      const ids = existingIds ? existingIds.split(',').filter((id: string) => id.length > 0) : []

      if (!ids.includes(formId)) {
        ids.push(formId)
        await pref.put(EntryFormAbility.KEY_AQUARIUM_CARDS, ids.join(','))
        await pref.put(`index_${formId}`, 0)
        await pref.flush()
        console.info(`[EntryFormAbility] Registered aquarium card: ${formId}, total: ${ids.length}`)
      }
    } catch (err) {
      console.error('[EntryFormAbility] Failed to register aquarium card', err)
    }
  }

  /**
   * 从共享存储中移除卡片注册
   */
  private async unregisterAquariumCard(formId: string): Promise<void> {
    try {
      const pref = await preferences.getPreferences(this.context, EntryFormAbility.AQUARIUM_CARD_STORE)
      const existingIds = await pref.get(EntryFormAbility.KEY_AQUARIUM_CARDS, '') as string
      const ids = existingIds.split(',').filter((id: string) => id.length > 0 && id !== formId)
      await pref.put(EntryFormAbility.KEY_AQUARIUM_CARDS, ids.join(','))
      await pref.delete(`index_${formId}`)
      await pref.flush()
      console.info(`[EntryFormAbility] Unregistered aquarium card: ${formId}, remaining: ${ids.length}`)
    } catch (err) {
      console.error('[EntryFormAbility] Failed to unregister aquarium card', err)
    }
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

      // 传递 currentIndex (1-based 显示)
      await this.updateAquariumCard(formId, aquariums[nextIndex], aquariums.length, nextIndex + 1)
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
      // loadAquariumList 现在会返回默认数据，不会为空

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

      // 传递 currentIndex (1-based 显示)
      await this.updateAquariumCard(formId, aquariums[targetIndex], aquariums.length, targetIndex + 1)
    } catch (err) {
      console.error('[EntryFormAbility] Failed to load aquarium data', err)
    }
  }

  private async updateAquariumCard(formId: string, aquarium: AquariumInfo, totalCount: number, currentIdx: number): Promise<void> {
    // 处理温度：移除 °C 后缀
    let temp = aquarium.temperature
    if (temp.includes('°C')) {
      temp = temp.replace('°C', '')
    }
    // 处理封面图片：提取资源名称
    let coverImageName = 'OIP'  // 默认图片
    if (aquarium.coverImage) {
      if (aquarium.coverImage.startsWith('resource://app.media.')) {
        coverImageName = aquarium.coverImage.replace('resource://app.media.', '')
      } else if (!aquarium.coverImage.includes('/') && !aquarium.coverImage.includes(':')) {
        coverImageName = aquarium.coverImage
      }
    }

    // 打印详细数据用于调试
    console.info(`[EntryFormAbility] updateAquariumCard data: id=${aquarium.id}, name=${aquarium.name}, type=${aquarium.type}, volume=${aquarium.volume}, fishCount=${aquarium.fishCount}, temp=${temp}, status=${aquarium.status}`)

    // 使用 JSON 字符串创建 FormBindingData
    // 注意：字段名必须和卡片中的 @LocalStorageProp 完全一致
    const jsonStr = JSON.stringify({
      formId: formId,
      aquariumId: aquarium.id,
      aquariumName: aquarium.name,
      aquariumType: aquarium.type,
      volume: aquarium.volume,
      fishCount: aquarium.fishCount,
      temperature: temp,
      status: aquarium.status,
      currentIndex: currentIdx,
      totalAquariums: totalCount,
      coverImage: coverImageName
    })

    console.info(`[EntryFormAbility] updateAquariumCard jsonStr: ${jsonStr}`)

    const formData = formBindingData.createFormBindingData(jsonStr)

    try {
      await formProvider.updateForm(formId, formData)
      console.info(`[EntryFormAbility] Updated card for aquarium: ${aquarium.name}, index: ${currentIdx}/${totalCount}, cover: ${coverImageName}`)
    } catch (err) {
      console.error('[EntryFormAbility] Failed to update form', err)
    }
  }

  private async updateEmptyAquariumCard(formId: string): Promise<void> {
    const jsonData = `{"formId":"${formId}","aquariumId":0,"aquariumName":"暂无鱼缸","aquariumType":"--","volume":"--","fishCount":0,"temperature":"--","status":"--","currentIndex":0,"totalAquariums":0}`
    const formData = formBindingData.createFormBindingData(jsonData)

    try {
      await formProvider.updateForm(formId, formData)
    } catch (err) {
      console.error('[EntryFormAbility] Failed to update empty form', err)
    }
  }

  private async loadAquariumList(): Promise<AquariumInfo[]> {
    try {
      // 优先从卡片共享存储读取数据（由 UIAbility 同步）
      const widgetOptions: preferences.Options = {
        name: 'widget_aquarium_data'
      }
      const widgetPref = await preferences.getPreferences(this.context, widgetOptions)
      const widgetJson = await widgetPref.get('widget_aquariums', '') as string

      console.info(`[EntryFormAbility] loadAquariumList: widgetJson=${widgetJson}`)

      if (widgetJson && widgetJson.length > 0) {
        const parsed = JSON.parse(widgetJson) as AquariumStorageItem[]
        console.info(`[EntryFormAbility] Parsed ${parsed.length} aquariums from widget store`)

        if (parsed.length > 0) {
          const result: AquariumInfo[] = []
          for (let i = 0; i < parsed.length; i++) {
            const item = parsed[i]
            console.info(`[EntryFormAbility] Aquarium[${i}]: id=${item.id}, name=${item.name}, type=${item.type}, volume=${item.volume}, fishCount=${item.fishCount}, temp=${item.temperature}, status=${item.status}`)
            const info = new AquariumInfo()
            info.id = item.id
            info.name = item.name
            info.type = item.type || '淡水缸'
            info.volume = item.volume || '--'
            info.fishCount = item.fishCount
            info.temperature = item.temperature
            info.status = item.status || '良好'
            info.coverImage = item.coverImage || ''
            result.push(info)
          }
          return result
        }
      }

      // 如果共享存储没有数据，尝试从原始存储读取（兼容旧版本）
      const options: preferences.Options = {
        name: 'aquarium_store'
      }
      const pref = await preferences.getPreferences(this.context, options)
      const aquariumsJson = await pref.get('aquariums', '') as string

      console.info(`[EntryFormAbility] loadAquariumList: aquariumsJson length=${aquariumsJson.length}`)

      if (!aquariumsJson || aquariumsJson.length === 0) {
        console.info('[EntryFormAbility] No aquariums in storage, returning empty list')
        // 返回空列表，用户需要自己添加鱼缸
        return []
      }

      const parsed = JSON.parse(aquariumsJson) as AquariumStorageItem[]
      console.info(`[EntryFormAbility] Parsed ${parsed.length} aquariums`)

      if (parsed.length === 0) {
        return []
      }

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
        info.coverImage = item.coverImage || ''
        result.push(info)
      }
      return result
    } catch (err) {
      console.error('[EntryFormAbility] Failed to load aquarium list', err)
      // 出错时返回空列表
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
  coverImage: string = ''  // 封面图片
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
  coverImage: string
}
