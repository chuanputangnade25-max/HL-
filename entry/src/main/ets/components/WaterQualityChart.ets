// 水质参数周期折线图组件
import {
  JArrayList,
  XAxis, XAxisPosition,
  YAxis, AxisDependency,
  EntryOhos, LineDataSet, ILineDataSet, LineData, Mode,
  LineChart, LineChartModel,
  IAxisValueFormatter, AxisBase,
  ChartColorStop
} from '@ohos/mpchart'

// 水质数据点
export interface WaterQualityDataPoint {
  timestamp: number      // 时间戳
  temperature: number    // 温度 (°C)
  ph: number             // pH值
  label?: string         // 显示标签 (如 "周一")
}

// 时间范围类型
export type TimeRange = 'week' | 'month' | 'year'

// X轴标签格式化器
class XAxisLabelFormatter implements IAxisValueFormatter {
  private labels: string[]

  constructor(labels: string[]) {
    this.labels = labels
  }

  getFormattedValue(value: number, axis: AxisBase): string {
    const index = Math.round(value)
    if (index >= 0 && index < this.labels.length) {
      return this.labels[index]
    }
    return ''
  }
}

// 左Y轴标签格式化器（温度）
class TempAxisFormatter implements IAxisValueFormatter {
  getFormattedValue(value: number, axis: AxisBase): string {
    // 将归一化值转回温度 (0-100 -> 20-35°C)
    const temp = 20 + (value / 100) * 15
    return `${temp.toFixed(0)}°`
  }
}

// 右Y轴标签格式化器（pH）
class PhAxisFormatter implements IAxisValueFormatter {
  getFormattedValue(value: number, axis: AxisBase): string {
    // 将归一化值转回pH (0-100 -> 6.0-8.0)
    const ph = 6.0 + (value / 100) * 2.0
    return ph.toFixed(1)
  }
}

@Component
export struct WaterQualityChart {
  // 数据源
  @Prop @Watch('onDataChange') dataPoints: WaterQualityDataPoint[] = []
  // 时间范围
  @Prop @Watch('onTimeRangeChange') timeRange: TimeRange = 'week'
  // 图表高度
  @Prop chartHeight: number = 200

  // 图表模型
  private model: LineChartModel = new LineChartModel()
  // 是否已初始化
  @State private isInitialized: boolean = false

  aboutToAppear() {
    this.initChartModel()
    this.updateChartData()
  }


  // 监听数据变化
  onDataChange(): void {
    if (this.isInitialized) {
      this.updateChartData()
    }
  }

  // 监听时间范围变化
  onTimeRangeChange(): void {
    if (this.isInitialized) {
      this.updateChartData()
    }
  }

  // 初始化图表配置
  private initChartModel(): void {
    // 禁用描述
    this.model.getDescription()?.setEnabled(false)

    // 禁用图例（外部已有图例）
    const legend = this.model.getLegend()
    if (legend) {
      legend.setEnabled(false)
    }

    // 配置X轴
    const xAxis = this.model.getXAxis()
    if (xAxis) {
      xAxis.setPosition(XAxisPosition.BOTTOM)
      xAxis.setDrawGridLines(false)
      xAxis.setDrawAxisLine(false)
      xAxis.setGranularity(1)
      xAxis.setTextColor(0x99FFFFFF)  // 半透明白色文字
      xAxis.setTextSize(12)
    }

    // 配置左Y轴（温度）
    const leftAxis = this.model.getAxisLeft()
    if (leftAxis) {
      leftAxis.setEnabled(true)
      leftAxis.setDrawGridLines(true)
      leftAxis.setGridColor(0x20FFFFFF)     // 淡色网格线
      leftAxis.setDrawAxisLine(false)
      leftAxis.setTextColor(0xFF36e27b)     // 绿色文字（与温度线颜色一致）
      leftAxis.setTextSize(10)
      leftAxis.setAxisMinimum(0)
      leftAxis.setAxisMaximum(100)
      leftAxis.setLabelCount(5, true)
      leftAxis.setValueFormatter(new TempAxisFormatter())
    }

    // 配置右Y轴（pH）
    const rightAxis = this.model.getAxisRight()
    if (rightAxis) {
      rightAxis.setEnabled(true)
      rightAxis.setDrawGridLines(false)
      rightAxis.setDrawAxisLine(false)
      rightAxis.setTextColor(0xFF3b82f6)    // 蓝色文字（与pH线颜色一致）
      rightAxis.setTextSize(10)
      rightAxis.setAxisMinimum(0)
      rightAxis.setAxisMaximum(100)
      rightAxis.setLabelCount(5, true)
      rightAxis.setValueFormatter(new PhAxisFormatter())
    }

    // 交互设置
    this.model.setTouchEnabled(true)
    this.model.setDragEnabled(false)
    this.model.setScaleEnabled(false)
    this.model.setPinchZoom(false)
    this.model.setHighlightPerTapEnabled(true)

    this.isInitialized = true
  }


  // 更新图表数据
  private updateChartData(): void {
    // 如果没有数据，不更新图表（会显示空状态）
    if (this.dataPoints.length === 0) {
      return
    }

    const data = this.dataPoints

    // 设置X轴标签
    const labels = data.map((p: WaterQualityDataPoint) => p.label || '')
    const xAxis = this.model.getXAxis()
    if (xAxis) {
      xAxis.setValueFormatter(new XAxisLabelFormatter(labels))
      xAxis.setLabelCount(labels.length, false)
    }

    // 构建温度数据集（绿色实线，带渐变填充）
    const tempValues = new JArrayList<EntryOhos>()
    for (let i = 0; i < data.length; i++) {
      // 将温度归一化到 0-100 范围用于显示
      const normalizedTemp = ((data[i].temperature - 20) / 15) * 100
      tempValues.add(new EntryOhos(i, Math.max(0, Math.min(100, normalizedTemp))))
    }

    const tempDataSet = new LineDataSet(tempValues, '温度')
    tempDataSet.setMode(Mode.CUBIC_BEZIER)  // 平滑曲线
    tempDataSet.setDrawCircles(false)       // 不绘制数据点圆圈
    tempDataSet.setColorByColor(0xFF36e27b) // 主题绿色
    tempDataSet.setLineWidth(3)
    tempDataSet.setDrawValues(false)
    tempDataSet.setHighLightColor(0xFF36e27b)
    tempDataSet.setAxisDependency(AxisDependency.LEFT)  // 绑定左Y轴

    // 温度线渐变填充
    const tempGradient = new JArrayList<ChartColorStop>()
    tempGradient.add(['#0036e27b', 0.0])    // 底部透明
    tempGradient.add(['#4036e27b', 0.5])    // 中间半透明
    tempGradient.add(['#8036e27b', 1.0])    // 顶部较不透明
    tempDataSet.setGradientFillColor(tempGradient)
    tempDataSet.setDrawFilled(true)

    // 构建pH数据集（蓝色虚线）
    const phValues = new JArrayList<EntryOhos>()
    for (let i = 0; i < data.length; i++) {
      // 将pH归一化到 0-100 范围用于显示 (pH 6.0-8.0 映射到 0-100)
      const normalizedPh = ((data[i].ph - 6.0) / 2.0) * 100
      phValues.add(new EntryOhos(i, Math.max(0, Math.min(100, normalizedPh))))
    }

    const phDataSet = new LineDataSet(phValues, 'pH')
    phDataSet.setMode(Mode.CUBIC_BEZIER)    // 平滑曲线
    phDataSet.setDrawCircles(false)
    phDataSet.setColorByColor(0xFF3b82f6)   // 蓝色
    phDataSet.setLineWidth(2)
    phDataSet.setDrawValues(false)
    phDataSet.setHighLightColor(0xFF3b82f6)
    phDataSet.setAxisDependency(AxisDependency.RIGHT)  // 绑定右Y轴
    // 设置虚线效果
    phDataSet.enableDashedLine(10, 5, 0)
    phDataSet.setDrawFilled(false)

    // 组合数据集
    const dataSets = new JArrayList<ILineDataSet>()
    dataSets.add(tempDataSet)
    dataSets.add(phDataSet)

    const lineData = new LineData(dataSets)
    this.model.setData(lineData)
    this.model.notifyDataSetChanged()
    this.model.invalidate()
  }

  // 检查是否有数据
  private hasData(): boolean {
    return this.dataPoints.length > 0
  }

  build() {
    Column() {
      if (this.hasData()) {
        LineChart({ model: this.model })
          .width('100%')
          .height(this.chartHeight)
          .backgroundColor(Color.Transparent)
      } else {
        // 暂无数据提示
        Column() {
          Text('📊')
            .fontSize(32)
            .margin({ bottom: 8 })
          Text('暂无水质数据')
            .fontSize(14)
            .fontColor(0x99FFFFFF)
          Text('请手动输入或连接蓝牙设备获取数据')
            .fontSize(12)
            .fontColor(0x66FFFFFF)
            .margin({ top: 4 })
        }
        .width('100%')
        .height(this.chartHeight)
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
  }
}
