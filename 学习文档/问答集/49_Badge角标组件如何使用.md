# HarmonyOS Badge角标组件如何使用？消息提示标记指南

## 问题描述

- HarmonyOS 5.0，DevEco Studio 5.0
- 需要在图标上显示未读消息数量
- 不清楚Badge的使用方法
- 希望了解角标组件的最佳实践

## 期望获取的帮助

希望了解HarmonyOS Badge组件的使用方法，实现消息提示标记

---

## 解决方案

### 1. 数字角标

arkts
@Entry
@Component
struct NumberBadgeDemo {
  @State messageCount: number = 5

  build() {
    Column({ space: 24 }) {
      Badge({
        count: this.messageCount,
        position: BadgePosition.RightTop,
        style: { badgeSize: 16, badgeColor: '#ef4444' }
      }) {
        Image($r('app.media.ic_bell'))
          .width(32)
          .height(32)
      }
    }
    .padding(24)
  }
}
```

### 2. 红点角标

arkts
@Entry
@Component
struct DotBadgeDemo {
  @State hasNew: boolean = true

  build() {
    Column({ space: 24 }) {
      Badge({
        value: '',
        position: BadgePosition.RightTop,
        style: { badgeSize: 8, badgeColor: '#ef4444' }
      }) {
        Image($r('app.media.ic_message'))
          .width(32)
          .height(32)
      }
      .visibility(this.hasNew ? Visibility.Visible : Visibility.Hidden)
    }
  }
}
```

### 3. 自定义角标样式

arkts
@Entry
@Component
struct CustomBadgeDemo {
  @State count: number = 99

  build() {
    Column({ space: 24 }) {
      // 超过99显示99+
      Badge({
        count: this.count,
        maxCount: 99,
        position: BadgePosition.RightTop,
        style: {
          badgeSize: 18,
          badgeColor: $r('app.color.primary'),
          fontSize: 10,
          fontWeight: FontWeight.Bold
        }
      }) {
        Column() {
          Image($r('app.media.ic_notification'))
            .width(28)
            .height(28)
        }
        .width(48)
        .height(48)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(24)
        .justifyContent(FlexAlign.Center)
      }
    }
  }
}
```

### 4. 列表项角标

arkts
@Entry
@Component
struct ListBadgeDemo {
  @State items: MenuItem[] = [
    { icon: $r('app.media.ic_message'), title: '消息', badge: 12 },
    { icon: $r('app.media.ic_task'), title: '待办', badge: 3 },
    { icon: $r('app.media.ic_setting'), title: '设置', badge: 0 }
  ]

  build() {
    Column() {
      ForEach(this.items, (item: MenuItem) => {
        Row() {
          Badge({
            count: item.badge,
            position: BadgePosition.RightTop,
            style: { badgeSize: 16, badgeColor: '#ef4444' }
          }) {
            Image(item.icon)
              .width(24)
              .height(24)
              .fillColor($r('app.color.text_primary'))
          }
          .visibility(item.badge > 0 ? Visibility.Visible : Visibility.None)

          if (item.badge === 0) {
            Image(item.icon)
              .width(24)
              .height(24)
              .fillColor($r('app.color.text_primary'))
          }

          Text(item.title)
            .fontSize(16)
            .margin({ left: 16 })
          Blank()
        }
        .width('100%')
        .padding(16)
      })
    }
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .margin(16)
  }
}

interface MenuItem {
  icon: Resource
  title: string
  badge: number
}
```

### 5. 底部导航角标

arkts
@Component
struct TabBarWithBadge {
  @Prop currentIndex: number = 0
  @Prop reminderCount: number = 0

  build() {
    Row() {
      // 首页
      this.TabItem(0, '首页', $r('app.media.ic_home'), 0)
      // 百科
      this.TabItem(1, '百科', $r('app.media.ic_book'), 0)
      // 提醒 - 带角标
      this.TabItem(2, '提醒', $r('app.media.ic_bell'), this.reminderCount)
      // 我的
      this.TabItem(3, '我的', $r('app.media.ic_person'), 0)
    }
    .width('100%')
    .height(56)
    .backgroundColor($r('app.color.surface'))
  }

  @Builder
  TabItem(index: number, title: string, icon: Resource, badge: number) {
    Column({ space: 4 }) {
      if (badge > 0) {
        Badge({
          count: badge,
          position: BadgePosition.RightTop,
          style: { badgeSize: 14, badgeColor: '#ef4444', fontSize: 9 }
        }) {
          Image(icon).width(24).height(24)
            .fillColor(this.currentIndex === index ? $r('app.color.primary') : $r('app.color.text_secondary'))
        }
      } else {
        Image(icon).width(24).height(24)
          .fillColor(this.currentIndex === index ? $r('app.color.primary') : $r('app.color.text_secondary'))
      }
      Text(title).fontSize(10)
        .fontColor(this.currentIndex === index ? $r('app.color.primary') : $r('app.color.text_secondary'))
    }
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }
}
```

### 6. Badge属性说明

| 属性 | 类型 | 说明 |
|------|------|------|
| count | number | 显示数字 |
| value | string | 显示文本 |
| maxCount | number | 最大数字 |
| position | BadgePosition | 位置 |
| style.badgeSize | number | 角标大小 |
| style.badgeColor | ResourceColor | 角标颜色 |
| style.fontSize | number | 字体大小 |

---

**关键点：** count显示数字，maxCount限制最大值，style自定义样式，position控制位置
