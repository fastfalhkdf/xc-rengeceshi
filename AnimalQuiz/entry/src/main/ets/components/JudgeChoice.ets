// entry/src/main/ets/components/JudgeChoice.ets
import { Option } from '../model/QuizTypes'

@Component
export struct JudgeChoice {
  @Prop options: Option[] = []
  @Prop initialIndex: number = -1
  @State selectedIndex: number = -1
  onChange: (index: number) => void = () => {}

  aboutToAppear(): void {
    this.selectedIndex = this.initialIndex
  }

  build() {
    Row({ space: 20 }) {
      // "是" button
      Row() {
        Text('✓')
          .fontSize(22)
          .fontColor(this.selectedIndex === 0 ? '#FFFFFF' : '#34D399')
          .fontWeight(FontWeight.Bold)
        Text('是')
          .fontSize(16)
          .fontColor(this.selectedIndex === 0 ? '#FFFFFF' : '#34D399')
          .fontWeight(FontWeight.Medium)
          .margin({ left: 8 })
      }
      .width('42%')
      .height(64)
      .borderRadius(24)
      .backgroundColor(this.selectedIndex === 0 ? '#34D399' : '#FFFFFF')
      .border({ width: 2, color: '#34D399' })
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        this.selectedIndex = 0
        this.onChange(0)
      })
      .animation({ duration: 100 })

      // "否" button
      Row() {
        Text('✗')
          .fontSize(22)
          .fontColor(this.selectedIndex === 1 ? '#FFFFFF' : '#F87171')
          .fontWeight(FontWeight.Bold)
        Text('否')
          .fontSize(16)
          .fontColor(this.selectedIndex === 1 ? '#FFFFFF' : '#F87171')
          .fontWeight(FontWeight.Medium)
          .margin({ left: 8 })
      }
      .width('42%')
      .height(64)
      .borderRadius(24)
      .backgroundColor(this.selectedIndex === 1 ? '#F87171' : '#FFFFFF')
      .border({ width: 2, color: '#F87171' })
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        this.selectedIndex = 1
        this.onChange(1)
      })
      .animation({ duration: 100 })
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .padding({ left: 20, right: 20 })
  }
}
