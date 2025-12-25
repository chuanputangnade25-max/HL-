# ForEach列表渲染数据更新后UI不刷新怎么解决？

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 使用ForEach渲染列表，修改数组数据后页面没有更新
- 代码如下：

```typescript
@State dataList: string[] = ['项目1', '项目2', '项目3']

build() {
  List() {
    ForEach(this.dataList, (item: string, index: number) => {
      ListItem() {
        Text(item)
      }
    })
  }
}

// 点击按钮修改数据
onClick() {
  this.dataList[0] = '修改后的项目1'  // UI不刷新！
}
```

## 期望获取的帮助

希望了解ForEach不刷新的原因和正确的使用方法

---

## 解决方案

### 问题原因

ForEach 的刷新机制依赖于**第三个参数（keyGenerator）**返回的 key 值变化。如果 key 没变，即使数据变了，UI 也不会刷新。

### 1. 正确使用 ForEach 的三个参数

```typescript
ForEach(
  this.dataList,                           // 参数1：数据源
  (item: DataType, index: number) => {     // 参数2：UI生成函数
    this.ItemBuilder(item)
  },
  (item: DataType) => item.id.toString()   // 参数3：key生成函数（关键！）
)
```

### 2. 解决方案一：提供唯一的 key

```typescript
interface TodoItem {
  id: string
  name: string
}

@State dataList: TodoItem[] = [
  { id: '1', name: '项目1' },
  { id: '2', name: '项目2' },
  { id: '3', name: '项目3' }
]

build() {
  List() {
    ForEach(this.dataList, (item: TodoItem) => {
      ListItem() {
        Text(item.name)
      }
    }, (item: TodoItem) => item.id)  // 使用唯一ID作为key
  }
}
```

### 3. 解决方案二：替换整个数组

如果必须修改数组元素，需要创建新数组：

```typescript
// ❌ 错误写法 - 直接修改元素
this.dataList[0] = '修改后'

// ✅ 正确写法 - 创建新数组
this.dataList = this.dataList.map((item, index) => {
  if (index === 0) {
    return '修改后'
  }
  return item
})

// ✅ 或者使用展开运算符
const newList = [...this.dataList]
newList[0] = '修改后'
this.dataList = newList
```

### 4. 解决方案三：使用 @Observed + @ObjectLink

对于复杂对象，使用 @Observed 装饰类：

```typescript
@Observed
class TodoItem {
  id: string
  name: string
  isCompleted: boolean = false
  
  constructor(id: string, name: string) {
    this.id = id
    this.name = name
  }
}

// 父组件
@State dataList: TodoItem[] = []

// 子组件
@Component
struct TodoItemView {
  @ObjectLink item: TodoItem  // 自动追踪属性变化
  
  build() {
    Row() {
      Text(this.item.name)
      Toggle({ isOn: this.item.isCompleted })
        .onChange((isOn) => {
          this.item.isCompleted = isOn  // 直接修改，UI自动刷新
        })
    }
  }
}
```

### 5. 常见错误总结

| 错误写法 | 正确写法 |
|----------|----------|
| `this.list[0] = newValue` | `this.list = [...this.list]` 后修改 |
| `this.list.push(item)` | `this.list = [...this.list, item]` |
| 使用 index 作为 key | 使用唯一 id 作为 key |
| 不提供第三个参数 | 始终提供 keyGenerator |

### 6. 最佳实践

```typescript
import { util } from '@kit.ArkTS'

@Observed
class DataItem {
  key: string = util.generateRandomUUID(true)  // 自动生成唯一key
  name: string
  
  constructor(name: string) {
    this.name = name
  }
}

@Entry
@Component
struct ListPage {
  @State dataList: DataItem[] = []
  
  build() {
    List() {
      ForEach(this.dataList, (item: DataItem) => {
        ListItem() {
          DataItemView({ item: item })
        }
      }, (item: DataItem) => item.key)  // 使用唯一key
    }
  }
  
  // 添加数据
  addItem() {
    this.dataList = [...this.dataList, new DataItem('新项目')]
  }
  
  // 删除数据
  deleteItem(key: string) {
    this.dataList = this.dataList.filter(item => item.key !== key)
  }
}
```

---

**关键点：** ForEach 的 key 必须唯一且稳定，数据变化时要创建新数组引用
