# HarmonyOS 成就系统Toast提示如何实现？全局通知组件指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要实现成就达成时的全局提示
- 不清楚如何在任意页面显示Toast
- 希望了解带动画的通知组件实现

## 期望获取的帮助

希望了解HarmonyOS全局Toast通知的实现方法，提升用户成就感

---

## 解决方案

### 1. 成就监听器模式

arkts
// 成就定义
export interface AchievementDefinition {
  id: string
  title: string
  description: string
  icon: string
  type: string
}

// 成就存储类
class AchievementStoreClass {
  private listeners: ((definition: AchievementDefinition) => void)[] = []

  // 添加监听器
  addAchievementListener(listener: (definition: AchievementDefinition) => void): void {
    if (!this.listeners.includes(listener)) {
      this.listeners.push(listener)
    }
  }

  // 移除监听器
  removeAchievementListener(listener: (definition: AchievementDefinition) => void): void {
    const index = this.listeners.indexOf(listener)
    if (index !== -1) {
      this.listeners.splice(index, 1)
    }
  }

  // 触发成就达成
  triggerAchievement(definition: AchievementDefinition): void {
    for (const listener of this.listeners) {
      try {
        listener(definition)
      } catch (err) {
        console.error('Achievement listener error:', err)
      }
    }
  }
}

export const achievementStore = new AchievementStoreClass()
```

### 2. 主页面注册监听

arkts
import { curves } from '@kit.ArkUI'

@Entry
@Component
struct Index {
  @State showAchievementToast: boolean = false
  @State achievementToShow: AchievementDefinition | null = null
  @State toastProgress: number = 0

  private achievementListener = (definition: AchievementDefinition) => {
    this.showAchievementNotification(definition)
  }

  aboutToAppear(): void {
    achievementStore.addAchievementListener(this.achievementListener)
  }

  aboutToDisappear(): void {
    achievementStore.removeAchievementListener(this.achievementListener)
  }

  // 显示成就提示
  private showAchievementNotification(definition: AchievementDefinition): void {
    this.achievementToShow = definition
    this.showAchievementToast = true
    this.toastProgress = 0

    // 弹出动画
    setTimeout(() => {
      animateTo({
        duration: 500,
        curve: curves.springMotion(0.4, 0.65)
      }, () => {
        this.toastProgress = 1
      })
    }, 50)

    // 3.5秒后自动收回
    setTimeout(() => {
      this.hideAchievementToast()
    }, 3500)
  }

  // 隐藏成就提示
  private hideAchievementToast(): void {
    animateTo({
      duration: 300,
      curve: curves.cubicBezierCurve(0.4, 0, 1, 1)
    }, () => {
      this.toastProgress = 0
    })

    setTimeout(() => {
      this.showAchievementToast = false
      this.achievementToShow = null
    }, 300)
  }

  build() {
    Stack() {
      // 页面内容...

      // 成就提示 - 最高层级
      if (this.showAchievementToast && this.achievementToShow) {
        this.AchievementCapsuleToast()
      }
    }
  }

  @Builder
  AchievementCapsuleToast() {
    if (this.achievementToShow) {
      Column() {
        Row() {
          // 成就图标
          Text(this.achievementToShow.icon)
            .fontSize(24)
            .width(44)
            .height(44)
            .textAlign(TextAlign.Center)
            .backgroundColor('#36e27b20')
            .borderRadius(22)

          // 文字内容
          Column() {
            Row() {
              Text('🎉')
                .fontSize(14)
              Text('成就达成')
                .fontSize(13)
                .fontColor($r('app.color.primary'))
                .fontWeight(FontWeight.Bold)
                .margin({ left: 4 })
            }

            Text(this.achievementToShow.title)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
              .margin({ top: 4 })
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 12 })
          .layoutWeight(1)
        }
        .width('90%')
        .padding({ left: 16, right: 16, top: 14, bottom: 14 })
        .backgroundColor($r('app.color.surface'))
        .borderRadius(20)
        .borderWidth(1.5)
        .borderColor($r('app.color.primary'))
        .shadow({
          radius: 20 * this.toastProgress,
          color: '#36e27b40',
          offsetY: 8 * this.toastProgress
        })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
      .position({ top: 56 })
      .zIndex(99999)
      .hitTestBehavior(HitTestMode.Transparent)
      .opacity(this.toastProgress)
      .scale({
        x: 0.3 + this.toastProgress * 0.7,
        y: 0.3 + this.toastProgress * 0.7
      })
      .translate({ y: -80 + this.toastProgress * 80 })
      .onClick(() => this.hideAchievementToast())
    }
  }
}
```

### 3. 触发成就示例

arkts
// 在任意页面触发成就
achievementStore.triggerAchievement({
  id: 'first_fish',
  title: '初次养鱼',
  description: '添加了第一条鱼',
  icon: '🐠',
  type: 'milestone'
})
```

### 4. 动画参数说明

| 动画阶段 | 时长 | 曲线 | 效果 |
|----------|------|------|------|
| 弹出 | 500ms | springMotion(0.4, 0.65) | 缩放+位移+淡入 |
| 收回 | 300ms | cubicBezier(0.4, 0, 1, 1) | 缩放+位移+淡出 |
| 自动隐藏 | 3500ms | - | 延迟后触发收回 |

### 5. 样式要点

| 属性 | 值 | 说明 |
|------|-----|------|
| position | top: 56 | 距顶部位置 |
| zIndex | 99999 | 最高层级 |
| borderRadius | 20 | 胶囊圆角 |
| borderWidth | 1.5 | 边框强调 |
| shadow | 动态 | 随进度变化 |

---

**关键点：** 监听器模式实现全局通知，springMotion曲线实现弹性效果，toastProgress控制多属性联动动画
