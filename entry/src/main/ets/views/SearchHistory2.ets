@Preview
@Component
export struct SearchHistory2 {
  @Prop
  isDeleting:boolean = false

  @State
  itemList:string[] = []


  aboutToAppear(): void {
    this.itemList = ['HarmonyOS','ArkUI','大厂','Compodfdfnent','ArkTS','TS']

  }

  build() {
    Flex({direction:FlexDirection.Row,wrap:FlexWrap.Wrap}){
      ForEach(this.itemList,(item:string)=>{
        Row({space:5}){
          Text(item)
            .fontColor($r('app.color.common_gray_03'))
            .fontSize(20)
          if (this.isDeleting) {
            Image($r('app.media.ic_public_close'))
              .width(16)
              .aspectRatio(1)
              .fillColor($r('app.color.common_gray_03'))
              .onClick(()=>{
                //TODO 删除点击的历史记录
              })
          }
        }
        .padding({bottom:5,top:5,left:15,right:15})
        .borderRadius('50%')
        .backgroundColor($r('app.color.common_gray_border'))
        .margin({right:10,top:10})
      })
    }
    .width('100%')

  }
}