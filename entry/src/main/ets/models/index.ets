export interface QuestionContent { //QuestionItem
  id: number
  stem: string
  difficulty: number
  likeCount: number
  views: number
  readFlag: 0 | 1
}

export interface PageData<T> {
  total: number
  pageTotal: number
  rows: T[]
}

export enum SortType {
  Default = 0,
  DifficultyLow = 10,
  DifficultyHigh = 11,
  ViewLow = 20,
  ViewHigh = 21,
  Commend = 30

}

export interface QuestionListParams {
  type: number,
  questionBankType: 9 | 10,
  sort?: SortType
  page: number
  pageSize?: number
  keyword?:string
}

export interface QuestionDetail extends QuestionContent {
  //answer
  answer: string
  //collectFlag
  collectFlag: string
  //likeFlag
  likeFlag: boolean
  //stage
  stage:string[]
}

export interface QuestionPageParams{
  item:QuestionContent,
  list:QuestionContent[]
}

export interface LoginParams {
  username: string,
  password: string
}

export interface User {
  id: string
  username: string
  avatar: string
  token: string
  nickName?: string
  // 学习时长
  totalTime?: number
  // 打卡次数
  clockinNumbers?: number
}

//埋点数据结构
export interface TimeItem{
  questionId:string,
  startTime:number,
  endTime:number
}



//打卡天数数据结构
export interface ClockItem{
  id:string,
  createdAt:string
}

//打卡结果数据结构
export interface ClockInfo {
  flag:boolean,
  clockinNumbers:number,
  totalClockinNumber:number,
  clockins:ClockItem[]
}

//打卡参数数据结构
export interface ClockParams{
  year:string,
  month:string
}

//学习进度数据结构
export interface ItemStuProgress{
  id:string,
  name:string,
  total:number,
  done:number,
  undone:number
}

//学习进度列表数据结构
export interface StudDataList{
  type:string,
  list:ItemStuProgress[]
}

//学习数据
export interface StudyRes{
  totalTime:number,
  studyData:StudDataList[]
}


export interface WordItem{
  en:string,
  zh:string,
  down?:number,
  code:string
}
//raw文件数据格式
export type JsonType = Record<string,WordItem[]>