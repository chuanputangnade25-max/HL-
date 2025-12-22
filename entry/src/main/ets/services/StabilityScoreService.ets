// 鱼缸稳定性评分服务
import { AquariumData, AquariumFish } from '../model/AquariumModel'
import { WaterQualityRecord } from '../model/WaterQualityModel'
import { FishSpecies, fishStore } from '../model/FishModel'
import { activityLogStore } from '../model/ActivityLogModel'

// 评分等级
export type ScoreLevel = 'excellent' | 'good' | 'fair' | 'poor' | 'danger'

// 维度评分
export class DimensionScore {
  score: number = 0
  maxScore: number = 0
  percentage: number = 0
  details: string = ''

  constructor(score: number, maxScore: number, percentage: number, details: string) {
    this.score = score
    this.maxScore = maxScore
    this.percentage = percentage
    this.details = details
  }
}

// 异常提示
export class StabilityAlert {
  level: string = 'info'  // 'danger' | 'warning' | 'info'
  icon: string = ''
  title: string = ''
  message: string = ''
  suggestion: string = ''

  constructor(level: string, icon: string, title: string, message: string, suggestion: string = '') {
    this.level = level
    this.icon = icon
    this.title = title
    this.message = message
    this.suggestion = suggestion
  }
}

// 维度评分集合
export class ScoreDimensions {
  waterQuality: DimensionScore = new DimensionScore(0, 40, 0, '')
  compatibility: DimensionScore = new DimensionScore(0, 25, 0, '')
  density: DimensionScore = new DimensionScore(0, 15, 0, '')
  dataCompleteness: DimensionScore = new DimensionScore(0, 10, 0, '')
  maintenance: DimensionScore = new DimensionScore(0, 10, 0, '')
}

// 评分结果
export class StabilityScore {
  totalScore: number = 0
  level: ScoreLevel = 'fair'
  levelText: string = ''
  levelColor: string = ''
  dimensions: ScoreDimensions = new ScoreDimensions()
  alerts: StabilityAlert[] = []
  calculatedAt: number = 0
}

// 等级配置类
class LevelConfig {
  text: string
  color: string
  minScore: number

  constructor(text: string, color: string, minScore: number) {
    this.text = text
    this.color = color
    this.minScore = minScore
  }
}

// 范围类
class RangeValue {
  min: number
  max: number

  constructor(min: number, max: number) {
    this.min = min
    this.max = max
  }
}


// 稳定性评分服务
class StabilityScoreServiceClass {
  private static instance: StabilityScoreServiceClass
  private excellentConfig: LevelConfig = new LevelConfig('优秀', '#36e27b', 90)
  private goodConfig: LevelConfig = new LevelConfig('良好', '#22c55e', 75)
  private fairConfig: LevelConfig = new LevelConfig('一般', '#eab308', 60)
  private poorConfig: LevelConfig = new LevelConfig('较差', '#f97316', 40)
  private dangerConfig: LevelConfig = new LevelConfig('危险', '#ef4444', 0)

  private constructor() {}

  public static getInstance(): StabilityScoreServiceClass {
    if (!StabilityScoreServiceClass.instance) {
      StabilityScoreServiceClass.instance = new StabilityScoreServiceClass()
    }
    return StabilityScoreServiceClass.instance
  }

  // 获取等级配置
  private getLevelConfig(level: ScoreLevel): LevelConfig {
    if (level === 'excellent') return this.excellentConfig
    if (level === 'good') return this.goodConfig
    if (level === 'fair') return this.fairConfig
    if (level === 'poor') return this.poorConfig
    return this.dangerConfig
  }

  // 计算总体稳定性评分
  public calculateScore(
    aquarium: AquariumData,
    currentTemp: number,
    currentPh: number,
    records: WaterQualityRecord[]
  ): StabilityScore {
    const result = new StabilityScore()
    const alerts: StabilityAlert[] = []

    // 获取鱼种详细信息
    const fishSpeciesList = this.getFishSpeciesDetails(aquarium.fishes)

    // 计算各维度评分
    const waterQuality = this.calculateWaterQualityScore(currentTemp, currentPh, records, fishSpeciesList, alerts)
    const compatibility = this.calculateCompatibilityScore(aquarium.fishes, fishSpeciesList, alerts)
    const density = this.calculateDensityScore(aquarium, fishSpeciesList, alerts)
    const dataCompleteness = this.calculateDataCompletenessScore(records, aquarium.hasBoundDevice(), alerts)
    const maintenance = this.calculateMaintenanceScore(aquarium.id, alerts)

    // 计算总分 (加权)
    const totalScore = Math.round(
      waterQuality.score * 0.4 / waterQuality.maxScore * 100 +
      compatibility.score * 0.25 / compatibility.maxScore * 100 +
      density.score * 0.15 / density.maxScore * 100 +
      dataCompleteness.score * 0.1 / dataCompleteness.maxScore * 100 +
      maintenance.score * 0.1 / maintenance.maxScore * 100
    )

    // 确定等级
    const level = this.getScoreLevel(totalScore)
    const levelConfig = this.getLevelConfig(level)

    result.totalScore = Math.min(100, Math.max(0, totalScore))
    result.level = level
    result.levelText = levelConfig.text
    result.levelColor = levelConfig.color
    result.dimensions.waterQuality = waterQuality
    result.dimensions.compatibility = compatibility
    result.dimensions.density = density
    result.dimensions.dataCompleteness = dataCompleteness
    result.dimensions.maintenance = maintenance
    result.alerts = alerts
    result.calculatedAt = Date.now()

    return result
  }

  // 获取鱼种详细信息
  private getFishSpeciesDetails(fishes: AquariumFish[]): FishSpecies[] {
    const result: FishSpecies[] = []
    for (let i = 0; i < fishes.length; i++) {
      const species = fishStore.getFishById(fishes[i].fishId)
      if (species) {
        result.push(species)
      }
    }
    return result
  }

  // 解析温度范围字符串 (如 "22-28°C")
  private parseTemperatureRange(range: string): RangeValue {
    const match = range.match(/(\d+)-(\d+)/)
    if (match) {
      return new RangeValue(parseInt(match[1]), parseInt(match[2]))
    }
    return new RangeValue(20, 30)
  }

  // 解析pH范围字符串 (如 "6.5-7.5")
  private parsePhRange(range: string): RangeValue {
    const match = range.match(/([\d.]+)-([\d.]+)/)
    if (match) {
      return new RangeValue(parseFloat(match[1]), parseFloat(match[2]))
    }
    return new RangeValue(6.0, 8.0)
  }

  // 解析体型字符串 (如 "3-6cm")
  private parseSize(size: string): number {
    const match = size.match(/(\d+)-?(\d+)?/)
    if (match) {
      if (match[2]) {
        return (parseInt(match[1]) + parseInt(match[2])) / 2
      }
      return parseInt(match[1])
    }
    return 5
  }


  // 计算水质参数评分 (满分40分)
  private calculateWaterQualityScore(
    currentTemp: number,
    currentPh: number,
    records: WaterQualityRecord[],
    fishSpecies: FishSpecies[],
    alerts: StabilityAlert[]
  ): DimensionScore {
    let tempScore = 20
    let phScore = 20
    let details = ''

    if (fishSpecies.length === 0) {
      return new DimensionScore(40, 40, 100, '暂无鱼只，水质参数满分')
    }

    // 计算所有鱼种的温度交集
    let tempMin = 0
    let tempMax = 50
    for (let i = 0; i < fishSpecies.length; i++) {
      const range = this.parseTemperatureRange(fishSpecies[i].temperatureRange)
      if (range.min > tempMin) tempMin = range.min
      if (range.max < tempMax) tempMax = range.max
    }

    // 计算所有鱼种的pH交集
    let phMin = 0
    let phMax = 14
    for (let i = 0; i < fishSpecies.length; i++) {
      const range = this.parsePhRange(fishSpecies[i].phRange)
      if (range.min > phMin) phMin = range.min
      if (range.max < phMax) phMax = range.max
    }

    // 温度评分
    if (currentTemp >= tempMin && currentTemp <= tempMax) {
      tempScore = 20
      details += `温度${currentTemp}°C在适宜范围内；`
    } else {
      const tempDiff = currentTemp < tempMin ? tempMin - currentTemp : currentTemp - tempMax
      if (tempDiff <= 2) {
        tempScore = 14
        details += `温度略微偏离适宜范围；`
        alerts.push(new StabilityAlert(
          'warning', '🌡️', '温度偏离',
          `当前温度${currentTemp}°C，建议范围${tempMin}-${tempMax}°C`,
          currentTemp < tempMin ? '建议提高水温' : '建议降低水温'
        ))
      } else if (tempDiff <= 4) {
        tempScore = 8
        details += `温度明显偏离适宜范围；`
        alerts.push(new StabilityAlert(
          'warning', '🌡️', '温度异常',
          `当前温度${currentTemp}°C，偏离适宜范围较大`,
          '请尽快调整水温'
        ))
      } else {
        tempScore = 3
        details += `温度严重偏离适宜范围；`
        alerts.push(new StabilityAlert(
          'danger', '⚠️', '温度严重异常',
          `当前温度${currentTemp}°C，鱼只生命受威胁！`,
          '请立即调整水温'
        ))
      }
    }

    // pH评分
    if (currentPh >= phMin && currentPh <= phMax) {
      phScore = 20
      details += `pH值${currentPh}在适宜范围内`
    } else {
      const phDiff = currentPh < phMin ? phMin - currentPh : currentPh - phMax
      if (phDiff <= 0.3) {
        phScore = 16
        details += `pH值略微偏离适宜范围`
      } else if (phDiff <= 0.5) {
        phScore = 12
        details += `pH值偏离适宜范围`
        alerts.push(new StabilityAlert(
          'warning', '💧', 'pH偏离',
          `当前pH${currentPh}，建议范围${phMin.toFixed(1)}-${phMax.toFixed(1)}`,
          '建议检查水质'
        ))
      } else if (phDiff <= 0.8) {
        phScore = 7
        details += `pH值明显偏离适宜范围`
        alerts.push(new StabilityAlert(
          'warning', '💧', 'pH异常',
          `当前pH${currentPh}，偏离适宜范围较大`,
          '请调整水质'
        ))
      } else {
        phScore = 2
        details += `pH值严重偏离适宜范围`
        alerts.push(new StabilityAlert(
          'danger', '⚠️', 'pH严重异常',
          `当前pH${currentPh}，请立即检查！`,
          '请立即调整水质'
        ))
      }
    }

    // 计算稳定性加成/扣分 (基于7天记录)
    if (records.length >= 2) {
      const recentRecords = this.getRecentRecords(records, 7)
      if (recentRecords.length >= 2) {
        const tempVariation = this.calculateVariation(recentRecords.map((r: WaterQualityRecord) => r.temperature))
        const phVariation = this.calculateVariation(recentRecords.map((r: WaterQualityRecord) => r.ph))

        if (tempVariation <= 1) {
          tempScore = Math.min(20, tempScore + 2)
        } else if (tempVariation > 2 && tempVariation <= 3) {
          tempScore = Math.max(0, tempScore - 2)
          alerts.push(new StabilityAlert(
            'warning', '📊', '温度波动',
            `近7天温度波动${tempVariation.toFixed(1)}°C`,
            '检查加热设备'
          ))
        } else if (tempVariation > 3) {
          tempScore = Math.max(0, tempScore - 5)
          alerts.push(new StabilityAlert(
            'warning', '📊', '温度波动较大',
            `近7天温度波动${tempVariation.toFixed(1)}°C，波动过大`,
            '请检查加热设备和环境温度'
          ))
        }

        if (phVariation <= 0.2) {
          phScore = Math.min(20, phScore + 2)
        } else if (phVariation > 0.4 && phVariation <= 0.6) {
          phScore = Math.max(0, phScore - 2)
          alerts.push(new StabilityAlert(
            'info', '💧', 'pH波动',
            `近7天pH波动${phVariation.toFixed(2)}`,
            '检查过滤系统'
          ))
        } else if (phVariation > 0.6) {
          phScore = Math.max(0, phScore - 5)
        }
      }
    }

    const totalScore = tempScore + phScore
    return new DimensionScore(totalScore, 40, Math.round(totalScore / 40 * 100), details || '水质参数正常')
  }


  // 计算混养兼容性评分 (满分25分)
  private calculateCompatibilityScore(
    fishes: AquariumFish[],
    fishSpecies: FishSpecies[],
    alerts: StabilityAlert[]
  ): DimensionScore {
    if (fishSpecies.length <= 1) {
      const detailText = fishSpecies.length === 0 ? '暂无鱼只' : '单一鱼种，无混养问题'
      return new DimensionScore(25, 25, 100, detailText)
    }

    let score = 25
    let details = ''
    const issues: string[] = []

    // 检查鱼种之间的兼容性
    for (let i = 0; i < fishSpecies.length; i++) {
      for (let j = i + 1; j < fishSpecies.length; j++) {
        const fish1 = fishSpecies[i]
        const fish2 = fishSpecies[j]

        if (fish1.incompatibleWith.includes(fish2.name) || fish2.incompatibleWith.includes(fish1.name)) {
          score -= 8
          issues.push(`${fish1.name}与${fish2.name}不兼容`)
          alerts.push(new StabilityAlert(
            'danger', '⚠️', '鱼种不兼容',
            `${fish1.name}与${fish2.name}不适合混养`,
            '建议分开饲养'
          ))
        } else if (fish1.cautionWith.includes(fish2.name) || fish2.cautionWith.includes(fish1.name)) {
          score -= 3
          issues.push(`${fish1.name}与${fish2.name}需谨慎`)
        }

        if (fish1.temperament === '好斗' && fish2.temperament === '温和') {
          score -= 5
          if (!issues.includes(`${fish1.name}可能攻击${fish2.name}`)) {
            issues.push(`${fish1.name}可能攻击${fish2.name}`)
            alerts.push(new StabilityAlert(
              'warning', '🐟', '性格冲突',
              `${fish1.name}(好斗)可能攻击${fish2.name}(温和)`,
              '请密切观察'
            ))
          }
        } else if (fish2.temperament === '好斗' && fish1.temperament === '温和') {
          score -= 5
          if (!issues.includes(`${fish2.name}可能攻击${fish1.name}`)) {
            issues.push(`${fish2.name}可能攻击${fish1.name}`)
          }
        }
      }
    }

    // 检查水层分布
    const swimLevels = new Set<string>()
    for (let i = 0; i < fishSpecies.length; i++) {
      const category = fishSpecies[i].category
      if (category === '鼠鱼' || category === '异型') {
        swimLevels.add('bottom')
      } else if (category === '灯科鱼') {
        swimLevels.add('middle')
      } else if (category === '小型鱼' && fishSpecies[i].name.includes('孔雀')) {
        swimLevels.add('top')
      } else {
        swimLevels.add('middle')
      }
    }

    if (swimLevels.size >= 3) {
      score = Math.min(25, score + 3)
      details = '水层分布均匀'
    } else if (swimLevels.size === 2) {
      score = Math.min(25, score + 1)
      details = '水层分布较好'
    } else {
      details = '鱼只集中在同一水层'
      alerts.push(new StabilityAlert(
        'info', '💡', '水层分布建议',
        '所有鱼只集中在同一水层',
        '可考虑添加不同水层的鱼种'
      ))
    }

    if (issues.length > 0) {
      details = issues.slice(0, 2).join('；')
    }

    const finalScore = Math.max(0, score)
    return new DimensionScore(finalScore, 25, Math.round(finalScore / 25 * 100), details || '混养兼容性良好')
  }

  // 计算密度合理性评分 (满分15分)
  private calculateDensityScore(
    aquarium: AquariumData,
    fishSpecies: FishSpecies[],
    alerts: StabilityAlert[]
  ): DimensionScore {
    if (aquarium.fishes.length === 0) {
      return new DimensionScore(15, 15, 100, '暂无鱼只')
    }

    const volumeMatch = aquarium.volume.match(/(\d+)/)
    const volume = volumeMatch ? parseInt(volumeMatch[1]) : 60

    let requiredVolume = 0
    for (let i = 0; i < aquarium.fishes.length; i++) {
      const fish = aquarium.fishes[i]
      const species = fishSpecies.find((s: FishSpecies) => s.id === fish.fishId)
      if (species) {
        const size = this.parseSize(species.adultSize)
        let volumePerFish = 2
        if (size > 15) {
          volumePerFish = 15
        } else if (size > 5) {
          volumePerFish = 5
        }
        requiredVolume += fish.count * volumePerFish
      } else {
        requiredVolume += fish.count * 2
      }
    }

    const densityRatio = requiredVolume / volume
    let score = 15
    let details = ''

    if (densityRatio >= 0.3 && densityRatio <= 0.6) {
      score = 15
      details = '密度理想'
    } else if (densityRatio > 0.6 && densityRatio <= 0.8) {
      score = 12
      details = '密度适中'
    } else if ((densityRatio >= 0.2 && densityRatio < 0.3) || (densityRatio > 0.8 && densityRatio <= 1.0)) {
      score = 9
      details = densityRatio < 0.3 ? '密度偏低' : '密度偏高'
    } else if (densityRatio > 1.0 && densityRatio <= 1.2) {
      score = 6
      details = '密度过高'
      alerts.push(new StabilityAlert(
        'warning', '📊', '密度偏高',
        `当前密度比${(densityRatio * 100).toFixed(0)}%，建议减少鱼只`,
        '考虑分缸或减少鱼只数量'
      ))
    } else if (densityRatio > 1.2) {
      score = 3
      details = '密度严重过高'
      alerts.push(new StabilityAlert(
        'danger', '⚠️', '鱼缸过载',
        `当前密度比${(densityRatio * 100).toFixed(0)}%，严重超载`,
        '请立即分缸'
      ))
    } else {
      score = 3
      details = '密度过低'
    }

    // 检查群居鱼种数量
    for (let i = 0; i < aquarium.fishes.length; i++) {
      const fish = aquarium.fishes[i]
      const species = fishSpecies.find((s: FishSpecies) => s.id === fish.fishId)
      if (species && species.tags.includes('群游')) {
        if (fish.count === 1) {
          score = Math.max(0, score - 5)
          alerts.push(new StabilityAlert(
            'info', '💡', `${fish.name}数量不足`,
            `${fish.name}是群居鱼，目前仅1条`,
            '建议增加到6条以上'
          ))
        } else if (fish.count < 6) {
          score = Math.max(0, score - 3)
          alerts.push(new StabilityAlert(
            'info', '💡', `${fish.name}数量建议`,
            `${fish.name}是群居鱼，目前${fish.count}条`,
            '建议增加到6条以上'
          ))
        }
      }
    }

    const finalScore = Math.max(0, score)
    return new DimensionScore(finalScore, 15, Math.round(finalScore / 15 * 100), details)
  }


  // 计算数据完整性评分 (满分10分)
  private calculateDataCompletenessScore(
    records: WaterQualityRecord[],
    hasBleDevice: boolean,
    alerts: StabilityAlert[]
  ): DimensionScore {
    const now = Date.now()
    const weekAgo = now - 7 * 24 * 60 * 60 * 1000

    const daysWithRecords = new Set<string>()
    for (let i = 0; i < records.length; i++) {
      if (records[i].timestamp >= weekAgo) {
        const date = new Date(records[i].timestamp)
        const dateStr = `${date.getFullYear()}-${date.getMonth()}-${date.getDate()}`
        daysWithRecords.add(dateStr)
      }
    }

    const recordDays = daysWithRecords.size
    let score = 0

    if (recordDays >= 7) {
      score = 10
    } else if (recordDays >= 5) {
      score = 8
    } else if (recordDays >= 3) {
      score = 6
    } else if (recordDays >= 1) {
      score = 3
    } else {
      score = 0
      alerts.push(new StabilityAlert(
        'info', '💡', '缺少数据记录',
        '过去7天无水质数据记录',
        '建议定期记录水质数据'
      ))
    }

    if (hasBleDevice) {
      score = Math.min(10, score + 2)
    }

    let details = ''
    if (recordDays === 0) {
      details = '暂无数据记录'
    } else {
      details = `过去7天有${recordDays}天记录`
      if (hasBleDevice) {
        details += '，已连接蓝牙设备'
      }
    }

    return new DimensionScore(score, 10, Math.round(score / 10 * 100), details)
  }

  // 计算维护规律性评分 (满分10分)
  private calculateMaintenanceScore(aquariumId: number, alerts: StabilityAlert[]): DimensionScore {
    let waterChangeScore = 0
    let feedingScore = 0
    let details = ''

    // 获取过去14天的换水次数
    const waterChangeCount = activityLogStore.getWaterChangeCount(aquariumId, 14)
    if (waterChangeCount >= 2 && waterChangeCount <= 3) {
      waterChangeScore = 5
      details = '换水频率适中'
    } else if (waterChangeCount === 1) {
      waterChangeScore = 3
      details = '换水频率偏低'
    } else if (waterChangeCount >= 4) {
      waterChangeScore = 3
      details = '换水过于频繁'
    } else {
      waterChangeScore = 0
      details = '14天内未换水'
      alerts.push(new StabilityAlert(
        'info', '💡', '建议换水',
        '过去14天内未记录换水',
        '建议定期换水保持水质'
      ))
    }

    // 获取过去7天的喂食次数
    const feedingCount = activityLogStore.getFeedingCount(aquariumId, 7)
    const avgFeedingPerDay = feedingCount / 7
    if (avgFeedingPerDay >= 1 && avgFeedingPerDay <= 2) {
      feedingScore = 5
      if (details.length > 0) details += '；'
      details += '喂食规律'
    } else if (avgFeedingPerDay > 0) {
      feedingScore = 3
      if (details.length > 0) details += '；'
      details += '喂食不规律'
    } else {
      feedingScore = 1
      if (details.length > 0) details += '；'
      details += '无喂食记录'
    }

    const totalScore = waterChangeScore + feedingScore
    return new DimensionScore(totalScore, 10, Math.round(totalScore / 10 * 100), details)
  }

  // 获取最近N天的记录
  private getRecentRecords(records: WaterQualityRecord[], days: number): WaterQualityRecord[] {
    const now = Date.now()
    const startTime = now - days * 24 * 60 * 60 * 1000
    return records.filter((r: WaterQualityRecord) => r.timestamp >= startTime)
  }

  // 计算数值波动范围
  private calculateVariation(values: number[]): number {
    if (values.length < 2) return 0
    let min = values[0]
    let max = values[0]
    for (let i = 1; i < values.length; i++) {
      if (values[i] < min) min = values[i]
      if (values[i] > max) max = values[i]
    }
    return max - min
  }

  // 根据分数获取等级
  private getScoreLevel(score: number): ScoreLevel {
    if (score >= 90) return 'excellent'
    if (score >= 75) return 'good'
    if (score >= 60) return 'fair'
    if (score >= 40) return 'poor'
    return 'danger'
  }

  // 生成样品鱼缸的固定评分数据
  public getSampleScore(): StabilityScore {
    const result = new StabilityScore()
    result.totalScore = 92
    result.level = 'excellent'
    result.levelText = '优秀'
    result.levelColor = '#36e27b'
    result.dimensions.waterQuality = new DimensionScore(38, 40, 95, '温度25°C在适宜范围内；pH值7.0在适宜范围内')
    result.dimensions.compatibility = new DimensionScore(25, 25, 100, '水层分布均匀')
    result.dimensions.density = new DimensionScore(15, 15, 100, '密度理想')
    result.dimensions.dataCompleteness = new DimensionScore(8, 10, 80, '过去7天有6天记录')
    result.dimensions.maintenance = new DimensionScore(8, 10, 80, '维护规律良好')
    result.alerts = [new StabilityAlert('info', 'ℹ️', '轻微pH波动', '周二晚间pH略有下降', '建议检查CO2注入速率')]
    result.calculatedAt = Date.now()
    return result
  }
}

export const stabilityScoreService = StabilityScoreServiceClass.getInstance()
