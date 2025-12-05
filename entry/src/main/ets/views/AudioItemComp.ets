@Component
@Preview
export struct AudioItemComp {


  @Require
  name:string

  @Require
  duration:number

  @Require
  size1:number


  build() {
    Row({space:10}){
      Image($r('app.media.ic_mine_audio'))
        .width(40)
        // .aspectRatio(1)
        // .layoutWeight(1)
      Column(){
        Text(`文件名:${this.name}`)
        Row({space:16}){
          Text(`时长:${this.duration}秒`)
          Text(`大小:${this.size1}kb`)
        }
      }
      // .align(Alignment.Start)
      .alignItems(HorizontalAlign.Start)
      // .width('60%')

    }
    .width('100%')
    // .backgroundColor(Color.Green)
    .padding({left:40})

  }
}