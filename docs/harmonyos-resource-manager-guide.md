# HarmonyOS 资源管理 (ResourceManager) 学习指南

## 概述

`@ohos.resourceManager` 模块提供资源获取能力，根据当前设备的 Configuration 配置（语言、区域、横竖屏、设备类型、屏幕密度等），获取最匹配的应用资源或系统资源。

- **API 起始版本**: API version 6
- **系统能力**: SystemCapability.Global.ResourceManager

## 导入方式

### Stage 模型（推荐）

从 API version 9 开始，Stage 模型可直接通过 Context 获取 resourceManager 对象：

```typescript
import { UIAbility } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';

export default class EntryAbility extends UIAbility {
  onWindowStageCreate(windowStage: window.WindowStage) {
    let context = this.context;
    let resourceManager = context.resourceManager;
  }
}
```

### FA 模型

FA 模型需要先导入模块：

```typescript
import { resourceManager } from '@kit.LocalizationKit';
```

---

## 核心类型定义

### Direction - 屏幕方向

| 名称 | 值 | 说明 |
|------|---|------|
| DIRECTION_VERTICAL | 0 | 竖屏 |
| DIRECTION_HORIZONTAL | 1 | 横屏 |

### DeviceType - 设备类型

| 名称 | 值 | 说明 |
|------|-----|------|
| DEVICE_TYPE_PHONE | 0x00 | 手机 |
| DEVICE_TYPE_TABLET | 0x01 | 平板 |
| DEVICE_TYPE_CAR | 0x02 | 汽车 |
| DEVICE_TYPE_PC | 0x03 | 电脑 |
| DEVICE_TYPE_TV | 0x04 | 电视 |
| DEVICE_TYPE_WEARABLE | 0x06 | 穿戴设备 |
| DEVICE_TYPE_2IN1 | 0x07 | 2IN1 设备 |

### ScreenDensity - 屏幕密度

| 名称 | 值 | 说明 |
|------|-----|------|
| SCREEN_SDPI | 120 | 低屏幕密度 |
| SCREEN_MDPI | 160 | 中屏幕密度 |
| SCREEN_LDPI | 240 | 高屏幕密度 |
| SCREEN_XLDPI | 320 | 特高屏幕密度 |
| SCREEN_XXLDPI | 480 | 超高屏幕密度 |
| SCREEN_XXXLDPI | 640 | 超特高屏幕密度 |

### ColorMode - 颜色模式

| 名称 | 值 | 说明 |
|------|---|------|
| DARK | 0 | 深色模式 |
| LIGHT | 1 | 浅色模式 |

### Configuration - 设备状态配置

```typescript
interface Configuration {
  direction: Direction       // 屏幕方向
  locale: string            // 语言文字国家地区
  deviceType: DeviceType    // 设备类型
  screenDensity: ScreenDensity  // 屏幕密度
  colorMode: ColorMode      // 颜色模式
  mcc: number              // 移动国家码
  mnc: number              // 移动网络码
}
```

---

## 字符串资源获取

### 资源文件格式

```json
// 路径: src/main/resources/base/element/string.json
{
  "string": [
    {
      "name": "app_name",
      "value": "我的应用"
    },
    {
      "name": "greeting",
      "value": "你好，%1$s！今天是第 %2$d 天。"
    }
  ]
}
```

### 同步获取字符串

#### getStringSync - 通过资源ID

```typescript
// 基础用法
let str = this.context.resourceManager.getStringSync($r('app.string.app_name').id);

// 带格式化参数
let formatted = this.context.resourceManager.getStringSync(
  $r('app.string.greeting').id, 
  "张三",  // %1$s
  100      // %2$d
);
// 输出: "你好，张三！今天是第 100 天。"
```

#### getStringByNameSync - 通过资源名称

```typescript
// 基础用法
let str = this.context.resourceManager.getStringByNameSync("app_name");

// 带格式化参数
let formatted = this.context.resourceManager.getStringByNameSync(
  "greeting",
  "李四",
  200
);
```

### 异步获取字符串

#### Promise 方式

```typescript
this.context.resourceManager.getStringValue($r('app.string.test').id)
  .then((value: string) => {
    console.info(`获取成功: ${value}`);
  })
  .catch((error: BusinessError) => {
    console.error(`获取失败: ${error.code}, ${error.message}`);
  });
```

#### Callback 方式

```typescript
this.context.resourceManager.getStringByName("test", (error, value) => {
  if (error != null) {
    console.error(`获取失败: ${error.message}`);
  } else {
    console.info(`获取成功: ${value}`);
  }
});
```

### 格式化参数说明

| 格式符 | 说明 | 示例 |
|--------|------|------|
| %d | 整数 | `%d` → 123 |
| %f | 浮点数 | `%f` → 3.14 |
| %s | 字符串 | `%s` → "hello" |
| %% | 转义百分号 | `%%` → % |
| %数字$d | 指定参数位置 | `%1$d` → 第1个参数 |
| %数字$f | 指定参数位置 | `%2$f` → 第2个参数 |
| %数字$s | 指定参数位置 | `%3$s` → 第3个参数 |

---

## 字符串数组资源

### 资源文件格式

```json
// 路径: src/main/resources/base/element/strarray.json
{
  "strarray": [
    {
      "name": "weekdays",
      "value": [
        { "value": "周一" },
        { "value": "周二" },
        { "value": "周三" },
        { "value": "周四" },
        { "value": "周五" }
      ]
    }
  ]
}
```

### 获取字符串数组

```typescript
// 同步方式 - 通过ID
let arr: Array<string> = this.context.resourceManager
  .getStringArrayValueSync($r('app.strarray.weekdays').id);

// 同步方式 - 通过名称
let arr: Array<string> = this.context.resourceManager
  .getStringArrayByNameSync("weekdays");

// 异步方式
this.context.resourceManager.getStringArrayValue($r('app.strarray.weekdays').id)
  .then((value: Array<string>) => {
    console.info(`第一项: ${value[0]}`);
  });
```

---

## 单复数字符串（Plural）

用于处理不同语言的单复数规则（中文不区分单复数）。

### 资源文件格式

```json
// 路径: src/main/resources/base/element/plural.json
{
  "plural": [
    {
      "name": "apple_count",
      "value": [
        {
          "quantity": "one",
          "value": "There is %d apple."
        },
        {
          "quantity": "other",
          "value": "There are %d apples."
        }
      ]
    }
  ]
}
```

### 获取单复数字符串

```typescript
// 整数数量
let str = this.context.resourceManager.getIntPluralStringValueSync(
  $r('app.plural.apple_count').id,
  1,    // num: 数量值，决定使用哪个复数形式
  1     // args: 格式化参数
);
// 英文环境输出: "There is 1 apple."

let str2 = this.context.resourceManager.getIntPluralStringValueSync(
  $r('app.plural.apple_count').id,
  5,
  5
);
// 英文环境输出: "There are 5 apples."

// 浮点数数量
let str3 = this.context.resourceManager.getDoublePluralStringValueSync(
  $r('app.plural.apple_count').id,
  2.5,
  3
);
```

---

## 媒体资源获取

### 获取媒体文件内容

```typescript
// 同步方式 - 默认屏幕密度
let content: Uint8Array = this.context.resourceManager
  .getMediaContentSync($r('app.media.icon').id);

// 同步方式 - 指定屏幕密度
let content: Uint8Array = this.context.resourceManager
  .getMediaContentSync($r('app.media.icon').id, 120);

// 通过名称获取
let content: Uint8Array = this.context.resourceManager
  .getMediaByNameSync("icon");
```

### 获取媒体文件 Base64 编码

```typescript
// 同步方式
let base64: string = this.context.resourceManager
  .getMediaContentBase64Sync($r('app.media.icon').id);

// 指定屏幕密度
let base64: string = this.context.resourceManager
  .getMediaContentBase64Sync($r('app.media.icon').id, 120);

// 通过名称获取
let base64: string = this.context.resourceManager
  .getMediaBase64ByNameSync("icon");
```

### 获取 DrawableDescriptor

用于图标显示：

```typescript
import { DrawableDescriptor } from '@kit.ArkUI';

// 默认屏幕密度
let drawable: DrawableDescriptor = this.context.resourceManager
  .getDrawableDescriptor($r('app.media.icon').id);

// 指定屏幕密度
let drawable: DrawableDescriptor = this.context.resourceManager
  .getDrawableDescriptor($r('app.media.icon').id, 120);

// 获取主题资源包中的分层图标 (type=1)
let drawable: DrawableDescriptor = this.context.resourceManager
  .getDrawableDescriptor($r('app.media.icon').id, 0, 1);

// 通过名称获取
let drawable: DrawableDescriptor = this.context.resourceManager
  .getDrawableDescriptorByName('icon');
```

---

## 布尔值资源

### 资源文件格式

```json
// 路径: src/main/resources/base/element/boolean.json
{
  "boolean": [
    {
      "name": "is_debug",
      "value": true
    },
    {
      "name": "show_ads",
      "value": false
    }
  ]
}
```

### 获取布尔值

```typescript
// 通过ID
let isDebug: boolean = this.context.resourceManager
  .getBoolean($r('app.boolean.is_debug').id);

// 通过名称
let showAds: boolean = this.context.resourceManager
  .getBooleanByName("show_ads");
```

---

## 数值资源

### 资源文件格式

```json
// 路径: src/main/resources/base/element/integer.json
{
  "integer": [
    {
      "name": "max_count",
      "value": 100
    }
  ]
}

// 路径: src/main/resources/base/element/float.json
{
  "float": [
    {
      "name": "padding",
      "value": "16vp"
    },
    {
      "name": "ratio",
      "value": "0.618"
    }
  ]
}
```

### 获取数值

```typescript
// 获取整数 - 返回原数值
let maxCount: number = this.context.resourceManager
  .getNumber($r('app.integer.max_count').id);
// 输出: 100

// 获取浮点数（无单位）- 返回原数值
let ratio: number = this.context.resourceManager
  .getNumberByName("ratio");
// 输出: 0.618

// 获取浮点数（带 vp/fp 单位）- 返回像素值
// 像素值 = 原数值 × densityPixels
let padding: number = this.context.resourceManager
  .getNumber($r('app.float.padding').id);
// 假设 densityPixels = 3.25，输出: 52 (16 × 3.25)
```

---

## 颜色资源

### 资源文件格式

```json
// 路径: src/main/resources/base/element/color.json
{
  "color": [
    {
      "name": "primary",
      "value": "#36e27b"
    },
    {
      "name": "background",
      "value": "#112117"
    }
  ]
}
```

### 获取颜色值

```typescript
// 同步方式 - 通过ID（返回十进制颜色值）
let primaryColor: number = this.context.resourceManager
  .getColorSync($r('app.color.primary').id);

// 同步方式 - 通过名称
let bgColor: number = this.context.resourceManager
  .getColorByNameSync("background");

// 异步方式 - Promise
this.context.resourceManager.getColor($r('app.color.test').id)
  .then((value: number) => {
    console.info(`颜色值: ${value}`);
    // #FFFFFF 返回 4294967295 (十进制)
  });

// 异步方式 - 通过名称
this.context.resourceManager.getColorByName("test")
  .then((value: number) => {
    console.info(`颜色值: ${value}`);
  });
```

---

## RawFile 原始文件资源

rawfile 目录用于存放不需要编译的原始文件，如 JSON、TXT、音视频等。

### 目录结构

```
src/main/resources/
└── rawfile/
    ├── test.txt
    ├── config.json
    └── sub/
        └── data.json
```

### 获取 RawFile 内容

```typescript
// 同步方式
let content: Uint8Array = this.context.resourceManager
  .getRawFileContentSync("test.txt");

// 异步方式 - Promise
this.context.resourceManager.getRawFileContent("test.txt")
  .then((value: Uint8Array) => {
    // 转换为字符串
    let textDecoder = new util.TextDecoder('utf-8');
    let str = textDecoder.decode(value);
  });

// 异步方式 - Callback
this.context.resourceManager.getRawFileContent("test.txt", 
  (error, value: Uint8Array) => {
    if (error == null) {
      let rawFile = value;
    }
  });
```

### 获取 RawFile 文件列表

```typescript
// 同步方式 - 获取根目录文件列表
let fileList: Array<string> = this.context.resourceManager
  .getRawFileListSync("");
// 输出: ["test.txt", "config.json", "sub"]

// 获取子目录文件列表
let subList: Array<string> = this.context.resourceManager
  .getRawFileListSync("sub");
// 输出: ["data.json"]

// 异步方式
this.context.resourceManager.getRawFileList("")
  .then((value: Array<string>) => {
    console.info(`文件列表: ${JSON.stringify(value)}`);
  });
```

### 判断是否为目录

```typescript
// 判断是否为 rawfile 下的目录
let isDir: boolean = this.context.resourceManager.isRawDir("sub");
// 输出: true

let isFile: boolean = this.context.resourceManager.isRawDir("test.txt");
// 输出: false
```

### 获取 RawFile 文件描述符 (fd)

用于需要文件描述符的场景（如音视频播放）：

```typescript
import { resourceManager } from '@kit.LocalizationKit';

// 同步方式获取 fd
let rawFd: resourceManager.RawFileDescriptor = this.context.resourceManager
  .getRawFdSync("audio.mp3");

let fd = rawFd.fd;        // 文件描述符
let offset = rawFd.offset; // 文件偏移量
let length = rawFd.length; // 文件长度

// 使用完毕后必须关闭，避免资源泄露
this.context.resourceManager.closeRawFdSync("audio.mp3");

// 异步方式
this.context.resourceManager.getRawFd("audio.mp3")
  .then((value: resourceManager.RawFileDescriptor) => {
    let fd = value.fd;
    let offset = value.offset;
    let length = value.length;
    
    // 使用完毕后关闭
    this.context.resourceManager.closeRawFd("audio.mp3");
  });
```

---

## 设备配置信息

### 获取设备 Configuration

```typescript
import { resourceManager } from '@kit.LocalizationKit';

// 同步方式
let config: resourceManager.Configuration = this.context.resourceManager
  .getConfigurationSync();

let direction = config.direction;     // 屏幕方向
let locale = config.locale;           // 语言区域 (如 "zh-CN")
let deviceType = config.deviceType;   // 设备类型
let screenDensity = config.screenDensity; // 屏幕密度
let colorMode = config.colorMode;     // 颜色模式 (深色/浅色)

// 异步方式
this.context.resourceManager.getConfiguration()
  .then((value: resourceManager.Configuration) => {
    console.info(`语言: ${value.locale}`);
    console.info(`方向: ${value.direction}`);
  });
```

### 获取设备能力 DeviceCapability

```typescript
import { resourceManager } from '@kit.LocalizationKit';

// 同步方式
let capability: resourceManager.DeviceCapability = this.context.resourceManager
  .getDeviceCapabilitySync();

let screenDensity = capability.screenDensity; // 屏幕密度
let deviceType = capability.deviceType;       // 设备类型

// 异步方式
this.context.resourceManager.getDeviceCapability()
  .then((value: resourceManager.DeviceCapability) => {
    console.info(`屏幕密度: ${value.screenDensity}`);
    console.info(`设备类型: ${value.deviceType}`);
  });
```

---

## 差异化资源（Override）

用于在运行时获取不同配置的资源（如在浅色模式下获取深色资源）。

### 获取差异化资源管理器

```typescript
import { resourceManager } from '@kit.LocalizationKit';

let resMgr = this.context.resourceManager;

// 获取当前差异化配置
let overrideConfig = resMgr.getOverrideConfiguration();

// 修改配置为深色模式
overrideConfig.colorMode = resourceManager.ColorMode.DARK;

// 获取差异化资源管理器
let overrideResMgr = resMgr.getOverrideResourceManager(overrideConfig);

// 使用差异化资源管理器获取深色模式下的资源
let darkColor = overrideResMgr.getColorByNameSync("background");
```

### 更新差异化配置

```typescript
let resMgr = this.context.resourceManager;
let overrideConfig = resMgr.getOverrideConfiguration();

// 修改为横屏配置
overrideConfig.direction = resourceManager.Direction.DIRECTION_HORIZONTAL;

// 更新配置
resMgr.updateOverrideConfiguration(overrideConfig);
```

---

## 动态资源覆盖

运行时加载额外的资源路径，实现资源覆盖。

### 添加资源路径

```typescript
// 加载 HSP 包中的资源
let path = this.context.bundleCodeDir + "/library1-default-signed.hsp";

try {
  this.context.resourceManager.addResource(path);
} catch (error) {
  console.error(`addResource failed: ${error.message}`);
}
```

### 移除资源路径

```typescript
let path = this.context.bundleCodeDir + "/library1-default-signed.hsp";

try {
  this.context.resourceManager.removeResource(path);
} catch (error) {
  console.error(`removeResource failed: ${error.message}`);
}
```

> 注意：rawfile 和 resfile 目录不支持资源覆盖。

---

## 获取应用语言列表

```typescript
import { resourceManager } from '@kit.LocalizationKit';

// 仅获取应用资源语言列表
let appLocales: Array<string> = this.context.resourceManager.getLocales();
// 输出: ["zh-CN", "en-US", "ja-JP"]

// 获取应用资源和系统资源语言列表
let allLocales: Array<string> = this.context.resourceManager.getLocales(true);

// 获取系统资源语言列表
let sysLocales: Array<string> = resourceManager.getSysResourceManager().getLocales();
```

---

## Symbol 资源

获取 Symbol 字符的 Unicode 码：

```typescript
// 通过 ID
let symbolValue: number = this.context.resourceManager
  .getSymbol($r('sys.symbol.message').id);
// 输出: 983183 (十进制 Unicode 码)

// 通过名称
let symbolValue: number = this.context.resourceManager
  .getSymbolByName("message");
```

---

## 系统资源管理器

获取系统级资源：

```typescript
import { resourceManager } from '@kit.LocalizationKit';

try {
  let sysResMgr = resourceManager.getSysResourceManager();
  
  // 获取系统字符串资源
  sysResMgr.getStringValue($r('sys.string.ohos_lab_vibrate').id)
    .then((value: string) => {
      console.info(`系统资源: ${value}`);
    });
} catch (error) {
  console.error(`获取系统资源管理器失败: ${error.message}`);
}
```

---

## 废弃 API 说明

以下 API 从 API version 20 开始废弃，建议使用替代方案：

| 废弃 API | 替代方案 | 废弃版本 |
|---------|---------|---------|
| `getStringSync(resource)` | `getStringByNameSync()` 或 `getStringSync(resId)` | API 20 |
| `getStringValue(resource)` | `getStringByName()` 或 `getStringValue(resId)` | API 20 |
| `getStringArrayValueSync(resource)` | `getStringArrayByNameSync()` 或 `getStringArrayValueSync(resId)` | API 20 |
| `getMediaContentSync(resource)` | `getMediaByNameSync()` 或 `getMediaContentSync(resId)` | API 20 |
| `getMediaContentBase64Sync(resource)` | `getMediaBase64ByNameSync()` 或 `getMediaContentBase64Sync(resId)` | API 20 |
| `getDrawableDescriptor(resource)` | `getDrawableDescriptorByName()` 或 `getDrawableDescriptor(resId)` | API 20 |
| `getPluralStringValue()` | `getIntPluralStringValueSync()` | API 18 |
| `getPluralStringByName()` | `getIntPluralStringByNameSync()` | API 18 |
| `getPluralString()` | `getIntPluralStringValueSync()` | API 9 |
| `getBoolean(resource)` | `getBooleanByName()` 或 `getBoolean(resId)` | API 20 |
| `getNumber(resource)` | `getNumberByName()` 或 `getNumber(resId)` | API 20 |
| `getColorSync(resource)` | `getColorByNameSync()` 或 `getColorSync(resId)` | API 20 |
| `getColor(resource)` | `getColorByName()` 或 `getColor(resId)` | API 20 |
| `getSymbol(resource)` | `getSymbolByName()` 或 `getSymbol(resId)` | API 20 |
| `getRawFile()` | `getRawFileContent()` | API 9 |
| `getRawFileDescriptor()` | `getRawFd()` | API 9 |
| `closeRawFileDescriptor()` | `closeRawFd()` | API 9 |
| `getSystemResourceManager()` | `getSysResourceManager()` | API 20 |

**推荐做法**：优先使用 `ByName` 系列方法或直接传入 `resId`，避免使用 `Resource` 对象作为参数。

---

## 废弃 API 详细说明

本节详细介绍已废弃的 API 及其用法，供维护旧代码参考。

### 单复数字符串废弃 API

> **说明**：中文环境下，字符串不区分单复数；其他语言环境下，字符串区分单复数，具体规则参考[语言单复数规则](https://unicode.org/cldr/charts/latest/supplemental/language_plural_rules.html)。

#### getPluralStringValue (通过资源ID) - Promise

**支持设备**: Phone / PC / 2in1 / Tablet / TV / Wearable

从 API version 9 开始支持，从 API version 18 开始废弃，建议使用 `getIntPluralStringValueSync` 替代。

```typescript
getPluralStringValue(resId: number, num: number): Promise<string>
```

**参数**：

| 参数名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| resId | number | 是 | 资源ID值 |
| num | number | 是 | 数量值，根据当前语言的复数规则获取对应的字符串 |

**返回值**：`Promise<string>` - 资源ID值对应的指定数量的单复数字符串

**错误码**：401, 9001001, 9001002, 9001006

**示例**：

```typescript
import { BusinessError } from '@kit.BasicServicesKit';

// 根据语言单复数规则，参数num取值为1，英文环境下对应单复数类别为one
this.context.resourceManager.getPluralStringValue($r("app.plural.test").id, 1)
  .then((value: string) => {
    console.info(`getPluralStringValue, result: ${value}`);
    // 英文环境输出: getPluralStringValue, result: 1 apple
  })
  .catch((error: BusinessError) => {
    console.error(`promise getPluralStringValue failed, error code: ${error.code}, message: ${error.message}.`);
  });
```

#### getPluralStringValue (通过Resource对象) - Callback

**支持设备**: Phone / PC / 2in1 / Tablet / TV / Wearable

从 API version 9 开始支持，从 API version 18 开始废弃，建议使用 `getIntPluralStringValueSync` 替代。

**模型约束**：此接口仅可在 Stage 模型下使用。

```typescript
getPluralStringValue(resource: Resource, num: number, callback: AsyncCallback<string>): void
```

**参数**：

| 参数名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| resource | Resource | 是 | 资源信息 |
| num | number | 是 | 数量值 |
| callback | AsyncCallback\<string\> | 是 | 回调函数 |

**示例**：

```typescript
import { resourceManager } from '@kit.LocalizationKit';
import { BusinessError } from '@kit.BasicServicesKit';

let resource: resourceManager.Resource = {
  bundleName: "com.example.myapplication",
  moduleName: "entry",
  id: $r('app.plural.test').id
};

this.context.resourceManager.getPluralStringValue(resource, 1,
  (error: BusinessError, value: string) => {
    if (error != null) {
      console.error(`callback getPluralStringValue failed, error code: ${error.code}, message: ${error.message}.`);
    } else {
      console.info(`getPluralStringValue, result: ${value}`);
      // 英文环境输出: getPluralStringValue, result: 1 apple
    }
  });
```

#### getPluralStringValue (通过Resource对象) - Promise

**支持设备**: Phone / PC / 2in1 / Tablet / TV / Wearable

从 API version 9 开始支持，从 API version 18 开始废弃，建议使用 `getIntPluralStringValueSync` 替代。

**模型约束**：此接口仅可在 Stage 模型下使用。

```typescript
getPluralStringValue(resource: Resource, num: number): Promise<string>
```

**示例**：

```typescript
import { resourceManager } from '@kit.LocalizationKit';
import { BusinessError } from '@kit.BasicServicesKit';

let resource: resourceManager.Resource = {
  bundleName: "com.example.myapplication",
  moduleName: "entry",
  id: $r('app.plural.test').id
};

this.context.resourceManager.getPluralStringValue(resource, 1)
  .then((value: string) => {
    console.info(`getPluralStringValue, result: ${value}`);
    // 英文环境输出: getPluralStringValue, result: 1 apple
  })
  .catch((error: BusinessError) => {
    console.error(`promise getPluralStringValue failed, error code: ${error.code}, message: ${error.message}.`);
  });
```

#### getPluralStringByName - Callback

**支持设备**: Phone / PC / 2in1 / Tablet / TV / Wearable

从 API version 9 开始支持，从 API version 18 开始废弃，建议使用 `getIntPluralStringByNameSync` 替代。

```typescript
getPluralStringByName(resName: string, num: number, callback: AsyncCallback<string>): void
```

**参数**：

| 参数名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| resName | string | 是 | 资源名称 |
| num | number | 是 | 数量值 |
| callback | AsyncCallback\<string\> | 是 | 回调函数 |

**错误码**：401, 9001003, 9001004, 9001006

**示例**：

```typescript
import { BusinessError } from '@kit.BasicServicesKit';

this.context.resourceManager.getPluralStringByName("test", 1, (error: BusinessError, value: string) => {
  if (error != null) {
    console.error(`callback getPluralStringByName failed, error code: ${error.code}, message: ${error.message}.`);
  } else {
    console.info(`getPluralStringByName, result: ${value}`);
    // 英文环境输出: getPluralStringByName, result: 1 apple
  }
});
```

#### getPluralStringByName - Promise

**支持设备**: Phone / PC / 2in1 / Tablet / TV / Wearable

从 API version 9 开始支持，从 API version 18 开始废弃，建议使用 `getIntPluralStringByNameSync` 替代。

```typescript
getPluralStringByName(resName: string, num: number): Promise<string>
```

**示例**：

```typescript
import { BusinessError } from '@kit.BasicServicesKit';

this.context.resourceManager.getPluralStringByName("test", 1)
  .then((value: string) => {
    console.info(`getPluralStringByName, result: ${value}`);
    // 英文环境输出: getPluralStringByName, result: 1 apple
  })
  .catch((error: BusinessError) => {
    console.error(`promise getPluralStringByName failed, error code: ${error.code}, message: ${error.message}.`);
  });
```

#### getPluralString (早期废弃)

**支持设备**: Phone / PC / 2in1 / Tablet / TV / Wearable

从 API version 6 开始支持，从 API version 9 开始废弃，建议使用 `getIntPluralStringValueSync` 替代。

```typescript
// Promise 方式
getPluralString(resId: number, num: number): Promise<string>

// Callback 方式
getPluralString(resId: number, num: number, callback: AsyncCallback<string>): void
```

**示例**：

```typescript
import { BusinessError } from '@kit.BasicServicesKit';

// Promise 方式
resourceManager.getResourceManager((error, mgr) => {
  mgr.getPluralString($r("app.plural.test").id, 1)
    .then((value: string) => {
      let str = value;
    })
    .catch((error: BusinessError) => {
      console.error("getPluralString promise error is " + error);
    });
});

// Callback 方式
resourceManager.getResourceManager((error, mgr) => {
  mgr.getPluralString($r("app.plural.test").id, 1, (error: Error, value: string) => {
    if (error != null) {
      console.error("error is " + error);
    } else {
      let str = value;
    }
  });
});
```

---

### 布尔值废弃 API

#### getBoolean (通过Resource对象)

**支持设备**: Phone / PC / 2in1 / Tablet / TV / Wearable

从 API version 9 开始支持，从 API version 20 开始废弃，建议使用 `getBooleanByName` 或 `getBoolean(resId)` 替代。

**模型约束**：此接口仅可在 Stage 模型下使用。

```typescript
getBoolean(resource: Resource): boolean
```

**参数**：

| 参数名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| resource | Resource | 是 | 资源信息 |

**返回值**：`boolean` - resource对象对应的布尔值

**错误码**：401, 9001001, 9001002, 9001006

**示例**：

```typescript
import { resourceManager } from '@kit.LocalizationKit';
import { BusinessError } from '@kit.BasicServicesKit';

let resource: resourceManager.Resource = {
  bundleName: "com.example.myapplication",
  moduleName: "entry",
  id: $r('app.boolean.boolean_test').id
};

try {
  let boolTest = this.context.resourceManager.getBoolean(resource);
  console.info(`getBoolean, result: ${boolTest}`);
  // 输出: getBoolean, result: true
} catch (error) {
  let code = (error as BusinessError).code;
  let message = (error as BusinessError).message;
  console.error(`getBoolean failed, error code: ${code}, message: ${message}.`);
}
```

---

### 数值废弃 API

#### getNumber (通过Resource对象)

**支持设备**: Phone / PC / 2in1 / Tablet / TV / Wearable

从 API version 9 开始支持，从 API version 20 开始废弃，建议使用 `getNumberByName` 或 `getNumber(resId)` 替代。

**模型约束**：此接口仅可在 Stage 模型下使用。

```typescript
getNumber(resource: Resource): number
```

**参数**：

| 参数名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| resource | Resource | 是 | 资源信息 |

**返回值**：`number` - resource对象对应的数值。integer对应原数值，float不带单位时对应原数值，带"vp","fp"单位时对应px值。

**错误码**：401, 9001001, 9001002, 9001006

**示例**：

```typescript
import { resourceManager } from '@kit.LocalizationKit';
import { BusinessError } from '@kit.BasicServicesKit';

let resource: resourceManager.Resource = {
  bundleName: "com.example.myapplication",
  moduleName: "entry",
  id: $r('app.integer.integer_test').id
};

try {
  let intValue = this.context.resourceManager.getNumber(resource);
  console.info(`getNumber, int value: ${intValue}`);
  // 输出: getNumber, int value: 100
} catch (error) {
  let code = (error as BusinessError).code;
  let message = (error as BusinessError).message;
  console.error(`getNumber failed, error code: ${code}, message: ${message}.`);
}
```

---

### 颜色废弃 API

#### getColorSync (通过Resource对象)

**支持设备**: Phone / PC / 2in1 / Tablet / TV / Wearable

从 API version 10 开始支持，从 API version 20 开始废弃，建议使用 `getColorByNameSync` 或 `getColorSync(resId)` 替代。

**模型约束**：此接口仅可在 Stage 模型下使用。

```typescript
getColorSync(resource: Resource): number
```

**返回值**：`number` - resource对象对应的颜色值（十进制）

**示例**：

```typescript
import { resourceManager } from '@kit.LocalizationKit';
import { BusinessError } from '@kit.BasicServicesKit';

let resource: resourceManager.Resource = {
  bundleName: "com.example.myapplication",
  moduleName: "entry",
  id: $r('app.color.test').id
};

try {
  let colorValue = this.context.resourceManager.getColorSync(resource);
  console.info(`getColorSync, result: ${colorValue}`);
  // #FFFFFF 输出: getColorSync, result: 4294967295
} catch (error) {
  let code = (error as BusinessError).code;
  let message = (error as BusinessError).message;
  console.error(`getColorSync failed, error code: ${code}, message: ${message}.`);
}
```

#### getColor (通过Resource对象) - Callback

**支持设备**: Phone / PC / 2in1 / Tablet / TV / Wearable

从 API version 10 开始支持，从 API version 20 开始废弃，建议使用 `getColorByName` 或 `getColor(resId)` 替代。

**模型约束**：此接口仅可在 Stage 模型下使用。

```typescript
getColor(resource: Resource, callback: AsyncCallback<number>): void
```

**示例**：

```typescript
import { resourceManager } from '@kit.LocalizationKit';
import { BusinessError } from '@kit.BasicServicesKit';

let resource: resourceManager.Resource = {
  bundleName: "com.example.myapplication",
  moduleName: "entry",
  id: $r('app.color.test').id
};

this.context.resourceManager.getColor(resource, (error: BusinessError, value: number) => {
  if (error != null) {
    console.error(`callback getColor failed, error code: ${error.code}, message: ${error.message}.`);
  } else {
    console.info(`getColor, result: ${value}`);
    // 输出: getColor, result: 4294967295
  }
});
```

#### getColor (通过Resource对象) - Promise

**支持设备**: Phone / PC / 2in1 / Tablet / TV / Wearable

从 API version 10 开始支持，从 API version 20 开始废弃，建议使用 `getColorByName` 或 `getColor(resId)` 替代。

**模型约束**：此接口仅可在 Stage 模型下使用。

```typescript
getColor(resource: Resource): Promise<number>
```

**示例**：

```typescript
import { resourceManager } from '@kit.LocalizationKit';
import { BusinessError } from '@kit.BasicServicesKit';

let resource: resourceManager.Resource = {
  bundleName: "com.example.myapplication",
  moduleName: "entry",
  id: $r('app.color.test').id
};

this.context.resourceManager.getColor(resource)
  .then((value: number) => {
    console.info(`getColor, result: ${value}`);
    // 输出: getColor, result: 4294967295
  })
  .catch((error: BusinessError) => {
    console.error(`promise getColor failed, error code: ${error.code}, message: ${error.message}.`);
  });
```

---

### Symbol 废弃 API

#### getSymbol (通过Resource对象)

**支持设备**: Phone / PC / 2in1 / Tablet / TV / Wearable

从 API version 11 开始支持，从 API version 20 开始废弃，建议使用 `getSymbolByName` 或 `getSymbol(resId)` 替代。

**模型约束**：此接口仅可在 Stage 模型下使用。

```typescript
getSymbol(resource: Resource): number
```

**返回值**：`number` - resource对象对应的Symbol字符Unicode码（十进制）

**示例**：

```typescript
import { resourceManager } from '@kit.LocalizationKit';
import { BusinessError } from '@kit.BasicServicesKit';

let resource: resourceManager.Resource = {
  bundleName: "com.example.myapplication",
  moduleName: "entry",
  id: $r('sys.symbol.message').id
};

try {
  let symbolValue = this.context.resourceManager.getSymbol(resource);
  console.info(`getSymbol, result: ${symbolValue}`);
  // 输出: getSymbol, result: 983183
} catch (error) {
  let code = (error as BusinessError).code;
  let message = (error as BusinessError).message;
  console.error(`getSymbol failed, error code: ${code}, message: ${message}.`);
}
```

---

### RawFile 废弃 API

#### getRawFile

**支持设备**: Phone / PC / 2in1 / Tablet / TV / Wearable

从 API version 8 开始支持，从 API version 9 开始废弃，建议使用 `getRawFileContent` 替代。

```typescript
// Promise 方式
getRawFile(path: string): Promise<Uint8Array>

// Callback 方式
getRawFile(path: string, callback: AsyncCallback<Uint8Array>): void
```

**示例**：

```typescript
import { BusinessError } from '@kit.BasicServicesKit';

// Promise 方式
resourceManager.getResourceManager((error, mgr) => {
  mgr.getRawFile("test.txt")
    .then((value: Uint8Array) => {
      let rawFile = value;
    })
    .catch((error: BusinessError) => {
      console.error("getRawFile promise error is " + error);
    });
});

// Callback 方式
resourceManager.getResourceManager((error, mgr) => {
  mgr.getRawFile("test.txt", (error: Error, value: Uint8Array) => {
    if (error != null) {
      console.error("error is " + error);
    } else {
      let rawFile = value;
    }
  });
});
```

#### getRawFileDescriptor

**支持设备**: Phone / PC / 2in1 / Tablet / TV / Wearable

从 API version 8 开始支持，从 API version 9 开始废弃，建议使用 `getRawFd` 替代。

```typescript
// Promise 方式
getRawFileDescriptor(path: string): Promise<RawFileDescriptor>

// Callback 方式
getRawFileDescriptor(path: string, callback: AsyncCallback<RawFileDescriptor>): void
```

**示例**：

```typescript
import { resourceManager } from '@kit.LocalizationKit';
import { BusinessError } from '@kit.BasicServicesKit';

// Promise 方式
resourceManager.getResourceManager((error, mgr) => {
  mgr.getRawFileDescriptor("test.txt")
    .then((value: resourceManager.RawFileDescriptor) => {
      let fd = value.fd;
      let offset = value.offset;
      let length = value.length;
    })
    .catch((error: BusinessError) => {
      console.error("getRawFileDescriptor promise error is " + error);
    });
});

// Callback 方式
resourceManager.getResourceManager((error, mgr) => {
  mgr.getRawFileDescriptor("test.txt", (error: Error, value: resourceManager.RawFileDescriptor) => {
    if (error != null) {
      console.error("error is " + error);
    } else {
      let fd = value.fd;
      let offset = value.offset;
      let length = value.length;
    }
  });
});
```

#### closeRawFileDescriptor

**支持设备**: Phone / PC / 2in1 / Tablet / TV / Wearable

从 API version 8 开始支持，从 API version 9 开始废弃，建议使用 `closeRawFd` 替代。

```typescript
// Promise 方式
closeRawFileDescriptor(path: string): Promise<void>

// Callback 方式
closeRawFileDescriptor(path: string, callback: AsyncCallback<void>): void
```

**示例**：

```typescript
import { resourceManager } from '@kit.LocalizationKit';

// Promise 方式
resourceManager.getResourceManager((error, mgr) => {
  mgr.closeRawFileDescriptor("test.txt");
});

// Callback 方式
resourceManager.getResourceManager((error, mgr) => {
  mgr.closeRawFileDescriptor("test.txt", (error: Error) => {
    if (error != null) {
      console.error("error is " + error);
    }
  });
});
```

---

### 系统资源管理器废弃 API

#### getSystemResourceManager

**支持设备**: Phone / PC / 2in1 / Tablet / TV / Wearable

从 API version 10 开始支持，从 API version 20 开始废弃，建议使用 `resourceManager.getSysResourceManager` 替代。

```typescript
resourceManager.getSystemResourceManager(): ResourceManager
```

> **说明**：当前接口获取到的系统资源管理 ResourceManager 对象中的 Configuration 为默认值：
> `{"locale": "", "direction": -1, "deviceType": -1, "screenDensity": 0, "colorMode": 1, "mcc": 0, "mnc": 0}`

**错误码**：9001009 - 访问系统资源失败

**示例**：

```typescript
import { resourceManager } from '@kit.LocalizationKit';
import { BusinessError } from '@kit.BasicServicesKit';

try {
  let systemResourceManager = resourceManager.getSystemResourceManager();
  systemResourceManager.getStringValue($r('sys.string.ohos_lab_vibrate').id)
    .then((value: string) => {
      let str = value;
    })
    .catch((error: BusinessError) => {
      console.error("systemResourceManager getStringValue promise error is " + error);
    });
} catch (error) {
  let code = (error as BusinessError).code;
  let message = (error as BusinessError).message;
  console.error(`getSystemResourceManager failed, error code: ${code}, message: ${message}.`);
}
```

---

### 废弃的 AsyncCallback 类型

从 API version 6 开始支持，从 API version 9 开始废弃，建议使用标准的 `AsyncCallback` 替代。

```typescript
// 废弃的类型定义
(err: Error, data: T): void
```

---

## 错误码说明

| 错误码 | 说明 |
|--------|------|
| 401 | 输入参数无效（类型错误或验证失败） |
| 9001001 | 无效的资源ID |
| 9001002 | 根据资源ID未找到匹配资源 |
| 9001003 | 无效的资源名称 |
| 9001004 | 根据资源名称未找到匹配资源 |
| 9001005 | 无效的相对路径（rawfile 路径错误） |
| 9001006 | 资源循环引用 |
| 9001007 | 根据资源ID格式化资源失败 |
| 9001008 | 根据资源名称格式化资源失败 |
| 9001009 | 访问系统资源失败 |
| 9001010 | 无效的覆盖路径（overlay path） |

---

## 最佳实践

### 1. 优先使用同步方法

对于简单的资源获取，同步方法更简洁：

```typescript
// 推荐
let str = this.context.resourceManager.getStringByNameSync("app_name");

// 仅在需要异步处理时使用
this.context.resourceManager.getStringByName("app_name")
  .then(value => { /* ... */ });
```

### 2. 使用资源名称而非ID

资源名称更易读，且跨 HAP/HSP 包时性能更好：

```typescript
// 推荐
let str = this.context.resourceManager.getStringByNameSync("app_name");

// 不推荐（需要先获取ID）
let str = this.context.resourceManager.getStringSync($r('app.string.app_name').id);
```

### 3. 错误处理

始终包装在 try-catch 中：

```typescript
import { BusinessError } from '@kit.BasicServicesKit';

try {
  let str = this.context.resourceManager.getStringByNameSync("test");
} catch (error) {
  let code = (error as BusinessError).code;
  let message = (error as BusinessError).message;
  console.error(`获取资源失败, 错误码: ${code}, 信息: ${message}`);
}
```

### 4. 在组件中使用

```typescript
@Entry
@Component
struct MyPage {
  @State title: string = ''
  
  aboutToAppear() {
    try {
      this.title = getContext(this).resourceManager.getStringByNameSync("page_title");
    } catch (e) {
      this.title = "默认标题";
    }
  }
  
  build() {
    Column() {
      Text(this.title)
      // 或直接使用 $r
      Text($r('app.string.page_title'))
    }
  }
}
```

---

## 资源文件目录结构

```
src/main/resources/
├── base/                    # 默认资源
│   ├── element/
│   │   ├── string.json      # 字符串
│   │   ├── strarray.json    # 字符串数组
│   │   ├── plural.json      # 单复数字符串
│   │   ├── boolean.json     # 布尔值
│   │   ├── integer.json     # 整数
│   │   ├── float.json       # 浮点数
│   │   └── color.json       # 颜色
│   ├── media/               # 媒体资源
│   │   ├── icon.png
│   │   └── background.jpg
│   └── profile/             # 配置文件
├── zh_CN/                   # 中文资源
│   └── element/
│       └── string.json
├── en_US/                   # 英文资源
│   └── element/
│       └── string.json
└── dark/                    # 深色模式资源
    └── element/
        └── color.json
```

---

## 附录：示例资源文件内容

### 字符串资源 (string.json)

```json
// 路径: src/main/resources/base/element/string.json
{
  "string": [
    {
      "name": "test",
      "value": "I'm a test string resource."
    }
  ]
}

// 带格式化参数的字符串
{
  "string": [
    {
      "name": "test",
      "value": "I'm a %1$s, format int: %2$d, format float: %3$f."
    }
  ]
}
```

### 字符串数组资源 (strarray.json)

```json
// 路径: src/main/resources/base/element/strarray.json
{
  "strarray": [
    {
      "name": "test",
      "value": [
        {
          "value": "I'm one of the array's values."
        }
      ]
    }
  ]
}
```

### 单复数字符串资源 (plural.json)

```json
// 路径: src/main/resources/base/element/plural.json
// 基础单复数
{
  "plural": [
    {
      "name": "test",
      "value": [
        {
          "quantity": "one",
          "value": "%d apple"
        },
        {
          "quantity": "other",
          "value": "%d apples"
        }
      ]
    }
  ]
}

// 带多个格式化参数的单复数
{
  "plural": [
    {
      "name": "format_test",
      "value": [
        {
          "quantity": "one",
          "value": "There is %d apple in the %s, the total amount is %f kg."
        },
        {
          "quantity": "other",
          "value": "There are %d apples in the %s, the total amount is %f kg."
        }
      ]
    }
  ]
}
```

### 布尔值资源 (boolean.json)

```json
// 路径: src/main/resources/base/element/boolean.json
{
  "boolean": [
    {
      "name": "boolean_test",
      "value": true
    }
  ]
}
```

### 数值资源 (integer.json / float.json)

```json
// 路径: src/main/resources/base/element/integer.json
{
  "integer": [
    {
      "name": "integer_test",
      "value": 100
    }
  ]
}

// 路径: src/main/resources/base/element/float.json
{
  "float": [
    {
      "name": "float_test",
      "value": "30.6vp"
    }
  ]
}
```

### 颜色资源 (color.json)

```json
// 路径: src/main/resources/base/element/color.json
{
  "color": [
    {
      "name": "test",
      "value": "#FFFFFF"
    }
  ]
}
```

---

*文档创建时间: 2025-12-22*
*最后更新: 2025-12-22*
*基于 HarmonyOS API version 11+ (包含 API 18/20 废弃说明)*
