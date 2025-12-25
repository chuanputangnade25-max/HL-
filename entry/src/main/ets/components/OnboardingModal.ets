// 新手引导弹窗组件
@Component
export struct OnboardingModal {
  @Prop visible: boolean = false

  build() {
    if (this.visible) {
      Column() {
        // 占位 - 新手引导内容
      }
      .width('100%')
      .height('100%')
      .backgroundColor(Color.Transparent)
    }
  }
}
