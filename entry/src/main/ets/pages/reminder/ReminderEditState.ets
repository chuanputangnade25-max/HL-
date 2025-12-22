// 提醒设置页编辑状态管理
import { FrequencyRule } from '../../model/ReminderTypes'

// 编辑中的提醒数据结构
export class EditingReminder {
  id: number = 0
  typeId: string = ''
  icon: string = ''
  name: string = ''
  enabled: boolean = true
  aquariumId: number = 0
  frequency: FrequencyRule = new FrequencyRule()
  times: string[] = []
  notes: string = ''
  iconColor: string = ''
  isNew: boolean = false // 标记是否为新添加的提醒

  constructor(
    id: number,
    typeId: string,
    icon: string,
    name: string,
    enabled: boolean,
    aquariumId: number,
    frequency: FrequencyRule,
    times: string[],
    iconColor: string,
    isNew: boolean = false
  ) {
    this.id = id
    this.typeId = typeId
    this.icon = icon
    this.name = name
    this.enabled = enabled
    this.aquariumId = aquariumId
    this.frequency = frequency
    this.times = times
    this.iconColor = iconColor
    this.isNew = isNew
  }

  // 深拷贝
  clone(): EditingReminder {
    return new EditingReminder(
      this.id,
      this.typeId,
      this.icon,
      this.name,
      this.enabled,
      this.aquariumId,
      this.frequency.clone(),
      [...this.times],
      this.iconColor,
      this.isNew
    )
  }
}

export class ReminderEditState {
  private originalReminders: EditingReminder[] = []
  private editingReminders: EditingReminder[] = []
  private hasChanges: boolean = false
  private nextTempId: number = 10000

  // 进入编辑模式：深拷贝原始数据
  enterEditMode(reminders: EditingReminder[]): void {
    this.originalReminders = reminders
    this.editingReminders = this.deepClone(reminders)
    this.hasChanges = false
  }

  // 获取当前编辑状态
  getEditingReminders(): EditingReminder[] {
    return this.editingReminders
  }

  // 获取指定鱼缸的提醒
  getRemindersForAquarium(aquariumId: number): EditingReminder[] {
    return this.editingReminders.filter((r: EditingReminder): boolean => {
      return r.aquariumId === aquariumId
    })
  }

  // 修改提醒启用状态
  toggleEnabled(id: number): void {
    const reminder = this.editingReminders.find((r: EditingReminder): boolean => r.id === id)
    if (reminder) {
      reminder.enabled = !reminder.enabled
      this.hasChanges = true
    }
  }

  // 更新提醒频率
  updateFrequency(id: number, frequency: FrequencyRule): void {
    const reminder = this.editingReminders.find((r: EditingReminder): boolean => r.id === id)
    if (reminder) {
      reminder.frequency = frequency
      this.hasChanges = true
    }
  }

  // 更新提醒时间
  updateTimes(id: number, times: string[]): void {
    const reminder = this.editingReminders.find((r: EditingReminder): boolean => r.id === id)
    if (reminder) {
      reminder.times = times
      this.hasChanges = true
    }
  }

  // 添加新提醒
  addReminder(reminder: EditingReminder): void {
    reminder.id = this.nextTempId++
    reminder.isNew = true
    this.editingReminders.push(reminder)
    this.hasChanges = true
  }

  // 删除提醒
  deleteReminder(id: number): void {
    this.editingReminders = this.editingReminders.filter((r: EditingReminder): boolean => r.id !== id)
    this.hasChanges = true
  }

  // 确认保存：返回需要保存的数据
  confirmChanges(): EditingReminder[] | null {
    if (!this.hasChanges) return null
    return this.editingReminders
  }

  // 取消编辑：恢复原始数据
  cancelChanges(): void {
    this.editingReminders = this.deepClone(this.originalReminders)
    this.hasChanges = false
  }

  // 检查是否有未保存的更改
  hasUnsavedChanges(): boolean {
    return this.hasChanges
  }

  // 标记有更改
  markAsChanged(): void {
    this.hasChanges = true
  }

  // 重置更改标记
  resetChanges(): void {
    this.hasChanges = false
  }

  // 深拷贝提醒列表
  private deepClone(reminders: EditingReminder[]): EditingReminder[] {
    const result: EditingReminder[] = []
    for (let i = 0; i < reminders.length; i++) {
      result.push(reminders[i].clone())
    }
    return result
  }
}
