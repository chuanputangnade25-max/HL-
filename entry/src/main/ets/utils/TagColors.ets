// 标签颜色工具 - 统一管理所有标签的颜色

// 标签颜色映射表
const TAG_COLOR_MAP: Record<string, string> = {
  // === 难度相关 ===
  '新手': '#36e27b',
  '入门': '#36e27b',
  '简单': '#36e27b',
  '好养': '#22c55e',
  '易养': '#22c55e',
  '进阶': '#eab308',
  '专家': '#ef4444',

  // === 习性相关 ===
  '群游': '#14b8a6',
  '群居': '#14b8a6',
  '独居': '#f97316',
  '温和': '#3b82f6',
  '和平': '#3b82f6',
  '活泼': '#06b6d4',
  '好斗': '#ef4444',
  '攻击性': '#ef4444',
  '半攻击性': '#f97316',
  '领地': '#f97316',

  // === 观赏相关 ===
  '观赏': '#a855f7',
  '漂亮': '#a855f7',
  '华丽': '#a855f7',

  // === 体型相关 ===
  '大型': '#f97316',
  '中型': '#eab308',
  '小型': '#14b8a6',

  // === 水质/环境相关 ===
  '淡水': '#3b82f6',
  '海水': '#06b6d4',
  '热带': '#f97316',
  '冷水': '#3b82f6',

  // === 功能相关 ===
  '底栖': '#6b7280',
  '清洁': '#22c55e',
  '除藻': '#22c55e',

  // === 任务/状态相关 ===
  '临时': '#36e27b',
  '已绑定': '#36e27b',
  '已完成': '#36e27b',
  '待处理': '#eab308',
  '已逾期': '#ef4444',
  '紧急': '#ef4444',

  // === 兼容性相关 ===
  '兼容': '#36e27b',
  '谨慎': '#eab308',
  '不兼容': '#ef4444',

  // === 严重程度相关 ===
  '轻微': '#36e27b',
  '中等': '#eab308',
  '严重': '#ef4444',
  '危险': '#ef4444'
}

/**
 * 获取标签的主题色
 * @param tag 标签文字
 * @returns 颜色值（默认返回主色调绿色）
 */
export function getTagColor(tag: string): string {
  return TAG_COLOR_MAP[tag] || '#36e27b'
}

/**
 * 获取标签的背景色（主题色 + 10%透明度，提高对比度）
 * @param tag 标签文字
 * @returns 背景颜色值
 */
export function getTagBgColor(tag: string): string {
  return getTagColor(tag) + '1A'
}

export function getTagChipBgColor(tag: string): string {
  return getColorWithAlpha(getTagColor(tag), '22')
}

export function getTagChipBorderColor(tag: string): string {
  return getColorWithAlpha(getTagColor(tag), '55')
}

/**
 * 根据颜色值获取背景色
 * @param color 颜色值
 * @returns 背景颜色值（默认10%透明度）
 */
export function getColorWithAlpha(color: string, alpha: string = '1A'): string {
  return color + alpha
}
