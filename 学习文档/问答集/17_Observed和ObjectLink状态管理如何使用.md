# HarmonyOS @Observed和@ObjectLink状态管理如何使用？嵌套对象更新指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 修改嵌套对象的属性后UI不刷新
- 不清楚@Observed和@ObjectLink的使用场景
- 希望了解复杂数据结构的状态管理方案

## 期望获取的帮助

希望了解@Observed和@ObjectLink的正确使用方法，解决嵌套对象属性变化不触发UI更新的问题

---

## 解决方案

### 1. 问题复现

```typescript
// ❌ 错误示例：嵌套对象属性变化不触发更新
class Fish {
  name: string = ''
  health: number = 100
}

@Entry
@Component
struct WrongPage {
  @State fish: Fish = new Fish()
  
  build() {
    Column() {
      Text(`健康度: ${this.fish.health}`)
      Button('减少健康')
        .onClick(() => {
          this.fish.health -= 10  // UI不会更新！
        })
    }
  }
}
```

### 2. 使用@Observed解决

```typescript
// ✅ 正确：使用@Observed装饰类
@Observed
class Fish {
  name: string
  health: number
  
  constructor(name: string, health: number = 100) {
    this.name = name
    this.health = health
  }
}

@Entry
@Component
struct CorrectPage {
  @State fish: Fish = new Fish('金鱼', 100)
  
  build() {
    Column({ space: 16 }) {
      Text(`${this.fish.name}`)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
      
      Text(`健康度: ${this.fish.health}`)
        .fontSize(16)
      
      Button('减少健康')
        .onClick(() => {
          this.fish.health -= 10  // 现在UI会更新
        })
    }
    .padding(16)
  }
}
```

### 3. @ObjectLink用于子组件

```typescript
@Observed
class FishData {
  id: string
  name: string
  health: number
  
  constructor(id: string, name: string, health: number = 100) {
    this.id = id
    this.name = name
    this.health = health
  }
}

// 子组件使用@ObjectLink接收
@Component
struct FishCard {
  @ObjectLink fish: FishData  // 双向绑定
  
  build() {
    Column({ space: 8 }) {
      Text(this.fish.name)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
      
      Row() {
        Text('健康度')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
        Progress({ value: this.fish.health, total: 100 })
          .layoutWeight(1)
          .margin({ left: 8 })
      }
      
      Button('治疗')
        .onClick(() => {
          this.fish.health = Math.min(100, this.fish.health + 20)
        })
    }
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(12)
  }
}

// 父组件
@Entry
@Component
struct FishListPage {
  @State fishList: FishData[] = [
    new FishData('1', '金鱼', 80),
    new FishData('2', '锦鲤', 60),
    new FishData('3', '孔雀鱼', 90)
  ]
  
  build() {
    List({ space: 12 }) {
      ForEach(this.fishList, (fish: FishData) => {
        ListItem() {
          FishCard({ fish: fish })  // 传递@Observed对象
        }
      }, (fish: FishData) => fish.id)
    }
    .padding(16)
    .backgroundColor($r('app.color.background'))
  }
}
```

### 4. 嵌套对象处理

```typescript
@Observed
class Tank {
  id: string
  name: string
  fish: FishData[]  // 嵌套数组
  
  constructor(id: string, name: string) {
    this.id = id
    this.name = name
    this.fish = []
  }
}

@Observed
class FishData {
  id: string
  name: string
  
  constructor(id: string, name: string) {
    this.id = id
    this.name = name
  }
}

@Entry
@Component
struct NestedPage {
  @State tank: Tank = new Tank('1', '我的鱼缸')
  
  aboutToAppear(): void {
    this.tank.fish = [
      new FishData('1', '金鱼'),
      new FishData('2', '锦鲤')
    ]
  }
  
  build() {
    Column({ space: 12 }) {
      Text(this.tank.name)
        .fontSize(20)
      
      ForEach(this.tank.fish, (fish: FishData) => {
        FishItem({ fish: fish })
      }, (fish: FishData) => fish.id)
      
      Button('添加鱼')
        .onClick(() => {
          const newFish = new FishData(Date.now().toString(), '新鱼')
          this.tank.fish.push(newFish)
        })
    }
  }
}

@Component
struct FishItem {
  @ObjectLink fish: FishData
  
  build() {
    Text(this.fish.name)
      .padding(12)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(8)
  }
}
```

### 5. 使用规则总结

| 装饰器 | 用途 | 位置 |
|--------|------|------|
| @Observed | 使类可被观察 | 类定义 |
| @ObjectLink | 接收@Observed对象 | 子组件属性 |
| @State | 组件内部状态 | 组件属性 |

---

**关键点：** @Observed装饰类，@ObjectLink在子组件中接收，两者配合实现嵌套对象的响应式更新
