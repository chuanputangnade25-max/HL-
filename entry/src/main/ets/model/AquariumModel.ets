// 鱼缸数据模型
import { preferences } from '@kit.ArkData'
import { common } from '@kit.AbilityKit'

// 鱼缸中的鱼只数据
export class AquariumFish {
  fishId: number = 0
  name: string = ''
  scientificName: string = ''
  count: number = 0
  category: string = ''
  icon: string = ''
  iconBgColor: string = ''
}

export class AquariumData {
  id: number = 0
  name: string = ''
  volume: string = ''
  fishCount: number = 0
  temperature: string = ''
  status: string = ''
  statusColor: string = ''
  type: string = ''
  filterType: string = ''
  locationNotes: string = ''
  coverImage: string = ''  // 鱼缸封面照片URI
  fishes: AquariumFish[] = []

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

  // 转换为JSON字符串用于存储
  toJsonString(): string {
    return JSON.stringify({
      id: this.id,
      name: this.name,
      volume: this.volume,
      fishCount: this.fishCount,
      temperature: this.temperature,
      status: this.status,
      statusColor: this.statusColor,
      type: this.type,
      filterType: this.filterType,
      locationNotes: this.locationNotes,
      coverImage: this.coverImage,
      fishes: this.fishes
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
    aquarium.filterType = obj.filterType || ''
    aquarium.locationNotes = obj.locationNotes || ''
    aquarium.coverImage = obj.coverImage || ''
    aquarium.fishes = obj.fishes || []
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
  status: string
  statusColor: string
  type: string
  filterType: string
  locationNotes: string
  coverImage: string
  fishes: AquariumFish[]
}

// 全局鱼缸数据存储
class AquariumStore {
  private static instance: AquariumStore
  private aquariums: AquariumData[] = []
  private nextId: number = 1
  private listeners: (() => void)[] = []
  private dataStore: preferences.Preferences | null = null
  private isInitialized: boolean = false
  private static readonly STORE_NAME = 'aquarium_store'
  private static readonly KEY_AQUARIUMS = 'aquariums'
  private static readonly KEY_NEXT_ID = 'next_id'

  private constructor() {
    this.initDefaultData()
  }

  private initDefaultData(): void {
    // 初始化示例水族箱数据 - 只保留书房草缸
    const aquarium1 = new AquariumData(1, '书房草缸', '120L', 25, '25°C', '优秀', '#36e27b', '草缸')
    aquarium1.filterType = '滤筒'
    aquarium1.locationNotes = '书房窗边'
    aquarium1.coverImage = 'resource://app.media.OIP'  // 默认封面图片

    this.aquariums = [aquarium1]
    this.nextId = 2
  }

  // 初始化持久化存储
  public async initStorage(context: common.UIAbilityContext): Promise<void> {
    if (this.isInitialized) {
      return
    }
    try {
      this.dataStore = await preferences.getPreferences(context, AquariumStore.STORE_NAME)
      await this.loadFromStorage()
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
    } catch (err) {
      console.error('AquariumStore: Failed to save to storage', err)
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
    this.aquariums.push(aquarium)
    this.saveToStorage()
    this.notifyListeners()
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

  private notifyListeners(): void {
    for (let i = 0; i < this.listeners.length; i++) {
      this.listeners[i]()
    }
  }
}

export const aquariumStore = AquariumStore.getInstance()
