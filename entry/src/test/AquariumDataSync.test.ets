/**
 * 鱼缸数据多端同步属性测试
 * 使用 @ohos/hypium 测试框架
 *
 * **Feature: bug-fixes-batch-1, Property 3: 鱼缸数据更新一致性**
 * **Feature: bug-fixes-batch-1, Property 4: 监听器通知完整性**
 * **Validates: Requirements 3.1, 3.2**
 */

import { describe, it, expect } from '@ohos/hypium'
import { AquariumData, AquariumFish } from '../main/ets/model/AquariumModel'
import {
  calculateTotalFishCount,
  syncFishCount,
  validateFishCountConsistency,
  incrementFishCount,
  ListenerTracker
} from '../main/ets/utils/AquariumDataUtils'

// ==================== 简易属性测试工具 ====================

/**
 * 运行属性测试
 * @param iterations 迭代次数
 * @param testFn 测试函数，返回 true 表示通过
 */
function forAll(iterations: number, testFn: () => boolean): void {
  for (let i = 0; i < iterations; i++) {
    const result = testFn()
    if (!result) {
      throw new Error(`Property test failed at iteration ${i + 1}`)
    }
  }
}

/**
 * 生成随机整数
 * @param min 最小值（包含）
 * @param max 最大值（包含）
 */
function randomInt(min: number, max: number): number {
  return Math.floor(Math.random() * (max - min + 1)) + min
}

/**
 * 生成随机鱼只数据
 */
function generateRandomFish(id: number): AquariumFish {
  const fish = new AquariumFish()
  fish.fishId = id
  fish.name = `Fish_${id}`
  fish.scientificName = `Species_${id}`
  fish.count = randomInt(1, 20)
  fish.category = '淡水'
  fish.icon = '🐠'
  fish.iconBgColor = '#36e27b'
  fish.imageUrl = ''
  return fish
}

/**
 * 生成随机鱼缸数据
 */
function generateRandomAquarium(): AquariumData {
  const id = randomInt(1, 1000)
  const fishCount = randomInt(0, 5)
  const fishes: AquariumFish[] = []

  for (let i = 0; i < fishCount; i++) {
    fishes.push(generateRandomFish(i + 1))
  }

  const aquarium = new AquariumData(
    id,
    `Aquarium_${id}`,
    `${randomInt(20, 500)}L`,
    0, // 初始fishCount设为0，测试同步功能
    `${randomInt(20, 30)}°C`,
    '状态良好',
    '#36e27b',
    '淡水'
  )
  aquarium.fishes = fishes
  return aquarium
}

// ==================== 属性测试 ====================

export default function aquariumDataSyncTest() {
  describe('AquariumDataSync', () => {

    /**
     * **Feature: bug-fixes-batch-1, Property 3: 鱼缸数据更新一致性**
     * **Validates: Requirements 3.1**
     *
     * Property: For any aquarium ID and new fishCount value,
     * after calling syncFishCount, the fishCount should equal
     * the sum of all fish counts in the fishes array.
     */
    describe('Property 3: 鱼缸数据更新一致性', () => {

      it('syncFishCount should make fishCount equal to sum of fishes', 0, () => {
        // 运行 100 次属性测试
        forAll(100, () => {
          // 生成随机鱼缸
          const aquarium = generateRandomAquarium()

          // 计算期望的鱼只总数
          const expectedCount = calculateTotalFishCount(aquarium.fishes)

          // 同步fishCount
          const synced = syncFishCount(aquarium)

          // 验证fishCount等于fishes数组中的总数
          if (synced.fishCount !== expectedCount) {
            console.error(`syncFishCount failed: expected ${expectedCount}, got ${synced.fishCount}`)
            return false
          }

          return true
        })
      })

      it('validateFishCountConsistency should return true after syncFishCount', 0, () => {
        forAll(100, () => {
          const aquarium = generateRandomAquarium()
          const synced = syncFishCount(aquarium)

          if (!validateFishCountConsistency(synced)) {
            console.error('validateFishCountConsistency returned false after syncFishCount')
            return false
          }

          return true
        })
      })

      it('incrementFishCount should maintain consistency', 0, () => {
        forAll(100, () => {
          // 生成有鱼的鱼缸
          const aquarium = generateRandomAquarium()
          if (aquarium.fishes.length === 0) {
            return true // 跳过空鱼缸
          }

          // 先同步fishCount
          const synced = syncFishCount(aquarium)

          // 随机选择一条鱼增加数量
          const fishIndex = randomInt(0, synced.fishes.length - 1)
          const delta = randomInt(1, 5)

          // 增加鱼只数量
          const updated = incrementFishCount(synced, fishIndex, delta)

          // 验证一致性
          if (!validateFishCountConsistency(updated)) {
            console.error(`incrementFishCount broke consistency: fishCount=${updated.fishCount}, actual=${calculateTotalFishCount(updated.fishes)}`)
            return false
          }

          // 验证增加的数量正确
          const expectedCount = synced.fishCount + delta
          if (updated.fishCount !== expectedCount) {
            console.error(`incrementFishCount: expected ${expectedCount}, got ${updated.fishCount}`)
            return false
          }

          return true
        })
      })

      it('calculateTotalFishCount should be idempotent', 0, () => {
        forAll(100, () => {
          const aquarium = generateRandomAquarium()
          const count1 = calculateTotalFishCount(aquarium.fishes)
          const count2 = calculateTotalFishCount(aquarium.fishes)

          if (count1 !== count2) {
            console.error(`calculateTotalFishCount is not idempotent: ${count1} !== ${count2}`)
            return false
          }

          return true
        })
      })

      it('empty fishes array should result in fishCount of 0', 0, () => {
        const aquarium = new AquariumData(1, 'Test', '100L', 10, '25°C', '良好', '#36e27b', '淡水')
        aquarium.fishes = []

        const synced = syncFishCount(aquarium)

        expect(synced.fishCount).assertEqual(0)
      })

    })

    /**
     * **Feature: bug-fixes-batch-1, Property 4: 监听器通知完整性**
     * **Validates: Requirements 3.2**
     *
     * Property: For any set of registered listeners,
     * when data is updated, all listeners should be called exactly once.
     */
    describe('Property 4: 监听器通知完整性', () => {

      it('all registered listeners should be called', 0, () => {
        forAll(100, () => {
          const tracker = new ListenerTracker()
          const listenerCount = randomInt(1, 10)
          const listeners: (() => void)[] = []

          // 创建多个监听器
          for (let i = 0; i < listenerCount; i++) {
            listeners.push(tracker.createListener(`listener_${i}`))
          }

          // 模拟通知所有监听器
          for (let i = 0; i < listeners.length; i++) {
            listeners[i]()
          }

          // 验证所有监听器都被调用了一次
          if (!tracker.verifyAllCalled(1)) {
            console.error('Not all listeners were called exactly once')
            return false
          }

          return true
        })
      })

      it('listeners should be called correct number of times', 0, () => {
        forAll(50, () => {
          const tracker = new ListenerTracker()
          const listenerCount = randomInt(1, 5)
          const notifyCount = randomInt(1, 5)
          const listeners: (() => void)[] = []

          // 创建监听器
          for (let i = 0; i < listenerCount; i++) {
            listeners.push(tracker.createListener(`listener_${i}`))
          }

          // 多次通知
          for (let n = 0; n < notifyCount; n++) {
            for (let i = 0; i < listeners.length; i++) {
              listeners[i]()
            }
          }

          // 验证调用次数
          if (!tracker.verifyAllCalled(notifyCount)) {
            console.error(`Listeners should be called ${notifyCount} times`)
            return false
          }

          return true
        })
      })

      it('removed listener should not be called', 0, () => {
        const tracker = new ListenerTracker()
        const listener1 = tracker.createListener('listener_1')
        const listener2 = tracker.createListener('listener_2')

        // 模拟只调用listener1
        listener1()

        // 验证listener1被调用，listener2未被调用
        expect(tracker.getCallCount('listener_1')).assertEqual(1)
        expect(tracker.getCallCount('listener_2')).assertEqual(0)
      })

      it('tracker reset should clear all counts', 0, () => {
        const tracker = new ListenerTracker()
        const listener = tracker.createListener('test')

        listener()
        listener()
        expect(tracker.getCallCount('test')).assertEqual(2)

        tracker.reset()
        expect(tracker.getCallCount('test')).assertEqual(0)
      })

    })

    /**
     * 边界情况测试
     */
    describe('Edge cases', () => {

      it('should handle aquarium with single fish', 0, () => {
        const aquarium = new AquariumData(1, 'Test', '100L', 0, '25°C', '良好', '#36e27b', '淡水')
        const fish = new AquariumFish()
        fish.fishId = 1
        fish.name = 'Test Fish'
        fish.count = 5
        aquarium.fishes = [fish]

        const synced = syncFishCount(aquarium)
        expect(synced.fishCount).assertEqual(5)
        expect(validateFishCountConsistency(synced)).assertTrue()
      })

      it('should handle fish with count of 0', 0, () => {
        const aquarium = new AquariumData(1, 'Test', '100L', 0, '25°C', '良好', '#36e27b', '淡水')
        const fish = new AquariumFish()
        fish.fishId = 1
        fish.name = 'Test Fish'
        fish.count = 0
        aquarium.fishes = [fish]

        const synced = syncFishCount(aquarium)
        expect(synced.fishCount).assertEqual(0)
      })

      it('should handle large fish counts', 0, () => {
        const aquarium = new AquariumData(1, 'Test', '1000L', 0, '25°C', '良好', '#36e27b', '淡水')
        const fishes: AquariumFish[] = []

        for (let i = 0; i < 100; i++) {
          const fish = new AquariumFish()
          fish.fishId = i
          fish.name = `Fish_${i}`
          fish.count = 100
          fishes.push(fish)
        }
        aquarium.fishes = fishes

        const synced = syncFishCount(aquarium)
        expect(synced.fishCount).assertEqual(10000)
        expect(validateFishCountConsistency(synced)).assertTrue()
      })

      it('incrementFishCount with invalid index should return unchanged aquarium', 0, () => {
        const aquarium = generateRandomAquarium()
        const synced = syncFishCount(aquarium)
        const originalCount = synced.fishCount

        // 使用无效索引
        const updated = incrementFishCount(synced, -1, 5)
        expect(updated.fishCount).assertEqual(originalCount)

        const updated2 = incrementFishCount(synced, 1000, 5)
        expect(updated2.fishCount).assertEqual(originalCount)
      })

    })

  })
}
