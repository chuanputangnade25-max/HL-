# 鱼种数据模型

## 数据对象结构

```typescript
interface FishSpecies {
  // ========== 基础信息 ==========
  id: string;                      // 唯一标识
  name: string;                    // 中文名称
  scientificName: string;          // 学名
  alias?: string[];                // 别名（可选）
  image: string;                   // 图片URL
  
  // ========== 水质要求 ==========
  waterType: 'freshwater' | 'saltwater' | 'brackish';  // 淡水/海水/汽水
  temperature: {
    min: number;                   // 最低温度 ℃
    max: number;                   // 最高温度 ℃
    optimal: number;               // 最佳温度 ℃
  };
  ph: {
    min: number;                   // 最低pH
    max: number;                   // 最高pH
  };
  hardness?: {                     // 硬度（可选）
    gh: { min: number; max: number };  // GH范围
    kh: { min: number; max: number };  // KH范围
  };
  
  // ========== 体型与空间 ==========
  size: {
    adult: number;                 // 成鱼体长 cm
    juvenile?: number;             // 幼鱼体长 cm（可选）
  };
  minTankSize: number;             // 最小鱼缸容量 L
  swimLevel: 'top' | 'middle' | 'bottom' | 'all';  // 活动水层
  
  // ========== 性格与混养 ==========
  temperament: 'peaceful' | 'semi-aggressive' | 'aggressive';  // 性格
  schooling: boolean;              // 是否群居
  minSchoolSize?: number;          // 最小群居数量
  compatibility: {
    compatible: string[];          // 推荐混养鱼种ID
    caution: string[];             // 谨慎混养鱼种ID
    incompatible: string[];        // 禁止混养鱼种ID
  };
  
  // ========== 喂食信息 ==========
  feeding: {
    diet: 'omnivore' | 'herbivore' | 'carnivore';  // 食性
    foodTypes: string[];           // 饲料类型：颗粒/薄片/冻饵/活饵
    frequency: number;             // 每日喂食次数
    amount: string;                // 喂食量描述
    notes?: string;                // 喂食注意事项
  };
  
  // ========== 其他信息 ==========
  lifespan: {
    min: number;                   // 最短寿命（年）
    max: number;                   // 最长寿命（年）
  };
  difficulty: 1 | 2 | 3 | 4 | 5;   // 新手友好度 1-5星
  origin?: string;                 // 原产地
  category: string;                // 分类：灯科/鼠鱼/异型/慈鲷等
  tags?: string[];                 // 标签：新手推荐/群游/清洁工等
  description?: string;            // 简介描述
}
```

---

## 示例数据

### 孔雀鱼

```json
{
  "id": "guppy-001",
  "name": "孔雀鱼",
  "scientificName": "Poecilia reticulata",
  "alias": ["凤尾鱼", "彩虹鱼"],
  "image": "/images/fish/guppy.jpg",
  
  "waterType": "freshwater",
  "temperature": {
    "min": 22,
    "max": 28,
    "optimal": 25
  },
  "ph": {
    "min": 6.5,
    "max": 8.0
  },
  "hardness": {
    "gh": { "min": 8, "max": 15 },
    "kh": { "min": 5, "max": 12 }
  },
  
  "size": {
    "adult": 5,
    "juvenile": 1.5
  },
  "minTankSize": 20,
  "swimLevel": "top",
  
  "temperament": "peaceful",
  "schooling": true,
  "minSchoolSize": 3,
  "compatibility": {
    "compatible": ["neon-tetra-001", "corydoras-001", "platy-001"],
    "caution": ["betta-001", "tiger-barb-001"],
    "incompatible": ["oscar-001", "arowana-001"]
  },
  
  "feeding": {
    "diet": "omnivore",
    "foodTypes": ["薄片", "颗粒", "丰年虾"],
    "frequency": 2,
    "amount": "2分钟内吃完为宜",
    "notes": "避免过量喂食，易导致水质恶化"
  },
  
  "lifespan": {
    "min": 1,
    "max": 2
  },
  "difficulty": 5,
  "origin": "南美洲",
  "category": "卵胎生",
  "tags": ["新手推荐", "繁殖容易", "色彩丰富"],
  "description": "孔雀鱼是最受欢迎的观赏鱼之一，色彩艳丽，繁殖力强，非常适合新手饲养。"
}
```

### 红绿灯

```json
{
  "id": "neon-tetra-001",
  "name": "红绿灯",
  "scientificName": "Paracheirodon innesi",
  "alias": ["霓虹灯鱼", "日光灯"],
  "image": "/images/fish/neon-tetra.jpg",
  
  "waterType": "freshwater",
  "temperature": {
    "min": 20,
    "max": 26,
    "optimal": 24
  },
  "ph": {
    "min": 5.5,
    "max": 7.5
  },
  "hardness": {
    "gh": { "min": 2, "max": 10 },
    "kh": { "min": 1, "max": 6 }
  },
  
  "size": {
    "adult": 3.5,
    "juvenile": 1
  },
  "minTankSize": 40,
  "swimLevel": "middle",
  
  "temperament": "peaceful",
  "schooling": true,
  "minSchoolSize": 6,
  "compatibility": {
    "compatible": ["guppy-001", "corydoras-001", "rasbora-001"],
    "caution": ["angelfish-001"],
    "incompatible": ["oscar-001", "cichlid-001"]
  },
  
  "feeding": {
    "diet": "omnivore",
    "foodTypes": ["薄片", "微颗粒", "冻干丰年虾"],
    "frequency": 2,
    "amount": "少量多次，1分钟内吃完",
    "notes": "嘴小，需要小颗粒饲料"
  },
  
  "lifespan": {
    "min": 3,
    "max": 5
  },
  "difficulty": 4,
  "origin": "南美洲亚马逊流域",
  "category": "灯科",
  "tags": ["群游", "小型鱼", "草缸推荐"],
  "description": "红绿灯是最经典的灯科鱼，群游效果极佳，适合草缸造景。"
}
```

### 鼠鱼（熊猫鼠）

```json
{
  "id": "corydoras-panda-001",
  "name": "熊猫鼠",
  "scientificName": "Corydoras panda",
  "alias": ["熊猫鼠鱼"],
  "image": "/images/fish/panda-cory.jpg",
  
  "waterType": "freshwater",
  "temperature": {
    "min": 20,
    "max": 25,
    "optimal": 22
  },
  "ph": {
    "min": 6.0,
    "max": 7.5
  },
  "hardness": {
    "gh": { "min": 2, "max": 12 },
    "kh": { "min": 1, "max": 8 }
  },
  
  "size": {
    "adult": 5,
    "juvenile": 2
  },
  "minTankSize": 40,
  "swimLevel": "bottom",
  
  "temperament": "peaceful",
  "schooling": true,
  "minSchoolSize": 4,
  "compatibility": {
    "compatible": ["guppy-001", "neon-tetra-001", "betta-001"],
    "caution": [],
    "incompatible": ["cichlid-001", "loach-001"]
  },
  
  "feeding": {
    "diet": "omnivore",
    "foodTypes": ["沉底颗粒", "冷冻红虫", "藻片"],
    "frequency": 1,
    "amount": "傍晚投喂，确保食物沉底",
    "notes": "底栖鱼，需要沉底饲料"
  },
  
  "lifespan": {
    "min": 5,
    "max": 10
  },
  "difficulty": 4,
  "origin": "秘鲁",
  "category": "鼠鱼",
  "tags": ["清洁工", "底栖", "温和"],
  "description": "熊猫鼠外形可爱，性格温和，是优秀的缸底清洁工。"
}
```

---

## 字段说明

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | string | ✅ | 唯一标识，用于关联 |
| name | string | ✅ | 中文名称 |
| scientificName | string | ✅ | 拉丁学名 |
| alias | string[] | ❌ | 别名/俗称 |
| image | string | ✅ | 图片路径 |
| waterType | enum | ✅ | 水型：淡水/海水/汽水 |
| temperature | object | ✅ | 温度范围 |
| ph | object | ✅ | pH范围 |
| hardness | object | ❌ | 硬度要求 |
| size | object | ✅ | 体型信息 |
| minTankSize | number | ✅ | 最小缸体容量(L) |
| swimLevel | enum | ✅ | 活动水层 |
| temperament | enum | ✅ | 性格类型 |
| schooling | boolean | ✅ | 是否群居 |
| minSchoolSize | number | ❌ | 最小群居数 |
| compatibility | object | ✅ | 混养兼容性 |
| feeding | object | ✅ | 喂食信息 |
| lifespan | object | ✅ | 寿命范围 |
| difficulty | number | ✅ | 新手友好度1-5 |
| origin | string | ❌ | 原产地 |
| category | string | ✅ | 鱼种分类 |
| tags | string[] | ❌ | 标签 |
| description | string | ❌ | 简介 |

---

## 枚举值参考

```typescript
// 水型
type WaterType = 'freshwater' | 'saltwater' | 'brackish';

// 活动水层
type SwimLevel = 'top' | 'middle' | 'bottom' | 'all';

// 性格
type Temperament = 'peaceful' | 'semi-aggressive' | 'aggressive';

// 食性
type Diet = 'omnivore' | 'herbivore' | 'carnivore';

// 分类
type Category = '灯科' | '鼠鱼' | '异型' | '慈鲷' | '卵胎生' | '斗鱼' | '金鱼' | '锦鲤' | '虾蟹' | '其他';
```
