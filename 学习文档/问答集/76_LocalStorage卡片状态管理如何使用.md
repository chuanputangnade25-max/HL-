# LocalStorage 卡片状态管理如何使用

## 问题描述
如何在 HarmonyOS 卡片（Widget）中使用 LocalStorage 管理状态数据？

## 解决方案
使用 `LocalStorage` 创建存储实例，通过 `@LocalStorageProp` 和 `@LocalStorageLink` 装饰器在卡片组件中接收和更新数据。

## 代码示例

### 基础用法

```typescript
// 创建 LocalStorage 实例
let cardStorage = new LocalStorage()

@Entry(cardStorage)  // 传入存储实例
@Component
struct FishStatusCard {
  // 单向绑定：只读取数据
  @LocalStorageProp('temperature') temperature: string = '26°C'
  @LocalStorageProp('ph') ph: string = '7.2'
  @LocalStorageProp('tankName') tankName: string = '我的鱼缸'
  
  // 双向绑定：可读写数据
  @LocalStorageLink('isAlarmOn') isAlarmOn: boolean = false
  
  build() {
    Column({ space: 12 }) {
      // 鱼缸名称
      Text(this.tankName)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
      
      // 状态数据
      Row({ space: 16 }) {
        this.StatusItem('水温', this.temperature, '#3b82f6')
        this.StatusItem('pH', this.ph, '#a855f7')
      }
      
      // 报警开关（双向绑定）
      Row() {
        Text('异常报警')
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
        
        Blank()
        
        Toggle({ type: ToggleType.Switch, isOn: this.isAlarmOn })
          .selectedColor($r('app.color.primary'))
          .onChange((isOn: boolean) => {
            this.isAlarmOn = isOn  // 双向绑定会自动更新 LocalStorage
          })
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
  }
  
  @Builder
  StatusItem(label: string, value: string, color: string) {
    Column({ space: 4 }) {
      Text(value)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)
      Text(label)
        .fontSize(12)
        .fontColor('#9eb7a8')
    }
    .padding(12)
    .backgroundColor(color + '20')
    .borderRadius(12)
  }
}
```

### 带 @Watch 监听的用法

```typescript
let storage = new LocalStorage()

@Entry(storage)
@Component
struct WatchableCard {
  @LocalStorageProp('isNeedUpdate') 
  @Watch('onDataUpdate') 
  isNeedUpdate: boolean = false
  
  @LocalStorageProp('fishCount') fishCount: number = 0
  @LocalStorageProp('lastFeedTime') lastFeedTime: string = '--'
  
  // 监听数据更新标志
  onDataUpdate() {
    if (this.isNeedUpdate) {
      // 数据已更新，可以执行刷新逻辑
      console.info('Card data updated')
      // 发送请求获取最新数据
      this.requestLatestData()
    }
  }
  
  requestLatestData() {
    postCardAction(this, {
      action: 'message',
      params: { action: 'refresh' }
    })
  }
  
  build() {
    Column({ space: 12 }) {
      Row() {
        Text('🐟 鱼只数量')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
        
        Blank()
        
        Text(`${this.fishCount} 条`)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.primary'))
      }
      .width('100%')
      
      Row() {
        Text('上次喂食')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
        
        Blank()
        
        Text(this.lastFeedTime)
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
  }
}
```

### FormExtensionAbility 中更新数据

```typescript
import { formBindingData, FormExtensionAbility, formProvider } from '@kit.FormKit'
import { Want } from '@kit.AbilityKit'

export default class FishCardAbility extends FormExtensionAbility {
  
  onAddForm(want: Want): formBindingData.FormBindingData {
    // 初始化卡片数据
    const formData: Record<string, Object> = {
      temperature: '26°C',
      ph: '7.2',
      tankName: '客厅鱼缸',
      fishCount: 8,
      lastFeedTime: '2小时前',
      isAlarmOn: true,
      isNeedUpdate: false
    }
    
    return formBindingData.createFormBindingData(formData)
  }
  
  onUpdateForm(formId: string): void {
    // 获取最新数据（实际应从数据库或网络获取）
    const latestData: Record<string, Object> = {
      temperature: '25°C',
      ph: '7.0',
      lastFeedTime: '刚刚',
      isNeedUpdate: true  // 触发卡片的 @Watch
    }
    
    const bindingData = formBindingData.createFormBindingData(latestData)
    formProvider.updateForm(formId, bindingData)
  }
  
  onFormEvent(formId: string, message: string): void {
    const msg = JSON.parse(message)
    
    if (msg.action === 'refresh') {
      this.onUpdateForm(formId)
    } else if (msg.action === 'feed') {
      // 处理喂食操作
      const formData: Record<string, Object> = {
        lastFeedTime: '刚刚'
      }
      formProvider.updateForm(formId, formBindingData.createFormBindingData(formData))
    }
  }
}
```

### 复杂数据类型

```typescript
// 定义数据接口
interface FishInfo {
  name: string
  count: number
  health: string
}

let storage = new LocalStorage()

@Entry(storage)
@Component
struct ComplexDataCard {
  // 复杂对象需要序列化为字符串传递
  @LocalStorageProp('fishListJson') fishListJson: string = '[]'
  
  get fishList(): FishInfo[] {
    try {
      return JSON.parse(this.fishListJson) as FishInfo[]
    } catch {
      return []
    }
  }
  
  build() {
    Column({ space: 8 }) {
      Text('鱼只列表')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
      
      ForEach(this.fishList, (fish: FishInfo) => {
        Row() {
          Text(fish.name)
            .fontSize(13)
            .fontColor($r('app.color.text_primary'))
          
          Blank()
          
          Text(`${fish.count}条`)
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))
          
          Circle()
            .width(8)
            .height(8)
            .fill(fish.health === 'good' ? '#36e27b' : '#ef4444')
            .margin({ left: 8 })
        }
        .width('100%')
        .padding({ top: 4, bottom: 4 })
      })
    }
    .width('100%')
    .height('100%')
    .padding(12)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
  }
}

// FormExtensionAbility 中设置复杂数据
// const fishList: FishInfo[] = [
//   { name: '孔雀鱼', count: 5, health: 'good' },
//   { name: '斗鱼', count: 2, health: 'good' },
//   { name: '金鱼', count: 3, health: 'warning' }
// ]
// const formData = {
//   fishListJson: JSON.stringify(fishList)
// }
```

## 关键点说明

1. **@LocalStorageProp**：单向数据绑定
   - 只读取 LocalStorage 中的数据
   - 组件内修改不会同步回 LocalStorage

2. **@LocalStorageLink**：双向数据绑定
   - 读取和写入 LocalStorage
   - 组件内修改会自动同步

3. **@Watch**：监听数据变化
   - 配合 @LocalStorageProp 使用
   - 数据更新时触发回调

4. **复杂数据**：需要 JSON 序列化
   - 卡片只支持基础类型
   - 对象/数组需转为字符串

## 适用场景
- 桌面卡片数据展示
- 卡片与应用数据同步
- 卡片内部状态管理
- 实时数据更新显示
