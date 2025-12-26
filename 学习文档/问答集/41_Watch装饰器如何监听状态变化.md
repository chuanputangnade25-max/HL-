# HarmonyOS @Watch装饰器如何监听状态变化？响应式编程指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要在状态变化时执行特定逻辑
- 不清楚@Watch的使用方法
- 希望了解状态监听的最佳实践

## 期望获取的帮助

希望了解HarmonyOS @Watch装饰器的使用方法，实现响应式状态监听

---

## 解决方案

### 1. 基础用法

arkts
@Entry
@Component
struct WatchDemo {
  @State @Watch('onCountChange') count: number = 0

  // 监听回调函数
  onCountChange(): void {
    console.info(`count变化为: ${this.count}`)
    // 执行副作用逻辑
  }

  build() {
    Column() {
      Text(`计数: ${this.count}`)
      Button('增加')
        .onClick(() => {
          this.count++
        })
    }
  }
}
```

### 2. 监听多个状态

arkts
@Entry
@Component
struct MultiWatchDemo {
  @State @Watch('onTempChange') temperature: number = 25
  @State @Watch('onPhChange') ph: number = 7.0
  @State @Watch('onAnyChange') tds: number = 200

  onTempChange(): void {
    console.info(`温度变化: ${this.temperature}°C`)
    this.checkWaterQuality()
  }

  onPhChange(): void {
    console.info(`pH变化: ${this.ph}`)
    this.checkWaterQuality()
  }

  onAnyChange(): void {
    console.info(`TDS变化: ${this.tds}`)
  }

  private checkWaterQuality(): void {
    if (this.temperature > 30 || this.ph < 6.5 || this.ph > 8.0) {
      // 触发警告
      console.warn('水质异常！')
    }
  }

  build() {
    Column({ space: 16 }) {
      Text(`温度: ${this.temperature}°C`)
      Text(`pH: ${this.ph}`)
      Text(`TDS: ${this.tds}`)
    }
  }
}
```

### 3. 监听对象属性变化

arkts
@Observed
class WaterQuality {
  temperature: number = 25
  ph: number = 7.0
  tds: number = 200
}

@Entry
@Component
struct ObjectWatchDemo {
  @State @Watch('onWaterQualityChange') waterQuality: WaterQuality = new WaterQuality()

  onWaterQualityChange(): void {
    console.info('水质数据变化')
    // 注意：需要整体替换对象才能触发
  }

  build() {
    Column() {
      Text(`温度: ${this.waterQuality.temperature}°C`)
      
      Button('更新温度')
        .onClick(() => {
          // ❌ 直接修改属性不会触发@Watch
          // this.waterQuality.temperature = 26
          
          // ✅ 创建新对象触发@Watch
          const newData = new WaterQuality()
          newData.temperature = 26
          newData.ph = this.waterQuality.ph
          newData.tds = this.waterQuality.tds
          this.waterQuality = newData
        })
    }
  }
}
```

### 4. 配合@ObjectLink使用

arkts
@Observed
class FishData {
  name: string = ''
  count: number = 0
}

@Component
struct FishCard {
  @ObjectLink @Watch('onFishChange') fish: FishData

  onFishChange(): void {
    console.info(`鱼数据变化: ${this.fish.name}, 数量: ${this.fish.count}`)
  }

  build() {
    Column() {
      Text(this.fish.name)
      Text(`数量: ${this.fish.count}`)
      
      Button('增加')
        .onClick(() => {
          this.fish.count++  // @Observed类可以直接修改属性
        })
    }
  }
}
```

### 5. 实际应用：自动保存

arkts
@Entry
@Component
struct AutoSaveDemo {
  @State @Watch('onFormChange') formData: FormData = new FormData()
  private saveTimer: number = 0

  onFormChange(): void {
    // 防抖：延迟保存
    if (this.saveTimer) {
      clearTimeout(this.saveTimer)
    }
    this.saveTimer = setTimeout(() => {
      this.saveToStorage()
    }, 1000)
  }

  private saveToStorage(): void {
    console.info('自动保存数据...')
    // 保存逻辑
  }

  build() {
    Column() {
      TextInput({ text: this.formData.title })
        .onChange((value: string) => {
          const newData = new FormData()
          newData.title = value
          this.formData = newData
        })
    }
  }
}

class FormData {
  title: string = ''
}
```

### 6. 监听数组变化

arkts
@Entry
@Component
struct ArrayWatchDemo {
  @State @Watch('onListChange') fishList: string[] = []

  onListChange(): void {
    console.info(`列表变化，当前数量: ${this.fishList.length}`)
  }

  build() {
    Column() {
      Button('添加')
        .onClick(() => {
          // ✅ 创建新数组触发@Watch
          this.fishList = [...this.fishList, '新鱼']
        })

      ForEach(this.fishList, (item: string, index: number) => {
        Text(item)
      })
    }
  }
}
```

### 7. @Watch vs 计算属性

| 场景 | 推荐方式 |
|------|----------|
| 派生数据展示 | getter计算属性 |
| 执行副作用 | @Watch |
| 异步操作 | @Watch |
| 数据验证 | @Watch |
| 简单转换 | getter计算属性 |

arkts
@Entry
@Component
struct CompareDemo {
  @State @Watch('onPriceChange') price: number = 100
  @State discount: number = 0.8

  // 计算属性：用于派生数据
  get finalPrice(): number {
    return this.price * this.discount
  }

  // @Watch：用于副作用
  onPriceChange(): void {
    // 记录日志、发送请求等
    console.info(`价格变化: ${this.price}`)
  }

  build() {
    Column() {
      Text(`原价: ¥${this.price}`)
      Text(`折后价: ¥${this.finalPrice}`)
    }
  }
}
```

### 8. 注意事项

| 注意点 | 说明 |
|--------|------|
| 回调时机 | 状态变化后、UI更新前调用 |
| 避免循环 | 回调中修改被监听状态会再次触发 |
| 对象监听 | 需要整体替换对象才能触发 |
| 性能考虑 | 避免在回调中执行耗时操作 |

---

**关键点：** @Watch监听状态变化执行副作用，对象需整体替换，避免在回调中修改被监听状态
