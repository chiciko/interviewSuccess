import { ItemInfo } from "@kit.MediaLibraryKit"
import { HmTag } from "../../commons/components/HmTag"
import { QuestionItem } from "../../commons/components/QuestionItem"
import { QuestionList } from "../../commons/components/QuestionList"
import axios from '@ohos/axios'
import { http } from "../../commons/utils/Http"
import { QuestionContent, SortType } from "../../models"
import { promptAction } from "@kit.ArkUI"
import { testArkTs } from "../../pages/TestArkTs"
import { testArkTs2 } from "../../pages/TestArkTs2"
import text from "@ohos.graphics.text"
import { emitter } from "@kit.BasicServicesKit"

// import http from "@ohos.net.http"

export interface QuestionType {
  id: number,
  name: string,
  displayNewestFlag: 0 | 1
}

@Extend(Text)
function textTitle() {
  .fontSize(14)
  .fontWeight(500)
  .fontColor($r('app.color.black'))
  .width('100%')
  .margin({ top: 20 })
}

@Component
struct FilterButton {
  text: string = ''
  @Prop
  isSort: boolean = false
  isNew: boolean = false
  @Prop
  isSelected: boolean = false
  @Prop
  sort:SortType=SortType.Default

  build() {
    Row() {
      Text(this.text)
        .fontSize(12)
        .fontColor(this.isSelected ? Color.Red : $r('app.color.black'))
      if (this.isSort) {
        Column() {
          Image($r('sys.media.ohos_ic_public_arrow_up'))
            .size({ width: 12, height: 6 })
            .fillColor(this.isSelected&&(this.sort==SortType.DifficultyHigh||this.sort==SortType.ViewHigh)?Color.Red:Color.Black)
          Image($r('sys.media.ohos_ic_public_arrow_down'))
            .size({ width: 12, height: 6 })
            .fillColor(this.isSelected&&(this.sort==SortType.DifficultyLow||this.sort==SortType.ViewLow)?Color.Red:Color.Black)
        }
        .margin({ top: -0.5, left: 2 })
      } else if (this.isNew) {
        Image($r('app.media.ic_home_new'))
          .size({ width: 32, height: 14 })
          .objectFit(ImageFit.Contain)
          .position({ right: -26, top: -7 })
      }

    }
    .height(30)
    .padding({ left: 10, right: 10 })
    .backgroundColor($r('app.color.common_gray_bg'))
    .borderRadius(4)
    .margin({ top: 12, right: this.isNew ? 26 : 10 })
  }
}


@Component
@Preview
export struct HomeCategory {
  //当前的分类
  @State activeIndex: number = 1
  //当前的排序
  @State
  sort: SortType = SortType.Default

  //排序的索引
  @State
  filterIndex:number = 0

  @State questionTypeList: QuestionType[] = mockData
  @State isShow: boolean = false

  @Builder
  TabBarBuilder(item: QuestionType, item_id: number) {
    Row() {
      Stack({ alignContent: Alignment.Bottom }) {
        Text(item.name)
        // Row()
        //   .height(2)
        //   .width(20)
        //   .backgroundColor($r('app.color.black'))
      }

      if (item.displayNewestFlag == 1) {
        Image($r('app.media.ic_home_new'))
          .width(32)
          .height(14)
          .objectFit(ImageFit.Contain)
          .margin({
            left: 4
          })
      }
    }
    .border({
      width: { bottom: this.activeIndex == item_id ? 2 : 0 },
      color: '#ffc3c2c2'

    })
    // .backgroundColor('#ffdedede')
    // .borderRadius(5)
    .padding({
      left: 7,
      right: 7
    })
  }

  @Builder
  FilterSheetBuilder() {
    Column() {
      Row() {
        Text('重置')
          .fontSize(16)
          .fontWeight(500)
          .fontColor($r('app.color.common_gray_03'))
          .onClick(()=>{
            this.sort=SortType.Default
            this.filterIndex =0
          })
        Text('筛选题目')
          .layoutWeight(1)
          .fontSize(18)
          .fontWeight(500)
          .fontColor($r('app.color.black'))
          .textAlign(TextAlign.Center)
        Text('完成')
          .fontSize(16)
          .fontWeight(500)
          .fontColor($r('app.color.common_main_color'))
          .onClick(()=>{
            this.isShow=false
            this.activeIndex = this.filterIndex

            // this.sort =
          })
      }
      .margin({ bottom: 4, top: 4 })

      Text('题目排序')
        .textTitle()

      Flex() {
        FilterButton({
          text: '默认',
          isSelected: this.sort == SortType.Default
        })
          .onClick(() => {
            this.sort = SortType.Default
          })
        FilterButton({
          text: '浏览量',
          isSort: true,
          isSelected: this.sort == SortType.ViewLow || this.sort == SortType.ViewHigh,
          sort:this.sort
        })
          .onClick(() => {
            if (this.sort==SortType.ViewLow) {
              this.sort = SortType.ViewHigh
            }else{
              this.sort = SortType.ViewLow
            }
          })
        FilterButton({
          text: '难度',
          isSort: true,
          isSelected: this.sort == SortType.DifficultyLow || this.sort == SortType.DifficultyHigh,
          sort:this.sort
        })
          .onClick(() => {
            if (this.sort==SortType.DifficultyLow) {
              this.sort=SortType.DifficultyHigh
            }else {
              this.sort = SortType.DifficultyLow
            }
          })
      }

      Text('题目难度')
        .textTitle()

      Flex() {
        FilterButton({
          text: '全部'
        })
        FilterButton({
          text: '简单'
        })
        FilterButton({
          text: '一般'
        })
        FilterButton({
          text: '困难'
        })
      }

      Text('选择分类')
        .textTitle()
      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(this.questionTypeList, (item: QuestionType, index) => {
          FilterButton({
            text: item.name,
            isNew: item.displayNewestFlag == 1,
            isSelected: this.filterIndex == index
          })
            .onClick(()=>{
              this.filterIndex=index
            })

        })
      }

    }
    .padding(16)
    .backgroundColor($r('app.color.white'))
    .height('100%')

  }

  aboutToAppear():void {
    this.getQuestionTypeList()
    // this.getUIContext().getHostContext()?.eventHub.on('123',()=>{this.getQuestionTypeList()})

    emitter.on('123',()=>{this.getQuestionTypeList()})
  }

  async getQuestionTypeList(){
    const res = await http.request<QuestionType[]>({
      url: 'hm/question/type'
    })
    this.questionTypeList = res
    // promptAction.showToast({
    //   message: JSON.stringify(res)
    // })
  }

  build() {
    Stack({ alignContent: Alignment.TopEnd }) {
      Tabs() {
        ForEach(this.questionTypeList, (item: QuestionType) => {
          TabContent() {
            //TODO:列表代码
            QuestionList({
              typeId: item.id,
              sort:this.sort
            })

            // Column({space:10}){
            //   ForEach(new Array(10).fill(1),()=>{
            //     QuestionItem({
            //       item:{
            //         id:1,
            //         stem:'ArkTs的使用啊大姐夫大风答复答复奥德赛发大水发生发生的发生的是的',
            //         difficulty:5,
            //         likeCount:12,
            //         views:98,
            //         readFlag:0
            //       }
            //     })
            //
            //   })
            //
            // }

          }
          .tabBar(this.TabBarBuilder(item, item.id))
        })
      }
      .barMode(BarMode.Scrollable) //设置为可滚动，这样就不会把所有内容一屏展示导致挤压
      .barHeight(44) //设置bar行高
      .scrollable(false) //设置tab页面不可以滑动换页
      .divider({
        strokeWidth: 2,
        color: $r('app.color.common_gray_border')
      }) //分割线，由于没有修改bar的位置，默认为顶部，所以这里分割线在下方，区别于Index中设置的底部bar的分割线
      .onTabBarClick((index) => {
        this.activeIndex = index
        console.log(`activeIndex=${this.activeIndex}`)
      })


      Row() {
        Image($r('app.media.ic_home_filter'))
          .width(24)
          .aspectRatio(1)
      }
      .width(56)
      .height(44)
      .justifyContent(FlexAlign.Center)
      .linearGradient({ angle: 90, colors: [['#00ffffff', 0], ['#ffffff', 0.285]] })
      // .bindSheet(this.isShow,this.FilterSheetBuilder(),{
      //   showClose:false,
      //   height:400
      // })
      .bindSheet($$this.isShow, this.FilterSheetBuilder(), {
        showClose: false,
        height: 450
      })
      .onClick(() => {
        this.isShow = true
      })

    }

  }
}


const mockData: QuestionType[] = [
  { id: 1, name: 'ArkTS1', displayNewestFlag: 0 },
  { id: 2, name: 'ArkUI1', displayNewestFlag: 1 },
  { id: 3, name: 'Hap1', displayNewestFlag: 1 },
  { id: 4, name: 'Hsp1', displayNewestFlag: 0 },
  { id: 5, name: 'Har1', displayNewestFlag: 0 },
  { id: 6, name: 'Ability1', displayNewestFlag: 0 },
  { id: 7, name: 'Stage1', displayNewestFlag: 0 },
  { id: 8, name: 'Kit1', displayNewestFlag: 0 }
]


