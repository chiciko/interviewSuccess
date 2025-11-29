import { QuestionItem } from "./QuestionItem"
import { promptAction } from "@kit.ArkUI"
import { PageData, QuestionContent, QuestionListParams, QuestionPageParams, SortType } from "../../models"
import { auth, http } from "../utils"
import { JSON } from "@kit.ArkTS"

@Component
export struct QuestionList {  //QuestionListComp
  @State
  isRefreshing: boolean = false
  @State
  isLoading: boolean = false
  @State
  isFinish: boolean = false
  @State
  list:QuestionContent[]=[]


  //以下是获取列表数据的参数
  @Prop
  typeId:number
  @Prop
  sort:SortType = SortType.Default
  @Prop
  keyword:string = ''
  @State
  page:number =1




  //下拉刷新
  async onRefresh() {
    //模拟加载数据
    // setTimeout(() => {
    //   this.isRefreshing = false
    // }, 1000)
    this.page =1
    const res = await this.getQuestionList()
    this.list = res.rows
  }

  //上滑加载
  async onLoad() {
    // setTimeout(() => {
    //
    //   for (let i=0;i<=10;i++){
    //     this.list.push({} as QuestionContent)
    //   }
    //   if (this.list.length>30) {
    //     this.isFinish=true
    //   }
    //   this.isLoading=false
    //
    // },1000)
    const res = await this.getQuestionList()
    this.list.push(...res.rows)
    this.isLoading = false
    if (this.page>=res.pageTotal) {
      this.isFinish=true
    }else{
      this.page++
    }
  }

  //获取列表数据的方法
  async getQuestionList(): Promise<PageData<QuestionContent>>{
    return await http.request<PageData<QuestionContent>>({
      //经验之谈：请求的地址，请求的类型，请求的参数data/params
      url:'hm/question/list',
      params:{
        type:this.typeId,
        questionBankType:10,
        sort:this.sort,
        page:this.page,
        pageSize:10,
        keyword:this.keyword
      } as QuestionListParams
    })
  }

  async aboutToAppear() {
    const res = await this.getQuestionList()
    this.list.push(...res.rows)
    // promptAction.showToast({
    //   message:JSON.stringify(res.rows)
    // })
    this.isLoading = false

  }

  //loading展示的builder
  @Builder
  LoadMoreBuilder() {
    Column() {
      if (this.isLoading) {
        Row({space:4}){
          LoadingProgress()
            .width(20)
          Text('正在拼命加载中。。。')
        }
        .width('100%')

      } else if(this.isFinish) {
        Text('我是有底线的~')
      }

    }
    .width('100%')
  }

  build() {
    Refresh({ refreshing: $$this.isRefreshing }) {
      List() {
        ForEach(this.list, (item:QuestionContent) => {
          QuestionItem({
            item
          })
            .onClick(()=>{
              // promptAction.showToast({message:'123'})
              //不鉴权的写法，直接跳转
              // this.getUIContext().getRouter().pushUrl({url:'pages/QuestionPage'})

              //鉴权， - 跳转页面
              auth.checkAuth(
                {url:'pages/QuestionPage',
                  params:{item,list:this.list} as QuestionPageParams},
                this.getUIContext())

            })
        })

        //上滑加载
        this.LoadMoreBuilder()
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off) //关闭滚动条
      .divider({
        strokeWidth: 1,
        color: $r('app.color.common_gray_border'),
        startMargin: 16,
        endMargin: 16
      })
      .edgeEffect(EdgeEffect.None) //关闭触底弹簧效果，这样onReachEnd只会触发一次
      //开始滑动
      .onScrollStart(() => {

      })
      //触底
      .onReachEnd(() => {
        if (this.isLoading||this.isFinish||this.isRefreshing) {
          return
        }

        this.isLoading=true
        this.onLoad()
        // this.isLoading=false
      })
      //停止滑动
      .onScrollStop(() => {

      })
    }
    .onRefreshing(() => {
      this.onRefresh()
    })

  }
}