// 水质数据模型
import { preferences } from '@kit.ArkData'
import { common } from '@kit.AbilityKit'
import { achievementStore } from './AchievementModel'

// 单条水质记录
export interface WaterQualityRecord {
  id: number              // 记录ID
  aquariumId: number      // 所属鱼缸ID
  timestamp: number       // 记录时间戳
  temperature: number     // 温度 (°C)
  ph: number              // pH值
  tds?: number            // TDS (ppm)
  ammonia?: number        // 氨 (ppm)
  nitrite?: number        // 亚硝酸盐 (ppm)
  nitrate?: number        // 硝酸盐 (ppm)
  source: 'manual' | 'bluetooth'  // 数据来源
}

// 水质统计数据
export interface WaterQualityStats {
  avgTemperature: number
  minTemperature: number
  maxTemperature: number
  avgPh: number
  minPh: number
  maxPh: number
  recordCount: number
}

// 水质数据存储管理
class WaterQualityStore {
  private static instance: WaterQualityStore
  private records: WaterQualityRecord[] = []
  private nextId: number = 1
  private dataStore: preferences.Preferences | null = null
  private isInitialized: boolean = false
  private static readonly STORE_NAME = 'water_quality_store'
  private static readonly KEY_RECORDS = 'records'
  private static readonly KEY_NEXT_ID = 'next_id'

  private constructor() {}

  public static getInstance(): WaterQualityStore {
    if (!WaterQualityStore.instance) {
      WaterQualityStore.instance = new WaterQualityStore()
    }
    return WaterQualityStore.instance
  }

  // 初始化存储
  public async initStorage(context: common.UIAbilityContext): Promise<void> {
    if (this.isInitialized) return

    try {
      this.dataStore = await preferences.getPreferences(context, WaterQualityStore.STORE_NAME)
      await this.loadFromStorage()
      this.isInitialized = true
    } catch (err) {
      console.error('WaterQualityStore: Failed to init storage', err)
    }
  }

  // 从存储加载数据
  private async loadFromStorage(): Promise<void> {
    if (!this.dataStore) return

    try {
      const recordsJson = await this.dataStore.get(WaterQualityStore.KEY_RECORDS, '') as string
      const nextId = await this.dataStore.get(WaterQualityStore.KEY_NEXT_ID, 1) as number

      if (recordsJson && recordsJson.length > 0) {
        this.records = JSON.parse(recordsJson) as WaterQualityRecord[]
        this.nextId = nextId
      }
    } catch (err) {
      console.error('WaterQualityStore: Failed to load from storage', err)
    }
  }

  // 保存到存储
  private async saveToStorage(): Promise<void> {
    if (!this.dataStore) return

    try {
      await this.dataStore.put(WaterQualityStore.KEY_RECORDS, JSON.stringify(this.records))
      await this.dataStore.put(WaterQualityStore.KEY_NEXT_ID, this.nextId)
      await this.dataStore.flush()
    } catch (err) {
      console.error('WaterQualityStore: Failed to save to storage', err)
    }
  }

  // 添加水质记录的输入参数接口
  public async addRecord(
    aquariumId: number,
    timestamp: number,
    temperature: number,
    ph: number,
    source: 'manual' | 'bluetooth',
    tds?: number,
    ammonia?: number,
    nitrite?: number,
    nitrate?: number
  ): Promise<WaterQualityRecord> {
    const newRecord: WaterQualityRecord = {
      id: this.nextId++,
      aquariumId: aquariumId,
      timestamp: timestamp,
      temperature: temperature,
      ph: ph,
      source: source,
      tds: tds,
      ammonia: ammonia,
      nitrite: nitrite,
      nitrate: nitrate
    }
    this.records.push(newRecord)
    await this.saveToStorage()

    // 更新成就进度
    this.updateAchievementProgress(aquariumId)

    return newRecord
  }

  // 更新成就进度
  private updateAchievementProgress(aquariumId: number): void {
    // 检查水温稳定成就
    const weekRecords = this.getWeeklyData(aquariumId)
    if (weekRecords.length >= 7) {
      // 检查温度是否在安全范围 (22-28°C)
      const allInRange = weekRecords.every((r: WaterQualityRecord) =>
        r.temperature >= 22 && r.temperature <= 28
      )
      if (allInRange) {
        achievementStore.updateProgress('temp_stable_7', 7)
      }
    }

    // 检查pH稳定成就
    if (weekRecords.length >= 7) {
      // 检查pH是否在推荐范围 (6.5-7.5)
      const allPhInRange = weekRecords.every((r: WaterQualityRecord) =>
        r.ph >= 6.5 && r.ph <= 7.5
      )
      if (allPhInRange) {
        achievementStore.updateProgress('ph_stable_7', 7)
      }
    }
  }

  // 获取指定鱼缸的水质记录
  public getRecordsByAquarium(aquariumId: number, startTime?: number, endTime?: number): WaterQualityRecord[] {
    let filtered = this.records.filter((r: WaterQualityRecord) => r.aquariumId === aquariumId)

    if (startTime !== undefined) {
      filtered = filtered.filter((r: WaterQualityRecord) => r.timestamp >= startTime)
    }
    if (endTime !== undefined) {
      filtered = filtered.filter((r: WaterQualityRecord) => r.timestamp <= endTime)
    }

    return filtered.sort((a: WaterQualityRecord, b: WaterQualityRecord) => a.timestamp - b.timestamp)
  }

  // 获取最近N条记录
  public getRecentRecords(aquariumId: number, count: number): WaterQualityRecord[] {
    const records = this.getRecordsByAquarium(aquariumId)
    return records.slice(-count)
  }

  // 获取指定时间范围的统计数据
  public getStats(aquariumId: number, startTime: number, endTime: number): WaterQualityStats {
    const records = this.getRecordsByAquarium(aquariumId, startTime, endTime)

    if (records.length === 0) {
      return {
        avgTemperature: 0,
        minTemperature: 0,
        maxTemperature: 0,
        avgPh: 0,
        minPh: 0,
        maxPh: 0,
        recordCount: 0
      }
    }

    const temps = records.map((r: WaterQualityRecord) => r.temperature)
    const phs = records.map((r: WaterQualityRecord) => r.ph)

    // 计算最小值和最大值（不使用展开运算符）
    let minTemp = temps[0]
    let maxTemp = temps[0]
    for (let i = 1; i < temps.length; i++) {
      if (temps[i] < minTemp) minTemp = temps[i]
      if (temps[i] > maxTemp) maxTemp = temps[i]
    }

    let minPh = phs[0]
    let maxPh = phs[0]
    for (let i = 1; i < phs.length; i++) {
      if (phs[i] < minPh) minPh = phs[i]
      if (phs[i] > maxPh) maxPh = phs[i]
    }

    return {
      avgTemperature: temps.reduce((a: number, b: number) => a + b, 0) / temps.length,
      minTemperature: minTemp,
      maxTemperature: maxTemp,
      avgPh: phs.reduce((a: number, b: number) => a + b, 0) / phs.length,
      minPh: minPh,
      maxPh: maxPh,
      recordCount: records.length
    }
  }

  // 获取本周数据（按天聚合）
  public getWeeklyData(aquariumId: number): WaterQualityRecord[] {
    const now = Date.now()
    const weekAgo = now - 7 * 24 * 60 * 60 * 1000
    return this.getRecordsByAquarium(aquariumId, weekAgo, now)
  }

  // 获取本月数据
  public getMonthlyData(aquariumId: number): WaterQualityRecord[] {
    const now = Date.now()
    const monthAgo = now - 30 * 24 * 60 * 60 * 1000
    return this.getRecordsByAquarium(aquariumId, monthAgo, now)
  }

  // 获取全年数据
  public getYearlyData(aquariumId: number): WaterQualityRecord[] {
    const now = Date.now()
    const yearAgo = now - 365 * 24 * 60 * 60 * 1000
    return this.getRecordsByAquarium(aquariumId, yearAgo, now)
  }

  // 删除指定鱼缸的所有记录
  public async deleteRecordsByAquarium(aquariumId: number): Promise<void> {
    this.records = this.records.filter((r: WaterQualityRecord) => r.aquariumId !== aquariumId)
    await this.saveToStorage()
  }

  // 清空所有数据
  public async clearAll(): Promise<void> {
    this.records = []
    this.nextId = 1
    await this.saveToStorage()
  }
}

export const waterQualityStore = WaterQualityStore.getInstance()
