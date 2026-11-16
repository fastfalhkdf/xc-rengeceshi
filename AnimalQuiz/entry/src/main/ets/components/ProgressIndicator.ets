// entry/src/main/ets/components/ProgressIndicator.ets
@Component
export struct ProgressIndicator {
  @Prop total: number = 8
  @Prop current: number = 0  // 0-indexed
  private indices: number[] = [0, 1, 2, 3, 4, 5, 6, 7]

  build() {
    Row({ space: 4 }) {
      ForEach(this.indices, (i: number) => {
        Row()
          .width('8%')
          .height(6)
          .borderRadius(3)
          .backgroundColor(i <= this.current ? '#87CEEB' : '#E0E0E0')
          .animation({ duration: 200, curve: Curve.EaseInOut })
      }, (i: number): string => i.toString())
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 16, bottom: 8 })
    .justifyContent(FlexAlign.SpaceEvenly)
  }
}
