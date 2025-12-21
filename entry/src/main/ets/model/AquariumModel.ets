// 鱼缸数据模型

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
}

// 全局鱼缸数据存储
class AquariumStore {
  private static instance: AquariumStore
  private aquariums: AquariumData[] = []
  private nextId: number = 1
  private listeners: (() => void)[] = []

  private constructor() {
    this.initData()
  }

  private initData(): void {
    // 初始化示例水族箱数据
    const aquarium1 = new AquariumData(1, '客厅60缸', '60L', 12, '26°C', '良好', '#36e27b', '淡水')
    aquarium1.filterType = '上滤'
    aquarium1.locationNotes = '客厅电视柜旁'

    const aquarium2 = new AquariumData(2, '书房草缸', '120L', 25, '25°C', '优秀', '#36e27b', '草缸')
    aquarium2.filterType = '滤筒'
    aquarium2.locationNotes = '书房窗边'

    const aquarium3 = new AquariumData(3, '阳台虾缸', '30L', 50, '24°C', '良好', '#36e27b', '虾缸')
    aquarium3.filterType = '水妖精'
    aquarium3.locationNotes = '阳台花架上'

    this.aquariums = [aquarium1, aquarium2, aquarium3]
    this.nextId = 4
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
    this.notifyListeners()
  }

  public updateAquarium(id: number, aquarium: AquariumData): void {
    const index = this.aquariums.findIndex((a: AquariumData) => a.id === id)
    if (index !== -1) {
      this.aquariums[index] = aquarium
      this.notifyListeners()
    }
  }

  public deleteAquarium(id: number): void {
    this.aquariums = this.aquariums.filter((a: AquariumData) => a.id !== id)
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
