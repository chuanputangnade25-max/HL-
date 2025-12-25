# HarmonyOS 高德地图SDK如何集成使用？地图开发入门指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要在应用中集成地图功能
- 不清楚如何申请高德地图Key
- 希望了解地图显示、定位、标记点的实现

## 期望获取的帮助

希望了解HarmonyOS高德地图SDK的集成方法和基础使用

---

## 解决方案

### 1. 申请高德Key

1. 访问高德开放平台：https://lbs.amap.com/
2. 注册账号并创建应用
3. 选择HarmonyOS平台，获取API Key
4. 配置SHA256签名指纹

### 2. 安装SDK

```bash
ohpm install @amap/amap_lbs_map3d
ohpm install @amap/amap_lbs_location
```

### 3. 配置Key

在 `entry/src/main/resources/rawfile/` 创建 `amap_config.json`：

```json
{
  "apiKey": "你的高德API Key"
}
```

### 4. 基础地图显示

```typescript
import { AMap, MapComponent, MapContext } from '@amap/amap_lbs_map3d'

@Entry
@Component
struct MapPage {
  private mapContext: MapContext | null = null
  @State isMapReady: boolean = false
  
  build() {
    Stack() {
      MapComponent({
        onMapReady: (context: MapContext) => {
          this.mapContext = context
          this.isMapReady = true
          this.initMap()
        }
      })
        .width('100%')
        .height('100%')
      
      // 地图控制按钮
      if (this.isMapReady) {
        Column({ space: 12 }) {
          Button('定位')
            .onClick(() => this.locateToCurrentPosition())
          Button('放大')
            .onClick(() => this.zoomIn())
          Button('缩小')
            .onClick(() => this.zoomOut())
        }
        .position({ x: 16, y: 100 })
      }
    }
    .width('100%')
    .height('100%')
  }
  
  // 初始化地图
  initMap(): void {
    if (!this.mapContext) return
    
    // 设置地图中心点（北京）
    this.mapContext.moveCamera({
      target: { latitude: 39.9042, longitude: 116.4074 },
      zoom: 15,
      duration: 0
    })
  }
  
  // 定位到当前位置
  locateToCurrentPosition(): void {
    // 需要配合定位SDK使用
  }
  
  // 放大
  zoomIn(): void {
    if (!this.mapContext) return
    const currentZoom = this.mapContext.getZoom()
    this.mapContext.moveCamera({
      zoom: currentZoom + 1,
      duration: 300
    })
  }
  
  // 缩小
  zoomOut(): void {
    if (!this.mapContext) return
    const currentZoom = this.mapContext.getZoom()
    this.mapContext.moveCamera({
      zoom: currentZoom - 1,
      duration: 300
    })
  }
}
```

### 5. 添加标记点

```typescript
// 添加单个标记
addMarker(lat: number, lng: number, title: string): void {
  if (!this.mapContext) return
  
  this.mapContext.addMarker({
    position: { latitude: lat, longitude: lng },
    title: title,
    icon: $r('app.media.ic_marker'),
    anchor: { x: 0.5, y: 1 }
  })
}

// 添加多个标记
addMarkers(points: Array<{lat: number, lng: number, title: string}>): void {
  points.forEach(point => {
    this.addMarker(point.lat, point.lng, point.title)
  })
}
```

### 6. 定位功能

```typescript
import { AMapLocation } from '@amap/amap_lbs_location'

// 获取当前位置
async getCurrentLocation(): Promise<void> {
  try {
    const location = await AMapLocation.getLocation({
      priority: 'high_accuracy',
      timeout: 10000
    })
    
    console.info(`当前位置: ${location.latitude}, ${location.longitude}`)
    
    // 移动地图到当前位置
    this.mapContext?.moveCamera({
      target: { latitude: location.latitude, longitude: location.longitude },
      zoom: 16,
      duration: 500
    })
    
  } catch (err) {
    console.error('定位失败:', err)
  }
}
```

### 7. 权限配置

```json5
{
  "requestPermissions": [
    {
      "name": "ohos.permission.LOCATION",
      "reason": "$string:location_reason",
      "usedScene": { "abilities": ["EntryAbility"], "when": "inuse" }
    },
    {
      "name": "ohos.permission.APPROXIMATELY_LOCATION",
      "reason": "$string:location_reason",
      "usedScene": { "abilities": ["EntryAbility"], "when": "inuse" }
    }
  ]
}
```

---

**关键点：** 使用前需要在高德开放平台申请Key并配置SHA256签名，定位功能需要申请位置权限
