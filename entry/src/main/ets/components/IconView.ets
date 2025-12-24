// 通用图标组件 - 支持 emoji 和 SVG 图标

import { getIconName, hasIcon } from '../utils/IconMapper'

// 图标资源映射
const ICON_RESOURCES: Record<string, Resource> = {
  'ic_feeding': $r('app.media.ic_feeding'),
  'ic_light': $r('app.media.ic_light'),
  'ic_oxygen': $r('app.media.ic_oxygen'),
  'ic_temperature': $r('app.media.ic_temperature'),
  'ic_water_test': $r('app.media.ic_water_test'),
  'ic_cleaning': $r('app.media.ic_cleaning'),
  'ic_filter': $r('app.media.ic_filter'),
  'ic_medicine': $r('app.media.ic_medicine'),
  'check_circle_fill': $r('app.media.check_circle_fill'),
  'check': $r('app.media.check'),
  'warning': $r('app.media.warning'),
  'close_circle': $r('app.media.close_circle'),
  'document': $r('app.media.document'),
  'ic_search': $r('app.media.ic_search'),
  'bell': $r('app.media.bell'),
}

@Component
export struct IconView {
  @Prop icon: string = ''
  @Prop size: number = 20
  @Prop color: string = ''

  build() {
    if (hasIcon(this.icon)) {
      // 使用 SVG 图标
      Image(this.getIconResource())
        .width(this.size)
        .height(this.size)
        .fillColor(this.color || $r('app.color.text_primary'))
    } else {
      // 使用 emoji
      Text(this.icon)
        .fontSize(this.size)
    }
  }

  getIconResource(): Resource {
    const iconName = getIconName(this.icon)
    if (iconName && ICON_RESOURCES[iconName]) {
      return ICON_RESOURCES[iconName]
    }
    // 默认返回一个图标
    return $r('app.media.info')
  }
}
