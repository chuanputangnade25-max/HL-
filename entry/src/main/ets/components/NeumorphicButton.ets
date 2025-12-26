// 玻璃拟态按钮组件
// Glassmorphism 风格 - 毛玻璃模糊效果
// 与"我的"页面风格一致

import { curves } from '@kit.ArkUI'

@Component
export struct NeumorphicButton {
  @Prop text: string = 'Press me'
  @Prop buttonWidth: number = 160
  @Prop buttonHeight: number = 56
  @Prop fontSize: number = 16
  onTap: () => void = () => {}
  // 按压状态
  @State private isPressed: boolean = false
  @State private scaleValue: number = 1.0

  build() {
    Stack() {
      // 按钮主体 - 玻璃拟态风格
      Column() {
        Text(this.text)
          .fontSize(this.fontSize)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.isPressed ? $r('app.color.primary') : $r('app.color.text_primary'))
      }
      .width(this.buttonWidth)
      .height(this.buttonHeight)
      .justifyContent(FlexAlign.Center)
      .borderRadius(this.buttonHeight / 2)
      .backgroundBlurStyle(BlurStyle.Thin)
      .backgroundColor(Color.Transparent)
      .borderWidth(1)
      .borderColor(this.isPressed ? $r('app.color.primary') : $r('app.color.divider'))
    }
    .scale({ x: this.scaleValue, y: this.scaleValue })
    .animation({
      duration: 150,
      curve: curves.springMotion(0.5, 0.8)
    })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.isPressed = true
        this.scaleValue = 0.96
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.isPressed = false
        this.scaleValue = 1.0
      }
    })
    .onClick(() => {
      this.onTap()
    })
  }
}

// 玻璃拟态卡片组件
@Component
export struct NeumorphicCard {
  @Prop cardWidth: number = 280
  @Prop cardHeight: number = 180
  @Prop cornerRadius: number = 24
  @Prop isConvex: boolean = true  // true=凸起, false=凹陷
  @BuilderParam content?: () => void

  build() {
    Column() {
      if (this.content) {
        this.content()
      }
    }
    .width(this.cardWidth)
    .height(this.cardHeight)
    .borderRadius(this.cornerRadius)
    .backgroundBlurStyle(BlurStyle.Thin)
    .backgroundColor(Color.Transparent)
    .borderWidth(1)
    .borderColor($r('app.color.divider'))
  }
}

// 玻璃拟态圆形按钮
@Component
export struct NeumorphicCircleButton {
  @Prop btnSize: number = 60
  @Prop icon: string = '🐠'
  @Prop iconSize: number = 28
  onTap: () => void = () => {}
  @State private isPressed: boolean = false
  @State private scaleValue: number = 1.0

  build() {
    Column() {
      Text(this.icon)
        .fontSize(this.iconSize)
    }
    .width(this.btnSize)
    .height(this.btnSize)
    .justifyContent(FlexAlign.Center)
    .borderRadius(this.btnSize / 2)
    .backgroundBlurStyle(BlurStyle.Thin)
    .backgroundColor(Color.Transparent)
    .borderWidth(1)
    .borderColor(this.isPressed ? $r('app.color.primary') : $r('app.color.divider'))
    .scale({ x: this.scaleValue, y: this.scaleValue })
    .animation({
      duration: 150,
      curve: curves.springMotion(0.5, 0.8)
    })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.isPressed = true
        this.scaleValue = 0.92
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.isPressed = false
        this.scaleValue = 1.0
      }
    })
    .onClick(() => {
      this.onTap()
    })
  }
}

// 玻璃拟态输入框
@Component
export struct NeumorphicInput {
  @Prop placeholder: string = '请输入...'
  @Prop inputWidth: number = 260
  @Link value: string

  build() {
    TextInput({ placeholder: this.placeholder, text: this.value })
      .width(this.inputWidth)
      .height(48)
      .borderRadius(24)
      .backgroundBlurStyle(BlurStyle.Thin)
      .backgroundColor(Color.Transparent)
      .fontColor($r('app.color.text_primary'))
      .placeholderColor($r('app.color.text_secondary'))
      .padding({ left: 20, right: 20 })
      .borderWidth(1)
      .borderColor($r('app.color.divider'))
      .onChange((text: string) => {
        this.value = text
      })
  }
}

// 玻璃拟态开关
@Component
export struct NeumorphicToggle {
  @Link isOn: boolean
  @Prop trackWidth: number = 60
  @Prop trackHeight: number = 32

  build() {
    Row() {
      // 滑块
      Column()
        .width(this.trackHeight - 8)
        .height(this.trackHeight - 8)
        .borderRadius((this.trackHeight - 8) / 2)
        .backgroundColor(this.isOn ? $r('app.color.primary') : $r('app.color.text_tertiary'))
    }
    .width(this.trackWidth)
    .height(this.trackHeight)
    .borderRadius(this.trackHeight / 2)
    .backgroundBlurStyle(BlurStyle.Thin)
    .backgroundColor(Color.Transparent)
    .padding(4)
    .justifyContent(this.isOn ? FlexAlign.End : FlexAlign.Start)
    .borderWidth(1)
    .borderColor($r('app.color.divider'))
    .animation({
      duration: 200,
      curve: Curve.EaseInOut
    })
    .onClick(() => {
      this.isOn = !this.isOn
    })
  }
}
