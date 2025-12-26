# SymbolGlyph 系统图标如何使用

## 问题描述
如何使用 HarmonyOS 系统内置的 SymbolGlyph 图标组件？

## 解决方案
使用 `SymbolGlyph` 组件配合系统图标资源 `$r('sys.symbol.xxx')`，支持颜色、大小、动效等自定义。

## 代码示例

### 基础用法

```typescript
@Component
struct SymbolGlyphBasic {
  build() {
    Column({ space: 20 }) {
      // 基础图标
      Row({ space: 16 }) {
        SymbolGlyph($r('sys.symbol.house'))
          .fontSize(24)
          .fontColor(['#36e27b'])
        
        SymbolGlyph($r('sys.symbol.heart'))
          .fontSize(24)
          .fontColor(['#ef4444'])
        
        SymbolGlyph($r('sys.symbol.star'))
          .fontSize(24)
          .fontColor(['#eab308'])
        
        SymbolGlyph($r('sys.symbol.bell'))
          .fontSize(24)
          .fontColor(['#3b82f6'])
      }
      
      // 不同大小
      Row({ space: 16 }) {
        SymbolGlyph($r('sys.symbol.fish'))
          .fontSize(16)
          .fontColor([$r('app.color.primary')])
        
        SymbolGlyph($r('sys.symbol.fish'))
          .fontSize(24)
          .fontColor([$r('app.color.primary')])
        
        SymbolGlyph($r('sys.symbol.fish'))
          .fontSize(32)
          .fontColor([$r('app.color.primary')])
        
        SymbolGlyph($r('sys.symbol.fish'))
          .fontSize(48)
          .fontColor([$r('app.color.primary')])
      }
    }
    .width('100%')
    .padding(20)
  }
}
```

### 填充样式

```typescript
@Component
struct SymbolGlyphStyles {
  build() {
    Column({ space: 20 }) {
      // 线性图标（默认）
      Row({ space: 8 }) {
        SymbolGlyph($r('sys.symbol.heart'))
          .fontSize(32)
          .fontColor(['#ef4444'])
          .renderingStrategy(SymbolRenderingStrategy.SINGLE)
        
        Text('线性')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
      }
      
      // 填充图标
      Row({ space: 8 }) {
        SymbolGlyph($r('sys.symbol.heart_fill'))
          .fontSize(32)
          .fontColor(['#ef4444'])
        
        Text('填充')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
      }
      
      // 多色图标
      Row({ space: 8 }) {
        SymbolGlyph($r('sys.symbol.heart_circle_fill'))
          .fontSize(32)
          .fontColor(['#ef4444', '#ffffff'])
          .renderingStrategy(SymbolRenderingStrategy.MULTIPLE_COLOR)
        
        Text('多色')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
      }
    }
    .width('100%')
    .padding(20)
  }
}
```

### 图标动效

```typescript
@Component
struct SymbolGlyphAnimation {
  @State isCollected: boolean = false
  @State isPlaying: boolean = false
  @State bellTrigger: number = 0
  
  build() {
    Column({ space: 24 }) {
      // 收藏动效（替换效果）
      Row({ space: 12 }) {
        SymbolGlyph(this.isCollected ? $r('sys.symbol.heart_fill') : $r('sys.symbol.heart'))
          .fontSize(32)
          .fontColor([this.isCollected ? '#ef4444' : '#9eb7a8'])
          .symbolEffect(new ReplaceSymbolEffect(EffectScope.WHOLE), this.isCollected)
          .onClick(() => {
            this.isCollected = !this.isCollected
          })
        
        Text(this.isCollected ? '已收藏' : '收藏')
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
      }
      
      // 播放动效
      Row({ space: 12 }) {
        SymbolGlyph(this.isPlaying ? $r('sys.symbol.pause_fill') : $r('sys.symbol.play_fill'))
          .fontSize(32)
          .fontColor(['#36e27b'])
          .symbolEffect(new ReplaceSymbolEffect(EffectScope.WHOLE), true)
          .onClick(() => {
            this.isPlaying = !this.isPlaying
          })
        
        Text(this.isPlaying ? '暂停' : '播放')
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
      }
      
      // 铃铛摇摆动效
      Row({ space: 12 }) {
        SymbolGlyph($r('sys.symbol.bell'))
          .fontSize(32)
          .fontColor(['#f97316'])
          .symbolEffect(new BounceSymbolEffect(EffectScope.WHOLE), this.bellTrigger)
          .onClick(() => {
            this.bellTrigger++
          })
        
        Text('点击摇铃')
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
      }
    }
    .width('100%')
    .padding(20)
  }
}
```

### 常用图标列表

```typescript
@Component
struct CommonSymbols {
  private symbols: Array<{ name: string, icon: Resource }> = [
    { name: '首页', icon: $r('sys.symbol.house') },
    { name: '搜索', icon: $r('sys.symbol.magnifyingglass') },
    { name: '设置', icon: $r('sys.symbol.gearshape') },
    { name: '用户', icon: $r('sys.symbol.person') },
    { name: '消息', icon: $r('sys.symbol.message') },
    { name: '通知', icon: $r('sys.symbol.bell') },
    { name: '收藏', icon: $r('sys.symbol.heart') },
    { name: '分享', icon: $r('sys.symbol.square_and_arrow_up') },
    { name: '添加', icon: $r('sys.symbol.plus') },
    { name: '删除', icon: $r('sys.symbol.trash') },
    { name: '编辑', icon: $r('sys.symbol.pencil') },
    { name: '相机', icon: $r('sys.symbol.camera') },
    { name: '图片', icon: $r('sys.symbol.photo') },
    { name: '位置', icon: $r('sys.symbol.location') },
    { name: '时间', icon: $r('sys.symbol.clock') },
    { name: '日历', icon: $r('sys.symbol.calendar') },
    { name: '播放', icon: $r('sys.symbol.play_fill') },
    { name: '暂停', icon: $r('sys.symbol.pause_fill') },
    { name: '上一首', icon: $r('sys.symbol.backward_end_fill') },
    { name: '下一首', icon: $r('sys.symbol.forward_end_fill') },
    { name: '返回', icon: $r('sys.symbol.chevron_left') },
    { name: '前进', icon: $r('sys.symbol.chevron_right') },
    { name: '展开', icon: $r('sys.symbol.chevron_down') },
    { name: '收起', icon: $r('sys.symbol.chevron_up') }
  ]
  
  build() {
    Column() {
      Text('常用系统图标')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 16 })
      
      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(this.symbols, (item: { name: string, icon: Resource }) => {
          Column({ space: 4 }) {
            SymbolGlyph(item.icon)
              .fontSize(24)
              .fontColor([$r('app.color.text_primary')])
            
            Text(item.name)
              .fontSize(10)
              .fontColor($r('app.color.text_secondary'))
          }
          .width(60)
          .height(60)
          .margin(4)
          .justifyContent(FlexAlign.Center)
          .backgroundColor($r('app.color.surface'))
          .borderRadius(8)
        })
      }
    }
    .width('100%')
    .padding(16)
  }
}
```

### 养鱼宝功能图标

```typescript
@Component
struct FishAppIcons {
  build() {
    Column({ space: 16 }) {
      Text('功能入口')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
      
      Row({ space: 0 }) {
        this.FunctionItem('喂食', $r('sys.symbol.fork_knife'), '#f97316')
        this.FunctionItem('换水', $r('sys.symbol.drop'), '#14b8a6')
        this.FunctionItem('测水', $r('sys.symbol.testtube_2'), '#a855f7')
        this.FunctionItem('提醒', $r('sys.symbol.bell'), '#3b82f6')
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceAround)
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
  }
  
  @Builder
  FunctionItem(title: string, icon: Resource, color: string) {
    Column({ space: 8 }) {
      Column() {
        SymbolGlyph(icon)
          .fontSize(24)
          .fontColor([color])
      }
      .width(48)
      .height(48)
      .borderRadius(24)
      .backgroundColor(color + '20')
      .justifyContent(FlexAlign.Center)
      
      Text(title)
        .fontSize(12)
        .fontColor($r('app.color.text_primary'))
    }
  }
}
```

### 底部导航栏

```typescript
@Component
struct BottomNavWithSymbol {
  @State currentIndex: number = 0
  
  private tabs: Array<{ title: string, icon: Resource, activeIcon: Resource }> = [
    { title: '首页', icon: $r('sys.symbol.house'), activeIcon: $r('sys.symbol.house_fill') },
    { title: '鱼缸', icon: $r('sys.symbol.square_stack_3d_up'), activeIcon: $r('sys.symbol.square_stack_3d_up_fill') },
    { title: '发现', icon: $r('sys.symbol.safari'), activeIcon: $r('sys.symbol.safari_fill') },
    { title: '我的', icon: $r('sys.symbol.person'), activeIcon: $r('sys.symbol.person_fill') }
  ]
  
  build() {
    Row() {
      ForEach(this.tabs, (tab: { title: string, icon: Resource, activeIcon: Resource }, index: number) => {
        Column({ space: 4 }) {
          SymbolGlyph(index === this.currentIndex ? tab.activeIcon : tab.icon)
            .fontSize(24)
            .fontColor([index === this.currentIndex ? '#36e27b' : '#9eb7a8'])
            .symbolEffect(new ReplaceSymbolEffect(EffectScope.WHOLE), index === this.currentIndex)
          
          Text(tab.title)
            .fontSize(10)
            .fontColor(index === this.currentIndex ? '#36e27b' : '#9eb7a8')
        }
        .layoutWeight(1)
        .height(56)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.currentIndex = index
        })
      })
    }
    .width('100%')
    .backgroundColor($r('app.color.surface'))
  }
}
```

## 关键点说明

1. **图标资源**：使用 `$r('sys.symbol.xxx')` 引用系统图标

2. **fontColor**：颜色数组格式 `[颜色1, 颜色2, ...]`
   - 单色图标只需一个颜色
   - 多色图标需要多个颜色

3. **renderingStrategy**：渲染策略
   - `SINGLE`：单色渲染
   - `MULTIPLE_COLOR`：多色渲染
   - `MULTIPLE_OPACITY`：多透明度渲染

4. **symbolEffect**：图标动效
   - `ReplaceSymbolEffect`：替换效果
   - `BounceSymbolEffect`：弹跳效果
   - `PulseSymbolEffect`：脉冲效果

## 适用场景
- 导航栏图标
- 功能入口图标
- 操作按钮图标
- 状态指示图标
- 播放控制图标
