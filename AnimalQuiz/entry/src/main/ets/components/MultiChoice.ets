// entry/src/main/ets/components/MultiChoice.ets
import { Option } from '../model/QuizTypes'

@Component
export struct MultiChoice {
  @Prop options: Option[] = []
  @Prop initialChecked: boolean[] = []
  @State checked: boolean[] = []
  onChange: (indices: number[]) => void = () => {}

  aboutToAppear(): void {
    const n = this.options.length
    if (this.initialChecked.length > 0) {
      const arr: boolean[] = new Array(n)
      for (let i = 0; i < n; i++) {
        arr[i] = this.initialChecked[i] || false
      }
      this.checked = arr
    } else {
      this.checked = new Array(n).fill(false)
    }
  }

  build() {
    Column({ space: 12 }) {
      ForEach(this.options, (opt: Option, i: number) => {
        Row() {
          // Checkbox indicator
          Row() {
            if (this.checked[i]) {
              Text('✓')
                .fontSize(14)
                .fontColor('#FFFFFF')
                .fontWeight(FontWeight.Bold)
            }
          }
          .width(22)
          .height(22)
          .borderRadius(6)
          .backgroundColor(this.checked[i] ? '#FF8C5A' : '#E8E0D8')
          .justifyContent(FlexAlign.Center)

          Text(opt.label)
            .fontSize(14)
            .fontColor('#3D3430')
            .margin({ left: 12 })
        }
        .width('100%')
        .height(52)
        .borderRadius(16)
        .padding({ left: 16, right: 16 })
        .backgroundColor(this.checked[i] ? '#FFF5E6' : '#FFFFFF')
        .border({
          width: 2,
          color: this.checked[i] ? '#FF8C5A' : '#E8E0D8'
        })
        .onClick(() => {
          this.checked[i] = !this.checked[i]
          const selected: number[] = []
          this.checked.forEach((v, idx) => { if (v) selected.push(idx) })
          this.onChange(selected)
        })
        .animation({ duration: 100, curve: Curve.EaseInOut })
      })
    }
    .width('100%')
    .padding({ left: 20, right: 20 })
  }
}
