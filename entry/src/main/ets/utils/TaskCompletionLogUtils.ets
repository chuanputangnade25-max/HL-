/**
 * 任务完成日志工具函数
 * 用于支持属性测试验证任务完成时的活动日志创建
 *
 * **Feature: bug-fixes-batch-1, Property 5: 任务完成创建日志**
 * **Feature: bug-fixes-batch-1, Property 6: 活动日志字段完整性**
 * **Validates: Requirements 4.1, 4.2, 4.3**
 */

import { ActivityType, ActivityLog } from '../model/ActivityLogModel'

// 任务类型到活动日志类型的映射
export const TASK_TO_ACTIVITY_MAP: Record<string, ActivityType> = {
  'feeding': 'feeding',
  'water_change': 'water_change',
  'water_test': 'water_test',
  'filter_clean': 'maintenance',
  'clean_filter': 'maintenance',
  'filter_media': 'maintenance',
  'glass_clean': 'maintenance',
  'clean_glass': 'maintenance',
  'clean_sand': 'maintenance',
  'trim_plants': 'maintenance',
  'medication': 'medication',
  'health_check': 'note',
  'light': 'note',
  'air_pump': 'maintenance',
  'temperature': 'water_test',
  'bacteria': 'maintenance',
  'quarantine': 'note',
  'fertilizer': 'maintenance',
  'co2_check': 'maintenance'
}

/**
 * 获取任务类型对应的活动日志类型
 * @param taskTypeId 任务类型ID
 * @returns 对应的活动日志类型
 */
export function getActivityTypeForTask(taskTypeId: string): ActivityType {
  const activityType = TASK_TO_ACTIVITY_MAP[taskTypeId]
  return activityType !== undefined ? activityType : 'note'
}

/**
 * 根据任务标题推断活动类型
 * @param title 任务标题
 * @returns 推断的活动日志类型
 */
export function inferActivityTypeFromTitle(title: string): ActivityType {
  if (title.includes('喂食')) {
    return 'feeding'
  } else if (title.includes('换水')) {
    return 'water_change'
  } else if (title.includes('水质') || title.includes('测试') || title.includes('水温')) {
    return 'water_test'
  } else if (title.includes('用药') || title.includes('药物')) {
    return 'medication'
  } else if (title.includes('清洗') || title.includes('清洁') || title.includes('维护') ||
             title.includes('滤') || title.includes('修剪') || title.includes('施肥') ||
             title.includes('气泵') || title.includes('CO2') || title.includes('细菌')) {
    return 'maintenance'
  }
  return 'note'
}

/**
 * 任务完成数据结构
 */
export interface TaskCompletionData {
  taskTypeId: string
  title: string
  aquariumId: number
  aquariumName: string
  dueTime: string
}

/**
 * 临时任务完成数据结构
 */
export interface TempTaskCompletionData {
  title: string
  aquariumId: number
  aquariumName: string
  time: string
}

/**
 * 创建活动日志数据（不实际保存，用于测试验证）
 * @param data 任务完成数据
 * @returns 活动日志对象
 */
export function createActivityLogData(data: TaskCompletionData): ActivityLog {
  const activityType = getActivityTypeForTask(data.taskTypeId)
  const log = new ActivityLog()
  log.id = 0 // 测试时ID为0
  log.aquariumId = data.aquariumId
  log.type = activityType
  log.timestamp = Date.now()
  log.title = data.title
  log.description = `${data.dueTime} · ${data.aquariumName}`
  return log
}

/**
 * 创建临时任务活动日志数据（不实际保存，用于测试验证）
 * @param data 临时任务完成数据
 * @returns 活动日志对象
 */
export function createTempTaskActivityLogData(data: TempTaskCompletionData): ActivityLog {
  const activityType = inferActivityTypeFromTitle(data.title)
  const log = new ActivityLog()
  log.id = 0
  log.aquariumId = data.aquariumId
  log.type = activityType
  log.timestamp = Date.now()
  log.title = data.title
  log.description = `${data.time} · ${data.aquariumName}`
  return log
}

/**
 * 验证活动日志字段完整性
 * @param log 活动日志对象
 * @returns 是否所有必需字段都有效
 */
export function validateActivityLogFields(log: ActivityLog): boolean {
  // 检查title非空
  if (!log.title || log.title.trim().length === 0) {
    return false
  }

  // 检查timestamp有效（大于0）
  if (log.timestamp <= 0) {
    return false
  }

  // 检查aquariumId有效（大于0）
  if (log.aquariumId <= 0) {
    return false
  }

  // 检查type是有效的ActivityType
  const validTypes: ActivityType[] = [
    'water_change', 'feeding', 'water_test', 'add_fish',
    'remove_fish', 'maintenance', 'medication', 'ble_sync', 'note'
  ]
  if (validTypes.indexOf(log.type) === -1) {
    return false
  }

  return true
}

/**
 * 验证任务类型映射是否正确
 * @param taskTypeId 任务类型ID
 * @param expectedActivityType 期望的活动类型
 * @returns 映射是否正确
 */
export function validateTaskTypeMapping(taskTypeId: string, expectedActivityType: ActivityType): boolean {
  const actualType = getActivityTypeForTask(taskTypeId)
  return actualType === expectedActivityType
}

/**
 * 获取所有已知的任务类型ID列表
 */
export function getAllKnownTaskTypeIds(): string[] {
  return Object.keys(TASK_TO_ACTIVITY_MAP)
}

/**
 * 获取所有有效的活动类型列表
 */
export function getAllValidActivityTypes(): ActivityType[] {
  return ['water_change', 'feeding', 'water_test', 'add_fish',
          'remove_fish', 'maintenance', 'medication', 'ble_sync', 'note']
}
