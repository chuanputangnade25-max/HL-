# HarmonyOS @Provide和@Consume跨组件通信如何使用？依赖注入指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要在祖先和后代组件间共享数据
- 不想通过props层层传递
- 希望了解跨层级组件通信方案

## 期望获取的帮助

希望了解HarmonyOS @Provide/@Consume的使用方法，实现跨组件数据共享

---

## 解决方案

### 1. 基础用法

arkts
// 祖先组件 - 提供数据
@Entry
@Component
struct ParentPage {
  @Provide('theme') currentTheme: string = 'dark'
  @Provide('primaryColor') primaryColor: string = '#36e27b'

  build() {
    Column() {
      Text('父组件')
      ChildComponent()
    }
  }
}

// 后代组件 - 消费数据
@Component
struct ChildComponent {
  @Consume('theme') currentTheme: string
  @Consume('primaryColor') primaryColor: string

  build() {
    Column() {
      Text(`当前主题: ${this.currentTheme}`)
        .fontColor(this.primaryColor)
      
      GrandChildComponent()
    }
  }
}

// 孙组件 - 也可以消费
@Component
struct GrandChildComponent {
  @Consume('theme') currentTheme: string

  build() {
    Text(`孙组件主题: ${this.currentTheme}`)
  }
}
```

### 2. 双向绑定

arkts
@Entry
@Component
struct ThemeProvider {
  @Provide('isDarkMode') isDarkMode: boolean = true

  build() {
    Column() {
      Text(`当前模式: ${this.isDarkMode ? '深色' : '浅色'}`)
      
      // 父组件修改
      Button('切换主题')
        .onClick(() => {
          this.isDarkMode = !this.isDarkMode
        })
      
      ThemeConsumer()
    }
  }
}

@Component
struct ThemeConsumer {
  @Consume('isDarkMode') isDarkMode: boolean

  build() {
    Column() {
      Text(`子组件: ${this.isDarkMode ? '深色' : '浅色'}`)
      
      // 子组件也可以修改，会同步到父组件
      Button('子组件切换')
        .onClick(() => {
          this.isDarkMode = !this.isDarkMode
        })
    }
  }
}
```

### 3. 提供复杂对象

arkts
@Observed
class UserInfo {
  name: string = ''
  avatar: string = ''
  level: number = 1
}

@Entry
@Component
struct UserProvider {
  @Provide('userInfo') userInfo: UserInfo = new UserInfo()

  aboutToAppear(): void {
    this.userInfo.name = '养鱼达人'
    this.userInfo.level = 5
  }

  build() {
    Column() {
      UserProfile()
      UserSettings()
    }
  }
}

@Component
struct UserProfile {
  @Consume('userInfo') userInfo: UserInfo

  build() {
    Row() {
      Text(this.userInfo.name)
      Text(`Lv.${this.userInfo.level}`)
    }
  }
}

@Component
struct UserSettings {
  @Consume('userInfo') userInfo: UserInfo

  build() {
    Column() {
      Button('升级')
        .onClick(() => {
          this.userInfo.level++  // @Observed类可直接修改
        })
    }
  }
}
```

### 4. 提供方法/回调

arkts
// 定义回调类型
type RefreshCallback = () => void

@Entry
@Component
struct DataProvider {
  @Provide('onRefresh') onRefresh: RefreshCallback = () => {
    this.loadData()
  }
  
  @State data: string[] = []

  private loadData(): void {
    console.info('刷新数据...')
    this.data = ['新数据1', '新数据2']
  }

  build() {
    Column() {
      RefreshButton()
      
      ForEach(this.data, (item: string) => {
        Text(item)
      })
    }
  }
}

@Component
struct RefreshButton {
  @Consume('onRefresh') onRefresh: RefreshCallback

  build() {
    Button('刷新')
      .onClick(() => {
        this.onRefresh()
      })
  }
}
```

### 5. 实际应用：全局配置

arkts
@Observed
class AppConfig {
  language: string = 'zh-CN'
  fontSize: number = 14
  enableNotification: boolean = true
}

@Entry
@Component
struct App {
  @Provide('config') config: AppConfig = new AppConfig()

  build() {
    Column() {
      HomePage()
    }
  }
}

@Component
struct HomePage {
  @Consume('config') config: AppConfig

  build() {
    Column() {
      Text('首页')
        .fontSize(this.config.fontSize)
      
      SettingsPanel()
    }
  }
}

@Component
struct SettingsPanel {
  @Consume('config') config: AppConfig

  build() {
    Column() {
      Row() {
        Text('字体大小')
        Slider({ value: this.config.fontSize, min: 12, max: 20 })
          .onChange((value: number) => {
            this.config.fontSize = value
          })
      }
      
      Row() {
        Text('启用通知')
        Toggle({ isOn: this.config.enableNotification })
          .onChange((isOn: boolean) => {
            this.config.enableNotification = isOn
          })
      }
    }
  }
}
```

### 6. @Provide vs @State + @Prop

| 特性 | @Provide/@Consume | @State + @Prop |
|------|-------------------|----------------|
| 传递层级 | 跨任意层级 | 仅父子组件 |
| 绑定方向 | 双向 | @Prop单向 |
| 使用场景 | 全局配置、主题 | 局部数据传递 |
| 性能 | 略低 | 较高 |

### 7. 别名用法

arkts
// 使用别名避免命名冲突
@Entry
@Component
struct Provider {
  @Provide('aquariumCount') count: number = 3

  build() {
    Column() {
      Consumer()
    }
  }
}

@Component
struct Consumer {
  // 使用别名，本地变量名可以不同
  @Consume('aquariumCount') myCount: number

  build() {
    Text(`鱼缸数量: ${this.myCount}`)
  }
}
```

### 8. 注意事项

| 注意点 | 说明 |
|--------|------|
| 必须配对 | @Provide和@Consume必须使用相同的key |
| 类型一致 | 提供和消费的数据类型必须一致 |
| 初始化 | @Consume不需要初始值，从@Provide获取 |
| 作用域 | 只在组件树内有效，不跨页面 |

---

**关键点：** @Provide在祖先组件提供数据，@Consume在后代组件消费，支持双向绑定，适合全局配置场景
