// 欢迎页 - 启动动画（带动态背景）
import { router } from '@kit.ArkUI'

const TAG = '[SplashPage]'

// 欢迎页气泡数据
class SplashBubble {
  id: number = 0
  x: number = 0
  y: number = 0
  size: number = 0
  speed: number = 0
  opacity: number = 0
  wobbleOffset: number = 0

  constructor(id: number) {
    this.id = id
    this.x = Math.random() * 100
    this.y = 100 + Math.random() * 20
    this.size = 20 + Math.random() * 40
    this.speed = 0.08 + Math.random() * 0.12
    this.opacity = 0.15 + Math.random() * 0.2
    this.wobbleOffset = Math.random() * Math.PI * 2
  }

  update(deltaTime: number): void {
    this.y -= this.speed * deltaTime * 0.05
    this.wobbleOffset += 0.004 * deltaTime
  }

  getCurrentX(): number {
    return this.x + Math.sin(this.wobbleOffset) * 2
  }
}

// 流线层数据
class SplashFlowLayer {
  id: number = 0
  yOffset: number = 0
  phase: number = 0
  color: string = ''
  opacity: number = 0
  height: number = 0

  constructor(id: number, color: string, yOffset: number, height: number, opacity: number) {
    this.id = id
    this.color = color
    this.yOffset = yOffset
    this.height = height
    this.opacity = opacity
    this.phase = Math.random() * Math.PI * 2
  }

  update(deltaTime: number): void {
    this.phase += 0.0004 * deltaTime
  }

  getCurrentY(): number {
    return this.yOffset + Math.sin(this.phase) * 4
  }
}

@Entry
@Component
struct SplashPage {
  // 动画状态变量
  @State logoScale: number = 0.5
  @State logoOpacity: number = 0
  @State logoOffsetY: number = 60
  @State textOpacity: number = 0
  @State textOffsetY: number = 30
  @State skipButtonOpacity: number = 0
  // 背景动画
  @State bubbles: SplashBubble[] = []
  @State flowLayers: SplashFlowLayer[] = []
  @State tick: number = 0
  @State bgOpacity: number = 0

  private navigationTimer: number = -1
  private animationId: number = 0
  private lastTime: number = 0

  aboutToAppear(): void {
    this.initBackground()
    this.lastTime = Date.now()
    this.startBackgroundAnimation()
  }

  private initBackground(): void {
    // 初始化流线层
    this.flowLayers.push(new SplashFlowLayer(0, '#36e27b', 80, 40, 0.08))
    this.flowLayers.push(new SplashFlowLayer(1, '#14b8a6', 65, 35, 0.06))
    this.flowLayers.push(new SplashFlowLayer(2, '#3b82f6', 50, 30, 0.05))
    this.flowLayers.push(new SplashFlowLayer(3, '#36e27b', 35, 28, 0.04))

    // 初始化气泡
    for (let i = 0; i < 12; i++) {
      this.bubbles.push(new SplashBubble(i))
    }
  }

  private startBackgroundAnimation(): void {
    const animate = (): void => {
      const now = Date.now()
      const deltaTime = now - this.lastTime
      this.lastTime = now

      for (let i = 0; i < this.flowLayers.length; i++) {
        this.flowLayers[i].update(deltaTime)
      }
      for (let i = 0; i < this.bubbles.length; i++) {
        this.bubbles[i].update(deltaTime)
        if (this.bubbles[i].y < -15) {
          this.bubbles[i] = new SplashBubble(i)
        }
      }
      this.tick++

      this.animationId = setTimeout((): void => animate(), 50) as number
    }
    animate()
  }

  private startAnimation(): void {
    // 背景淡入
    animateTo({ duration: 800, curve: Curve.EaseOut }, () => {
      this.bgOpacity = 1
    })

    // 跳过按钮淡入
    animateTo({ duration: 300, curve: Curve.EaseOut }, () => {
      this.skipButtonOpacity = 1
    })

    // Logo 动画
    animateTo({
      duration: 1200,
      curve: Curve.EaseOut
    }, () => {
      this.logoScale = 1
      this.logoOpacity = 1
      this.logoOffsetY = 0
    })

    // 文字动画
    setTimeout(() => {
      animateTo({
        duration: 800,
        curve: Curve.EaseOut
      }, () => {
        this.textOpacity = 1
        this.textOffsetY = 0
      })
    }, 600)

    // 跳转到主页
    this.navigationTimer = setTimeout(() => {
      this.navigateToMain()
    }, 4000)
  }

  private navigateToMain() {
    if (this.navigationTimer !== -1) {
      clearTimeout(this.navigationTimer)
      this.navigationTimer = -1
    }
    if (this.animationId) {
      clearTimeout(this.animationId)
      this.animationId = 0
    }
    router.replaceUrl({ url: 'pages/Index' })
  }

  private onSkipClick() {
    this.navigateToMain()
  }

  aboutToDisappear() {
    if (this.navigationTimer !== -1) {
      clearTimeout(this.navigationTimer)
    }
    if (this.animationId) {
      clearTimeout(this.animationId)
    }
  }

  build() {
    Stack() {
      // 背景色
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor($r('app.color.background'))

      // 动态流线层
      Stack() {
        ForEach(this.flowLayers, (flow: SplashFlowLayer) => {
          Row()
            .width('220%')
            .height(`${flow.height}%`)
            .backgroundColor(flow.color)
            .opacity(flow.opacity)
            .blur(80)
            .position({ x: '-30%', y: `${flow.getCurrentY()}%` })
            .rotate({ angle: -12 + flow.id * 3 })
        }, (flow: SplashFlowLayer) => `flow_${flow.id}_${this.tick}`)

        // 气泡层
        ForEach(this.bubbles, (bubble: SplashBubble) => {
          Stack() {
            Circle()
              .width(bubble.size * 1.2)
              .height(bubble.size * 1.2)
              .fill('#36e27b')
              .opacity(bubble.opacity * 0.4)
              .blur(bubble.size / 3)
            Circle()
              .width(bubble.size)
              .height(bubble.size)
              .fill('#36e27b')
              .opacity(bubble.opacity * 0.7)
            Circle()
              .width(bubble.size * 0.25)
              .height(bubble.size * 0.25)
              .fill('#36e27b')
              .opacity(bubble.opacity)
              .position({ x: bubble.size * 0.2, y: bubble.size * 0.15 })
          }
          .position({ x: `${bubble.getCurrentX()}%`, y: `${bubble.y}%` })
        }, (bubble: SplashBubble) => `bubble_${bubble.id}_${this.tick}`)
      }
      .width('100%')
      .height('100%')
      .opacity(this.bgOpacity)
      .clip(true)

      // 中心光晕
      Column()
        .width('100%')
        .height('100%')
        .radialGradient({
          center: ['50%', '42%'],
          radius: '50%',
          colors: [
            ['#36e27b15', 0.0],
            ['#36e27b08', 0.4],
            ['#00000000', 1.0]
          ]
        })
        .opacity(this.bgOpacity)

      // Logo 和文字
      Column() {
        Stack() {
          Column()
            .width(120)
            .height(120)
            .backgroundColor($r('app.color.surface'))
            .borderRadius('25%')
            .shadow({ radius: 24, color: '#36e27b30', offsetY: 8 })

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

        Text('养鱼宝')
          .fontSize(32)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .margin({ top: 24 })
          .opacity(this.textOpacity)
          .translate({ y: this.textOffsetY })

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

      // 跳过按钮
      Row() {
        Text('跳过')
          .fontSize(12)
          .fontColor($r('app.color.text_primary'))
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .backgroundColor('#36e27b30')
          .borderRadius(16)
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
      setTimeout(() => this.startAnimation(), 100)
    })
  }
}
