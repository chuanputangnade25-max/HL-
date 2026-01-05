/**
 * 鱼缸数据工具函数
 * 提供可测试的纯函数用于数据操作
 */

import { AquariumData, AquariumFish } from '../model/AquariumModel'

/**
 * 计算鱼缸中鱼只总数
 * @param fishes 鱼只数组
 * @returns 鱼只总数
 */
export function calculateTotalFishCount(fishes: AquariumFish[]): number {
  let sum = 0
  for (let i = 0; i < fishes.length; i++) {
    sum += fishes[i].count
  }
  return sum
}

/**
 * 更新鱼缸数据中的fishCount字段
 * 确保fishCount与fishes数组中的总数一致
 * @param aquarium 鱼缸数据
 * @returns 更新后的鱼缸数据（新对象）
 */
export function syncFishCount(aquarium: AquariumData): AquariumData {
  const updated = new AquariumData(
    aquarium.id,
    aquarium.name,
    aquarium.volume,
    calculateTotalFishCount(aquarium.fishes),
    aquarium.temperature,
    aquarium.status,
    aquarium.statusColor,
    aquarium.type
  )
  updated.ph = aquarium.ph
  updated.filterType = aquarium.filterType
  updated.locationNotes = aquarium.locationNotes
  updated.coverImage = aquarium.coverImage
  updated.fishes = aquarium.fishes
  updated.createdAt = aquarium.createdAt
  updated.boundDeviceId = aquarium.boundDeviceId
  updated.boundDeviceMac = aquarium.boundDeviceMac
  updated.boundDeviceName = aquarium.boundDeviceName
  updated.lastBleStatus = aquarium.lastBleStatus
  return updated
}

/**
 * 验证鱼缸数据一致性
 * 检查fishCount是否与fishes数组中的总数一致
 * @param aquarium 鱼缸数据
 * @returns true 如果数据一致
 */
export function validateFishCountConsistency(aquarium: AquariumData): boolean {
  const actualCount = calculateTotalFishCount(aquarium.fishes)
  return aquarium.fishCount === actualCount
}

/**
 * 增加鱼只数量
 * @param aquarium 鱼缸数据
 * @param fishIndex 鱼只在数组中的索引
 * @param delta 增加的数量
 * @returns 更新后的鱼缸数据（新对象）
 */
export function incrementFishCount(aquarium: AquariumData, fishIndex: number, delta: number): AquariumData {
  if (fishIndex < 0 || fishIndex >= aquarium.fishes.length) {
    return aquarium
  }

  // 创建新的fishes数组
  const newFishes: AquariumFish[] = []
  for (let i = 0; i < aquarium.fishes.length; i++) {
    const fish = aquarium.fishes[i]
    const newFish = new AquariumFish()
    newFish.fishId = fish.fishId
    newFish.name = fish.name
    newFish.scientificName = fish.scientificName
    newFish.count = i === fishIndex ? fish.count + delta : fish.count
    newFish.category = fish.category
    newFish.icon = fish.icon
    newFish.iconBgColor = fish.iconBgColor
    newFish.imageUrl = fish.imageUrl
    newFishes.push(newFish)
  }

  // 创建更新后的鱼缸
  const updated = new AquariumData(
    aquarium.id,
    aquarium.name,
    aquarium.volume,
    calculateTotalFishCount(newFishes),
    aquarium.temperature,
    aquarium.status,
    aquarium.statusColor,
    aquarium.type
  )
  updated.ph = aquarium.ph
  updated.filterType = aquarium.filterType
  updated.locationNotes = aquarium.locationNotes
  updated.coverImage = aquarium.coverImage
  updated.fishes = newFishes
  updated.createdAt = aquarium.createdAt
  updated.boundDeviceId = aquarium.boundDeviceId
  updated.boundDeviceMac = aquarium.boundDeviceMac
  updated.boundDeviceName = aquarium.boundDeviceName
  updated.lastBleStatus = aquarium.lastBleStatus
  return updated
}

/**
 * 模拟监听器通知
 * 用于测试监听器机制
 */
export class ListenerTracker {
  private callCounts: Map<string, number> = new Map()

  /**
   * 创建一个可追踪的监听器
   * @param id 监听器标识
   * @returns 监听器函数
   */
  createListener(id: string): () => void {
    this.callCounts.set(id, 0)
    return () => {
      const current = this.callCounts.get(id) || 0
      this.callCounts.set(id, current + 1)
    }
  }

  /**
   * 获取监听器被调用的次数
   * @param id 监听器标识
   * @returns 调用次数
   */
  getCallCount(id: string): number {
    return this.callCounts.get(id) || 0
  }

  /**
   * 重置所有计数
   */
  reset(): void {
    this.callCounts.clear()
  }

  /**
   * 验证所有监听器都被调用了指定次数
   * @param expectedCount 期望的调用次数
   * @returns true 如果所有监听器都被调用了指定次数
   */
  verifyAllCalled(expectedCount: number): boolean {
    const entries = Array.from(this.callCounts.entries())
    for (let i = 0; i < entries.length; i++) {
      if (entries[i][1] !== expectedCount) {
        return false
      }
    }
    return true
  }
}
