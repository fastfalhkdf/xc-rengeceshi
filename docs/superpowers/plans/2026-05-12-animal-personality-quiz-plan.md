# Animal Personality Quiz — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a "Which Animal Are You?" personality quiz app for HarmonyOS with 3 pages, 4 question types, 2D scoring, and share/retake.

**Architecture:** @State-driven per-page ArkTS app. WelcomePage → QuizPage (reused 8 times via index) → ResultPage. Each question type is a separate `@Component`. Scoring accumulates across questions via router params. No singleton ViewModel — state flows through page parameters.

**Tech Stack:** HarmonyOS ArkTS, DevEco Studio, `@ohos.router`, `@ohos.systemShare`

**Pre-requisite:** Create a new HarmonyOS project in DevEco Studio (File → New → Create Project → Empty Ability). The project name is `AnimalQuiz`. After creation, the `ets/` directory structure will exist at `entry/src/main/ets/`.

---

## File Structure

```
entry/src/main/ets/
├── pages/
│   ├── WelcomePage.ets
│   ├── QuizPage.ets
│   └── ResultPage.ets
├── components/
│   ├── ProgressIndicator.ets
│   ├── SingleChoice.ets
│   ├── MultiChoice.ets
│   ├── JudgeChoice.ets
│   ├── RangeChoice.ets
│   └── QuadrantChart.ets
├── model/
│   ├── QuizTypes.ets
│   ├── QuestionData.ets
│   └── AnimalData.ets
└── entryability/
    └── EntryAbility.ets
```

**Execution order:** Tasks 1–3 (model layer) first, then Tasks 4–9 (components), then Tasks 10–12 (pages), then Task 13 (wiring EntryAbility). Model files must exist before components reference them. Components must exist before pages import them.

---

### Task 1: QuizTypes — Enums and Interfaces

**Files:**
- Create: `entry/src/main/ets/model/QuizTypes.ets`

- [ ] **Step 1: Write the type definitions**

```typescript
// entry/src/main/ets/model/QuizTypes.ets

export enum Polarity {
  Introvert = 0,
  Extrovert = 1,
  Rational = 2,
  Emotional = 3
}

export enum QuestionType {
  Single = 0,
  Multi = 1,
  Judge = 2,
  Range = 3
}

export interface Option {
  label: string
  score: [Polarity, number]
  // Range type: slider index → [Polarity, value] mapping
  rangeScores?: [Polarity, number][]
}

export interface Question {
  id: number
  type: QuestionType
  stem: string
  options: Option[]
  // Range-specific
  rangeMin?: number
  rangeMax?: number
  rangeLabelLow?: string
  rangeLabelHigh?: string
}

export interface AnimalResult {
  name: string
  trait: string
  description: string
  image: ResourceStr
  color: string
}

// Accumulated dimension scores passed between pages
export class DimScores {
  scores: number[] = [0, 0, 0, 0]  // index = Polarity enum value

  add(polarity: Polarity, value: number): void {
    this.scores[polarity] += value
  }

  get(polarity: Polarity): number {
    return this.scores[polarity]
  }

  // Serialize to JSON string for router params
  toJSON(): string {
    return JSON.stringify(this.scores)
  }

  // Deserialize from router params
  static fromJSON(json: string): DimScores {
    const d = new DimScores()
    d.scores = JSON.parse(json) as number[]
    return d
  }
}
```

- [ ] **Step 2: Verify by building in DevEco Studio**

Build → Build Hap(s). Expected: Build SUCCESS. No type errors.

- [ ] **Step 3: Commit**

```bash
git add entry/src/main/ets/model/QuizTypes.ets
git commit -m "feat: add QuizTypes — enums, interfaces, and DimScores accumulator"
```

---

### Task 2: QuestionData — 8 Questions with Scoring

**Files:**
- Create: `entry/src/main/ets/model/QuestionData.ets`

- [ ] **Step 1: Write the 8-question dataset**

```typescript
// entry/src/main/ets/model/QuestionData.ets
import { Question, QuestionType, Polarity } from './QuizTypes'

export const questions: Question[] = [
  // Q1 — Single choice, Intro/Extrovert
  {
    id: 1,
    type: QuestionType.Single,
    stem: '周末你最想怎么度过？',
    options: [
      { label: '一个人安静地看书或看电影', score: [Polarity.Introvert, 3] },
      { label: '约一两个好友小聚', score: [Polarity.Extrovert, 1] },
      { label: '参加热闹的派对或活动', score: [Polarity.Extrovert, 3] },
      { label: '宅在家里放松休息', score: [Polarity.Introvert, 1] }
    ]
  },
  // Q2 — Multi choice, Intro/Extrovert
  {
    id: 2,
    type: QuestionType.Multi,
    stem: '以下哪些描述符合你？（可多选）',
    options: [
      { label: '我喜欢独处，独处让我恢复能量', score: [Polarity.Introvert, 2] },
      { label: '聚会和社交让我充满活力', score: [Polarity.Extrovert, 2] },
      { label: '社交后我需要一段安静时间来恢复', score: [Polarity.Introvert, 2] },
      { label: '我经常主动组织朋友聚会', score: [Polarity.Extrovert, 2] }
    ]
  },
  // Q3 — Judge, Rational/Emotional
  {
    id: 3,
    type: QuestionType.Judge,
    stem: '做重大决定时，我更依赖逻辑分析而非直觉。',
    options: [
      { label: '是', score: [Polarity.Rational, 3] },
      { label: '否', score: [Polarity.Emotional, 3] }
    ]
  },
  // Q4 — Range, Intro/Extrovert
  {
    id: 4,
    type: QuestionType.Range,
    stem: '我喜欢成为众人关注的焦点。',
    options: [
      { label: '1', score: [Polarity.Introvert, 2] },
      { label: '2', score: [Polarity.Introvert, 1] },
      { label: '3', score: [Polarity.Extrovert, 1] },
      { label: '4', score: [Polarity.Extrovert, 2] },
      { label: '5', score: [Polarity.Extrovert, 3] }
    ],
    rangeMin: 1,
    rangeMax: 5,
    rangeLabelLow: '完全不符合',
    rangeLabelHigh: '完全符合'
  },
  // Q5 — Single choice, Rational/Emotional
  {
    id: 5,
    type: QuestionType.Single,
    stem: '朋友向你倾诉烦恼，你通常会怎么做？',
    options: [
      { label: '分析问题，给出具体建议', score: [Polarity.Rational, 3] },
      { label: '先安慰，让TA感觉被理解', score: [Polarity.Emotional, 3] },
      { label: '帮TA梳理事情的来龙去脉', score: [Polarity.Rational, 1] },
      { label: '分享自己类似的经历和感受', score: [Polarity.Emotional, 1] }
    ]
  },
  // Q6 — Multi choice, Rational/Emotional
  {
    id: 6,
    type: QuestionType.Multi,
    stem: '你看重一个人身上的哪些品质？（可多选）',
    options: [
      { label: '逻辑清晰、思维严谨', score: [Polarity.Rational, 2] },
      { label: '有同理心、善解人意', score: [Polarity.Emotional, 2] },
      { label: '实事求是、客观公正', score: [Polarity.Rational, 2] },
      { label: '情感丰富、有艺术气质', score: [Polarity.Emotional, 2] }
    ]
  },
  // Q7 — Judge, Intro/Extrovert
  {
    id: 7,
    type: QuestionType.Judge,
    stem: '社交聚会结束后，我感到精力充沛而不是疲惫。',
    options: [
      { label: '是', score: [Polarity.Extrovert, 3] },
      { label: '否', score: [Polarity.Introvert, 3] }
    ]
  },
  // Q8 — Range, Rational/Emotional
  {
    id: 8,
    type: QuestionType.Range,
    stem: '看电影或听音乐时，我很容易被感动落泪。',
    options: [
      { label: '1', score: [Polarity.Rational, 2] },
      { label: '2', score: [Polarity.Rational, 1] },
      { label: '3', score: [Polarity.Emotional, 1] },
      { label: '4', score: [Polarity.Emotional, 2] },
      { label: '5', score: [Polarity.Emotional, 3] }
    ],
    rangeMin: 1,
    rangeMax: 5,
    rangeLabelLow: '从不',
    rangeLabelHigh: '总是'
  }
]
```

- [ ] **Step 2: Verify build**

Build → Build Hap(s). Expected: Build SUCCESS.

- [ ] **Step 3: Commit**

```bash
git add entry/src/main/ets/model/QuestionData.ets
git commit -m "feat: add QuestionData — 8 questions with polarity scoring"
```

---

### Task 3: AnimalData — 4 Animals with Descriptions

**Files:**
- Create: `entry/src/main/ets/model/AnimalData.ets`

- [ ] **Step 1: Write animal result data**

```typescript
// entry/src/main/ets/model/AnimalData.ets
import { AnimalResult } from './QuizTypes'

export const animals: AnimalResult[] = [
  {
    name: '猫',
    trait: '独立优雅',
    description: '你像猫一样，拥有独立而优雅的灵魂。你喜欢独处的时光，在安静中思考和沉淀。你理性而敏锐，习惯用逻辑分析世界，不轻易被情绪左右。你珍惜自己的空间，对生活品质有自己的坚持。在人群中你或许不是最喧闹的那个，但你的从容和智慧总能吸引真正懂你的人。',
    image: $r('app.media.cat'),
    color: '#A78BFA'
  },
  {
    name: '狗',
    trait: '忠诚外向',
    description: '你像狗一样，拥有一颗热情而忠诚的心。你是朋友中的小太阳，总能带动气氛、传递温暖。你重视感情，对在乎的人毫无保留地付出。你的快乐来自与人连接，你的能量在人群中绽放。你相信真心换真心，用真诚和活力感染身边的每一个人。',
    image: $r('app.media.dog'),
    color: '#FBBF24'
  },
  {
    name: '狐狸',
    trait: '机智谨慎',
    description: '你像狐狸一样，机智灵活、善于思考。你在社交中游刃有余，但内心始终保持着理性和冷静。你擅长权衡利弊，在复杂局面中快速找到最优解。你的敏锐让你总能先人一步洞察本质，你的谨慎让你很少犯同样的错误。你是团队中的智囊，用智慧赢得尊重。',
    image: $r('app.media.fox'),
    color: '#34D399'
  },
  {
    name: '熊猫',
    trait: '温和佛系',
    description: '你像熊猫一样，温和随性、内心平和。你不争不抢，按照自己的节奏生活。你对世界充满善意，总能以包容的心态看待人与事。你的情感细腻而丰富，容易被美好的事物打动。你相信顺其自然，不刻意不强求。在快节奏的世界里，你是一股温柔而坚定的清流。',
    image: $r('app.media.panda'),
    color: '#9CA3AF'
  }
]

import { Polarity } from './QuizTypes'

// Determine which animal matches based on accumulated dimension scores
export function matchAnimal(dimScores: number[]): AnimalResult {
  const netX = dimScores[Polarity.Extrovert] - dimScores[Polarity.Introvert]
  const netY = dimScores[Polarity.Rational] - dimScores[Polarity.Emotional]

  // netX > 0 → Extrovert, netY > 0 → Rational
  if (netX > 0 && netY > 0)  return animals[2]  // 狐狸
  if (netX > 0 && netY <= 0) return animals[1]  // 狗
  if (netX <= 0 && netY > 0) return animals[0]  // 猫
  return animals[3]                                // 熊猫
}
```

- [ ] **Step 2: Place animal images**

Copy 4 PNG images into `entry/src/main/resources/base/media/`:
- `cat.png` — Q-style cat illustration
- `dog.png` — Q-style dog illustration
- `fox.png` — Q-style fox illustration
- `panda.png` — Q-style panda illustration

(Use placeholder colored circles if actual illustrations not yet ready; DevEco Studio accepts any valid PNG.)

- [ ] **Step 3: Verify build**

Build → Build Hap(s). Expected: Build SUCCESS.

- [ ] **Step 4: Commit**

```bash
git add entry/src/main/ets/model/AnimalData.ets entry/src/main/resources/base/media/
git commit -m "feat: add AnimalData — 4 animals, descriptions, and matchAnimal algorithm"
```

---

### Task 4: ProgressIndicator Component

**Files:**
- Create: `entry/src/main/ets/components/ProgressIndicator.ets`

- [ ] **Step 1: Write the component**

```typescript
// entry/src/main/ets/components/ProgressIndicator.ets
@Component
export struct ProgressIndicator {
  @Prop total: number = 8
  @Prop current: number = 0  // 0-indexed

  build() {
    Row({ space: 4 }) {
      ForEach(Array.from({ length: this.total }, (_, i) => i), (i: number) => {
        Row()
          .width('8%')
          .height(6)
          .borderRadius(3)
          .backgroundColor(i <= this.current ? '#87CEEB' : '#E0E0E0')
          .animation({ duration: 200, curve: Curve.EaseInOut })
      })
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 16, bottom: 8 })
    .justifyContent(FlexAlign.SpaceEvenly)
  }
}
```

- [ ] **Step 2: Verify build**

Build → Build Hap(s). Expected: Build SUCCESS.

- [ ] **Step 3: Commit**

```bash
git add entry/src/main/ets/components/ProgressIndicator.ets
git commit -m "feat: add ProgressIndicator — 8-segment progress bar"
```

---

### Task 5: SingleChoice Component

**Files:**
- Create: `entry/src/main/ets/components/SingleChoice.ets`

- [ ] **Step 1: Write the component**

```typescript
// entry/src/main/ets/components/SingleChoice.ets
import { Option } from '../model/QuizTypes'

@Component
export struct SingleChoice {
  @Prop options: Option[] = []
  @State selectedIndex: number = -1
  onChange: (index: number) => void = () => {}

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
```

- [ ] **Step 2: Verify build**

Build → Build Hap(s). Expected: Build SUCCESS.

- [ ] **Step 3: Commit**

```bash
git add entry/src/main/ets/components/SingleChoice.ets
git commit -m "feat: add SingleChoice — radio-style option buttons"
```

---

### Task 6: MultiChoice Component

**Files:**
- Create: `entry/src/main/ets/components/MultiChoice.ets`

- [ ] **Step 1: Write the component**

```typescript
// entry/src/main/ets/components/MultiChoice.ets
import { Option } from '../model/QuizTypes'

@Component
export struct MultiChoice {
  @Prop options: Option[] = []
  @State checked: boolean[] = []
  onChange: (indices: number[]) => void = () => {}

  aboutToAppear(): void {
    this.checked = new Array(this.options.length).fill(false)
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
```

- [ ] **Step 2: Verify build**

Build → Build Hap(s). Expected: Build SUCCESS.

- [ ] **Step 3: Commit**

```bash
git add entry/src/main/ets/components/MultiChoice.ets
git commit -m "feat: add MultiChoice — checkbox card options"
```

---

### Task 7: JudgeChoice Component

**Files:**
- Create: `entry/src/main/ets/components/JudgeChoice.ets`

- [ ] **Step 1: Write the component**

```typescript
// entry/src/main/ets/components/JudgeChoice.ets
import { Option } from '../model/QuizTypes'

@Component
export struct JudgeChoice {
  @Prop options: Option[] = []
  @State selectedIndex: number = -1
  onChange: (index: number) => void = () => {}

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
```

- [ ] **Step 2: Verify build**

Build → Build Hap(s). Expected: Build SUCCESS.

- [ ] **Step 3: Commit**

```bash
git add entry/src/main/ets/components/JudgeChoice.ets
git commit -m "feat: add JudgeChoice — yes/no toggle buttons"
```

---

### Task 8: RangeChoice Component

**Files:**
- Create: `entry/src/main/ets/components/RangeChoice.ets`

- [ ] **Step 1: Write the component**

```typescript
// entry/src/main/ets/components/RangeChoice.ets
import { Option } from '../model/QuizTypes'

@Component
export struct RangeChoice {
  @Prop options: Option[] = []
  @Prop rangeMin: number = 1
  @Prop rangeMax: number = 5
  @Prop labelLow: string = ''
  @Prop labelHigh: string = ''
  @State sliderValue: number = 3
  onChange: (value: number) => void = () => {}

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
```

- [ ] **Step 2: Verify build**

Build → Build Hap(s). Expected: Build SUCCESS.

- [ ] **Step 3: Commit**

```bash
git add entry/src/main/ets/components/RangeChoice.ets
git commit -m "feat: add RangeChoice — slider with endpoint labels"
```

---

### Task 9: QuadrantChart Component

**Files:**
- Create: `entry/src/main/ets/components/QuadrantChart.ets`

- [ ] **Step 1: Write the Canvas-based quadrant chart**

```typescript
// entry/src/main/ets/components/QuadrantChart.ets

@Component
export struct QuadrantChart {
  @Prop netX: number = 0  // Extrovert - Introvert
  @Prop netY: number = 0  // Rational - Emotional

  // Normalize to 0..1 range for dot positioning
  private normalizeX(): number {
    return 0.5 + (this.netX / 30) * 0.4
  }
  private normalizeY(): number {
    return 0.5 - (this.netY / 30) * 0.4
  }

  build() {
    Column() {
      Canvas(this.renderQuadrant)
        .width('100%')
        .height(220)
    }
    .width('100%')
    .padding({ left: 20, right: 20 })
  }

  private renderQuadrant = (context: CanvasRenderingContext2D): void => {
    const w = context.width
    const h = context.height
    const cx = w / 2
    const cy = h / 2

    // Background circle
    context.beginPath()
    context.arc(cx, cy, Math.min(cx, cy) - 16, 0, Math.PI * 2)
    context.fillStyle = '#FFFFFF'
    context.fill()
    context.strokeStyle = '#E8E0D8'
    context.lineWidth = 2
    context.stroke()

    // Cross axis
    context.beginPath()
    context.moveTo(cx, 16)
    context.lineTo(cx, h - 16)
    context.moveTo(16, cy)
    context.lineTo(w - 16, cy)
    context.strokeStyle = '#E8E0D8'
    context.lineWidth = 1
    context.stroke()

    // Axis labels
    context.font = '10fp'
    context.fillStyle = '#9CA3AF'
    context.textAlign = 'center'
    context.fillText('理性', cx, 14)
    context.fillText('感性', cx, h - 4)
    context.textAlign = 'left'
    context.fillText('内向', 4, cy + 4)
    context.textAlign = 'right'
    context.fillText('外向', w - 4, cy + 4)

    // Quadrant labels
    context.font = '9fp'
    context.fillStyle = '#D0C8C0'
    context.textAlign = 'center'
    context.fillText('猫', cx - 40, cy - 20)
    context.fillText('狐狸', cx + 40, cy - 20)
    context.fillText('熊猫', cx - 40, cy + 28)
    context.fillText('狗', cx + 40, cy + 28)

    // User dot
    const dx = this.normalizeX() * w
    const dy = this.normalizeY() * h
    context.beginPath()
    context.arc(dx, dy, 8, 0, Math.PI * 2)
    context.fillStyle = '#FF8C5A'
    context.fill()
    context.strokeStyle = '#FFFFFF'
    context.lineWidth = 2
    context.stroke()
  }
}
```

- [ ] **Step 2: Verify build**

Build → Build Hap(s). Expected: Build SUCCESS.

- [ ] **Step 3: Commit**

```bash
git add entry/src/main/ets/components/QuadrantChart.ets
git commit -m "feat: add QuadrantChart — Canvas 2D quadrant visualization"
```

---

### Task 10: WelcomePage

**Files:**
- Create: `entry/src/main/ets/pages/WelcomePage.ets`

- [ ] **Step 1: Write the welcome page**

```typescript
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
```

- [ ] **Step 2: Verify build**

Build → Build Hap(s). Expected: Build SUCCESS.

- [ ] **Step 3: Commit**

```bash
git add entry/src/main/ets/pages/WelcomePage.ets
git commit -m "feat: add WelcomePage — hero area with start button"
```

---

### Task 11: QuizPage

**Files:**
- Create: `entry/src/main/ets/pages/QuizPage.ets`

- [ ] **Step 1: Write the quiz page**

```typescript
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
  // Store raw answer per question (so scores accumulate exactly once on advance)
  private answers: (number | number[] | null)[] = new Array(8).fill(null)

  private accumulateCurrentAnswer(): void {
    const q = questions[this.questionIndex]
    const answer = this.answers[this.questionIndex]
    if (answer === null) return

    if (q.type === QuestionType.Multi) {
      const indices = answer as number[]
      indices.forEach(i => {
        const [pol, val] = q.options[i].score
        this.dimScores.add(pol, val)
      })
    } else if (q.type === QuestionType.Range) {
      const value = answer as number
      const idx = value - 1
      const [pol, _] = q.options[idx].score
      this.dimScores.add(pol, value)
    } else {
      // Single or Judge — answer is a number (option index)
      const idx = answer as number
      const [pol, val] = q.options[idx].score
      this.dimScores.add(pol, val)
    }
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

      // Answer area — conditional by type; stores raw answer, defers score
      if (questions[this.questionIndex].type === QuestionType.Single) {
        SingleChoice({
          options: questions[this.questionIndex].options,
          onChange: (index: number) => {
            this.answers[this.questionIndex] = index
            this.hasAnswered = true
          }
        })
      } else if (questions[this.questionIndex].type === QuestionType.Multi) {
        MultiChoice({
          options: questions[this.questionIndex].options,
          onChange: (indices: number[]) => {
            this.answers[this.questionIndex] = indices
            this.hasAnswered = indices.length > 0
          }
        })
      } else if (questions[this.questionIndex].type === QuestionType.Judge) {
        JudgeChoice({
          options: questions[this.questionIndex].options,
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
          onChange: (value: number) => {
            this.answers[this.questionIndex] = value
            this.hasAnswered = true
          }
        })
      }

      Blank()

      // Next button
      Button(this.questionIndex < 7 ? '下一题' : '查看结果')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .width('80%')
        .height(52)
        .borderRadius(26)
        .backgroundColor(this.hasAnswered ? '#FF8C5A' : '#D0C8C0')
        .enabled(this.hasAnswered)
        .margin({ bottom: 30 })
        .onClick(() => {
          // Accumulate score exactly once on advance
          this.accumulateCurrentAnswer()
          if (this.questionIndex < 7) {
            this.questionIndex++
            this.hasAnswered = this.answers[this.questionIndex + 1] !== null
          } else {
            router.pushUrl({
              url: 'pages/ResultPage',
              params: { scoresJSON: this.dimScores.toJSON() }
            })
          }
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFF8F0')
  }
}
```

- [ ] **Step 2: Verify build**

Build → Build Hap(s). Expected: Build SUCCESS.

- [ ] **Step 3: Commit**

```bash
git add entry/src/main/ets/pages/QuizPage.ets
git commit -m "feat: add QuizPage — type-conditional rendering, dim score accumulation"
```

---

### Task 12: ResultPage

**Files:**
- Create: `entry/src/main/ets/pages/ResultPage.ets`

- [ ] **Step 1: Write the result page**

```typescript
// entry/src/main/ets/pages/ResultPage.ets
import router from '@ohos.router'
import { DimScores } from '../model/QuizTypes'
import { matchAnimal } from '../model/AnimalData'
import { QuadrantChart } from '../components/QuadrantChart'
import { systemShare } from '@ohos.systemShare'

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
            systemShare.share({
              type: 'text',
              content: shareText
            })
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
```

- [ ] **Step 2: Verify build**

Build → Build Hap(s). Expected: Build SUCCESS.

- [ ] **Step 3: Commit**

```bash
git add entry/src/main/ets/pages/ResultPage.ets
git commit -m "feat: add ResultPage — animal result, quadrant chart, share & retake"
```

---

### Task 13: EntryAbility — Wire Up WelcomePage as Main

**Files:**
- Modify: `entry/src/main/ets/entryability/EntryAbility.ets`

- [ ] **Step 1: Set WelcomePage as the main page**

```typescript
// entry/src/main/ets/entryability/EntryAbility.ets
import { UIAbility, Want, AbilityConstant } from '@kit.AbilityKit'
import { hilog } from '@kit.PerformanceAnalysisKit'
import { window } from '@kit.ArkUI'

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onCreate')
  }

  onDestroy(): void {
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onDestroy')
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onWindowStageCreate')

    windowStage.loadContent('pages/WelcomePage', (err) => {
      if (err.code) {
        hilog.error(0x0000, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err) ?? '')
        return
      }
      hilog.info(0x0000, 'testTag', 'Succeeded in loading the content.')
    })
  }

  onWindowStageDestroy(): void {
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onWindowStageDestroy')
  }

  onForeground(): void {
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onForeground')
  }

  onBackground(): void {
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onBackground')
  }
}
```

- [ ] **Step 2: Full build and run on emulator/device**

Build → Build Hap(s). Run on HarmonyOS emulator. Verify:
- WelcomePage displays with title and "开始测试" button
- Tapping "开始测试" navigates to QuizPage
- QuizPage shows Q1 with SingleChoice options
- Can select an option and tap "下一题" to advance
- All 8 questions work with correct type rendering
- After Q8, "查看结果" navigates to ResultPage
- ResultPage shows animal, description, quadrant chart
- "重新测试" returns to WelcomePage
- "分享结果" opens share sheet

- [ ] **Step 3: Commit**

```bash
git add entry/src/main/ets/entryability/EntryAbility.ets
git commit -m "feat: wire EntryAbility to load WelcomePage as main entry"
```

---

## Build Verification Summary

After all 13 tasks complete, run the full build:

```
DevEco Studio → Build → Build Hap(s)
Expected: BUILD SUCCESS
```

Then deploy to emulator/device and walk through the golden path:
1. WelcomePage → tap "开始测试"
2. QuizPage → answer all 8 questions across all 4 types
3. ResultPage → verify animal match, quadrant chart, share, retake
4. Retake → verify return to WelcomePage
