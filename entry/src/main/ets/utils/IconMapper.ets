// 图标映射工具 - 将 emoji 字符映射到 SVG 图标资源

// 图标映射表
const ICON_MAP: Map<string, string> = new Map([
  // 提醒类型图标
  ['🍽️', 'ic_feeding'],
  ['💡', 'ic_light'],
  ['🫧', 'ic_oxygen'],
  ['🌡️', 'ic_temperature'],
  ['💧', 'ic_water_test'],
  ['🧽', 'ic_cleaning'],
  ['🔄', 'ic_filter'],
  ['🧫', 'ic_bacteria'],
  ['🪨', 'ic_sand'],
  ['🌿', 'ic_plant'],
  ['🧹', 'ic_cleaning'],
  ['🧪', 'ic_water_test'],
  ['🩺', 'ic_medicine'],
  ['💊', 'ic_medicine'],
  ['🦠', 'ic_virus'],
  ['🔬', 'ic_microscope'],
  // 操作图标
  ['➕', 'ic_add'],
  ['✅', 'check_circle_fill'],
  ['✓', 'check'],
  ['⚠️', 'warning'],
  ['🚫', 'close_circle'],
  ['❓', 'document'],
  ['🔍', 'ic_search'],
  ['⏱️', 'ic_timer'],
  ['🛡️', 'ic_shield'],
  ['🔔', 'bell'],
])

/**
 * 获取图标资源名称
 * @param emoji emoji 字符
 * @returns 图标资源名称，如果没有映射则返回 null
 */
export function getIconName(emoji: string): string | null {
  return ICON_MAP.get(emoji) ?? null
}

/**
 * 检查是否有对应的 SVG 图标
 * @param emoji emoji 字符
 * @returns 是否有对应的图标
 */
export function hasIcon(emoji: string): boolean {
  return ICON_MAP.has(emoji)
}

/**
 * 获取所有支持的 emoji 列表
 * @returns emoji 数组
 */
export function getSupportedEmojis(): string[] {
  const result: string[] = []
  ICON_MAP.forEach((_, key) => {
    result.push(key)
  })
  return result
}
