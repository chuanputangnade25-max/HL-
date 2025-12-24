/**
 * 动态流线背景效果组件
 * 包含：多层流线波浪 + 气泡上升效果
 * 营造深海水流的沉浸感
 */

// 单个气泡数据
class BubbleData {
  id: number = 0
  x: number = 0
  y: number = 0
  size: number = 0
  speed: number = 0
  opacity: number = 0
  wobble: number = 0
  wobbleSpeed: number = 0
  wobbleOffset: number = 0

  constructor(id: number) {
    this.id = id
    this.reset(true)
  }

  reset(isInit: boolean = false): void {
    this.x = Math.random() * 100
    this.y = isInit ? Math.random() * 100 : 110
    this.size = 16 + Math.random() * 32
    this.speed = 0.04 + Math.random() * 0.06
    this.opacity = 0.12 + Math.random() * 0.18
    this.wobble = 1.5 + Math.random() * 2
    this.wobbleSpeed = 0.003 + Math.random() * 0.005
    this.wobbleOffset = Math.random() * Math.PI * 2
  }

  update(deltaTime: number): void {
    this.y -= this.speed * deltaTime * 0.05
    this.wobbleOffset += this.wobbleSpeed * deltaTime
    if (this.y < -10) {
      this.reset(false)
    }
  }

  getCurrentX(): number {
    return this.x + Math.sin(this.wobbleOffset) * this.wobble
  }
}

// 流线层数据
class FlowLayerData {
  id: number = 0
  yOffset: number = 0       // Y轴基础偏移 (%)
  amplitude: number = 0     // 波浪振幅
  frequency: number = 0     // 波浪频率
  phase: number = 0         // 相位偏移
  phaseSpeed: number = 0    // 相位变化速度（流动速度）
  color: string = ''        // 颜色
  baseOpacity: number = 0   // 基础透明度
  height: number = 0        // 流线高度

  constructor(id: number, color: string, yOffset: number, height: number, amplitude: number) {
    this.id = id
    this.color = color
    this.yOffset = yOffset
    this.height = height
    this.amplitude = amplitude
    this.frequency = 0.8 + Math.random() * 0.4
    this.phase = Math.random() * Math.PI * 2
    this.phaseSpeed = 0.0003 + Math.random() * 0.0002  // 缓慢流动
    this.baseOpacity = 0.06 + Math.random() * 0.04
  }

  update(deltaTime: number): void {
    this.phase += this.phaseSpeed * deltaTime
  }

  // 获取当前Y偏移（波浪效果）
  getCurrentYOffset(): number {
    return this.yOffset + Math.sin(this.phase) * this.amplitude
  }
}

@Component
export struct BubbleBackground {
  @Prop bubbleCount: number = 15
  @Prop isActive: boolean = true

  @State private bubbles: BubbleData[] = []
  @State private flowLayers: FlowLayerData[] = []
  @State private tick: number = 0

  private animationId: number = 0
  private lastTime: number = 0

  aboutToAppear(): void {
    if (!this.isActive) return
    this.initFlowLayers()
    for (let i = 0; i < this.bubbleCount; i++) {
      this.bubbles.push(new BubbleData(i))
    }
    this.lastTime = Date.now()
    this.startAnimation()
  }

  private initFlowLayers(): void {
    // 底部流线层 - 从下往上，颜色渐变
    this.flowLayers.push(new FlowLayerData(0, '#36e27b', 85, 35, 3))   // 最底层主色
    this.flowLayers.push(new FlowLayerData(1, '#14b8a6', 75, 30, 4))   // 青色层
    this.flowLayers.push(new FlowLayerData(2, '#36e27b', 65, 28, 3.5)) // 主色层
    this.flowLayers.push(new FlowLayerData(3, '#3b82f6', 55, 25, 4.5)) // 蓝色层
    this.flowLayers.push(new FlowLayerData(4, '#2dd4bf', 45, 22, 3))   // 青绿层
    this.flowLayers.push(new FlowLayerData(5, '#36e27b', 35, 20, 4))   // 主色层
  }

  aboutToDisappear(): void {
    this.stopAnimation()
  }

  private startAnimation(): void {
    const animate = () => {
      const now = Date.now()
      const deltaTime = now - this.lastTime
      this.lastTime = now

      for (let i = 0; i < this.flowLayers.length; i++) {
        this.flowLayers[i].update(deltaTime)
      }
      for (let i = 0; i < this.bubbles.length; i++) {
        this.bubbles[i].update(deltaTime)
      }
      this.tick++

      this.animationId = setTimeout(() => {
        animate()
      }, 50) as number
    }
    animate()
  }

  private stopAnimation(): void {
    if (this.animationId) {
      clearTimeout(this.animationId)
      this.animationId = 0
    }
  }

  build() {
    if (!this.isActive) {
      Column()
    } else {
      Stack() {
        // 流线层 - 斜向渐变条带
        ForEach(this.flowLayers, (flow: FlowLayerData) => {
          Row()
            .width('200%')
            .height(`${flow.height}%`)
            .backgroundColor(flow.color)
            .opacity(flow.baseOpacity)
            .blur(60)
            .position({
              x: '-25%',
              y: `${flow.getCurrentYOffset()}%`
            })
            .rotate({ angle: -15 + flow.id * 2 })
        }, (flow: FlowLayerData) => `flow_${flow.id}_${this.tick}`)

        // 气泡层
        ForEach(this.bubbles, (bubble: BubbleData) => {
          Stack() {
            Circle()
              .width(bubble.size * 1.3)
              .height(bubble.size * 1.3)
              .fill('#36e27b')
              .opacity(bubble.opacity * 0.3)
              .blur(bubble.size / 4)
            Circle()
              .width(bubble.size)
              .height(bubble.size)
              .fill('#36e27b')
              .opacity(bubble.opacity * 0.6)
            Circle()
              .width(bubble.size * 0.3)
              .height(bubble.size * 0.3)
              .fill('#36e27b')
              .opacity(bubble.opacity * 0.9)
              .position({ x: bubble.size * 0.2, y: bubble.size * 0.15 })
          }
          .width(bubble.size * 1.3)
          .height(bubble.size * 1.3)
          .opacity(1 - Math.max(0, (10 - bubble.y) / 15))
          .position({
            x: `${bubble.getCurrentX()}%`,
            y: `${bubble.y}%`
          })
        }, (bubble: BubbleData) => `bubble_${bubble.id}_${this.tick}`)
      }
      .width('100%')
      .height('100%')
      .clip(true)
      .hitTestBehavior(HitTestMode.None)
    }
  }
}
