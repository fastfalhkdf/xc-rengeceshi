import { Option } from '../model/QuizTypes'

@Component
export struct RangeChoice {
  @Prop options: Option[] = []
  @Prop rangeMin: number = 1
  @Prop rangeMax: number = 5
  @Prop labelLow: string = ''
  @Prop labelHigh: string = ''
  @Prop initialValue: number = 3
  @State sliderValue: number = 3
  onChange: (value: number) => void = () => {}

  aboutToAppear(): void {
    this.sliderValue = this.initialValue
  }

  build() {
    Column({ space: 20 }) {
      // Value display
      Text(this.sliderValue.toString())
        .fontSize(36)
        .fontColor('#FF8C5A')
        .fontWeight(FontWeight.Bold)
        .width('100%')
        .textAlign(TextAlign.Center)

      // Slider
      Slider({
        value: this.sliderValue,
        min: this.rangeMin,
        max: this.rangeMax,
        step: 1,
        style: SliderStyle.OutSet
      })
        .width('80%')
        .blockColor('#FF8C5A')
        .trackColor('#E8E0D8')
        .selectedColor('#FF8C5A')
        .onChange((value: number) => {
          this.sliderValue = value
          this.onChange(value)
        })

      // Endpoint labels
      Row() {
        Text(this.labelLow)
          .fontSize(12)
          .fontColor('#9CA3AF')
        Blank()
        Text(this.labelHigh)
          .fontSize(12)
          .fontColor('#9CA3AF')
      }
      .width('80%')
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 20 })
    .alignItems(HorizontalAlign.Center)
  }
}
