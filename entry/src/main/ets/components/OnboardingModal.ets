// 新手引导弹窗组件
@Component
export struct OnboardingModal {
  @Link visible: boolean

  build() {
    if (this.visible) {
      Column() {
        // 遮罩层
        Column() {
          // 弹窗内容
          Column() {
            Text('🐠')
              .fontSize(48)
              .margin({ bottom: 16 })

            Text('欢迎使用养鱼宝')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
              .margin({ bottom: 8 })

            Text('轻松管理您的水族箱')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .margin({ bottom: 24 })

            Button('开始使用')
              .width('80%')
              .height(48)
              .backgroundColor($r('app.color.primary'))
              .fontColor(Color.White)
              .fontWeight(FontWeight.Bold)
              .borderRadius(24)
              .onClick(() => {
                this.visible = false
              })
          }
          .width('85%')
          .padding(32)
          .backgroundColor($r('app.color.surface'))
          .borderRadius(24)
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#00000080')
      }
      .width('100%')
      .height('100%')
      .position({ x: 0, y: 0 })
    }
  }
}
