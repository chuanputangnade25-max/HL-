// 鱼缸稳定性评分卡片组件
import { StabilityScore, DimensionScore, StabilityAlert } from '../services/StabilityScoreService'

@Component
export struct StabilityScoreCard {
  @Prop score: StabilityScore
  @State showDetails: boolean = false

  build() {
    Column() {
      // 主评分区域
      this.MainScoreSection()

      // 展开/收起按钮
      Row() {
        Text(this.showDetails ? '收起详情' : '查看详情')
          .fontSize(14)
          .fontColor($r('app.color.primary'))
        Text(this.showDetails ? ' ▲' : ' ▼')
          .fontSize(12)
          .fontColor($r('app.color.primary'))
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .padding({ top: 12 })
      .onClick(() => {
        this.showDetails = !this.showDetails
      })

      // 详情区域
      if (this.showDetails) {
        this.DetailsSection()
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
  }

  @Builder
  MainScoreSection() {
    Column() {
      Text('鱼缸稳定性评分')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 16 })

      Row() {
        // 分数显示
        Column() {
          Text(`${this.score.totalScore}%`)
            .fontSize(48)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.score.levelColor)
          Text(this.score.levelText)
            .fontSize(16)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)

        Blank()

        // 等级图标
        Column() {
          Text(this.getLevelEmoji())
            .fontSize(40)
        }
        .width(64)
        .height(64)
        .backgroundColor(this.score.levelColor + '20')
        .borderRadius(32)
        .justifyContent(FlexAlign.Center)
      }
      .width('100%')

      // 进度条
      Stack({ alignContent: Alignment.Start }) {
        Row()
          .width('100%')
          .height(12)
          .backgroundColor($r('app.color.icon_bg'))
          .borderRadius(6)
        Row()
          .width(`${this.score.totalScore}%`)
          .height(12)
          .backgroundColor(this.score.levelColor)
          .borderRadius(6)
      }
      .width('100%')
      .margin({ top: 16 })

      // 简要说明
      Text(this.getScoreSummary())
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 12 })
        .width('100%')
    }
  }

  @Builder
  DetailsSection() {
    Column() {
      // 分隔线
      Divider()
        .color($r('app.color.divider'))
        .margin({ top: 16, bottom: 16 })

      // 各维度评分
      Text('评分详情')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 12 })

      this.DimensionItem('🌡️', '水质参数', this.score.dimensions.waterQuality)
      this.DimensionItem('🐟', '混养兼容性', this.score.dimensions.compatibility)
      this.DimensionItem('📊', '密度合理性', this.score.dimensions.density)
      this.DimensionItem('📝', '数据完整性', this.score.dimensions.dataCompleteness)
      this.DimensionItem('🔧', '维护规律性', this.score.dimensions.maintenance)

      // 异常提示
      if (this.score.alerts.length > 0) {
        Divider()
          .color($r('app.color.divider'))
          .margin({ top: 16, bottom: 16 })

        Text('提示与建议')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .margin({ bottom: 12 })

        ForEach(this.score.alerts, (alert: StabilityAlert, index: number) => {
          this.AlertItem(alert)
        })
      }
    }
    .width('100%')
  }

  @Builder
  DimensionItem(icon: string, name: string, dimension: DimensionScore) {
    Column() {
      Row() {
        Text(icon)
          .fontSize(16)
          .margin({ right: 8 })
        Text(name)
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
        Text(`${dimension.score}/${dimension.maxScore}`)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text(`  ${dimension.percentage}%`)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
      }
      .width('100%')

      // 进度条
      Stack({ alignContent: Alignment.Start }) {
        Row()
          .width('100%')
          .height(6)
          .backgroundColor($r('app.color.icon_bg'))
          .borderRadius(3)
        Row()
          .width(`${dimension.percentage}%`)
          .height(6)
          .backgroundColor(this.getDimensionColor(dimension.percentage))
          .borderRadius(3)
      }
      .width('100%')
      .margin({ top: 6 })

      // 详情说明
      if (dimension.details.length > 0) {
        Text(dimension.details)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 4 })
          .width('100%')
      }
    }
    .width('100%')
    .margin({ bottom: 12 })
  }

  @Builder
  AlertItem(alert: StabilityAlert) {
    Row() {
      Text(alert.icon)
        .fontSize(20)
        .margin({ right: 12 })

      Column() {
        Text(alert.title)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.getAlertTitleColor(alert.level))
        Text(alert.message)
          .fontSize(12)
          .fontColor(this.getAlertMessageColor(alert.level))
          .margin({ top: 2 })
        if (alert.suggestion) {
          Text(alert.suggestion)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 })
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.getAlertBgColor(alert.level))
    .borderRadius(12)
    .margin({ bottom: 8 })
  }

  // 获取等级对应的emoji
  private getLevelEmoji(): string {
    switch (this.score.level) {
      case 'excellent': return '🏆'
      case 'good': return '👍'
      case 'fair': return '👌'
      case 'poor': return '⚠️'
      case 'danger': return '🚨'
      default: return '📊'
    }
  }

  // 获取评分摘要
  private getScoreSummary(): string {
    switch (this.score.level) {
      case 'excellent':
        return '水质参数处于最佳状态，各项指标理想。'
      case 'good':
        return '状态正常，个别指标需要关注。'
      case 'fair':
        return '存在一些问题，建议进行调整。'
      case 'poor':
        return '多项指标异常，需要及时干预。'
      case 'danger':
        return '状态危急，请立即处理！'
      default:
        return ''
    }
  }

  // 获取维度进度条颜色
  private getDimensionColor(percentage: number): string {
    if (percentage >= 80) return '#36e27b'
    if (percentage >= 60) return '#22c55e'
    if (percentage >= 40) return '#eab308'
    if (percentage >= 20) return '#f97316'
    return '#ef4444'
  }

  // 获取提示标题颜色
  private getAlertTitleColor(level: string): string {
    switch (level) {
      case 'danger': return '#ef4444'
      case 'warning': return '#f97316'
      case 'info': return '#eab308'
      default: return '#6b7280'
    }
  }

  // 获取提示消息颜色
  private getAlertMessageColor(level: string): string {
    switch (level) {
      case 'danger': return '#dc2626'
      case 'warning': return '#ea580c'
      case 'info': return '#ca8a04'
      default: return '#6b7280'
    }
  }

  // 获取提示背景颜色
  private getAlertBgColor(level: string): string {
    switch (level) {
      case 'danger': return '#ef444420'
      case 'warning': return '#f9731620'
      case 'info': return '#eab30820'
      default: return '#6b728020'
    }
  }
}
