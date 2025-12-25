/**
 * 动态流线背景效果组件
 * 包含：多层流线波浪 + 气泡上升效果
 * 营造深海水流的沉浸感
 * 
 * 性能优化版本：
 * - 降低更新频率
 * - 使用稳定的 key 避免重建
 * - 减少 blur 效果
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
  // 使用独立的位置状态数组，避免整体重建
  @State private bubblePositions: number[][] = []  // [[x, y], ...]
  @State private flowYOffsets: number[] = []

  private animationId: number = 0
  private lastTime: number = 0

  aboutToAppear(): void {
    if (!this.isActive) return
    this.initFlowLayers()
    for (let i = 0; i < this.bubbleCount; i++) {
      const bubble = new BubbleData(i)
      this.bubbles.push(bubble)
      this.bubblePositions.push([bubble.getCurrentX(), bubble.y])
    }
    this.lastTime = Date.now()
    this.startAnimation()
  }

  private initFlowLayers(): void {
    // 减少流线层数量，从6层减到3层
    this.flowLayers.push(new FlowLayerData(0, '#36e27b', 80, 35, 3))   // 底层主色
    this.flowLayers.push(new FlowLayerData(1, '#14b8a6', 60, 30, 4))   // 中层青色
    this.flowLayers.push(new FlowLayerData(2, '#36e27b', 40, 25, 3.5)) // 上层主色
    
    // 初始化位置数组
    for (let i = 0; i < this.flowLayers.length; i++) {
      this.flowYOffsets.push(this.flowLayers[i].getCurrentYOffset())
    }
  }

  aboutToDisappear(): void {
    this.stopAnimation()
  }

  private startAnimation(): void {
    const animate = () => {
      const now = Date.now()
      const deltaTime = now - this.lastTime
      this.lastTime = now

      // 更新流线层位置
      const newFlowYOffsets: number[] = []
      for (let i = 0; i < this.flowLayers.length; i++) {
        this.flowLayers[i].update(deltaTime)
        newFlowYOffsets.push(this.flowLayers[i].getCurrentYOffset())
      }
      this.flowYOffsets = newFlowYOffsets

      // 更新气泡位置
      const newPositions: number[][] = []
      for (let i = 0; i < this.bubbles.length; i++) {
        this.bubbles[i].update(deltaTime)
        newPositions.push([this.bubbles[i].getCurrentX(), this.bubbles[i].y])
      }
      this.bubblePositions = newPositions

      // 更新频率：65ms
      this.animationId = setTimeout(() => {
        animate()
      }, 65) as number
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
        // 流线层 - 使用稳定的 key
        ForEach(this.flowLayers, (flow: FlowLayerData, index: number) => {
          Row()
            .width('200%')
            .height(`${flow.height}%`)
            .backgroundColor(flow.color)
            .opacity(flow.baseOpacity)
            .blur(40)  // 降低模糊程度
            .position({
              x: '-25%',
              y: `${this.flowYOffsets[index] ?? flow.yOffset}%`
            })
            .rotate({ angle: -15 + flow.id * 2 })
        }, (flow: FlowLayerData) => `flow_${flow.id}`)  // 稳定的 key

        // 气泡层 - 简化渲染，使用稳定的 key
        ForEach(this.bubbles, (bubble: BubbleData, index: number) => {
          // 简化气泡：只用一个圆形 + 轻微模糊
          Circle()
            .width(bubble.size)
            .height(bubble.size)
            .fill('#36e27b')
            .opacity(bubble.opacity * 0.5)
            .blur(8)  // 轻微模糊
            .position({
              x: `${this.bubblePositions[index]?.[0] ?? bubble.x}%`,
              y: `${this.bubblePositions[index]?.[1] ?? bubble.y}%`
            })
        }, (bubble: BubbleData) => `bubble_${bubble.id}`)  // 稳定的 key
      }
      .width('100%')
      .height('100%')
      .clip(true)
      .hitTestBehavior(HitTestMode.None)
    }
  }
}
