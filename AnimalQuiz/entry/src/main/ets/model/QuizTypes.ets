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
