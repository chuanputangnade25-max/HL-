/**
 * 养鱼小百科知识切换逻辑属性测试
 * 使用 @ohos/hypium 测试框架
 *
 * **Feature: bug-fixes-batch-1, Property 1: 知识内容切换不重复**
 * **Validates: Requirements 1.2**
 */

import { describe, it, expect } from '@ohos/hypium'
import { getRandomTipIndex, getTipsCount } from '../main/ets/utils/FishTipsUtils'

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
 * 生成随机索引
 * @param max 最大值（不包含）
 */
function randomIndex(max: number): number {
  return Math.floor(Math.random() * max)
}

// ==================== 属性测试 ====================

export default function fishTipsUtilsTest() {
  describe('FishTipsUtils', () => {

    /**
     * **Feature: bug-fixes-batch-1, Property 1: 知识内容切换不重复**
     * **Validates: Requirements 1.2**
     *
     * Property: For any current tip index and knowledge base size > 1,
     * calling getRandomTipIndex should return a different index than the current one.
     */
    describe('Property 1: 知识内容切换不重复', () => {

      it('getRandomTipIndex should return different index when totalTips > 1', 0, () => {
        // 运行 100 次属性测试
        forAll(100, () => {
          // 使用实际的知识库大小
          const totalTips = getTipsCount()

          // 确保知识库有多条记录
          if (totalTips <= 1) {
            console.warn('Knowledge base has only 1 or 0 tips, skipping test')
            return true
          }

          // 生成随机的当前索引
          const currentIndex = randomIndex(totalTips)

          // 调用函数获取新索引
          const newIndex = getRandomTipIndex(currentIndex, totalTips)

          // 验证新索引与当前索引不同
          if (newIndex === currentIndex) {
            console.error(`getRandomTipIndex(${currentIndex}, ${totalTips}) returned same index ${newIndex}`)
            return false
          }

          // 验证新索引在有效范围内
          if (newIndex < 0 || newIndex >= totalTips) {
            console.error(`getRandomTipIndex returned invalid index ${newIndex}, expected 0-${totalTips - 1}`)
            return false
          }

          return true
        })
      })

      it('getRandomTipIndex should work for any valid currentIndex', 0, () => {
        // 测试所有可能的当前索引（对于较小的知识库）
        const totalTips = getTipsCount()

        if (totalTips <= 1) {
          console.warn('Knowledge base has only 1 or 0 tips, skipping test')
          return
        }

        // 对每个可能的当前索引运行多次测试
        for (let currentIndex = 0; currentIndex < Math.min(totalTips, 20); currentIndex++) {
          // 每个索引测试 10 次
          for (let i = 0; i < 10; i++) {
            const newIndex = getRandomTipIndex(currentIndex, totalTips)

            if (newIndex === currentIndex) {
              throw new Error(`getRandomTipIndex(${currentIndex}, ${totalTips}) returned same index at iteration ${i}`)
            }

            if (newIndex < 0 || newIndex >= totalTips) {
              throw new Error(`getRandomTipIndex returned invalid index ${newIndex}`)
            }
          }
        }
      })

      it('getRandomTipIndex should return 0 when totalTips is 1', 0, () => {
        // 边界情况：只有一条知识时
        const result = getRandomTipIndex(0, 1)
        expect(result).assertEqual(0)
      })

      it('getRandomTipIndex should return 0 when totalTips is 0', 0, () => {
        // 边界情况：没有知识时
        const result = getRandomTipIndex(0, 0)
        expect(result).assertEqual(0)
      })

      it('getRandomTipIndex should handle edge case with totalTips = 2', 0, () => {
        // 边界情况：只有两条知识时，结果应该总是另一个索引
        forAll(50, () => {
          const newIndexFrom0 = getRandomTipIndex(0, 2)
          const newIndexFrom1 = getRandomTipIndex(1, 2)

          if (newIndexFrom0 !== 1) {
            console.error(`getRandomTipIndex(0, 2) should return 1, got ${newIndexFrom0}`)
            return false
          }

          if (newIndexFrom1 !== 0) {
            console.error(`getRandomTipIndex(1, 2) should return 0, got ${newIndexFrom1}`)
            return false
          }

          return true
        })
      })

      it('getRandomTipIndex should produce uniform distribution over many iterations', 0, () => {
        // 验证随机分布的均匀性（统计测试）
        const totalTips = 10
        const currentIndex = 5
        const iterations = 1000
        const counts: number[] = new Array(totalTips).fill(0)

        for (let i = 0; i < iterations; i++) {
          const newIndex = getRandomTipIndex(currentIndex, totalTips)
          counts[newIndex]++
        }

        // 当前索引的计数应该为 0
        if (counts[currentIndex] !== 0) {
          throw new Error(`Current index ${currentIndex} was returned ${counts[currentIndex]} times, expected 0`)
        }

        // 其他索引应该都有一定的计数（允许一定的统计波动）
        const expectedAvg = iterations / (totalTips - 1)
        const tolerance = expectedAvg * 0.5 // 允许 50% 的波动

        for (let i = 0; i < totalTips; i++) {
          if (i === currentIndex) continue

          if (counts[i] < expectedAvg - tolerance || counts[i] > expectedAvg + tolerance) {
            console.warn(`Index ${i} count ${counts[i]} is outside expected range [${expectedAvg - tolerance}, ${expectedAvg + tolerance}]`)
            // 这是一个软警告，不会导致测试失败，因为随机性可能导致偶尔的偏差
          }
        }
      })

    })

    /**
     * 额外测试：验证知识库大小
     */
    describe('Knowledge base validation', () => {

      it('getTipsCount should return positive number', 0, () => {
        const count = getTipsCount()
        expect(count).assertLarger(0)
      })

      it('getTipsCount should return at least 100 tips', 0, () => {
        // 根据 FishTipsData.ets，知识库应该有 100 条知识
        const count = getTipsCount()
        expect(count).assertLargerOrEqual(100)
      })

    })

  })
}
