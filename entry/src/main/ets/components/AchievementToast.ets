/**
 * 成就达成提示组件
 * 当用户达成成就时显示浮动提示
 */
import { AchievementDefinition, AchievementTypeColors } from '../model/AchievementModel'

@Component
export struct AchievementToast {
  @Prop achievement: AchievementDefinition
  @Prop show: boolean = false
  onClose: () => void = () => {}

  build() {
    Column() {
      if (this.show) {
        Column() {
          // 图标和标题
          Row() {
            // 成就图标
            Column() {
              Text(this.achievement.icon)
                .fontSize(28)
            }
            .width(56)
            .height(56)
            .backgroundColor(AchievementTypeColors.getColor(this.achievement.type) + '20')
            .borderRadius(28)
            .justifyContent(FlexAlign.Center)

            Column() {
              Text('🎉 成就达成!')
                .fontSize(12)
                .fontColor($r('app.color.primary'))
                .fontWeight(FontWeight.Medium)
              Text(this.achievement.title)
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
                .margin({ top: 2 })
              Text(this.achievement.description)
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
                .margin({ top: 2 })
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
            .margin({ left: 12 })

            // 关闭按钮
            Column() {
              Text('✕')
                .fontSize(16)
                .fontColor($r('app.color.text_secondary'))
            }
            .width(32)
            .height(32)
            .justifyContent(FlexAlign.Center)
            .onClick(() => {
              this.onClose()
            })
          }
          .width('100%')
        }
        .width('100%')
        .padding(16)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
        .borderWidth(1)
        .borderColor($r('app.color.primary'))
        .shadow({ radius: 12, color: '#00000020', offsetY: 4 })
        .transition(TransitionEffect.OPACITY.animation({ duration: 300 })
          .combine(TransitionEffect.translate({ y: -20 }).animation({ duration: 300 })))
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16 })
  }
}
