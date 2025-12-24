# Design Document: Reminder Today List Refactor

## Overview

本设计文档描述提醒中心"今日"标签页任务列表的重构方案。重构目标是将现有的任务列表项样式升级为与鱼种百科页面（FishListPage）一致的现代化胶囊样式，并添加点击回弹动画、状态切换动画等交互效果，提升用户体验的一致性和流畅度。

## Architecture

### 组件层次结构

```
ReminderPage
├── TodayContent (今日标签页内容)
│   ├── PermissionWarningBanner (权限警告)
│   ├── OverdueSection (逾期任务区)
│   │   ├── SectionHeader (区域标题)
│   │   ├── OverdueTempTaskItem[] (逾期临时任务)
│   │   └── TaskItem[] (逾期常规任务)
│   ├── UpcomingSection (即将待办区)
│   │   ├── SectionHeader
│   │   ├── UpcomingTempTaskItem[]
│   │   └── TaskItem[]
│   ├── TodaySection (今日待办区)
│   │   ├── SectionHeader + ExpandButton
│   │   ├── TempTaskItem[]
│   │   └── TaskItem[]
│   └── QuickAddSection (快速添加)
```

### 状态管理

```typescript
// 新增状态变量
@State pressedTaskId: string = ''  // 当前按下的任务ID（用于回弹动画）
@State taskOpacities: Map<string, number> = new Map()  // 任务透明度映射
@State checkboxScales: Map<string, number> = new Map()  // Checkbox缩放映射
```

## Components and Interfaces

### TaskItemStyle (任务项样式常量)

```typescript
// 胶囊样式常量 - 匹配 FishCardItem
const TASK_ITEM_BORDER_RADIUS: number = 28      // 胶囊圆角
const TASK_ITEM_PADDING_H: number = 12          // 水平内边距
const TASK_ITEM_PADDING_V: number = 10          // 垂直内边距
const TASK_ITEM_MARGIN_BOTTOM: number = 8       // 底部间距
const ICON_CONTAINER_SIZE: number = 48          // 图标容器尺寸
const ICON_CONTAINER_RADIUS: number = 24        // 图标容器圆角（圆形）
const ICON_BG_OPACITY: string = '20'            // 图标背景透明度后缀
```

### AnimationConfig (动画配置常量)

```typescript
// 回弹动画
const PRESS_SCALE: number = 0.97                // 按下时缩放值
const SPRING_RESPONSE: number = 0.4             // 弹簧响应
const SPRING_DAMPING: number = 0.8              // 弹簧阻尼

// 状态切换动画
const CHECKBOX_BOUNCE_SCALE: number = 1.2       // Checkbox弹跳缩放
const COMPLETED_OPACITY: number = 0.6           // 完成状态透明度
const FADE_DURATION: number = 200               // 淡入淡出时长(ms)
```

### TaskItem Builder (重构后的任务项组件)

```typescript
@Builder
TaskItem(task: ReminderTask, isOverdue: boolean) {
  Row() {
    // 左侧圆形图标
    Column() {
      Text(task.icon).fontSize(20)
    }
    .width(ICON_CONTAINER_SIZE)
    .height(ICON_CONTAINER_SIZE)
    .backgroundColor(task.iconColor + ICON_BG_OPACITY)
    .borderRadius(ICON_CONTAINER_RADIUS)
    .justifyContent(FlexAlign.Center)

    // 中间信息
    Column() {
      Text(task.title)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
        .decoration({ 
          type: task.isCompleted ? TextDecorationType.LineThrough : TextDecorationType.None 
        })
      Text(task.description)
        .fontSize(14)
        .fontColor(isOverdue ? $r('app.color.error') : $r('app.color.text_secondary'))
        .margin({ top: 4 })
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Start)
    .margin({ left: 12 })

    // 右侧 Checkbox
    Checkbox()
      .select(task.isCompleted)
      .width(24)
      .height(24)
      .selectedColor($r('app.color.primary'))
      .scale({ 
        x: this.getCheckboxScale(task.id), 
        y: this.getCheckboxScale(task.id) 
      })
      .animation({ duration: 150, curve: Curve.EaseOut })
      .onChange((isChecked: boolean) => {
        this.handleTaskCompletion(task, isChecked)
      })
  }
  .width('100%')
  .padding({ 
    left: TASK_ITEM_PADDING_H, 
    right: TASK_ITEM_PADDING_H, 
    top: TASK_ITEM_PADDING_V, 
    bottom: TASK_ITEM_PADDING_V 
  })
  .backgroundColor($r('app.color.surface'))
  .borderRadius(TASK_ITEM_BORDER_RADIUS)
  .borderWidth(isOverdue ? 1 : 0)
  .borderColor(isOverdue ? '#ef444430' : Color.Transparent)
  .margin({ bottom: TASK_ITEM_MARGIN_BOTTOM })
  .opacity(this.getTaskOpacity(task.id, task.isCompleted))
  .scale({
    x: this.pressedTaskId === task.id ? PRESS_SCALE : 1,
    y: this.pressedTaskId === task.id ? PRESS_SCALE : 1
  })
  .animation({ curve: curves.springMotion(SPRING_RESPONSE, SPRING_DAMPING) })
  .onTouch((event: TouchEvent) => {
    this.handleTaskTouch(task.id, event)
  })
}
```

### TempTaskItem Builder (临时任务项组件)

```typescript
@Builder
TempTaskItem(task: TempTask) {
  Row() {
    // 左侧圆形图标
    Column() {
      Text(task.icon).fontSize(20)
    }
    .width(ICON_CONTAINER_SIZE)
    .height(ICON_CONTAINER_SIZE)
    .backgroundColor(task.iconColor + ICON_BG_OPACITY)
    .borderRadius(ICON_CONTAINER_RADIUS)
    .justifyContent(FlexAlign.Center)

    // 中间信息
    Column() {
      Row() {
        Text(task.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(task.isCompleted ? $r('app.color.text_secondary') : $r('app.color.text_primary'))
          .decoration({ 
            type: task.isCompleted ? TextDecorationType.LineThrough : TextDecorationType.None 
          })
        // 临时标签
        Text('临时')
          .fontSize(10)
          .fontColor($r('app.color.primary'))
          .backgroundColor('#36e27b20')
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          .borderRadius(4)
          .margin({ left: 8 })
      }

      Text(`${task.time} · ${task.aquariumName}`)
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 4 })
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Start)
    .margin({ left: 12 })

    // 右侧 Checkbox
    Checkbox()
      .select(task.isCompleted)
      .width(24)
      .height(24)
      .selectedColor($r('app.color.primary'))
      .scale({ 
        x: this.getCheckboxScale(task.id), 
        y: this.getCheckboxScale(task.id) 
      })
      .animation({ duration: 150, curve: Curve.EaseOut })
      .onChange((isChecked: boolean) => {
        this.handleTempTaskCompletion(task, isChecked)
      })
  }
  .width('100%')
  .padding({ 
    left: TASK_ITEM_PADDING_H, 
    right: TASK_ITEM_PADDING_H, 
    top: TASK_ITEM_PADDING_V, 
    bottom: TASK_ITEM_PADDING_V 
  })
  .backgroundColor($r('app.color.surface'))
  .borderRadius(TASK_ITEM_BORDER_RADIUS)
  .margin({ bottom: TASK_ITEM_MARGIN_BOTTOM })
  .opacity(this.getTaskOpacity(task.id, task.isCompleted))
  .scale({
    x: this.pressedTaskId === task.id ? PRESS_SCALE : 1,
    y: this.pressedTaskId === task.id ? PRESS_SCALE : 1
  })
  .animation({ curve: curves.springMotion(SPRING_RESPONSE, SPRING_DAMPING) })
  .onTouch((event: TouchEvent) => {
    this.handleTaskTouch(task.id, event)
  })
}
```

## Data Models

### 现有数据模型（无需修改）

```typescript
// ReminderTask - 常规提醒任务
class ReminderTask {
  id: string
  icon: string
  iconColor: string
  title: string
  description: string
  isCompleted: boolean
  time: string
  aquariumId: number
}

// TempTask - 临时任务
class TempTask {
  id: string
  icon: string
  iconColor: string
  title: string
  time: string
  aquariumId: number
  aquariumName: string
  isCompleted: boolean
}
```

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property 1: Capsule style consistency
*For any* task item (ReminderTask or TempTask), when rendered, the item should have borderRadius equal to 28px and the icon container should have dimensions 48x48 with borderRadius 24px.
**Validates: Requirements 1.1, 1.2**

### Property 2: Press scale state
*For any* task item, when pressedTaskId equals the task's id, the item's scale should be 0.97; otherwise the scale should be 1.0.
**Validates: Requirements 2.1, 2.2**

### Property 3: Touch event state management
*For any* touch event on a task item, TouchType.Down should set pressedTaskId to the task's id, and TouchType.Up or TouchType.Cancel should clear pressedTaskId to empty string.
**Validates: Requirements 2.4**

### Property 4: Completed task opacity
*For any* completed task (isCompleted === true), the task item's opacity should be 0.6.
**Validates: Requirements 3.3, 8.2, 9.3**

### Property 5: Overdue task border
*For any* overdue task, the task item should have borderWidth 1 and borderColor '#ef444430'.
**Validates: Requirements 5.1**

### Property 6: Countdown format
*For any* upcoming task with time difference in seconds, the countdown text should follow the format: if >= 3600 seconds then "X小时Y分钟后", else if >= 60 seconds then "X分Y秒后", else "Y秒后".
**Validates: Requirements 6.1**

### Property 7: Overdue task categorization
*For any* task whose scheduled time is before the current time, the task should be categorized in the overdue section.
**Validates: Requirements 6.3**

### Property 8: Temporary task badge
*For any* TempTask, the rendered item should include a "临时" badge with fontSize 10, primary color, and backgroundColor '#36e27b20'.
**Validates: Requirements 7.1**

### Property 9: Completed task strikethrough
*For any* completed task (isCompleted === true), the title text should have TextDecorationType.LineThrough decoration.
**Validates: Requirements 8.3, 9.3**

### Property 10: Uncompleted task no strikethrough
*For any* uncompleted task (isCompleted === false), the title text should have TextDecorationType.None decoration.
**Validates: Requirements 8.5**

## Error Handling

### 触摸事件异常处理

```typescript
handleTaskTouch(taskId: string, event: TouchEvent): void {
  try {
    switch (event.type) {
      case TouchType.Down:
        this.pressedTaskId = taskId
        break
      case TouchType.Up:
      case TouchType.Cancel:
        this.pressedTaskId = ''
        break
    }
  } catch (error) {
    console.error('[ReminderPage] Touch event error:', error)
    this.pressedTaskId = ''  // 重置状态
  }
}
```

### 任务完成状态切换异常处理

```typescript
handleTaskCompletion(task: ReminderTask, isChecked: boolean): void {
  try {
    // 触发 Checkbox 弹跳动画
    this.animateCheckboxBounce(task.id)
    
    // 更新任务状态
    if (isChecked) {
      reminderStore.completeTask(task)
    } else {
      reminderStore.uncompleteTask(task)
    }
    
    // 刷新数据
    this.loadData()
  } catch (error) {
    console.error('[ReminderPage] Task completion error:', error)
    // 回滚 UI 状态
    this.loadData()
  }
}
```

## Testing Strategy

### 单元测试

使用 HarmonyOS 的 @ohos/hypium 测试框架进行单元测试：

1. **样式常量测试** - 验证样式常量值符合设计规范
2. **倒计时格式化测试** - 验证 getTaskTimeRemaining() 函数输出格式
3. **任务分类测试** - 验证任务根据时间正确分类到逾期/即将/今日区域

### 属性测试

使用 fast-check 进行属性测试（需要适配 ArkTS 环境）：

1. **Property 2: Press scale state** - 生成随机任务ID，验证按下状态与缩放值的对应关系
2. **Property 4: Completed task opacity** - 生成随机完成状态，验证透明度值
3. **Property 6: Countdown format** - 生成随机时间差，验证格式化输出
4. **Property 7: Overdue categorization** - 生成随机时间，验证分类逻辑

### 测试配置

```typescript
// 属性测试最小迭代次数
const PBT_MIN_ITERATIONS = 100
```

### 测试文件结构

```
entry/src/test/
├── ReminderTaskItem.test.ets      // 任务项组件测试
├── CountdownFormat.test.ets       // 倒计时格式化测试
└── TaskCategorization.test.ets    // 任务分类测试
```
