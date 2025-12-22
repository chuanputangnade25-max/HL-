// 混养兼容性检测服务
import { FishSpecies, fishStore } from '../model/FishModel'

// 选中的鱼种
export class SelectedFish {
  id: number = 0
  name: string = ''
  scientificName: string = ''
  count: number = 1
  icon: string = ''
  iconBgColor: string = ''
  imageUrl: string = ''

  constructor(id: number = 0, name: string = '', scientificName: string = '', count: number = 1, icon: string = '', iconBgColor: string = '', imageUrl: string = '') {
    this.id = id
    this.name = name
    this.scientificName = scientificName
    this.count = count
    this.icon = icon
    this.iconBgColor = iconBgColor
    this.imageUrl = imageUrl
  }

  static fromFishSpecies(fish: FishSpecies, count: number = 1): SelectedFish {
    const selected = new SelectedFish()
    selected.id = fish.id
    selected.name = fish.name
    selected.scientificName = fish.scientificName
    selected.count = count
    selected.icon = fish.icon
    selected.iconBgColor = fish.iconBgColor
    selected.imageUrl = fish.imageUrl
    return selected
  }
}

// 兼容性等级
export type CompatibilityLevel = 'compatible' | 'caution' | 'incompatible' | 'unknown'

// 鱼种对兼容性结果
export class FishPairCompatibility {
  fish1Name: string = ''
  fish2Name: string = ''
  level: CompatibilityLevel = 'unknown'
  reason: string = ''

  constructor(fish1Name: string, fish2Name: string, level: CompatibilityLevel, reason: string) {
    this.fish1Name = fish1Name
    this.fish2Name = fish2Name
    this.level = level
    this.reason = reason
  }
}

// 水质参数范围
export class ParameterRange {
  min: number = 0
  max: number = 0
  isValid: boolean = true
  conflictFishes: string[] = []

  constructor(min: number = 0, max: number = 0, isValid: boolean = true) {
    this.min = min
    this.max = max
    this.isValid = isValid
  }
}

// 密度评估结果
export class DensityResult {
  totalFishLength: number = 0
  recommendedVolume: number = 0
  densityPercent: number = 0
  level: string = 'good'  // excellent, good, warning, danger
  levelText: string = ''
  levelColor: string = ''

  constructor() {}
}

// 建议类型
export type SuggestionType = 'warning' | 'info' | 'success' | 'danger'

// 优化建议
export class OptimizationSuggestion {
  type: SuggestionType = 'info'
  icon: string = ''
  title: string = ''
  description: string = ''
  action: string = ''
  actionData: string = ''  // JSON格式的操作数据

  constructor(type: SuggestionType, icon: string, title: string, description: string, action: string = '', actionData: string = '') {
    this.type = type
    this.icon = icon
    this.title = title
    this.description = description
    this.action = action
    this.actionData = actionData
  }
}

// 总体检测结果
export class CompatibilityResult {
  overallLevel: string = 'good'  // excellent, good, warning, danger
  overallScore: number = 0
  overallText: string = ''
  overallIcon: string = ''
  overallColor: string = ''
  // 兼容性详情
  pairResults: FishPairCompatibility[] = []
  compatibleCount: number = 0
  cautionCount: number = 0
  incompatibleCount: number = 0
  // 水质参数
  temperatureRange: ParameterRange = new ParameterRange()
  phRange: ParameterRange = new ParameterRange()
  // 密度评估
  density: DensityResult = new DensityResult()
  // 攻击性评估
  aggressionLevel: string = 'low'
  aggressionPercent: number = 0
  aggressionText: string = ''
  // 优化建议
  suggestions: OptimizationSuggestion[] = []

  constructor() {}
}

// 混养兼容性检测服务
class CompatibilityServiceClass {
  private static instance: CompatibilityServiceClass

  private constructor() {}

  public static getInstance(): CompatibilityServiceClass {
    if (!CompatibilityServiceClass.instance) {
      CompatibilityServiceClass.instance = new CompatibilityServiceClass()
    }
    return CompatibilityServiceClass.instance
  }

  // 执行完整的兼容性检测
  public checkCompatibility(selectedFishes: SelectedFish[], tankVolume: number = 60): CompatibilityResult {
    const result = new CompatibilityResult()

    if (selectedFishes.length === 0) {
      result.overallLevel = 'good'
      result.overallScore = 100
      result.overallText = '请添加鱼种'
      result.overallIcon = '📋'
      result.overallColor = '#6b7280'
      return result
    }

    // 获取鱼种详细信息
    const fishSpeciesList: FishSpecies[] = []
    for (let i = 0; i < selectedFishes.length; i++) {
      const species = fishStore.getFishById(selectedFishes[i].id)
      if (species) {
        fishSpeciesList.push(species)
      }
    }

    // 1. 计算鱼种对兼容性
    this.calculatePairCompatibility(selectedFishes, fishSpeciesList, result)

    // 2. 计算水质参数交集
    this.calculateParameterRanges(fishSpeciesList, result)

    // 3. 计算密度
    this.calculateDensity(selectedFishes, fishSpeciesList, tankVolume, result)

    // 4. 计算攻击性
    this.calculateAggression(fishSpeciesList, result)

    // 5. 生成优化建议
    this.generateSuggestions(selectedFishes, fishSpeciesList, result)

    // 6. 计算总体评分
    this.calculateOverallScore(result)

    return result
  }

  // 计算鱼种对兼容性
  private calculatePairCompatibility(selectedFishes: SelectedFish[], fishSpeciesList: FishSpecies[], result: CompatibilityResult): void {
    result.pairResults = []
    result.compatibleCount = 0
    result.cautionCount = 0
    result.incompatibleCount = 0

    for (let i = 0; i < fishSpeciesList.length; i++) {
      for (let j = i + 1; j < fishSpeciesList.length; j++) {
        const fish1 = fishSpeciesList[i]
        const fish2 = fishSpeciesList[j]
        const pairResult = this.checkPairCompatibility(fish1, fish2)
        result.pairResults.push(pairResult)

        if (pairResult.level === 'compatible') {
          result.compatibleCount++
        } else if (pairResult.level === 'caution') {
          result.cautionCount++
        } else if (pairResult.level === 'incompatible') {
          result.incompatibleCount++
        }
      }
    }
  }

  // 检查两个鱼种的兼容性
  private checkPairCompatibility(fish1: FishSpecies, fish2: FishSpecies): FishPairCompatibility {
    // 检查不兼容列表
    if (fish1.incompatibleWith.includes(fish2.name) || fish2.incompatibleWith.includes(fish1.name)) {
      return new FishPairCompatibility(fish1.name, fish2.name, 'incompatible', '这两种鱼不适合混养')
    }

    // 检查谨慎列表
    if (fish1.cautionWith.includes(fish2.name) || fish2.cautionWith.includes(fish1.name)) {
      return new FishPairCompatibility(fish1.name, fish2.name, 'caution', '需要谨慎观察')
    }

    // 检查兼容列表
    if (fish1.compatibleWith.includes(fish2.name) || fish2.compatibleWith.includes(fish1.name)) {
      return new FishPairCompatibility(fish1.name, fish2.name, 'compatible', '适合混养')
    }

    // 检查性格冲突
    if (fish1.temperament === '好斗' && fish2.temperament === '温和') {
      return new FishPairCompatibility(fish1.name, fish2.name, 'caution', `${fish1.name}可能攻击${fish2.name}`)
    }
    if (fish2.temperament === '好斗' && fish1.temperament === '温和') {
      return new FishPairCompatibility(fish1.name, fish2.name, 'caution', `${fish2.name}可能攻击${fish1.name}`)
    }

    // 检查攻击性鱼
    if (fish1.temperament === '攻击性' || fish2.temperament === '攻击性') {
      return new FishPairCompatibility(fish1.name, fish2.name, 'caution', '存在攻击性鱼种，需密切观察')
    }

    // 默认未知/中性
    return new FishPairCompatibility(fish1.name, fish2.name, 'unknown', '无明确混养记录')
  }

  // 解析温度范围字符串
  private parseTemperatureRange(range: string): ParameterRange {
    const match = range.match(/(\d+)-(\d+)/)
    if (match) {
      return new ParameterRange(parseInt(match[1]), parseInt(match[2]), true)
    }
    return new ParameterRange(20, 30, true)
  }

  // 解析pH范围字符串
  private parsePhRange(range: string): ParameterRange {
    const match = range.match(/([\d.]+)-([\d.]+)/)
    if (match) {
      return new ParameterRange(parseFloat(match[1]), parseFloat(match[2]), true)
    }
    return new ParameterRange(6.0, 8.0, true)
  }

  // 计算水质参数交集
  private calculateParameterRanges(fishSpeciesList: FishSpecies[], result: CompatibilityResult): void {
    if (fishSpeciesList.length === 0) {
      result.temperatureRange = new ParameterRange(22, 28, true)
      result.phRange = new ParameterRange(6.5, 7.5, true)
      return
    }

    // 温度交集
    let tempMin = 0
    let tempMax = 50
    const tempConflicts: string[] = []

    for (let i = 0; i < fishSpeciesList.length; i++) {
      const range = this.parseTemperatureRange(fishSpeciesList[i].temperatureRange)
      if (range.min > tempMin) tempMin = range.min
      if (range.max < tempMax) tempMax = range.max
    }

    result.temperatureRange = new ParameterRange(tempMin, tempMax, tempMin <= tempMax)
    if (tempMin > tempMax) {
      // 找出冲突的鱼种
      for (let i = 0; i < fishSpeciesList.length; i++) {
        const range = this.parseTemperatureRange(fishSpeciesList[i].temperatureRange)
        if (range.max < tempMin || range.min > tempMax) {
          tempConflicts.push(fishSpeciesList[i].name)
        }
      }
      result.temperatureRange.conflictFishes = tempConflicts
    }

    // pH交集
    let phMin = 0
    let phMax = 14
    const phConflicts: string[] = []

    for (let i = 0; i < fishSpeciesList.length; i++) {
      const range = this.parsePhRange(fishSpeciesList[i].phRange)
      if (range.min > phMin) phMin = range.min
      if (range.max < phMax) phMax = range.max
    }

    result.phRange = new ParameterRange(phMin, phMax, phMin <= phMax)
    if (phMin > phMax) {
      for (let i = 0; i < fishSpeciesList.length; i++) {
        const range = this.parsePhRange(fishSpeciesList[i].phRange)
        if (range.max < phMin || range.min > phMax) {
          phConflicts.push(fishSpeciesList[i].name)
        }
      }
      result.phRange.conflictFishes = phConflicts
    }
  }

  // 解析体型字符串
  private parseSize(size: string): number {
    const match = size.match(/(\d+)-?(\d+)?/)
    if (match) {
      if (match[2]) {
        return parseInt(match[2])  // 取最大值
      }
      return parseInt(match[1])
    }
    return 5
  }

  // 计算密度
  private calculateDensity(selectedFishes: SelectedFish[], fishSpeciesList: FishSpecies[], tankVolume: number, result: CompatibilityResult): void {
    let totalLength = 0

    for (let i = 0; i < selectedFishes.length; i++) {
      const species = fishSpeciesList.find((s: FishSpecies) => s.id === selectedFishes[i].id)
      if (species) {
        const size = this.parseSize(species.adultSize)
        totalLength += size * selectedFishes[i].count
      }
    }

    const recommendedVolume = totalLength * 1.5
    const densityPercent = Math.round((totalLength / tankVolume) * 100)

    result.density.totalFishLength = totalLength
    result.density.recommendedVolume = recommendedVolume
    result.density.densityPercent = densityPercent

    if (densityPercent < 50) {
      result.density.level = 'excellent'
      result.density.levelText = '宽松'
      result.density.levelColor = '#36e27b'
    } else if (densityPercent <= 75) {
      result.density.level = 'good'
      result.density.levelText = '适中'
      result.density.levelColor = '#36e27b'
    } else if (densityPercent <= 90) {
      result.density.level = 'warning'
      result.density.levelText = '较高'
      result.density.levelColor = '#eab308'
    } else {
      result.density.level = 'danger'
      result.density.levelText = '过密'
      result.density.levelColor = '#ef4444'
    }
  }

  // 计算攻击性
  private calculateAggression(fishSpeciesList: FishSpecies[], result: CompatibilityResult): void {
    if (fishSpeciesList.length === 0) {
      result.aggressionLevel = 'low'
      result.aggressionPercent = 0
      result.aggressionText = '无鱼种'
      return
    }

    let aggressionScore = 0
    for (let i = 0; i < fishSpeciesList.length; i++) {
      const temperament = fishSpeciesList[i].temperament
      if (temperament === '攻击性') {
        aggressionScore += 100
      } else if (temperament === '好斗') {
        aggressionScore += 70
      } else if (temperament === '半攻击性') {
        aggressionScore += 40
      } else if (temperament === '活泼') {
        aggressionScore += 20
      } else {
        aggressionScore += 10
      }
    }

    const avgAggression = Math.round(aggressionScore / fishSpeciesList.length)
    result.aggressionPercent = Math.min(100, avgAggression)

    if (avgAggression <= 20) {
      result.aggressionLevel = 'low'
      result.aggressionText = '和平社区'
    } else if (avgAggression <= 40) {
      result.aggressionLevel = 'medium-low'
      result.aggressionText = '较为温和'
    } else if (avgAggression <= 60) {
      result.aggressionLevel = 'medium'
      result.aggressionText = '需要观察'
    } else if (avgAggression <= 80) {
      result.aggressionLevel = 'medium-high'
      result.aggressionText = '存在风险'
    } else {
      result.aggressionLevel = 'high'
      result.aggressionText = '高攻击性'
    }
  }

  // 生成优化建议
  private generateSuggestions(selectedFishes: SelectedFish[], fishSpeciesList: FishSpecies[], result: CompatibilityResult): void {
    result.suggestions = []

    // 1. 检查不兼容鱼种
    for (let i = 0; i < result.pairResults.length; i++) {
      const pair = result.pairResults[i]
      if (pair.level === 'incompatible') {
        result.suggestions.push(new OptimizationSuggestion(
          'danger',
          '🚫',
          '鱼种不兼容',
          `${pair.fish1Name}与${pair.fish2Name}不适合混养，建议移除其中一种。`,
          '移除建议',
          JSON.stringify({ fish1: pair.fish1Name, fish2: pair.fish2Name })
        ))
      }
    }

    // 2. 检查群游鱼数量
    for (let i = 0; i < selectedFishes.length; i++) {
      const selected = selectedFishes[i]
      const species = fishSpeciesList.find((s: FishSpecies) => s.id === selected.id)
      if (species && species.tags.includes('群游')) {
        if (selected.count < 6) {
          const needMore = 6 - selected.count
          result.suggestions.push(new OptimizationSuggestion(
            'warning',
            '⚠️',
            '群游需求',
            `${selected.name}是群游鱼，建议6只以上群养。当前${selected.count}只，建议再添加${needMore}只。`,
            `自动修复 (+${needMore} ${selected.name})`,
            JSON.stringify({ fishId: selected.id, addCount: needMore })
          ))
        }
      }
    }

    // 3. 检查密度问题
    if (result.density.level === 'warning') {
      result.suggestions.push(new OptimizationSuggestion(
        'warning',
        '📊',
        '密度偏高',
        `当前密度${result.density.densityPercent}%，建议减少鱼只数量或使用更大的鱼缸。`,
        '',
        ''
      ))
    } else if (result.density.level === 'danger') {
      result.suggestions.push(new OptimizationSuggestion(
        'danger',
        '🚨',
        '密度过高',
        `当前密度${result.density.densityPercent}%，严重超载！请立即减少鱼只或更换更大鱼缸。`,
        '',
        ''
      ))
    }

    // 4. 检查水质参数冲突
    if (!result.temperatureRange.isValid) {
      result.suggestions.push(new OptimizationSuggestion(
        'danger',
        '🌡️',
        '温度需求冲突',
        `所选鱼种的温度需求无法兼容，冲突鱼种：${result.temperatureRange.conflictFishes.join('、')}`,
        '',
        ''
      ))
    }

    if (!result.phRange.isValid) {
      result.suggestions.push(new OptimizationSuggestion(
        'danger',
        '💧',
        'pH需求冲突',
        `所选鱼种的pH需求无法兼容，冲突鱼种：${result.phRange.conflictFishes.join('、')}`,
        '',
        ''
      ))
    }

    // 5. 检查攻击性警告
    if (result.aggressionLevel === 'high' || result.aggressionLevel === 'medium-high') {
      result.suggestions.push(new OptimizationSuggestion(
        'warning',
        '⚔️',
        '攻击性较高',
        '鱼缸中存在攻击性较强的鱼种，请密切观察是否有追逐或攻击行为。',
        '',
        ''
      ))
    }

    // 6. 添加正面建议
    if (result.suggestions.length === 0 && selectedFishes.length > 0) {
      result.suggestions.push(new OptimizationSuggestion(
        'success',
        '✅',
        '组合良好',
        '您选择的鱼种组合兼容性良好，可以放心混养。',
        '',
        ''
      ))
    }

    // 7. 添加过滤建议
    let totalFishCount = 0
    for (let i = 0; i < selectedFishes.length; i++) {
      totalFishCount += selectedFishes[i].count
    }
    if (totalFishCount > 0) {
      result.suggestions.push(new OptimizationSuggestion(
        'info',
        'ℹ️',
        '过滤建议',
        `${totalFishCount}只鱼，建议过滤器流量至少${Math.ceil(totalFishCount * 10)}L/小时以处理生物负荷。`,
        '',
        ''
      ))
    }
  }

  // 计算总体评分
  private calculateOverallScore(result: CompatibilityResult): void {
    let score = 100

    // 不兼容扣分
    score -= result.incompatibleCount * 25

    // 谨慎扣分
    score -= result.cautionCount * 10

    // 密度扣分
    if (result.density.level === 'warning') {
      score -= 15
    } else if (result.density.level === 'danger') {
      score -= 30
    }

    // 水质参数冲突扣分
    if (!result.temperatureRange.isValid) {
      score -= 20
    }
    if (!result.phRange.isValid) {
      score -= 20
    }

    // 攻击性扣分
    if (result.aggressionLevel === 'high') {
      score -= 20
    } else if (result.aggressionLevel === 'medium-high') {
      score -= 10
    }

    score = Math.max(0, Math.min(100, score))
    result.overallScore = score

    // 确定等级
    if (score >= 90) {
      result.overallLevel = 'excellent'
      result.overallText = '兼容性优秀'
      result.overallIcon = '✅'
      result.overallColor = '#36e27b'
    } else if (score >= 70) {
      result.overallLevel = 'good'
      result.overallText = '兼容性良好'
      result.overallIcon = '👍'
      result.overallColor = '#36e27b'
    } else if (score >= 50) {
      result.overallLevel = 'warning'
      result.overallText = '需要注意'
      result.overallIcon = '⚠️'
      result.overallColor = '#eab308'
    } else {
      result.overallLevel = 'danger'
      result.overallText = '不建议混养'
      result.overallIcon = '🚫'
      result.overallColor = '#ef4444'
    }
  }

  // 获取兼容性等级颜色
  public getLevelColor(level: CompatibilityLevel): string {
    if (level === 'compatible') return '#36e27b'
    if (level === 'caution') return '#eab308'
    if (level === 'incompatible') return '#ef4444'
    return '#6b7280'
  }

  // 获取建议类型颜色
  public getSuggestionColor(type: SuggestionType): string {
    if (type === 'success') return '#36e27b'
    if (type === 'warning') return '#eab308'
    if (type === 'danger') return '#ef4444'
    return '#3b82f6'
  }

  // 获取建议类型背景色
  public getSuggestionBgColor(type: SuggestionType): string {
    if (type === 'success') return '#36e27b20'
    if (type === 'warning') return '#fef3c720'
    if (type === 'danger') return '#ef444420'
    return '#3b82f620'
  }
}

export const compatibilityService = CompatibilityServiceClass.getInstance()
