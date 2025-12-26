// AI智能体气泡按钮组件
// 模拟透明水晶气泡效果，带有高光、呼吸动画和点击反馈

import { curves } from '@kit.ArkUI'

@Component
export struct AIBubbleButton {
  // 按钮尺寸
  @Prop buttonSize: number = 64
  // 点击回调
  onTap: () => void = () => {}
  // 防抖间隔（毫秒）
  @Prop debounceDelay: number = 300
  // 动画状态
  @State private scale: number = 1.0
  @State private breathScale: number = 1.0
  @State private highlightOpacity: number = 0.8
  @State private glowOpacity: number = 0.3
  @State private rotateAngle: number = 0
  // 定时器
  private breathTimerId: number = -1
  private glowTimerId: number = -1
  // 防抖状态
  private lastClickTime: number = 0

  aboutToAppear(): void {
    this.startBreathAnimation()
    this.startGlowAnimation()
  }

  aboutToDisappear(): void {
    this.stopAnimations()
  }

  // 呼吸动画 - 模拟气泡轻微浮动
  private startBreathAnimation(): void {
    this.breathTimerId = setInterval(() => {
      animateTo({
        duration: 2000,
        curve: Curve.EaseInOut
      }, () => {
        this.breathScale = 1.03
      })
      setTimeout(() => {
        animateTo({
          duration: 2000,
          curve: Curve.EaseInOut
        }, () => {
          this.breathScale = 0.97
        })
      }, 2000)
    }, 4000)
  }

  // 光晕动画 - 模拟光线折射
  private startGlowAnimation(): void {
    this.glowTimerId = setInterval(() => {
      animateTo({
        duration: 1500,
        curve: Curve.EaseInOut
      }, () => {
        this.glowOpacity = 0.5
        this.highlightOpacity = 1.0
      })
      setTimeout(() => {
        animateTo({
          duration: 1500,
          curve: Curve.EaseInOut
        }, () => {
          this.glowOpacity = 0.3
          this.highlightOpacity = 0.8
        })
      }, 1500)
    }, 3000)
  }

  private stopAnimations(): void {
    if (this.breathTimerId !== -1) {
      clearInterval(this.breathTimerId)
      this.breathTimerId = -1
    }
    if (this.glowTimerId !== -1) {
      clearInterval(this.glowTimerId)
      this.glowTimerId = -1
    }
  }

  build() {
    Stack() {
      // 第1层：外发光效果
      Circle()
        .width(this.buttonSize + 20)
        .height(this.buttonSize + 20)
        .fill(Color.Transparent)
        .radialGradient({
          center: ['50%', '50%'],
          radius: this.buttonSize / 2 + 10,
          colors: [
            ['#36e27b40', 0],
            ['#36e27b20', 0.5],
            ['#36e27b00', 1]
          ]
        })
        .opacity(this.glowOpacity)

      // 第2层：气泡主体 - 渐变背景
      Circle()
        .width(this.buttonSize)
        .height(this.buttonSize)
        .fill(Color.Transparent)
        .linearGradient({
          angle: 135,
          colors: [
            ['#e8f5fc', 0],      // 浅蓝白色顶部
            ['#d4eaf7', 0.3],    // 淡蓝色
            ['#c5e4f5', 0.6],    // 更深的淡蓝
            ['#b8dff3', 1]       // 底部稍深
          ]
        })
        .opacity(0.85)

      // 第3层：边缘彩虹折射效果
      Circle()
        .width(this.buttonSize)
        .height(this.buttonSize)
        .fill(Color.Transparent)
        .border({
          width: 2,
          color: Color.Transparent
        })
        .linearGradient({
          angle: this.rotateAngle,
          colors: [
            ['#ff9a9e20', 0],     // 粉红
            ['#fecfef20', 0.2],   // 浅粉
            ['#a8edea20', 0.4],   // 青色
            ['#fed6e320', 0.6],   // 桃色
            ['#d299c220', 0.8],   // 紫色
            ['#fef9d720', 1]      // 黄色
          ]
        })
        .opacity(0.4)

      // 第4层：玻璃质感边框
      Circle()
        .width(this.buttonSize)
        .height(this.buttonSize)
        .fill(Color.Transparent)
        .border({
          width: 1.5,
          color: '#ffffff60'
        })
        .shadow({
          radius: 8,
          color: '#00000015',
          offsetX: 2,
          offsetY: 4
        })

      // 第5层：左上角主高光
      Ellipse()
        .width(this.buttonSize * 0.35)
        .height(this.buttonSize * 0.2)
        .fill(Color.White)
        .opacity(this.highlightOpacity)
        .position({
          x: this.buttonSize * 0.15,
          y: this.buttonSize * 0.12
        })
        .rotate({ angle: -30 })
        .blur(2)

      // 第6层：次高光点
      Circle()
        .width(this.buttonSize * 0.08)
        .height(this.buttonSize * 0.08)
        .fill(Color.White)
        .opacity(0.6)
        .position({
          x: this.buttonSize * 0.55,
          y: this.buttonSize * 0.18
        })

      // 第7层：底部反光
      Ellipse()
        .width(this.buttonSize * 0.5)
        .height(this.buttonSize * 0.15)
        .fill(Color.Transparent)
        .linearGradient({
          angle: 0,
          colors: [
            ['#ffffff00', 0],
            ['#ffffff30', 0.5],
            ['#ffffff00', 1]
          ]
        })
        .position({
          x: this.buttonSize * 0.25,
          y: this.buttonSize * 0.75
        })

      // 第8层：AI图标
      Column() {
        Text('🤖')
          .fontSize(this.buttonSize * 0.4)
      }
      .width(this.buttonSize)
      .height(this.buttonSize)
      .justifyContent(FlexAlign.Center)
    }
    .width(this.buttonSize + 20)
    .height(this.buttonSize + 20)
    .scale({
      x: this.scale * this.breathScale,
      y: this.scale * this.breathScale
    })
    .animation({
      duration: 150,
      curve: curves.springMotion(0.4, 0.8)
    })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.scale = 0.9
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.scale = 1.0
      }
    })
    .onClick(() => {
      const now = Date.now()
      if (now - this.lastClickTime >= this.debounceDelay) {
        this.lastClickTime = now
        this.onTap()
      }
    })
  }
}

// 深色主题版本 - 适配养鱼宝深色背景
@Component
export struct AIBubbleButtonDark {
  @Prop buttonSize: number = 64
  onTap: () => void = () => {}
  // 防抖间隔（毫秒）
  @Prop debounceDelay: number = 300
  @State private scale: number = 1.0
  @State private breathScale: number = 1.0
  @State private pulseOpacity: number = 0.4
  private breathTimerId: number = -1
  private pulseTimerId: number = -1
  // 防抖状态
  private lastClickTime: number = 0

  aboutToAppear(): void {
    this.startBreathAnimation()
    this.startPulseAnimation()
  }

  aboutToDisappear(): void {
    this.stopAnimations()
  }

  private startBreathAnimation(): void {
    this.breathTimerId = setInterval(() => {
      animateTo({ duration: 2000, curve: Curve.EaseInOut }, () => {
        this.breathScale = 1.05
      })
      setTimeout(() => {
        animateTo({ duration: 2000, curve: Curve.EaseInOut }, () => {
          this.breathScale = 0.95
        })
      }, 2000)
    }, 4000)
  }

  private startPulseAnimation(): void {
    this.pulseTimerId = setInterval(() => {
      animateTo({ duration: 1000, curve: Curve.EaseOut }, () => {
        this.pulseOpacity = 0.6
      })
      setTimeout(() => {
        animateTo({ duration: 1000, curve: Curve.EaseIn }, () => {
          this.pulseOpacity = 0.3
        })
      }, 1000)
    }, 2000)
  }

  private stopAnimations(): void {
    if (this.breathTimerId !== -1) {
      clearInterval(this.breathTimerId)
    }
    if (this.pulseTimerId !== -1) {
      clearInterval(this.pulseTimerId)
    }
  }

  build() {
    Stack() {
      // 外发光 - 主色调绿色
      Circle()
        .width(this.buttonSize + 24)
        .height(this.buttonSize + 24)
        .fill(Color.Transparent)
        .radialGradient({
          center: ['50%', '50%'],
          radius: this.buttonSize / 2 + 12,
          colors: [
            ['#36e27b50', 0],
            ['#36e27b30', 0.4],
            ['#36e27b00', 1]
          ]
        })
        .opacity(this.pulseOpacity)

      // 气泡主体 - 深色玻璃质感
      Circle()
        .width(this.buttonSize)
        .height(this.buttonSize)
        .fill(Color.Transparent)
        .linearGradient({
          angle: 145,
          colors: [
            ['#2a4a3a', 0],       // 深绿色顶部
            ['#1e3a2c', 0.4],     // 中间
            ['#162e22', 0.7],     // 底部更深
            ['#112117', 1]        // 最深
          ]
        })
        .opacity(0.9)

      // 玻璃边框
      Circle()
        .width(this.buttonSize)
        .height(this.buttonSize)
        .fill(Color.Transparent)
        .border({
          width: 1.5,
          color: '#36e27b40'
        })
        .shadow({
          radius: 12,
          color: '#36e27b30',
          offsetX: 0,
          offsetY: 0
        })

      // 高光
      Ellipse()
        .width(this.buttonSize * 0.3)
        .height(this.buttonSize * 0.15)
        .fill('#36e27b')
        .opacity(0.4)
        .position({
          x: this.buttonSize * 0.18,
          y: this.buttonSize * 0.15
        })
        .rotate({ angle: -25 })
        .blur(3)

      // 次高光
      Circle()
        .width(this.buttonSize * 0.06)
        .height(this.buttonSize * 0.06)
        .fill('#36e27b')
        .opacity(0.5)
        .position({
          x: this.buttonSize * 0.6,
          y: this.buttonSize * 0.2
        })

      // AI图标
      Column() {
        Text('🤖')
          .fontSize(this.buttonSize * 0.38)
      }
      .width(this.buttonSize)
      .height(this.buttonSize)
      .justifyContent(FlexAlign.Center)
    }
    .width(this.buttonSize + 24)
    .height(this.buttonSize + 24)
    .scale({
      x: this.scale * this.breathScale,
      y: this.scale * this.breathScale
    })
    .animation({
      duration: 150,
      curve: curves.springMotion(0.4, 0.8)
    })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.scale = 0.88
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.scale = 1.0
      }
    })
    .onClick(() => {
      const now = Date.now()
      if (now - this.lastClickTime >= this.debounceDelay) {
        this.lastClickTime = now
        this.onTap()
      }
    })
  }
}
