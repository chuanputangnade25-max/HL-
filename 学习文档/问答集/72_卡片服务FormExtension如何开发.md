# 卡片服务 FormExtension 如何开发

## 问题描述
如何开发 HarmonyOS 桌面卡片（Widget），实现数据展示和交互？

## 解决方案
使用 `FormExtensionAbility` 创建卡片服务，通过 `formBindingData` 绑定数据，使用 `formProvider` 更新卡片。

## 代码示例

### 1. 创建 FormExtensionAbility

```typescript
// entry/src/main/ets/formability/FishCardAbility.ets
import { formBindingData, FormExtensionAbility, formInfo, formProvider } from '@kit.FormKit'
import { Want } from '@kit.AbilityKit'
import { BusinessError } from '@kit.BasicServicesKit'

export default class FishCardAbility extends FormExtensionAbility {
  // 卡片创建时调用
  onAddForm(want: Want): formBindingData.FormBindingData {
    const formId = want.parameters?.[formInfo.FormParam.IDENTITY_KEY] as string
    const formName = want.parameters?.[formInfo.FormParam.NAME_KEY] as string
    
    console.info(`onAddForm formId: ${formId}, formName: ${formName}`)
    
    // 初始化卡片数据
    const formData: Record<string, Object> = {
      'temperature': '26°C',
      'ph': '7.2',
      'lastFeed': '2小时前',
      'fishCount': 8,
      'tankName': '客厅鱼缸'
    }
    
    return formBindingData.createFormBindingData(formData)
  }
  
  // 卡片更新时调用
  onUpdateForm(formId: string): void {
    console.info(`onUpdateForm formId: ${formId}`)
    
    // 获取最新数据
    const formData: Record<string, Object> = {
      'temperature': '25°C',
      'ph': '7.0',
      'lastFeed': '刚刚',
      'fishCount': 8,
      'tankName': '客厅鱼缸'
    }
    
    const bindingData = formBindingData.createFormBindingData(formData)
    
    formProvider.updateForm(formId, bindingData)
      .then(() => console.info('updateForm success'))
      .catch((err: BusinessError) => {
        console.error(`updateForm failed: ${err.code}, ${err.message}`)
      })
  }
  
  // 卡片事件处理
  onFormEvent(formId: string, message: string): void {
    console.info(`onFormEvent formId: ${formId}, message: ${message}`)
    
    const msgObj = JSON.parse(message)
    
    if (msgObj.action === 'feed') {
      // 处理喂食操作
      this.handleFeed(formId)
    } else if (msgObj.action === 'refresh') {
      // 刷新数据
      this.onUpdateForm(formId)
    }
  }
  
  // 卡片删除时调用
  onRemoveForm(formId: string): void {
    console.info(`onRemoveForm formId: ${formId}`)
    // 清理相关数据
  }
  
  private handleFeed(formId: string) {
    // 更新喂食时间
    const formData: Record<string, Object> = {
      'lastFeed': '刚刚'
    }
    
    const bindingData = formBindingData.createFormBindingData(formData)
    formProvider.updateForm(formId, bindingData)
  }
}
```

### 2. 卡片 UI 页面

```typescript
// entry/src/main/ets/widget/pages/FishCard2x2.ets
let storage = new LocalStorage()

@Entry(storage)
@Component
struct FishCard2x2 {
  @LocalStorageProp('temperature') temperature: string = '--'
  @LocalStorageProp('ph') ph: string = '--'
  @LocalStorageProp('tankName') tankName: string = '我的鱼缸'
  @LocalStorageProp('formId') formId: string = ''
  
  build() {
    Column({ space: 8 }) {
      // 标题
      Row() {
        Text('🐟')
          .fontSize(16)
        Text(this.tankName)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor('#ffffff')
          .margin({ left: 4 })
      }
      .width('100%')
      
      // 数据展示
      Row({ space: 16 }) {
        this.DataItem('水温', this.temperature, '#3b82f6')
        this.DataItem('pH', this.ph, '#a855f7')
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceAround)
      
      // 快捷操作
      Button('喂食')
        .width('100%')
        .height(32)
        .fontSize(12)
        .backgroundColor('#36e27b')
        .borderRadius(8)
        .onClick(() => {
          postCardAction(this, {
            action: 'message',
            params: { action: 'feed' }
          })
        })
    }
    .width('100%')
    .height('100%')
    .padding(12)
    .backgroundColor('#1C2E24')
    .borderRadius(16)
    .onClick(() => {
      // 点击卡片跳转到应用
      postCardAction(this, {
        action: 'router',
        abilityName: 'EntryAbility',
        params: { page: 'tank_detail' }
      })
    })
  }
  
  @Builder
  DataItem(label: string, value: string, color: string) {
    Column({ space: 4 }) {
      Text(value)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)
      Text(label)
        .fontSize(10)
        .fontColor('#9eb7a8')
    }
  }
}
```

### 3. 配置 form_config.json

```json
{
  "forms": [
    {
      "name": "FishCard2x2",
      "displayName": "$string:fish_card_name",
      "description": "$string:fish_card_desc",
      "src": "./ets/widget/pages/FishCard2x2.ets",
      "uiSyntax": "arkts",
      "window": {
        "designWidth": 720,
        "autoDesignWidth": true
      },
      "colorMode": "auto",
      "isDefault": true,
      "updateEnabled": true,
      "scheduledUpdateTime": "10:30",
      "updateDuration": 1,
      "defaultDimension": "2*2",
      "supportDimensions": ["2*2", "2*4"]
    }
  ]
}
```

### 4. 配置 module.json5

```json
{
  "module": {
    "extensionAbilities": [
      {
        "name": "FishCardAbility",
        "srcEntry": "./ets/formability/FishCardAbility.ets",
        "type": "form",
        "metadata": [
          {
            "name": "ohos.extension.form",
            "resource": "$profile:form_config"
          }
        ]
      }
    ]
  }
}
```

## 从应用更新卡片

```typescript
// 在应用中更新卡片数据
import { formProvider, formBindingData } from '@kit.FormKit'

class CardUpdateService {
  // 更新所有卡片
  async updateAllCards(data: Record<string, Object>) {
    try {
      const formInfos = await formProvider.getFormsInfo()
      
      for (const info of formInfos) {
        const bindingData = formBindingData.createFormBindingData(data)
        await formProvider.updateForm(info.id, bindingData)
      }
    } catch (err) {
      console.error('updateAllCards failed:', err)
    }
  }
  
  // 更新指定卡片
  async updateCard(formId: string, data: Record<string, Object>) {
    const bindingData = formBindingData.createFormBindingData(data)
    await formProvider.updateForm(formId, bindingData)
  }
}
```

## 关键点说明

1. **FormExtensionAbility**：卡片服务的基类
2. **formBindingData**：创建卡片绑定数据
3. **formProvider**：更新卡片内容
4. **postCardAction**：卡片内发送事件
5. **LocalStorageProp**：卡片内接收数据

## 适用场景
- 桌面快捷信息展示
- 快捷操作入口
- 实时数据监控（水温、pH值）
- 提醒通知展示
