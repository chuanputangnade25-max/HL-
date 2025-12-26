# HarmonyOS AppStorage全局状态如何使用？跨页面数据共享指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要在多个页面间共享数据
- 不清楚AppStorage的使用方法
- 希望了解全局状态管理方案

## 期望获取的帮助

希望了解HarmonyOS AppStorage的使用方法，实现跨页面数据共享

---

## 解决方案

### 1. AppStorage基础用法

arkts
// 设置值
AppStorage.setOrCreate('userName', '张三')
AppStorage.setOrCreate('isLoggedIn', true)
AppStorage.setOrCreate('userAge', 25)

// 获取值
const userName = AppStorage.get<string>('userName')
const isLoggedIn = AppStorage.get<boolean>('isLoggedIn')

// 检查是否存在
const hasUser = AppStorage.has('userName')

// 删除
AppStorage.delete('userName')
```

### 2. 在组件中使用 @StorageLink

arkts
@Entry
@Component
struct PageA {
  // 双向绑定：组件修改会同步到AppStorage
  @StorageLink('userName') userName: string = ''
  @StorageLink('isLoggedIn') isLoggedIn: boolean = false

  build() {
    Column() {
      Text(`用户名: ${this.userName}`)
      
      Button('修改用户名')
        .onClick(() => {
          this.userName = '李四'  // 自动同步到AppStorage
        })
      
      Button('登录')
        .onClick(() => {
          this.isLoggedIn = true
        })
    }
  }
}
```

### 3. 使用 @StorageProp（单向绑定）

arkts
@Entry
@Component
struct PageB {
  // 单向绑定：只读取AppStorage的值，组件修改不会同步回去
  @StorageProp('userName') userName: string = ''

  build() {
    Column() {
      Text(`用户名: ${this.userName}`)
      
      // 修改只影响本地，不会同步到AppStorage
      Button('本地修改')
        .onClick(() => {
          this.userName = '本地值'
        })
    }
  }
}
```

### 4. 存储复杂对象

arkts
// 定义数据类
class UserInfo {
  name: string = ''
  age: number = 0
  avatar: string = ''
}

// 初始化
const user = new UserInfo()
user.name = '张三'
user.age = 25
AppStorage.setOrCreate('userInfo', user)

// 在组件中使用
@Entry
@Component
struct ProfilePage {
  @StorageLink('userInfo') userInfo: UserInfo = new UserInfo()

  build() {
    Column() {
      Text(`姓名: ${this.userInfo.name}`)
      Text(`年龄: ${this.userInfo.age}`)
      
      Button('修改年龄')
        .onClick(() => {
          this.userInfo.age = 26
        })
    }
  }
}
```

### 5. 配合Preferences持久化

arkts
import { preferences } from '@kit.ArkData'
import { common } from '@kit.AbilityKit'

class GlobalStore {
  private static STORE_NAME = 'global_store'

  // 初始化：从Preferences加载到AppStorage
  static async init(context: common.UIAbilityContext): Promise<void> {
    try {
      const store = await preferences.getPreferences(context, this.STORE_NAME)
      
      // 加载用户名
      const userName = await store.get('userName', '') as string
      AppStorage.setOrCreate('userName', userName)
      
      // 加载登录状态
      const isLoggedIn = await store.get('isLoggedIn', false) as boolean
      AppStorage.setOrCreate('isLoggedIn', isLoggedIn)
      
    } catch (err) {
      console.error('GlobalStore init error:', err)
    }
  }

  // 保存：从AppStorage同步到Preferences
  static async save(context: common.UIAbilityContext): Promise<void> {
    try {
      const store = await preferences.getPreferences(context, this.STORE_NAME)
      
      const userName = AppStorage.get<string>('userName') ?? ''
      const isLoggedIn = AppStorage.get<boolean>('isLoggedIn') ?? false
      
      await store.put('userName', userName)
      await store.put('isLoggedIn', isLoggedIn)
      await store.flush()
      
    } catch (err) {
      console.error('GlobalStore save error:', err)
    }
  }
}
```

### 6. 在EntryAbility中初始化

arkts
import { UIAbility, AbilityConstant, Want } from '@kit.AbilityKit'

export default class EntryAbility extends UIAbility {
  async onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): Promise<void> {
    // 初始化全局状态
    await GlobalStore.init(this.context)
  }

  onWindowStageDestroy(): void {
    // 应用退出时保存
    GlobalStore.save(this.context)
  }
}
```

### 7. @StorageLink vs @StorageProp

| 特性 | @StorageLink | @StorageProp |
|------|--------------|--------------|
| 绑定方向 | 双向 | 单向 |
| 组件修改 | 同步到AppStorage | 不同步 |
| AppStorage修改 | 同步到组件 | 同步到组件 |
| 适用场景 | 需要修改全局状态 | 只读取全局状态 |

### 8. 注意事项

arkts
// ❌ 错误：直接修改对象属性可能不触发更新
this.userInfo.name = '新名字'

// ✅ 正确：创建新对象触发更新
const newUser = new UserInfo()
newUser.name = '新名字'
newUser.age = this.userInfo.age
this.userInfo = newUser

// 或者使用 @Observed 装饰类
@Observed
class UserInfo {
  name: string = ''
  age: number = 0
}
```

---

**关键点：** @StorageLink双向绑定，@StorageProp单向绑定，复杂对象需要整体替换或使用@Observed
