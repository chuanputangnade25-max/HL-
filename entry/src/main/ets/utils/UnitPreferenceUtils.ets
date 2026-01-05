/**
 * 单位偏好设置工具模块
 * 提供单位系统的保存和加载功能
 */

import { preferences } from '@kit.ArkData'
import { common } from '@kit.AbilityKit'

// 单位系统类型
export type UnitSystem = 'metric' | 'imperial'

// 单位配置接口
export interface UnitConfig {
  system: UnitSystem
  volumeUnit: string
  temperatureUnit: string
  displayName: string
}

// 单位配置常量
export const UNIT_CONFIGS: Record<UnitSystem, UnitConfig> = {
  'metric': {
    system: 'metric',
    volumeUnit: 'L',
    temperatureUnit: '°C',
    displayName: '公制 (L, °C)'
  },
  'imperial': {
    system: 'imperial',
    volumeUnit: 'gal',
    temperatureUnit: '°F',
    displayName: '英制 (gal, °F)'
  }
}

// 存储键名
const PREFERENCES_NAME = 'app_settings'
const UNIT_SYSTEM_KEY = 'unit_system'
const DEFAULT_UNIT_SYSTEM: UnitSystem = 'metric'

// 有效的单位系统值
const VALID_UNIT_SYSTEMS: UnitSystem[] = ['metric', 'imperial']

/**
 * 验证单位系统值是否有效
 * @param value 待验证的值
 * @returns 是否为有效的单位系统值
 */
export function isValidUnitSystem(value: string): boolean {
  return VALID_UNIT_SYSTEMS.includes(value as UnitSystem)
}

/**
 * 保存单位偏好设置
 * @param context 应用上下文
 * @param unitSystem 单位系统
 * @returns 保存是否成功
 */
export async function saveUnitPreference(context: common.UIAbilityContext, unitSystem: UnitSystem): Promise<boolean> {
  if (!isValidUnitSystem(unitSystem)) {
    console.error('[UnitPreferenceUtils] Invalid unit system:', unitSystem)
    return false
  }

  try {
    const dataPreferences = await preferences.getPreferences(context, PREFERENCES_NAME)
    await dataPreferences.put(UNIT_SYSTEM_KEY, unitSystem)
    await dataPreferences.flush()
    return true
  } catch (err) {
    console.error('[UnitPreferenceUtils] Failed to save unit preference:', err)
    return false
  }
}

/**
 * 加载单位偏好设置
 * @param context 应用上下文
 * @returns 单位系统值
 */
export async function loadUnitPreference(context: common.UIAbilityContext): Promise<UnitSystem> {
  try {
    const dataPreferences = await preferences.getPreferences(context, PREFERENCES_NAME)
    const value = await dataPreferences.get(UNIT_SYSTEM_KEY, DEFAULT_UNIT_SYSTEM) as string

    if (isValidUnitSystem(value)) {
      return value as UnitSystem
    }

    console.warn('[UnitPreferenceUtils] Invalid stored value, returning default:', value)
    return DEFAULT_UNIT_SYSTEM
  } catch (err) {
    console.error('[UnitPreferenceUtils] Failed to load unit preference:', err)
    return DEFAULT_UNIT_SYSTEM
  }
}

/**
 * 获取单位配置
 * @param unitSystem 单位系统
 * @returns 单位配置
 */
export function getUnitConfig(unitSystem: UnitSystem): UnitConfig {
  return UNIT_CONFIGS[unitSystem]
}

/**
 * 获取默认单位系统
 * @returns 默认单位系统
 */
export function getDefaultUnitSystem(): UnitSystem {
  return DEFAULT_UNIT_SYSTEM
}

/**
 * 获取所有有效的单位系统值
 * @returns 有效的单位系统值数组
 */
export function getValidUnitSystems(): UnitSystem[] {
  return [...VALID_UNIT_SYSTEMS]
}
