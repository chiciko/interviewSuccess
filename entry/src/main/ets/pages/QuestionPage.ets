import { HmNavBar, HmTag, QuestionList } from '../commons/components'
import { http } from '../commons/utils/Http'
import { QuestionContent, QuestionDetail, QuestionPageParams } from '../models'
import { promptAction, PromptAction } from '@kit.ArkUI'
import { JSON } from '@kit.ArkTS'
import { logger } from '../commons/utils/Logger'
import json from '@ohos.util.json'
import { webview } from '@kit.ArkWeb'
import { QuestionShareDialog } from '../views/Question/QuestionShareDialog'
import { tracking } from '../commons/utils/Tracking'
import { data } from '@kit.TelephonyKit'

@Entry
@Component
@Preview
struct QuestionPage {
  @StorageProp('bottomHeight') bottomHeight: number = 0
  @State
  content:QuestionDetail ={} as QuestionDetail
  @State
  list:QuestionDetail[] = []
  @State
  activeIndex:number = 0

  startTime:number=Date.now()

  //网页的控制器
  controller:WebviewController = new webview.WebviewController

  //分享的弹层
  shareController = new CustomDialogController({
    builder:QuestionShareDialog({item: this.content}),
    customStyle:true,
    alignment:DialogAlignment.Center
  })

  async aboutToAppear() {
    const param = this.getUIContext().getRouter().getParams() as QuestionPageParams
    this.content = param.item as QuestionDetail
    this.list = param.list as QuestionDetail[]

    this.activeIndex=this.list.findIndex(item=>item.id==this.content.id)
    const res = await http.request<QuestionDetail>({url:`hm/question/${param.item.id}`})
    this.content = res
    // promptAction.showToast({
    //   message:JSON.stringify(this.content)
    // })
    //必须等数据拿到之后，再加载一次页面
    this.controller.loadUrl($rawfile('question.html'))


  }

  onPageShow(): void {
    this.startTime=Date.now()
  }

  onPageHide(): void {
    tracking.record(this.content.id.toString(),this.startTime,Date.now())
    this.startTime=Date.now()
    //尝试上送一次
    tracking.report()
    // //打印展示内容
    // tracking.show()
  }


  //题目切换
  async toggleQuestion(step:number){
    const index = this.activeIndex+step
    if (index<0||index>=this.list.length) {
      return promptAction.showToast({message:'当前没有更多题目了'})
    }

    this.activeIndex = index
    const res = await http.request<QuestionDetail>({url:`hm/question/${this.list[this.activeIndex].id}`})
    this.content = res
    this.controller.loadUrl($rawfile('question.html'))
    // 当切换题目的时候，记录新的
    tracking.record(this.content.id.toString(),this.startTime,Date.now())
    promptAction.showToast({message:this.content.id.toString()})
    this.startTime = Date.now()
    //打印展示内容
    // tracking.show()
  }

  @Builder
  TitleBuilder(text: string) {
    Row() {
      Text()
        .width(2)
        .height(12)
        .backgroundColor($r('app.color.black'))
        .margin({ right: 13 })
      Text(text)
        .fontWeight(700)
    }
    .width('100%')
    .padding({ top: 10 })
    .height(32)
  }

  @Builder
  MenuBuilder() {
    Menu() {
      MenuItem({ content: '点赞' })
      MenuItem({ content: '收藏' })
      MenuItem({ content: '点我反馈' })
      MenuItem({ content: '试题分享' })
        .onClick(()=>{
          this.shareController.open()
        })
    }
    .width(108)
  }

  build() {
    Column() {
      HmNavBar({ title: '试题详情', showRightIcon: false })
      // 题目
      this.TitleBuilder('题目：')
      Text(this.content.stem)
        .width('100%')
        .padding(16)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      Row({ space: 12 }) {
        ForEach(this.content.stage,(item:string)=>{
          HmTag({text:item})
        })
        // HmTag({ text: 'HarmonyOS' })
        // HmTag({ text: 'ArkTS', color: '#ff6600' })
        Blank()
        Image($r("app.media.ic_home_more"))
          .width(20)
          .aspectRatio(1)
          .bindMenu(this.MenuBuilder())
      }
      .width('100%')
      .padding({ bottom: 16, left: 16, right: 16 })

      Divider()
        .strokeWidth(8)
        .color($r('app.color.common_gray_bg'))
      // 内容
      this.TitleBuilder('答案：')
      Web({
        src:$rawfile('question.html'),
        controller:this.controller
      })
        .layoutWeight(1)
        .padding(16)
         .onPageEnd(()=>{
          //调用html提供的方法
          //  promptAction.showToast({message:`writeHtml(\`${this.content.answer}\`)`})
          // this.controller.runJavaScript("writeHtml('"+this.content.answer+"')")
          this.controller.runJavaScript(`writeHtml(\`${this.content.answer}\`)`)
        })

      Row({ space: 80 }) {
        Row() {
          Image($r('sys.media.ohos_ic_public_arrow_left'))
            .width(20)
            .aspectRatio(1)
            .fillColor($r('app.color.common_gray_01'))
          Text(' 上一题')
            .fontColor($r('app.color.common_gray_01'))
            .onClick(()=>{
              this.toggleQuestion(-1)
            })
        }

        Row() {
          Text('下一题 ')
            .fontColor($r('app.color.common_gray_03'))
            .onClick(()=>{
              this.toggleQuestion(1)
            })
          Image($r('sys.media.ohos_ic_public_arrow_right'))
            .width(20)
            .aspectRatio(1)
            .fillColor($r('app.color.common_gray_03'))
        }
      }
      .height(44)
      .width('100%')
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .height('100%')
    .padding({ bottom: 20 })
    .margin({top:16})
  }
}