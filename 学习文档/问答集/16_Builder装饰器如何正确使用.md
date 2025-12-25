# HarmonyOS @Builder装饰器如何正确使用？UI复用最佳实践

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要复用UI片段，减少重复代码
- 不清楚@Builder的参数传递方式
- 希望了解@Builder与普通函数的区别

## 期望获取的帮助

希望了解@Builder装饰器的正确使用方法，包括参数传递、状态绑定和常见问题

---

## 解决方案

### 1. 基础用法

```typescript
@Entry
@Component
struct BuilderPage {
  // 无参数Builder
  @Builder
  SimpleCard() {
    Column() {
      Text('简单卡片')
        .fontSize(16)
    }
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(12)
  }
  
  // 带参数Builder
  @Builder
  IconCard(icon: string, title: string, color: string) {
    Row({ space: 12 }) {
      Text(icon)
        .fontSize(20)
        .width(40)
        .height(40)
        .backgroundColor(color + '20')
        .borderRadius(20)
        .textAlign(TextAlign.Center)
      
      Text(title)
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
    }
    .padding(12)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(12)
  }
  
  build() {
    Column({ space: 12 }) {
      // 调用无参数Builder
      this.SimpleCard()
      
      // 调用带参数Builder
      this.IconCard('🐟', '喂食提醒', '#36e27b')
      this.IconCard('💧', '换水提醒', '#3b82f6')
      this.IconCard('🌡️', '温度监控', '#f97316')
    }
    .padding(16)
  }
}
```

### 2. 传递对象参数（推荐）

```typescript
interface CardParams {
  icon: string
  title: string
  subtitle: string
  color: string
}

@Component
struct CardPage {
  @Builder
  InfoCard(params: CardParams) {
    Row({ space: 12 }) {
      Column() {
        Text(params.icon)
          .fontSize(24)
      }
      .width(48)
      .height(48)
      .backgroundColor(params.color + '20')
      .borderRadius(24)
      .justifyContent(FlexAlign.Center)
      
      Column({ space: 4 }) {
        Text(params.title)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text(params.subtitle)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
      }
      .alignItems(HorizontalAlign.Start)
    }
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .width('100%')
  }
  
  build() {
    Column({ space: 12 }) {
      this.InfoCard({
        icon: '🐠',
        title: '金鱼',
        subtitle: '已养殖 30 天',
        color: '#f97316'
      })
    }
  }
}
```

### 3. 全局Builder（跨组件复用）

```typescript
// 定义全局Builder
@Builder
function GlobalButton(text: string, onClick: () => void) {
  Button(text)
    .width('100%')
    .height(48)
    .backgroundColor('#36e27b')
    .borderRadius(24)
    .onClick(onClick)
}

// 使用全局Builder
@Entry
@Component
struct GlobalBuilderPage {
  build() {
    Column({ space: 16 }) {
      GlobalButton('确认', () => {
        console.info('点击确认')
      })
      
      GlobalButton('取消', () => {
        console.info('点击取消')
      })
    }
    .padding(16)
  }
}
```

### 4. Builder中使用状态

```typescript
@Entry
@Component
struct StatefulBuilderPage {
  @State count: number = 0
  
  // Builder可以访问组件状态
  @Builder
  CounterCard() {
    Column({ space: 12 }) {
      Text(`计数: ${this.count}`)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
      
      Row({ space: 16 }) {
        Button('-')
          .onClick(() => this.count--)
        Button('+')
          .onClick(() => this.count++)
      }
    }
    .padding(20)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
  }
  
  build() {
    Column() {
      this.CounterCard()
    }
    .padding(16)
  }
}
```

### 5. 常见错误和解决方案

```typescript
// ❌ 错误：忘记使用 this 调用
CardItem('标题')  // 错误

// ✅ 正确：使用 this 调用组件内Builder
this.CardItem('标题')

// ❌ 错误：Builder中直接修改参数
@Builder
WrongBuilder(title: string) {
  title = '新标题'  // 错误：不能修改参数
}

// ✅ 正确：通过回调修改状态
@Builder
CorrectBuilder(title: string, onUpdate: (newTitle: string) => void) {
  Button('更新')
    .onClick(() => onUpdate('新标题'))
}
```

### 6. @Builder vs @Component

| 特性 | @Builder | @Component |
|------|----------|------------|
| 用途 | 轻量UI复用 | 完整组件封装 |
| 状态管理 | 依赖父组件 | 可独立管理 |
| 生命周期 | 无 | 有完整生命周期 |
| 复杂度 | 简单 | 可复杂 |

---

**关键点：** 组件内Builder用 `this.` 调用，全局Builder直接调用；复杂场景建议用@Component
