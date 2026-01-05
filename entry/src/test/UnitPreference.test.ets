/**
 * 单位偏好设置属性测试
 * 使用 @ohos/hypium 测试框架
 *
 * **Feature: bug-fixes-batch-1, Property 2: 单位设置持久化round-trip**
 * **Validates: Requirements 2.1, 2.4**
 */

import { describe, it, expect } from '@ohos/hypium'
import {
  isValidUnitSystem,
  getUnitConfig,
  getDefaultUnitSystem,
  getValidUnitSystems,
  UnitSystem,
  UNIT_CONFIGS
} from '../main/ets/utils/UnitPreferenceUtils'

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
 * 随机选择数组中的一个元素
 */
function randomChoice<T>(arr: T[]): T {
  return arr[Math.floor(Math.random() * arr.length)]
}

/**
 * 生成随机字符串
 */
function randomString(length: number): string {
  const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'
  let result = ''
  for (let i = 0; i < length; i++) {
    result += chars.charAt(Math.floor(Math.random() * chars.length))
  }
  return result
}

// ==================== 属性测试 ====================

export default function unitPreferenceTest() {
  describe('UnitPreferenceUtils', () => {

    /**
     * **Feature: bug-fixes-batch-1, Property 2: 单位设置持久化round-trip**
     * **Validates: Requirements 2.1, 2.4**
     *
     * Property: For any valid unit system value ('metric' or 'imperial'),
     * the value should be recognized as valid and return the correct configuration.
     *
     * Note: Since preferences API requires context which is not available in unit tests,
     * we test the validation and configuration logic that ensures round-trip consistency.
     */
    describe('Property 2: 单位设置持久化round-trip', () => {

      it('isValidUnitSystem should return true for all valid unit systems', 0, () => {
        // 运行 100 次属性测试
        forAll(100, () => {
          const validSystems = getValidUnitSystems()

          // 随机选择一个有效的单位系统
          const unitSystem = randomChoice(validSystems)

          // 验证它被识别为有效
          if (!isValidUnitSystem(unitSystem)) {
            console.error(`isValidUnitSystem('${unitSystem}') returned false for valid system`)
            return false
          }

          return true
        })
      })

      it('isValidUnitSystem should return false for invalid values', 0, () => {
        // 测试各种无效值
        const invalidValues = [
          '',
          'Metric',
          'METRIC',
          'Imperial',
          'IMPERIAL',
          'meters',
          'celsius',
          'fahrenheit',
          'unknown',
          '123',
          'metric ',
          ' imperial',
        ]

        for (const value of invalidValues) {
          if (isValidUnitSystem(value)) {
            throw new Error(`isValidUnitSystem('${value}') should return false for invalid value`)
          }
        }
      })

      it('isValidUnitSystem should return false for random strings', 0, () => {
        // 运行 100 次属性测试，使用随机字符串
        forAll(100, () => {
          const randomValue = randomString(Math.floor(Math.random() * 20) + 1)

          // 排除恰好生成有效值的情况
          if (randomValue === 'metric' || randomValue === 'imperial') {
            return true
          }

          if (isValidUnitSystem(randomValue)) {
            console.error(`isValidUnitSystem('${randomValue}') returned true for random string`)
            return false
          }

          return true
        })
      })

      it('getUnitConfig should return correct config for any valid unit system', 0, () => {
        // 运行 100 次属性测试
        forAll(100, () => {
          const validSystems = getValidUnitSystems()
          const unitSystem = randomChoice(validSystems)

          const config = getUnitConfig(unitSystem)

          // 验证配置的 system 字段与输入一致（round-trip）
          if (config.system !== unitSystem) {
            console.error(`getUnitConfig('${unitSystem}').system = '${config.system}', expected '${unitSystem}'`)
            return false
          }

          // 验证配置包含必要字段
          if (!config.volumeUnit || !config.temperatureUnit || !config.displayName) {
            console.error(`getUnitConfig('${unitSystem}') returned incomplete config`)
            return false
          }

          return true
        })
      })

      it('metric config should have correct units', 0, () => {
        const config = getUnitConfig('metric')
        expect(config.system).assertEqual('metric')
        expect(config.volumeUnit).assertEqual('L')
        expect(config.temperatureUnit).assertEqual('°C')
      })

      it('imperial config should have correct units', 0, () => {
        const config = getUnitConfig('imperial')
        expect(config.system).assertEqual('imperial')
        expect(config.volumeUnit).assertEqual('gal')
        expect(config.temperatureUnit).assertEqual('°F')
      })

      it('getDefaultUnitSystem should return a valid unit system', 0, () => {
        const defaultSystem = getDefaultUnitSystem()
        expect(isValidUnitSystem(defaultSystem)).assertTrue()
      })

      it('getValidUnitSystems should return non-empty array', 0, () => {
        const systems = getValidUnitSystems()
        expect(systems.length).assertLarger(0)
      })

      it('all valid unit systems should have corresponding configs', 0, () => {
        const validSystems = getValidUnitSystems()

        for (const system of validSystems) {
          const config = UNIT_CONFIGS[system]
          if (!config) {
            throw new Error(`No config found for valid unit system '${system}'`)
          }
          expect(config.system).assertEqual(system)
        }
      })

      it('UNIT_CONFIGS should only contain valid unit systems', 0, () => {
        const configKeys = Object.keys(UNIT_CONFIGS)
        const validSystems = getValidUnitSystems()

        for (const key of configKeys) {
          if (!validSystems.includes(key as UnitSystem)) {
            throw new Error(`UNIT_CONFIGS contains invalid key '${key}'`)
          }
        }
      })

    })

    /**
     * 额外测试：验证单位配置的一致性
     */
    describe('Unit configuration consistency', () => {

      it('each config system field should match its key', 0, () => {
        const validSystems = getValidUnitSystems()

        for (const system of validSystems) {
          const config = getUnitConfig(system)
          expect(config.system).assertEqual(system)
        }
      })

      it('displayName should contain unit abbreviations', 0, () => {
        const validSystems = getValidUnitSystems()

        for (const system of validSystems) {
          const config = getUnitConfig(system)

          // displayName 应该包含单位缩写
          if (!config.displayName.includes(config.volumeUnit)) {
            throw new Error(`displayName '${config.displayName}' should contain volumeUnit '${config.volumeUnit}'`)
          }
        }
      })

    })

  })
}
