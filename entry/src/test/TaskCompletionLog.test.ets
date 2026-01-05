/**
 * 任务完成活动日志属性测试
 * 使用 @ohos/hypium 测试框架
 *
 * **Feature: bug-fixes-batch-1, Property 5: 任务完成创建日志**
 * **Feature: bug-fixes-batch-1, Property 6: 活动日志字段完整性**
 * **Validates: Requirements 4.1, 4.2, 4.3**
 */

import { describe, it, expect } from '@ohos/hypium'
import { ActivityLog } from '../main/ets/model/ActivityLogModel'
import {
  getActivityTypeForTask,
  inferActivityTypeFromTitle,
  createActivityLogData,
  createTempTaskActivityLogData,
  validateActivityLogFields,
  validateTaskTypeMapping,
  getAllKnownTaskTypeIds,
  getAllValidActivityTypes,
  TaskCompletionData,
  TempTaskCompletionData,
  TASK_TO_ACTIVITY_MAP
} from '../main/ets/utils/TaskCompletionLogUtils'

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
 * 生成随机字符串
 * @param length 字符串长度
 */
function randomString(length: number): string {
  const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'
  let result = ''
  for (let i = 0; i < length; i++) {
    result += chars.charAt(randomInt(0, chars.length - 1))
  }
  return result
}

/**
 * 从数组中随机选择一个元素
 */
function randomChoice<T>(arr: T[]): T {
  return arr[randomInt(0, arr.length - 1)]
}

/**
 * 生成随机时间字符串 (HH:MM格式)
 */
function randomTimeString(): string {
  const hour = randomInt(0, 23).toString().padStart(2, '0')
  const minute = randomInt(0, 59).toString().padStart(2, '0')
  return `${hour}:${minute}`
}

/**
 * 生成随机任务完成数据
 */
function generateRandomTaskCompletionData(): TaskCompletionData {
  const taskTypeIds = getAllKnownTaskTypeIds()
  return {
    taskTypeId: randomChoice(taskTypeIds),
    title: `任务_${randomString(5)}`,
    aquariumId: randomInt(1, 1000),
    aquariumName: `鱼缸_${randomString(3)}`,
    dueTime: randomTimeString()
  }
}

/**
 * 生成随机临时任务完成数据
 */
function generateRandomTempTaskCompletionData(): TempTaskCompletionData {
  // 随机选择一个任务标题关键词
  const titleKeywords = ['喂食', '换水', '水质测试', '用药', '清洗滤材', '修剪水草', '其他任务']
  const keyword = randomChoice(titleKeywords)
  return {
    title: `${keyword}_${randomString(3)}`,
    aquariumId: randomInt(1, 1000),
    aquariumName: `鱼缸_${randomString(3)}`,
    time: randomTimeString()
  }
}

// ==================== 属性测试 ====================

export default function taskCompletionLogTest() {
  describe('TaskCompletionLog', () => {

    /**
     * **Feature: bug-fixes-batch-1, Property 5: 任务完成创建日志**
     * **Validates: Requirements 4.1, 4.2, 4.3**
     *
     * Property: For any completed task (regular or temp),
     * an activity log should be created with the correct type and aquariumId.
     */
    describe('Property 5: 任务完成创建日志', () => {

      it('regular task completion should create log with correct type', 0, () => {
        // 运行 100 次属性测试
        forAll(100, () => {
          // 生成随机任务完成数据
          const taskData = generateRandomTaskCompletionData()

          // 创建活动日志
          const log = createActivityLogData(taskData)

          // 验证日志的活动类型与任务类型映射一致
          const expectedType = getActivityTypeForTask(taskData.taskTypeId)
          if (log.type !== expectedType) {
            console.error(`Task type mapping failed: taskTypeId=${taskData.taskTypeId}, expected=${expectedType}, got=${log.type}`)
            return false
          }

          // 验证鱼缸ID正确
          if (log.aquariumId !== taskData.aquariumId) {
            console.error(`AquariumId mismatch: expected=${taskData.aquariumId}, got=${log.aquariumId}`)
            return false
          }

          return true
        })
      })

      it('temp task completion should create log with correct type', 0, () => {
        forAll(100, () => {
          // 生成随机临时任务完成数据
          const tempTaskData = generateRandomTempTaskCompletionData()

          // 创建活动日志
          const log = createTempTaskActivityLogData(tempTaskData)

          // 验证日志的活动类型与标题推断一致
          const expectedType = inferActivityTypeFromTitle(tempTaskData.title)
          if (log.type !== expectedType) {
            console.error(`Temp task type inference failed: title=${tempTaskData.title}, expected=${expectedType}, got=${log.type}`)
            return false
          }

          // 验证鱼缸ID正确
          if (log.aquariumId !== tempTaskData.aquariumId) {
            console.error(`AquariumId mismatch: expected=${tempTaskData.aquariumId}, got=${log.aquariumId}`)
            return false
          }

          return true
        })
      })

      it('all known task types should map to valid activity types', 0, () => {
        const taskTypeIds = getAllKnownTaskTypeIds()
        const validActivityTypes = getAllValidActivityTypes()

        for (let i = 0; i < taskTypeIds.length; i++) {
          const taskTypeId = taskTypeIds[i]
          const activityType = getActivityTypeForTask(taskTypeId)

          if (validActivityTypes.indexOf(activityType) === -1) {
            console.error(`Invalid activity type for task ${taskTypeId}: ${activityType}`)
            throw new Error(`Invalid activity type mapping for ${taskTypeId}`)
          }
        }
      })

      it('unknown task type should default to note', 0, () => {
        forAll(50, () => {
          // 生成一个不在映射表中的随机任务类型
          const unknownTypeId = `unknown_${randomString(10)}`

          const activityType = getActivityTypeForTask(unknownTypeId)

          if (activityType !== 'note') {
            console.error(`Unknown task type should map to 'note', got: ${activityType}`)
            return false
          }

          return true
        })
      })

      it('task completion log should contain task title', 0, () => {
        forAll(100, () => {
          const taskData = generateRandomTaskCompletionData()
          const log = createActivityLogData(taskData)

          if (log.title !== taskData.title) {
            console.error(`Log title mismatch: expected=${taskData.title}, got=${log.title}`)
            return false
          }

          return true
        })
      })

    })

    /**
     * **Feature: bug-fixes-batch-1, Property 6: 活动日志字段完整性**
     * **Validates: Requirements 4.3**
     *
     * Property: For any created activity log,
     * it should contain non-empty title, valid timestamp, and valid aquariumId.
     */
    describe('Property 6: 活动日志字段完整性', () => {

      it('regular task log should have all required fields', 0, () => {
        forAll(100, () => {
          const taskData = generateRandomTaskCompletionData()
          const log = createActivityLogData(taskData)

          if (!validateActivityLogFields(log)) {
            console.error(`Activity log validation failed for task: ${JSON.stringify(taskData)}`)
            return false
          }

          return true
        })
      })

      it('temp task log should have all required fields', 0, () => {
        forAll(100, () => {
          const tempTaskData = generateRandomTempTaskCompletionData()
          const log = createTempTaskActivityLogData(tempTaskData)

          if (!validateActivityLogFields(log)) {
            console.error(`Activity log validation failed for temp task: ${JSON.stringify(tempTaskData)}`)
            return false
          }

          return true
        })
      })

      it('log timestamp should be positive', 0, () => {
        forAll(100, () => {
          const taskData = generateRandomTaskCompletionData()
          const log = createActivityLogData(taskData)

          if (log.timestamp <= 0) {
            console.error(`Invalid timestamp: ${log.timestamp}`)
            return false
          }

          return true
        })
      })

      it('log aquariumId should be positive', 0, () => {
        forAll(100, () => {
          const taskData = generateRandomTaskCompletionData()
          const log = createActivityLogData(taskData)

          if (log.aquariumId <= 0) {
            console.error(`Invalid aquariumId: ${log.aquariumId}`)
            return false
          }

          return true
        })
      })

      it('log title should not be empty', 0, () => {
        forAll(100, () => {
          const taskData = generateRandomTaskCompletionData()
          const log = createActivityLogData(taskData)

          if (!log.title || log.title.trim().length === 0) {
            console.error(`Empty title in log`)
            return false
          }

          return true
        })
      })

      it('log type should be valid ActivityType', 0, () => {
        const validTypes = getAllValidActivityTypes()

        forAll(100, () => {
          const taskData = generateRandomTaskCompletionData()
          const log = createActivityLogData(taskData)

          if (validTypes.indexOf(log.type) === -1) {
            console.error(`Invalid activity type: ${log.type}`)
            return false
          }

          return true
        })
      })

    })

    /**
     * 任务类型映射测试
     */
    describe('Task Type Mapping', () => {

      it('feeding task should map to feeding activity', 0, () => {
        expect(validateTaskTypeMapping('feeding', 'feeding')).assertTrue()
      })

      it('water_change task should map to water_change activity', 0, () => {
        expect(validateTaskTypeMapping('water_change', 'water_change')).assertTrue()
      })

      it('water_test task should map to water_test activity', 0, () => {
        expect(validateTaskTypeMapping('water_test', 'water_test')).assertTrue()
      })

      it('medication task should map to medication activity', 0, () => {
        expect(validateTaskTypeMapping('medication', 'medication')).assertTrue()
      })

      it('filter_clean task should map to maintenance activity', 0, () => {
        expect(validateTaskTypeMapping('filter_clean', 'maintenance')).assertTrue()
      })

      it('clean_glass task should map to maintenance activity', 0, () => {
        expect(validateTaskTypeMapping('clean_glass', 'maintenance')).assertTrue()
      })

    })

    /**
     * 标题推断测试
     */
    describe('Title Inference', () => {

      it('title with 喂食 should infer feeding type', 0, () => {
        expect(inferActivityTypeFromTitle('喂食提醒')).assertEqual('feeding')
        expect(inferActivityTypeFromTitle('定时喂食')).assertEqual('feeding')
      })

      it('title with 换水 should infer water_change type', 0, () => {
        expect(inferActivityTypeFromTitle('换水提醒')).assertEqual('water_change')
        expect(inferActivityTypeFromTitle('定期换水')).assertEqual('water_change')
      })

      it('title with 水质 should infer water_test type', 0, () => {
        expect(inferActivityTypeFromTitle('水质测试')).assertEqual('water_test')
        expect(inferActivityTypeFromTitle('水质检测')).assertEqual('water_test')
      })

      it('title with 用药 should infer medication type', 0, () => {
        expect(inferActivityTypeFromTitle('用药提醒')).assertEqual('medication')
        expect(inferActivityTypeFromTitle('药物疗程')).assertEqual('medication')
      })

      it('title with 清洗 should infer maintenance type', 0, () => {
        expect(inferActivityTypeFromTitle('清洗滤材')).assertEqual('maintenance')
        expect(inferActivityTypeFromTitle('清洗缸壁')).assertEqual('maintenance')
      })

      it('unknown title should infer note type', 0, () => {
        expect(inferActivityTypeFromTitle('其他任务')).assertEqual('note')
        expect(inferActivityTypeFromTitle('随机任务')).assertEqual('note')
      })

    })

    /**
     * 边界情况测试
     */
    describe('Edge cases', () => {

      it('should handle minimum valid aquariumId', 0, () => {
        const taskData: TaskCompletionData = {
          taskTypeId: 'feeding',
          title: '喂食',
          aquariumId: 1,
          aquariumName: '测试鱼缸',
          dueTime: '08:00'
        }
        const log = createActivityLogData(taskData)
        expect(validateActivityLogFields(log)).assertTrue()
      })

      it('should handle long task title', 0, () => {
        const longTitle = '喂食' + randomString(100)
        const taskData: TaskCompletionData = {
          taskTypeId: 'feeding',
          title: longTitle,
          aquariumId: 1,
          aquariumName: '测试鱼缸',
          dueTime: '08:00'
        }
        const log = createActivityLogData(taskData)
        expect(log.title).assertEqual(longTitle)
        expect(validateActivityLogFields(log)).assertTrue()
      })

      it('should handle special characters in title', 0, () => {
        const specialTitle = '喂食 - 特殊字符 @#$%'
        const taskData: TaskCompletionData = {
          taskTypeId: 'feeding',
          title: specialTitle,
          aquariumId: 1,
          aquariumName: '测试鱼缸',
          dueTime: '08:00'
        }
        const log = createActivityLogData(taskData)
        expect(log.title).assertEqual(specialTitle)
      })

      it('should handle midnight time', 0, () => {
        const taskData: TaskCompletionData = {
          taskTypeId: 'feeding',
          title: '喂食',
          aquariumId: 1,
          aquariumName: '测试鱼缸',
          dueTime: '00:00'
        }
        const log = createActivityLogData(taskData)
        expect(log.description).assertContain('00:00')
      })

      it('should handle late night time', 0, () => {
        const taskData: TaskCompletionData = {
          taskTypeId: 'feeding',
          title: '喂食',
          aquariumId: 1,
          aquariumName: '测试鱼缸',
          dueTime: '23:59'
        }
        const log = createActivityLogData(taskData)
        expect(log.description).assertContain('23:59')
      })

    })

  })
}
