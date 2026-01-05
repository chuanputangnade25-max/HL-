/**
 * 养鱼小百科工具函数
 * 提供知识切换相关的纯函数，便于测试
 */

import { fishTips } from '../data/FishTipsData'

/**
 * 获取随机知识索引（排除当前索引，确保内容不重复）
 * @param currentIndex 当前显示的知识索引
 * @param totalTips 知识库总数（可选，默认使用 fishTips.length）
 * @returns 新的随机索引，保证与当前索引不同（除非只有一条记录）
 */
export function getRandomTipIndex(currentIndex: number, totalTips: number = fishTips.length): number {
  // 如果只有一条或没有知识，返回0
  if (totalTips <= 1) {
    return 0
  }
  // 生成一个不等于当前索引的随机索引
  let newIndex: number
  do {
    newIndex = Math.floor(Math.random() * totalTips)
  } while (newIndex === currentIndex)
  return newIndex
}

/**
 * 获取知识库大小
 * @returns 知识库中的知识条数
 */
export function getTipsCount(): number {
  return fishTips.length
}
