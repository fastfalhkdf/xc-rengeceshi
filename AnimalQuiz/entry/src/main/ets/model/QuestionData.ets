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
