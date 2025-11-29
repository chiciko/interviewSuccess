import router from "@ohos.router"
import promptAction from "@ohos.promptAction"
import { logger } from "../utils/Logger"
import { JSON } from "@kit.ArkTS"


@Component
@Preview
export struct SearchButton {
  context:string='123'
  layoutValue:number=0
  searchHeight=32
  searchWidth=100
  searchBgColor:ResourceColor='#e8e7ed'
  build() {
    Row(){
      Image($r('app.media.ic_common_search'))
        .fillColor(Color.Gray)
        .width(14)
      Text(this.context)
        .fontColor(Color.Gray)
        .fontSize(14)
        .margin({
          left:5
        })
    }
    // .width('100%')
    .width(this.searchWidth)
    .height(this.searchHeight)
    .layoutWeight(this.layoutValue)
    .justifyContent(FlexAlign.Center)
    .borderRadius('50%')
    .backgroundColor(this.searchBgColor)
    .onClick(()=>{
      // promptAction.showToast({
      //   message:'hahaha'
      // })

      try {
        this.getUIContext().getRouter().pushUrl({
          url:'pages/SearchPage'
        })
        // logger.info('跳转')
      }catch (error){
        logger.info(JSON.stringify(error))
      }



      // promptAction.showDialog({
      //   message:'dialog'
      // })
    })

  }
}