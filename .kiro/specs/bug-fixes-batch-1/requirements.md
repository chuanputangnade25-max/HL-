# Requirements Document

## Introduction

本文档定义了养鱼宝(yyb)应用中四个功能缺陷的修复需求。这些问题涉及养鱼小百科弹窗交互、设置页单位切换、鱼缸数据同步以及任务完成后的活动日志记录功能。

## Glossary

- **养鱼小百科**: 首页气泡按钮点击后弹出的知识卡片弹窗，展示养鱼相关知识
- **单位系统**: 应用中用于显示容量和温度的计量单位，支持公制(L, °C)和英制(gal, °F)
- **鱼缸数据**: 包含鱼缸名称、容量、鱼只数量、温度等信息的数据模型
- **活动日志**: 记录用户养鱼操作的历史记录，如换水、喂食、任务完成等
- **桌面卡片**: HarmonyOS桌面小组件，显示鱼缸状态摘要信息
- **提醒任务**: 用户设置的定时提醒，如喂食、换水等周期性任务

## Requirements

### Requirement 1: 养鱼小百科"点击换一条"功能修复

**User Story:** 作为用户，我想要在养鱼小百科弹窗中点击"点击换一条"时能够切换到新的知识内容，以便我能够浏览更多养鱼知识。

#### Acceptance Criteria

1. WHEN 用户点击养鱼小百科弹窗内的"点击换一条"文本区域 THEN 系统 SHALL 随机选择一条新的养鱼知识并更新显示内容
2. WHEN 新知识内容被选择 THEN 系统 SHALL 确保新内容与当前显示内容不同（除非知识库只有一条记录）
3. WHEN 知识内容更新 THEN 系统 SHALL 在200毫秒内完成内容切换动画

### Requirement 2: 设置页单位切换功能修复

**User Story:** 作为用户，我想要在设置页面切换单位系统时能够立即生效，以便我能够使用习惯的计量单位查看鱼缸数据。

#### Acceptance Criteria

1. WHEN 用户在设置页选择公制或英制单位 THEN 系统 SHALL 立即保存用户选择到本地存储
2. WHEN 单位设置保存成功 THEN 系统 SHALL 关闭单位选择弹窗并更新设置页显示的当前单位
3. WHEN 用户返回其他页面 THEN 系统 SHALL 使用新的单位设置显示容量和温度数据
4. WHEN 应用重新启动 THEN 系统 SHALL 加载并应用用户之前保存的单位设置

### Requirement 3: 鱼缸数据多端同步功能修复

**User Story:** 作为用户，我想要在修改鱼缸鱼类数量后，所有显示该数据的页面和组件都能同步更新，以便我能够看到一致的数据。

#### Acceptance Criteria

1. WHEN 用户在鱼缸详情页修改鱼类数量 THEN 系统 SHALL 更新AquariumModel中的fishCount字段
2. WHEN AquariumModel数据更新 THEN 系统 SHALL 通知所有已注册的监听器
3. WHEN 首页HomePage收到数据变更通知 THEN 系统 SHALL 刷新"我的鱼缸"卡片显示的鱼只数量
4. WHEN ProfilePage收到数据变更通知 THEN 系统 SHALL 刷新"统计鱼只规模"显示的总数量
5. WHEN 鱼缸数据更新 THEN 系统 SHALL 同步更新桌面卡片的鱼只数量显示

### Requirement 4: 任务完成活动日志记录功能修复

**User Story:** 作为用户，我想要在提醒页完成任务后自动记录活动日志，以便我能够追踪养鱼历史和查看动态记录。

#### Acceptance Criteria

1. WHEN 用户在提醒页完成一个常规提醒任务 THEN 系统 SHALL 根据任务类型创建对应的活动日志记录
2. WHEN 用户在提醒页完成一个临时任务 THEN 系统 SHALL 根据任务类型创建对应的活动日志记录
3. WHEN 活动日志创建成功 THEN 系统 SHALL 包含任务标题、完成时间、关联鱼缸ID等信息
4. WHEN 首页动态区域刷新 THEN 系统 SHALL 显示最新的活动日志记录
5. WHEN 活动日志记录创建 THEN 系统 SHALL 触发成就系统进度更新检查
