# HarmonyOS 一镜到底动效学习指南

## 概述

一镜到底动效是页面切换时对相同或相似的两个元素做的一种位置、大小等属性匹配的过渡动画效果。它能够：
- 提升用户操作任务的效率
- 增强视觉的流畅感
- 增强动效的品质感

## 实现原理

### 场景分类

根据场景，一镜到底动效分为两类：

| 类型 | 说明 | 示例 |
|------|------|------|
| **共享元素** | 转场前后持续存在的界面元素，增强转场的连续感 | 搜索框、头像、图片 |
| **共享容器** | 一组元素在过渡时包含明确的边界，通过容器属性补间过渡 | 卡片展开、列表展开 |

### 实现方式对比

| 方式 | 特点 | 适用场景 |
|------|------|----------|
| **NodeController 节点迁移** | 将组件从一个容器迁移到另一个容器 | 新建对象开销大的场景（如视频直播组件） |
| **geometryTransition()** | 系统自动为绑定同一id的组件添加过渡效果 | 创建新节点开销小的场景 |
| **Navigation 自定义动画** | 通过 customNavContentTransition 实现 | 页面切换转场（标题页和详情页） |

## 方式一：geometryTransition() 共享元素转场

### 基本用法

对需要添加一镜到底动效的两个组件使用 `geometryTransition()` 接口绑定同一 id。

```typescript
// 列表页 - 小图
Image($r('app.media.fish_image'))
  .width(56)
  .height(56)
  .geometryTransition('fish_image_1', { follow: true })

// 详情页 - 大图
Image($r('app.media.fish_image'))
  .width('100%')
  .height(400)
  .geometryTransition('fish_image_1')
```

### 配合 animateTo 使用

```typescript
// 点击触发转场
onCardClicked(): void {
  this.getUIContext()?.animateTo({
    duration: 350,
    curve: Curve.Friction
  }, () => {
    this.isDetailShow = true
  })
}
```

### 配合 bindContentCover 使用

```typescript
Column() {
  // 列表内容
}
.bindContentCover(this.isDetailShow, this.DetailContentBuilder(), {
  modalTransition: ModalTransition.NONE  // 禁用默认转场，让 geometryTransition 控制
})
```

## 方式二：NodeController 节点迁移

### 适用场景
- 视频播放组件
- 直播组件
- 其他新建对象开销大的场景

### 实现步骤

1. **创建 NodeController 类**

```typescript
export class MyNodeController extends NodeController {
  private rootNode: BuilderNode<[Params]> | null = null
  private wrapBuilder: WrappedBuilder<[Params]> = wrapBuilder(MyBuilder)
  private isExpand: boolean = false

  constructor(isExpand: boolean) {
    super()
    this.isExpand = isExpand
  }

  makeNode(uiContext: UIContext): FrameNode | null {
    if (this.rootNode === null) {
      this.rootNode = new BuilderNode(uiContext)
      this.rootNode.build(this.wrapBuilder, { isExpand: this.isExpand })
    }
    return this.rootNode.getFrameNode()
  }

  update(isExpand: boolean) {
    if (this.rootNode !== null) {
      this.rootNode.update({ isExpand })
    }
  }
}
```

2. **使用 NodeContainer 占位**

```typescript
// 折叠态
NodeContainer(this.nodeController1)

// 展开态
NodeContainer(this.nodeController2)
```

3. **触发节点迁移**

```typescript
// 迁移节点并触发动画
this.nodeController1 = undefined
this.nodeController2.update(true)
```

## 方式三：Navigation 自定义动画转场

### 适用场景
- 页面间切换转场
- 卡片展开到详情页
- 列表项展开到详情页

### 实现步骤

1. **创建自定义转场工具类**

```typescript
class CustomNavigationUtils {
  private static customTransitionMap: Map<string, CustomTransition> = new Map()

  static registerNavParam(pageId: string, timeout: number, 
    transition: (proxy: NavigationTransitionProxy) => void) {
    this.customTransitionMap.set(pageId, { timeout, transition })
  }

  static unRegisterNavParam(pageId: string) {
    this.customTransitionMap.delete(pageId)
  }
}
```

2. **实现转场协议对象**

```typescript
interface NavigationAnimatedTransition {
  timeout: number  // 转场结束超时时间，默认1000ms
  transition: (proxy: NavigationTransitionProxy) => void  // 自定义转场动画方法
  onTransitionEnd?: () => void  // 转场结束回调
}
```

3. **调用 customNavContentTransition**

```typescript
Navigation(this.pageInfos) {
  // 页面内容
}
.customNavContentTransition((from, to, operation) => {
  // 返回转场协议对象，返回 undefined 则使用系统默认转场
  return this.getCustomTransition(from, to, operation)
})
```

## 实战案例

### 案例1：图片查看大图

```typescript
// 首页 - 九宫格图片
Grid() {
  ForEach(this.data, (item: number) => {
    GridItem() {
      Image($r(`app.media.img_${item}`))
        .geometryTransition('app.media.img_' + item.toString())
        .transition(TransitionEffect.opacity(0.99))
        .onClick(() => {
          this.onItemClick(item)
        })
    }
  })
}

// 点击事件
onItemClick(index: number): void {
  this.clickedIndex = index
  this.getUIContext().animateTo({
    duration: 250,
    curve: Curve.EaseIn,
  }, () => {
    this.pageInfo.pushPath({ name: 'DetailPage', param: param }, false)
  })
}
```

### 案例2：搜索框展开

```typescript
// 首页搜索框
Search({ placeholder: 'Search' })
  .geometryTransition('SEARCH_TRANSITION_ID', { follow: true })
  .onTouch((event: TouchEvent) => {
    if (event.type === TouchType.Up) {
      this.showSearchPage()
    }
  })

// 搜索页搜索框
Search({ placeholder: 'Search' })
  .geometryTransition('SEARCH_TRANSITION_ID', { follow: true })

// 转场动画
private showSearchPage(): void {
  this.getUIContext().animateTo({
    curve: curves.interpolatingSpring(0, 1, 342, 38)
  }, () => {
    this.pageInfos.pushPath({ name: 'SearchPage' }, false)
  })
}
```

### 案例3：列表展开

```typescript
// 列表项
Column() {
  // 列表内容
}
.geometryTransition(this.indexValue, { follow: true })
.onClick(() => {
  this.onButtonClicked?.(this.indexValue)
})

// 详情页
Column() {
  // 详情内容
}
.geometryTransition(this.param.geometryId)

// 返回动画
.onBackPressed(() => {
  this.getUIContext().animateTo({ 
    curve: curves.interpolatingSpring(0, 1, 342, 38) 
  }, () => {
    this.pageInfos.pop(false)
  })
  return true
})
```

## 注意事项

1. **API 版本要求**
   - geometryTransition 需要 API 20+ (HarmonyOS 6.0.0+)
   - 使用前请确认项目的 targetSdkVersion

2. **动画曲线选择**
   - `Curve.Friction` - 摩擦曲线，适合自然过渡
   - `Curve.EaseIn` / `Curve.EaseOut` - 缓入缓出
   - `curves.interpolatingSpring(0, 1, 342, 38)` - 弹簧曲线，更有弹性

3. **禁用默认转场**
   - 使用 `bindContentCover` 时设置 `modalTransition: ModalTransition.NONE`
   - 使用 `pushPath` 时设置第二个参数为 `false`

4. **transition 属性配合**
   - 建议添加 `.transition(TransitionEffect.opacity(0.99))` 或 `.transition(TransitionEffect.OPACITY)`

5. **性能优化**
   - 对于视频等重量级组件，优先使用 NodeController 节点迁移
   - 对于简单图片/文本，使用 geometryTransition 更简洁

## 常见问题

### Q: geometryTransition 不生效？
A: 检查以下几点：
- 两个组件的 id 是否完全一致
- 是否在 animateTo 闭包内触发状态变化
- API 版本是否满足要求
- 是否禁用了默认转场动画

### Q: 动画过程中图片消失？
A: 可能是 geometryTransition 的 id 冲突或者组件生命周期问题，尝试：
- 确保 id 唯一
- 添加 `.alt()` 备用图片
- 检查条件渲染逻辑

### Q: 如何实现返回时的一镜到底？
A: 在 `onBackPressed` 中使用 animateTo 包裹返回逻辑：
```typescript
.onBackPressed(() => {
  this.getUIContext().animateTo({
    duration: 350,
    curve: Curve.Friction
  }, () => {
    this.pageInfos.pop(false)
  })
  return true
})
```

## 参考资源

- [HarmonyOS 官方文档 - 一镜到底动效](https://developer.huawei.com/consumer/cn/doc/)
- [ArkUI 组件参考 - geometryTransition](https://developer.huawei.com/consumer/cn/doc/)
- [Navigation 自定义转场动画](https://developer.huawei.com/consumer/cn/doc/)


---

## 附录：华为主题引擎一镜到底动效

> 注意：以下内容是华为主题引擎的一镜到底动效，用于锁屏/AOD/桌面之间的切换动画，与上文的 ArkUI 应用开发中的 geometryTransition 共享元素转场是不同的技术方案。

### 概述

华为主题引擎的一镜到底动效提供了一系列图片旋转、透明度设置和缩放设置的组合动效，实现以下5个变化过程：
- 锁屏 → AOD
- 锁屏 → 桌面
- AOD → 桌面
- AOD → 锁屏
- 桌面 → AOD

### 使用限制

- 一镜到底功能为独立模块，在锁屏和桌面上均不可和其他动效共同使用
- 手机系统 EMUI 11.0.0.165 及以上版本
- 手机系统 HarmonyOS 2.0 版本
- 华为主题 APP 12.0.14.300 及以上版本
- 暂不支持折叠屏、平板等部分机型

### 主题包结构

制作一镜到底动效，必须在手机大主题包或小主题包中新增以下内容：

```
主题包/
├── com.huawei.aod/           # AOD资源包
├── wallpaper/
│   ├── manifest.xml          # 启动一镜到底动效
│   ├── home_wallpaper_X.jpg  # 桌面壁纸
│   └── unlock_wallpaper_X.jpg # 锁屏壁纸
└── unlock/lockscreen/
    ├── one_take.xml          # 一镜到底动效脚本
    └── [图片资源]
```

### description.xml 配置

必须在 description.xml 中添加 `HWThemeEngine`：

```xml
<?xml version="1.0" encoding="UTF-8"?>
<HwTheme>
  <title>video_0402</title>
  <title-cn>无声1</title-cn>
  <author>author_name</author>
  <designer>designer_name</designer>
  <screen>FHD</screen>
  <version>10.0.0</version>
  <font>Default</font>
  <font-cn>默认</font-cn>
  <wallpaper>HWThemeEngine</wallpaper>
  <briefinfo>请在这里输入对主题的描述</briefinfo>
</HwTheme>
```

### wallpaper/manifest.xml

固定内容如下：

```xml
<?xml version="1.0" encoding="utf-8"?>
<CommonWallpaper version="1" frameRate="30" screenWidth="1080"></CommonWallpaper>
```

### one_take.xml 脚本规范

#### 基本结构

```xml
<OneShot width="1080" height="1920">
  <!-- 资源声明 -->
  <Res>
    <Image src="desk_bg.png" id="deskBg" />
    <Image src="circle.png" id="circle" />
  </Res>
  
  <!-- AOD状态 -->
  <Aod>
    <Item resId="deskBg" x="0" y="0" alpha="0" />
    <Item resId="circle" alpha="0" x="-255" y="418" scaleX="0.55" scaleY="0.55" rotationZ="-105"/>
  </Aod>
  
  <!-- 锁屏状态 -->
  <Lock>
    <Item resId="deskBg" alpha="1.0" x="0" y="0"/>
    <Item resId="circle" alpha="1.0" x="-390" y="106" scaleX="1.0" scaleY="1.0" rotationZ="0"/>
  </Lock>
  
  <!-- 桌面状态 -->
  <Launcher>
    <Item resId="deskBg" alpha="0.0" x="0" y="0"/>
    <Item resId="circle" alpha="0.0" x="-444" y="238" scaleX="2" scaleY="2" rotationZ="50"/>
  </Launcher>
  
  <!-- 动画过程 -->
  <Aod2Lock>...</Aod2Lock>
  <Aod2Launcher>...</Aod2Launcher>
  <Launcher2Aod>...</Launcher2Aod>
  <Lock2Aod>...</Lock2Aod>
  <Lock2Launcher>...</Lock2Launcher>
</OneShot>
```

#### 标签说明

| 标签 | 说明 |
|------|------|
| `<OneShot>` | 主标签，width/height 为设计图纸尺寸（建议1080x1920） |
| `<Res>` | 资源声明，包含 `<Image>` 和 `<Group>` 子标签 |
| `<Aod>` | AOD 状态下各资源的属性 |
| `<Lock>` | 锁屏状态下各资源的属性 |
| `<Launcher>` | 桌面状态下各资源的属性 |
| `<Aod2Lock>` | AOD → 锁屏动画过程 |
| `<Lock2Aod>` | 锁屏 → AOD 动画过程 |
| `<Aod2Launcher>` | AOD → 桌面动画过程 |
| `<Launcher2Aod>` | 桌面 → AOD 动画过程 |
| `<Lock2Launcher>` | 锁屏 → 桌面动画过程 |

#### Item 属性参数

**状态标签中的 Item 属性：**

| 参数 | 类型 | 说明 |
|------|------|------|
| resId | 字符串 | 对应的资源 id（必填） |
| alpha | 字符串 | 透明度，取值 [0,1] |
| x, y, z | 字符串 | 位置坐标（以屏幕中心为原点） |
| scaleX, scaleY, scaleZ | 字符串 | 缩放比例 |
| rotationX, rotationY, rotationZ | 字符串 | 旋转角度 |

**动画标签中的 Item 属性：**

| 参数 | 类型 | 说明 |
|------|------|------|
| resId | 字符串 | 对应的资源 id（必填） |
| property | 字符串 | 动画过程中需要改变的属性，如 `"alpha,x,y"` |
| delay | 数值 | 延迟执行时间（毫秒） |
| duration | 数值 | 持续时间（毫秒，最大1000） |
| keys | 字符串 | 关键帧时间点，如 `"0,500,1000"` |
| values | 字符串 | 关键帧对应值，如 `"0,200,400"` |
| interpolators | 字符串 | 运动速率类型，如 `"default,Bounce"` |

#### 运动速率类型

| 类型 | 效果 |
|------|------|
| Accelerate | 加速 |
| Decelerate | 减速 |
| AccelerateDecelerate | 先加速后减速 |
| Anticipate | 先回退再前进 |
| AnticipateOvershoot | 先回退再前进并超出 |
| Bounce | 弹跳 |
| FastOutLinear | 快出线性 |
| FastOutSlowIn | 快出慢入 |
| Linear | 线性 |
| LinearOutSlowIn | 线性出慢入 |

### 完整示例

```xml
<OneShot width="1080" height="1920">
  <Res>
    <Image src="desk_bg.png" id="deskBg" />
    <Image src="circle.png" id="circle" />
    <Image src="sky.png" id="sky" />
    <Image src="mountain_down.png" id="mountainDown" />
    <Image src="mountain_up.png" id="mountainUp" />
    <Image src="tree_left.png" id="treeLeft" />
    <Image src="tree_right.png" id="treeRight" />
  </Res>
  
  <Aod>
    <Item resId="deskBg" x="0" y="0" alpha="0" />
    <Item resId="circle" alpha="0" x="-255" y="418" scaleX="0.55" scaleY="0.55" rotationZ="-105"/>
    <Item resId="sky" alpha="0" x="-255" y="418" scaleX="0.55" scaleY="0.55" />
    <Item resId="mountainDown" x="-44" y="274" scaleX="0.55" scaleY="0.55" />
    <Item resId="mountainUp" x="-92" y="498" scaleX="0.55" scaleY="0.55" />
    <Item resId="treeLeft" x="-170" y="392" scaleX="0.55" scaleY="0.55" />
    <Item resId="treeRight" x="418" y="392" scaleX="0.55" scaleY="0.55" />
  </Aod>
  
  <Lock>
    <Item resId="deskBg" alpha="1.0" x="0" y="0"/>
    <Item resId="circle" alpha="1.0" x="-390" y="106" scaleX="1.0" scaleY="1.0" rotationZ="0"/>
    <Item resId="sky" alpha="1.0" x="-390" y="106" scaleX="1.0" scaleY="1.0"/>
    <Item resId="mountainDown" x="-51" y="-144" scaleX="1.0" scaleY="1.0"/>
    <Item resId="mountainUp" x="-137" y="256" scaleX="1.0" scaleY="1.0"/>
    <Item resId="treeLeft" x="-284" y="69" scaleX="1.0" scaleY="1.0"/>
    <Item resId="treeRight" x="789" y="72" scaleX="1.0" scaleY="1.0"/>
  </Lock>
  
  <Launcher>
    <Item resId="deskBg" alpha="0.0" x="0" y="0"/>
    <Item resId="circle" alpha="0.0" x="-444" y="238" scaleX="2" scaleY="2" rotationZ="50"/>
    <Item resId="sky" alpha="0.0" x="-444" y="238" scaleX="2" scaleY="2"/>
    <Item resId="mountainDown" alpha="0.0" x="-22" y="-52" scaleX="2" scaleY="2"/>
    <Item resId="mountainUp" alpha="0.0" x="-126" y="419" scaleX="2" scaleY="2"/>
    <Item resId="treeLeft" alpha="0.0" x="-299" y="201" scaleX="2" scaleY="2"/>
    <Item resId="treeRight" alpha="0.0" x="977" y="201" scaleX="2" scaleY="2"/>
  </Launcher>
  
  <Aod2Lock>
    <Item resId="deskBg" delay="333" duration="667" property="alpha,y" />
    <Item resId="sky" duration="1000" property="x,y" />
    <Item resId="sky" duration="800" delay="222" property="alpha,scaleX,scaleY" />
    <Item resId="circle" duration="1000" interpolators="default,Anticipate" 
          keys="0,1000" values="400.0,-400.0" property="x,y" />
    <Item resId="circle" duration="800" delay="222" property="alpha,scaleX,scaleY,rotationZ" />
    <Item resId="mountainDown" duration="1000" property="x,y,scaleX,scaleY" />
    <Item resId="mountainUp" duration="1000" property="x,y,scaleX,scaleY" />
    <Item resId="treeLeft" duration="1000" property="x,y,scaleX,scaleY" />
    <Item resId="treeRight" duration="1000" property="x,y,scaleX,scaleY" />
  </Aod2Lock>
  
  <Lock2Launcher>
    <Item resId="sky" duration="717" property="alpha,scaleX,scaleY,x,y" />
    <Item resId="circle" duration="717" property="alpha,scaleX,scaleY,x,y,rotationZ" />
    <Item resId="mountainDown" duration="717" property="scaleX,scaleY,x,y" />
    <Item resId="mountainUp" duration="567" property="scaleX,scaleY,x,y" />
    <Item resId="treeLeft" duration="500" property="scaleX,scaleY,x,y" />
    <Item resId="treeRight" duration="500" property="scaleX,scaleY,x,y" />
  </Lock2Launcher>
  
  <!-- 其他动画过程省略... -->
</OneShot>
```

### 注意事项

1. 动画过程时间固定为 1000 毫秒
2. 如设置了 delay，duration 最大值为 1000 - delay
3. keys、values、interpolators 需配合使用，个数保持一致
4. 建议 scaleX 和 scaleY 保持一致以实现等比缩放
5. 坐标系以屏幕中心为原点 (0,0)
6. unlock/lockscreen 目录下 one_take.xml 和 manifest.xml 不可共存
7. 必须在 unlock/theme.xml 中设置 `<item style="magazine"/>`
