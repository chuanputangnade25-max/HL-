# HarmonyOS 开发技术详解

> 念安的项目技术文档 - 让你一看就会，一用就对

## 目录

1. [ArkUI 组件使用](#1-arkui-组件使用)
2. [系统 API 和 Kit](#2-系统-api-和-kit)
3. [拖动删除效果](#3-拖动删除效果)
4. [动画效果](#4-动画效果)
5. [语音转文字 (ASR)](#5-语音转文字-asr)
6. [文字转语音 (TTS)](#6-文字转语音-tts)
7. [图片转文字 (OCR)](#7-图片转文字-ocr)
8. [文档扫描 (DocumentScanner)](#8-文档扫描-documentscanner)
9. [Form Kit 卡片开发](#9-form-kit-卡片开发)
10. [ArkWeb 网页组件](#10-arkweb-网页组件)
11. [ECharts 图表集成](#11-echarts-图表集成)
12. [MPChart 原生图表](#12-mpchart-原生图表)
13. [数据持久化方案](#13-数据持久化方案)
14. [主题管理实现](#14-主题管理实现)
15. [核心算法实现](#15-核心算法实现)
16. [ArkTS 常见错误与解决方案](#16-arkts-常见错误与解决方案)
17. [高德地图 SDK 开发](#17-高德地图-sdk-开发)
18. [华为原生地图 (Map Kit) 开发](#18-华为原生地图-map-kit-开发)
19. [系统提醒通知 (Reminder Agent)](#19-系统提醒通知-reminder-agent)
20. [蓝牙 BLE 开发](#20-蓝牙-ble-开发)

---

## 1. ArkUI 组件使用

### 1.1 布局容器

```typescript
// Column - 垂直布局
Column() {
  Text('标题')
  Text('内容')
}
.width('100%')
.padding(16)
.alignItems(HorizontalAlign.Start)  // 子元素左对齐

// Row - 水平布局
Row() {
  Text('左')
  Blank()  // 弹性空白，撑开两端
  Text('右')
}
.width('100%')
.justifyContent(FlexAlign.SpaceBetween)

// Stack - 层叠布局（用于遮罩、角标）
Stack() {
  Image($r('app.media.avatar'))
  Circle().fill('#ef4444').position({ x: 28, y: 28 })  // 红点角标
}

// Scroll - 滚动容器
Scroll() {
  Column() { /* 长内容 */ }
}
.scrollable(ScrollDirection.Vertical)
.scrollBar(BarState.Off)

// Flex - 弹性布局（标签换行）
Flex({ wrap: FlexWrap.Wrap }) {
  ForEach(this.tags, (tag: string) => {
    Text(tag).margin(4)
  })
}
```

### 1.2 基础组件速查表

| 组件 | 用途 | 使用场景 |
|------|------|----------|
| `Column` | 垂直布局容器 | 页面主体结构、卡片内容排列 |
| `Row` | 水平布局容器 | 工具栏、按钮组、标签行 |
| `Stack` | 层叠布局容器 | 侧边栏覆盖、弹窗遮罩、FAB按钮定位 |
| `Flex` | 弹性布局容器 | 标签换行显示（FlexWrap.Wrap） |
| `Scroll` | 滚动容器 | 长内容页面、分类标签横向滚动 |
| `Text` | 文本显示 | 标题、内容、标签、按钮文字 |
| `Image` | 图片显示 | 图标（SVG）、头像、装饰图 |
| `Divider` | 分割线 | 列表分隔、区域分隔 |
| `Blank` | 空白占位 | 弹性布局中的空白填充 |
| `LoadingProgress` | 加载指示器 | 数据加载中状态 |
| `Button` | 按钮 | 提交、确认、操作按钮 |
| `TextInput` | 文本输入框 | 搜索框、笔记输入、填空题答案 |
| `Toggle` | 开关 | 设置页面的开关选项 |

### 1.3 列表渲染

```typescript
// ForEach 遍历数组
ForEach(this.dataList, (item: DataType, index: number) => {
  this.ItemBuilder(item)
}, (item: DataType) => item.id.toString())  // 第三个参数是 key 生成函数
```

### 1.4 @Builder 复用 UI 片段

```typescript
@Component
struct MyPage {
  // 定义 Builder
  @Builder
  CardItem(icon: string, title: string, color: string) {
    Row() {
      Text(icon).fontSize(20)
        .width(40).height(40)
        .backgroundColor(color + '20')
        .borderRadius(20)
        .textAlign(TextAlign.Center)
      Text(title).fontSize(14).margin({ left: 12 })
    }
    .padding(12)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(12)
  }

  build() {
    Column() {
      // 调用 Builder（注意用 this.）
      this.CardItem('🐟', '喂食提醒', '#36e27b')
      this.CardItem('💧', '换水提醒', '#3b82f6')
    }
  }
}
```

### 1.5 Tabs 底部导航

```typescript
@Entry
@Component
struct Index {
  @State currentIndex: number = 0

  @Builder
  TabBarItem(title: string, icon: Resource, index: number) {
    Column() {
      Image(icon).width(24).height(24)
        .fillColor(this.currentIndex === index ? $r('app.color.primary') : $r('app.color.text_secondary'))
      Text(title).fontSize(10)
        .fontColor(this.currentIndex === index ? $r('app.color.primary') : $r('app.color.text_secondary'))
    }
  }

  build() {
    Tabs({ barPosition: BarPosition.End, index: this.currentIndex }) {
      TabContent() { HomePage() }
        .tabBar(this.TabBarItem('首页', $r('app.media.ic_home'), 0))
      TabContent() { ProfilePage() }
        .tabBar(this.TabBarItem('我的', $r('app.media.ic_person'), 1))
    }
    .barHeight(60)
    .scrollable(false)
    .onChange((index: number) => { this.currentIndex = index })
  }
}
```

### 1.6 高级组件

| 组件 | 用途 | 使用场景 |
|------|------|----------|
| `ForEach` | 列表渲染 | 题目列表、选项列表、分类列表 |
| `@Builder` | 自定义构建函数 | 复用UI片段（卡片、弹窗、菜单） |
| `bindMenu` | 绑定菜单 | 排序选项菜单 |

---

## 2. 系统 API 和 Kit

### 2.1 路由导航

```typescript
import router from '@ohos.router'

// 页面跳转
router.pushUrl({ url: 'pages/QuestionDetail', params: { bankId: 'jd' } })

// 获取路由参数
const params = router.getParams() as RouterParams

// 返回上一页
router.back()
```

### 2.2 弹窗提示

```typescript
import promptAction from '@ohos.promptAction'

// Toast 提示
promptAction.showToast({ message: '已收藏' })

// 确认对话框
promptAction.showDialog({
  title: '确认删除',
  message: '确定要删除吗？',
  buttons: [{ text: '取消' }, { text: '确定' }]
}).then((result) => {
  if (result.index === 1) { /* 执行删除 */ }
})
```

### 2.3 窗口管理

```typescript
import { window } from '@kit.ArkUI'

// 获取状态栏高度（适配刘海屏）
const windowClass = window.getLastWindow(getContext(this))
windowClass.then((win: window.Window): void => {
  const avoidArea = win.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM)
  this.statusBarHeight = px2vp(avoidArea.topRect.height)
})
```

### 2.4 剪贴板

```typescript
import pasteboard from '@ohos.pasteboard'

// 复制文本到剪贴板
const pasteboardData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, text)
const systemPasteboard = pasteboard.getSystemPasteboard()
systemPasteboard.setData(pasteboardData)
```

### 2.5 系统分享

```typescript
import { systemShare } from '@kit.ShareKit'
import { uniformTypeDescriptor as utd } from '@kit.ArkData'

// 分享文本
const shareData = new systemShare.SharedData({
  utd: utd.UniformDataType.TEXT,
  content: shareContent,
  title: '分享标题'
})
const controller = new systemShare.ShareController(shareData)
await controller.show(context, { previewMode: systemShare.SharePreviewMode.DETAIL })

// 分享图片
const shareData = new systemShare.SharedData({
  utd: utd.UniformDataType.IMAGE,
  uri: imageUri
})
```

### 2.6 组件截图

```typescript
import { componentSnapshot } from '@kit.ArkUI'
import { image } from '@kit.ImageKit'

// 截取组件为图片
componentSnapshot.get('componentId', (error: Error, pixelMap: image.PixelMap) => {
  // 处理截图结果
})

// 图片编码保存
const imagePackerApi = image.createImagePacker()
const arrayBuffer = await imagePackerApi.packing(pixelMap, { format: 'image/png', quality: 100 })
```

### 2.7 文件操作

```typescript
import fs from '@ohos.file.fs'
import fileUri from '@ohos.file.fileuri'

// 写入文件
const file = fs.openSync(filePath, fs.OpenMode.CREATE | fs.OpenMode.WRITE_ONLY)
fs.writeSync(file.fd, arrayBuffer)
fs.closeSync(file)

// 获取文件 URI
const uri = fileUri.getUriFromPath(filePath)
```

### 2.8 主题适配

```typescript
import { ConfigurationConstant } from '@kit.AbilityKit'

// 监听系统深色模式变化
updateSystemColorMode(colorMode: ConfigurationConstant.ColorMode): void {
  this.systemIsDark = colorMode === ConfigurationConstant.ColorMode.COLOR_MODE_DARK
}
```

---

## 3. 拖动删除效果

### 核心原理
通过 `GestureGroup` 组合长按手势和拖拽手势，实现"长按激活 → 拖拽移动 → 松手删除"的交互流程。

### 关键代码

```typescript
// 1. 定义状态变量
@State isDragging: boolean = false;           // 是否正在拖拽
@State draggingItemId: string = '';           // 正在拖拽的项目ID
@State isInDeleteZone: boolean = false;       // 是否在删除区域
@State showDeleteZone: boolean = false;       // 是否显示删除区域

// 2. 使用 @Observed 类追踪单项动画状态
@Observed
class WrongQuestionItem {
  translateX: number = 0;    // X轴偏移
  translateY: number = 0;    // Y轴偏移
  scaleVal: number = 1;      // 缩放值
  opacityVal: number = 1;    // 透明度
}
```

### 手势组合实现

```typescript
.gesture(
  GestureGroup(GestureMode.Sequence,  // 顺序执行：先长按，再拖拽
    // 第一步：长按触发
    LongPressGesture({ repeat: false, duration: 500 })
      .onAction(() => {
        this.isDragging = true;
        this.draggingItemId = item.question.id;
        this.showDeleteZone = true;  // 显示底部删除区域
      }),
    
    // 第二步：拖拽移动
    PanGesture({ fingers: 1, direction: PanDirection.All, distance: 1 })
      .onActionUpdate((event: GestureEvent) => {
        if (this.isDragging) {
          // 实时更新位置
          item.translateX = event.offsetX;
          item.translateY = event.offsetY;
          
          // 检测是否进入删除区域（向下拖拽超过150px）
          this.isInDeleteZone = event.offsetY > 150;
        }
      })
      .onActionEnd(() => {
        if (this.isInDeleteZone) {
          // 在删除区域松手 → 执行删除
          this.deleteItemWithAnimation(item);
        } else {
          // 不在删除区域 → 弹回原位
          this.getUIContext()?.animateTo({ curve: curves.springMotion() }, () => {
            item.translateX = 0;
            item.translateY = 0;
          });
        }
        // 重置状态
        this.isDragging = false;
        this.showDeleteZone = false;
      })
  )
)
```

### 删除区域 UI

```typescript
@Builder
DeleteZone() {
  Column() {
    Image(this.isInDeleteZone ? $r('app.media.Selectanddelete') : $r('app.media.delete'))
      .width(this.isInDeleteZone ? 48 : 36)
      .height(this.isInDeleteZone ? 48 : 36)
      .fillColor(this.isInDeleteZone ? ThemeColors.ERROR : ThemeColors.TEXT_HINT)
      .animation({ duration: 200, curve: Curve.EaseOut })

    Text(this.isInDeleteZone ? '松手删除' : '拖到这里删除')
      .fontSize(14)
      .fontColor(this.isInDeleteZone ? ThemeColors.ERROR : ThemeColors.TEXT_HINT)
  }
  .width('100%')
  .height(100)
  .justifyContent(FlexAlign.Center)
  .backgroundColor(this.isInDeleteZone ? 'rgba(255, 77, 79, 0.15)' : 'rgba(0, 0, 0, 0.05)')
  .position({ x: 0, y: '100%' })
  .translate({ y: -100 })  // 固定在底部
}
```

### 使用要点
- `GestureMode.Sequence` 确保手势按顺序执行
- `@Observed` + `@ObjectLink` 实现单项状态追踪
- `curves.springMotion()` 提供弹性回弹效果
- 删除区域使用 `position` + `translate` 固定在底部

---

## 4. 动画效果

### 4.1 入场动画（列表项依次出现）

```typescript
// 动画常量
const ENTRY_INTERVAL: number = 30;   // 每项延迟间隔(ms)
const ENTRY_DURATION: number = 300;  // 动画时长(ms)

// 包装组件实现入场动画
@Component
struct WrongItemAnimWrapper {
  @ObjectLink item: WrongQuestionItem;
  @Prop index: number = 0;

  build() {
    Column() {
      // 内容
    }
    .transition(
      TransitionEffect.OPACITY
        .combine(TransitionEffect.scale({ x: 0.5, y: 0.5 }))
        .animation({ 
          duration: ENTRY_DURATION, 
          curve: Curve.Friction, 
          delay: ENTRY_INTERVAL * this.index  // 关键：根据索引延迟
        })
    )
  }
}

// 触发入场动画
private triggerEntryAnimation(): void {
  this.getUIContext()?.animateTo({
    duration: ENTRY_DURATION + ENTRY_INTERVAL * (this.wrongItems.length - 1),
    curve: Curve.Friction
  }, () => {
    this.showList = true;  // 切换状态触发 transition
  });
}
```

### 4.2 飞走动画（两阶段动画）

```typescript
/**
 * 飞走动画：先向右移动80px，再向左滑出屏幕
 */
private async flyAwayAndRemove(questionId: string): Promise<void> {
  const targetItem = this.wrongItems.find(i => i.question.id === questionId);
  if (!targetItem) return;

  const phase1Duration = 300;  // 阶段1时长
  const phase2Duration = 400;  // 阶段2时长
  const rightOffset = 80;      // 向右偏移
  const leftOffset = -500;     // 向左滑出

  // 创建动画器
  const animatorOption: AnimatorOptions = {
    duration: phase1Duration + phase2Duration,
    easing: 'linear',
    iterations: 1,
    fill: 'forwards',
    begin: 0,
    end: 100  // 用百分比控制进度
  };

  const animator = this.getUIContext()?.createAnimator(animatorOption);
  
  animator.onFrame = (progress: number) => {
    const phase1End = (phase1Duration / (phase1Duration + phase2Duration)) * 100;

    if (progress <= phase1End) {
      // 阶段1：向右移动（缓出效果）
      const phase1Progress = progress / phase1End;
      const easeOut = 1 - Math.pow(1 - phase1Progress, 3);
      targetItem.translateX = rightOffset * easeOut;
    } else {
      // 阶段2：向左滑出（缓入效果）
      const phase2Progress = (progress - phase1End) / (100 - phase1End);
      const easeIn = Math.pow(phase2Progress, 2);
      targetItem.translateX = rightOffset + (leftOffset - rightOffset) * easeIn;
      targetItem.opacityVal = 1 - phase2Progress * 0.5;  // 逐渐变淡
    }
  };

  animator.onFinish = () => {
    // 动画完成后从列表移除
    this.wrongItems = this.wrongItems.filter(i => i.question.id !== questionId);
  };

  animator.play();
}
```

### 4.3 删除缩放动画

```typescript
private async deleteItemWithAnimation(item: WrongQuestionItem): Promise<void> {
  // 播放缩放+淡出动画
  this.getUIContext()?.animateTo({
    duration: 300,
    curve: Curve.EaseIn
  }, () => {
    item.scaleVal = 0;
    item.opacityVal = 0;
  });

  // 等待动画完成后删除数据
  setTimeout(async () => {
    await answerRecordService.markAsMastered(item.question.id);
    this.wrongItems = this.wrongItems.filter(i => i.question.id !== item.question.id);
  }, 300);
}
```

### 4.4 进度条渐变动画

```typescript
// 进度条背景
Row()
  .width('100%')
  .height(6)
  .backgroundColor('rgba(255, 255, 255, 0.25)')
  .borderRadius(3)

// 进度条填充（渐变色）
Row()
  .width(`${Math.max(this.progressPercent, 2)}%`)
  .height(6)
  .linearGradient({
    direction: GradientDirection.Right,
    colors: [['#52C41A', 0.0], ['#73D13D', 1.0]]
  })
  .borderRadius(3)
```

### 4.5 animateTo 显式动画

```typescript
// 启动页 Logo 动画
@State logoScale: number = 0.6
@State logoOpacity: number = 0
@State logoOffsetY: number = 80

startAnimation() {
  animateTo({
    duration: 1800,
    curve: Curve.EaseOut,
    onFinish: () => { console.info('动画完成') }
  }, () => {
    this.logoScale = 1
    this.logoOpacity = 1
    this.logoOffsetY = 0
  })
}

// UI 中绑定状态
Image($r('app.media.logo'))
  .scale({ x: this.logoScale, y: this.logoScale })
  .opacity(this.logoOpacity)
  .translate({ y: this.logoOffsetY })
```

### 4.6 弹簧动画 (springMotion)

```typescript
import { curves } from '@kit.ArkUI'

// Tab 点击弹跳效果
@State tabOffsets: number[] = [0, 0, 0, 0]

Column()
  .translate({ y: this.tabOffsets[index] })
  .animation({ curve: curves.springMotion(0.35, 0.7) })  // (响应速度, 阻尼)
  .onClick(() => {
    this.tabOffsets[index] = -8   // 向上弹
    setTimeout(() => {
      this.tabOffsets[index] = 0  // 回弹
    }, 100)
  })
```

### 4.7 通知面板展开动画 (一镜到底)

```typescript
@State showPanel: boolean = false
@State panelProgress: number = 0  // 0-1 控制动画进度

togglePanel() {
  if (this.showPanel) {
    // 关闭
    this.getUIContext()?.animateTo({
      duration: 300,
      curve: curves.cubicBezierCurve(0.2, 0, 0, 1)
    }, () => { this.panelProgress = 0 })
    setTimeout(() => { this.showPanel = false }, 300)
  } else {
    // 打开
    this.showPanel = true
    this.getUIContext()?.animateTo({
      duration: 350,
      curve: curves.springMotion(0.5, 0.8)
    }, () => { this.panelProgress = 1 })
  }
}

// UI：用 progress 控制尺寸和透明度
Column()
  .width(40 + (this.panelProgress * 280))      // 40px -> 320px
  .height(40 + (this.panelProgress * 280))
  .borderRadius(20 - (this.panelProgress * 8)) // 20px -> 12px
  .opacity(this.panelProgress)
```

### 4.8 标题下拉缩放动画

> 实现标题展开后继续下拉时的缩放效果，常用于笔记、备忘录等应用的标题交互。

**效果说明**：
1. 初始状态：标题与菜单在同一行
2. 第一次下拉：标题展开至目标位置，显示副标题信息
3. 继续下拉：达到阈值后，标题和菜单下移并放大
4. 松手回弹：回到展开状态
5. 向上滑动：标题折叠，回到初始状态

**常量定义**：

```typescript
// 动画参数常量
class Constants {
  // 触发继续下拉的阈值（下拉距离超过此值才触发缩放）
  static readonly CONTENT_DOWN_Y_THRESHOLD: number = 180;
  // 菜单最大下移距离
  static readonly MENU_DOWN_Y_MAX_VALUE: number = 20;
  // 标题最大下移距离
  static readonly TITLE_DOWN_Y_MAX_VALUE: number = 30;
  // 标题最大缩放值
  static readonly TITLE_SCALE_MAX_VALUE: number = 1.1;
  // 标题默认缩放值
  static readonly TITLE_SCALE_DEFAULT_VALUE: number = 1;
  // 拖拽时动画时长
  static readonly ANIMATE_DURATION_DRAG: number = 500;
  // 回弹动画时长
  static readonly ANIMATE_DURATION_BACK: number = 300;
  // 初始坐标
  static readonly INIT_COORDINATE: number = 0;
  // 列表区域高度（折叠状态）
  static readonly AREA_HEIGHT_BEFORE: string = '88%';
  // 列表区域高度（展开状态）
  static readonly AREA_HEIGHT_AFTER: string = '75%';
}
```

**核心状态变量**：

```typescript
@Component
struct PageExpandTitle {
  // 标题是否已展开（完成第一次下拉）
  @State @Watch('isContinuePullDown') isExpanded: boolean = false;
  // 列表是否正在被拖拽
  @State @Watch('isContinuePullDown') isMoving: boolean = false;
  // 列表 Y 轴偏移量
  @State @Watch('isContinuePullDown') offsetY: number = 0;
  // 列表内容是否在顶部
  @State @Watch('isContinuePullDown') atStart: boolean = true;
  // 列表区域高度
  @State heightValue: ResourceStr = '88%';
  // 动画时长
  @State duration: number = 500;
  
  // 按下时的 Y 坐标
  private downY: number = 0;
  // 上次移动的 Y 坐标
  private lastMoveY: number = 0;
  // 节流状态
  private throttleStatus: boolean = true;
}
```

**判断是否继续下拉**：

```typescript
// 判断是否处于"继续下拉"状态
isContinuePullDown(): boolean {
  return this.isMoving &&                              // 正在拖拽
         this.isExpanded &&                            // 标题已展开
         this.offsetY >= Constants.CONTENT_DOWN_Y_THRESHOLD;  // 超过阈值
}
```

**动态计算位移和缩放**：

```typescript
// 菜单位移（最大 20px）
getMenuTranslateOptions(): TranslateOptions {
  return this.isContinuePullDown() ? {
    y: Math.min(this.offsetY - Constants.CONTENT_DOWN_Y_THRESHOLD, 
                Constants.MENU_DOWN_Y_MAX_VALUE)
  } : { y: 0 };
}

// 标题位移（最大 30px）
getTitleTranslateOptions(): TranslateOptions {
  return this.isContinuePullDown() ? {
    y: Math.min(this.offsetY - Constants.CONTENT_DOWN_Y_THRESHOLD, 
                Constants.TITLE_DOWN_Y_MAX_VALUE)
  } : { y: 0 };
}

// 标题缩放（最大 1.1 倍）
getTitleScaleOptions(): ScaleOptions {
  return this.isContinuePullDown() ? {
    x: 1.1, y: 1.1,
    centerX: 0, centerY: 0  // 从左上角缩放
  } : {
    x: 1, y: 1,
    centerX: 0, centerY: 0
  };
}
```

**触摸事件处理**：

```typescript
handleTouchEvent(event: TouchEvent): void {
  switch (event.type) {
    case TouchType.Down:
      this.downY = event.touches[0].y;
      this.lastMoveY = event.touches[0].y;
      this.isMoving = true;
      this.duration = 500;  // 拖拽时使用较长动画
      break;

    case TouchType.Move:
      const delta = event.touches[0].y - this.lastMoveY;
      this.offsetY = event.touches[0].y - this.downY;
      
      // 向上滑动：折叠标题
      if (delta < 0) {
        this.heightValue = '88%';
        this.isExpanded = false;
        this.atStart = false;
      }
      
      // 向下滑动且在顶部：展开标题
      if (delta > 0 && this.atStart) {
        this.animateToThrottle(() => {
          this.heightValue = '75%';
          this.isExpanded = true;
        }, 1000);
      }
      
      this.lastMoveY = event.touches[0].y;
      break;

    case TouchType.Cancel:
      this.isMoving = false;
      this.duration = 300;  // 回弹使用较短动画
      break;
  }
}

// 节流动画执行
animateToThrottle(fn: () => void, delay: number) {
  if (this.throttleStatus) {
    this.getUIContext().animateTo({
      duration: this.duration,
      curve: Curve.FastOutLinearIn
    }, fn);
    this.throttleStatus = false;
    setTimeout(() => { this.throttleStatus = true; }, delay);
  }
}
```

**UI 结构**：

```typescript
build() {
  Stack({ alignContent: Alignment.Bottom }) {
    // 标题区域
    Column() {
      // 顶部菜单栏（折叠时显示标题）
      Row() {
        Text(!this.isExpanded ? '备忘录' : '')
          .fontSize(18)
        Blank()
        // 菜单图标...
      }
      .translate(this.getMenuTranslateOptions())
      .animation({ duration: this.duration, curve: Curve.FastOutLinearIn })

      // 展开后的大标题
      Column() {
        Text('备忘录').fontSize(28)
        Text('共 12 条笔记').fontSize(14).fontColor(Color.Grey)
      }
      .translate(this.getTitleTranslateOptions())
      .scale(this.getTitleScaleOptions())
      .animation({ duration: this.duration, curve: Curve.FastOutLinearIn })
      .visibility(this.isExpanded ? Visibility.Visible : Visibility.Hidden)
    }

    // 列表区域
    Column() {
      List() { /* 列表内容 */ }
        .onReachStart(() => { this.atStart = true; })
    }
    .height(this.heightValue)
    .animation({ duration: this.duration, curve: Curve.FastOutLinearIn })
    .onTouch((event) => this.handleTouchEvent(event))
  }
}
```

**使用要点**：
- 使用 `@Watch` 监听多个状态变化，统一触发判断逻辑
- `Math.min()` 限制最大位移/缩放值，避免过度变形
- 节流函数防止动画频繁触发
- `Curve.FastOutLinearIn` 曲线提供自然的交互感
- 列表 `onReachStart` 检测是否在顶部，控制下拉触发条件

### 4.9 状态栏显隐切换动画

> 通过 Scroll 组件的滚动事件实现状态栏的渐变显隐效果，常用于首页、个人中心等页面。

**效果说明**：
1. 初始状态：状态栏透明，显示背景内容
2. 向上滚动：状态栏逐渐显现，背景色渐变为不透明
3. 滚动到阈值：状态栏完全显示
4. 向下滚动：状态栏逐渐隐藏，恢复透明

**核心原理**：
- 使用两层 Stack 叠加的状态栏（透明层 + 背景层）
- 通过 Scroll 的 `onDidScroll` 获取滚动偏移量
- 根据偏移量计算透明度，实现渐变效果

**核心状态变量**：

```typescript
@Component
struct PageStatusBarChange {
  @State scrollOffset: number = 0;        // 滚动偏移量
  @State headOpacity: number = 0;         // 状态栏透明度 (0-1)
  
  private opacityDefaultValue: number = 1;      // 默认透明度
  private opacityComputeRadix: number = 35;     // 透明度计算基数（滚动多少像素完全显示）
  private scroller: Scroller = new Scroller();
}
```

**透明度计算逻辑**：

```typescript
Scroll(this.scroller) {
  // 滚动内容...
}
.onDidScroll(() => {
  // 获取当前滚动偏移量
  this.scrollOffset = this.scroller.currentOffset().yOffset;
  
  // 计算透明度：滚动距离 / 基数
  if (this.scrollOffset <= this.opacityComputeRadix) {
    // 未达到阈值：透明度 = 滚动距离 / 35
    this.headOpacity = this.scrollOffset / this.opacityComputeRadix;
  } else {
    // 超过阈值：完全不透明
    this.headOpacity = this.opacityDefaultValue;
  }
})
```

**双层状态栏实现**：

```typescript
build() {
  Stack() {
    // 滚动内容区域
    Scroll(this.scroller) {
      Column() { /* 页面内容 */ }
    }
    .onDidScroll(() => { /* 透明度计算 */ })

    // 底层状态栏：带背景色，透明度随滚动变化
    Header({
      headOpacity: this.headOpacity,
      titleBackgroundColor: $r('app.color.start_window_background'),
      isTop: false  // 显示标题文字
    })

    // 顶层状态栏：透明背景，始终显示图标
    Header({
      headOpacity: 1,  // 始终可见
      titleBackgroundColor: $r('app.color.transparent_color'),
      isTop: true  // 隐藏标题文字
    })
  }
  .alignContent(Alignment.Top)
}
```

**状态栏组件**：

```typescript
@Component
struct Header {
  @Prop headOpacity: number;
  @Prop titleBackgroundColor: Resource;
  @Prop isTop: Boolean;

  build() {
    Row() {
      // 左侧图标
      Row() {
        Image($r('app.media.ic_settings')).width(35).height(35)
        Image($r('app.media.ic_scan')).width(30).height(30)
      }
      .width('30%')

      // 中间标题（顶层隐藏，底层显示）
      Text('我的')
        .fontSize(22)
        .opacity(this.isTop ? 0 : 1)

      // 右侧图标
      Row() {
        Image($r('app.media.ic_service')).width(30).height(30)
      }
      .width('30%')
    }
    .opacity(this.headOpacity)  // 整体透明度
    .height(60)
    .backgroundColor(this.titleBackgroundColor)
    .justifyContent(FlexAlign.SpaceAround)
  }
}
```

**使用要点**：
- 双层 Stack 实现：底层带背景渐变，顶层透明保持图标可见
- `opacityComputeRadix` 控制渐变速度（值越小，渐变越快）
- `isTop` 属性区分两层状态栏的标题显示逻辑
- 适用于"我的"、"首页"等需要沉浸式状态栏的页面

### 4.10 弹簧曲线抖动动画 + 手机振动

> 使用 `keyframeAnimateTo` 关键帧动画实现抖动效果，配合 `vibrator` 实现手机振动反馈，常用于表单验证失败提示。

**效果说明**：
1. 用户未勾选协议时点击登录按钮
2. 触发手机振动反馈
3. 提示文本左右抖动 2 次
4. 抖动结束后恢复原位

**权限配置**：

```json5
// module.json5
{
  "requestPermissions": [
    {
      "name": "ohos.permission.VIBRATE",
      "reason": "$string:vibrate_permission_reason",
      "usedScene": {
        "abilities": ["EntryAbility"],
        "when": "inuse"
      }
    }
  ]
}
```

**常量定义**：

```typescript
const CONFIGURATION: Record<string, number> = {
  'VIBRATION_TIME': 600,       // 振动时长（毫秒）
  'ANIMATION_TIME': 100,       // 单次抖动时长（毫秒）
  'PLAYBACK_COUNT': 2,         // 抖动次数
  'TRANSLATE_OFFSET_X': 5,     // 抖动偏移量（像素）
  'POSITION_ZERO': 0           // 初始位置
}
```

**核心状态变量**：

```typescript
import { vibrator } from '@kit.SensorServiceKit';

@Component
struct PageVibrateEffect {
  @State translateX: number = 0;      // X轴偏移量
  @State confirm: boolean = false;    // 是否已勾选协议
  uiContext: UIContext | undefined = undefined;

  aboutToAppear() {
    this.uiContext = this.getUIContext?.();
  }
}
```

**手机振动实现**：

```typescript
startVibrate() {
  try {
    vibrator.startVibration({
      type: 'time',
      duration: 600,  // 振动 600 毫秒
    }, {
      id: 0,
      usage: 'alarm',  // 振动用途：闹钟/提醒
    }, (error) => {
      if (error) {
        console.error(`振动失败: ${error.message}`);
      }
    });
  } catch (err) {
    console.error(`振动异常: ${err.message}`);
  }
}
```

**关键帧抖动动画**：

```typescript
startAnimation() {
  if (!this.uiContext) return;
  
  // 重置位置
  this.translateX = 0;
  
  // 使用 keyframeAnimateTo 实现关键帧动画
  this.uiContext.keyframeAnimateTo(
    { iterations: 2 },  // 播放 2 次
    [
      {
        duration: 100,  // 第一帧：100ms 内移动到右侧
        event: () => {
          this.translateX = 5;  // 向右偏移 5px
        }
      },
      {
        duration: 100,  // 第二帧：100ms 内移动回原位
        event: () => {
          this.translateX = 0;  // 回到原位
        }
      }
    ]
  );
}
```

**UI 结构**：

```typescript
build() {
  Column() {
    // 协议勾选区域
    Row() {
      Button() {
        Image(this.confirm ? $r('app.media.ic_ok') : $r('app.media.ic_default'))
      }
      .onClick(() => { this.confirm = !this.confirm; })
      
      Text() {
        Span('已阅读并同意')
        Span('《服务协议》').fontColor('#007AFF')
      }
    }

    // 提示文本（抖动目标）
    Stack() {
      if (!this.confirm) {
        Column() {
          Text('请先阅读并勾选协议')
            .backgroundColor('#333')
            .fontColor('#fff')
            .borderRadius(8)
        }
        .position({ x: this.translateX, y: 0 })  // 绑定偏移量
      }
    }

    // 登录按钮
    Button('一键登录')
      .onClick(() => {
        if (!this.confirm) {
          this.startVibrate();    // 触发振动
          this.startAnimation();  // 触发抖动
        } else {
          // 正常登录逻辑
        }
      })
  }
}
```

**keyframeAnimateTo 参数说明**：

| 参数 | 类型 | 说明 |
|------|------|------|
| `iterations` | number | 动画播放次数 |
| `duration` | number | 当前关键帧持续时间（毫秒） |
| `event` | () => void | 关键帧触发时执行的状态变更 |

**使用要点**：
- `keyframeAnimateTo` 适合多阶段动画，每个阶段可设置不同时长
- 振动需要 `ohos.permission.VIBRATE` 权限
- `iterations` 控制整个关键帧序列的重复次数
- 抖动幅度（`TRANSLATE_OFFSET_X`）建议 3-8px，过大会显得突兀
- 振动时长建议 300-800ms，配合动画时长

### 4.11 长列表滑动到指定位置动画

> 在长列表场景中，当用户浏览被打断后需要返回上次位置时，使用 `scrollTo` 配合 `currentOffset` 实现流畅的滑动动画，避免 `scrollToIndex` 的性能问题。

**效果说明**：
1. 用户向下滑动列表浏览内容
2. 点击"回到顶部"按钮，列表滑动到顶部，同时记录当前位置
3. 点击"跳转到还没看的位置"，列表流畅滑动到上次浏览位置

**核心原理**：
- 使用 `ListScroller.currentOffset()` 获取当前滚动偏移量
- 使用 `ListScroller.scrollTo()` 配合 `animation` 参数实现平滑滚动
- 避免使用 `scrollToIndex` + `smooth`，因为会对经过的所有 item 进行加载和布局计算

**为什么不用 scrollToIndex**：
当使用 `scrollToIndex` 并开启 `smooth` 动效时，会对经过的所有 item 进行加载和布局计算，在大量数据时会导致性能问题。而 `scrollTo` 直接跳转到指定偏移量，不会触发中间 item 的加载。

**数据模型**：

```typescript
// 朋友圈动态数据模型
export class FriendMoment {
  id: string;
  userName: string;
  avatar: string;
  text: string;
  image?: string;

  constructor(id: string, userName: string, avatar: string, text: string, image?: string) {
    this.id = id;
    this.userName = userName;
    this.avatar = avatar;
    this.text = text;
    if (image !== undefined) {
      this.image = image;
    }
  }
}

// 懒加载数据源基类
export abstract class BasicDataSource<T> implements IDataSource {
  private listeners: DataChangeListener[] = [];

  public abstract totalCount(): number;
  public abstract getData(index: number): T | void;

  registerDataChangeListener(listener: DataChangeListener): void {
    if (this.listeners.indexOf(listener) < 0) {
      this.listeners.push(listener);
    }
  }

  unregisterDataChangeListener(listener: DataChangeListener): void {
    const pos = this.listeners.indexOf(listener);
    if (pos >= 0) {
      this.listeners.splice(pos, 1);
    }
  }

  notifyDataAdd(index: number): void {
    this.listeners.forEach((listener: DataChangeListener) => {
      listener.onDataAdd(index);
    });
  }

  // 其他通知方法：notifyDataReload, notifyDataChange, notifyDataDelete, notifyDataMove
}
```

**核心状态变量**：

```typescript
@Component
export struct PageListSlideToHistory {
  @State cachedCountNumber: number = 3;      // 列表缓存数量
  @State firstIndex: number = 0;             // 当前可见的第一个索引
  listScroller: ListScroller = new ListScroller();
  historyOffset: number = 0;                 // 记录的历史偏移量
  isHistoricalRecord: boolean = false;       // 是否有历史记录
  isJump: boolean = true;                    // 是否显示跳转按钮
  
  readonly DEFAULT_OFFSET: number = 1000;    // 默认偏移量
  readonly ANIMATION_DURATION: number = 500; // 动画时长
  readonly SWITCH_BUTTON: number = 3;        // 显示按钮的阈值索引
}
```

**回到顶部并记录位置**：

```typescript
// 点击"回到顶部"按钮
Row() {
  Image($r('app.media.ic_public_backtotop'))
    .width(24)
    .height(24)
}
.onClick(() => {
  if (this.firstIndex >= this.SWITCH_BUTTON) {
    // 1. 记录当前偏移量
    this.historyOffset = this.listScroller.currentOffset().yOffset;
    
    // 2. 滑动到顶部
    this.listScroller.scrollTo({
      xOffset: 0,
      yOffset: 0,
      animation: { 
        duration: this.ANIMATION_DURATION, 
        curve: Curve.LinearOutSlowIn 
      }
    });
    
    // 3. 标记有历史记录
    this.isHistoricalRecord = true;
  }
})
.visibility(this.firstIndex >= this.SWITCH_BUTTON ? Visibility.Visible : Visibility.None)
```

**跳转到历史位置**：

```typescript
// 在列表顶部显示"跳转到还没看的位置"
if (index === 0 && this.isHistoricalRecord && this.isJump) {
  Text('跳转到还没看的位置')
    .fontColor($r("app.color.ohos_id_color_emphasize"))
    .fontSize(14)
    .margin({ top: 8, bottom: 8 })
    .onClick(() => {
      if (this.firstIndex < this.SWITCH_BUTTON) {
        // 滑动到记录的历史位置
        this.listScroller.scrollTo({
          xOffset: 0,
          yOffset: this.historyOffset === 0 ? this.DEFAULT_OFFSET : this.historyOffset,
          animation: { 
            duration: this.ANIMATION_DURATION, 
            curve: Curve.LinearOutSlowIn 
          }
        });
        // 清除历史记录标记
        this.isHistoricalRecord = false;
        this.isJump = true;
      }
    })
}
```

**完整 UI 结构**：

```typescript
build() {
  Stack({ alignContent: Alignment.BottomEnd }) {
    Column() {
      // 标题栏
      Row() {
        Text('附近动态')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
      }
      .height(56)
      .width('100%')

      // 列表
      List({ space: 8, scroller: this.listScroller }) {
        LazyForEach(momentData, (moment: FriendMoment, index: number) => {
          ListItem() {
            Column() {
              // 跳转提示（仅在顶部且有历史记录时显示）
              if (index === 0 && this.isHistoricalRecord && this.isJump) {
                Text('跳转到还没看的位置')
                  .fontColor('#007AFF')
                  .onClick(() => { /* 跳转逻辑 */ })
              }
              // 列表项内容
              OneMoment({ moment: moment })
            }
          }
        }, (moment: FriendMoment) => moment.id)
      }
      .cachedCount(this.cachedCountNumber)
      .width('100%')
      .height('100%')
      .onScrollIndex((first: number) => {
        this.firstIndex = first;  // 监听滚动位置
      })
    }

    // 回到顶部按钮（滑动超过阈值时显示）
    Row() {
      Image($r('app.media.ic_public_backtotop'))
        .width(24)
        .height(24)
    }
    .onClick(() => { /* 回到顶部逻辑 */ })
    .visibility(this.firstIndex >= this.SWITCH_BUTTON ? Visibility.Visible : Visibility.None)
    .width(48)
    .height(48)
    .backgroundColor('#007AFF')
    .borderRadius(24)
    .justifyContent(FlexAlign.Center)
  }
}
```

**列表项组件（可复用）**：

```typescript
@Reusable
@Component
export struct OneMoment {
  @Prop moment: FriendMoment;

  build() {
    Column() {
      // 用户信息行
      Row() {
        Image($r(this.moment.avatar))
          .width(48)
          .height(48)
          .borderRadius(24)
        Column() {
          Text(this.moment.userName)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
          Text(this.moment.text)
            .fontSize(14)
            .opacity(0.6)
        }
        .margin({ left: 12 })
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .padding(12)

      // 图片（可选）
      if (this.moment.image) {
        Image($r(this.moment.image))
          .width(200)
          .height(150)
          .borderRadius(8)
          .margin({ left: 12 })
      }

      // 操作栏
      Row() {
        ImageText({ imageStr: $r('app.media.ic_share'), text: '分享' })
        ImageText({ imageStr: $r('app.media.ic_thumbSup'), text: '点赞' })
        ImageText({ imageStr: $r('app.media.ic_message'), text: '评论' })
      }
      .justifyContent(FlexAlign.SpaceBetween)
      .width('100%')
      .padding({ left: 12, right: 12, top: 8, bottom: 8 })
    }
  }
}
```

**scrollTo vs scrollToIndex 对比**：

| 方法 | 参数 | 性能 | 适用场景 |
|------|------|------|----------|
| `scrollTo` | 偏移量 (xOffset, yOffset) | 高 | 已知偏移量，跳转到历史位置 |
| `scrollToIndex` | 索引 (index) | 低（smooth 模式） | 跳转到指定索引项 |

**scrollTo 参数说明**：

| 参数 | 类型 | 说明 |
|------|------|------|
| `xOffset` | number | X轴偏移量（像素） |
| `yOffset` | number | Y轴偏移量（像素） |
| `animation` | ScrollAnimationOptions | 动画配置 |
| `animation.duration` | number | 动画时长（毫秒） |
| `animation.curve` | Curve | 动画曲线 |

**使用要点**：
- 使用 `currentOffset().yOffset` 获取当前滚动位置，而非索引
- `scrollTo` 直接跳转到偏移量，不会加载中间 item，性能更优
- `Curve.LinearOutSlowIn` 曲线提供自然的减速效果
- `@Reusable` 装饰器优化列表项复用，提升滚动性能
- `cachedCount` 控制预加载数量，平衡内存和流畅度
- `onScrollIndex` 监听可见索引变化，控制按钮显隐

### 动画常用曲线
| 曲线 | 效果 | 适用场景 |
|------|------|----------|
| `Curve.Friction` | 摩擦减速 | 入场动画 |
| `Curve.EaseIn` | 缓入 | 退出/消失 |
| `Curve.EaseOut` | 缓出 | 进入/出现 |
| `Curve.FastOutLinearIn` | 快出线性入 | 下拉交互 |
| `curves.springMotion()` | 弹性 | 回弹效果 |
| `keyframeAnimateTo` | 关键帧 | 多阶段动画、抖动效果 |

---

## 5. 语音转文字 (ASR)

### 核心 Kit
```typescript
import { speechRecognizer } from '@kit.CoreSpeechKit';
```

### 服务封装

```typescript
class SpeechRecognitionService {
  private asrEngine: speechRecognizer.SpeechRecognitionEngine | null = null;
  private sessionId: string = '';
  private isRecording: boolean = false;

  /**
   * 初始化语音识别引擎
   */
  async initialize(): Promise<boolean> {
    const extraParam: Record<string, Object> = {
      'locate': 'CN',
      'recognizerMode': 'short'  // 短语音模式，不超过60s
    };

    const initParamsInfo: speechRecognizer.CreateEngineParams = {
      language: 'zh-CN',
      online: 1,  // 离线模式
      extraParams: extraParam
    };

    return new Promise((resolve) => {
      speechRecognizer.createEngine(initParamsInfo, (err, engine) => {
        if (!err && engine) {
          this.asrEngine = engine;
          this.setupListener();
          resolve(true);
        } else {
          resolve(false);
        }
      });
    });
  }

  /**
   * 设置识别回调监听
   */
  private setupListener(): void {
    const listener: speechRecognizer.RecognitionListener = {
      onStart: (sessionId, eventMessage) => {
        // 开始识别
      },
      onResult: (sessionId, result) => {
        const text = result.result || '';
        const isFinal = result.isFinal || false;
        // 实时返回识别结果
        this.callback?.onResult?.(text, isFinal);
      },
      onComplete: (sessionId, eventMessage) => {
        this.isRecording = false;
        this.callback?.onComplete?.(this.finalResult);
      },
      onError: (sessionId, errorCode, errorMessage) => {
        this.isRecording = false;
        this.callback?.onError?.(errorCode, errorMessage);
      }
    };
    this.asrEngine.setListener(listener);
  }

  /**
   * 开始语音识别（麦克风录音）
   */
  async startRecording(callback: SpeechRecognitionCallback): Promise<boolean> {
    if (this.isRecording) return false;
    
    this.callback = callback;
    this.sessionId = `session_${Date.now()}`;

    // 音频参数配置
    const audioParam: speechRecognizer.AudioInfo = {
      audioType: 'pcm',
      sampleRate: 16000,
      soundChannel: 1,
      sampleBit: 16
    };

    // 识别参数配置
    const extraParam: Record<string, Object> = {
      'recognitionMode': 0,       // 实时识别
      'vadBegin': 2000,           // 静音检测开始时间
      'vadEnd': 3000,             // 静音检测结束时间
      'maxAudioDuration': 60000   // 最大录音时长60秒
    };

    const recognizerParams: speechRecognizer.StartParams = {
      sessionId: this.sessionId,
      audioInfo: audioParam,
      extraParams: extraParam
    };

    this.asrEngine!.startListening(recognizerParams);
    this.isRecording = true;
    return true;
  }

  /**
   * 停止语音识别
   */
  stopRecording(): void {
    if (this.isRecording && this.asrEngine) {
      this.asrEngine.finish(this.sessionId);
    }
  }
}
```

### 页面使用示例

```typescript
// 1. 检查麦克风权限
private async checkMicPermission(): Promise<void> {
  const atManager = abilityAccessCtrl.createAtManager();
  const context = getContext(this) as common.UIAbilityContext;
  const tokenId = context.applicationInfo.accessTokenId;
  const grantStatus = atManager.checkAccessTokenSync(tokenId, 'ohos.permission.MICROPHONE');
  this.hasMicPermission = grantStatus === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED;
}

// 2. 请求权限
private async requestMicPermission(): Promise<boolean> {
  const permissions: Permissions[] = ['ohos.permission.MICROPHONE'];
  const atManager = abilityAccessCtrl.createAtManager();
  const context = getContext(this) as common.UIAbilityContext;
  const result = await atManager.requestPermissionsFromUser(context, permissions);
  return result.authResults[0] === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED;
}

// 3. 开始语音输入
private async startVoiceInput(): Promise<void> {
  if (!this.hasMicPermission) {
    const granted = await this.requestMicPermission();
    if (!granted) {
      promptAction.showToast({ message: '需要麦克风权限' });
      return;
    }
  }

  const callback: SpeechRecognitionCallback = {
    onResult: (text, isFinal) => {
      this.recordingText = text;  // 实时显示
    },
    onComplete: (text) => {
      this.isRecording = false;
      this.editingNote += text;   // 追加到文本
    },
    onError: (errorCode, errorMessage) => {
      this.isRecording = false;
      promptAction.showToast({ message: `识别失败: ${errorMessage}` });
    }
  };

  await speechRecognitionService.startRecording(callback);
  this.isRecording = true;
}
```

### 权限配置 (module.json5)
```json
{
  "requestPermissions": [
    {
      "name": "ohos.permission.MICROPHONE",
      "reason": "$string:mic_permission_reason",
      "usedScene": {
        "abilities": ["EntryAbility"],
        "when": "inuse"
      }
    }
  ]
}
```

---

## 6. 文字转语音 (TTS)

### 核心 Kit
```typescript
import { textToSpeech } from '@kit.CoreSpeechKit';
```

### 服务封装

```typescript
export class TextToSpeechService {
  private static instance: TextToSpeechService;
  private ttsEngine: textToSpeech.TextToSpeechEngine | null = null;
  private state: TTSState = TTSState.IDLE;

  public static getInstance(): TextToSpeechService {
    if (!TextToSpeechService.instance) {
      TextToSpeechService.instance = new TextToSpeechService();
    }
    return TextToSpeechService.instance;
  }

  /**
   * 初始化 TTS 引擎
   */
  public async initEngine(): Promise<boolean> {
    if (this.ttsEngine) return true;

    const extraParam: Record<string, Object> = {
      "style": 'interaction-broadcast',
      "locate": 'CN',
      "name": 'HydroQuizTTS'
    };

    const initParamsInfo: textToSpeech.CreateEngineParams = {
      language: 'zh-CN',
      person: 0,      // 聆小珊女声
      online: 1,
      extraParams: extraParam
    };

    return new Promise((resolve) => {
      textToSpeech.createEngine(initParamsInfo, (err, engine) => {
        if (!err && engine) {
          this.ttsEngine = engine;
          this.setupListener();
          resolve(true);
        } else {
          resolve(false);
        }
      });
    });
  }

  /**
   * 设置 TTS 监听器
   */
  private setupListener(): void {
    const speakListener: textToSpeech.SpeakListener = {
      onStart: (requestId, response) => {
        this.updateState(TTSState.SPEAKING);
        this.callback?.onStart?.(requestId);
      },
      onComplete: (requestId, response) => {
        this.updateState(TTSState.READY);
        this.callback?.onComplete?.(requestId);
      },
      onStop: (requestId, response) => {
        this.updateState(TTSState.READY);
        this.callback?.onStop?.(requestId);
      },
      onData: (requestId, audio, response) => {
        // playType=1 时系统自动播放，无需处理
      },
      onError: (requestId, errorCode, errorMessage) => {
        this.updateState(TTSState.ERROR);
        this.callback?.onError?.(requestId, errorCode, errorMessage);
      }
    };
    this.ttsEngine.setListener(speakListener);
  }

  /**
   * 开始朗读文本
   * @param text 要朗读的文本
   * @param speed 语速 (0.5-2.0)，默认 1.0
   */
  public async speak(text: string, speed: number = 1.0): Promise<boolean> {
    if (!text || text.trim().length === 0) return false;

    // 过滤特殊符号
    text = this.filterSpecialSymbols(text);

    // 文本长度限制（最大10000字）
    if (text.length > 10000) {
      text = text.substring(0, 10000);
    }

    if (!this.ttsEngine) {
      const initialized = await this.initEngine();
      if (!initialized) return false;
    }

    // 如果正在播放，先停止
    if (this.state === TTSState.SPEAKING) {
      this.stop();
    }

    const extraParam: Record<string, Object> = {
      "queueMode": 0,
      "speed": Math.max(0.5, Math.min(2.0, speed)),
      "volume": 2,
      "pitch": 1,
      "languageContext": 'zh-CN',
      "audioType": "pcm",
      "soundChannel": 3,
      "playType": 1  // 系统自动播放
    };

    const speakParams: textToSpeech.SpeakParams = {
      requestId: `tts_${Date.now()}`,
      extraParams: extraParam
    };

    this.ttsEngine!.speak(text, speakParams);
    return true;
  }

  /**
   * 停止朗读
   */
  public stop(): void {
    if (this.ttsEngine && this.state === TTSState.SPEAKING) {
      this.ttsEngine.stop();
    }
  }

  /**
   * 过滤特殊符号，使朗读更自然
   */
  private filterSpecialSymbols(text: string): string {
    return text
      .replace(/[│├┤┬┴┼─═║╔╗╚╝╠╣╦╩╬┌┐└┘]/g, ' ')  // 表格符号
      .replace(/[□■◇◆○●△▲▽▼☆★◎✓✔✗✘☐☑☒]/g, '')   // 特殊符号
      .replace(/[←→↑↓↔↕⇐⇒⇑⇓⇔⇕➔➜➡⬅⬆⬇]/g, '')     // 箭头
      .replace(/第([一二三四五六七八九十百千]+)条/g, '第$1条，')  // 条款格式
      .replace(/1[:：比](\d+)/g, '一比$1')          // 比例尺
      .replace(/\s+/g, ' ')
      .trim();
  }
}
```

### 页面使用示例

```typescript
// 初始化
private ttsService: TextToSpeechService = TextToSpeechService.getInstance();

aboutToAppear(): void {
  this.setupTTSCallback();
}

aboutToDisappear(): void {
  this.ttsService.stop();
  this.ttsService.clearCallback();
}

private setupTTSCallback(): void {
  const callback: TTSCallback = {
    onStateChange: (state: TTSState) => { 
      this.ttsState = state; 
    },
    onComplete: (requestId: string) => { 
      promptAction.showToast({ message: '朗读完成' }); 
    },
    onError: (requestId, errorCode, errorMessage) => {
      promptAction.showToast({ message: `朗读失败: ${errorMessage}` });
    }
  };
  this.ttsService.setCallback(callback);
}

// 朗读按钮点击
private async handleTTSButtonClick(): Promise<void> {
  if (this.ttsState === TTSState.SPEAKING) {
    this.ttsService.stop();
  } else {
    const textToSpeak = `${this.article.title}。${this.article.content}`;
    await this.ttsService.speak(textToSpeak, 1.0);
  }
}
```

---

## 7. 图片转文字 (OCR)

### 核心 Kit
```typescript
import { textRecognition } from '@kit.CoreVisionKit';
import { image } from '@kit.ImageKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
```

### 服务封装

```typescript
class TextRecognitionService {
  private isInitialized: boolean = false;

  /**
   * 初始化 OCR 服务
   */
  async initialize(): Promise<boolean> {
    if (this.isInitialized) return true;
    const result = await textRecognition.init();
    this.isInitialized = result;
    return result;
  }

  /**
   * 释放 OCR 服务
   */
  async release(): Promise<void> {
    if (this.isInitialized) {
      await textRecognition.release();
      this.isInitialized = false;
    }
  }

  /**
   * 打开相册选择图片
   */
  async selectImageFromGallery(): Promise<string> {
    return new Promise<string>((resolve) => {
      const photoPicker = new photoAccessHelper.PhotoViewPicker();
      photoPicker.select({
        MIMEType: photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE,
        maxSelectNumber: 1
      }).then((res) => {
        if (res.photoUris && res.photoUris.length > 0) {
          resolve(res.photoUris[0]);
        } else {
          resolve('');
        }
      }).catch(() => {
        resolve('');
      });
    });
  }

  /**
   * 从 URI 加载图片为 PixelMap
   */
  async loadImageFromUri(uri: string): Promise<image.PixelMap | null> {
    try {
      const fileSource = await fileIo.open(uri, fileIo.OpenMode.READ_ONLY);
      const imageSource = image.createImageSource(fileSource.fd);
      const pixelMap = await imageSource.createPixelMap();
      await fileIo.close(fileSource.fd);
      return pixelMap;
    } catch (error) {
      return null;
    }
  }

  /**
   * 识别图片中的文字
   */
  async recognizeText(pixelMap: image.PixelMap): Promise<string> {
    if (!this.isInitialized) {
      await this.initialize();
    }

    const visionInfo: textRecognition.VisionInfo = {
      pixelMap: pixelMap
    };

    const config: textRecognition.TextRecognitionConfiguration = {
      isDirectionDetectionSupported: false
    };

    const result = await textRecognition.recognizeText(visionInfo, config);
    return result.value;
  }

  /**
   * 一键选择图片并识别文字
   */
  async selectAndRecognize(callback: TextRecognitionCallback): Promise<void> {
    try {
      // 1. 选择图片
      const uri = await this.selectImageFromGallery();
      if (!uri) {
        callback.onError?.(1001, '未选择图片');
        return;
      }

      // 2. 加载图片
      const pixelMap = await this.loadImageFromUri(uri);
      if (!pixelMap) {
        callback.onError?.(1002, '图片加载失败');
        return;
      }

      // 3. 识别文字
      const text = await this.recognizeText(pixelMap);
      if (text && text.length > 0) {
        callback.onSuccess?.(text);
      } else {
        callback.onError?.(1003, '未识别到文字');
      }
    } catch (error) {
      callback.onError?.(1000, '识别失败');
    }
  }
}

export const textRecognitionService = new TextRecognitionService();
```

### 页面使用示例

```typescript
private async startOcrRecognition(): Promise<void> {
  if (this.isRecognizing) return;
  
  this.isRecognizing = true;
  promptAction.showToast({ message: '请选择图片...' });

  const callback: TextRecognitionCallback = {
    onSuccess: (text: string) => {
      this.isRecognizing = false;
      // 将识别结果追加到笔记
      this.editingNote = this.editingNote.length > 0 
        ? this.editingNote + '\n' + text 
        : text;
      promptAction.showToast({ message: '文字识别成功' });
    },
    onError: (errorCode: number, errorMessage: string) => {
      this.isRecognizing = false;
      if (errorCode !== 1001) {  // 1001 是未选择图片
        promptAction.showToast({ message: `识别失败: ${errorMessage}` });
      }
    }
  };

  await textRecognitionService.selectAndRecognize(callback);
}
```

---

## 8. 文档扫描 (DocumentScanner)

### 核心 Kit
```typescript
import { 
  DocType, 
  DocumentScanner, 
  DocumentScannerConfig, 
  SaveOption, 
  FilterId, 
  ShootingMode 
} from "@kit.VisionKit";
```

### 配置参数说明

| 参数 | 类型 | 说明 |
|------|------|------|
| `supportType` | `DocType[]` | 支持的文档类型：`DocType.DOC`(文档)、`DocType.SHEET`(表格) |
| `isGallerySupported` | `boolean` | 是否支持从相册选择 |
| `editTabs` | `array` | 编辑标签页配置 |
| `maxShotCount` | `number` | 最大拍摄数量 |
| `defaultFilterId` | `FilterId` | 默认滤镜：`ORIGINAL`(原图)、`ENHANCE`(增强)等 |
| `defaultShootingMode` | `ShootingMode` | 拍摄模式：`MANUAL`(手动)、`AUTO`(自动) |
| `isShareable` | `boolean` | 是否可分享 |
| `originalUris` | `string[]` | 原始图片URI列表（用于编辑已有图片） |

### 基础用法

```typescript
import { 
  DocType, 
  DocumentScanner, 
  DocumentScannerConfig, 
  SaveOption, 
  FilterId, 
  ShootingMode 
} from "@kit.VisionKit";
import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG = 'DocumentScanner';

@Entry
@Component
struct DocumentScanPage {
  private docScanConfig = new DocumentScannerConfig();

  aboutToAppear() {
    // 配置文档扫描参数
    this.docScanConfig.supportType = [DocType.DOC, DocType.SHEET];
    this.docScanConfig.isGallerySupported = true;
    this.docScanConfig.editTabs = [];
    this.docScanConfig.maxShotCount = 3;
    this.docScanConfig.defaultFilterId = FilterId.ORIGINAL;
    this.docScanConfig.defaultShootingMode = ShootingMode.MANUAL;
    this.docScanConfig.isShareable = true;
    this.docScanConfig.originalUris = [];
  }

  build() {
    Column() {
      DocumentScanner({
        scannerConfig: this.docScanConfig,
        onResult: (code: number, saveType: SaveOption, uris: string[]) => {
          hilog.info(0x0001, TAG, `result code: ${code}, save: ${saveType}`);
          uris.forEach(uriString => {
            hilog.info(0x0001, TAG, `uri: ${uriString}`);
          });
        }
      })
      .size({ width: '100%', height: '100%' })
    }
    .height('100%')
    .width('100%')
  }
}
```

### 完整开发实例（双页面实现）

#### 入口页 - MainPage.ets

```typescript
import { DocDemoPage } from './DocDemoPage';

@Entry
@Component
struct MainPage {
  @Provide('pathStack') pathStack: NavPathStack = new NavPathStack();

  @Builder
  PageMap(name: string) {
    if (name === 'documentScanner') {
      DocDemoPage()
    }
  }

  build() {
    Navigation(this.pathStack) {
      Button('文档扫描', { stateEffect: true, type: ButtonType.Capsule })
        .width('50%')
        .height(40)
        .onClick(() => {
          this.pathStack.pushPath({ name: 'documentScanner' });
        })
    }
    .title('文档扫描控件Demo')
    .navDestination(this.PageMap)
    .mode(NavigationMode.Stack)
  }
}
```

#### 扫描页 - DocDemoPage.ets

```typescript
import {
  DocType,
  DocumentScanner,
  DocumentScannerConfig,
  SaveOption,
  FilterId,
  ShootingMode
} from "@kit.VisionKit";
import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG: string = 'DocDemoPage';

@Component
export struct DocDemoPage {
  @State docImageUris: string[] = [];
  @Consume('pathStack') pathStack: NavPathStack;
  private docScanConfig = new DocumentScannerConfig();

  aboutToAppear() {
    this.docScanConfig.supportType = [DocType.DOC, DocType.SHEET];
    this.docScanConfig.isGallerySupported = true;
    this.docScanConfig.editTabs = [];
    this.docScanConfig.maxShotCount = 3;
    this.docScanConfig.defaultFilterId = FilterId.ORIGINAL;
    this.docScanConfig.defaultShootingMode = ShootingMode.MANUAL;
    this.docScanConfig.isShareable = true;
    this.docScanConfig.originalUris = [];
  }

  build() {
    NavDestination() {
      Stack({ alignContent: Alignment.Top }) {
        // 展示扫描结果
        List() {
          ForEach(this.docImageUris, (uri: string) => {
            ListItem() {
              Image(uri)
                .objectFit(ImageFit.Contain)
                .width(100)
                .height(100)
            }
          })
        }
        .listDirection(Axis.Vertical)
        .alignListItem(ListItemAlign.Center)
        .margin({ top: 50 })
        .width('80%')
        .height('80%')

        // 文档扫描控件
        DocumentScanner({
          scannerConfig: this.docScanConfig,
          onResult: (code: number, saveType: SaveOption, uris: string[]) => {
            hilog.info(0x0001, TAG, `result code: ${code}, save: ${saveType}`);
            
            // code === -1 表示用户取消
            if (code === -1) {
              this.pathStack.pop();
              return;
            }
            
            uris.forEach(uriString => {
              hilog.info(0x0001, TAG, `uri: ${uriString}`);
            });
            this.docImageUris = uris;
          }
        })
        .size({ width: '100%', height: '100%' })
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
    .hideTitleBar(true)
  }
}
```

### 回调参数说明

| 参数 | 类型 | 说明 |
|------|------|------|
| `code` | `number` | 结果码：`0`=成功，`-1`=用户取消 |
| `saveType` | `SaveOption` | 保存类型 |
| `uris` | `string[]` | 扫描后的文档图片URI列表 |

### 使用场景
- 📄 文档数字化：将纸质文档扫描为电子版
- 📊 表格识别：扫描表格并进行后续OCR处理
- 🧾 票据扫描：扫描发票、收据等
- 📝 笔记扫描：将手写笔记转为电子图片

### 注意事项
1. DocumentScanner 是一个全屏控件，会覆盖整个页面
2. 建议使用 Navigation + NavDestination 实现页面跳转
3. 扫描完成后通过 `onResult` 回调获取图片URI
4. 用户取消时 `code === -1`，需要处理返回逻辑

---

## 9. Form Kit 卡片开发

### 核心 Kit
```typescript
import { formBindingData, FormExtensionAbility, formInfo, formProvider } from '@kit.FormKit';
```

### 9.1 卡片扩展能力 (EntryFormAbility)

```typescript
export default class EntryFormAbility extends FormExtensionAbility {
  /**
   * 卡片添加时触发
   */
  onAddForm(want: Want): formBindingData.FormBindingData {
    const formId = want.parameters?.[formInfo.FormParam.IDENTITY_KEY] as string;
    const formName = want.parameters?.[formInfo.FormParam.NAME_KEY] as string;

    // 保存 formId 到 Preferences（用于后续更新）
    this.saveFormId(formId);

    // 根据卡片名称返回不同数据
    if (formName === 'StudyProgress') {
      return this.getStudyProgressData();
    } else {
      return this.getStudyReminderData();
    }
  }

  /**
   * 卡片更新时触发
   */
  onUpdateForm(formId: string): void {
    this.updateFormData(formId);
  }

  /**
   * 卡片事件触发（用户点击刷新按钮等）
   */
  onFormEvent(formId: string, message: string): void {
    const msgObj = JSON.parse(message) as Record<string, string>;
    if (msgObj['action'] === 'refresh') {
      this.updateFormData(formId);
    }
  }

  /**
   * 卡片移除时触发
   */
  onRemoveForm(formId: string): void {
    this.removeFormId(formId);
  }

  /**
   * 获取学习进度卡片数据
   */
  private getStudyProgressData(): formBindingData.FormBindingData {
    const rawData = this.loadStudyData();
    
    const progressData = {
      todayCount: rawData.todayCount,
      targetCount: rawData.targetCount,
      correctCount: rawData.correctCount,
      wrongCount: rawData.wrongCount,
      accuracy: rawData.todayCount > 0 
        ? Math.round((rawData.correctCount / rawData.todayCount) * 100) 
        : 0,
      isCheckedIn: rawData.isCheckedIn,
      streakDays: rawData.streakDays,
      progressPercent: rawData.targetCount > 0
        ? Math.min(100, Math.round((rawData.todayCount / rawData.targetCount) * 100))
        : 0
    };

    return formBindingData.createFormBindingData(progressData);
  }

  /**
   * 从 Preferences 加载学习数据
   */
  private loadStudyData(): StudyProgressData {
    const pref = preferences.getPreferencesSync(this.context, { name: 'hydro_quiz_prefs' });
    const today = new Date().toDateString();
    const lastStudyDate = pref.getSync('lastStudyDate', '') as string;

    // 如果不是今天的数据，重置今日统计
    if (lastStudyDate !== today) {
      return {
        todayCount: 0,
        targetCount: pref.getSync('dailyTarget', 20) as number,
        correctCount: 0,
        wrongCount: 0,
        isCheckedIn: false,
        streakDays: pref.getSync('streakDays', 0) as number
      };
    }

    return {
      todayCount: pref.getSync('todayAnswerCount', 0) as number,
      targetCount: pref.getSync('dailyTarget', 20) as number,
      correctCount: pref.getSync('todayCorrectCount', 0) as number,
      wrongCount: pref.getSync('todayWrongCount', 0) as number,
      isCheckedIn: pref.getSync('isCheckedInToday', false) as boolean,
      streakDays: pref.getSync('streakDays', 0) as number
    };
  }

  /**
   * 更新卡片数据
   */
  private updateFormData(formId: string): void {
    const rawData = this.loadStudyData();
    const formData = formBindingData.createFormBindingData(rawData);

    formProvider.updateForm(formId, formData)
      .then(() => { console.info('Update form success'); })
      .catch((error) => { console.error('Update form failed'); });
  }
}
```

### 9.2 卡片 UI 页面

```typescript
// StudyProgressCard.ets
let storageProgress = new LocalStorage();

@Entry(storageProgress)
@Component
struct StudyProgressCard {
  // 使用 @LocalStorageProp 绑定卡片数据
  @LocalStorageProp('todayCount') todayCount: number = 0;
  @LocalStorageProp('targetCount') targetCount: number = 20;
  @LocalStorageProp('correctCount') correctCount: number = 0;
  @LocalStorageProp('accuracy') accuracy: number = 0;
  @LocalStorageProp('isCheckedIn') isCheckedIn: boolean = false;
  @LocalStorageProp('progressPercent') progressPercent: number = 0;

  build() {
    Stack() {
      // 背景图
      Image($r('app.media.Wavebackground'))
        .width('100%').height('100%')
        .objectFit(ImageFit.Cover)
        .borderRadius(16)

      // 渐变遮罩层
      Column()
        .width('100%').height('100%')
        .borderRadius(16)
        .linearGradient({
          direction: GradientDirection.RightBottom,
          colors: [['rgba(24, 144, 255, 0.8)', 0.0], ['rgba(0, 80, 179, 0.9)', 1.0]]
        })

      // 内容层
      Column() {
        // 顶部标题
        Row() {
          Text('今日学习').fontSize(14).fontColor('#FFFFFF')
          Blank()
          if (this.isCheckedIn) {
            Text('✓ 已打卡').fontSize(10).fontColor('#52C41A')
              .backgroundColor('rgba(82, 196, 26, 0.25)')
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .borderRadius(8)
          }
        }
        .width('100%').padding({ left: 16, right: 16, top: 12 })

        // 主要数据
        Row() {
          Column() {
            Text(`${this.todayCount}`).fontSize(42).fontWeight(FontWeight.Bold).fontColor('#FFFFFF')
            Text(`目标 ${this.targetCount} 题`).fontSize(12).fontColor('#FFFFFF').opacity(0.8)
          }
          Blank()
          // 正确率圆环
          this.AccuracyRing()
        }
        .width('100%').padding({ left: 16, right: 16, top: 8 })

        Blank()

        // 进度条
        this.ProgressBar()
      }
      .width('100%').height('100%')
    }
    .width('100%').height('100%')
    .borderRadius(16)
    .onClick(() => {
      // 点击卡片跳转到 App
      postCardAction(this, {
        action: 'router',
        abilityName: 'EntryAbility',
        params: { targetPage: 'MainTabPage' }
      });
    })
  }

  @Builder
  AccuracyRing() {
    Stack() {
      Circle().width(56).height(56).fill(Color.Transparent)
        .stroke('rgba(255, 255, 255, 0.25)').strokeWidth(5)
      Circle().width(56).height(56).fill(Color.Transparent)
        .stroke(this.accuracy >= 80 ? '#52C41A' : '#FFA940')
        .strokeWidth(5)
        .strokeDashArray([this.accuracy * 1.76, 176])
        .rotate({ angle: -90 })
      Text(`${this.accuracy}%`).fontSize(13).fontWeight(FontWeight.Bold).fontColor('#FFFFFF')
    }
  }

  @Builder
  ProgressBar() {
    Column() {
      Row() {
        Text('完成进度').fontSize(10).fontColor('#FFFFFF').opacity(0.8)
        Blank()
        Text(`${this.progressPercent}%`).fontSize(10).fontColor('#FFFFFF')
      }
      Stack({ alignContent: Alignment.Start }) {
        Row().width('100%').height(6).backgroundColor('rgba(255, 255, 255, 0.25)').borderRadius(3)
        Row().width(`${Math.max(this.progressPercent, 2)}%`).height(6)
          .linearGradient({ direction: GradientDirection.Right, colors: [['#52C41A', 0], ['#73D13D', 1]] })
          .borderRadius(3)
      }
      .margin({ top: 6 })
    }
    .width('100%').padding({ left: 16, right: 16, bottom: 14 })
  }
}
```

### 9.3 App 端数据同步服务

```typescript
// WidgetDataService.ets
class WidgetDataService {
  private context: common.UIAbilityContext | null = null;

  init(context: common.UIAbilityContext): void {
    this.context = context;
  }

  /**
   * 更新今日答题数据
   */
  async updateTodayStats(correctCount: number, wrongCount: number): Promise<void> {
    const pref = preferences.getPreferencesSync(this.context, { name: 'hydro_quiz_prefs' });
    const today = new Date().toDateString();
    const lastDate = pref.getSync('lastStudyDate', '') as string;

    // 如果是新的一天，重置统计
    if (lastDate !== today) {
      pref.putSync('lastStudyDate', today);
      pref.putSync('todayAnswerCount', 0);
      pref.putSync('todayCorrectCount', 0);
      pref.putSync('todayWrongCount', 0);
    }

    // 更新统计
    const currentTotal = pref.getSync('todayAnswerCount', 0) as number;
    pref.putSync('todayAnswerCount', currentTotal + correctCount + wrongCount);
    pref.putSync('todayCorrectCount', (pref.getSync('todayCorrectCount', 0) as number) + correctCount);
    pref.putSync('todayWrongCount', (pref.getSync('todayWrongCount', 0) as number) + wrongCount);

    await pref.flush();

    // 更新所有卡片
    await this.updateAllWidgets();
  }

  /**
   * 更新所有卡片
   */
  private async updateAllWidgets(): Promise<void> {
    const pref = preferences.getPreferencesSync(this.context, { name: 'hydro_quiz_prefs' });
    const formIdsStr = pref.getSync('formIds', '') as string;
    if (!formIdsStr) return;

    const formIds = formIdsStr.split(',').filter(id => id.length > 0);
    const data = await this.getWidgetData();
    const formData = formBindingData.createFormBindingData(data);

    for (const formId of formIds) {
      formProvider.updateForm(formId, formData)
        .catch((err) => { console.error(`Update form ${formId} failed`); });
    }
  }
}

export const widgetDataService = new WidgetDataService();
```

### 9.4 卡片配置 (form_config.json)

```json
{
  "forms": [
    {
      "name": "StudyReminder",
      "description": "学习提醒卡片",
      "src": "./ets/widget/pages/StudyReminderCard.ets",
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
      "supportDimensions": ["2*2"]
    },
    {
      "name": "StudyProgress",
      "description": "学习进度卡片",
      "src": "./ets/widget/pages/StudyProgressCard.ets",
      "window": {
        "designWidth": 720,
        "autoDesignWidth": true
      },
      "colorMode": "auto",
      "isDefault": false,
      "updateEnabled": true,
      "updateDuration": 1,
      "defaultDimension": "2*4",
      "supportDimensions": ["2*4"]
    }
  ]
}
```

### 9.5 卡片与应用通信机制（MusicCard 方案）

> 以下内容来自 MusicCard 音乐服务卡片项目，展示了更完整的卡片通信机制。

#### 9.5.1 通信架构

```
┌─────────────────┐     call事件      ┌──────────────────┐
│  卡片 (Widget)   │ ───────────────► │  EntryAbility    │
│  PlayControlCard │                  │  (应用入口)       │
│  DynamicLyrics   │ ◄─────────────── │                  │
└─────────────────┘   updateForm      └────────┬─────────┘
                                               │
                                               ▼
┌─────────────────┐                  ┌──────────────────┐
│ EntryFormAbility │                  │  MediaService    │
│ (卡片生命周期)    │                  │  (音频播放服务)   │
└─────────────────┘                  └──────────────────┘
```

#### 9.5.2 卡片发送事件 (postCardAction)

卡片通过 `postCardAction` 向应用发送 call 或 router 事件：

```typescript
// entry/src/main/ets/widget/model/ActionUtils.ets
import { CallMethod, ENTRY_ABILITY, FormCarAction, PlayActionType, RouterType } from './FormCardConstant';

class ActionUtils {
  // 播放控制事件（call 事件，不拉起应用）
  public playByAction(component: Object, type: PlayActionType, formId: string) {
    postCardAction(component, {
      action: FormCarAction.CALL,
      abilityName: ENTRY_ABILITY,
      params: {
        method: CallMethod.PLAY_BY_ACTION,
        playActionType: type,          // PLAY/PAUSE/PREVIOUS/NEXT
        formId: formId,
      },
    });
  }

  // 请求更新卡片数据
  public updateControlCardAction(component: Object, formId: string) {
    postCardAction(component, {
      action: FormCarAction.CALL,
      abilityName: ENTRY_ABILITY,
      params: {
        method: CallMethod.REQUEST_UPDATE_CARD,
        formId: formId,
      },
    });
  }

  // 收藏操作
  collectAction(component: Object, type: string, formId: string, songId: string) {
    postCardAction(component, {
      action: FormCarAction.CALL,
      abilityName: ENTRY_ABILITY,
      params: {
        method: CallMethod.COLLECT_ACTION,
        collectActionType: type,
        formId: formId,
        songId: songId,
      },
    });
  }

  // 跳转应用页面（router 事件，拉起应用）
  jumpPlayPage(component: Object) {
    postCardAction(component, {
      action: FormCarAction.ROUTER,
      abilityName: ENTRY_ABILITY,
      params: {
        type: RouterType.PLAYER,
      },
    });
  }
}

export default new ActionUtils();
```

#### 9.5.3 应用接收事件 (callee.on)

应用通过 `callee.on` 注册回调函数接收卡片事件：

```typescript
// entry/src/main/ets/entryability/EntryAbility.ets
import { rpc } from '@kit.IPCKit';

export default class EntryAbility extends UIAbility {
  // 播放控制回调
  playByActionCall = (data: rpc.MessageSequence) => {
    try {
      let params: Record<string, string> = JSON.parse(data.readString());
      let playActionType: PlayActionType = params.playActionType as PlayActionType;
      MediaService.getInstance().playByAction(playActionType);
    } catch (err) {
      Logger.error(TAG, `playByActionCall err: ${(err as BusinessError).message}`);
    }
    return null;
  };

  // 收藏操作回调
  collectActionCall = (data: rpc.MessageSequence) => {
    try {
      let params: Record<string, string> = JSON.parse(data.readString());
      if (params.collectActionType === CollectAction.COLLECTED) {
        songRdbHelper.updateCollected(params.songId, CollectAction.COLLECTED);
        FormUtils.updateCardCollectStatus(context, true);
      } else {
        songRdbHelper.updateCollected(params.songId, CollectAction.UNCOLLECTED);
        FormUtils.updateCardCollectStatus(context, false);
      }
    } catch (err) {
      Logger.error(TAG, `collectActionCall err: ${(err as BusinessError).message}`);
    }
    return null;
  };

  // 请求更新卡片数据回调
  requestUpdatePlayCard = (data: rpc.MessageSequence) => {
    try {
      let params: Record<string, string> = JSON.parse(data.readString());
      let formId = params.formId;
      if (formId) {
        FormUtils.updateMusicControlSingle(context, formId);
      }
    } catch (err) {
      Logger.error(TAG, `requestUpdatePlayCard err: ${(err as BusinessError).message}`);
    }
    return null;
  };

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam) {
    // 注册回调
    try {
      this.callee.on('playByAction', this.playByActionCall);
      this.callee.on('collectAction', this.collectActionCall);
      this.callee.on('requestUpdatePlayCard', this.requestUpdatePlayCard);
    } catch (error) {
      Logger.error(TAG, `callee register failed: ${JSON.stringify(error)}`);
    }
  }

  onDestroy() {
    // 注销回调
    try {
      this.callee.off('playByAction');
      this.callee.off('collectAction');
      this.callee.off('requestUpdatePlayCard');
    } catch (err) {
      Logger.error(TAG, `callee off err: ${(err as BusinessError).message}`);
    }
  }
}
```

#### 9.5.4 应用主动更新卡片 (FormUtils)

```typescript
// entry/src/main/ets/utils/FormUtils.ets
import { formBindingData, formProvider } from '@kit.FormKit';

class FormUtils {
  // 更新所有播控卡片
  public async updateMusicControlCards(context: Context, songItem: SongItem, isPlay: boolean) {
    let isCollected = await SongRdbHelper.getInstance(context).isCollected(songItem.id);
    let imageDealData = await ImageUtils.getImageDealData(context, songItem.label);
    
    // 查询所有播控卡片
    let formList: Array<FormInfo> = await FormRdbHelper.getInstance(context)
      .queryFormByName('PlayControlCard');
    
    // 构建更新数据
    let formData = new FormControlData();
    formData.isPlay = isPlay;
    formData.singer = songItem.singer;
    formData.title = songItem.title;
    formData.songId = songItem.id;
    formData.musicCover = songItem.label;
    formData.isCollected = isCollected;
    formData.imageColorHex = imageDealData.imageColorHex;
    
    // 更新每个卡片
    formList.forEach((formInfo) => {
      this.updateForm(formInfo.formId, formData);
    });
  }

  // 更新单个卡片
  private updateForm(formId: string, updateData: object) {
    let formMsg = formBindingData.createFormBindingData(updateData);
    formProvider.updateForm(formId, formMsg)
      .then(() => Logger.info(TAG, `updateForm success`))
      .catch((error: BusinessError) => Logger.error(TAG, `updateForm failed`));
  }

  // 更新卡片播放状态
  public async updateCardPlayStatus(context: Context, isPlay: boolean) {
    class CardUpdateData {
      isPlay: boolean = isPlay;
    }
    let data = new CardUpdateData();
    let formList = await FormRdbHelper.getInstance(context).queryFormByName('PlayControlCard');
    formList.forEach((formInfo) => {
      this.updateForm(formInfo.formId, data);
    });
  }
}

export default new FormUtils();
```

#### 9.5.5 播控卡片 UI 实现

```typescript
// entry/src/main/ets/widget/pages/PlayControlCard2x4.ets
let storageUpdateCall = new LocalStorage();

@Entry(storageUpdateCall)
@Component
struct PlayControlCard2x4 {
  @LocalStorageProp('formId') formId: string = '';
  @LocalStorageProp('isPlay') isPlay: boolean = false;
  @LocalStorageProp('title') title: string = 'SongName';
  @LocalStorageProp('singer') singer: string = 'Singer';
  @LocalStorageProp('musicCover') musicCover: Resource = $r('app.media.ic_dream');
  @LocalStorageProp('isCollected') isCollected: boolean = false;
  @LocalStorageProp('imageColorHex') imageColorHex: string = '18191d';
  @LocalStorageProp('isNeedRequestUpdate') @Watch('requestData') isNeedRequestUpdate: boolean = false;

  // 卡片首次显示时请求数据
  requestData() {
    ActionUtils.updateControlCardAction(this, this.formId);
  }

  build() {
    RelativeContainer() {
      // 封面图
      Image(this.musicCover)
        .height('100%')
        .borderRadius(10)
        .aspectRatio(1)
        .onClick(() => ActionUtils.jumpPlayPage(this))

      // 收藏按钮
      SymbolGlyph(this.isCollected ? $r('sys.symbol.heart_fill') : $r('sys.symbol.heart'))
        .fontSize(24)
        .fontColor(['#E5FFFFFF'])
        .onClick(() => {
          ActionUtils.collectAction(this,
            this.isCollected ? CollectAction.UNCOLLECTED : CollectAction.COLLECTED,
            this.formId, this.songId);
        })

      // 歌曲信息
      Text($r(this.title)).fontSize(16).fontWeight(700).fontColor(Color.White)
      Text($r(this.singer)).fontSize(14).fontColor(Color.White).opacity(0.6)

      // 播放控制按钮
      Row() {
        SymbolGlyph($r('sys.symbol.backward_end_fill'))
          .fontSize(24).fontColor(['#E5FFFFFF'])
          .onClick(() => ActionUtils.playByAction(this, PlayActionType.PREVIOUS, this.formId))

        SymbolGlyph(this.isPlay ? $r('sys.symbol.pause') : $r('sys.symbol.play_fill'))
          .fontSize(24).fontColor(['#E5FFFFFF'])
          .onClick(() => {
            ActionUtils.playByAction(this,
              this.isPlay ? PlayActionType.PAUSE : PlayActionType.PLAY,
              this.formId);
          })

        SymbolGlyph($r('sys.symbol.forward_end_fill'))
          .fontSize(24).fontColor(['#E5FFFFFF'])
          .onClick(() => ActionUtils.playByAction(this, PlayActionType.NEXT, this.formId))
      }
    }
    .linearGradient({
      direction: GradientDirection.Bottom,
      colors: [
        [`#ff${this.imageColorHex}`, 0.0],
        [`#cc${this.imageColorHex}`, 0.5],
        [`#ff${this.imageColorHex}`, 1.0]
      ]
    })
  }
}
```

### 9.6 音频播放服务 (AVPlayer + AVSession)

> MusicCard 项目中的完整音频播放服务实现。

```typescript
// entry/src/main/ets/utils/MediaService.ets
import { media } from '@kit.MediaKit';
import { avSession } from '@kit.AVSessionKit';
import { wantAgent } from '@kit.AbilityKit';

export class MediaService {
  private static instance: MediaService;
  private avPlayer?: media.AVPlayer;
  private session?: avSession.AVSession;
  private isPrepared: boolean = false;
  private musicIndex: number = 0;
  private songList: SongItem[] = [];

  public static getInstance(): MediaService {
    if (!MediaService.instance) {
      MediaService.instance = new MediaService();
    }
    return MediaService.instance;
  }

  // 初始化播放器
  public initAudioPlayer(songList: Array<SongItem>, currentSong: SongItem): void {
    this.songList = songList;
    media.createAVPlayer().then(async (avPlayer) => {
      if (avPlayer) {
        this.avPlayer = avPlayer;
        this.loadAsset(currentSong);
        this.setAVPlayerCallback();
        this.createSession();
      }
    });
  }

  // 设置播放器回调
  private setAVPlayerCallback(): void {
    if (!this.avPlayer) return;

    this.avPlayer.on('stateChange', async (state: string) => {
      switch (state) {
        case 'idle':
          this.isPrepared = false;
          this.loadAsset();
          break;
        case 'initialized':
          this.prepare();
          break;
        case 'prepared':
          this.isPrepared = true;
          if (!this.isFirstLoadAsset) {
            this.play();
            this.setAVMetadata();
          }
          break;
        case 'playing':
          this.setCallBackData(true);
          this.updateSessionPlayState(true);
          break;
        case 'paused':
          this.setCallBackData(false);
          this.updateSessionPlayState(false);
          break;
        case 'completed':
          this.playCompleteAuto();
          break;
      }
    });

    this.avPlayer.on('timeUpdate', (updateTime: number) => {
      if (this.timeUpdateCallBack) {
        this.timeUpdateCallBack(updateTime, MediaTools.msToCountdownTime(updateTime));
      }
    });
  }

  // 创建媒体会话（用于系统播控中心）
  private async createSession(): Promise<void> {
    try {
      this.session = await avSession.createAVSession(this.context, 'SESSION_NAME', 'audio');
      this.session.activate();

      // 设置启动 Ability
      let wantAgentInfo: wantAgent.WantAgentInfo = {
        wants: [{
          bundleName: this.context.abilityInfo.bundleName,
          abilityName: this.context.abilityInfo.name,
        }],
        operationType: wantAgent.OperationType.START_ABILITIES,
        requestCode: 0,
      };
      const agent = await wantAgent.getWantAgent(wantAgentInfo);
      this.session.setLaunchAbility(agent);

      // 监听系统播控中心事件
      this.session.on('play', () => this.play());
      this.session.on('pause', () => this.pause());
      this.session.on('playNext', () => this.playNext());
      this.session.on('playPrevious', () => this.playPrevious());
    } catch (err) {
      Logger.error(TAG, `createSession err: ${(err as BusinessError).message}`);
    }
  }

  // 播放控制
  public playByAction(action: PlayActionType): void {
    switch (action) {
      case PlayActionType.PAUSE:
        this.pause();
        break;
      case PlayActionType.PLAY:
        this.isFirstLoadAsset = false;
        this.play();
        break;
      case PlayActionType.PREVIOUS:
        this.playPrevious();
        break;
      case PlayActionType.NEXT:
        this.playNext();
        break;
    }
  }

  public play(): void {
    if (!this.isPrepared) {
      this.prepare();
    } else {
      this.avPlayer?.play();
    }
  }

  public pause(): void {
    if (this.isPrepared && this.avPlayer) {
      this.avPlayer.pause();
    }
  }

  public playNext(): void {
    this.isFirstLoadAsset = false;
    if (this.musicIndex === this.songList.length - 1) {
      this.playByIndex(0);
    } else {
      this.playByIndex(this.musicIndex + 1);
    }
  }

  public playPrevious(): void {
    this.isFirstLoadAsset = false;
    if (this.musicIndex === 0) {
      this.playByIndex(this.songList.length - 1);
    } else {
      this.playByIndex(this.musicIndex - 1);
    }
  }

  public seek(ms: number): void {
    if (this.isPrepared && this.avPlayer) {
      let seekMode = this.avPlayer.currentTime < ms ? 0 : 1;
      this.avPlayer.seek(ms, seekMode);
    }
  }
}
```

### 9.7 动态歌词同步算法

> 使用二分查找算法实现歌词与播放进度的实时同步。

```typescript
// entry/src/main/ets/entryability/EntryAbility.ets

/**
 * 查找当前播放进度对应的歌词索引
 * @param progress 当前播放进度（毫秒）
 * @param lrcList 歌词列表
 * @returns 歌词索引，未找到返回 -1
 */
findCurrentLyricIndex(progress: number, lrcList: Array<LrcEntry>): number {
  let low = 0;
  let high = lrcList.length - 1;
  let result = -1;
  const ANIMATION_TIME = 200;  // 动画提前量（毫秒）

  // 提前 200ms 匹配，用于歌词切换动画
  const adjustedProgress = progress + ANIMATION_TIME;

  while (low <= high) {
    const mid = (low + high) >> 1;  // 位运算比 Math.floor 更快
    const currentLine = lrcList[mid];

    if (currentLine.lineStartTime <= adjustedProgress) {
      // 计算有效结束时间（兼容最后一行）
      const endTime = mid === lrcList.length - 1
        ? currentLine.lineStartTime + currentLine.lineDuration
        : Math.min(currentLine.lineStartTime + currentLine.lineDuration,
                   lrcList[mid + 1].lineStartTime);

      // 双重验证：调整后的进度在显示范围内，且真实进度不超过行时长
      if (adjustedProgress < endTime &&
          progress <= currentLine.lineStartTime + currentLine.lineDuration) {
        result = mid;
      }
      low = mid + 1;  // 继续向右搜索更接近的匹配
    } else {
      high = mid - 1;
    }
  }
  return result;
}

// 在播放进度回调中使用
MediaService.getInstance().setTimeUpdateCall(async (progress: number) => {
  const currentIndex = this.findCurrentLyricIndex(progress, this.mLrcEntryList);
  if (currentIndex !== -1) {
    await FormUtils.updateControlWithLyrics(context, this.mLrcEntryList, currentIndex);
  }
});
```

### 9.8 封面主色提取

> 使用 Effect Kit 从封面图提取主色，用于卡片背景渐变。

```typescript
// entry/src/main/ets/utils/ImageUtils.ets
import { effectKit } from '@kit.ArkGraphics2D';
import { image } from '@kit.ImageKit';

class ImageUtils {
  /**
   * 获取图片处理数据（主色、模糊图等）
   */
  async getImageDealData(context: Context, resource: Resource): Promise<ImageDealData> {
    // 1. 加载图片为 PixelMap
    let pixelMap = await this.getPixelMapFromResource(context, resource);

    // 2. 创建颜色提取器
    let colorPicker = await effectKit.createColorPicker(pixelMap);

    // 3. 获取主色
    let mainColor = await colorPicker.getMainColor();

    return {
      imageColor: `rgba(${mainColor.red}, ${mainColor.green}, ${mainColor.blue}, 1)`,
      imageColorHex: this.rgbToHex(mainColor.red, mainColor.green, mainColor.blue),
      blurPixelMap: pixelMap
    };
  }

  /**
   * RGB 转 Hex
   */
  private rgbToHex(r: number, g: number, b: number): string {
    return ((r << 16) | (g << 8) | b).toString(16).padStart(6, '0');
  }

  /**
   * 从资源加载 PixelMap
   */
  private async getPixelMapFromResource(context: Context, resource: Resource): Promise<image.PixelMap> {
    const resourceManager = context.resourceManager;
    const mediaContent = await resourceManager.getMediaContent(resource);
    const imageSource = image.createImageSource(mediaContent.buffer);
    return await imageSource.createPixelMap();
  }
}

export default new ImageUtils();
```

### 9.9 卡片数据持久化 (RDB)

> 使用关系型数据库存储卡片信息，支持按名称查询。

```typescript
// entry/src/main/ets/database/FormRdbHelper.ets
import { relationalStore } from '@kit.ArkData';

export class FormRdbHelper {
  private static instance: FormRdbHelper;
  private rdbStore: relationalStore.RdbStore | null = null;

  private readonly CREATE_TABLE_SQL = `
    CREATE TABLE IF NOT EXISTS form_info (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      form_id TEXT NOT NULL,
      form_name TEXT,
      form_dimension TEXT
    )
  `;

  public static getInstance(context: Context): FormRdbHelper {
    if (!FormRdbHelper.instance) {
      FormRdbHelper.instance = new FormRdbHelper();
      FormRdbHelper.instance.init(context);
    }
    return FormRdbHelper.instance;
  }

  // 插入卡片信息
  async insertForm(formInfo: FormInfo): Promise<number> {
    const valueBucket: relationalStore.ValuesBucket = {
      'form_id': formInfo.formId,
      'form_name': formInfo.formName,
      'form_dimension': formInfo.formDimension
    };
    return await this.rdbStore!.insert('form_info', valueBucket);
  }

  // 按名称查询卡片（支持模糊匹配）
  async queryFormByName(formName: string): Promise<Array<FormInfo>> {
    let predicates = new relationalStore.RdbPredicates('form_info');
    predicates.contains('form_name', formName);
    let resultSet = await this.rdbStore!.query(predicates);

    let formList: Array<FormInfo> = [];
    while (resultSet.goToNextRow()) {
      let formInfo = new FormInfo();
      formInfo.formId = resultSet.getString(resultSet.getColumnIndex('form_id'));
      formInfo.formName = resultSet.getString(resultSet.getColumnIndex('form_name'));
      formInfo.formDimension = resultSet.getString(resultSet.getColumnIndex('form_dimension'));
      formList.push(formInfo);
    }
    resultSet.close();
    return formList;
  }

  // 删除卡片
  async deleteForm(formId: string): Promise<number> {
    let predicates = new relationalStore.RdbPredicates('form_info');
    predicates.equalTo('form_id', formId);
    return await this.rdbStore!.delete(predicates);
  }
}
```

### 9.10 Form Kit 技术对比

| 功能 | 基础方案 (HydroQuiz) | 进阶方案 (MusicCard) |
|------|---------------------|---------------------|
| 卡片通信 | `postCardAction` router | `postCardAction` call + `callee.on` |
| 数据更新 | `formProvider.updateForm` | 同左 + 批量更新 |
| 数据存储 | Preferences | RDB 关系型数据库 |
| 音频播放 | - | AVPlayer + AVSession |
| 实时同步 | 定时刷新 | 播放进度回调 + 二分查找 |
| 背景色 | 固定渐变 | 封面主色提取 |
| 后台播放 | - | KEEP_BACKGROUND_RUNNING |

### 9.11 Form Kit 权限配置

```json5
// module.json5
{
  "module": {
    "requestPermissions": [
      {
        "name": "ohos.permission.KEEP_BACKGROUND_RUNNING",
        "reason": "$string:reason_background",
        "usedScene": {
          "abilities": ["EntryAbility"],
          "when": "always"
        }
      },
      {
        "name": "ohos.permission.INTERNET"
      }
    ],
    "abilities": [
      {
        "name": "EntryAbility",
        "backgroundModes": ["audioPlayback"]
      }
    ],
    "extensionAbilities": [
      {
        "name": "PhoneFormAbility",
        "srcEntry": "./ets/entryformability/EntryFormAbility.ets",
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

---

## 10. ArkWeb 网页组件

### 核心 Kit
```typescript
import { webview } from '@kit.ArkWeb';
```

### 10.1 基础使用

```typescript
@Entry
@Component
struct WebPage {
  // 创建 WebviewController 控制器
  private webController: webview.WebviewController = new webview.WebviewController();
  private isWebReady: boolean = false;

  aboutToAppear(): void {
    // 开启调试模式（开发时使用）
    try {
      webview.WebviewController.setWebDebuggingAccess(true);
    } catch (error) {
      console.error('Failed to set web debugging');
    }
  }

  build() {
    Column() {
      Web({ 
        src: $rawfile('report.html'),  // 加载本地 HTML
        controller: this.webController 
      })
        .width('100%')
        .height('100%')
        .javaScriptAccess(true)      // 启用 JavaScript
        .domStorageAccess(true)      // 启用 DOM 存储
        .fileAccess(true)            // 启用文件访问
        .onPageEnd(() => {
          // 页面加载完成回调
          this.isWebReady = true;
          this.initWebContent();
        })
    }
  }
}
```

### 10.2 ArkTS 调用 JavaScript

```typescript
// 方式1：直接执行 JS 代码
private initWebContent(): void {
  const data = { name: 'test', value: 100 };
  const dataJson = JSON.stringify(data);
  
  // 转义特殊字符，避免 JS 解析错误
  const escapedJson = dataJson
    .replace(/\\/g, '\\\\')
    .replace(/'/g, "\\'")
    .replace(/\n/g, '\\n')
    .replace(/\r/g, '\\r');
  
  // 调用 HTML 中定义的 JS 函数
  this.webController.runJavaScript(`initCharts('${escapedJson}')`);
}

// 方式2：带返回值的调用
private async getWebData(): Promise<string> {
  try {
    const result = await this.webController.runJavaScript('getData()');
    return result;
  } catch (error) {
    return '';
  }
}
```

### 10.3 JavaScript 调用 ArkTS

```typescript
// ArkTS 端注册方法
aboutToAppear(): void {
  // 注册供 JS 调用的方法
  this.webController.registerJavaScriptProxy({
    onButtonClick: (param: string) => {
      console.info('JS called: ' + param);
      // 处理来自 Web 的调用
    },
    getData: () => {
      return JSON.stringify({ status: 'ok' });
    }
  }, 'nativeApp', ['onButtonClick', 'getData']);
}

// HTML 端调用
// <script>
//   nativeApp.onButtonClick('hello');
//   var data = nativeApp.getData();
// </script>
```

### 10.4 加载不同来源的内容

```typescript
// 1. 加载本地 rawfile 资源
Web({ src: $rawfile('index.html'), controller: this.webController })

// 2. 加载网络 URL
Web({ src: 'https://example.com', controller: this.webController })

// 3. 加载 HTML 字符串
this.webController.loadData(
  '<html><body><h1>Hello</h1></body></html>',
  'text/html',
  'UTF-8',
  ''
);
```

### 10.5 常用配置属性

```typescript
Web({ src: $rawfile('index.html'), controller: this.webController })
  .javaScriptAccess(true)           // 启用 JavaScript
  .domStorageAccess(true)           // 启用 localStorage/sessionStorage
  .fileAccess(true)                 // 启用 file:// 协议
  .imageAccess(true)                // 启用图片加载
  .mixedMode(MixedMode.All)         // 允许 HTTPS 页面加载 HTTP 资源
  .cacheMode(CacheMode.Default)     // 缓存模式
  .textZoomRatio(100)               // 文字缩放比例
  .zoomAccess(true)                 // 允许缩放
  .overviewModeAccess(true)         // 概览模式
  .backgroundColor(Color.White)     // 背景色
```

---

## 11. ECharts 图表集成

### 11.1 项目结构

```
entry/src/main/resources/rawfile/
├── echarts.js          # ECharts 库文件（从官网下载）
└── study_report.html   # 图表页面
```

### 11.2 HTML 模板结构

```html
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <title>学习报告</title>
  <!-- 引入 ECharts -->
  <script src="echarts.js"></script>
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    html, body { width: 100%; height: 100%; background: #F5F7FA; }
    .chart-box { width: 100%; height: 260px; }
  </style>
</head>
<body>
  <div class="container">
    <div class="chart-box" id="trendChart"></div>
    <div class="chart-box" id="pieChart"></div>
  </div>
  
  <script>
    var trendChart = null;
    var pieChart = null;

    // 供 ArkTS 调用的初始化函数
    function initCharts(dataJson) {
      try {
        var data = JSON.parse(dataJson);
        initTrendChart(data.weekTrend);
        initPieChart(data.subjectData);
      } catch (e) {
        console.error('initCharts error:', e);
      }
    }

    // 供 ArkTS 调用的更新函数
    function updateCharts(dataJson) {
      initCharts(dataJson);
    }
  </script>
</body>
</html>
```

### 11.3 柱状图实现

```javascript
function initTrendChart(weekTrend) {
  var dom = document.getElementById('trendChart');
  if (!dom) return;
  
  trendChart = echarts.init(dom);
  
  // 处理数据
  var dates = weekTrend.map(function(d) { return d.date.substring(5); });
  var totals = weekTrend.map(function(d) { return d.totalCount; });
  var corrects = weekTrend.map(function(d) { return d.correctCount; });

  trendChart.setOption({
    tooltip: { trigger: 'axis' },
    legend: { data: ['做题数', '正确数'], bottom: 0 },
    grid: { left: 10, right: 10, top: 20, bottom: 40, containLabel: true },
    xAxis: { 
      type: 'category', 
      data: dates,
      axisLine: { lineStyle: { color: '#e8e8e8' } },
      axisLabel: { color: '#999' }
    },
    yAxis: { 
      type: 'value', 
      minInterval: 1,
      axisLine: { show: false },
      splitLine: { lineStyle: { color: '#f0f0f0', type: 'dashed' } }
    },
    series: [
      { 
        name: '做题数', 
        type: 'bar', 
        data: totals,
        itemStyle: { color: '#1890FF', borderRadius: [4, 4, 0, 0] },
        barWidth: 16
      },
      { 
        name: '正确数', 
        type: 'bar', 
        data: corrects,
        itemStyle: { color: '#52C41A', borderRadius: [4, 4, 0, 0] },
        barWidth: 16
      }
    ]
  });
}
```

### 11.4 饼图/环形图实现

```javascript
function initPieChart(subjectData) {
  var dom = document.getElementById('pieChart');
  if (!dom) return;
  
  pieChart = echarts.init(dom);
  
  // 颜色映射
  var COLORS = {
    '001': '#1677FF', '002': '#389E0D', '003': '#D46B08',
    '004': '#C41D7F', '005': '#531DAB', '006': '#006D75'
  };
  var NAMES = {
    '001': '基础知识', '002': '混凝土', '003': '岩土',
    '004': '地基', '005': '量测', '006': '金属结构'
  };
  
  // 处理数据
  var pieData = subjectData
    .filter(function(s) { return s.totalCount > 0; })
    .map(function(s) {
      return { 
        value: s.totalCount, 
        name: NAMES[s.subjectId] || s.subjectId,
        itemStyle: { color: COLORS[s.subjectId] }
      };
    });

  pieChart.setOption({
    tooltip: { 
      trigger: 'item', 
      formatter: '{b}: {c}题 ({d}%)' 
    },
    series: [{
      type: 'pie',
      radius: ['40%', '65%'],  // 环形图：内外半径
      center: ['50%', '50%'],
      itemStyle: { 
        borderRadius: 6, 
        borderColor: '#fff', 
        borderWidth: 2 
      },
      label: { 
        show: true, 
        formatter: '{b}\n{d}%', 
        fontSize: 11 
      },
      data: pieData
    }]
  });
}
```

### 11.5 响应式处理

```javascript
// 监听窗口大小变化，自动调整图表
window.addEventListener('resize', function() {
  if (trendChart) trendChart.resize();
  if (pieChart) pieChart.resize();
});
```

### 11.6 ArkTS 端完整示例

```typescript
import { webview } from '@kit.ArkWeb';

// 数据接口定义
export interface StudyReportData {
  totalQuestions: number;
  completedQuestions: number;
  overallAccuracy: number;
  weekTrend: DailyStudyData[];
  subjectData: SubjectStudyData[];
}

@Entry
@Component
struct StudyReportPage {
  @State isLoading: boolean = true;
  @State reportData: StudyReportData | null = null;
  
  private webController: webview.WebviewController = new webview.WebviewController();
  private isWebReady: boolean = false;

  aboutToAppear(): void {
    this.loadData();
  }

  private async loadData(): Promise<void> {
    try {
      this.reportData = await studyReportService.getReportData();
      if (this.isWebReady) {
        this.initCharts();
      }
    } finally {
      this.isLoading = false;
    }
  }

  private initCharts(): void {
    if (!this.reportData) return;
    
    const dataJson = JSON.stringify(this.reportData);
    const escapedJson = dataJson
      .replace(/\\/g, '\\\\')
      .replace(/'/g, "\\'")
      .replace(/\n/g, '\\n')
      .replace(/\r/g, '\\r');
    
    this.webController.runJavaScript(`initCharts('${escapedJson}')`);
  }

  build() {
    Stack() {
      Web({ src: $rawfile('study_report.html'), controller: this.webController })
        .width('100%')
        .height('100%')
        .javaScriptAccess(true)
        .domStorageAccess(true)
        .onPageEnd(() => {
          this.isWebReady = true;
          if (this.reportData) {
            this.initCharts();
          }
        })

      if (this.isLoading) {
        LoadingProgress().width(40).height(40)
      }
    }
  }
}
```

### 11.7 常用图表类型速查

| 图表类型 | type 值 | 适用场景 |
|----------|---------|----------|
| 柱状图 | `bar` | 数量对比、趋势 |
| 折线图 | `line` | 趋势变化 |
| 饼图 | `pie` | 占比分布 |
| 环形图 | `pie` + radius | 占比分布（带中心空白） |
| 雷达图 | `radar` | 多维度对比 |
| 仪表盘 | `gauge` | 进度、完成率 |

---

## 12. MPChart 原生图表

> MPChart 是 HarmonyOS 原生图表库，无需 WebView，性能更优。

### 安装

```bash
ohpm install @ohos/mpchart
```

### 12.1 折线图完整实现

```typescript
import {
  LineChart, LineChartModel, LineDataSet, LineData,
  EntryOhos, JArrayList, Mode, AxisDependency,
  XAxis, XAxisPosition, IAxisValueFormatter, AxisBase,
  ChartColorStop
} from '@ohos/mpchart'

@Component
struct LineChartDemo {
  // 1. 创建模型
  private model: LineChartModel = new LineChartModel()

  aboutToAppear() {
    this.initChart()
  }

  private initChart() {
    // 2. 配置 X 轴
    const xAxis = this.model.getXAxis()
    xAxis.setPosition(XAxisPosition.BOTTOM)
    xAxis.setDrawGridLines(false)
    xAxis.setTextColor(0x99FFFFFF)
    xAxis.setValueFormatter(new MyXAxisFormatter(this.labels))

    // 3. 配置 Y 轴
    const leftAxis = this.model.getAxisLeft()
    leftAxis.setAxisMinimum(0)
    leftAxis.setAxisMaximum(100)
    leftAxis.setLabelCount(5, true)
    leftAxis.setGridColor(0x20FFFFFF)

    // 隐藏右侧 Y 轴
    this.model.getAxisRight().setEnabled(false)

    // 4. 构建数据
    const values = new JArrayList<EntryOhos>()
    for (let i = 0; i < this.data.length; i++) {
      values.add(new EntryOhos(i, this.data[i].value))
    }

    // 5. 创建数据集
    const dataSet = new LineDataSet(values, '温度')
    dataSet.setMode(Mode.CUBIC_BEZIER)       // 平滑曲线
    dataSet.setColorByColor(0xFF36e27b)      // 线条颜色
    dataSet.setLineWidth(3)
    dataSet.setDrawCircles(false)            // 不画数据点
    dataSet.setDrawFilled(true)              // 填充区域
    dataSet.setAxisDependency(AxisDependency.LEFT)

    // 6. 渐变填充
    const gradient = new JArrayList<ChartColorStop>()
    gradient.add(['#0036e27b', 0.0])  // 底部透明
    gradient.add(['#8036e27b', 1.0])  // 顶部半透明
    dataSet.setGradientFillColor(gradient)

    // 7. 设置数据并刷新
    const dataSets = new JArrayList<ILineDataSet>()
    dataSets.add(dataSet)
    this.model.setData(new LineData(dataSets))
    this.model.invalidate()
  }

  build() {
    // 8. 渲染
    LineChart({ model: this.model })
      .width('100%')
      .height(200)
  }
}
```

### 12.2 自定义轴标签格式化器

```typescript
class TempAxisFormatter implements IAxisValueFormatter {
  getFormattedValue(value: number, axis: AxisBase): string {
    const temp = 20 + (value / 100) * 15  // 归一化值转回温度
    return `${temp.toFixed(0)}°`
  }
}

class DateAxisFormatter implements IAxisValueFormatter {
  private labels: string[]
  
  constructor(labels: string[]) {
    this.labels = labels
  }
  
  getFormattedValue(value: number, axis: AxisBase): string {
    const index = Math.floor(value)
    if (index >= 0 && index < this.labels.length) {
      return this.labels[index]
    }
    return ''
  }
}
```

### 12.3 MPChart 常见问题

| 问题 | 原因 | 解决方案 |
|------|------|----------|
| 图表不显示 | 没调用 invalidate() | 数据更新后调用 `model.invalidate()` |
| 数据点不显示 | setDrawCircles(false) | 设置为 true 或调整圆点大小 |
| 渐变不生效 | 没设置 setDrawFilled(true) | 先启用填充再设置渐变 |

---

## 13. 数据持久化方案

### 13.1 架构设计

采用**单例模式 + Preferences 存储**的方案：

```
┌─────────────────────────────────────────────────────┐
│                    UI 层 (Pages)                     │
├─────────────────────────────────────────────────────┤
│              数据管理层 (Manager 单例)                │
│  ┌──────────────┐ ┌──────────────┐ ┌──────────────┐ │
│  │StudyStatsData│ │WrongBookData │ │FavoritesData │ │
│  └──────────────┘ └──────────────┘ └──────────────┘ │
├─────────────────────────────────────────────────────┤
│              存储层 (Preferences)                    │
│         JSON 序列化 / 反序列化                        │
└─────────────────────────────────────────────────────┘
```

### 13.2 Preferences 存储

```typescript
import { preferences } from '@kit.ArkData'

class DataStore {
  private dataStore: preferences.Preferences | null = null

  // 初始化
  async init(context: Context): Promise<void> {
    this.dataStore = await preferences.getPreferences(context, 'store_name')
  }

  // 读取
  async load<T>(key: string, defaultValue: T): Promise<T> {
    const json = await this.dataStore?.get(key, '') as string
    if (json) {
      return JSON.parse(json) as T
    }
    return defaultValue
  }

  // 写入
  async save(key: string, data: object): Promise<void> {
    await this.dataStore?.put(key, JSON.stringify(data))
    await this.dataStore?.flush()  // 必须调用！
  }
}
```

### 13.3 数据管理器示例

| 管理器 | 存储键 | 数据内容 |
|--------|--------|----------|
| `StudyStatsManager` | `study_stats` | 学习时长、做题数、正确率、周数据 |
| `WrongBookManager` | `wrong_book` | 错题记录、掌握度、练习次数 |
| `FavoritesManager` | `favorites` | 收藏的题目和文章 |
| `AquariumManager` | `aquarium_data` | 鱼缸数据、鱼种信息、水质记录 |

### 13.4 监听器模式

```typescript
class DataStore<T> {
  private data: T
  private listeners: ((data: T) => void)[] = []
  
  addListener(fn: (data: T) => void): void { 
    this.listeners.push(fn) 
  }
  
  removeListener(fn: (data: T) => void): void { 
    this.listeners = this.listeners.filter(l => l !== fn) 
  }
  
  private notify(): void {
    this.listeners.forEach(fn => fn(this.data))
  }
  
  async update(data: T): Promise<void> {
    this.data = data
    await this.save()
    this.notify()  // 通知 UI 刷新
  }
}

// 页面中使用
aboutToAppear(): void {
  studyStatsManager.addListener((stats: StudyStats): void => {
    this.updateUI()
  })
}
```

---

## 14. 主题管理实现

### 14.1 主题数据结构

```typescript
export interface ThemeData {
  primary: string       // 主色
  bgPrimary: string     // 主背景色
  bgSecondary: string   // 次背景色
  bgCard: string        // 卡片背景色
  textPrimary: string   // 主文字颜色
  textSecondary: string // 次文字颜色
  textTertiary: string  // 三级文字颜色
  borderColor: string   // 边框颜色
  borderLight: string   // 浅边框颜色
}

// 浅色主题
const lightTheme: ThemeData = {
  primary: '#36e27b',
  bgPrimary: '#f6f8f7',
  bgSecondary: '#ffffff',
  bgCard: '#ffffff',
  textPrimary: '#111714',
  textSecondary: '#6b7280',
  textTertiary: '#9ca3af',
  borderColor: '#e5e7eb',
  borderLight: '#f3f4f6'
}

// 深色主题
const darkTheme: ThemeData = {
  primary: '#36e27b',
  bgPrimary: '#112117',
  bgSecondary: '#1C2E24',
  bgCard: '#1C2E24',
  textPrimary: '#ffffff',
  textSecondary: '#9eb7a8',
  textTertiary: '#6b7280',
  borderColor: '#2d3d35',
  borderLight: '#1a2e22'
}
```

### 14.2 主题切换机制

```typescript
type ThemeMode = 'light' | 'dark' | 'system'
type ThemeChangeCallback = (mode: ThemeMode, data: ThemeData) => void

class ThemeManager {
  private currentMode: ThemeMode = 'system'
  private systemIsDark: boolean = false
  private callbacks: ThemeChangeCallback[] = []

  // 获取当前主题数据
  getThemeData(): ThemeData {
    return this.isDark() ? darkTheme : lightTheme
  }

  // 判断当前是否深色
  isDark(): boolean {
    if (this.currentMode === 'system') {
      return this.systemIsDark
    }
    return this.currentMode === 'dark'
  }

  // 监听主题变化
  onThemeChange(callback: ThemeChangeCallback): void {
    this.callbacks.push(callback)
  }

  // 切换主题
  toggleTheme(): void {
    const newMode = this.isDark() ? 'light' : 'dark'
    this.setTheme(newMode)
  }

  // 设置主题
  setTheme(mode: ThemeMode): void {
    this.currentMode = mode
    this.notifyCallbacks()
  }

  // 更新系统主题状态
  updateSystemTheme(isDark: boolean): void {
    this.systemIsDark = isDark
    if (this.currentMode === 'system') {
      this.notifyCallbacks()
    }
  }

  private notifyCallbacks(): void {
    const data = this.getThemeData()
    this.callbacks.forEach(cb => cb(this.currentMode, data))
  }
}

export const themeManager = new ThemeManager()
```

### 14.3 页面中使用

```typescript
@State theme: ThemeData = themeManager.getThemeData()
@State isDark: boolean = themeManager.isDark()

aboutToAppear(): void {
  themeManager.onThemeChange((_, data: ThemeData): void => {
    this.theme = data
    this.isDark = themeManager.isDark()
  })
}

// 在 UI 中使用
Text('标题').fontColor(this.theme.textPrimary)
Column().backgroundColor(this.theme.bgCard)
```

---

## 15. 核心算法实现

### 15.1 稳定性评分算法

**评分维度：** 水质(40%) + 兼容性(25%) + 密度(15%) + 数据完整性(10%) + 维护(10%)

```typescript
interface StabilityScore {
  total: number           // 总分 0-100
  waterQuality: number    // 水质得分
  compatibility: number   // 兼容性得分
  density: number         // 密度得分
  dataCompleteness: number // 数据完整性
  maintenance: number     // 维护得分
}

// 计算鱼种温度/pH交集
function calculateParameterRange(fishSpecies: FishSpecies[]): ParameterRange {
  let tempMin = 0, tempMax = 50
  let phMin = 0, phMax = 14
  
  for (const fish of fishSpecies) {
    const tempRange = parseRange(fish.temperatureRange)  // "22-28°C" -> {min:22, max:28}
    tempMin = Math.max(tempMin, tempRange.min)
    tempMax = Math.min(tempMax, tempRange.max)
    
    const phRange = parseRange(fish.phRange)
    phMin = Math.max(phMin, phRange.min)
    phMax = Math.min(phMax, phRange.max)
  }
  
  return { tempMin, tempMax, phMin, phMax }
}

// 根据偏离程度评分
function scoreParameter(current: number, min: number, max: number, maxScore: number): number {
  if (current >= min && current <= max) {
    return maxScore  // 在范围内，满分
  }
  
  const diff = current < min ? min - current : current - max
  if (diff <= 2) return maxScore * 0.7   // 轻微偏离
  if (diff <= 4) return maxScore * 0.4   // 明显偏离
  return maxScore * 0.15                  // 严重偏离
}
```

### 15.2 任务触发判断

```typescript
interface FrequencyRule {
  type: 'daily' | 'interval' | 'weekly' | 'monthly'
  startDate: string
  interval?: number      // 间隔天数
  weekDays?: number[]    // 周几 [0-6]
  monthDay?: number      // 每月几号
}

function shouldTriggerOnDate(freq: FrequencyRule, dateStr: string): boolean {
  const target = parseDate(dateStr)
  const start = parseDate(freq.startDate)
  const diffDays = Math.floor((target.getTime() - start.getTime()) / 86400000)
  
  if (diffDays < 0) return false
  
  switch (freq.type) {
    case 'daily': 
      return true
    case 'interval': 
      return diffDays % (freq.interval || 1) === 0
    case 'weekly': 
      return (freq.weekDays || []).includes(target.getDay())
    case 'monthly': 
      return target.getDate() === freq.monthDay
    default:
      return false
  }
}
```

### 15.3 混养兼容性检测

```typescript
type CompatibilityLevel = 'compatible' | 'caution' | 'incompatible' | 'unknown'

interface CompatibilityResult {
  level: CompatibilityLevel
  score: number
  issues: string[]
}

// 检查两鱼种兼容性
function checkPairCompatibility(fish1: FishSpecies, fish2: FishSpecies): CompatibilityLevel {
  // 明确不兼容
  if (fish1.incompatibleWith?.includes(fish2.name)) return 'incompatible'
  if (fish2.incompatibleWith?.includes(fish1.name)) return 'incompatible'
  
  // 需要注意
  if (fish1.cautionWith?.includes(fish2.name)) return 'caution'
  if (fish2.cautionWith?.includes(fish1.name)) return 'caution'
  
  // 明确兼容
  if (fish1.compatibleWith?.includes(fish2.name)) return 'compatible'
  if (fish2.compatibleWith?.includes(fish1.name)) return 'compatible'
  
  // 性格冲突检测
  if (fish1.temperament === '好斗' && fish2.temperament === '温和') return 'caution'
  if (fish2.temperament === '好斗' && fish1.temperament === '温和') return 'caution'
  
  return 'unknown'
}

// 总分计算
function calculateCompatibilityScore(fishList: FishSpecies[], tankVolume: number): CompatibilityResult {
  let score = 100
  const issues: string[] = []
  let incompatibleCount = 0
  let cautionCount = 0
  
  // 检查所有鱼种配对
  for (let i = 0; i < fishList.length; i++) {
    for (let j = i + 1; j < fishList.length; j++) {
      const level = checkPairCompatibility(fishList[i], fishList[j])
      if (level === 'incompatible') {
        incompatibleCount++
        issues.push(`${fishList[i].name} 与 ${fishList[j].name} 不兼容`)
      } else if (level === 'caution') {
        cautionCount++
        issues.push(`${fishList[i].name} 与 ${fishList[j].name} 需注意`)
      }
    }
  }
  
  // 扣分
  score -= incompatibleCount * 25
  score -= cautionCount * 10
  
  // 密度检测
  const totalLength = fishList.reduce((sum, f) => sum + (f.adultSize || 5), 0)
  const densityRatio = totalLength / tankVolume  // cm/L
  if (densityRatio > 2) {
    score -= 30
    issues.push('鱼缸密度过高')
  } else if (densityRatio > 1.5) {
    score -= 15
    issues.push('鱼缸密度偏高')
  }
  
  // 温度范围检测
  const range = calculateParameterRange(fishList)
  if (range.tempMin > range.tempMax) {
    score -= 20
    issues.push('温度需求不兼容')
  }
  
  const level: CompatibilityLevel = 
    score >= 80 ? 'compatible' :
    score >= 60 ? 'caution' : 'incompatible'
  
  return { level, score: Math.max(0, score), issues }
}
```

---

## 16. ArkTS 常见错误与解决方案

> 本节整理了 HarmonyOS ArkTS 开发中常见的编译错误及其解决方案，帮助快速定位和修复问题。

### 16.1 arkts-limited-throw - throw 语句类型限制

**错误信息**: `"throw" statements cannot accept values of arbitrary types`

**原因**: ArkTS 要求 `throw` 语句只能抛出 `Error` 类型的对象。

```typescript
// ❌ 错误写法
throw 'Database not initialized';
throw error;  // error 是 unknown 类型

// ✅ 正确写法
throw new Error('Database not initialized');
throw new Error(`Operation failed: ${(error as Error).message}`);
```

---

### 16.2 arkts-no-utility-types - 不支持工具类型

**错误信息**: `Some of utility types are not supported`

**原因**: ArkTS 不支持 TypeScript 的 utility types，如 `Omit<T, K>`、`Pick<T, K>`、`Partial<T>` 等。

```typescript
// ❌ 错误写法
async saveRecord(record: Omit<AnswerRecord, 'id'>): Promise<string>

// ✅ 正确写法 - 定义独立的接口
export interface AnswerRecordInput {
  questionId: string;
  userAnswer: string;
  isCorrect: boolean;
  answerTime: number;
  createTime: number;
}

async saveRecord(record: AnswerRecordInput): Promise<string>
```

---

### 16.3 arkts-no-obj-literals-as-types - 对象字面量不能作为类型

**错误信息**: `Object literals cannot be used as type declarations`

**原因**: ArkTS 不允许在函数参数中直接使用对象字面量作为类型声明。

```typescript
// ❌ 错误写法
async saveExamRecord(record: {
  examType: string;
  totalCount: number;
}): Promise<string>

// ✅ 正确写法 - 定义独立的接口
export interface ExamRecordInput {
  examType: string;
  totalCount: number;
}

async saveExamRecord(record: ExamRecordInput): Promise<string>
```

---

### 16.4 arkts-no-untyped-obj-literals - 对象字面量必须有类型

**错误信息**: `Object literal must correspond to some explicitly declared class or interface`

**原因**: ArkTS 要求对象字面量必须对应明确声明的类或接口。

```typescript
// ❌ 错误写法
await service.saveRecord({
  questionId: question.id,
  userAnswer: userAnswer,
  isCorrect: isCorrect
});

// ✅ 正确写法 - 先创建类型化的对象
const recordInput: AnswerRecordInput = {
  questionId: question.id,
  userAnswer: userAnswer,
  isCorrect: isCorrect
};
await service.saveRecord(recordInput);
```

---

### 16.5 arkts-no-structural-typing - 不支持结构化类型

**错误信息**: `Structural typing is not supported`

**原因**: ArkTS 不支持结构化类型，两个具有相同结构但不同名称的类型不能互相赋值。

```typescript
// ❌ 错误写法 - 在不同文件中定义相同结构的接口
// MainTabPage.ets
interface TodayStats { total: number; correct: number; }
@State todayStats: TodayStats = { total: 0, correct: 0 };

// AnswerRecordService.ets
export interface TodayStatistics { total: number; correct: number; }

// 赋值时会报错
this.todayStats = await service.getTodayStatistics();  // 类型不匹配！

// ✅ 正确写法 - 导入并使用相同的类型
import { TodayStatistics } from '../services/AnswerRecordService';
@State todayStats: TodayStatistics = { total: 0, correct: 0 };
```

---

### 16.6 @Builder 中不能使用变量声明

**错误信息**: `Only UI component syntax can be written here`

**原因**: `@Builder` 装饰器内部只能包含 UI 组件语法，不能使用变量声明。

```typescript
// ❌ 错误写法
@Builder
WeekDayItem(label: string, dayIndex: number) {
  const isToday = dayIndex === this.getTodayWeekDay();  // 错误！
  Column() {
    Text(isToday ? '✓' : label)
  }
}

// ✅ 正确写法 - 将逻辑抽取到独立方法
private isToday(dayIndex: number): boolean {
  return dayIndex === this.getTodayWeekDay();
}

@Builder
WeekDayItem(label: string, dayIndex: number) {
  Column() {
    Text(this.isToday(dayIndex) ? '✓' : label)
  }
}
```

---

### 16.7 Resource Pack Error - 资源目录结构错误

**错误信息**: `Failed to scan resources: invalid path '...', not a file`

**原因**: `resources/base/profile` 目录只能存放 JSON5 配置文件。

```
// ❌ 错误结构
resources/base/profile/
├── main_pages.json       ✅
└── htmlFolder/           ❌ 不能放文件夹
    └── code.html

// ✅ 正确结构
resources/base/profile/
├── main_pages.json       ✅ 只放 JSON5 配置文件
└── backup_config.json    ✅

planningDoc/              // 参考文件放这里
└── reference/
    └── code.html
```

---

### 16.8 文件结构损坏 - 孤立代码块

**错误信息**: `';' expected`、`Cannot find name 'type'`

**原因**: 函数已正确结束，但后面出现了孤立的代码块。

```typescript
// ❌ 错误结构
export function getQuestions(): Question[] {
  return [
    { id: 'q_001', type: QuestionType.SINGLE, ... },
  ];
}
    // 孤立代码 - 不在任何函数内！
    {
      id: 'q_002',
      type: QuestionType.SINGLE,  // 报错！
    }
  ];
}

// ✅ 正确结构
export function getQuestions(): Question[] {
  return [
    { id: 'q_001', type: QuestionType.SINGLE, ... },
    { id: 'q_002', type: QuestionType.SINGLE, ... }  // 在数组内
  ];
}
```

**诊断方法**: 查看错误行号，检查函数的 `];` 和 `}` 是否提前出现。

---

### 16.9 题目ID重复导致数据异常

**问题现象**: 题库分类页面显示某些科目题目数量为0

**原因**: 数据库使用题目ID作为主键，重复ID导致插入失败。

```typescript
// ❌ 错误 - ID重复
// MockQuestionData.ets
function getMetalQuestions() {
  return [{ id: 'metal_001', ... }];  // ID: metal_001
}

// MetalQuestionsData.ets
export function getMetalQuestions1() {
  return [{ id: 'metal_001', ... }];  // ID重复！
}

// ✅ 正确 - 使用不同的ID
// 方案1：删除重复的基础函数
// 方案2：使用不同的ID前缀
{ id: 'metal_base_001', ... }  // 基础数据
{ id: 'metal_ext_001', ... }   // 扩展数据
```

**诊断方法**:
```bash
grep -r "id: 'metal_001'" entry/src/main/ets/data/
```

---

## 16.10 ArkTS 最佳实践

### 接口定义规范

```typescript
// 输入参数接口
export interface AnswerRecordInput {
  questionId: string;
  userAnswer: string;
  isCorrect: boolean;
  answerTime: number;
  createTime: number;
}

// 返回结果接口
export interface TodayStatistics {
  total: number;
  correct: number;
  accuracy: number;
}
```

### 错误处理规范

```typescript
try {
  // 业务逻辑
} catch (error) {
  Logger.error('[Service] Operation failed', error as Error);
  throw new Error('Operation failed: specific reason');
}
```

### 对象创建规范

```typescript
// ✅ 推荐写法
const result: TodayStatistics = {
  total: 0,
  correct: 0,
  accuracy: 0
};
return result;

// ❌ 不推荐写法
return { total: 0, correct: 0, accuracy: 0 };
```

### 大文件管理规范

```typescript
// ✅ 推荐：按模块拆分数据文件
// ConcreteQuestionsData1.ets - 混凝土基础题目
// ConcreteQuestionsData2.ets - 混凝土进阶题目
// ConcreteQuestionsData3.ets - 混凝土综合题目

// 主文件中导入合并
import { getConcreteQuestions1 } from './ConcreteQuestionsData1';
import { getConcreteQuestions2 } from './ConcreteQuestionsData2';

questions.push(...getConcreteQuestions1(now));
questions.push(...getConcreteQuestions2(now));
```

### ID命名规范

```typescript
// 推荐格式：{科目缩写}_{文件编号}_{序号}
{ id: 'concrete_1_001', ... }  // 混凝土第1个文件第1题
{ id: 'concrete_1_002', ... }  // 混凝土第1个文件第2题
{ id: 'concrete_2_001', ... }  // 混凝土第2个文件第1题
{ id: 'metal_1_001', ... }     // 金属结构第1个文件第1题
```

---

## 错误速查表

| 错误码 | 错误类型 | 快速解决 |
|--------|----------|----------|
| arkts-limited-throw | throw 类型限制 | 使用 `throw new Error()` |
| arkts-no-utility-types | 不支持工具类型 | 定义独立接口替代 |
| arkts-no-obj-literals-as-types | 对象字面量类型 | 定义独立接口 |
| arkts-no-untyped-obj-literals | 无类型对象 | 先声明类型再创建对象 |
| arkts-no-structural-typing | 结构化类型 | 导入使用相同类型定义 |
| 10905209 | @Builder 变量声明 | 抽取到独立方法 |
| 11211101 | 资源目录错误 | profile 只放 JSON5 |

---

## 参考资料

- [ArkTS 语言规范](https://developer.harmonyos.com/cn/docs/documentation/doc-guides-V3/arkts-overview-0000001774279614-V3)
- [ArkTS 与 TypeScript 差异](https://developer.harmonyos.com/cn/docs/documentation/doc-guides-V3/typescript-to-arkts-migration-guide-0000001774119994-V3)
- [HarmonyOS 开发者文档](https://developer.harmonyos.com/)

---

---

## 17. 高德地图 SDK 开发

> 本节整理了 HarmonyOS 高德地图 SDK 的核心功能和使用方法，涵盖地图显示、标记、定位、搜索、路线规划等完整功能。

### 17.1 SDK 模块与安装

#### 模块组成

| 模块 | 包名 | 功能 |
|------|------|------|
| 地图SDK | `@amap/amap_lbs_map3d` | 地图显示、标记、覆盖物等 |
| 搜索SDK | `@amap/amap_lbs_search` | POI搜索、路线规划、地理编码等 |
| 定位SDK | `@amap/amap_lbs_location` | 高精度定位（可选） |
| 公共模块 | `@amap/amap_lbs_common` | 隐私政策、公共类型定义 |

#### 安装配置

```json5
// oh-package.json5
{
  "dependencies": {
    "@amap/amap_lbs_map3d": "^2.1.0",
    "@amap/amap_lbs_search": "^1.0.8",
    "@amap/amap_lbs_common": "^1.0.3"
  }
}
```

---

### 17.2 隐私政策与初始化（必须）

```typescript
import { MapsInitializer } from '@amap/amap_lbs_map3d';
import { ServiceSettings } from '@amap/amap_lbs_search';
import { AMapPrivacyShowStatus, AMapPrivacyInfoStatus, AMapPrivacyAgreeStatus } from '@amap/amap_lbs_common';

// 在 EntryAbility.onCreate() 中调用
private initAMapSDK(): void {
  // 1. 设置隐私政策（必须在初始化之前）
  MapsInitializer.updatePrivacyShow(AMapPrivacyShowStatus.DidShow, AMapPrivacyInfoStatus.DidContain);
  MapsInitializer.updatePrivacyAgree(AMapPrivacyAgreeStatus.DidAgree);
  
  ServiceSettings.updatePrivacyShow(AMapPrivacyShowStatus.DidShow, AMapPrivacyInfoStatus.DidContain, this.context);
  ServiceSettings.updatePrivacyAgree(AMapPrivacyAgreeStatus.DidAgree, this.context);
  
  // 2. 设置 API Key
  MapsInitializer.setApiKey("你的API_Key");
}
```

---

### 17.3 显示地图

```typescript
import { AMap, MapView, MapViewComponent, MapViewManager, MapViewCreateCallback, CameraUpdateFactory, LatLng } from '@amap/amap_lbs_map3d';

const MAP_VIEW_NAME = 'MyMap';

@Entry
@Component
struct MapPage {
  private mapView: MapView | undefined;
  private aMap: AMap | undefined;

  private mapViewCreateCallback: MapViewCreateCallback = (mapview, mapViewName) => {
    if (!mapview || mapViewName !== MAP_VIEW_NAME) return;
    
    this.mapView = mapview;
    this.mapView.onCreate();  // 必须调用
    
    this.mapView.getMapAsync((map: AMap) => {
      this.aMap = map;
      // 移动到指定位置
      const center = new LatLng(39.909187, 116.397451);
      map.moveCamera(CameraUpdateFactory.newLatLngZoom(center, 15));
    });
  };

  aboutToAppear(): void {
    MapViewManager.getInstance().registerMapViewCreatedCallback(this.mapViewCreateCallback);
  }

  aboutToDisappear(): void {
    MapViewManager.getInstance().unregisterMapViewCreatedCallback(this.mapViewCreateCallback);
    this.mapView?.onDestroy();  // 必须调用
  }

  build() {
    MapViewComponent({ mapViewName: MAP_VIEW_NAME })
      .width('100%')
      .height('100%')
  }
}
```

---

### 17.4 地图类型与UI控件

```typescript
import { MapType, UiSettings } from '@amap/amap_lbs_map3d';

// 切换地图类型
aMap.setMapType(MapType.MAP_TYPE_NORMAL);     // 标准地图
aMap.setMapType(MapType.MAP_TYPE_SATELLITE);  // 卫星地图
aMap.setMapType(MapType.MAP_TYPE_NIGHT);      // 夜间地图

// UI控件设置
const uiSettings: UiSettings = aMap.getUiSettings();
uiSettings.setZoomControlsEnabled(true);      // 缩放按钮
uiSettings.setCompassEnabled(true);           // 指南针
uiSettings.setScaleControlsEnabled(true);     // 比例尺
uiSettings.setZoomGesturesEnabled(true);      // 缩放手势
uiSettings.setRotateGesturesEnabled(true);    // 旋转手势
```

---

### 17.5 地图标记 Marker

```typescript
import { Marker, MarkerOptions, BitmapDescriptorFactory } from '@amap/amap_lbs_map3d';

// 添加默认标记
const options = new MarkerOptions();
options.setPosition(new LatLng(39.909187, 116.397451));
options.setTitle('天安门');
options.setSnippet('北京市中心');
options.setDraggable(true);  // 可拖拽
const marker = aMap.addMarker(options);

// 添加彩色标记（必须使用异步方法）
const icon = await BitmapDescriptorFactory.defaultMarkerASync(context, BitmapDescriptorFactory.HUE_GREEN);
options.setIcon(icon);

// 自定义View标记
const customIcon = await BitmapDescriptorFactory.fromView(() => {
  this.CustomMarkerBuilder();  // @Builder 方法
});
options.setIcon(customIcon);

// 标记点击事件
aMap.setOnMarkerClickListener((marker: Marker): boolean => {
  marker.showInfoWindow();
  return true;
});
```

---

### 17.6 定位蓝点

```typescript
import { MyLocationStyle, OnLocationChangedListener } from '@amap/amap_lbs_map3d';
import { geoLocationManager } from '@kit.LocationKit';

// 配置定位样式
const locationStyle = new MyLocationStyle();
locationStyle.myLocationType(MyLocationStyle.LOCATION_TYPE_LOCATE);  // 定位一次
locationStyle.strokeColor(0x800000FF);   // 精度圈边框
locationStyle.radiusFillColor(0x200000FF);  // 精度圈填充

aMap.setMyLocationStyle(locationStyle);
aMap.setLocationSource(this);  // 实现 LocationSource 接口
aMap.setMyLocationEnabled(true);

// LocationSource 接口实现
activate(listener: OnLocationChangedListener): void {
  geoLocationManager.getCurrentLocation({
    priority: geoLocationManager.LocationRequestPriority.FIRST_FIX
  }).then((location) => {
    listener.onLocationChanged(location);
  });
}

deactivate(): void {
  // 停止定位
}
```

**定位模式**:
| 模式 | 说明 |
|------|------|
| `LOCATION_TYPE_SHOW` | 只显示位置 |
| `LOCATION_TYPE_LOCATE` | 定位一次并移动 |
| `LOCATION_TYPE_FOLLOW` | 持续跟随 |
| `LOCATION_TYPE_MAP_ROTATE` | 地图随方向旋转 |

---

### 17.7 POI 搜索

```typescript
import { PoiSearch, PoiQuery, PoiResult, PoiItem, OnPoiSearchListener, PoiSearchBound, LatLonPoint } from '@amap/amap_lbs_search';

// 初始化
const poiSearch = new PoiSearch(context, undefined);
poiSearch.setOnPoiSearchListener({
  onPoiSearched: (result: PoiResult | undefined, errorCode: number) => {
    if (errorCode === 1000 && result) {
      const pois = result.getPois();
      pois?.forEach((poi: PoiItem) => {
        console.log(poi.getTitle(), poi.getSnippet(), poi.getDistance());
      });
    }
  },
  onPoiItemSearched: () => {}
});

// 关键字搜索
const query = new PoiQuery('餐厅', '', '北京');
query.setPageSize(20);
poiSearch.setQuery(query);
poiSearch.searchPOIAsyn();

// 周边搜索
const centerPoint = new LatLonPoint(39.909187, 116.397451);
const bound = PoiSearchBound.createCircleSearchBound(centerPoint, 3000);  // 3公里
poiSearch.setBound(bound);
poiSearch.searchPOIAsyn();
```

---

### 17.8 地理编码与逆地理编码

```typescript
import { GeocodeSearch, GeocodeQuery, ReGeocodeQuery, LatLonPoint } from '@amap/amap_lbs_search';

const geocodeSearch = new GeocodeSearch(context);
geocodeSearch.setOnGeocodeSearchListener({
  // 地址 → 坐标
  onGeocodeSearched: (result, errorCode) => {
    const address = result?.getGeocodeAddressList()?.[0];
    const point = address?.getLatLonPoint();
    console.log(point?.getLatitude(), point?.getLongitude());
  },
  // 坐标 → 地址
  onReGeocodeSearched: (result, errorCode) => {
    const address = result?.getReGeocodeAddress();
    console.log(address?.getFormatAddress());
  }
});

// 地理编码
const geoQuery = new GeocodeQuery('北京市天安门', '北京');
geocodeSearch.getFromLocationNameAsyn(geoQuery);

// 逆地理编码
const point = new LatLonPoint(39.909187, 116.397451);
const reGeoQuery = new ReGeocodeQuery(point, 200, 'base');
geocodeSearch.getFromLocationAsyn(reGeoQuery);
```

---

### 17.9 路线规划

```typescript
import { RouteSearch, DriveRouteQuery, WalkRouteQuery, FromAndTo, LatLonPoint, DrivePath } from '@amap/amap_lbs_search';

const routeSearch = new RouteSearch(context);
routeSearch.setRouteSearchListener({
  onDriveRouteSearched: (result, errorCode) => {
    const path = result?.getPaths()?.[0] as DrivePath;
    console.log('距离:', path?.getDistance(), '时间:', path?.getDuration());
    
    // 绘制路线
    const steps = path?.getSteps();
    steps?.forEach(step => {
      const polyline = step.getPolyline();  // 坐标点数组
    });
  },
  onWalkRouteSearched: (result, errorCode) => { /* 步行路线 */ },
  onBusRouteSearched: () => {},
  onRideRouteSearched: () => {}
});

// 驾车路线
const fromAndTo = new FromAndTo(
  new LatLonPoint(39.942295, 116.335891),  // 起点
  new LatLonPoint(39.995576, 116.481288)   // 终点
);
const driveQuery = new DriveRouteQuery(fromAndTo, RouteSearch.DrivingDefault, undefined, undefined, '');
routeSearch.calculateDriveRouteAsyn(driveQuery);

// 步行路线
const walkQuery = new WalkRouteQuery(fromAndTo);
routeSearch.calculateWalkRouteAsyn(walkQuery);
```

**驾车策略**:
| 策略 | 说明 |
|------|------|
| `DrivingDefault` | 速度优先 |
| `DrivingNoHighway` | 不走高速 |
| `DrivingNoFare` | 避免收费 |
| `DrivingShortest` | 距离最短 |

---

### 17.10 绘图与测距

```typescript
import { Polyline, PolylineOptions, Polygon, PolygonOptions, Circle, CircleOptions, AMapUtils } from '@amap/amap_lbs_map3d';

// 绘制折线
const polylineOptions = new PolylineOptions();
polylineOptions.setPoints([point1, point2, point3]);
polylineOptions.setWidth(8);
polylineOptions.setColor(0xFF2196F3);
const polyline = aMap.addPolyline(polylineOptions);

// 绘制多边形
const polygonOptions = new PolygonOptions();
polygonOptions.setPoints([point1, point2, point3]);
polygonOptions.setStrokeWidth(5);
polygonOptions.setStrokeColor(0xFF4CAF50);
polygonOptions.setFillColor(0x304CAF50);
const polygon = aMap.addPolygon(polygonOptions);

// 绘制圆形
const circleOptions = new CircleOptions();
circleOptions.setCenter(center);
circleOptions.setRadius(1000);  // 米
circleOptions.setStrokeColor(0xFFFF9800);
circleOptions.setFillColor(0x30FF9800);
const circle = aMap.addCircle(circleOptions);

// 测距与面积计算
const distance = AMapUtils.calculateLineDistance(point1, point2);  // 两点距离（米）
const area = AMapUtils.calculateArea(points);  // 多边形面积（平方米）
```

---

### 17.11 地图事件监听

```typescript
// 地图点击
aMap.setOnMapClickListener((point: LatLng) => {
  console.log('点击:', point.latitude, point.longitude);
});

// 地图长按
aMap.setOnMapLongClickListener((point: LatLng) => {
  console.log('长按:', point.latitude, point.longitude);
});

// 相机变化
aMap.setOnCameraChangeListener(new OnCameraChangeListener(
  (position) => { /* 移动中 */ },
  (position) => { /* 移动结束 */ }
));

// POI点击
aMap.addOnPOIClickListener((poi: Poi) => {
  console.log('POI:', poi.getName(), poi.getPoiId());
});
```

---

### 17.12 权限配置

```json5
// module.json5
{
  "requestPermissions": [
    {
      "name": "ohos.permission.INTERNET",
      "reason": "$string:permission_internet_reason",
      "usedScene": { "abilities": ["EntryAbility"], "when": "always" }
    },
    {
      "name": "ohos.permission.LOCATION",
      "reason": "$string:permission_location_reason",
      "usedScene": { "abilities": ["EntryAbility"], "when": "inuse" }
    },
    {
      "name": "ohos.permission.APPROXIMATELY_LOCATION",
      "reason": "$string:permission_location_reason",
      "usedScene": { "abilities": ["EntryAbility"], "when": "inuse" }
    }
  ]
}
```

---

### 17.13 高德地图 API 速查表

| 功能 | 核心类 | 关键方法 |
|------|--------|----------|
| 地图显示 | `MapViewComponent` | `getMapAsync()` |
| 地图控制 | `AMap` | `moveCamera()`, `animateCamera()` |
| 标记 | `MarkerOptions` | `addMarker()`, `setIcon()` |
| 定位 | `MyLocationStyle` | `setMyLocationEnabled()` |
| POI搜索 | `PoiSearch` | `searchPOIAsyn()` |
| 地理编码 | `GeocodeSearch` | `getFromLocationNameAsyn()` |
| 逆地理编码 | `GeocodeSearch` | `getFromLocationAsyn()` |
| 路线规划 | `RouteSearch` | `calculateDriveRouteAsyn()` |
| 折线 | `PolylineOptions` | `addPolyline()` |
| 多边形 | `PolygonOptions` | `addPolygon()` |
| 圆形 | `CircleOptions` | `addCircle()` |
| 测距 | `AMapUtils` | `calculateLineDistance()` |
| 面积 | `AMapUtils` | `calculateArea()` |

---

> 文档版本: 1.2  
> 更新日期: 2025-12-20  
> 整理自 HydroQuiz 项目开发实践 + 高德地图 HarmonyOS SDK 教程

---

## 18. 华为原生地图 (Map Kit) 开发

> 本节整理了 HarmonyOS 原生 Map Kit 的核心功能，无需第三方 SDK，直接使用系统能力实现地图功能。

### 18.1 核心模块与导入

```typescript
// 地图核心模块
import { map, mapCommon, MapComponent } from '@kit.MapKit';

// 搜索服务
import { site } from '@kit.MapKit';

// 导航服务
import { navi } from '@kit.MapKit';

// 定位服务
import { geoLocationManager } from '@kit.LocationKit';
```

**Map Kit 优势**：
- 无需申请第三方 API Key
- 系统级集成，性能更优
- 与 HarmonyOS 深度整合

---

### 18.2 显示地图

```typescript
import { map, mapCommon, MapComponent } from '@kit.MapKit';
import { AsyncCallback } from '@kit.BasicServicesKit';

@Entry
@Component
struct BasicMap {
  private mapOptions?: mapCommon.MapOptions;
  private callback?: AsyncCallback<map.MapComponentController>;
  private mapController?: map.MapComponentController;
  private mapEventManager?: map.MapEventManager;

  @State isMapReady: boolean = false;

  aboutToAppear(): void {
    // 地图初始化参数
    this.mapOptions = {
      position: {
        target: { latitude: 39.909187, longitude: 116.397451 },
        zoom: 15
      }
    };

    // 地图初始化回调
    this.callback = async (err, mapController) => {
      if (!err) {
        this.mapController = mapController;
        this.mapEventManager = mapController.getEventManager();
        this.isMapReady = true;

        // 监听地图加载完成
        this.mapEventManager.on("mapLoad", () => {
          console.info('Map loaded');
        });
      }
    };
  }

  // 页面显示时将地图切换到前台
  onPageShow(): void {
    this.mapController?.show();
  }

  // 页面隐藏时将地图切换到后台
  onPageHide(): void {
    this.mapController?.hide();
  }

  build() {
    MapComponent({ mapOptions: this.mapOptions, mapCallback: this.callback })
      .width('100%')
      .height('100%')
  }
}
```

---

### 18.3 地图类型与日夜模式

```typescript
// 地图类型
this.mapController.setMapType(mapCommon.MapType.STANDARD);  // 标准地图
this.mapController.setMapType(mapCommon.MapType.TERRAIN);   // 地形地图
this.mapController.setMapType(mapCommon.MapType.NONE);      // 空白地图

// 日夜模式
this.mapController.setDayNightMode(mapCommon.DayNightMode.DAY);    // 日间模式
this.mapController.setDayNightMode(mapCommon.DayNightMode.NIGHT);  // 夜间模式
```

---

### 18.4 UI控件与手势控制

```typescript
// UI控件
this.mapController.setZoomControlsEnabled(true);      // 缩放按钮
this.mapController.setCompassControlsEnabled(true);   // 指南针
this.mapController.setScaleControlsEnabled(true);     // 比例尺

// 手势控制
this.mapController.setZoomGesturesEnabled(true);      // 缩放手势
this.mapController.setRotateGesturesEnabled(true);    // 旋转手势
this.mapController.setScrollGesturesEnabled(true);    // 滑动手势
```

---

### 18.5 相机控制

```typescript
// 移动到指定位置
const position: mapCommon.LatLng = { latitude: 39.909187, longitude: 116.397451 };
const cameraUpdate: map.CameraUpdate = map.newLatLng(position, 15);  // 位置 + 缩放级别

// 直接移动
this.mapController.moveCamera(cameraUpdate);

// 动画移动
this.mapController.animateCamera(cameraUpdate, 1000);  // 1秒动画

// 获取当前相机位置
const cameraPosition = this.mapController.getCameraPosition();
console.log('中心点:', cameraPosition.target);
console.log('缩放级别:', cameraPosition.zoom);
console.log('旋转角度:', cameraPosition.bearing);
console.log('倾斜角度:', cameraPosition.tilt);
```

---

### 18.6 地图事件监听

```typescript
const eventManager = this.mapController.getEventManager();

// 地图点击
eventManager.on("mapClick", (position: mapCommon.LatLng) => {
  console.log('点击:', position.latitude, position.longitude);
});

// 地图长按
eventManager.on("mapLongClick", (position: mapCommon.LatLng) => {
  console.log('长按:', position.latitude, position.longitude);
});

// 相机变化
eventManager.on("cameraChange", () => {
  const pos = this.mapController.getCameraPosition();
  console.log('相机变化:', pos.zoom);
});

// 地图加载完成
eventManager.on("mapLoad", () => {
  console.log('地图加载完成');
});

// 标记点击
eventManager.on("markerClick", (marker: map.Marker) => {
  console.log('标记点击:', marker.getTitle());
  marker.setInfoWindowVisible(true);
});
```

---

### 18.7 添加标记 Marker

```typescript
// 添加标记
const markerOptions: mapCommon.MarkerOptions = {
  position: { latitude: 39.909187, longitude: 116.397451 },
  title: '天安门',
  snippet: '北京市中心',
  clickable: true,
  icon: 'marker_red.svg'  // rawfile 中的图标
};

const marker = await this.mapController.addMarker(markerOptions);

// 标记操作
marker.setTitle('新标题');
marker.setPosition({ latitude: 39.92, longitude: 116.40 });
marker.setClickable(true);
marker.setInfoWindowVisible(true);  // 显示信息窗口
marker.remove();  // 移除标记
```

---

### 18.8 绘制覆盖物

```typescript
// 绘制折线
const polyline = await this.mapController.addPolyline({
  points: [
    { latitude: 39.909, longitude: 116.397 },
    { latitude: 39.915, longitude: 116.404 },
    { latitude: 39.920, longitude: 116.410 }
  ],
  width: 8,
  color: 0xFF2196F3,  // ARGB 蓝色
  clickable: false
});

// 绘制多边形
const polygon = await this.mapController.addPolygon({
  points: [
    { latitude: 39.909, longitude: 116.397 },
    { latitude: 39.915, longitude: 116.404 },
    { latitude: 39.920, longitude: 116.390 }
  ],
  strokeWidth: 6,
  strokeColor: 0xFF4CAF50,   // 绿色边框
  fillColor: 0x304CAF50      // 半透明绿色填充
});

// 绘制圆形
const circle = await this.mapController.addCircle({
  center: { latitude: 39.909187, longitude: 116.397451 },
  radius: 1000,  // 米
  strokeWidth: 6,
  strokeColor: 0xFFFF9800,
  fillColor: 0x30FF9800
});

// 移除覆盖物
polyline.remove();
polygon.remove();
circle.remove();
```

---

### 18.9 POI 搜索 (site)

```typescript
import { site } from '@kit.MapKit';

// 周边搜索
const params: site.NearbySearchParams = {
  location: { latitude: 39.909187, longitude: 116.397451 },
  radius: 5000,        // 搜索半径（米）
  query: '餐厅',       // 搜索关键词
  pageSize: 10,
  pageIndex: 1,
  language: 'zh'
};

const result = await site.nearbySearch(params);
if (result && result.sites) {
  result.sites.forEach((s: site.Site) => {
    console.log('名称:', s.name);
    console.log('地址:', s.formatAddress);
    console.log('坐标:', s.location);
  });
}
```

---

### 18.10 路线规划 (navi)

```typescript
import { navi } from '@kit.MapKit';

// 驾车路线
const driveParams: navi.DrivingRouteParams = {
  origins: [{ latitude: 39.909187, longitude: 116.397451 }],
  destination: { latitude: 39.999614, longitude: 116.326478 },
  language: 'zh_CN'
};
const driveResult = await navi.getDrivingRoutes(driveParams);

// 步行路线
const walkParams: navi.RouteParams = {
  origins: [{ latitude: 39.909187, longitude: 116.397451 }],
  destination: { latitude: 39.999614, longitude: 116.326478 },
  language: 'zh_CN'
};
const walkResult = await navi.getWalkingRoutes(walkParams);

// 骑行路线
const bikeResult = await navi.getCyclingRoutes(walkParams);

// 处理结果
if (driveResult && driveResult.routes && driveResult.routes.length > 0) {
  const route = driveResult.routes[0];
  console.log('路线信息:', route);
}
```

---

### 18.11 定位功能

```typescript
import { geoLocationManager } from '@kit.LocationKit';
import { abilityAccessCtrl, Permissions } from '@kit.AbilityKit';

// 请求权限
const permissions: Permissions[] = [
  'ohos.permission.APPROXIMATELY_LOCATION',
  'ohos.permission.LOCATION'
];
const atManager = abilityAccessCtrl.createAtManager();
const result = await atManager.requestPermissionsFromUser(context, permissions);

// 获取当前位置
const request: geoLocationManager.CurrentLocationRequest = {
  priority: geoLocationManager.LocationRequestPriority.FIRST_FIX,
  scenario: geoLocationManager.LocationRequestScenario.UNSET,
  maxAccuracy: 100
};

const location = await geoLocationManager.getCurrentLocation(request);
console.log('经度:', location.longitude);
console.log('纬度:', location.latitude);
console.log('精度:', location.accuracy);
```

---

### 18.12 距离计算

```typescript
// 计算两点间距离（米）
function calculateDistance(p1: mapCommon.LatLng, p2: mapCommon.LatLng): number {
  const R = 6371000;  // 地球半径（米）
  const dLat = (p2.latitude - p1.latitude) * Math.PI / 180;
  const dLon = (p2.longitude - p1.longitude) * Math.PI / 180;
  const a = Math.sin(dLat / 2) ** 2 +
            Math.cos(p1.latitude * Math.PI / 180) *
            Math.cos(p2.latitude * Math.PI / 180) *
            Math.sin(dLon / 2) ** 2;
  return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}
```

---

### 18.13 华为 Map Kit API 速查表

| 功能 | 模块 | 关键方法 |
|------|------|----------|
| 地图显示 | `MapComponent` | `mapCallback` |
| 地图控制 | `map.MapComponentController` | `moveCamera()`, `animateCamera()` |
| 相机位置 | `map` | `newLatLng()`, `getCameraPosition()` |
| 地图类型 | `mapCommon.MapType` | `setMapType()` |
| 日夜模式 | `mapCommon.DayNightMode` | `setDayNightMode()` |
| 标记 | `mapCommon.MarkerOptions` | `addMarker()` |
| 折线 | `mapCommon.PolylineOptions` | `addPolyline()` |
| 多边形 | `mapCommon.PolygonOptions` | `addPolygon()` |
| 圆形 | `mapCommon.CircleOptions` | `addCircle()` |
| 事件监听 | `map.MapEventManager` | `on("mapClick")` |
| POI搜索 | `site` | `nearbySearch()` |
| 驾车路线 | `navi` | `getDrivingRoutes()` |
| 步行路线 | `navi` | `getWalkingRoutes()` |
| 骑行路线 | `navi` | `getCyclingRoutes()` |
| 定位 | `geoLocationManager` | `getCurrentLocation()` |

---

### 18.14 高德 vs 华为原生地图对比

| 功能 | 高德地图 SDK | 华为 Map Kit |
|------|-------------|--------------|
| API Key | 需要申请 | 不需要 |
| 地图组件 | `MapViewComponent` | `MapComponent` |
| 控制器获取 | `getMapAsync()` 回调 | `mapCallback` 回调 |
| 相机移动 | `CameraUpdateFactory.newLatLngZoom()` | `map.newLatLng()` |
| 标记添加 | `aMap.addMarker()` | `mapController.addMarker()` |
| POI搜索 | `PoiSearch` | `site.nearbySearch()` |
| 路线规划 | `RouteSearch` | `navi.getDrivingRoutes()` |
| 地理编码 | `GeocodeSearch` | 需配置 API Key |
| 生命周期 | `onCreate()` / `onDestroy()` | `show()` / `hide()` |

---

## 19. 系统提醒通知 (Reminder Agent)

### 19.1 概述

在使用推送功能的时候需要在AGC中 "证书、APP ID 和Profile">APP ID 选择对应的应用在能力开关列表中选择推送服务
接下来的步骤参照一下网址
https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/push-apply-right#section1128516504398
想要在模拟机上测试这个功能
设置>应用和元服务>‘测试应用’>通知>允许通知 和 置顶显示通知

发布的时候需要

HarmonyOS 提供 `reminderAgentManager` API 实现后台提醒功能，即使 App 被杀死也能在指定时间触发通知。

### 19.2 权限配置

在 `module.json5` 中添加权限：

```json
{
  "requestPermissions": [
    {
      "name": "ohos.permission.PUBLISH_AGENT_REMINDER",
      "reason": "$string:reminder_permission_reason",
      "usedScene": {
        "abilities": ["EntryAbility"],
        "when": "always"
      }
    }
  ]
}
```

### 19.3 导入模块

```typescript
import { reminderAgentManager } from '@kit.BackgroundTasksKit'
import { BusinessError } from '@kit.BasicServicesKit'
```

### 19.4 提醒类型

| 类型 | 常量 | 说明 |
|------|------|------|
| 闹钟 | `REMINDER_TYPE_ALARM` | 每天/每周指定时间触发 |
| 日历 | `REMINDER_TYPE_CALENDAR` | 指定日期时间触发（一次性） |
| 倒计时 | `REMINDER_TYPE_TIMER` | 倒计时结束后触发 |

### 19.5 通知槽类型 (slotType)

| 值 | 类型 | 状态栏图标 | 适用场景 |
|----|------|-----------|----------|
| 0 | 其他 | ❌ | 一般通知 |
| 1 | 服务提醒 | ✅ | 提醒、闹钟（推荐） |
| 2 | 内容资讯 | ❌ | 新闻、推送 |
| 3 | 社交通信 | ❌ | 聊天消息 |

> **重要**：要在状态栏显示图标，必须使用 `slotType: 1`

### 19.6 发布闹钟提醒（每日/每周）

```typescript
// 每天 8:30 触发
const alarmReminder: reminderAgentManager.ReminderRequestAlarm = {
  reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_ALARM,
  hour: 8,
  minute: 30,
  daysOfWeek: [1, 2, 3, 4, 5, 6, 7],  // 1=周一, 7=周日
  title: '🐟 喂食提醒',
  content: '该给鱼儿喂食了',
  ringDuration: 30,        // 响铃时长（秒）
  snoozeTimes: 2,          // 贪睡次数
  timeInterval: 300,       // 贪睡间隔（秒）
  notificationId: 1001,    // 通知ID（唯一）
  slotType: 1,             // 服务提醒，状态栏显示图标
  actionButton: [
    { title: '完成', type: reminderAgentManager.ActionButtonType.ACTION_BUTTON_TYPE_CLOSE },
    { title: '稍后', type: reminderAgentManager.ActionButtonType.ACTION_BUTTON_TYPE_SNOOZE }
  ]
}

try {
  const reminderId = await reminderAgentManager.publishReminder(alarmReminder)
  console.info('提醒已发布，ID:', reminderId)
} catch (err) {
  console.error('发布失败:', (err as BusinessError).message)
}
```

### 19.7 发布日历提醒（一次性）

```typescript
// 2025年12月25日 10:00 触发
const calendarReminder: reminderAgentManager.ReminderRequestCalendar = {
  reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_CALENDAR,
  dateTime: {
    year: 2025,
    month: 12,    // 1-12
    day: 25,
    hour: 10,
    minute: 0,
    second: 0
  },
  title: '🎄 圣诞节提醒',
  content: '记得给鱼缸换水',
  ringDuration: 30,
  snoozeTimes: 2,
  notificationId: 1002,
  slotType: 1
}

const reminderId = await reminderAgentManager.publishReminder(calendarReminder)
```

### 19.8 取消提醒

```typescript
// 取消单个提醒
await reminderAgentManager.cancelReminder(reminderId)

// 取消所有提醒
await reminderAgentManager.cancelAllReminders()
```

### 19.9 获取已发布的提醒

```typescript
const reminders = await reminderAgentManager.getValidReminders()
console.info('当前有效提醒数量:', reminders.length)
```

### 19.10 权限检查与请求

```typescript
import { abilityAccessCtrl, Permissions, common } from '@kit.AbilityKit'

const REMINDER_PERMISSION: Permissions = 'ohos.permission.PUBLISH_AGENT_REMINDER'

// 检查权限
async function checkPermission(context: common.UIAbilityContext): Promise<boolean> {
  const atManager = abilityAccessCtrl.createAtManager()
  const tokenId = context.applicationInfo.accessTokenId
  const status = atManager.checkAccessTokenSync(tokenId, REMINDER_PERMISSION)
  return status === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED
}

// 请求权限
async function requestPermission(context: common.UIAbilityContext): Promise<boolean> {
  const atManager = abilityAccessCtrl.createAtManager()
  const result = await atManager.requestPermissionsFromUser(context, [REMINDER_PERMISSION])
  return result.authResults[0] === 0
}
```

### 19.11 完整服务封装示例

```typescript
import { reminderAgentManager } from '@kit.BackgroundTasksKit'
import { BusinessError } from '@kit.BasicServicesKit'

class ReminderService {
  private nextNotificationId: number = 1000

  // 发布每日提醒
  async publishDailyReminder(
    hour: number,
    minute: number,
    title: string,
    content: string
  ): Promise<number> {
    const reminder: reminderAgentManager.ReminderRequestAlarm = {
      reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_ALARM,
      hour: hour,
      minute: minute,
      daysOfWeek: [1, 2, 3, 4, 5, 6, 7],
      title: title,
      content: content,
      ringDuration: 30,
      snoozeTimes: 2,
      notificationId: this.nextNotificationId++,
      slotType: 1
    }
    return await reminderAgentManager.publishReminder(reminder)
  }

  // 发布一次性提醒
  async publishOnceReminder(
    date: Date,
    title: string,
    content: string
  ): Promise<number> {
    const reminder: reminderAgentManager.ReminderRequestCalendar = {
      reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_CALENDAR,
      dateTime: {
        year: date.getFullYear(),
        month: date.getMonth() + 1,
        day: date.getDate(),
        hour: date.getHours(),
        minute: date.getMinutes(),
        second: 0
      },
      title: title,
      content: content,
      ringDuration: 30,
      snoozeTimes: 2,
      notificationId: this.nextNotificationId++,
      slotType: 1
    }
    return await reminderAgentManager.publishReminder(reminder)
  }
}

export const reminderService = new ReminderService()
```

### 19.12 使用示例

```typescript
// 在页面中使用
import { reminderService } from '../service/ReminderService'

// 添加每日喂食提醒（每天 8:00）
const id1 = await reminderService.publishDailyReminder(8, 0, '🐟 喂食提醒', '该给鱼儿喂食了')

// 添加一次性换水提醒（1分钟后）
const futureTime = new Date(Date.now() + 60 * 1000)
const id2 = await reminderService.publishOnceReminder(futureTime, '💧 换水提醒', '记得给鱼缸换水')
```

### 19.13 注意事项

1. **权限必须授予** - 发布提醒前必须获得 `PUBLISH_AGENT_REMINDER` 权限
2. **服务需初始化** - 在 EntryAbility 中初始化服务
3. **时间必须在未来** - 日历提醒的时间必须大于当前时间
4. **notificationId 唯一** - 每个提醒的 notificationId 必须唯一
5. **slotType 选择** - 使用 `slotType: 1` 才能在状态栏显示图标
6. **系统限制** - 单个应用最多 30 个有效提醒

### 19.14 常见问题

| 问题 | 原因 | 解决方案 |
|------|------|----------|
| 通知不显示 | 权限未授予 | 检查并请求 `PUBLISH_AGENT_REMINDER` 权限 |
| 状态栏无图标 | slotType 错误 | 改用 `slotType: 1` |
| 提醒不触发 | 时间已过 | 确保设置的时间在未来 |
| 发布失败 | 超出限制 | 删除旧提醒，单应用最多 30 个 |
| 服务未初始化 | 未调用 init | 在 EntryAbility 中初始化服务 |

---

## 20. 蓝牙 BLE 开发

> 本节整理了 HarmonyOS BLE（低功耗蓝牙）开发的核心功能，包括设备扫描、连接、数据读写等完整流程。

### 20.1 核心模块与导入

```typescript
import { access, ble, connection } from '@kit.ConnectivityKit'
import { BusinessError } from '@kit.BasicServicesKit'
import { abilityAccessCtrl, Permissions, common } from '@kit.AbilityKit'
```

### 20.2 权限配置

在 `module.json5` 中添加权限：

```json5
{
  "requestPermissions": [
    {
      "name": "ohos.permission.ACCESS_BLUETOOTH",
      "reason": "$string:bluetooth_permission_reason",
      "usedScene": {
        "abilities": ["EntryAbility"],
        "when": "inuse"
      }
    },
    {
      "name": "ohos.permission.APPROXIMATELY_LOCATION",
      "reason": "$string:location_permission_reason",
      "usedScene": {
        "abilities": ["EntryAbility"],
        "when": "inuse"
      }
    }
  ]
}
```

> **重要**：BLE 扫描需要同时申请蓝牙权限和位置权限！

### 20.3 检查蓝牙状态

```typescript
// 检查蓝牙是否开启
function checkBluetoothState(): string {
  try {
    const state = access.getState()
    switch (state) {
      case access.BluetoothState.STATE_OFF:
        return '已关闭'
      case access.BluetoothState.STATE_ON:
        return '已开启'
      default:
        return '未知'
    }
  } catch (err) {
    return '获取失败'
  }
}

// 开启蓝牙
function enableBluetooth(): void {
  try {
    const state = access.getState()
    if (state === access.BluetoothState.STATE_OFF) {
      access.enableBluetooth()
    }
  } catch (err) {
    console.error('开启蓝牙失败:', err)
  }
}
```

### 20.4 请求权限

```typescript
async function requestBlePermissions(context: common.UIAbilityContext): Promise<boolean> {
  const permissions: Permissions[] = [
    'ohos.permission.ACCESS_BLUETOOTH',
    'ohos.permission.APPROXIMATELY_LOCATION'
  ]
  
  const atManager = abilityAccessCtrl.createAtManager()
  const result = await atManager.requestPermissionsFromUser(context, permissions)
  
  // 检查所有权限是否都已授予
  return result.authResults.every(r => r === 0)
}
```

### 20.5 BLE 设备扫描

```typescript
// 扫描结果接口
interface ScanResult {
  macAddress: string
  deviceName: string
  rssi: number
}

// 开始扫描
function startBleScan(onDeviceFound: (device: ScanResult) => void): void {
  // 注册扫描回调
  ble.on('BLEDeviceFind', (results: ble.ScanResult[]) => {
    for (const result of results) {
      const device: ScanResult = {
        macAddress: result.deviceId,
        deviceName: result.deviceName || '未知设备',
        rssi: result.rssi
      }
      onDeviceFound(device)
    }
  })

  // 使用 Service UUID 过滤器扫描
  // 注意：HarmonyOS BLE API 要求必须提供有效的过滤器
  const filters: ble.ScanFilter[] = [
    { serviceUuid: '00001800-0000-1000-8000-00805f9b34fb' },  // Generic Access
    { serviceUuid: '00001801-0000-1000-8000-00805f9b34fb' },  // Generic Attribute
    { serviceUuid: '0000180a-0000-1000-8000-00805f9b34fb' },  // Device Information
    { serviceUuid: '0000180f-0000-1000-8000-00805f9b34fb' },  // Battery Service
    { serviceUuid: '0000fff0-0000-1000-8000-00805f9b34fb' },  // 自定义服务
  ]

  ble.startBLEScan(filters)
}

// 停止扫描
function stopBleScan(): void {
  try {
    ble.off('BLEDeviceFind')
    ble.stopBLEScan()
  } catch (err) {
    console.error('停止扫描失败:', err)
  }
}
```

### 20.6 BLE 扫描限制说明

| 问题 | 原因 | 解决方案 |
|------|------|----------|
| 401 Invalid parameter | 空数组或无效过滤器 | 必须提供有效的 `ScanFilter[]` |
| 扫描不到设备 | 设备未广播指定 Service UUID | 添加设备广播的 Service UUID 到过滤器 |
| 权限被拒绝 | 未申请位置权限 | BLE 扫描需要 `APPROXIMATELY_LOCATION` 权限 |

**常见 Service UUID**：
| UUID | 服务名称 | 说明 |
|------|----------|------|
| `0x1800` | Generic Access | 通用访问服务 |
| `0x1801` | Generic Attribute | 通用属性服务 |
| `0x180A` | Device Information | 设备信息服务 |
| `0x180F` | Battery Service | 电池服务 |
| `0xFFE0` | 透传服务 | 常见的串口透传 |
| `0xFFF0` | 自定义服务 | 自定义协议 |

### 20.7 连接 BLE 设备

```typescript
class BleManager {
  private gattClient: ble.GattClientDevice | null = null

  // 连接设备
  async connect(macAddress: string): Promise<boolean> {
    try {
      // 创建 GATT 客户端
      this.gattClient = ble.createGattClientDevice(macAddress)

      // 注册连接状态回调
      this.gattClient.on('BLEConnectionStateChange', (state: ble.BLEConnectionChangeState) => {
        if (state.state === 0) {
          console.info('设备已断开')
        } else if (state.state === 2) {
          console.info('设备已连接')
        }
      })

      // 发起连接
      await this.gattClient.connect()
      
      // 发现服务
      const services = await this.gattClient.getServices()
      console.info('发现服务数量:', services.length)
      
      return true
    } catch (err) {
      console.error('连接失败:', err)
      return false
    }
  }

  // 断开连接
  disconnect(): void {
    if (this.gattClient) {
      try {
        this.gattClient.off('BLEConnectionStateChange')
        this.gattClient.disconnect()
        this.gattClient.close()
      } catch (err) {
        console.error('断开失败:', err)
      }
      this.gattClient = null
    }
  }
}
```

### 20.8 读写特征值

```typescript
// 读取特征值
async readCharacteristic(serviceUuid: string, charUuid: string): Promise<ArrayBuffer | null> {
  if (!this.gattClient) return null

  try {
    const characteristic: ble.BLECharacteristic = {
      serviceUuid: serviceUuid,
      characteristicUuid: charUuid,
      characteristicValue: new ArrayBuffer(0),
      descriptors: []
    }

    const result = await this.gattClient.readCharacteristicValue(characteristic)
    return result.characteristicValue
  } catch (err) {
    console.error('读取失败:', err)
    return null
  }
}

// 写入特征值
async writeCharacteristic(serviceUuid: string, charUuid: string, data: Uint8Array): Promise<boolean> {
  if (!this.gattClient) return false

  try {
    const characteristic: ble.BLECharacteristic = {
      serviceUuid: serviceUuid,
      characteristicUuid: charUuid,
      characteristicValue: data.buffer as ArrayBuffer,
      descriptors: []
    }

    await this.gattClient.writeCharacteristicValue(characteristic, ble.GattWriteType.WRITE)
    return true
  } catch (err) {
    console.error('写入失败:', err)
    return false
  }
}
```

### 20.9 订阅通知

```typescript
// 订阅特征值变化通知
async subscribeNotify(serviceUuid: string, charUuid: string, callback: (data: ArrayBuffer) => void): Promise<void> {
  if (!this.gattClient) return

  try {
    // 注册特征值变化回调
    this.gattClient.on('BLECharacteristicChange', (char: ble.BLECharacteristic) => {
      if (char.characteristicUuid === charUuid) {
        callback(char.characteristicValue)
      }
    })

    // 启用通知
    const notifyChar: ble.BLECharacteristic = {
      serviceUuid: serviceUuid,
      characteristicUuid: charUuid,
      characteristicValue: new ArrayBuffer(0),
      descriptors: []
    }
    await this.gattClient.setCharacteristicChangeNotification(notifyChar, true)
  } catch (err) {
    console.error('订阅通知失败:', err)
  }
}
```

### 20.10 获取已配对设备（经典蓝牙）

```typescript
// 获取系统已配对的蓝牙设备（仅经典蓝牙，不包括 BLE）
function getPairedDevices(): string[] {
  try {
    const devices = connection.getPairedDevices()
    return devices.map(deviceId => {
      const name = connection.getRemoteDeviceName(deviceId)
      return `${name} (${deviceId})`
    })
  } catch (err) {
    console.error('获取已配对设备失败:', err)
    return []
  }
}
```

### 20.11 完整 BLE 管理器示例

```typescript
import { ble } from '@kit.ConnectivityKit'

export type ConnectionState = 'disconnected' | 'connecting' | 'connected'

export class BleManager {
  private static instance: BleManager | null = null
  private gattClient: ble.GattClientDevice | null = null
  private _connectionState: ConnectionState = 'disconnected'
  private stateListeners: ((state: ConnectionState) => void)[] = []

  static getInstance(): BleManager {
    if (!BleManager.instance) {
      BleManager.instance = new BleManager()
    }
    return BleManager.instance
  }

  get connectionState(): ConnectionState {
    return this._connectionState
  }

  get isConnected(): boolean {
    return this._connectionState === 'connected'
  }

  // 添加状态监听器
  addStateListener(listener: (state: ConnectionState) => void): void {
    this.stateListeners.push(listener)
  }

  // 移除状态监听器
  removeStateListener(listener: (state: ConnectionState) => void): void {
    this.stateListeners = this.stateListeners.filter(l => l !== listener)
  }

  private updateState(state: ConnectionState): void {
    if (this._connectionState !== state) {
      this._connectionState = state
      this.stateListeners.forEach(l => l(state))
    }
  }

  // 连接设备
  async connect(macAddress: string): Promise<boolean> {
    if (this._connectionState !== 'disconnected') {
      this.disconnect()
      await new Promise<void>(resolve => setTimeout(resolve, 500))
    }

    this.updateState('connecting')

    try {
      this.gattClient = ble.createGattClientDevice(macAddress)
      
      this.gattClient.on('BLEConnectionStateChange', (state) => {
        if (state.state === 0) {
          this.updateState('disconnected')
        }
      })

      await this.gattClient.connect()
      await this.gattClient.getServices()
      
      this.updateState('connected')
      return true
    } catch (err) {
      this.updateState('disconnected')
      return false
    }
  }

  // 断开连接
  disconnect(): void {
    if (this.gattClient) {
      try {
        this.gattClient.off('BLEConnectionStateChange')
        this.gattClient.off('BLECharacteristicChange')
        this.gattClient.disconnect()
        this.gattClient.close()
      } catch (err) {
        console.error('断开失败:', err)
      }
      this.gattClient = null
    }
    this.updateState('disconnected')
  }
}

export const bleManager = BleManager.getInstance()
```

### 20.12 BLE API 速查表

| 功能 | 模块 | 关键方法 |
|------|------|----------|
| 蓝牙状态 | `access` | `getState()`, `enableBluetooth()` |
| BLE 扫描 | `ble` | `startBLEScan()`, `stopBLEScan()` |
| 扫描回调 | `ble` | `on('BLEDeviceFind')` |
| 创建客户端 | `ble` | `createGattClientDevice()` |
| 连接设备 | `GattClientDevice` | `connect()`, `disconnect()` |
| 发现服务 | `GattClientDevice` | `getServices()` |
| 读取特征 | `GattClientDevice` | `readCharacteristicValue()` |
| 写入特征 | `GattClientDevice` | `writeCharacteristicValue()` |
| 订阅通知 | `GattClientDevice` | `setCharacteristicChangeNotification()` |
| 连接状态 | `GattClientDevice` | `on('BLEConnectionStateChange')` |
| 特征变化 | `GattClientDevice` | `on('BLECharacteristicChange')` |
| 已配对设备 | `connection` | `getPairedDevices()` |

### 20.13 常见问题

| 问题 | 原因 | 解决方案 |
|------|------|----------|
| 401 Invalid parameter | 扫描过滤器无效 | 使用有效的 Service UUID 过滤器 |
| 扫描不到设备 | 设备未广播指定服务 | 添加设备的 Service UUID 到过滤器 |
| 连接失败 | 设备不在范围内 | 确保设备已开机且在附近 |
| 读写失败 | 特征 UUID 错误 | 检查 Service UUID 和 Characteristic UUID |
| 通知不触发 | 未启用通知 | 调用 `setCharacteristicChangeNotification(true)` |
| 权限被拒绝 | 缺少位置权限 | 申请 `APPROXIMATELY_LOCATION` 权限 |

---

> 文档版本: 1.9  
> 更新日期: 2025-12-24  
> 整理自 HydroQuiz、养鱼宝、工程狮考证助手、MusicCard、list-item-edit、animation-collection 项目开发实践 + 高德/华为地图 HarmonyOS SDK 教程

---

## 21. 列表编辑效果 (List Item Edit)

> 本节整理了基于 List 组件实现待办事项列表编辑效果，适用于待办事项管理、文件管理、备忘录等场景。

### 21.1 效果概述

**核心功能**：
- 左滑列表项显示操作按钮（设置、详情、删除）
- 点击 Checkbox 切换待办/已完成状态（带动画）
- 行内编辑待办事项名称
- 添加/删除列表项，数据驱动 UI 更新

**适用场景**：
- 待办事项管理
- 文件管理列表
- 备忘录应用
- 任务清单

### 21.2 数据模型

```typescript
import { util } from '@kit.ArkTS'

/**
 * 待办事项数据类
 * 使用 @Observed 装饰器实现单项状态追踪
 */
@Observed
export class ToDo {
  key: string = util.generateRandomUUID(true);  // 唯一标识
  name: string;                                  // 待办名称
  isCompleted: boolean = false;                  // 是否已完成

  constructor(name: string) {
    this.name = name;
  }
}
```

### 21.3 样式常量配置

```typescript
export const STYLE_CONFIG: Record<string, number> = {
  'IMAGE_SIZE': 32,              // 操作图标大小
  'IMAGE_MARGIN': 4,             // 图标边距
  'ICON_GUTTER': 4,              // 图标间距
  'OPERATION_BUTTON_PADDING': 4, // 操作按钮内边距
  'MENU_IMAGE_SIZE': 24,         // 菜单图标大小
  'MENU_HEIGHT': 56,             // 菜单高度
  'LIST_ITEM_GUTTER': 12,        // 列表项间距
  'TODO_ITEM_HEIGHT': 80,        // 待办项高度
  'TODO_ITEM_PADDING_VERTICAL': 4,
  'CUSTOM_CHECKBOX_SIZE': 20,    // 自定义复选框大小
  'IMAGE_ICON_OK_SIZE': 15,      // 完成图标大小
  'ANIMATION_DURATION': 600      // 动画时长(ms)
}

export class Constant {
  static readonly PERCENT_12: string = '12%';
  static readonly PERCENT_FULL: string = '100%';
}
```

### 21.4 主页面实现

```typescript
import { ToDo } from '../model/ToDo';
import { ToDoListItem } from '../view/TodoListItem';
import { STYLE_CONFIG, Constant } from '../common/Constants';
import { BusinessError } from '@kit.BasicServicesKit';

// 图标样式扩展
@Extend(Image)
function ImageStyle() {
  .width(STYLE_CONFIG.IMAGE_SIZE)
  .aspectRatio(1)
  .margin(STYLE_CONFIG.IMAGE_MARGIN)
}

@Entry
@Component
struct ToDoList {
  @State toDoData: ToDo[] = [];      // 待办列表
  @State achieveData: ToDo[] = [];   // 已完成列表

  /**
   * 删除待办/已完成项
   */
  deleteTodoItem(item: ToDo) {
    if (item.isCompleted) {
      this.achieveData = this.achieveData.filter(todoItem => item.key !== todoItem.key);
    } else {
      this.toDoData = this.toDoData.filter(todoItem => item.key !== todoItem.key);
    }
    this.getUIContext().getPromptAction().showToast({ message: $r('app.string.deleted') });
  }

  /**
   * 左滑显示的操作按钮
   */
  @Builder
  itemEnd(item: ToDo) {
    Row({ space: STYLE_CONFIG.ICON_GUTTER }) {
      Image($r('app.media.ic_public_settings_filled')).ImageStyle()
        .onClick(() => {
          this.getUIContext().getPromptAction().showToast({ message: '设置功能' });
        })
      Image($r('app.media.ic_public_detail_filled')).ImageStyle()
        .onClick(() => {
          this.getUIContext().getPromptAction().showToast({ message: '详情功能' });
        })
      Image($r('app.media.ic_public_delete_filled')).ImageStyle()
        .onClick(() => {
          this.deleteTodoItem(item);
        })
    }
    .padding(STYLE_CONFIG.OPERATION_BUTTON_PADDING)
    .justifyContent(FlexAlign.SpaceEvenly)
  }

  build() {
    Column() {
      // 顶部标题栏
      Row({ space: STYLE_CONFIG.LIST_ITEM_GUTTER }) {
        Text($r('app.string.todo'))
          .fontSize($r('sys.float.ohos_id_text_size_headline7'))
        Blank()
        // 添加按钮
        Image($r('app.media.ic_public_add_filled'))
          .width(STYLE_CONFIG.MENU_IMAGE_SIZE)
          .aspectRatio(1)
          .onClick(() => {
            // 显示文本选择器添加待办
            this.getUIContext().showTextPickerDialog({
              range: this.getUIContext().getHostContext()?.resourceManager
                .getStringArrayValueSync($r('app.strarray.available_things').id),
              onAccept: (value: TextPickerResult) => {
                const items = this.getUIContext().getHostContext()?.resourceManager
                  .getStringArrayValueSync($r('app.strarray.available_things').id);
                this.toDoData.unshift(new ToDo(items[Number(value.index)]));
              },
            });
          })
      }
      .height(Constant.PERCENT_12)
      .width(Constant.PERCENT_FULL)
      .padding({
        left: $r('sys.float.ohos_id_max_padding_start'),
        right: $r('sys.float.ohos_id_max_padding_end'),
      })
      .backgroundColor(Color.White)

      // 待办列表
      List({ initialIndex: 0, space: STYLE_CONFIG.LIST_ITEM_GUTTER }) {
        // 待办分组标题
        if (this.toDoData.length !== 0) {
          ListItem() {
            Text($r('app.string.undo'))
              .fontSize($r('sys.float.ohos_id_text_size_headline8'))
          }
        }
        // 待办列表项
        ForEach(this.toDoData, (toDoItem: ToDo) => {
          ListItem() {
            ToDoListItem({
              toDoItem: toDoItem,
              achieveData: this.achieveData,
              toDoData: this.toDoData
            })
          }
          // 关键：设置左滑操作
          .swipeAction({ 
            end: this.itemEnd(toDoItem), 
            edgeEffect: SwipeEdgeEffect.Spring  // 弹性边缘效果
          })
        }, (toDoItem: ToDo) => toDoItem.key)

        // 已完成分组标题
        if (this.achieveData.length !== 0) {
          ListItem() {
            Text($r('app.string.done'))
              .fontSize($r('sys.float.ohos_id_text_size_headline8'))
          }
        }
        // 已完成列表项
        ForEach(this.achieveData, (toDoItem: ToDo) => {
          ListItem() {
            ToDoListItem({
              toDoItem: toDoItem,
              achieveData: this.achieveData,
              toDoData: this.toDoData
            })
          }
          .swipeAction({ end: this.itemEnd(toDoItem), edgeEffect: SwipeEdgeEffect.Spring })
        }, (toDoItem: ToDo) => toDoItem.key)
      }
      .layoutWeight(1)
      .listDirection(Axis.Vertical)
      .edgeEffect(EdgeEffect.Spring)
      .padding({
        top: $r('sys.float.ohos_id_default_padding_top'),
        left: $r('sys.float.ohos_id_default_padding_start'),
        right: $r('sys.float.ohos_id_default_padding_end'),
      })
    }
    .backgroundColor($r('app.color.background_color'))
    .height(Constant.PERCENT_FULL)
    .width(Constant.PERCENT_FULL)
  }
}
```

### 21.5 列表项组件实现

```typescript
import { STYLE_CONFIG, Constant } from '../common/Constants';
import { ToDo } from '../model/ToDo';

@Component
export struct ToDoListItem {
  UIContext = this.getUIContext()
  @Link achieveData: ToDo[];      // 已完成列表引用
  @Link toDoData: ToDo[];         // 待办列表引用
  @ObjectLink toDoItem: ToDo;     // 当前待办项（@Observed 类）
  @State isEdited: boolean = false;  // 是否处于编辑状态

  /**
   * 切换待办/已完成状态（带动画）
   */
  addAchieveData() {
    this.toDoItem.isCompleted = !this.toDoItem.isCompleted;
    
    // 使用 animateTo 实现平滑过渡动画
    this.UIContext.animateTo({ duration: STYLE_CONFIG.ANIMATION_DURATION }, () => {
      if (this.toDoItem.isCompleted) {
        // 从待办移到已完成
        let tempData = this.toDoData.filter(item => item.key !== this.toDoItem.key);
        this.toDoData = tempData;
        this.achieveData.push(this.toDoItem);
      } else {
        // 从已完成移回待办
        let tempData = this.achieveData.filter(item => item.key !== this.toDoItem.key);
        this.achieveData = tempData;
        this.toDoData.push(this.toDoItem);
      }
    });
  }

  build() {
    Flex({ justifyContent: FlexAlign.SpaceBetween, alignItems: ItemAlign.Center }) {
      Row({ space: STYLE_CONFIG.ICON_GUTTER }) {
        if (!this.isEdited) {
          // 自定义复选框
          Row() {
            if (this.toDoItem.isCompleted) {
              Image($r('app.media.ic_public_ok_filled'))
                .width(STYLE_CONFIG.IMAGE_ICON_OK_SIZE)
                .aspectRatio(1)
                .borderRadius(STYLE_CONFIG.IMAGE_ICON_OK_SIZE)
                .fillColor(Color.White)
                .transition(TransitionEffect.IDENTITY)
            }
          }
          .width(STYLE_CONFIG.CUSTOM_CHECKBOX_SIZE)
          .justifyContent(FlexAlign.Center)
          .aspectRatio(1)
          .borderRadius(STYLE_CONFIG.CUSTOM_CHECKBOX_SIZE)
          .backgroundColor(this.toDoItem.isCompleted 
            ? $r('sys.color.ohos_id_color_floating_button_bg_normal') 
            : Color.Transparent)
          .borderWidth(1)
          .borderColor($r('sys.color.ohos_id_color_focused_content_tertiary'))
          .onClick(() => {
            this.addAchieveData();
          })

          // 待办名称（已完成显示删除线）
          Text(`${this.toDoItem.name}`)
            .maxLines(1)
            .fontSize($r('sys.float.ohos_id_text_size_headline9'))
            .layoutWeight(1)
            .decoration({ 
              type: this.toDoItem.isCompleted 
                ? TextDecorationType.LineThrough 
                : TextDecorationType.None 
            })
        } else {
          // 编辑模式：显示输入框
          TextInput({ text: `${this.toDoItem.name}` })
            .maxLines(1)
            .fontSize($r('sys.float.ohos_id_text_size_headline9'))
            .layoutWeight(1)
            .backgroundColor(Color.Transparent)
            .id('textEdit')
            .onChange((value: string) => {
              this.toDoItem.name = value;
            })
            .onAppear(() => {
              // 自动获取焦点
              focusControl.requestFocus('textEdit');
            })
        }
        
        Blank()
        
        // 编辑/确认按钮
        if (this.isEdited) {
          Image($r('app.media.ic_public_ok_filled'))
            .width(STYLE_CONFIG.MENU_IMAGE_SIZE)
            .aspectRatio(1)
            .onClick(() => {
              this.isEdited = false;
            })
        } else {
          Text($r('app.string.edit'))
            .fontColor($r('sys.color.ohos_id_color_text_secondary'))
            .onClick(() => {
              this.isEdited = true;
            })
        }
      }
      .width(Constant.PERCENT_FULL)
    }
    .width(Constant.PERCENT_FULL)
    .height(STYLE_CONFIG.TODO_ITEM_HEIGHT)
    .padding({
      left: $r('sys.float.ohos_id_default_padding_start'),
      right: $r('sys.float.ohos_id_default_padding_end'),
      top: STYLE_CONFIG.TODO_ITEM_PADDING_VERTICAL,
      bottom: STYLE_CONFIG.TODO_ITEM_PADDING_VERTICAL
    })
    .borderRadius($r('sys.float.ohos_id_corner_radius_default_m'))
    .backgroundColor(Color.White)
  }
}
```

### 21.6 核心技术点

#### swipeAction 左滑操作

```typescript
ListItem() {
  // 列表项内容
}
.swipeAction({ 
  end: this.itemEnd(item),           // 左滑显示的 Builder
  edgeEffect: SwipeEdgeEffect.Spring // 弹性边缘效果
})
```

**swipeAction 参数**：
| 参数 | 类型 | 说明 |
|------|------|------|
| `start` | CustomBuilder | 右滑显示的内容 |
| `end` | CustomBuilder | 左滑显示的内容 |
| `edgeEffect` | SwipeEdgeEffect | 边缘效果：`Spring`(弹性) / `None` |

#### @Observed + @ObjectLink 状态追踪

```typescript
// 数据类使用 @Observed
@Observed
export class ToDo {
  key: string;
  name: string;
  isCompleted: boolean = false;
}

// 子组件使用 @ObjectLink 接收
@Component
struct ToDoListItem {
  @ObjectLink toDoItem: ToDo;  // 自动追踪属性变化
}
```

#### animateTo 状态切换动画

```typescript
this.UIContext.animateTo({ 
  duration: 600  // 动画时长
}, () => {
  // 在动画闭包中修改状态
  this.toDoData = this.toDoData.filter(item => item.key !== this.toDoItem.key);
  this.achieveData.push(this.toDoItem);
});
```

#### focusControl 自动聚焦

```typescript
TextInput({ text: this.toDoItem.name })
  .id('textEdit')
  .onAppear(() => {
    focusControl.requestFocus('textEdit');  // 自动获取焦点
  })
```

### 21.7 使用要点

1. **数据模型必须使用 @Observed** - 确保单项属性变化能触发 UI 更新
2. **ForEach 必须提供唯一 key** - 使用 `item.key` 而非 index，避免列表错乱
3. **swipeAction 的 Builder 需要传入 item** - 确保操作的是正确的数据项
4. **状态切换使用 animateTo** - 提供平滑的过渡动画效果
5. **编辑模式使用 focusControl** - 自动聚焦输入框，提升用户体验

### 21.8 列表编辑 API 速查表

| 功能 | API | 说明 |
|------|-----|------|
| 左滑操作 | `ListItem.swipeAction()` | 设置滑动显示的操作按钮 |
| 弹性边缘 | `SwipeEdgeEffect.Spring` | 滑动到边缘时的弹性效果 |
| 状态追踪 | `@Observed` + `@ObjectLink` | 单项数据变化追踪 |
| 过渡动画 | `animateTo()` | 状态切换时的平滑动画 |
| 自动聚焦 | `focusControl.requestFocus()` | 输入框自动获取焦点 |
| 删除线 | `TextDecorationType.LineThrough` | 已完成项的文字样式 |
| 唯一标识 | `util.generateRandomUUID()` | 生成列表项唯一 key |

---

## 快速参考表

| 功能 | Kit | 核心 API |
|------|-----|----------|
| 语音转文字 | CoreSpeechKit | `speechRecognizer.createEngine()` |
| 文字转语音 | CoreSpeechKit | `textToSpeech.createEngine()` |
| 图片转文字 | CoreVisionKit | `textRecognition.recognizeText()` |
| 文档扫描 | VisionKit | `DocumentScanner` |
| 卡片开发 | FormKit | `FormExtensionAbility` |
| 卡片通信 | FormKit | `postCardAction()` + `callee.on()` |
| 音频播放 | MediaKit | `media.createAVPlayer()` |
| 媒体会话 | AVSessionKit | `avSession.createAVSession()` |
| 图片主色提取 | ArkGraphics2D | `effectKit.createColorPicker()` |
| 图片选择 | MediaLibraryKit | `PhotoViewPicker` |
| 数据存储 | ArkData | `preferences` |
| 关系型数据库 | ArkData | `relationalStore.getRdbStore()` |
| 动画 | ArkUI | `animateTo()`, `transition()` |
| 手势 | ArkUI | `GestureGroup`, `PanGesture` |
| 列表左滑操作 | ArkUI | `ListItem.swipeAction()` |
| 网页组件 | ArkWeb | `Web`, `webview.WebviewController` |
| 图表(Web) | ECharts (JS) | `echarts.init()`, `setOption()` |
| 图表(原生) | @ohos/mpchart | `LineChart`, `LineChartModel` |
| 路由导航 | @ohos.router | `pushUrl()`, `back()` |
| 弹窗提示 | @ohos.promptAction | `showToast()`, `showDialog()` |
| 剪贴板 | @ohos.pasteboard | `setData()` |
| 系统分享 | ShareKit | `ShareController` |
| 组件截图 | ArkUI | `componentSnapshot.get()` |
| 高德地图 | @amap/amap_lbs_map3d | `MapViewComponent` |
| 华为地图 | MapKit | `MapComponent` |
| 系统提醒 | BackgroundTasksKit | `reminderAgentManager.publishReminder()` |
| BLE 扫描 | ConnectivityKit | `ble.startBLEScan()` |
| BLE 连接 | ConnectivityKit | `ble.createGattClientDevice()` |
| 蓝牙状态 | ConnectivityKit | `access.getState()` |

---

## 常见问题速查

| 问题 | 原因 | 解决方案 |
|------|------|----------|
| 深色主题下出现黄色 | 使用了 `#ffffffXX` 半透明白色 | 改用功能色透明度如 `#36e27b20` |
| ForEach 不刷新 | key 没变化 | 确保 key 生成函数返回唯一值 |
| 动画不生效 | 状态变化在同一帧 | 用 setTimeout 分帧或 animateTo |
| Preferences 数据丢失 | 没调用 flush() | 写入后必须 `await flush()` |
| 图表不显示 | 没调用 invalidate() | 数据更新后调用 `model.invalidate()` |
| 语音识别没声音 | 麦克风权限未授权 | 检查 `ohos.permission.MICROPHONE` |
| TTS 朗读失败 | 文本过长或含特殊符号 | 限制10000字，过滤特殊符号 |
| 卡片数据不更新 | formId 未保存 | 使用 `formProvider.updateForm()` |
| 卡片 call 事件无响应 | callee 未注册 | 在 onCreate 中调用 `callee.on()` |
| 音频播放无声音 | AVPlayer 状态错误 | 确保 prepared 后再调用 play() |
| 拖拽动画不流畅 | 整个列表重渲染 | 使用 `@Observed` + `@ObjectLink` |
| Map/Set 状态不刷新 | 直接修改不触发更新 | 创建新实例 `new Set(this.set)` |
