# Requirements Document

## Introduction

本功能旨在重构提醒中心"今日"标签页的任务列表，提升视觉体验和交互流畅度。参考鱼种百科页面（FishListPage）已实现的 FishCardItem 组件样式，包括胶囊样式、点击回弹动画、列表淡入淡出等效果，为提醒任务列表带来一致的现代化体验。

## Glossary

- **ReminderPage**: 提醒中心页面，包含今日、计划、设置三个标签页
- **TodayContent**: 今日标签页内容，显示逾期、即将待办、今日待办任务
- **TaskItem**: 任务列表项组件，显示单个提醒任务
- **TempTask**: 临时任务，用户手动添加的一次性任务
- **ReminderTask**: 常规提醒任务，由系统根据提醒设置生成
- **FishCardItem**: 鱼种百科页面的列表项组件，作为本次重构的参考实现
- **Capsule Style**: 胶囊样式，圆角较大的列表项设计（borderRadius 28px）
- **Bounce Animation**: 回弹动画，点击时缩小后弹回的交互效果（scale 0.97 → 1.0）
- **Spring Motion**: 弹簧动画曲线，使用 curves.springMotion(0.4, 0.8) 实现自然回弹

## Requirements

### Requirement 1

**User Story:** As a user, I want the task list items to have a modern capsule style matching FishCardItem, so that the interface looks polished and consistent across the app.

#### Acceptance Criteria

1. WHEN a task item is displayed THEN the system SHALL render it with capsule style (borderRadius 28px) matching FishCardItem
2. WHEN a task item is displayed THEN the system SHALL show a circular icon container (48x48, borderRadius 24px) with icon background using iconColor + '20' transparency
3. WHEN a task item is displayed THEN the system SHALL use padding (left: 12, right: 12, top: 10, bottom: 10) matching FishCardItem
4. WHEN a task item is displayed THEN the system SHALL use surface color ($r('app.color.surface')) as background
5. WHEN multiple task items are displayed THEN the system SHALL maintain 8px bottom margin between items

### Requirement 2

**User Story:** As a user, I want to feel tactile feedback when I tap on a task item, so that I know my interaction is registered.

#### Acceptance Criteria

1. WHEN a user presses down on a task item THEN the system SHALL scale the item to 0.97 using springMotion(0.4, 0.8) curve
2. WHEN a user releases a task item THEN the system SHALL scale the item back to 1.0 using springMotion(0.4, 0.8) curve
3. WHEN tracking pressed state THEN the system SHALL use a pressedTaskId state variable to identify the currently pressed item
4. WHEN handling touch events THEN the system SHALL set pressedTaskId on TouchType.Down and clear it on TouchType.Up or TouchType.Cancel

### Requirement 3

**User Story:** As a user, I want smooth transitions when task sections expand or collapse, so that the interface feels fluid.

#### Acceptance Criteria

1. WHEN the today tasks section expands THEN the system SHALL animate the content with fade-in effect (duration 200ms, curve EaseIn)
2. WHEN the today tasks section collapses THEN the system SHALL animate the content with fade-out effect (duration 150ms, curve EaseOut)
3. WHEN a task is completed THEN the system SHALL animate the item with opacity reduction to 0.6

### Requirement 4

**User Story:** As a user, I want the task list to have proper layout structure matching FishCardItem, so that information is clearly organized.

#### Acceptance Criteria

1. WHEN a task item is displayed THEN the system SHALL use Row layout with circular icon on left, info column in middle (layoutWeight 1), and checkbox on right
2. WHEN task info is displayed THEN the system SHALL show title (fontSize 15-16, fontWeight Bold/Medium) and description (fontSize 14, text_secondary color)
3. WHEN section headers are displayed THEN the system SHALL use consistent typography (fontSize 18, fontWeight Bold) with emoji prefix

### Requirement 5

**User Story:** As a user, I want overdue tasks to be visually distinct, so that I can quickly identify urgent items.

#### Acceptance Criteria

1. WHEN an overdue task is displayed THEN the system SHALL show a red border (borderWidth 1, borderColor '#ef444430')
2. WHEN an overdue task description is displayed THEN the system SHALL use error color ($r('app.color.error')) for the time text
3. WHEN the overdue section header is displayed THEN the system SHALL show warning emoji (⚠️) and use error color for title

### Requirement 6

**User Story:** As a user, I want upcoming tasks to show real-time countdown, so that I know exactly when each task is due.

#### Acceptance Criteria

1. WHEN an upcoming task is displayed THEN the system SHALL show countdown in format "X分Y秒后" or "X小时Y分钟后"
2. WHEN the countdown is updated THEN the system SHALL refresh every second using currentTime state variable
3. WHEN the countdown reaches zero THEN the system SHALL automatically move the task to overdue section via refreshTaskLists()

### Requirement 7

**User Story:** As a user, I want temporary tasks to be visually distinguished from regular tasks, so that I can identify their nature.

#### Acceptance Criteria

1. WHEN a temporary task is displayed THEN the system SHALL show a "临时" badge (fontSize 10, primary color, backgroundColor '#36e27b20', borderRadius 4)
2. WHEN a temporary task badge is displayed THEN the system SHALL position it next to the task title with 8px left margin
3. WHEN a completed temporary task is displayed THEN the system SHALL show strikethrough text decoration and reduced opacity (0.6)

### Requirement 8

**User Story:** As a user, I want smooth animated transitions when switching between pending and completed task states, so that the interface feels polished and responsive.

#### Acceptance Criteria

1. WHEN a task is marked as completed THEN the system SHALL animate the checkbox with scale bounce effect (scale to 1.2 then back to 1.0)
2. WHEN a task is marked as completed THEN the system SHALL animate the task item with fade-out effect (opacity from 1.0 to 0.6, duration 200ms)
3. WHEN a task is marked as completed THEN the system SHALL animate the title text with strikethrough appearing smoothly
4. WHEN a task is marked as uncompleted THEN the system SHALL animate the task item with fade-in effect (opacity from 0.6 to 1.0, duration 200ms)
5. WHEN a task is marked as uncompleted THEN the system SHALL remove the strikethrough decoration with smooth transition
6. WHEN task completion state changes THEN the system SHALL use EaseInOut curve for all opacity and scale animations

### Requirement 9

**User Story:** As a user, I want completed tasks to optionally move to a separate section or be hidden, so that I can focus on pending tasks.

#### Acceptance Criteria

1. WHEN a task is completed THEN the system SHALL animate the item sliding out of its current position (translateY animation)
2. WHEN the task list updates after completion THEN the system SHALL animate remaining items smoothly filling the gap
3. WHEN viewing completed tasks THEN the system SHALL display them with reduced visual prominence (opacity 0.6, strikethrough text)
