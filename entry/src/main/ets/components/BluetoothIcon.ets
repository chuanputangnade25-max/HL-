/**
 * 蓝牙图标组件
 * 根据连接状态显示不同颜色
 */

@Component
export struct BluetoothIcon {
  @Prop isConnected: boolean = false
  @Prop hasBoundDevice: boolean = false
  @Prop iconSize: number = 20

  build() {
    if (this.hasBoundDevice) {
      Stack() {
        // 图标背景
        Circle()
          .width(this.iconSize + 8)
          .height(this.iconSize + 8)
          .fill(this.isConnected ? '#36e27b20' : '#36e27b20')

        // 蓝牙图标
        Image($r('app.media.ic_bluetooth'))
          .width(this.iconSize)
          .height(this.iconSize)
          .fillColor(this.isConnected ? '#36e27b' : '#6b7280')
      }
    }
  }
}

/**
 * 蓝牙状态指示器（带文字）
 */
@Component
export struct BluetoothStatusIndicator {
  @Prop isConnected: boolean = false
  @Prop hasBoundDevice: boolean = false
  @Prop deviceName: string = ''

  build() {
    if (this.hasBoundDevice) {
      Row({ space: 8 }) {
        BluetoothIcon({
          isConnected: this.isConnected,
          hasBoundDevice: true,
          iconSize: 16
        })

        Text(this.isConnected ? (this.deviceName || '已连接') : '未连接')
          .fontSize(12)
          .fontColor(this.isConnected ? '#36e27b' : '#6b7280')
      }
      .padding({ left: 8, right: 12, top: 4, bottom: 4 })
      .backgroundColor('#1a3d2a')
      .borderRadius(12)
    }
  }
}
