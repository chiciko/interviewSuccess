import { HmNavBar } from '../commons/components';
import { faceDetector } from '@kit.CoreVisionKit';
import { webview } from '@kit.ArkWeb';
interface RouterParam{
  src:string,
  title:string
}
@Entry
@Component
struct WebPage {
  @State message: string = 'Hello World';
  controller:WebviewController = new webview.WebviewController

  @State
  title:string =''
  @State
  src:string=''

  aboutToAppear(): void {
    const param = this.getUIContext().getRouter().getParams() as RouterParam
    this.title = param.title
    this.src = param.src
  }


  build() {
    Column() {
      //头部
      HmNavBar({
        title:this.title,
        showRightIcon:false
      })

      //网页
      Web({
        src:this.src,
        controller:this.controller
      })

    }
    .height('100%')
    .width('100%')
    .padding({
      bottom:16
    })
  }
}