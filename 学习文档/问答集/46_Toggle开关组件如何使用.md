# HarmonyOS Toggle开关组件如何使用？开关控件开发指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要实现设置项的开关控制
- 不清楚Toggle的不同类型和样式
- 希望了解开关组件的最佳实践

## 期望获取的帮助

希望了解HarmonyOS Toggle组件的使用方法，实现各种开关控件

---

## 解决方案

### 1. 基础开关 (Switch)

arkts
@Entry
@Component
struct BasicToggleDemo {
  @State isEnabled: boolean = true

  build() {
    Column({ space: 16 }) {
      Row() {
        Text('启用通知')
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
        Blank()
        Toggle({ type: ToggleType.Switch, isOn: this.isEnabled })
          .selectedColor($r('app.color.primary'))
          .onChange((isOn: boolean) => {
            this.isEnabled = isOn
          })
      }
      .width('100%')
      .padding(16)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(12)
    }
    .padding(16)
  }
}
```

### 2. 复选框 (Checkbox)

arkts
@Entry
@Component
struct CheckboxToggleDemo {
  @State items: CheckItem[] = [
    { id: 1, name: '喂食提醒', checked: true },
    { id: 2, name: '换水提醒', checked: true },
    { id: 3, name: '水质检测', checked: false }
  ]

  build() {
    Column({ space: 8 }) {
      ForEach(this.items, (item: CheckItem) => {
        Row() {
          Toggle({ type: ToggleType.Checkbox, isOn: item.checked })
            .selectedColor($r('app.color.primary'))
            .onChange((isOn: boolean) => {
              item.checked = isOn
            })

          Text(item.name)
            .fontSize(16)
            .fontColor($r('app.color.text_primary'))
            .margin({ left: 12 })
        }
        .width('100%')
        .padding(16)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
      })
    }
    .padding(16)
  }
}

interface CheckItem {
  id: number
  name: string
  checked: boolean
}
```

### 3. 按钮式开关 (Button)

arkts
@Entry
@Component
struct ButtonToggleDemo {
  @State selectedMode: string = 'auto'

  build() {
    Column({ space: 16 }) {
      Text('灯光模式')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)

      Row({ space: 8 }) {
        Toggle({ type: ToggleType.Button, isOn: this.selectedMode === 'auto' })
          .selectedColor($r('app.color.primary'))
          .onChange((isOn: boolean) => {
            if (isOn) this.selectedMode = 'auto'
          }) {
          Text('自动')
            .fontSize(14)
            .fontColor(this.selectedMode === 'auto' 
              ? Color.White 
              : $r('app.color.text_secondary'))
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })
        }

        Toggle({ type: ToggleType.Button, isOn: this.selectedMode === 'day' })
          .selectedColor($r('app.color.primary'))
          .onChange((isOn: boolean) => {
            if (isOn) this.selectedMode = 'day'
          }) {
          Text('日间')
            .fontSize(14)
            .fontColor(this.selectedMode === 'day' 
              ? Color.White 
              : $r('app.color.text_secondary'))
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })
        }

        Toggle({ type: ToggleType.Button, isOn: this.selectedMode === 'night' })
          .selectedColor($r('app.color.primary'))
          .onChange((isOn: boolean) => {
            if (isOn) this.selectedMode = 'night'
          }) {
          Text('夜间')
            .fontSize(14)
            .fontColor(this.selectedMode === 'night' 
              ? Color.White 
              : $r('app.color.text_secondary'))
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })
        }
      }
    }
    .padding(16)
  }
}
```

### 4. 设置列表项

arkts
@Entry
@Component
struct SettingsListDemo {
  @State settings: SettingItem[] = [
    { key: 'notification', title: '推送通知', subtitle: '接收提醒和消息', enabled: true },
    { key: 'sound', title: '提示音', subtitle: '播放提醒声音', enabled: true },
    { key: 'vibrate', title: '振动', subtitle: '振动提醒', enabled: false },
    { key: 'autoSync', title: '自动同步', subtitle: '自动同步数据到云端', enabled: true }
  ]

  build() {
    Column() {
      ForEach(this.settings, (item: SettingItem, index: number) => {
        Row() {
          Column() {
            Text(item.title)
              .fontSize(16)
              .fontColor($r('app.color.text_primary'))
            Text(item.subtitle)
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 4 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Toggle({ type: ToggleType.Switch, isOn: item.enabled })
            .selectedColor($r('app.color.primary'))
            .onChange((isOn: boolean) => {
              this.settings[index].enabled = isOn
            })
        }
        .width('100%')
        .padding(16)

        if (index < this.settings.length - 1) {
          Divider()
            .color($r('app.color.divider'))
            .margin({ left: 16 })
        }
      })
    }
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .margin(16)
  }
}

interface SettingItem {
  key: string
  title: string
  subtitle: string
  enabled: boolean
}
```

### 5. 自定义样式开关

arkts
@Entry
@Component
struct CustomToggleDemo {
  @State isOn: boolean = false

  build() {
    Column({ space: 24 }) {
      // 自定义开关
      Row() {
        Text('智能模式')
        Blank()
        Row() {
          Text(this.isOn ? 'ON' : 'OFF')
            .fontSize(10)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.isOn ? $r('app.color.background') : $r('app.color.text_secondary'))
        }
        .width(52)
        .height(28)
        .backgroundColor(this.isOn ? $r('app.color.primary') : '#36e27b30')
        .borderRadius(14)
        .justifyContent(this.isOn ? FlexAlign.End : FlexAlign.Start)
        .padding({ left: 6, right: 6 })
        .animation({ duration: 200 })
        .onClick(() => {
          this.isOn = !this.isOn
        })
      }
      .width('100%')
      .padding(16)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(12)
    }
    .padding(16)
  }
}
```

### 6. Toggle类型对比

| 类型 | 样式 | 适用场景 |
|------|------|----------|
| Switch | 滑动开关 | 设置项开关 |
| Checkbox | 复选框 | 多选列表 |
| Button | 按钮 | 单选/多选按钮组 |

### 7. 常用属性

| 属性 | 类型 | 说明 |
|------|------|------|
| type | ToggleType | 开关类型 |
| isOn | boolean | 开关状态 |
| selectedColor | ResourceColor | 选中颜色 |
| switchPointColor | ResourceColor | 滑块颜色 |
| onChange | (isOn: boolean) => void | 状态变化回调 |

---

**关键点：** ToggleType.Switch用于设置开关，Checkbox用于多选，Button用于按钮组，selectedColor自定义选中颜色
