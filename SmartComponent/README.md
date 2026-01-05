# SmartComponent

一个功能丰富的 HarmonyOS ArkUI 组件库，提供开箱即用的 UI 组件。

## 简介

SmartComponent 是一个专为 HarmonyOS 应用开发设计的组件库，包含多种常用的 UI 组件，帮助开发者快速构建美观、流畅的应用界面。

## 组件列表

### FloatingTabBar - 悬浮Tab栏

一个功能完整的悬浮底部导航栏组件，包含：

- 🎨 玻璃拟态效果 Tab 栏
- 🔄 滑动指示器动画
- 💫 AI 气泡按钮（带呼吸动画）
- 💬 提示气泡（可自定义内容）
- 🔍 搜索栏（支持语音输入回调）
- 🎯 高度可定制的主题配置

## 安装方式

### 方式一：Git 远程依赖（推荐）

在项目的 `oh-package.json5` 中添加依赖：

**GitHub:**
```json5
{
  "dependencies": {
    "smartcomponent": "git+https://github.com/chuanputangnade25-max/HL-.git"
  }
}
```

**Gitee（国内推荐）:**
```json5
{
  "dependencies": {
    "smartcomponent": "git+https://gitee.com/hl3328/ohph_-component.git"
  }
}
```

指定版本：
```json5
{
  "dependencies": {
    "smartcomponent": "git+https://gitee.com/hl3328/ohph_-component.git#v1.0.0"
  }
}
```

然后执行：

```bash
ohpm install
```

### 方式二：本地依赖

```json5
{
  "dependencies": {
    "smartcomponent": "file:../SmartComponent"
  }
}
```

## 使用示例

### FloatingTabBar 基础用法

```typescript
import {
  FloatingTabBar,
  TabItemConfig,
  SearchCallback,
  BubbleContentProvider,
  FloatingTabTheme
} from 'smartcomponent'

@Entry
@Component
struct MyPage {
  @State currentIndex: number = 0

  // Tab配置
  private tabItems: TabItemConfig[] = [
    new TabItemConfig('首页', $r('app.media.ic_home'), 0),
    new TabItemConfig('发现', $r('app.media.ic_discover'), 1),
    new TabItemConfig('消息', $r('app.media.ic_message'), 2),
    new TabItemConfig('我的', $r('app.media.ic_profile'), 3)
  ]

  // 搜索回调
  private searchCallback: SearchCallback = {
    onSearch: (keyword: string) => {
      console.info('搜索:', keyword)
    },
    onVoiceStart: () => {
      console.info('开始语音')
    },
    onVoiceEnd: () => {
      console.info('结束语音')
    }
  }

  // 气泡内容
  private bubbleProvider: BubbleContentProvider = {
    getContent: () => '这是提示内容',
    getTitle: () => '提示',
    getTitleIcon: () => '💡'
  }

  build() {
    Stack() {
      // 页面内容
      Column() {
        Text(`当前Tab: ${this.currentIndex}`)
      }
      .width('100%')
      .height('100%')

      // 悬浮Tab栏
      FloatingTabBar({
        tabItems: this.tabItems,
        currentIndex: $currentIndex,
        bubbleIcon: $r('app.media.bubble'),
        searchCallback: this.searchCallback,
        bubbleContentProvider: this.bubbleProvider,
        onTabChange: (index: number) => {
          console.info('切换到:', index)
        }
      })
    }
  }
}
```

### 自定义主题

```typescript
// 创建自定义主题
private customTheme: FloatingTabTheme = new FloatingTabTheme()

// 在 aboutToAppear 中修改主题属性
aboutToAppear() {
  this.customTheme.primaryColor = '#007AFF'
  this.customTheme.backgroundColor = '#FFFFFF'
  this.customTheme.textPrimary = '#000000'
}

// 使用自定义主题
FloatingTabBar({
  tabItems: this.tabItems,
  currentIndex: $currentIndex,
  theme: this.customTheme,
  // ...
})
```

## API 文档

### TabItemConfig

| 属性 | 类型 | 说明 |
|------|------|------|
| title | string | Tab 标题 |
| icon | Resource | Tab 图标资源 |
| index | number | Tab 索引 |

### SearchCallback

| 方法 | 类型 | 说明 |
|------|------|------|
| onSearch | (keyword: string) => void | 搜索回调 |
| onVoiceStart | () => void | 语音开始回调（可选） |
| onVoiceEnd | () => void | 语音结束回调（可选） |

### BubbleContentProvider

| 方法 | 类型 | 说明 |
|------|------|------|
| getContent | () => string | 获取气泡内容 |
| getTitle | () => string | 获取标题（可选） |
| getTitleIcon | () => string | 获取标题图标（可选） |

### FloatingTabTheme

| 属性 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| primaryColor | ResourceColor | '#36e27b' | 主题色 |
| backgroundColor | ResourceColor | '#ffffff' | 背景色 |
| textPrimary | ResourceColor | '#1a1a1a' | 主文字颜色 |
| textSecondary | ResourceColor | '#666666' | 次要文字颜色 |
| surfaceColor | ResourceColor | '#f5f5f5' | 表面颜色 |
| dividerColor | ResourceColor | '#e0e0e0' | 分割线颜色 |

## 兼容性

- HarmonyOS NEXT
- API Version 12+
- ArkTS 5.0+

## 许可证

MIT License

## 联系方式

如有问题或建议，欢迎提交 Issue。
