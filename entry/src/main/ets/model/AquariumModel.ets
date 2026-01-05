// 鱼缸数据模型
import { preferences } from '@kit.ArkData'
import { common } from '@kit.AbilityKit'
import { achievementStore } from './AchievementModel'

// 鱼缸中的鱼只数据
export class AquariumFish {
  fishId: number = 0
  name: string = ''
  scientificName: string = ''
  count: number = 0
  category: string = ''
  icon: string = ''
  iconBgColor: string = ''
  imageUrl: string = ''  // 鱼种图片资源名称
}

// BLE 最后状态缓存
export interface LastBleStatus {
  temperature: number    // 水温，单位 0.1℃
  ph: number             // pH值，单位 0.01
  tds: number            // TDS，单位 ppm
  waterLevel: number     // 水位，0-100%
  timestamp: number      // 时间戳
}

export class AquariumData {
  id: number = 0
  name: string = ''
  volume: string = ''
  fishCount: number = 0
  temperature: string = ''
  ph: string = '7.0'  // pH值
  status: string = ''
  statusColor: string = ''
  type: string = ''
  filterType: string = ''
  locationNotes: string = ''
  coverImage: string = ''  // 鱼缸封面照片URI
  fishes: AquariumFish[] = []
  createdAt: string = ''   // 鱼缸创建日期，格式: YYYY-MM-DD

  // 蓝牙相关字段
  boundDeviceId: string = ''      // 绑定的设备ID
  boundDeviceMac: string = ''     // 绑定的设备MAC地址
  boundDeviceName: string = ''    // 绑定的设备名称
  lastBleStatus: LastBleStatus | null = null  // 最后一次BLE状态

  constructor(
    id: number,
    name: string,
    volume: string,
    fishCount: number,
    temperature: string,
    status: string,
    statusColor: string,
    type: string
  ) {
    this.id = id
    this.name = name
    this.volume = volume
    this.fishCount = fishCount
    this.temperature = temperature
    this.status = status
    this.statusColor = statusColor
    this.type = type
  }

  getTotalFishCount(): number {
    let sum = 0
    for (let i = 0; i < this.fishes.length; i++) {
      sum += this.fishes[i].count
    }
    return sum
  }

  getSpeciesCount(): number {
    return this.fishes.length
  }

  getFishesByCategory(category: string): AquariumFish[] {
    return this.fishes.filter((f: AquariumFish) => f.category === category)
  }

  getCategories(): string[] {
    const result: string[] = []
    for (let i = 0; i < this.fishes.length; i++) {
      const cat = this.fishes[i].category
      if (result.indexOf(cat) === -1) {
        result.push(cat)
      }
    }
    return result
  }

  // 检查是否绑定了蓝牙设备
  hasBoundDevice(): boolean {
    return this.boundDeviceMac.length > 0
  }

  // 转换为JSON字符串用于存储
  toJsonString(): string {
    return JSON.stringify({
      id: this.id,
      name: this.name,
      volume: this.volume,
      fishCount: this.fishCount,
      temperature: this.temperature,
      ph: this.ph,
      status: this.status,
      statusColor: this.statusColor,
      type: this.type,
      filterType: this.filterType,
      locationNotes: this.locationNotes,
      coverImage: this.coverImage,
      fishes: this.fishes,
      createdAt: this.createdAt,
      boundDeviceId: this.boundDeviceId,
      boundDeviceMac: this.boundDeviceMac,
      boundDeviceName: this.boundDeviceName,
      lastBleStatus: this.lastBleStatus
    } as AquariumStorageData)
  }

  // 从存储对象恢复
  static fromStorageObject(obj: AquariumStorageData): AquariumData {
    const aquarium = new AquariumData(
      obj.id,
      obj.name,
      obj.volume,
      obj.fishCount,
      obj.temperature,
      obj.status,
      obj.statusColor,
      obj.type
    )
    aquarium.ph = obj.ph || '7.0'
    aquarium.filterType = obj.filterType || ''
    aquarium.locationNotes = obj.locationNotes || ''
    aquarium.coverImage = obj.coverImage || ''
    aquarium.fishes = obj.fishes || []
    aquarium.createdAt = obj.createdAt || ''
    // 蓝牙相关
    aquarium.boundDeviceId = obj.boundDeviceId || ''
    aquarium.boundDeviceMac = obj.boundDeviceMac || ''
    aquarium.boundDeviceName = obj.boundDeviceName || ''
    aquarium.lastBleStatus = obj.lastBleStatus || null
    return aquarium
  }
}

// 用于存储的数据接口
interface AquariumStorageData {
  id: number
  name: string
  volume: string
  fishCount: number
  temperature: string
  ph: string
  status: string
  statusColor: string
  type: string
  filterType: string
  locationNotes: string
  coverImage: string
  fishes: AquariumFish[]
  createdAt: string
  // 蓝牙相关
  boundDeviceId: string
  boundDeviceMac: string
  boundDeviceName: string
  lastBleStatus: LastBleStatus | null
}

// 全局鱼缸数据存储
class AquariumStore {
  private static instance: AquariumStore
  private aquariums: AquariumData[] = []
  private nextId: number = 1
  private listeners: (() => void)[] = []
  private dataStore: preferences.Preferences | null = null
  private widgetDataStore: preferences.Preferences | null = null  // 卡片数据共享存储
  private isInitialized: boolean = false
  private static readonly STORE_NAME = 'aquarium_store'
  private static readonly KEY_AQUARIUMS = 'aquariums'
  private static readonly KEY_NEXT_ID = 'next_id'
  // 卡片共享存储（FormExtensionAbility 可访问）
  private static readonly WIDGET_STORE_NAME = 'widget_aquarium_data'
  private static readonly KEY_WIDGET_AQUARIUMS = 'widget_aquariums'

  private constructor() {
    this.initDefaultData()
  }

  private initDefaultData(): void {
    // 不再初始化样品鱼缸，用户需要自己添加鱼缸
    this.aquariums = []
    this.nextId = 1
  }

  // 初始化持久化存储
  public async initStorage(context: common.UIAbilityContext): Promise<void> {
    if (this.isInitialized) {
      return
    }
    try {
      this.dataStore = await preferences.getPreferences(context, AquariumStore.STORE_NAME)
      // 初始化卡片共享存储
      this.widgetDataStore = await preferences.getPreferences(context, AquariumStore.WIDGET_STORE_NAME)

      // 从存储加载数据
      await this.loadFromStorage()

      // 如果没有数据，使用默认数据（首次安装）
      if (this.aquariums.length === 0) {
        this.initDefaultData()
        await this.saveToStorage()
      }

      // 同步数据到卡片共享存储
      await this.syncToWidgetStore()

      this.isInitialized = true
    } catch (err) {
      console.error('AquariumStore: Failed to init storage', err)
    }
  }

  // 从存储加载数据
  private async loadFromStorage(): Promise<void> {
    if (!this.dataStore) {
      return
    }
    try {
      const aquariumsJson = await this.dataStore.get(AquariumStore.KEY_AQUARIUMS, '') as string
      const nextId = await this.dataStore.get(AquariumStore.KEY_NEXT_ID, 0) as number

      if (aquariumsJson && aquariumsJson.length > 0) {
        const parsed = JSON.parse(aquariumsJson) as AquariumStorageData[]
        this.aquariums = parsed.map((obj: AquariumStorageData) => AquariumData.fromStorageObject(obj))
        this.nextId = nextId > 0 ? nextId : this.aquariums.length + 1
      }
      // 如果没有存储数据，保持默认数据
    } catch (err) {
      console.error('AquariumStore: Failed to load from storage', err)
    }
  }

  // 保存数据到存储
  private async saveToStorage(): Promise<void> {
    if (!this.dataStore) {
      return
    }
    try {
      const storageArray: string[] = this.aquariums.map((a: AquariumData) => a.toJsonString())
      const aquariumsJson = '[' + storageArray.join(',') + ']'
      await this.dataStore.put(AquariumStore.KEY_AQUARIUMS, aquariumsJson)
      await this.dataStore.put(AquariumStore.KEY_NEXT_ID, this.nextId)
      await this.dataStore.flush()

      // 同步到卡片共享存储
      await this.syncToWidgetStore()
    } catch (err) {
      console.error('AquariumStore: Failed to save to storage', err)
    }
  }

  // 同步数据到卡片共享存储（供 FormExtensionAbility 读取）
  private async syncToWidgetStore(): Promise<void> {
    if (!this.widgetDataStore) {
      return
    }
    try {
      // 构建简化的鱼缸数据供卡片使用
      const widgetData: WidgetAquariumData[] = this.aquariums.map((a: AquariumData) => {
        const data: WidgetAquariumData = {
          id: a.id,
          name: a.name,
          type: a.type,
          volume: a.volume,
          fishCount: a.fishCount,
          temperature: a.temperature,
          status: a.status,
          coverImage: a.coverImage
        }
        return data
      })
      const widgetJson = JSON.stringify(widgetData)
      await this.widgetDataStore.put(AquariumStore.KEY_WIDGET_AQUARIUMS, widgetJson)
      await this.widgetDataStore.flush()
      console.info(`AquariumStore: Synced ${widgetData.length} aquariums to widget store`)
    } catch (err) {
      console.error('AquariumStore: Failed to sync to widget store', err)
    }
  }

  public static getInstance(): AquariumStore {
    if (!AquariumStore.instance) {
      AquariumStore.instance = new AquariumStore()
    }
    return AquariumStore.instance
  }

  public getAquariums(): AquariumData[] {
    return this.aquariums
  }

  public addAquarium(aquarium: AquariumData): void {
    aquarium.id = this.nextId++
    // 设置创建日期为今天
    if (!aquarium.createdAt) {
      const now = new Date()
      aquarium.createdAt = `${now.getFullYear()}-${(now.getMonth() + 1).toString().padStart(2, '0')}-${now.getDate().toString().padStart(2, '0')}`
    }

    // 不自动绑定蓝牙设备，用户需要手动扫描绑定

    this.aquariums.push(aquarium)
    this.saveToStorage()
    this.notifyListeners()

    // 更新成就进度
    this.updateAchievementProgress()
  }

  // 更新成就进度
  private updateAchievementProgress(): void {
    // 多鱼缸管理成就
    achievementStore.updateProgress('multi_aquarium', this.aquariums.length)

    // 首次记录成就
    if (this.aquariums.length > 0) {
      achievementStore.updateProgress('first_record', 1)

      // 设置首次使用日期（用于养鱼天数成就）
      achievementStore.setFirstUseDate(Date.now())
    }

    // 检查养鱼天数成就
    this.checkExperienceAchievements()
  }

  // 检查经验型成就（养鱼天数）
  private checkExperienceAchievements(): void {
    const firstUseDate = achievementStore.getFirstUseDate()
    if (firstUseDate > 0) {
      const daysSinceFirstUse = Math.floor((Date.now() - firstUseDate) / (24 * 60 * 60 * 1000))
      achievementStore.updateProgress('experience_30', Math.min(daysSinceFirstUse, 30))
      achievementStore.updateProgress('experience_100', Math.min(daysSinceFirstUse, 100))
    }
  }

  public updateAquarium(id: number, aquarium: AquariumData): void {
    const index = this.aquariums.findIndex((a: AquariumData) => a.id === id)
    if (index !== -1) {
      this.aquariums[index] = aquarium
      this.saveToStorage()
      this.notifyListeners()
    }
  }

  public deleteAquarium(id: number): void {
    this.aquariums = this.aquariums.filter((a: AquariumData) => a.id !== id)
    this.saveToStorage()
    this.notifyListeners()
    // 通知提醒系统清理关联的提醒
    this.notifyReminderCleanup(id)
  }

  // 通知提醒系统清理关联的提醒（延迟导入避免循环依赖）
  private notifyReminderCleanup(aquariumId: number): void {
    // 使用动态导入避免循环依赖
    import('../model/ReminderModel').then((module) => {
      module.reminderStore.cleanupInvalidAquariumReminders(aquariumId)
    }).catch((err: Error) => {
      console.error('AquariumStore: Failed to cleanup reminders', err)
    })
  }

  public getAquariumById(id: number): AquariumData | undefined {
    return this.aquariums.find((a: AquariumData) => a.id === id)
  }

  public getTotalFishCount(): number {
    let sum = 0
    for (let i = 0; i < this.aquariums.length; i++) {
      sum += this.aquariums[i].fishCount
    }
    return sum
  }

  public getTotalVolume(): number {
    let sum = 0
    for (let i = 0; i < this.aquariums.length; i++) {
      const vol = parseInt(this.aquariums[i].volume.replace('L', ''))
      if (!isNaN(vol)) {
        sum += vol
      }
    }
    return sum
  }

  public addListener(listener: () => void): void {
    this.listeners.push(listener)
  }

  public removeListener(listener: () => void): void {
    this.listeners = this.listeners.filter((l: () => void) => l !== listener)
  }

  // 重置为默认数据（清除所有存储的数据）
  public async resetToDefault(): Promise<void> {
    this.initDefaultData()
    if (this.dataStore) {
      try {
        await this.dataStore.clear()
        await this.dataStore.flush()
      } catch (err) {
        console.error('AquariumStore: Failed to clear storage', err)
      }
    }
    this.notifyListeners()
  }

  private notifyListeners(): void {
    for (let i = 0; i < this.listeners.length; i++) {
      this.listeners[i]()
    }
  }
}

export const aquariumStore = AquariumStore.getInstance()

// 卡片共享数据接口（简化版，供 FormExtensionAbility 使用）
interface WidgetAquariumData {
  id: number
  name: string
  type: string
  volume: string
  fishCount: number
  temperature: string
  status: string
  coverImage: string
}
