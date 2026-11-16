// entry/src/main/ets/pages/WelcomePage.ets
import router from '@ohos.router'

@Entry
@Component
struct WelcomePage {
  build() {
    Column() {
      // Hero area
      Column({ space: 16 }) {
        // Title
        Text('你是哪种动物？')
          .fontSize(28)
          .fontColor('#3D3430')
          .fontWeight(FontWeight.Bold)

        // Subtitle
        Text('回答几个简单的问题\n发现你内心深处的动物灵魂')
          .fontSize(14)
          .fontColor('#9CA3AF')
          .textAlign(TextAlign.Center)
          .lineHeight(22)

        // Animal group placeholder
        Row({ space: 8 }) {
          Text('🐱').fontSize(40)
          Text('🐶').fontSize(40)
          Text('🦊').fontSize(40)
          Text('🐼').fontSize(40)
        }
        .margin({ top: 16 })
      }
      .width('100%')
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)

      // Start button
      Button('开始测试')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .width('80%')
        .height(52)
        .borderRadius(26)
        .backgroundColor('#FF8C5A')
        .margin({ bottom: 40 })
        .onClick(() => {
          router.pushUrl({
            url: 'pages/QuizPage'
          })
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFF8F0')
  }
}
