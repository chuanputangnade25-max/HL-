// 卡片扩展能力
import { formBindingData, FormExtensionAbility, formInfo, formProvider } from '@kit.FormKit'
import { Want } from '@kit.AbilityKit'
import { preferences } from '@kit.ArkData'

// 卡片存储的鱼缸索引
interface FormAquariumIndex {
  [formId: string]: number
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
      return formBindingData.createFormBindingData({
        'aquariumId': 0,
        'aquariumName': '加载中...',
        'fishCount': 0,
        'temperature': '--',
        'lastFeedTime': '--:--',
        'stabilityScore': 0,
        'taskCount': 0,
        'completedCount': 0,
        'totalAquariums': 1
      })
    }

    return formBindingData.createFormBindingData({
      'totalCount': 0,
      'completedCount': 0,
      'nextTaskIcon': '🐟',
      'nextTaskName': '加载中...',
      'nextTaskTime': '--:--'
    })
  }

  onUpdateForm(formId: string): void {
    console.info(`[EntryFormAbility] onUpdateForm: formId=${formId}`)
    // 更新时重新加载数据
    this.loadAndUpdateAquariumCard(formId, -1) // -1 表示使用已保存的索引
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
    // 清理该卡片的索引记录
    this.removeFormIndex(formId)
  }

  // 切换到下一个鱼缸
  private async switchToNextAquarium(formId: string): Promise<void> {
    try {
      const pref = await preferences.getPreferences(this.context, EntryFormAbility.WIDGET_PREF_NAME)
      const indexJson = await pref.get(EntryFormAbility.KEY_FORM_INDEX, '{}') as string
      const indexMap = JSON.parse(indexJson) as FormAquariumIndex

      // 获取鱼缸列表
      const aquariums = await this.loadAquariumList()
      if (aquariums.length === 0) return

      // 获取当前索引，计算下一个
      const currentIndex = indexMap[formId] ?? 0
      const nextIndex = (currentIndex + 1) % aquariums.length

      // 保存新索引
      indexMap[formId] = nextIndex
      await pref.put(EntryFormAbility.KEY_FORM_INDEX, JSON.stringify(indexMap))
      await pref.flush()

      // 更新卡片
      await this.updateAquariumCard(formId, aquariums[nextIndex], aquariums.length)

      console.info(`[EntryFormAbility] Switched to aquarium index ${nextIndex}`)
    } catch (err) {
      console.error('[EntryFormAbility] Failed to switch aquarium', err)
    }
  }

  // 加载并更新鱼缸卡片
  private async loadAndUpdateAquariumCard(formId: string, requestedIndex: number): Promise<void> {
    try {
      const pref = await preferences.getPreferences(this.context, EntryFormAbility.WIDGET_PREF_NAME)
      const indexJson = await pref.get(EntryFormAbility.KEY_FORM_INDEX, '{}') as string
      const indexMap = JSON.parse(indexJson) as FormAquariumIndex

      // 获取鱼缸列表
      const aquariums = await this.loadAquariumList()
      if (aquariums.length === 0) {
        // 没有鱼缸，显示空状态
        await this.updateEmptyAquariumCard(formId)
        return
      }

      // 确定要显示的索引
      let targetIndex: number
      if (requestedIndex === -1) {
        // 使用已保存的索引
        targetIndex = indexMap[formId] ?? 0
      } else {
        targetIndex = requestedIndex
      }

      // 确保索引有效
      if (targetIndex >= aquariums.length) {
        targetIndex = 0
      }

      // 保存索引
      indexMap[formId] = targetIndex
      await pref.put(EntryFormAbility.KEY_FORM_INDEX, JSON.stringify(indexMap))
      await pref.flush()

      // 更新卡片
      await this.updateAquariumCard(formId, aquariums[targetIndex], aquariums.length)
    } catch (err) {
      console.error('[EntryFormAbility] Failed to load aquarium data', err)
    }
  }

  // 更新鱼缸卡片数据
  private async updateAquariumCard(formId: string, aquarium: AquariumInfo, totalCount: number): Promise<void> {
    const formData = formBindingData.createFormBindingData({
      'aquariumId': aquarium.id,
      'aquariumName': aquarium.name,
      'fishCount': aquarium.fishCount,
      'temperature': aquarium.temperature.replace('°C', ''),
      'lastFeedTime': '08:00', // TODO: 从活动日志获取
      'stabilityScore': 85, // TODO: 从稳定性服务获取
      'taskCount': 3,
      'completedCount': 1,
      'totalAquariums': totalCount
    })

    try {
      await formProvider.updateForm(formId, formData)
      console.info(`[EntryFormAbility] Updated card for aquarium: ${aquarium.name}`)
    } catch (err) {
      console.error('[EntryFormAbility] Failed to update form', err)
    }
  }

  // 更新空状态卡片
  private async updateEmptyAquariumCard(formId: string): Promise<void> {
    const formData = formBindingData.createFormBindingData({
      'aquariumId': 0,
      'aquariumName': '暂无鱼缸',
      'fishCount': 0,
      'temperature': '--',
      'lastFeedTime': '--:--',
      'stabilityScore': 0,
      'taskCount': 0,
      'completedCount': 0,
      'totalAquariums': 0
    })

    try {
      await formProvider.updateForm(formId, formData)
    } catch (err) {
      console.error('[EntryFormAbility] Failed to update empty form', err)
    }
  }

  // 从存储加载鱼缸列表
  private async loadAquariumList(): Promise<AquariumInfo[]> {
    try {
      const pref = await preferences.getPreferences(this.context, 'aquarium_store')
      const aquariumsJson = await pref.get('aquariums', '') as string

      if (!aquariumsJson || aquariumsJson.length === 0) {
        return []
      }

      const parsed = JSON.parse(aquariumsJson) as AquariumStorageItem[]
      return parsed.map((item: AquariumStorageItem) => ({
        id: item.id,
        name: item.name,
        fishCount: item.fishCount,
        temperature: item.temperature
      }))
    } catch (err) {
      console.error('[EntryFormAbility] Failed to load aquarium list', err)
      return []
    }
  }

  // 移除卡片索引记录
  private async removeFormIndex(formId: string): Promise<void> {
    try {
      const pref = await preferences.getPreferences(this.context, EntryFormAbility.WIDGET_PREF_NAME)
      const indexJson = await pref.get(EntryFormAbility.KEY_FORM_INDEX, '{}') as string
      const indexMap = JSON.parse(indexJson) as FormAquariumIndex

      delete indexMap[formId]

      await pref.put(EntryFormAbility.KEY_FORM_INDEX, JSON.stringify(indexMap))
      await pref.flush()
    } catch (err) {
      console.error('[EntryFormAbility] Failed to remove form index', err)
    }
  }
}

// 鱼缸信息接口
interface AquariumInfo {
  id: number
  name: string
  fishCount: number
  temperature: string
}

// 存储项接口
interface AquariumStorageItem {
  id: number
  name: string
  fishCount: number
  temperature: string
}
