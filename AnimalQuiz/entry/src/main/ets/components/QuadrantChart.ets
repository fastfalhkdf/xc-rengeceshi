// entry/src/main/ets/components/QuadrantChart.ets

@Component
export struct QuadrantChart {
  @Prop netX: number = 0
  @Prop netY: number = 0

  build() {
    Column({ space: 4 }) {
      Text('理性 ↑')
        .fontSize(10).fontColor('#9CA3AF')

      Row({ space: 4 }) {
        Text('内向 ←')
          .fontSize(10).fontColor('#9CA3AF')

        // Quadrant grid
        Column({ space: 0 }) {
          Row({ space: 0 }) {
            // Top-left: 猫
            Column() {
              Text('猫').fontSize(9).fontColor('#A78BFA')
              if (this.netX <= 0 && this.netY > 0) {
                Text('●').fontSize(14).fontColor('#FF8C5A')
              }
            }
            .width(80).height(80)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            .backgroundColor('#F8F0FF')
            .border({ width: 0.5, color: '#E8E0D8' })

            // Top-right: 狐狸
            Column() {
              Text('狐狸').fontSize(9).fontColor('#34D399')
              if (this.netX > 0 && this.netY > 0) {
                Text('●').fontSize(14).fontColor('#FF8C5A')
              }
            }
            .width(80).height(80)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            .backgroundColor('#F0FFF8')
            .border({ width: 0.5, color: '#E8E0D8' })
          }

          Row({ space: 0 }) {
            // Bottom-left: 熊猫
            Column() {
              Text('熊猫').fontSize(9).fontColor('#9CA3AF')
              if (this.netX <= 0 && this.netY <= 0) {
                Text('●').fontSize(14).fontColor('#FF8C5A')
              }
            }
            .width(80).height(80)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            .backgroundColor('#F5F5F5')
            .border({ width: 0.5, color: '#E8E0D8' })

            // Bottom-right: 狗
            Column() {
              Text('狗').fontSize(9).fontColor('#FBBF24')
              if (this.netX > 0 && this.netY <= 0) {
                Text('●').fontSize(14).fontColor('#FF8C5A')
              }
            }
            .width(80).height(80)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            .backgroundColor('#FFFDF0')
            .border({ width: 0.5, color: '#E8E0D8' })
          }
        }
        .border({ width: 2, color: '#E8E0D8', style: BorderStyle.Solid })
        .borderRadius(16)

        Text('→ 外向')
          .fontSize(10).fontColor('#9CA3AF')
      }
      .alignItems(VerticalAlign.Center)

      Text('↓ 感性')
        .fontSize(10).fontColor('#9CA3AF')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
    .padding({ left: 20, right: 20, top: 8, bottom: 8 })
  }
}
