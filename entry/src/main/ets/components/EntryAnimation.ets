/**
 * 入场动画组件
 * 提供多种入场动画效果，可在各页面复用
 *
 * 使用方法：
 * 1. 导入组件: import { EntryAnimationWrapper, EntryAnimationType } from '../components/EntryAnimation'
 * 2. 包裹需要动画的内容:
 *    EntryAnimationWrapper({
 *      index: 0,  // 动画顺序索引，用于计算延迟
 *      type: EntryAnimationType.FADE_SCALE,  // 动画类型
 *      content: () => { this.YourContent() }
 *    })
 */

// 动画类型枚举
export enum EntryAnimationType {
  FADE_SCALE = 'fadeScale',      // 淡入+缩放（首页今日面板）
  FADE_SLIDE_UP = 'fadeSlideUp', // 淡入+上滑（首页工具箱、鱼缸、动态）
  FADE_SLIDE_LEFT = 'fadeSlideLeft',  // 淡入+左滑
  FADE_SLIDE_RIGHT = 'fadeSlideRight', // 淡入+右滑
  SCALE_BOUNCE = 'scaleBounce',  // 缩放弹跳
  FADE_ONLY = 'fadeOnly'         // 仅淡入
}

// 动画配置
interface AnimationConfig {
  duration: number
  delay: number
  curve: Curve
}

// 默认动画配置
const DEFAULT_CONFIG: AnimationConfig = {
  duration: 500,
  delay: 100,
  curve: Curve.EaseOut
}

@Component
export struct EntryAnimationWrapper {
  // 动画顺序索引（用于计算延迟）
  @Prop index: number = 0
  // 动画类型
  @Prop type: EntryAnimationType = EntryAnimationType.FADE_SLIDE_UP
  // 动画时长（毫秒）
  @Prop duration: number = 500
  // 基础延迟（毫秒）
  @Prop baseDelay: number = 0
  // 每项延迟增量（毫秒）
  @Prop delayIncrement: number = 100
  // 内容构建器
  @BuilderParam content: () => void

  // 获取动画效果
  private getTransitionEffect(): TransitionEffect {
    const delay = this.baseDelay + this.index * this.delayIncrement
    const animConfig = { duration: this.duration, curve: Curve.EaseOut, delay: delay }

    switch (this.type) {
      case EntryAnimationType.FADE_SCALE:
        return TransitionEffect.OPACITY
          .combine(TransitionEffect.scale({ x: 0.98, y: 0.98 }))
          .animation(animConfig)

      case EntryAnimationType.FADE_SLIDE_UP:
        return TransitionEffect.OPACITY
          .combine(TransitionEffect.translate({ y: 20 + this.index * 10 }))
          .animation(animConfig)

      case EntryAnimationType.FADE_SLIDE_LEFT:
        return TransitionEffect.OPACITY
          .combine(TransitionEffect.translate({ x: 30 }))
          .animation(animConfig)

      case EntryAnimationType.FADE_SLIDE_RIGHT:
        return TransitionEffect.OPACITY
          .combine(TransitionEffect.translate({ x: -30 }))
          .animation(animConfig)

      case EntryAnimationType.SCALE_BOUNCE:
        return TransitionEffect.OPACITY
          .combine(TransitionEffect.scale({ x: 0.8, y: 0.8 }))
          .animation({ duration: this.duration, curve: Curve.Friction, delay: delay })

      case EntryAnimationType.FADE_ONLY:
      default:
        return TransitionEffect.OPACITY.animation(animConfig)
    }
  }

  build() {
    Column() {
      this.content()
    }
    .transition(this.getTransitionEffect())
  }
}

/**
 * 列表项入场动画包装器
 * 专门用于 ForEach 列表项的入场动画
 */
@Component
export struct ListItemEntryAnimation {
  @Prop index: number = 0
  @Prop duration: number = 300
  @Prop delayIncrement: number = 30
  @BuilderParam content: () => void

  build() {
    Column() {
      this.content()
    }
    .transition(
      TransitionEffect.OPACITY
        .combine(TransitionEffect.scale({ x: 0.95, y: 0.95 }))
        .animation({
          duration: this.duration,
          curve: Curve.Friction,
          delay: this.delayIncrement * this.index
        })
    )
  }
}
