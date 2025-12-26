# HarmonyOS Progress进度条如何自定义样式？进度展示控件指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要展示任务完成进度
- 系统默认进度条样式不满足设计需求
- 希望了解Progress的自定义方法

## 期望获取的帮助

希望了解HarmonyOS Progress组件的自定义方法，实现个性化进度展示

---

## 解决方案

### 1. 线性进度条

arkts
@Entry
@Component
struct LinearProgressDemo {
  @State progress: number = 60

  build() {
    Column({ space: 16 }) {
      Text(`完成进度: ${this.progress}%`)
        .fontSize(16)

      Progress({ value: this.progress, total: 100, type: ProgressType.Linear })
        .width('100%')
        .height(8)
        .color($r('app.color.primary'))
        .backgroundColor('#36e27b30')
        .borderRadius(4)

      Button('增加进度')
        .onClick(() => {
          if (this.progress < 100) {
            this.progress += 10
          }
        })
    }
    .padding(16)
  }
}
```

### 2. 环形进度条

arkts
@Entry
@Component
struct RingProgressDemo {
  @State progress: number = 75

  build() {
    Column({ space: 16 }) {
      Stack() {
        Progress({ value: this.progress, total: 100, type: ProgressType.Ring })
          .width(120)
          .height(120)
          .color($r('app.color.primary'))
          .backgroundColor('#36e27b20')
          .style({ strokeWidth: 12 })

        Column() {
          Text(`${this.progress}`)
            .fontSize(32)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text('分')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
        }
      }
    }
    .padding(16)
  }
}
```

### 3. 胶囊进度条

arkts
@Entry
@Component
struct CapsuleProgressDemo {
  @State progress: number = 45

  build() {
    Column({ space: 16 }) {
      Progress({ value: this.progress, total: 100, type: ProgressType.Capsule })
        .width('100%')
        .height(24)
        .color($r('app.color.primary'))
        .backgroundColor('#36e27b20')
        .borderRadius(12)
    }
    .padding(16)
  }
}
```

### 4. 带标签的进度条

arkts
@Entry
@Component
struct LabeledProgressDemo {
  @State tasks: TaskProgress[] = [
    { name: '喂食', completed: 3, total: 3 },
    { name: '换水', completed: 1, total: 2 },
    { name: '检测', completed: 0, total: 1 }
  ]

  build() {
    Column({ space: 16 }) {
      ForEach(this.tasks, (task: TaskProgress) => {
        Column({ space: 8 }) {
          Row() {
            Text(task.name)
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
            Blank()
            Text(`${task.completed}/${task.total}`)
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
          }
          .width('100%')

          Progress({ 
            value: task.completed, 
            total: task.total, 
            type: ProgressType.Linear 
          })
            .width('100%')
            .height(6)
            .color(task.completed === task.total ? $r('app.color.primary') : '#3b82f6')
            .backgroundColor('#36e27b20')
            .borderRadius(3)
        }
      })
    }
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .margin(16)
  }
}

interface TaskProgress {
  name: string
  completed: number
  total: number
}
```

### 5. 多色进度条

arkts
@Entry
@Component
struct MultiColorProgressDemo {
  @State score: number = 85

  getProgressColor(): ResourceColor {
    if (this.score >= 90) return '#36e27b'  // 优秀 - 绿色
    if (this.score >= 75) return '#22c55e'  // 良好 - 浅绿
    if (this.score >= 60) return '#eab308'  // 一般 - 黄色
    if (this.score >= 40) return '#f97316'  // 较差 - 橙色
    return '#ef4444'  // 危险 - 红色
  }

  getScoreLevel(): string {
    if (this.score >= 90) return '优秀'
    if (this.score >= 75) return '良好'
    if (this.score >= 60) return '一般'
    if (this.score >= 40) return '较差'
    return '危险'
  }

  build() {
    Column({ space: 16 }) {
      Row() {
        Text('稳定性评分')
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
        Blank()
        Text(this.getScoreLevel())
          .fontSize(14)
          .fontColor(this.getProgressColor())
      }
      .width('100%')

      Progress({ value: this.score, total: 100, type: ProgressType.Linear })
        .width('100%')
        .height(8)
        .color(this.getProgressColor())
        .backgroundColor('#36e27b20')
        .borderRadius(4)

      // 刻度标签
      Row() {
        Text('0').fontSize(10).fontColor($r('app.color.text_secondary'))
        Blank()
        Text('40').fontSize(10).fontColor($r('app.color.text_secondary'))
        Blank()
        Text('60').fontSize(10).fontColor($r('app.color.text_secondary'))
        Blank()
        Text('75').fontSize(10).fontColor($r('app.color.text_secondary'))
        Blank()
        Text('100').fontSize(10).fontColor($r('app.color.text_secondary'))
      }
      .width('100%')
    }
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
  }
}
```

### 6. 动画进度条

arkts
@Entry
@Component
struct AnimatedProgressDemo {
  @State progress: number = 0
  @State targetProgress: number = 80

  aboutToAppear(): void {
    // 延迟启动动画
    setTimeout(() => {
      animateTo({
        duration: 1500,
        curve: Curve.EaseOut
      }, () => {
        this.progress = this.targetProgress
      })
    }, 300)
  }

  build() {
    Column({ space: 16 }) {
      Stack() {
        Progress({ value: this.progress, total: 100, type: ProgressType.Ring })
          .width(150)
          .height(150)
          .color($r('app.color.primary'))
          .backgroundColor('#36e27b20')
          .style({ strokeWidth: 15 })

        Column() {
          Text(`${Math.round(this.progress)}`)
            .fontSize(40)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.primary'))
          Text('综合评分')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
        }
      }
    }
    .padding(16)
  }
}
```

### 7. 分段进度条

arkts
@Entry
@Component
struct SegmentProgressDemo {
  @State segments: SegmentData[] = [
    { label: '水质', value: 40, color: '#3b82f6' },
    { label: '兼容', value: 25, color: '#a855f7' },
    { label: '密度', value: 15, color: '#14b8a6' },
    { label: '维护', value: 10, color: '#f97316' }
  ]

  build() {
    Column({ space: 16 }) {
      // 分段进度条
      Row() {
        ForEach(this.segments, (segment: SegmentData) => {
          Row()
            .height(8)
            .layoutWeight(segment.value)
            .backgroundColor(segment.color)
        })
      }
      .width('100%')
      .borderRadius(4)
      .clip(true)

      // 图例
      Row({ space: 16 }) {
        ForEach(this.segments, (segment: SegmentData) => {
          Row({ space: 4 }) {
            Circle()
              .width(8)
              .height(8)
              .fill(segment.color)
            Text(`${segment.label} ${segment.value}%`)
              .fontSize(10)
              .fontColor($r('app.color.text_secondary'))
          }
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceAround)
    }
    .padding(16)
  }
}

interface SegmentData {
  label: string
  value: number
  color: string
}
```

### 8. Progress类型对比

| 类型 | 样式 | 适用场景 |
|------|------|----------|
| Linear | 线性条 | 任务进度、加载进度 |
| Ring | 环形 | 评分、完成度 |
| Capsule | 胶囊 | 下载进度 |
| Eclipse | 圆形 | 加载动画 |
| ScaleRing | 刻度环 | 仪表盘 |

---

**关键点：** type属性选择进度条类型，color设置进度颜色，style.strokeWidth设置环形粗细
