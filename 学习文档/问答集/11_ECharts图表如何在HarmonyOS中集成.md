# HarmonyOS ECharts图表如何集成？Web组件加载图表库指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要在应用中展示复杂的图表（折线图、饼图等）
- 想使用ECharts图表库，但不清楚如何集成
- 希望能实现原生与图表的数据交互

## 期望获取的帮助

希望了解如何在HarmonyOS中通过Web组件集成ECharts图表，并实现动态数据更新

---

## 解决方案

### 1. 准备ECharts文件

将 `echarts.min.js` 放入 `resources/rawfile/` 目录

### 2. 创建图表HTML模板

```html
<!-- resources/rawfile/chart.html -->
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <script src="echarts.min.js"></script>
  <style>
    * { margin: 0; padding: 0; }
    html, body { width: 100%; height: 100%; background: transparent; }
    #chart { width: 100%; height: 100%; }
  </style>
</head>
<body>
  <div id="chart"></div>
  <script>
    let chart = null;
    
    // 初始化图表
    function initChart() {
      chart = echarts.init(document.getElementById('chart'));
      window.addEventListener('resize', () => chart.resize());
    }
    
    // 设置折线图配置
    function setLineChart(data) {
      const option = {
        backgroundColor: 'transparent',
        grid: {
          left: '10%',
          right: '5%',
          top: '15%',
          bottom: '15%'
        },
        xAxis: {
          type: 'category',
          data: data.xAxis,
          axisLine: { lineStyle: { color: '#9eb7a8' } },
          axisLabel: { color: '#9eb7a8', fontSize: 10 }
        },
        yAxis: {
          type: 'value',
          axisLine: { show: false },
          axisLabel: { color: '#9eb7a8', fontSize: 10 },
          splitLine: { lineStyle: { color: '#1a3d2a' } }
        },
        series: [{
          type: 'line',
          data: data.values,
          smooth: true,
          symbol: 'circle',
          symbolSize: 6,
          lineStyle: { color: '#36e27b', width: 2 },
          itemStyle: { color: '#36e27b' },
          areaStyle: {
            color: {
              type: 'linear',
              x: 0, y: 0, x2: 0, y2: 1,
              colorStops: [
                { offset: 0, color: 'rgba(54, 226, 123, 0.3)' },
                { offset: 1, color: 'rgba(54, 226, 123, 0)' }
              ]
            }
          }
        }]
      };
      chart.setOption(option);
    }
    
    // 设置饼图配置
    function setPieChart(data) {
      const option = {
        backgroundColor: 'transparent',
        series: [{
          type: 'pie',
          radius: ['40%', '70%'],
          center: ['50%', '50%'],
          data: data,
          label: {
            color: '#9eb7a8',
            fontSize: 12
          },
          itemStyle: {
            borderRadius: 4,
            borderColor: '#112117',
            borderWidth: 2
          }
        }]
      };
      chart.setOption(option);
    }
    
    // 设置柱状图配置
    function setBarChart(data) {
      const option = {
        backgroundColor: 'transparent',
        grid: {
          left: '10%',
          right: '5%',
          top: '15%',
          bottom: '15%'
        },
        xAxis: {
          type: 'category',
          data: data.xAxis,
          axisLine: { lineStyle: { color: '#9eb7a8' } },
          axisLabel: { color: '#9eb7a8', fontSize: 10 }
        },
        yAxis: {
          type: 'value',
          axisLine: { show: false },
          axisLabel: { color: '#9eb7a8', fontSize: 10 },
          splitLine: { lineStyle: { color: '#1a3d2a' } }
        },
        series: [{
          type: 'bar',
          data: data.values,
          barWidth: '40%',
          itemStyle: {
            color: {
              type: 'linear',
              x: 0, y: 0, x2: 0, y2: 1,
              colorStops: [
                { offset: 0, color: '#36e27b' },
                { offset: 1, color: '#1a5c3a' }
              ]
            },
            borderRadius: [4, 4, 0, 0]
          }
        }]
      };
      chart.setOption(option);
    }
    
    // 更新数据
    function updateData(values) {
      chart.setOption({
        series: [{ data: values }]
      });
    }
    
    // 页面加载完成后初始化
    initChart();
  </script>
</body>
</html>
```

### 3. 原生组件封装

```typescript
import { webview } from '@kit.ArkWeb'

@Component
export struct EChartsView {
  @Prop chartType: 'line' | 'pie' | 'bar' = 'line'
  @Prop chartData: object = {}
  @Watch('onDataChange') @Prop data: object = {}
  
  private controller: webview.WebviewController = new webview.WebviewController()
  private isReady: boolean = false
  
  onDataChange(): void {
    if (this.isReady) {
      this.updateChart()
    }
  }
  
  // 更新图表数据
  updateChart(): void {
    const dataStr = JSON.stringify(this.data)
    
    switch (this.chartType) {
      case 'line':
        this.controller.runJavaScript(`setLineChart(${dataStr})`)
        break
      case 'pie':
        this.controller.runJavaScript(`setPieChart(${dataStr})`)
        break
      case 'bar':
        this.controller.runJavaScript(`setBarChart(${dataStr})`)
        break
    }
  }
  
  build() {
    Web({ src: $rawfile('chart.html'), controller: this.controller })
      .width('100%')
      .height('100%')
      .backgroundColor(Color.Transparent)
      .onPageEnd(() => {
        this.isReady = true
        this.updateChart()
      })
  }
}
```

### 4. 使用示例

```typescript
@Entry
@Component
struct ChartPage {
  @State lineData: object = {
    xAxis: ['周一', '周二', '周三', '周四', '周五', '周六', '周日'],
    values: [25.5, 26.0, 25.8, 26.2, 25.9, 26.1, 25.7]
  }
  
  @State pieData: object[] = [
    { value: 5, name: '金鱼', itemStyle: { color: '#f97316' } },
    { value: 3, name: '锦鲤', itemStyle: { color: '#ef4444' } },
    { value: 8, name: '孔雀鱼', itemStyle: { color: '#36e27b' } },
    { value: 2, name: '斗鱼', itemStyle: { color: '#3b82f6' } }
  ]
  
  @State barData: object = {
    xAxis: ['1月', '2月', '3月', '4月', '5月', '6月'],
    values: [12, 15, 18, 14, 20, 16]
  }
  
  build() {
    Scroll() {
      Column({ space: 16 }) {
        // 折线图 - 水温趋势
        Column() {
          Text('水温趋势')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .width('100%')
            .margin({ bottom: 8 })
          
          EChartsView({
            chartType: 'line',
            data: this.lineData
          })
            .width('100%')
            .height(200)
        }
        .padding(16)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
        
        // 饼图 - 鱼种分布
        Column() {
          Text('鱼种分布')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .width('100%')
            .margin({ bottom: 8 })
          
          EChartsView({
            chartType: 'pie',
            data: this.pieData
          })
            .width('100%')
            .height(200)
        }
        .padding(16)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
        
        // 柱状图 - 喂食次数
        Column() {
          Text('月度喂食次数')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .width('100%')
            .margin({ bottom: 8 })
          
          EChartsView({
            chartType: 'bar',
            data: this.barData
          })
            .width('100%')
            .height(200)
        }
        .padding(16)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
      }
      .padding(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }
}
```

### 5. 动态更新数据

```typescript
// 模拟实时数据更新
startRealTimeUpdate(): void {
  setInterval(() => {
    // 生成新的随机数据
    const newValues = this.lineData.values.map(() => 
      (25 + Math.random() * 2).toFixed(1)
    )
    
    this.lineData = {
      xAxis: this.lineData.xAxis,
      values: newValues
    }
  }, 3000)
}
```

---

**关键点：** ECharts通过Web组件加载，数据更新通过runJavaScript调用JS方法实现
