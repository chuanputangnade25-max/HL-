# HarmonyOS MPChart 图表库完整学习指南

## 概述

MPChart 是一个功能丰富的图表库，支持多种图表类型，适用于业务数据汇总、数据可视化等场景。本文档整理了 MPChart 的完整使用方法。

## 支持的图表类型

| 图表类型 | 组件名 | 适用场景 |
|---------|--------|---------|
| 折线图 | LineChart | 温度趋势、数据走势 |
| 柱状图 | BarChart | 数据对比、统计 |
| 饼状图 | PieChart | 占比分析 |
| 玫瑰图 | RoseChart | 多维度占比 |
| 气泡图 | BubbleChart | 三维数据展示 |
| 蜡烛图 | CandleStickChart | 股票K线 |
| 雷达图 | RadarChart | 多维度对比 |
| 组合图 | CombinedChart | 多种图表叠加 |

## 安装

```bash
ohpm install @ohos/mpchart
```

---

## 一、折线图 (LineChart)

### 导入

```typescript
import {
  JArrayList,
  XAxis, XAxisPosition,
  YAxis, YAxisLabelPosition,
  Description, Legend, LegendForm,
  OnChartValueSelectedListener,
  Highlight, EntryOhos,
  LineDataSet, ILineDataSet, LineData, Mode,
  LineChart, LineChartModel,
  LimitLine, LimitLabelPosition,
  ChartColorStop
} from '@ohos/mpchart';
```

### 初始化配置

```typescript
aboutToAppear() {
  // 初始化配置类
  this.model = new LineChartModel();
  
  // 禁用描述
  this.model.getDescription()?.setEnabled(false);
  
  // 配置图例
  let legend = this.model.getLegend();
  if (legend) {
    legend.setEnabled(true);
    legend.setForm(LegendForm.LINE);
  }
  
  // 配置X轴
  let xAxis = this.model.getXAxis();
  if (xAxis) {
    xAxis.setPosition(XAxisPosition.BOTTOM);
    xAxis.setDrawGridLines(false);
    xAxis.setGranularity(1);
    xAxis.setLabelCount(7);
  }
  
  // 配置左Y轴
  let leftAxis = this.model.getAxisLeft();
  if (leftAxis) {
    leftAxis.setLabelCount(8, false);
    leftAxis.setPosition(YAxisLabelPosition.OUTSIDE_CHART);
    leftAxis.setAxisMinimum(0);
    leftAxis.setAxisMaximum(200);
  }
  
  // 禁用右Y轴
  this.model.getAxisRight()?.setEnabled(false);
  
  // 设置数据
  this.model.setData(this.getLineData());
}
```

### 数据构建

```typescript
private getLineData(): LineData {
  let values = new JArrayList<EntryOhos>();
  for (let i = 1; i < 20; i++) {
    values.add(new EntryOhos(i, Math.random() * 141));
  }
  
  let dataSet = new LineDataSet(values, 'DataSet');
  dataSet.setMode(Mode.LINEAR);           // 直线模式
  dataSet.setDrawCircles(true);           // 绘制数据点
  dataSet.setColorByColor(Color.Black);   // 线条颜色
  dataSet.setCircleColor(Color.Blue);     // 数据点颜色
  dataSet.setCircleRadius(4);             // 数据点半径
  
  // 渐变填充
  let gradientFillColor = new JArrayList<ChartColorStop>();
  gradientFillColor.add(["#0C0099CC", 0.2]);
  gradientFillColor.add(["#7F0099CC", 0.4]);
  gradientFillColor.add(["#0099CC", 1.0]);
  dataSet.setGradientFillColor(gradientFillColor);
  dataSet.setDrawFilled(true);
  
  let dataSetList = new JArrayList<ILineDataSet>();
  dataSetList.add(dataSet);
  return new LineData(dataSetList);
}
```

### 组件使用

```typescript
LineChart({ model: this.model })
  .width('100%')
  .height('30%')
```

---

## 二、柱状图 (BarChart)

### 导入

```typescript
import {
  BarChart, BarChartModel,
  BarData, BarDataSet, BarEntry, IBarDataSet,
  JArrayList, Fill
} from '@ohos/mpchart';
```

### 数据构建

```typescript
private getNormalData(): BarData {
  let values = new JArrayList<BarEntry>();
  values.add(new BarEntry(1, 73.3));
  values.add(new BarEntry(2, 5.4));
  
  let dataSet = new BarDataSet(values, 'DataSet');
  dataSet.setColorByColor(Color.Pink);
  dataSet.setHighLightColor(Color.Black);
  
  let dataSetList = new JArrayList<IBarDataSet>();
  dataSetList.add(dataSet);
  
  let barData = new BarData(dataSetList);
  barData.setBarWidth(0.85);
  barData.setTopRadius(5);  // 顶部圆角
  return barData;
}
```

### 渐变柱状图

```typescript
private getGradientData(): BarData {
  let values = new JArrayList<BarEntry>();
  values.add(new BarEntry(1, 32.9));
  values.add(new BarEntry(2, 44.7));
  
  let dataSet = new BarDataSet(values, 'DataSet');
  
  // 渐变填充
  let gradientFills = new JArrayList<Fill>();
  gradientFills.add(new Fill('#ffffbb33', '#ff0099cc'));
  gradientFills.add(new Fill('#ff33b5e5', '#ffaa66cc'));
  dataSet.setFills(gradientFills);
  
  let dataSetList = new JArrayList<IBarDataSet>();
  dataSetList.add(dataSet);
  return new BarData(dataSetList);
}
```

### 堆叠柱状图

```typescript
private getStackData(): BarData {
  let values = new JArrayList<BarEntry>();
  values.add(new BarEntry(1, [38.0, 28.0, 39.8]));  // 堆叠数据
  values.add(new BarEntry(2, [18.2, 16.1, 16.1]));
  
  let set1 = new BarDataSet(values, "Statistics");
  set1.setColorsByArr([Color.Red, Color.Green, Color.Pink]);
  set1.setStackLabels(["Births", "Divorces", "Marriages"]);
  
  let dataSets = new JArrayList<IBarDataSet>();
  dataSets.add(set1);
  return new BarData(dataSets);
}
```

---

## 三、饼状图 (PieChart)

### 导入

```typescript
import {
  PieChart, PieChartModel,
  PieData, PieDataSet, PieEntry,
  JArrayList, Legend, ColorTemplate, MPPointF
} from '@ohos/mpchart';
```

### 初始化配置

```typescript
aboutToAppear() {
  this.model = new PieChartModel();
  
  this.model.animateX(1000);              // X轴动画
  this.model.setUsePercentValues(true);   // 使用百分比
  this.model.setDrawHoleEnabled(true);    // 绘制中心孔
  this.model.setHoleColor(Color.White);
  this.model.setHoleRadius(58);
  this.model.setCenterText("mpchart");
  this.model.setCenterTextSize(22);
  this.model.setRotationEnabled(true);    // 启用旋转
  
  this.setData(4, 10);
}
```

### 数据构建

```typescript
private setData(count: number, range: number): void {
  let entries = new JArrayList<PieEntry>();
  let parties = ["Party A", "Party B", "Party C", "Party D"];
  
  for (let i = 0; i < count; i++) {
    entries.add(new PieEntry(
      (Math.random() * range) + range / 5,
      parties[i % parties.length]
    ));
  }
  
  let dataSet = new PieDataSet(entries, "Election Results");
  dataSet.setSliceSpace(1);
  dataSet.setSelectionShift(5);
  dataSet.setValueTextColor(Color.White);
  
  // 设置颜色
  let colors = new JArrayList<number>();
  ColorTemplate.COLORFUL_COLORS.forEach(c => colors.add(c));
  dataSet.setColorsByList(colors);
  
  this.model.setData(new PieData(dataSet));
}
```

---

## 四、雷达图 (RadarChart)

### 导入

```typescript
import {
  RadarChart, RadarChartModel,
  RadarData, RadarDataSet, RadarEntry, IRadarDataSet,
  JArrayList, ChartColor
} from '@ohos/mpchart';
```

### 数据构建

```typescript
private setData(): void {
  let entries1 = new JArrayList<RadarEntry>();
  let entries2 = new JArrayList<RadarEntry>();
  
  for (let i = 0; i < 5; i++) {
    entries1.add(new RadarEntry((Math.random() * 80) + 20));
    entries2.add(new RadarEntry((Math.random() * 80) + 20));
  }
  
  let set1 = new RadarDataSet(entries1, "Last Week");
  set1.setColorByColor(ChartColor.rgb(103, 110, 129));
  set1.setFillColor(ChartColor.rgb(103, 110, 129));
  set1.setDrawFilled(true);
  set1.setFillAlpha(180);
  
  let set2 = new RadarDataSet(entries2, "This Week");
  set2.setColorByColor(ChartColor.rgb(121, 162, 175));
  set2.setFillColor(ChartColor.rgb(121, 162, 175));
  set2.setDrawFilled(true);
  
  let sets = new JArrayList<IRadarDataSet>();
  sets.add(set1);
  sets.add(set2);
  
  let data = new RadarData(sets);
  data.setDrawValues(false);
  this.model.setData(data);
}
```

---

## 五、气泡图 (BubbleChart)

### 数据构建

```typescript
private setData(count: number, range: number): void {
  let values1 = new JArrayList<BubbleEntry>();
  
  for (let i = 0; i < count; i++) {
    // BubbleEntry(x, y, size)
    values1.add(new BubbleEntry(i, Math.random() * range, Math.random() * range));
  }
  
  let set1 = new BubbleDataSet(values1, "DS 1");
  set1.setColorByColor(0x88c12552);
  
  let dataSets = new JArrayList<IBubbleDataSet>();
  dataSets.add(set1);
  
  let dataResult = new BubbleData(dataSets);
  dataResult.setValueTextSize(8);
  dataResult.setHighlightCircleWidth(1.5);
  
  this.model.setData(dataResult);
}
```

---

## 六、蜡烛图 (CandleStickChart)

### 数据构建

```typescript
private setData(count: number, range: number): void {
  let values = new JArrayList<CandleEntry>();
  
  for (let i = 0; i < count; i++) {
    let val = (Math.random() * 40) + (range + 3);
    let high = Number(Math.random() * 9) + 8.0;
    let low = Number(Math.random() * 9) + 8.0;
    let open = Number(Math.random() * 6) + 1.0;
    let close = Number(Math.random() * 6) + 1.0;
    let even = i % 2 == 0;
    
    // CandleEntry(x, shadowH, shadowL, open, close)
    values.add(new CandleEntry(
      i,
      val + high,
      val - low,
      even ? val + open : val - open,
      even ? val - close : val + close
    ));
  }
  
  let dataSet = new CandleDataSet(values, "Data Set");
  dataSet.setShadowColor(Color.Gray);
  dataSet.setShadowWidth(0.7);
  dataSet.setDecreasingPaintStyle(Style.FILL);
  dataSet.setDecreasingColor(Color.Red);
  dataSet.setIncreasingColor(Color.Green);
  dataSet.setIncreasingPaintStyle(Style.STROKE);
  
  this.model.setData(new CandleData([dataSet]));
}
```

---

## 七、玫瑰图 (RoseChart)

### 配置选项

```typescript
@State options: RoseOption = {
  title: {
    value: 'Nightingale Chart',
    titleStyle: { fontSize: '50px' }
  },
  center: ['50%', '50%'],
  dataView: true,
  showValue: false,
  radius: [20, 100],
  description: 'right',
  roseType: 'radius',  // 'radius' 或 'area'
  roseData: this.resetData(8)
};

public resetData(num: number) {
  let data: SectorData[] = [];
  for (let i = 0; i < num; i++) {
    data.push({
      value: Math.floor(Math.random() * 81) + 20,
      label: `part${i + 1}`
    });
  }
  return data;
}
```

---

## 八、数据更新方法

所有图表都支持动态数据更新：

```typescript
// 触发数据更新
data.notifyDataSetChanged();

// 触发坐标轴更新
this.model.notifyDataSetChanged();

// 触发绘制更新
this.model.invalidate();
```

---

## 九、通用配置

### 监听器

```typescript
// 数据选择监听
private valueSelectedListener: OnChartValueSelectedListener = {
  onValueSelected: (e: EntryOhos, h: Highlight) => {
    console.log('Selected:', e, h);
  },
  onNothingSelected: () => {
    console.log('Nothing selected');
  }
};

this.model.setOnChartValueSelectedListener(this.valueSelectedListener);
```

### 手势监听

```typescript
private chartGestureListener: OnChartGestureListener = {
  onChartGestureStart: (isTouchEvent, me, lastPerformedGestureMode) => {},
  onChartGestureEnd: (isTouchEvent, me, lastPerformedGestureMode) => {},
  onChartLongPressed: (isTouchEvent, me) => {},
  onChartDoubleTapped: (isTouchEvent, me) => {},
  onChartSingleTapped: (isTouchEvent, me) => {},
  onChartScale: (isTouchEvent, me, scaleX, scaleY) => {},
  onChartTranslate: (isTouchEvent, me, dX, dY) => {}
};

this.model.setOnChartGestureListener(this.chartGestureListener);
```

### LimitLine 限制线

```typescript
let limitLine = new LimitLine(120, 'Upper Limit');
limitLine.setLineWidth(4);
limitLine.enableDashedLine(10, 10, 0);
limitLine.setLabelPosition(LimitLabelPosition.RIGHT_TOP);
limitLine.setTextSize(10);

this.model.getAxisLeft()?.addLimitLine(limitLine);
```

### 无障碍朗读

```typescript
// 图表内容朗读
this.model.setReadChartText('x轴: {x}, y轴: {y}');
// 图例朗读
this.model.setReadLegendText('legend: {legend}');
// 坐标轴朗读
this.model.setReadAxisText('{axis}轴: {value}');
```

---

## 十、水族箱项目应用示例

### 温度趋势图

```typescript
@Component
export struct TemperatureChart {
  private model: LineChartModel = new LineChartModel();
  
  aboutToAppear() {
    // 配置图表样式（使用应用主题色）
    let leftAxis = this.model.getAxisLeft();
    if (leftAxis) {
      leftAxis.setAxisMinimum(15);  // 水温最低15°C
      leftAxis.setAxisMaximum(35);  // 水温最高35°C
    }
    
    // 添加安全范围限制线
    let upperLimit = new LimitLine(28, '高温警戒');
    upperLimit.setLineColor('#ef4444');
    let lowerLimit = new LimitLine(22, '低温警戒');
    lowerLimit.setLineColor('#3b82f6');
    
    leftAxis?.addLimitLine(upperLimit);
    leftAxis?.addLimitLine(lowerLimit);
    
    this.loadData();
  }
  
  build() {
    LineChart({ model: this.model })
      .width('100%')
      .height(200)
  }
}
```

---

## 参考资源

- [MPChart 官方仓库](https://gitee.com/openharmony-tpc/mpchart)
- [HarmonyOS 图表示例](https://developer.huawei.com/consumer/cn/codelabsPortal/carddetails/tutorials_NEXT-PeriodicDataChart)


---

## 十一、散点图 (ScatterChart)

### 导入

```typescript
import {
  ScatterChart, ScatterChartModel,
  ScatterData, ScatterDataSet, IScatterDataSet,
  JArrayList, EntryOhos, ColorTemplate, ChartShape
} from '@ohos/mpchart';
```

### 数据构建

```typescript
private setData(xRange: number, yRange: number): void {
  let values1 = new JArrayList<EntryOhos>();
  let values2 = new JArrayList<EntryOhos>();
  
  for (let i = 0; i < xRange; i++) {
    values1.add(new EntryOhos(i, Math.random() * yRange));
    values2.add(new EntryOhos(i, Math.random() * yRange));
  }
  
  // 数据集1 - 方形
  let set1 = new ScatterDataSet(values1, "DS 1");
  set1.setScatterShape(ChartShape.SQUARE);
  set1.setColorByColor(ColorTemplate.COLORFUL_COLORS[0]);
  set1.setScatterShapeSize(8);
  
  // 数据集2 - 圆形（带空心）
  let set2 = new ScatterDataSet(values2, "DS 2");
  set2.setScatterShape(ChartShape.CIRCLE);
  set2.setScatterShapeHoleColor(ColorTemplate.COLORFUL_COLORS[3]);
  set2.setScatterShapeHoleRadius(3);
  set2.setColorByColor(ColorTemplate.COLORFUL_COLORS[1]);
  set2.setScatterShapeSize(8);
  
  let dataSets = new JArrayList<IScatterDataSet>();
  dataSets.add(set1);
  dataSets.add(set2);
  
  let dataResult = new ScatterData(dataSets);
  dataResult.setValueTextSize(10);
  this.model.setData(dataResult);
}
```

### 组件使用

```typescript
ScatterChart({ model: this.model })
  .width('100%')
  .height('70%')
```

---

## 十二、瀑布图 (WaterfallChart)

### 导入

```typescript
import {
  WaterfallChart, WaterfallChartModel,
  BarData, WaterfallDataSet, WaterfallEntry, WaterfallHighlight,
  IBarDataSet, JArrayList
} from '@ohos/mpchart';
```

### 数据构建

```typescript
private getNormalData(): BarData {
  let values = new JArrayList<WaterfallEntry>();
  
  // 设置标记点位置及颜色
  let h1 = new WaterfallHighlight(20, 30, Color.Gray);
  let h2 = new WaterfallHighlight(30, 40, Color.Gray);
  let h3 = new WaterfallHighlight(40, 60, Color.Green);
  let h4 = new WaterfallHighlight(60, 70, Color.Red);
  
  // WaterfallEntry(x, minY, maxY, icon, data, ...highlights)
  values.add(new WaterfallEntry(1, 10, 30, undefined, undefined, h1));
  values.add(new WaterfallEntry(2, 15, 50));
  values.add(new WaterfallEntry(4, 5, 95, undefined, undefined, h2, h3, h4));
  
  let dataSet = new WaterfallDataSet(values, 'DataSet');
  dataSet.setColorByColor(Color.Pink);
  dataSet.setValueTextSize(10);
  
  let dataSetList = new JArrayList<IBarDataSet>();
  dataSetList.add(dataSet);
  
  let barData = new BarData(dataSetList);
  barData.setBarWidth(0.3);
  barData.setTopRadius(1);
  return barData;
}
```

### 按Y轴刻度范围设置颜色

```typescript
private getSegmentationData(): BarData {
  let values = new JArrayList<WaterfallEntry>();
  values.add(new WaterfallEntry(1, 10, 70));
  values.add(new WaterfallEntry(2, 15, 80));
  
  let dataSet = new WaterfallDataSet(values, 'DataSet');
  
  // 根据Y刻度范围设置颜色
  let highlightList: WaterfallHighlight[] = [];
  highlightList.push(new WaterfallHighlight(0, 40, Color.Green));
  highlightList.push(new WaterfallHighlight(40, 60, Color.Orange));
  highlightList.push(new WaterfallHighlight(60, 100, Color.Pink));
  dataSet.setYAxisSegmentationColors(highlightList);
  
  // 高亮最高点最低点
  dataSet.setEnableMaxOrMinHighlightColor(true);
  dataSet.setMaxyHighlightColor(Color.Brown);
  dataSet.setMinyHighlightColor(Color.Yellow);
  
  let dataSetList = new JArrayList<IBarDataSet>();
  dataSetList.add(dataSet);
  return new BarData(dataSetList);
}
```

---

## 十三、漏斗图 (FunnelChart)

### 导入

```typescript
import {
  FunnelChart, FunnelChartModel, FunnelOption
} from '@ohos/mpchart';
```

### 配置选项

```typescript
this.model = new FunnelChartModel();

this.model.setOption({
  title: {
    show: true,
    text: '转化漏斗',
    subtext: '用户行为分析',
    left: 'center',
    top: 'top'
  },
  legend: {
    show: true,
    orient: 'horizontal',
    left: 'center',
    top: 'bottom',
    data: ['访问', '咨询', '下单', '支付']
  },
  tooltip: {
    show: true,
    triggerOn: 'click',
    formatter: '{a}\n{b}:{c}'
  },
  series: [{
    name: '转化漏斗',
    funnelAlign: 'center',
    sort: 'descending',
    gap: 2,
    label: {
      show: true,
      position: 'inside'
    },
    data: [
      { name: '访问', value: 100, color: '#5470c6' },
      { name: '咨询', value: 80, color: '#91cc75' },
      { name: '下单', value: 60, color: '#fac858' },
      { name: '支付', value: 40, color: '#ee6666' }
    ]
  }]
});
```

### 组件使用

```typescript
FunnelChart({ model: this.model })
  .width('100%')
  .height('70%')
```

---

## 十四、词云图 (WordCloudChart)

### 导入

```typescript
import {
  WordCloudChart, WordCloudChartModel, WordCloudOption, WordCloudType
} from '@ohos/mpchart';
```

### 配置选项

```typescript
this.model = new WordCloudChartModel();

this.model.setOption({
  tooltip: {
    show: true,
    triggerOn: 'click',
    formatter: '{a}\n{b}:{c}'
  },
  series: [{
    name: '热门标签',
    sizeRange: [12, 48],
    rotationStep: 45,
    rotationRange: [0, 90],
    shape: WordCloudType.CIRCLE,
    showShapeMask: false,
    data: [
      { name: '水族箱', value: 100, color: '#5470c6' },
      { name: '热带鱼', value: 80, color: '#91cc75' },
      { name: '水草', value: 70, color: '#fac858' },
      { name: '过滤器', value: 60, color: '#ee6666' },
      { name: '灯光', value: 50, color: '#73c0de' }
    ]
  }]
});
```

---

## 十五、仪表盘 (GaugeChart)

### 导入

```typescript
import { GaugeChart, GaugeConfig, GaugeChartModel } from '@ohos/mpchart';
```

### 配置选项

```typescript
private gaugeConfig: GaugeConfig = {
  startAngle: 135,
  endAngle: 45,
  min: 0,
  max: 100,
  progress: {
    show: true,
    roundCap: true,
    lineStyle: { width: 12, color: '#5070dd' }
  },
  axisLine: {
    roundCap: true,
    lineStyle: { width: 12, color: '#dddddd' }
  },
  axisTick: {
    show: true,
    length: 5,
    lineStyle: { width: 2, color: '#999999' }
  },
  splitLine: {
    show: true,
    length: 10,
    lineStyle: { width: 3, color: '#666666' }
  },
  axisLabel: {
    show: true,
    distance: 12,
    color: '#666666',
    fontSize: 14
  },
  pointer: {
    show: true,
    length: '60%',
    lineStyle: { width: 6, color: '#5070dd' }
  },
  anchor: {
    show: true,
    size: 25,
    itemStyle: { color: '#ff42ab68', borderWidth: 10, borderColor: '#ffffff' }
  },
  detail: {
    show: true,
    valueAnimation: true,
    fontSize: 40,
    offsetCenter: [0, '20%'],
    formatter: '{value}'
  },
  data: [{ value: 30, name: 'SCORE' }]
};

private model = new GaugeChartModel(this.gaugeConfig);
```

### 组件使用

```typescript
GaugeChart({ model: this.model })
  .height(300)
  .width('100%')
```

---

## 十六、自定义图标

### 为柱状图添加自定义图标

```typescript
let charPixelMap = new ChartPixelMap();
let fileData = resourceMgr.getMediaContentSync($r('app.media.star').id);
const buffer = fileData.buffer.slice(0, fileData.buffer.byteLength);
const imageSource = image.createImageSource(buffer);
let pixelMap = await imageSource.createPixelMap();

charPixelMap.setIcon(pixelMap);
charPixelMap.setWidth(20);
charPixelMap.setHeight(20);

let values = new JArrayList<BarEntry>();
for (let i = 0; i < 10; i++) {
  values.add(new BarEntry(i, Math.random() * 100, charPixelMap));
}

let dataSet = new BarDataSet(values, 'DataSet');
dataSet.setDrawIcons(true);
dataSet.setIconsOffset(new MPPointF(0, 40));
```

---

## 十七、自定义 MarkerView

```typescript
@State customUiInfo: CustomUiInfo = new CustomUiInfo(90, 50);

@Builder customUi() {
  if (this.customUiInfo.isInbounds && this.customUiInfo.data) {
    Column() {
      Text(`X: ${this.customUiInfo.data.getX()}`).fontSize(12)
      Text(`Y: ${this.customUiInfo.data.getY()}`).fontSize(12)
    }
    .padding(4)
    .borderRadius(6)
    .backgroundColor(0xf0f0f0)
    .width(this.customUiInfo.width)
    .height(this.customUiInfo.height)
    .margin({ left: this.customUiInfo.x, top: this.customUiInfo.y })
  }
}

// 使用
BarChart({
  model: this.model,
  customUiBuilder: this.customUi,
  customUiTriggerEvent: EventType.SingleTap,
  customUiInfo: this.customUiInfo
})
```

---

## 十八、交互设置

### 触摸交互控制

```typescript
// 允许/关闭所有触摸交互
this.model.setTouchEnabled(true);

// 打开/关闭拖动
this.model.setDragEnabled(true);

// 打开/关闭缩放
this.model.setScaleEnabled(true);
this.model.setScaleXEnabled(true);
this.model.setScaleYEnabled(true);

// 手势捏合缩放
this.model.setPinchZoom(true);

// 点击高亮
this.model.setHighlightPerTapEnabled(true);

// 拖动高亮
this.model.setHighlightPerDragEnabled(true);

// 设置X轴最多显示数据条数
this.model.setVisibleXRangeMaximum(20);
```

### 长按游标

```typescript
// 启用长按游标
this.model.setLongPressCursorEnabled(true);

// 设置长按响应时长
this.model.setLongPressDuration(500);

// 启用手势滑动响应
this.model.setSwipeEnabled(true);
```

---

## 十九、性能优化

### 数据采样优化

```typescript
this.model = new LineChartModel();
this.model.setDataSamplingEnabled(true);
this.model.setData(lineData);
```

### 优化加载时间

```typescript
this.model = new BarChartModel();
this.model.setLoadTimeOptimizationEnabled(true);
this.model.setData(barData);
```

### 组合使用

```typescript
this.model.setDataSamplingEnabled(true);
this.model.setLoadTimeOptimizationEnabled(true);
```

---

## 二十、常见问题

### 1. 去除图例

```typescript
this.model.getLegend()?.setEnabled(false);
```

### 2. 去除右下角 Description

```typescript
this.model.getDescription()?.setEnabled(false);
```

### 3. 隐藏 Y 轴线

```typescript
this.model.getAxisLeft()?.setEnabled(false);
// 或只隐藏轴线保留标签
this.model.getAxisRight()?.setDrawAxisLine(false);
```

### 4. 控制 Y 轴标签个数

```typescript
this.model.getAxisLeft()?.setLabelCount(8, false);
```

### 5. 设置轴线样式

```typescript
let leftAxis = this.model.getAxisLeft();
if (leftAxis) {
  leftAxis.setPosition(YAxisLabelPosition.OUTSIDE_CHART);
  leftAxis.setAxisLineColor(ColorTemplate.rgb("#36e27b"));
  leftAxis.setAxisLineWidth(1);
  leftAxis.setTextSize(12);
  leftAxis.setDrawGridLines(true);
}
```

### 6. 自定义坐标轴标签

```typescript
class MyAxisValueFormatter implements IAxisValueFormatter {
  getFormattedValue(value: number, axis: AxisBase): string {
    const labels = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
    return labels[value] || '';
  }
}

this.model.getXAxis()?.setValueFormatter(new MyAxisValueFormatter());
```

### 7. 设置不抗锯齿

```typescript
LineChart({ model: this.model, antiAliasing: false })
```

---

## 二十一、环境要求

- DevEco Studio: 4.1+ 或 NEXT Beta1-5.0.3.806+
- SDK: API11 (4.1.0.65) 或 API12 Release (5.0.0.66)

---

## 参考资源

- [MPChart 官方仓库](https://gitee.com/openharmony-tpc/mpchart)
- [HarmonyOS 图表示例](https://developer.huawei.com/consumer/cn/codelabsPortal/carddetails/tutorials_NEXT-PeriodicDataChart)
