// 新拟态效果演示页面
import { router, promptAction } from '@kit.ArkUI'
import {
  NeumorphicButton,
  NeumorphicCard,
  NeumorphicCircleButton,
  NeumorphicInput,
  NeumorphicToggle
} from '../../components/NeumorphicButton'

@Entry
@Component
struct NeumorphicDemoPage {
  @State inputValue: string = ''
  @State toggleOn: boolean = false

  build() {
    Column() {
      // 背景
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor($r('app.color.background'))
        .position({ x: 0, y: 0 })

      // 主内容
      Column() {
        this.HeaderSection()

        Scroll() {
          Column() {
            this.ButtonSection()
            this.CardSection()
            this.CircleButtonSection()
            this.InputSection()
            this.ToggleSection()
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 40 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }

  @Builder
  HeaderSection() {
    Row() {
      Row() {
        Image($r('app.media.arrow_left'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.text_primary'))
      }
      .width(40)
      .height(40)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        router.back()
      })

      Column() {
        Text('新拟态效果')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text('Neumorphism Style')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 8 })

      Blank()
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 56, bottom: 16 })
  }

  @Builder
  ButtonSection() {
    Column() {
      Text('按钮 Button')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 16 })

      Row() {
        NeumorphicButton({
          text: 'Press me',
          buttonWidth: 160,
          buttonHeight: 56,
          onTap: () => {
            promptAction.showToast({ message: '按钮被点击' })
          }
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .padding({ top: 20, bottom: 20 })
    }
    .width('100%')
    .margin({ top: 24 })
  }

  @Builder
  CardSection() {
    Column() {
      Text('卡片 Card')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 16 })

      Row() {
        NeumorphicCard({
          cardWidth: 280,
          cardHeight: 160,
          cornerRadius: 24,
          isConvex: true,
          content: () => {
            this.CardContent()
          }
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .padding({ top: 20, bottom: 20 })
    }
    .width('100%')
    .margin({ top: 32 })
  }

  @Builder
  CardContent() {
    Column() {
      Text('🐠')
        .fontSize(40)
        .margin({ bottom: 12 })

      Text('养鱼宝')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))

      Text('智能养鱼助手')
        .fontSize(13)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 4 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  CircleButtonSection() {
    Column() {
      Text('圆形按钮 Circle Button')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 16 })

      Row({ space: 24 }) {
        NeumorphicCircleButton({
          btnSize: 60,
          icon: '🔔',
          onTap: () => {
            promptAction.showToast({ message: '提醒' })
          }
        })

        NeumorphicCircleButton({
          btnSize: 60,
          icon: '📊',
          onTap: () => {
            promptAction.showToast({ message: '数据' })
          }
        })

        NeumorphicCircleButton({
          btnSize: 60,
          icon: '⚙️',
          onTap: () => {
            promptAction.showToast({ message: '设置' })
          }
        })

        NeumorphicCircleButton({
          btnSize: 60,
          icon: '❤️',
          onTap: () => {
            promptAction.showToast({ message: '收藏' })
          }
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .padding({ top: 20, bottom: 20 })
    }
    .width('100%')
    .margin({ top: 32 })
  }

  @Builder
  InputSection() {
    Column() {
      Text('输入框 Input')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 16 })

      Row() {
        NeumorphicInput({
          placeholder: '请输入内容...',
          inputWidth: 280,
          value: this.inputValue
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .padding({ top: 20, bottom: 20 })
    }
    .width('100%')
    .margin({ top: 32 })
  }

  @Builder
  ToggleSection() {
    Column() {
      Text('开关 Toggle')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 16 })

      Row({ space: 16 }) {
        Text('通知提醒')
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))

        NeumorphicToggle({
          isOn: this.toggleOn
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .padding({ top: 20, bottom: 20 })
    }
    .width('100%')
    .margin({ top: 32 })
  }
}
