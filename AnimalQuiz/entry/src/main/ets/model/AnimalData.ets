// entry/src/main/ets/model/AnimalData.ets
import { AnimalResult, Polarity } from './QuizTypes'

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
