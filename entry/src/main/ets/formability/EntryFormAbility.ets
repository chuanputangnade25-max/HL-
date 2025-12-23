// 卡片扩展能力
import { formBindingData, FormExtensionAbility, formInfo, formProvider } from '@kit.FormKit'
import { Want } from '@kit.AbilityKit'

export default class EntryFormAbility extends FormExtensionAbility {
  onAddForm(want: Want): formBindingData.FormBindingData {
    const formId = want.parameters?.[formInfo.FormParam.IDENTITY_KEY] as string
    const formName = want.parameters?.[formInfo.FormParam.NAME_KEY] as string
    console.info(`[EntryFormAbility] onAddForm: formId=${formId}, formName=${formName}`)

    if (formName === 'AquariumStatus') {
      return formBindingData.createFormBindingData({
        'aquariumName': '我的鱼缸',
        'fishCount': 5,
        'temperature': '26',
        'lastFeedTime': '08:00',
        'stabilityScore': 85,
        'taskCount': 3,
        'completedCount': 1
      })
    }

    return formBindingData.createFormBindingData({
      'totalCount': 3,
      'completedCount': 1,
      'nextTaskIcon': '🍽️',
      'nextTaskName': '喂食提醒',
      'nextTaskTime': '08:00'
    })
  }

  onUpdateForm(formId: string): void {
    console.info(`[EntryFormAbility] onUpdateForm: formId=${formId}`)
  }

  onFormEvent(formId: string, message: string): void {
    console.info(`[EntryFormAbility] onFormEvent: formId=${formId}`)
  }

  onRemoveForm(formId: string): void {
    console.info(`[EntryFormAbility] onRemoveForm: formId=${formId}`)
  }
}
