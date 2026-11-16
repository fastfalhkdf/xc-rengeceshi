// entry/src/main/ets/components/SingleChoice.ets
import { Option } from '../model/QuizTypes'

@Component
export struct SingleChoice {
  @Prop options: Option[] = []
  @Prop initialIndex: number = -1
  @State selectedIndex: number = -1
  onChange: (index: number) => void = () => {}

  aboutToAppear(): void {
    this.selectedIndex = this.initialIndex
  }

  build() {
    Column({ space: 12 }) {
      ForEach(this.options, (opt: Option, i: number) => {
        Row() {
          Text(opt.label)
            .fontSize(14)
            .fontColor(this.selectedIndex === i ? '#FFFFFF' : '#3D3430')
            .width('85%')
        }
        .width('100%')
        .height(52)
        .borderRadius(16)
        .padding({ left: 16, right: 16 })
        .backgroundColor(this.selectedIndex === i ? '#FF8C5A' : '#FFFFFF')
        .border({
          width: 2,
          color: this.selectedIndex === i ? '#FF8C5A' : '#E8E0D8'
        })
        .onClick(() => {
          this.selectedIndex = i
          this.onChange(i)
        })
        .animation({ duration: 100, curve: Curve.EaseInOut })
      })
    }
    .width('100%')
    .padding({ left: 20, right: 20 })
  }
}
