# HarmonyOS @Watch 装饰器学习指南

## 概述

`@Watch` 装饰器用于监听状态变量的变化。当被监听的状态变量发生改变时，`@Watch` 指定的回调函数将被自动调用。

- **API 起始版本**: API version 9
- **支持场景**: ArkTS 卡片、元服务（API version 11+）

> **重要**：`@Watch` 仅能监听到可以观察到的变化，使用严格相等（`===`）判断数值是否更新。当判断结果为 `false`（不相等）时，才会触发回调。

---

## 装饰器说明

| 属性 | 说明 |
|------|------|
| 装饰器参数 | 必填，常量字符串（需要引号），是自定义成员函数的方法引用 |
| 可装饰变量 | 所有装饰器装饰的状态变量（@State、@Prop、@Link 等） |
| 不可装饰 | 常规变量（未被状态装饰器装饰的变量） |

### 装饰器顺序

装饰器顺序不影响实际功能，但建议 `@State`、`@Prop`、`@Link` 等装饰器在 `@Watch` 之前，保持风格一致：

```typescript
// 推荐写法
@State @Watch('onChange') count: number = 0;
@Prop @Watch('onValueChange') value: string = '';
@Link @Watch('onDataChange') data: number;
```

---

## 语法说明

### 回调函数签名

```typescript
(changedPropertyName?: string) => void
```

| 参数 | 类型 | 说明 |
|------|------|------|
| changedPropertyName | string | 可选，被监听的属性名称 |

回调函数是自定义组件的成员函数，当多个状态变量绑定同一个 `@Watch` 回调时，可通过 `changedPropertyName` 区分不同的变量。

---

## 触发时机

### 触发条件

1. 状态变量的值发生变化（包括双向绑定的 AppStorage 和 LocalStorage）
2. 严格相等（`===`）判断结果为 `false`

### 触发特点

- `@Watch` 方法在属性变更之后**同步执行**
- 如果在回调中改变其他状态变量，也会引起状态变更和对应的 `@Watch` 执行
- **首次初始化时不触发**，只有后续状态改变才会调用

### 不同装饰器的触发顺序

| 装饰器 | 同步方式 | 触发时机 |
|--------|----------|----------|
| @Link | 直接同步 | 状态变化立即触发 |
| @ObjectLink | 依赖父组件同步 | 父组件刷新后触发，略晚于 @Link |
| @Prop | 依赖父组件同步 | 类似 @ObjectLink，触发时间略晚 |

---

## 基础用法

### 简单监听

```typescript
@Entry
@Component
struct WatchExample {
  @State @Watch('onCountChange') count: number = 0;

  // @Watch 回调函数
  onCountChange(): void {
    console.info(`count 变化为: ${this.count}`);
  }

  build() {
    Column() {
      Text(`Count: ${this.count}`)
        .fontSize(24)
      
      Button('增加')
        .onClick(() => {
          this.count++;
        })
    }
  }
}
```

### 使用 changedPropertyName 参数

当多个状态变量绑定同一个回调时，可通过参数区分：

```typescript
@Entry
@Component
struct MultiWatchExample {
  @State @Watch('onValueChange') apple: number = 0;
  @State @Watch('onValueChange') orange: number = 0;
  @State totalFruit: number = 0;

  onValueChange(propName: string): void {
    if (propName === 'apple') {
      // 只有苹果数量变化时才更新总数
      this.totalFruit = this.apple;
      console.info('苹果数量变化');
    } else if (propName === 'orange') {
      console.info('橙子数量变化，不计入总数');
    }
  }

  build() {
    Column({ space: 12 }) {
      Text(`苹果: ${this.apple}`).fontSize(20)
      Text(`橙子: ${this.orange}`).fontSize(20)
      Text(`水果总数: ${this.totalFruit}`).fontSize(20)
      
      Button('添加苹果')
        .onClick(() => { this.apple++; })
      
      Button('添加橙子')
        .onClick(() => { this.orange++; })
    }
  }
}
```

---

## 与其他装饰器组合使用

### @Watch + @Prop

```typescript
@Component
struct ChildComponent {
  @Prop @Watch('onCountUpdated') count: number = 0;
  @State total: number = 0;

  onCountUpdated(propName: string): void {
    this.total += this.count;
  }

  build() {
    Text(`累计: ${this.total}`)
  }
}

@Entry
@Component
struct ParentComponent {
  @State count: number = 0;

  build() {
    Column() {
      Button('增加')
        .onClick(() => { this.count++; })
      
      ChildComponent({ count: this.count })
    }
  }
}
```

### @Watch + @Link

```typescript
class PurchaseItem {
  static NextId: number = 0;
  public id: number;
  public price: number;

  constructor(price: number) {
    this.id = PurchaseItem.NextId++;
    this.price = price;
  }
}

@Component
struct BasketViewer {
  @Link @Watch('onBasketUpdated') shopBasket: PurchaseItem[];
  @State totalPurchase: number = 0;

  updateTotal(): number {
    let total = this.shopBasket.reduce((sum, item) => sum + item.price, 0);
    // 满100打9折
    if (total >= 100) {
      total = 0.9 * total;
    }
    return total;
  }

  onBasketUpdated(propName: string): void {
    this.totalPurchase = this.updateTotal();
  }

  build() {
    Column() {
      ForEach(this.shopBasket,
        (item: PurchaseItem) => {
          Text(`价格: ¥${item.price.toFixed(2)}`)
        },
        (item: PurchaseItem) => item.id.toString()
      )
      Text(`总计: ¥${this.totalPurchase.toFixed(2)}`)
        .fontWeight(FontWeight.Bold)
    }
  }
}

@Entry
@Component
struct BasketModifier {
  @State shopBasket: PurchaseItem[] = [];

  build() {
    Column() {
      Button('添加商品')
        .onClick(() => {
          this.shopBasket.push(new PurchaseItem(Math.round(100 * Math.random())));
        })
      
      BasketViewer({ shopBasket: $shopBasket })
    }
  }
}
```

### @Watch + @ObjectLink

```typescript
@Observed
class Task {
  isFinished: boolean = false;
  
  constructor(isFinished: boolean) {
    this.isFinished = isFinished;
  }
}

@Component
struct TaskItem {
  @ObjectLink @Watch('onTaskChange') task: Task;

  onTaskChange(propName: string): void {
    console.info(`任务状态变化: ${this.task.isFinished ? '已完成' : '未完成'}`);
  }

  build() {
    Row() {
      Text(this.task.isFinished ? '✓' : '○')
      Text('任务项')
    }
    .onClick(() => {
      this.task.isFinished = !this.task.isFinished;
    })
  }
}

@Entry
@Component
struct TaskList {
  @State tasks: Task[] = [new Task(false), new Task(false)];

  build() {
    Column() {
      ForEach(this.tasks, (task: Task, index: number) => {
        TaskItem({ task: task })
      })
    }
  }
}
```

---

## 触发时机详解

以下示例展示 `@Link` 和 `@ObjectLink` 的触发顺序差异：

```typescript
@Observed
class Task {
  isFinished: boolean = false;
  
  constructor(isFinished: boolean) {
    this.isFinished = isFinished;
  }
}

@Entry
@Component
struct ParentComponent {
  @State @Watch('onTaskAChanged') taskA: Task = new Task(false);
  @State @Watch('onTaskBChanged') taskB: Task = new Task(false);

  onTaskAChanged(propName: string): void {
    console.info(`父组件: ${propName} 变化`);
  }

  onTaskBChanged(propName: string): void {
    console.info(`父组件: ${propName} 变化`);
  }

  build() {
    Column() {
      Text(`任务A: ${this.taskA.isFinished ? '完成' : '未完成'}`)
      Text(`任务B: ${this.taskB.isFinished ? '完成' : '未完成'}`)
      
      ChildComponent({ taskA: this.taskA, taskB: this.taskB })
      
      Button('切换状态')
        .onClick(() => {
          // 先更新 taskB，再更新 taskA
          this.taskB = new Task(!this.taskB.isFinished);
          this.taskA = new Task(!this.taskA.isFinished);
        })
    }
  }
}

@Component
struct ChildComponent {
  @ObjectLink @Watch('onObjectLinkChange') taskB: Task;
  @Link @Watch('onLinkChange') taskA: Task;

  onObjectLinkChange(propName: string): void {
    console.info(`子组件 @ObjectLink: ${propName} 变化`);
  }

  onLinkChange(propName: string): void {
    console.info(`子组件 @Link: ${propName} 变化`);
  }

  build() {
    Column() {
      Text(`子组件任务A: ${this.taskA.isFinished}`)
      Text(`子组件任务B: ${this.taskB.isFinished}`)
    }
  }
}
```

**日志输出顺序**：
```
父组件: taskB 变化
父组件: taskA 变化
子组件 @Link: taskA 变化      // @Link 直接同步，先触发
子组件 @ObjectLink: taskB 变化 // @ObjectLink 等父组件同步后触发
```

---

## 限制条件与最佳实践

### 限制条件

1. **参数必填**：`@Watch` 参数必须是字符串类型
2. **方法必须存在**：参数必须是已声明的方法名
3. **只能装饰状态变量**：不能装饰常规变量

### 错误示例

```typescript
// ❌ 错误：缺少参数
@State @Watch() num: number = 10;

// ❌ 错误：参数不是字符串
@State @Watch(change) num: number = 10;

// ❌ 错误：方法不存在
@State @Watch('change') num: number = 10;
onChange() { } // 方法名不匹配

// ❌ 错误：装饰常规变量
@Watch('change') num: number = 10;
```

### 正确示例

```typescript
// ✓ 正确
@State @Watch('change') num: number = 10;

change() {
  console.info(`num changed to: ${this.num}`);
}
```

### 最佳实践

1. **避免无限循环**
   ```typescript
   // ❌ 避免在回调中修改被监听的变量
   @State @Watch('onChange') count: number = 0;
   
   onChange(): void {
     this.count++; // 会导致无限循环！
   }
   
   // ✓ 修改其他变量是安全的
   @State @Watch('onChange') count: number = 0;
   @State total: number = 0;
   
   onChange(): void {
     this.total = this.count * 2; // 安全
   }
   ```

2. **保持回调轻量**
   ```typescript
   // ❌ 避免复杂计算或异步操作
   onChange(): void {
     // 复杂计算会延迟渲染
     for (let i = 0; i < 1000000; i++) { }
   }
   
   // ❌ 不建议使用 async/await
   async onChange(): Promise<void> {
     await someAsyncOperation();
   }
   
   // ✓ 保持快速运算
   onChange(): void {
     this.displayValue = this.rawValue.toFixed(2);
   }
   ```

3. **合理使用 changedPropertyName**
   ```typescript
   @State @Watch('onUpdate') valueA: number = 0;
   @State @Watch('onUpdate') valueB: number = 0;
   
   onUpdate(propName: string): void {
     switch (propName) {
       case 'valueA':
         // 处理 valueA 变化
         break;
       case 'valueB':
         // 处理 valueB 变化
         break;
     }
   }
   ```

---

## 常见使用场景

### 1. 表单验证

```typescript
@Entry
@Component
struct FormValidation {
  @State @Watch('validateEmail') email: string = '';
  @State emailError: string = '';

  validateEmail(): void {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (this.email && !emailRegex.test(this.email)) {
      this.emailError = '请输入有效的邮箱地址';
    } else {
      this.emailError = '';
    }
  }

  build() {
    Column({ space: 8 }) {
      TextInput({ placeholder: '请输入邮箱', text: this.email })
        .onChange((value: string) => {
          this.email = value;
        })
      
      if (this.emailError) {
        Text(this.emailError)
          .fontSize(12)
          .fontColor('#ef4444')
      }
    }
  }
}
```

### 2. 数据同步

```typescript
@Entry
@Component
struct DataSync {
  @State @Watch('syncToStorage') settings: string = '';

  syncToStorage(): void {
    // 当设置变化时，同步到本地存储
    // AppStorage.setOrCreate('settings', this.settings);
    console.info(`设置已同步: ${this.settings}`);
  }

  build() {
    Column() {
      TextInput({ text: this.settings })
        .onChange((value: string) => {
          this.settings = value;
        })
    }
  }
}
```

### 3. 计算属性

```typescript
@Entry
@Component
struct ComputedProperty {
  @State @Watch('updateTotal') price: number = 100;
  @State @Watch('updateTotal') quantity: number = 1;
  @State @Watch('updateTotal') discount: number = 0;
  @State total: number = 100;

  updateTotal(): void {
    this.total = this.price * this.quantity * (1 - this.discount / 100);
  }

  build() {
    Column({ space: 12 }) {
      Text(`单价: ¥${this.price}`)
      Text(`数量: ${this.quantity}`)
      Text(`折扣: ${this.discount}%`)
      Text(`总计: ¥${this.total.toFixed(2)}`)
        .fontWeight(FontWeight.Bold)
      
      Button('增加数量')
        .onClick(() => { this.quantity++; })
      
      Button('应用10%折扣')
        .onClick(() => { this.discount = 10; })
    }
  }
}
```

---

## 总结

| 特性 | 说明 |
|------|------|
| 用途 | 监听状态变量变化，执行副作用 |
| 触发条件 | 严格相等判断为 false |
| 首次初始化 | 不触发 |
| 执行时机 | 属性变更后同步执行 |
| 参数 | 必填，字符串类型的方法名 |
| 可监听 | @State、@Prop、@Link、@ObjectLink 等状态变量 |
| 不可监听 | 常规变量 |

---

*文档创建时间: 2025-12-22*
*基于 HarmonyOS API version 9+*
