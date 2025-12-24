// 欢迎页 - 启动动画
import { router } from '@kit.ArkUI'

const TAG = '[SplashPage]'

@Entry
@Component
struct SplashPage {
  // 动画状态变量
  @State logoScale: number = 0.6
  @State logoOpacity: number = 0
  @State logoOffsetY: number = 80
  @State textOpacity: number = 0
  @State textOffsetY: number = 40
  // 跳过按钮状态
  @State skipCountdown: number = 3
  @State skipButtonOpacity: number = 0
  @State canSkip: boolean = false
  private countdownTimer: number = -1
  private navigationTimer: number = -1

  private startAnimation() {
    console.info(`${TAG} 开始执行动画`)
    console.info(`${TAG} 动画前状态: logoScale=${this.logoScale}, logoOpacity=${this.logoOpacity}, logoOffsetY=${this.logoOffsetY}`)

    // 显示跳过按钮（淡入）
    animateTo({
      duration: 300,
      curve: Curve.EaseOut
    }, () => {
      this.skipButtonOpacity = 1
    })

    // 启动倒计时
    this.countdownTimer = setInterval(() => {
      this.skipCountdown--
      if (this.skipCountdown <= 0) {
        this.canSkip = true
        clearInterval(this.countdownTimer)
        this.countdownTimer = -1
      }
    }, 1000)

    // Logo 缩放 + 淡入 + 上移动画
    animateTo({
      duration: 1800,
      curve: Curve.EaseOut,
      onFinish: () => {
        console.info(`${TAG} Logo动画完成: logoScale=${this.logoScale}, logoOpacity=${this.logoOpacity}, logoOffsetY=${this.logoOffsetY}`)
      }
    }, () => {
      this.logoScale = 1
      this.logoOpacity = 1
      this.logoOffsetY = 0
    })

    // 文字动画 - 延迟执行
    setTimeout(() => {
      console.info(`${TAG} 开始文字动画`)
      animateTo({
        duration: 1200,
        curve: Curve.EaseOut,
        onFinish: () => {
          console.info(`${TAG} 文字动画完成: textOpacity=${this.textOpacity}, textOffsetY=${this.textOffsetY}`)
        }
      }, () => {
        this.textOpacity = 1
        this.textOffsetY = 0
      })
    }, 1000)

    // 跳转到主页
    this.navigationTimer = setTimeout(() => {
      console.info(`${TAG} 准备跳转到主页`)
      this.navigateToMain()
    }, 4000)
  }

  // 跳转到主页
  private navigateToMain() {
    // 清理定时器
    if (this.countdownTimer !== -1) {
      clearInterval(this.countdownTimer)
      this.countdownTimer = -1
    }
    if (this.navigationTimer !== -1) {
      clearTimeout(this.navigationTimer)
      this.navigationTimer = -1
    }
    router.replaceUrl({ url: 'pages/Index' })
  }

  // 跳过按钮点击
  private onSkipClick() {
    if (this.canSkip) {
      console.info(`${TAG} 用户点击跳过`)
      this.navigateToMain()
    }
  }

  aboutToDisappear() {
    // 清理定时器
    if (this.countdownTimer !== -1) {
      clearInterval(this.countdownTimer)
    }
    if (this.navigationTimer !== -1) {
      clearTimeout(this.navigationTimer)
    }
  }

  build() {
    Stack() {
      // 背景
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor($r('app.color.background'))

      // 蒙版遮罩 - 从中心向外渐变
      Column()
        .width('100%')
        .height('100%')
        .radialGradient({
          center: ['50%', '45%'],
          radius: '60%',
          colors: [
            ['#00000000', 0.0],
            ['#00000020', 0.6],
            ['#00000040', 1.0]
          ]
        })

      // 内容
      Column() {
        // Logo 图标 - 添加圆角25%
        Stack() {
          Column()
            .width(120)
            .height(120)
            .backgroundColor($r('app.color.surface'))
            .borderRadius('25%')
            .shadow({ radius: 20, color: '#00000030', offsetY: 8 })

          Image($r('app.media.foreground'))
            .width(120)
            .height(120)
            .objectFit(ImageFit.Contain)
            .borderRadius('25%')
            .clip(true)
        }
        .scale({ x: this.logoScale, y: this.logoScale })
        .opacity(this.logoOpacity)
        .translate({ y: this.logoOffsetY })

        // 应用名称
        Text('养鱼宝')
          .fontSize(32)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .margin({ top: 24 })
          .opacity(this.textOpacity)
          .translate({ y: this.textOffsetY })

        // 副标题
        Text('智能养鱼助手')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 8 })
          .opacity(this.textOpacity)
          .translate({ y: this.textOffsetY })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)

      // 跳过按钮 - 右上角
      Row() {
        Text(this.canSkip ? '跳过' : `${this.skipCountdown}s 跳过`)
          .fontSize(12)
          .fontColor(this.canSkip ? $r('app.color.text_primary') : $r('app.color.text_secondary'))
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .backgroundColor(this.canSkip ? '#36e27b30' : '#ffffff10')
          .borderRadius(16)
          .border({ width: 1, color: this.canSkip ? '#36e27b50' : '#ffffff20' })
      }
      .position({ x: '100%', y: 0 })
      .translate({ x: -80 })
      .margin({ top: 56 })
      .opacity(this.skipButtonOpacity)
      .onClick(() => this.onSkipClick())
    }
    .width('100%')
    .height('100%')
    .onAppear(() => {
      // 页面渲染完成后启动动画
      console.info(`${TAG} 页面 onAppear 触发`)
      setTimeout(() => {
        console.info(`${TAG} setTimeout 回调执行，准备启动动画`)
        this.startAnimation()
      }, 100)
    })
  }
}
