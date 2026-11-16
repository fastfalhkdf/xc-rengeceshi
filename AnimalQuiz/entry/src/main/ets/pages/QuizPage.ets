// entry/src/main/ets/pages/QuizPage.ets
import router from '@ohos.router'
import { questions } from '../model/QuestionData'
import { QuestionType, Polarity, DimScores } from '../model/QuizTypes'
import { ProgressIndicator } from '../components/ProgressIndicator'
import { SingleChoice } from '../components/SingleChoice'
import { MultiChoice } from '../components/MultiChoice'
import { JudgeChoice } from '../components/JudgeChoice'
import { RangeChoice } from '../components/RangeChoice'

@Entry
@Component
struct QuizPage {
  @State questionIndex: number = 0
  @State hasAnswered: boolean = false
  @State dimScores: DimScores = new DimScores()
  // Track which questions have been scored (avoids double-counting on back/forward)
  private scored: boolean[] = new Array(8).fill(false)
  // Store raw answer per question
  private answers: (number | number[] | null)[] = new Array(8).fill(null)

  // Build boolean array from stored Multi indices for rendering
  private buildCheckedArray(): boolean[] {
    const optCount = questions[this.questionIndex].options.length
    const result: boolean[] = new Array(optCount).fill(false)
    const stored = this.answers[this.questionIndex] as number[] | null
    if (stored !== null && stored !== undefined) {
      stored.forEach((idx: number) => { result[idx] = true })
    }
    return result
  }

  private accumulateCurrentAnswer(): void {
    // Only accumulate once per question
    if (this.scored[this.questionIndex]) return
    const q = questions[this.questionIndex]
    const answer = this.answers[this.questionIndex]
    if (answer === null) return

    if (q.type === QuestionType.Multi) {
      const indices = answer as number[]
      indices.forEach(i => {
        const score = q.options[i].score
        this.dimScores.add(score[0], score[1])
      })
    } else if (q.type === QuestionType.Range) {
      const value = answer as number
      const idx = value - 1
      const score = q.options[idx].score
      this.dimScores.add(score[0], value)
    } else {
      const idx = answer as number
      const score = q.options[idx].score
      this.dimScores.add(score[0], score[1])
    }
    this.scored[this.questionIndex] = true
  }

  build() {
    Column() {
      // Progress bar
      ProgressIndicator({ total: 8, current: this.questionIndex })

      // Question card
      Column() {
        Text(`第 ${this.questionIndex + 1} / 8 题`)
          .fontSize(12)
          .fontColor('#9CA3AF')
          .margin({ bottom: 12 })

        Text(questions[this.questionIndex].stem)
          .fontSize(16)
          .fontColor('#3D3430')
          .lineHeight(24)
          .width('100%')
          .textAlign(TextAlign.Center)
          .margin({ bottom: 24 })
      }
      .width('90%')
      .borderRadius(16)
      .padding(20)
      .backgroundColor('#FFFFFF')
      .margin({ top: 16, bottom: 20 })

      // Answer area — conditional by type
      if (questions[this.questionIndex].type === QuestionType.Single) {
        SingleChoice({
          options: questions[this.questionIndex].options,
          initialIndex: (this.answers[this.questionIndex] as number) ?? -1,
          onChange: (index: number) => {
            this.answers[this.questionIndex] = index
            this.hasAnswered = true
          }
        })
      } else if (questions[this.questionIndex].type === QuestionType.Multi) {
        MultiChoice({
          options: questions[this.questionIndex].options,
          initialChecked: this.buildCheckedArray(),
          onChange: (indices: number[]) => {
            this.answers[this.questionIndex] = indices
            this.hasAnswered = indices.length > 0
          }
        })
      } else if (questions[this.questionIndex].type === QuestionType.Judge) {
        JudgeChoice({
          options: questions[this.questionIndex].options,
          initialIndex: (this.answers[this.questionIndex] as number) ?? -1,
          onChange: (index: number) => {
            this.answers[this.questionIndex] = index
            this.hasAnswered = true
          }
        })
      } else if (questions[this.questionIndex].type === QuestionType.Range) {
        RangeChoice({
          options: questions[this.questionIndex].options,
          rangeMin: questions[this.questionIndex].rangeMin ?? 1,
          rangeMax: questions[this.questionIndex].rangeMax ?? 5,
          labelLow: questions[this.questionIndex].rangeLabelLow ?? '',
          labelHigh: questions[this.questionIndex].rangeLabelHigh ?? '',
          initialValue: (this.answers[this.questionIndex] as number) ?? 3,
          onChange: (value: number) => {
            this.answers[this.questionIndex] = value
            this.hasAnswered = true
          }
        })
      }

      Blank()

      // Navigation buttons
      Row({ space: 12 }) {
        // Previous button
        if (this.questionIndex > 0) {
          Button('上一题')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FF8C5A')
            .width('35%')
            .height(46)
            .borderRadius(23)
            .backgroundColor('#FFFFFF')
            .border({ width: 2, color: '#FF8C5A' })
            .onClick(() => {
              if (this.questionIndex > 0) {
                this.questionIndex--
                this.hasAnswered = this.answers[this.questionIndex] !== null
              }
            })
        }

        // Next / Result button
        Button(this.questionIndex < 7 ? '下一题' : '查看结果')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .layoutWeight(1)
          .height(46)
          .borderRadius(23)
          .backgroundColor(this.hasAnswered ? '#FF8C5A' : '#D0C8C0')
          .enabled(this.hasAnswered)
          .onClick(() => {
            if (this.questionIndex < 7) {
              this.accumulateCurrentAnswer()
              this.questionIndex++
              this.hasAnswered = this.answers[this.questionIndex] !== null
            } else {
              this.accumulateCurrentAnswer()
              router.pushUrl({
                url: 'pages/ResultPage',
                params: { scoresJSON: this.dimScores.toJSON() }
              })
            }
          })
      }
      .width('80%')
      .justifyContent(FlexAlign.Center)
      .margin({ bottom: 30 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFF8F0')
  }
}
