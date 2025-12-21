// 更多提醒功能页面
import { router } from '@kit.ArkUI'
import { ReminderType, reminderStore } from '../../model/ReminderModel'

@Entry
@Component
struct MoreRemindersPage {
  @State categories: string[] = []
  @State searchText: string = ''

  aboutToAppear() {
    this.categories = reminderStore.getReminderCategories()
  }

  getRemindersByCategory(category: string): ReminderType[] {
    let types = reminderStore.getReminderTypesByCategory(category)
    if (this.searchText.trim() !== '') {
      const keyword = this.searchText.toLowerCase()
      types = types.filter((t: ReminderType) =>
        t.name.toLowerCase().includes(keyword) ||
        t.description.toLowerCase().includes(keyword)
      )
    }
    return types
  }

  build() {
    Column() {
      this.HeaderSection()
      this.SearchSection()
      Scroll() {
        Column() {
          ForEach(this.categories, (category: string) => {
            this.CategorySection(category)
          })
        }
        .width('100%')
        .padding({ bottom: 100 })
        .alignItems(HorizontalAlign.Start)
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }

  @Builder
  HeaderSection() {
    Row() {
      Row() {
        Text('←')
          .fontSize(24)
          .fontColor($r('app.color.text_primary'))
      }
      .width(40)
      .height(40)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        router.back()
      })

      Text('更多提醒功能')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)
        .textAlign(TextAlign.Center)

      Row().width(40).height(40)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 48, bottom: 8 })
  }

  @Builder
  SearchSection() {
    Row() {
      Text('🔍')
        .fontSize(16)
        .fontColor($r('app.color.text_secondary'))
      TextInput({ placeholder: '搜索提醒类型...', text: this.searchText })
        .layoutWeight(1)
        .height(40)
        .fontSize(14)
        .backgroundColor(Color.Transparent)
        .placeholderColor($r('app.color.text_secondary'))
        .fontColor($r('app.color.text_primary'))
        .margin({ left: 8 })
        .onChange((value: string) => {
          this.searchText = value
        })
    }
    .width('100%')
    .padding({ left: 16, right: 16 })
    .margin({ left: 16, right: 16, top: 16 })
    .backgroundColor($r('app.color.surface'))
    .borderRadius(12)
  }

  @Builder
  CategorySection(category: string) {
    Column() {
      Text(category)
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 12 })

      Column() {
        ForEach(this.getRemindersByCategory(category), (type: ReminderType, index: number) => {
          Column() {
            if (index > 0) {
              Divider().color($r('app.color.divider'))
            }
            this.ReminderTypeItem(type)
          }
        })
      }
      .width('100%')
      .backgroundColor($r('app.color.surface'))
      .borderRadius(16)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 24 })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  ReminderTypeItem(type: ReminderType) {
    Row() {
      Column() {
        Text(type.icon).fontSize(20)
      }
      .width(40)
      .height(40)
      .backgroundColor(type.iconColor + '20')
      .borderRadius(20)
      .justifyContent(FlexAlign.Center)

      Column() {
        Text(type.name)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
        Text(type.description)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 4 })
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 12 })

      if (reminderStore.isTypeEnabled(type.id)) {
        Text('已启用')
          .fontSize(12)
          .fontColor($r('app.color.primary'))
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .backgroundColor('#36e27b20')
          .borderRadius(8)
      } else {
        Text('➕')
          .fontSize(18)
          .fontColor($r('app.color.primary'))
      }
    }
    .width('100%')
    .padding(16)
    .onClick(() => {
      if (!reminderStore.isTypeEnabled(type.id)) {
        reminderStore.enableReminderType(type.id)
      }
      // 可以跳转到详细配置页面
      // router.pushUrl({ url: 'pages/reminder/ReminderConfigPage', params: { typeId: type.id } })
    })
  }
}
