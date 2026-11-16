# Animal Personality Quiz — Design Specification

**Date:** 2026-05-12  
**Course:** 软件工程综合实践I — 第2阶段  
**Platform:** HarmonyOS (DevEco Studio + ArkTS)

---

## 1. Overview

A "Which Animal Are You?" personality quiz app for HarmonyOS. Users answer 8 questions across 4 question types. A two-dimensional scoring algorithm maps their answers to one of 4 animal personalities. The app has three pages connected via router navigation.

## 2. Functional Requirements

### 2.1 Pages

| Page | Purpose |
|------|---------|
| WelcomePage | Branding, group animal illustration, "开始测试" CTA |
| QuizPage | One question at a time, 8 total, answer component varies by type |
| ResultPage | Matched animal illustration, name, trait, description, quadrant chart, share & retake |

### 2.2 Question Types (4 types, 2 each = 8 questions)

| Type | Q# | UX |
|------|-----|-----|
| SingleChoice | Q1, Q5 | 4 radio-style buttons, single select, selected state + highlighted |
| MultiChoice | Q2, Q6 | 4 checkbox cards, multiple select, checked cards change color |
| JudgeChoice | Q3, Q7 | "是"/"否" two large buttons |
| RangeChoice | Q4, Q8 | Slider 1–5 with endpoint labels |

### 2.3 Animal Results (4 types)

| Animal | Trait | Quadrant |
|--------|-------|----------|
| 猫 | 独立优雅 | 内向 + 理性 |
| 狗 | 忠诚外向 | 外向 + 感性 |
| 狐狸 | 机智谨慎 | 外向 + 理性 |
| 熊猫 | 温和佛系 | 内向 + 感性 |

Each result page shows the animal's Q-style illustration, name, trait tag, and a ~150-character personality description.

### 2.4 Bonus Features

- **Share:** System share sheet with result text + image
- **Retake:** "重新测试" button returns to WelcomePage

## 3. Architecture

**Approach: @State-driven per page** (方案A)

Each page manages its own state via ArkTS `@State`/`@Prop`. State flows via `router.pushUrl` params. No singleton ViewModel — the app is small enough that per-page state is simpler and easier to explain in the report.

```
WelcomePage ──(start)──> QuizPage[Q1..Q8] ──(complete)──> ResultPage
                              │                                │
                         router.pushUrl              [retake] → router.replaceUrl(Welcome)
                                                     [share]  → system share
```

## 4. Data Model

### 4.1 Core Types

```typescript
enum Polarity {
  Introvert,   // 0
  Extrovert,   // 1
  Rational,    // 2
  Emotional    // 3
}

enum QuestionType {
  Single,   // 单选题
  Multi,    // 多选题
  Judge,    // 判断题
  Range     // 范围选择题
}

interface Option {
  label: string
  score: [Polarity, number]  // [direction, value] — e.g. [Polarity.Introvert, 3]
}

interface Question {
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

interface QuizResult {
  answers: (number | number[])[]   // Single/Judge/Range → number, Multi → number[]
  dimScores: Record<number, number> // Polarity → accumulated score
}

interface AnimalResult {
  name: string          // "猫"
  trait: string         // "独立优雅"
  description: string   // ~150 chars
  image: Resource
}
```

### 4.2 Question Data (8 questions)

| # | Type | Dimension | Stem |
|---|------|-----------|------|
| Q1 | Single | Intro/Extrovert | "周末你最想怎么度过？" |
| Q2 | Multi | Intro/Extrovert | "哪些描述符合你？" |
| Q3 | Judge | Rational/Emotional | "做重大决定时，我更依赖逻辑分析而非直觉。" |
| Q4 | Range | Intro/Extrovert | "我喜欢成为众人关注的焦点。" (1–5) |
| Q5 | Single | Rational/Emotional | "朋友向你倾诉烦恼，你更倾向？" |
| Q6 | Multi | Rational/Emotional | "你更看重哪些品质？" |
| Q7 | Judge | Intro/Extrovert | "社交聚会结束后，我感到精力充沛。" |
| Q8 | Range | Rational/Emotional | "看电影时我很容易被感动落泪。" (1–5) |

## 5. Scoring Algorithm

### 5.1 Dimension Accumulation

- Each selected option's `score: [Polarity, number]` is added to `dimScores`
- For MultiChoice, all checked options are summed
- For RangeChoice, the slider value (1–5) is the score itself

### 5.2 Quadrant Mapping

```
netX = dimScores[Extrovert] - dimScores[Introvert]    // >0 → 外向, <=0 → 内向
netY = dimScores[Rational] - dimScores[Emotional]      // >0 → 理性, <=0 → 感性

Result = (netX > 0, netY > 0) ?
  (true,  true)  → 狐狸  (外向 + 理性)
  (true,  false) → 狗    (外向 + 感性)
  (false, true)  → 猫    (内向 + 理性)
  (false, false) → 熊猫  (内向 + 感性)
```

### 5.3 Visual Quadrant

```
               理性 ↑
                     │
          猫         │        狐狸
        (独立优雅)    │      (机智谨慎)
                     │
    内向 ←───────────┼───────────→ 外向
                     │
         熊猫         │        狗
        (温和佛系)    │      (忠诚外向)
                     │
               感性 ↓
```

## 6. Component Tree

```
App
├── WelcomePage
│   ├── LogoArea           // 4-animal group illustration + app title
│   └── StartButton        // "开始测试" → router.pushUrl
│
├── QuizPage               // Reused via questionIndex @State
│   ├── ProgressIndicator  // 8-segment bar, current segment highlighted
│   ├── QuestionCard       // "#{index+1}/8" badge + stem text
│   ├── AnswerArea         // Conditional render by QuestionType
│   │   ├── SingleChoice   // 4 radio buttons, single selection
│   │   ├── MultiChoice    // 4 checkbox cards, multi selection
│   │   ├── JudgeChoice    // "是"/"否" two large buttons
│   │   └── RangeChoice    // Slider(1..5) + endpoint labels
│   └── NextButton         // Disabled until answered; "查看结果" on last question
│
└── ResultPage
    ├── AnimalIllustration // Q-style animal image (~200×200vp)
    ├── ResultBadge        // "你是{动物名}！"
    ├── TraitTag           // "独立优雅"
    ├── QuadrantChart      // Canvas-drawn quadrant + red dot
    ├── DescriptionCard    // ~150-char personality description
    └── ActionBar
        ├── ShareButton    // System share API
        └── RetakeButton   // router.replaceUrl(WelcomePage)
```

## 7. UI Design

### 7.1 Visual Style

Cute cartoon aesthetic: rounded everything, bright pastel palette, playful without being childish.

### 7.2 Color Palette

| Role | Value | Usage |
|------|-------|-------|
| Background | `#FFF8F0` | Global page background |
| Card | `#FFFFFF` | Option cards, info cards |
| Primary button | `#FF8C5A` | CTA buttons |
| Selected state | `#FFD166` | Option highlight |
| Progress bar | `#87CEEB` | Progress indicator |
| Text primary | `#3D3430` | Body text |
| Cat color | `#A78BFA` | Quadrant & badge |
| Dog color | `#FBBF24` | Quadrant & badge |
| Fox color | `#34D399` | Quadrant & badge |
| Panda color | `#9CA3AF` | Quadrant & badge |

### 7.3 Typography & Spacing

| Element | Size | Style |
|---------|------|-------|
| Page title | 20fp | Bold |
| Question stem | 16fp | Line height 24fp |
| Option label | 14fp | Normal |
| Card radius | 16fp | Padding 16fp |
| Button radius | 24fp | Bold, uppercase |
| Progress bar | 6fp height | Radius 8fp |

### 7.4 Micro-interactions

- Option tap: scale 0.95 → 1.0, 100ms spring
- Page transition: X-axis push, 300ms
- Result animal image: fade-in + bounce, 500ms

## 8. Submission Deliverables

| Item | Format | Content |
|------|--------|---------|
| Source code | `.ets` files | All ArkTS source files |
| Report | `.doc` / `.docx` | Per template, includes screenshots |
| Archive | `.zip` | Named `{学号}+{姓名}.zip` |

## 9. File Structure (Proposed)

```
entry/src/main/ets/
├── pages/
│   ├── WelcomePage.ets
│   ├── QuizPage.ets
│   └── ResultPage.ets
├── components/
│   ├── SingleChoice.ets
│   ├── MultiChoice.ets
│   ├── JudgeChoice.ets
│   ├── RangeChoice.ets
│   ├── ProgressIndicator.ets
│   └── QuadrantChart.ets
├── model/
│   ├── QuestionData.ets      // 8 questions, all options with scores
│   ├── AnimalData.ets         // 4 animals, descriptions, images
│   └── QuizTypes.ets          // Enums & interfaces
└── entryability/
    └── EntryAbility.ets
```
