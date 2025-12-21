# 混养检测页面设计文档

## 概述

本文档描述混养检测页面（CompatibilityCheckPage）的功能设计和实现计划，用于帮助用户检测多种鱼类混养的兼容性。

---

## 功能模块

### 1. 智能鱼种选择器

**功能描述**：从鱼种数据库中选择要检测的鱼种

**交互设计**：
- 点击"添加鱼种"按钮弹出选择弹窗
- 支持搜索（按名称/学名）
- 支持分类筛选（小型鱼/灯科鱼/鼠鱼等）
- 显示已选鱼种与待选鱼种的兼容性预览
- 选中后可设置数量

**数据依赖**：
- `FishModel.ets` - 鱼种基础数据

**UI组件**：
- 鱼种选择弹窗（FishSelectorDialog）
- 搜索框 + 分类标签
- 鱼种列表卡片（带兼容性指示）

---

### 2. 动态兼容性计算

**功能描述**：实时计算所选鱼种之间的兼容性

**计算逻辑**：
```
对于每对鱼种 (A, B):
  - 如果 A.compatibleWith 包含 B → 兼容 ✅
  - 如果 A.cautionWith 包含 B → 谨慎 ⚠️
  - 如果 A.incompatibleWith 包含 B → 不兼容 🚫
  - 否则 → 未知/中性
```

**结果展示**：
- 总体评分：优秀/良好/警告/危险
- 冲突列表：具体哪些鱼种之间有问题
- 冲突原因：为什么不兼容（攻击性/领地等）

**数据依赖**：
- `FishSpecies.compatibleWith` - 推荐混养
- `FishSpecies.cautionWith` - 谨慎混养
- `FishSpecies.incompatibleWith` - 不建议混养

---

### 3. 水质参数匹配分析

**功能描述**：分析所有鱼种的水质需求交集

**计算逻辑**：
```typescript
// 温度交集
minTemp = max(所有鱼种的最低温度)
maxTemp = min(所有鱼种的最高温度)
if (minTemp > maxTemp) → 温度不兼容

// pH交集
minPH = max(所有鱼种的最低pH)
maxPH = min(所有鱼种的最高pH)
if (minPH > maxPH) → pH不兼容
```

**结果展示**：
- 推荐温度范围：XX-XX°C
- 推荐pH范围：X.X-X.X
- 如无交集，显示警告并指出冲突鱼种

**数据依赖**：
- `FishSpecies.temperatureRange` - 如 "22-28°C"
- `FishSpecies.phRange` - 如 "6.5-7.5"

**需要解析**：
- 将字符串 "22-28°C" 解析为 {min: 22, max: 28}

---

### 4. 空间密度计算

**功能描述**：根据鱼缸容量和鱼种大小计算饲养密度

**计算逻辑**：
```typescript
// 简化公式：每厘米鱼需要1-2升水
totalFishLength = Σ(鱼种成体大小 × 数量)
recommendedVolume = totalFishLength × 1.5
density = (totalFishLength / tankVolume) × 100%

// 密度评级
< 50% → 宽松（优秀）
50-75% → 适中（良好）
75-90% → 较高（警告）
> 90% → 过密（危险）
```

**数据依赖**：
- `FishSpecies.adultSize` - 如 "3-6cm"，取最大值
- `FishSpecies.minTankSize` - 如 "40L"
- **鱼缸数据** - 需要 TankModel（待创建）

**⚠️ 前置条件**：
- 需要先创建 TankModel 数据模型
- 需要鱼缸管理页面提供鱼缸数据

---

### 5. 可视化兼容性矩阵

**功能描述**：以图形方式展示鱼种间的兼容关系

**展示形式**：
- 网格矩阵：行列为鱼种，交叉点显示兼容性
- 颜色编码：
  - `#36e27b` 绿色 - 兼容
  - `#eab308` 黄色 - 谨慎
  - `#ef4444` 红色 - 不兼容
  - `#6b7280` 灰色 - 未知

**交互**：
- 点击单元格显示详细说明
- 长按可查看该鱼种的完整兼容性信息

---

### 6. 一键优化建议

**功能描述**：自动生成优化建议并支持一键应用

**建议类型**：
1. **数量调整** - 群游鱼数量不足时建议增加
2. **移除建议** - 存在严重冲突时建议移除某鱼种
3. **替代推荐** - 推荐兼容性更好的同类鱼种

**判断逻辑**：
```typescript
// 群游鱼检测
if (fish.tags.includes('群游') && count < 6) {
  建议: "增加到6只以上"
}

// 冲突检测
if (存在不兼容对) {
  建议: "移除 XX 或 YY"
  替代: 推荐同category的兼容鱼种
}
```

**交互**：
- 点击"应用建议"自动调整数量
- 点击"查看替代"显示推荐鱼种列表

---

## 数据模型依赖

### 已有数据（FishModel.ets）

| 字段 | 类型 | 用途 |
|------|------|------|
| `name` | string | 显示名称 |
| `scientificName` | string | 学名 |
| `category` | string | 分类筛选 |
| `temperatureRange` | string | 温度匹配 |
| `phRange` | string | pH匹配 |
| `adultSize` | string | 密度计算 |
| `minTankSize` | string | 密度计算 |
| `temperament` | string | 攻击性评估 |
| `compatibleWith` | string[] | 兼容性计算 |
| `cautionWith` | string[] | 兼容性计算 |
| `incompatibleWith` | string[] | 兼容性计算 |
| `tags` | string[] | 群游鱼检测 |
| `icon` | string | UI显示 |
| `imageUrl` | string | UI显示 |

### 待创建数据（TankModel.ets）

```typescript
class Tank {
  id: number              // 鱼缸ID
  name: string            // 名称，如"客厅60L鱼缸"
  volume: number          // 容量（升）
  length: number          // 长度（cm）
  width: number           // 宽度（cm）
  height: number          // 高度（cm）
  temperature: number     // 当前温度
  ph: number              // 当前pH
  filterFlow: number      // 过滤流量（L/h）
  fishes: TankFish[]      // 已有鱼种
  createdAt: Date         // 创建时间
}

class TankFish {
  fishId: number          // 关联FishSpecies.id
  count: number           // 数量
  addedAt: Date           // 添加时间
}
```

---

## 页面依赖关系

```
┌─────────────────────────────────────────────────────────┐
│                    CompatibilityCheckPage               │
│                      （混养检测页面）                     │
├─────────────────────────────────────────────────────────┤
│  依赖数据:                                               │
│  ├── FishModel.ets ✅ 已有                              │
│  └── TankModel.ets ⏳ 待创建                            │
├─────────────────────────────────────────────────────────┤
│  依赖页面:                                               │
│  ├── 鱼缸管理页面 ⏳ 待创建                              │
│  │   └── 提供鱼缸列表和详情                              │
│  └── 鱼种选择弹窗 ⏳ 待创建                              │
│       └── 复用于多个页面                                 │
└─────────────────────────────────────────────────────────┘
```

---

## 实现阶段

### 第一阶段（独立实现）

不依赖其他页面，可直接在 CompatibilityCheckPage 中实现：

- [x] 基础页面框架（已有）
- [ ] 智能鱼种选择器弹窗
- [ ] 动态兼容性计算
- [ ] 水质参数匹配分析
- [ ] 一键优化建议
- [ ] 可视化兼容性矩阵（可选）

### 第二阶段（需要配合）

需要先完成其他页面/模型：

- [ ] 创建 TankModel.ets
- [ ] 创建鱼缸管理页面
- [ ] 空间密度计算（依赖鱼缸数据）
- [ ] 保存方案到鱼缸（依赖鱼缸数据）

---

## UI设计规范

### 颜色使用

| 用途 | 颜色值 | 说明 |
|------|--------|------|
| 兼容/成功 | `#36e27b` | 主色调绿色 |
| 警告/谨慎 | `#eab308` | 黄色 |
| 危险/不兼容 | `#ef4444` | 红色 |
| 背景 | `$r('app.color.background')` | 深绿黑 |
| 卡片背景 | `$r('app.color.surface')` | 深绿 |
| 图标背景 | `#36e27b20` | 20%透明度绿色 |

### 禁止使用

- ❌ `#ffffffXX` 格式的半透明白色
- ❌ 任何白色透明度叠加

---

## 待确认事项

1. 鱼缸数据是否需要持久化存储？
2. 混养方案是否需要保存历史记录？
3. 是否需要支持导出/分享检测结果？
4. 可视化矩阵在鱼种较多时如何处理？

---

*文档创建日期: 2025年12月21日*
*状态: 待实现*
