import { SearchButton,ClockIn,Calender } from "../commons/components"
import { auth, UserStoreKey } from "../commons/utils/Auth"
import { User } from "../models"
import { HomeCategory } from "../views/Home/HomeCategory"
import { promptAction, router } from "@kit.ArkUI"
import { scanBarcode, scanCore } from "@kit.ScanKit"
import { http } from "../commons/utils/Http"
import {QuestionDetail} from "../models/index"
import { requestClockIn } from "../commons/utils"


@Component
@Preview
export struct HomePage {

  @StorageLink(UserStoreKey)
  user:User={} as User

  @Builder
  SwiperItem(resource:Resource){
    Row(){
      Image(resource)
        .width('100%')
        .aspectRatio(2.65)
        .objectFit(ImageFit.Fill)
    }
    .padding({
      left:10,
      right:10,
      top:10
    })

  }
  build() {

    Column(){
      //顶部
      Row({space:10}){
        //扫码
        Image($r('app.media.ic_home_scan'))
          .width(24)
          .onClick(async ()=>{
            //先检测有没有权限，有-执行，没有-去登录，重新点击扫码
            if (canIUse('SystemCapability.Multimedia.Scan.ScanBarcode')) {
              scanBarcode.startScanForResult(this.getUIContext().getHostContext()).then((result:scanBarcode.ScanResult)=>{
                if (result.originalValue) {
                  const item = http.request<QuestionDetail>({ url: `question/${result.originalValue}` })
                  router.pushUrl({
                    url:'pages/QuestionPage',
                    params:{
                      item,
                      list:[item]
                    }
                  })
                }
              })
            }else{
              promptAction.showToast({message:'该设备不支持扫码'})
            }

          })

        //搜索框
        SearchButton({
          context:'搜索题目',
          layoutValue:1
        })
          // .onClick(()=>{
          //   router.pushUrl({
          //     url:'pages/SearchPage'
          //   })
          // })
          // .layoutWeight(1)
          // .backgroundColor(Color.Red)

        //打卡
        if (this.user){
          ClockIn({
            clockNum:this.user.clockinNumbers
          })
            .onClick(()=>{
              requestClockIn()
            })
        }else{
          ClockIn({
            clockNum:0
          })
        }

      }
      .width('100%')
      .padding({
        left:10,
        right:10,
        top:10
      })


      //轮播图
      Swiper(){
        ForEach([
          $r('app.media.banner_qa'),
          $r('app.media.banner_ai'),
          $r('app.media.banner_pj')
        ],(i:Resource)=>{
          this.SwiperItem(i)
        })

      }
      // .indicator(DotIndicator.dot().bottom(10).itemHeight(4).selectedColor(Color.White))
      // .indicator(DotIndicator.dot().itemHeight(4).bottom(4).selectedColor(Color.White))
      .indicator(new DotIndicator()
        .itemWidth(10)
        .selectedItemWidth(20)
        .bottom(4)
        .selectedColor('#ff387cd6'))
      .autoPlay(true)


      //日历
      Calender()

      //试题分类
      Column(){
        HomeCategory()
      }
      .layoutWeight(1)
      .backgroundColor($r('app.color.white'))
      .width('100%')
      .margin({top:10})




    }
    .width('100%')
    .height('100%')
    .padding({
      top:40
    })
    .backgroundColor('#ffedecf2')
  }
}

