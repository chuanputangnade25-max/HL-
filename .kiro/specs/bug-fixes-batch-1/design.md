# Design Document: Bug Fixes Batch 1

## Overview

本设计文档描述了养鱼宝应用四个功能缺陷的修复方案。这些问题涉及UI交互、数据持久化、跨组件数据同步和业务逻辑完善。

## Architecture

修复方案遵循现有的MVVM架构模式：
- **Model层**: AquariumModel, ReminderModel, ActivityLogModel
- **View层**: Index.ets, SettingsPage.ets, HomePage.ets, ProfilePage.ets, ReminderPage.ets
- **Service层**: WidgetDataService

```
┌─────────────────────────────────────────────────────────────┐
│                        View Layer                            │
│  ┌─────────┐ ┌──────────────┐ ┌──────────┐ ┌─────────────┐  │
│  │ Index   │ │ SettingsPage │ │ HomePage │ │ ReminderPage│  │
│  └────┬────┘ └──────┬───────┘ └────┬─────┘ └──────┬──────┘  │
│       │             │              │              │          │
└───────┼─────────────┼──────────────┼──────────────┼──────────┘
        │             │              │              │
┌───────┼─────────────┼──────────────┼──────────────┼──────────┐
│       ▼             ▼              ▼              ▼          │
│  ┌─────────────────────────────────────────────────────┐    │
│  │                    Model Layer                       │    │
│  │  ┌──────────────┐ ┌──────────────┐ ┌──────────────┐ │    │
│  │  │AquariumModel │ │ReminderModel │ │ActivityLogModel│    │
│  │  │  (listeners) │ │  (listeners) │ │  (callback)  │ │    │
│  │  └──────────────┘ └──────────────┘ └──────────────┘ │    │
│  └─────────────────────────────────────────────────────┘    │
│                            │                                 │
│                            ▼                                 │
│  ┌─────────────────────────────────────────────────────┐    │
│  │                  Service Layer                       │    │
│  │  ┌──────────────────┐ ┌─────────────────────────┐   │    │
│  │  │WidgetDataService │ │ Preferences Storage     │   │    │
│  │  └──────────────────┘ └─────────────────────────┘   │    │
│  └─────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────┘
```

## Components and Interfaces

### 1. 养鱼小百科修复

**涉及文件**: `yyb/entry/src/main/ets/pages/Index.ets`

**问题分析**: 
- 当前"点击换一条"文本在弹窗内部，但点击事件可能被外层容器拦截
- 需要确保点击区域正确响应并触发内容更新

**修复方案**:
- 确保弹窗内容区域的onClick事件正确绑定
- 添加防止事件冒泡的处理
- 优化随机选择逻辑，确保新内容与当前不同

### 2. 单位切换修复

**涉及文件**: `yyb/entry/src/main/ets/pages/profile/SettingsPage.ets`

**问题分析**:
- 当前代码中`saveUnitPreference`方法是async的，但调用时没有正确等待
- `showUnitSheet`状态在保存完成前就被设置为false

**修复方案**:
- 确保保存操作完成后再关闭弹窗
- 添加保存状态反馈

### 3. 鱼缸数据同步修复

**涉及文件**: 
- `yyb/entry/src/main/ets/model/AquariumModel.ets`
- `yyb/entry/src/main/ets/pages/aquarium/AquariumEditPage.ets` (或相关编辑页面)
- `yyb/entry/src/main/ets/services/WidgetDataService.ets`

**问题分析**:
- 鱼缸编辑页面修改fishCount后可能没有正确调用updateAquarium
- 或者updateAquarium后没有正确触发监听器通知
- 桌面卡片数据同步可能存在延迟或遗漏

**修复方案**:
- 确保编辑页面保存时调用aquariumStore.updateAquarium
- 验证notifyListeners被正确调用
- 确保syncToWidgetStore在数据更新后被调用

### 4. 任务完成日志记录修复

**涉及文件**:
- `yyb/entry/src/main/ets/model/ReminderModel.ets`
- `yyb/entry/src/main/ets/pages/reminder/ReminderPage.ets`
- `yyb/entry/src/main/ets/model/ActivityLogModel.ets`

**问题分析**:
- `completeTask`和`completeTempTask`方法只更新任务状态，没有创建活动日志
- 需要在任务完成时调用activityLogStore记录日志

**修复方案**:
- 在ReminderModel的completeTask方法中添加活动日志记录
- 在completeTempTask方法中添加活动日志记录
- 根据任务类型映射到对应的ActivityType

## Data Models

### 任务类型到活动类型映射

```typescript
// 任务类型 -> 活动日志类型映射
const TASK_TO_ACTIVITY_MAP: Record<string, ActivityType> = {
  'feeding': 'feeding',           // 喂食
  'water_change': 'water_change', // 换水
  'water_test': 'water_test',     // 水质测试
  'filter_clean': 'maintenance',  // 过滤器清洁 -> 设备维护
  'glass_clean': 'maintenance',   // 玻璃清洁 -> 设备维护
  'medication': 'medication',     // 用药
  'default': 'note'               // 默认 -> 备注
}
```

### 单位配置数据模型

```typescript
interface UnitConfig {
  system: 'metric' | 'imperial'
  volumeUnit: string      // 'L' | 'gal'
  temperatureUnit: string // '°C' | '°F'
  displayName: string
}
```

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property 1: 知识内容切换不重复
*For any* 当前知识索引和知识库大小大于1的情况，调用随机切换函数后，新索引应与原索引不同。
**Validates: Requirements 1.2**

### Property 2: 单位设置持久化round-trip
*For any* 有效的单位系统值('metric'或'imperial')，保存后重新加载应返回相同的值。
**Validates: Requirements 2.1, 2.4**

### Property 3: 鱼缸数据更新一致性
*For any* 鱼缸ID和新的fishCount值，调用updateAquarium后，getAquariumById应返回更新后的fishCount。
**Validates: Requirements 3.1**

### Property 4: 监听器通知完整性
*For any* 已注册的监听器集合，当数据更新时，所有监听器都应被调用恰好一次。
**Validates: Requirements 3.2**

### Property 5: 任务完成创建日志
*For any* 完成的任务（常规或临时），应创建一条包含正确类型和鱼缸ID的活动日志。
**Validates: Requirements 4.1, 4.2, 4.3**

### Property 6: 活动日志字段完整性
*For any* 创建的活动日志，应包含非空的title、有效的timestamp和有效的aquariumId。
**Validates: Requirements 4.3**

## Error Handling

1. **知识库为空**: 如果fishTips数组为空，不执行切换操作
2. **存储失败**: 单位设置保存失败时，保持当前状态不变，可选显示错误提示
3. **鱼缸不存在**: 更新不存在的鱼缸ID时，静默忽略
4. **日志创建失败**: 活动日志创建失败时，不影响任务完成状态，仅记录错误日志

## Testing Strategy

### 单元测试

1. **知识切换测试**: 验证切换函数在各种边界条件下的行为
2. **单位保存测试**: 验证preferences读写的正确性
3. **数据更新测试**: 验证AquariumStore的CRUD操作
4. **日志创建测试**: 验证ActivityLogStore的addLog方法

### 属性测试

使用HarmonyOS的测试框架进行属性测试：

- 属性测试应运行至少100次迭代
- 每个属性测试应标注对应的设计文档属性编号
- 格式: `**Feature: bug-fixes-batch-1, Property {number}: {property_text}**`

### 集成测试

1. 端到端测试：从UI操作到数据持久化的完整流程
2. 跨组件测试：验证数据变更通知机制
