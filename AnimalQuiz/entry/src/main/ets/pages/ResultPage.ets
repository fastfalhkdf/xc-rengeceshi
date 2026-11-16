// entry/src/main/ets/pages/ResultPage.ets
import router from '@ohos.router'
import { DimScores } from '../model/QuizTypes'
import { matchAnimal } from '../model/AnimalData'
import { QuadrantChart } from '../components/QuadrantChart'
import { promptAction } from '@kit.ArkUI'

@Entry
@Component
struct ResultPage {
  @State animalName: string = ''
  @State animalTrait: string = ''
  @State animalDesc: string = ''
  @State animalImage: ResourceStr = ''
  @State animalColor: string = ''
  @State netX: number = 0
  @State netY: number = 0

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, Object>
    const dimScores = DimScores.fromJSON(params['scoresJSON'] as string)
    const scores = dimScores.scores
    this.netX = scores[1] - scores[0]  // Extrovert - Introvert
    this.netY = scores[2] - scores[3]  // Rational - Emotional

    const result = matchAnimal(scores)
    this.animalName = result.name
    this.animalTrait = result.trait
    this.animalDesc = result.description
    this.animalImage = result.image
    this.animalColor = result.color
  }

  build() {
    Column() {
      // Animal illustration
      Image(this.animalImage)
        .width(160)
        .height(160)
        .objectFit(ImageFit.Contain)
        .margin({ top: 30 })
        .transition({ type: TransitionType.Insert, opacity: 0, scale: { x: 0.5, y: 0.5 } })
        .animation({ duration: 500, curve: Curve.EaseOut })

      // Result badge
      Text(`你是${this.animalName}！`)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor('#3D3430')
        .margin({ top: 16 })

      // Trait tag
      Text(this.animalTrait)
        .fontSize(14)
        .fontColor('#FFFFFF')
        .fontWeight(FontWeight.Medium)
        .padding({ left: 16, right: 16, top: 4, bottom: 4 })
        .borderRadius(12)
        .backgroundColor(this.animalColor)
        .margin({ top: 8 })

      // Quadrant chart
      QuadrantChart({ netX: this.netX, netY: this.netY })
        .margin({ top: 20 })

      // Description card
      Text(this.animalDesc)
        .fontSize(14)
        .fontColor('#3D3430')
        .lineHeight(24)
        .padding(20)
        .borderRadius(16)
        .backgroundColor('#FFFFFF')
        .width('88%')
        .margin({ top: 16 })

      Blank()

      // Action buttons
      Row({ space: 16 }) {
        Button('重新测试')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FF8C5A')
          .width('38%')
          .height(46)
          .borderRadius(23)
          .backgroundColor('#FFFFFF')
          .border({ width: 2, color: '#FF8C5A' })
          .onClick(() => {
            router.replaceUrl({ url: 'pages/WelcomePage' })
          })

        Button('分享结果')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .width('38%')
          .height(46)
          .borderRadius(23)
          .backgroundColor('#FF8C5A')
          .onClick(() => {
            const shareText = `我测出来是${this.animalName}（${this.animalTrait}）！来测测你像哪种动物？`
            promptAction.showToast({ message: '已复制分享文本', duration: 2000 })
          })
      }
      .justifyContent(FlexAlign.Center)
      .margin({ bottom: 30 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFF8F0')
    .animation({ duration: 300 })
  }
}
