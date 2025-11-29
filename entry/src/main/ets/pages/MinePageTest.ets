import { ClockIn } from '../commons/components'

interface Nav{
  img:Resource
  text:string
  click?:()=>void
  other?:string
}

interface Tool{
  img:Resource
  text:string
  click?:()=>void
}

@Component
@Preview
struct MinePageTest {

  @State isLogin:boolean=false


  @Builder
  navBuilder(nav:Nav){
    Column(){
      Image(nav.img)
        .width(30)
        .aspectRatio(1)
        .margin({bottom:5})
      Text(nav.text)
        .fontSize(12)
      if(nav.other){
        Row(){
          Text(nav.other)
            .fontSize(10)
          Image($r('sys.media.ohos_ic_public_arrow_right'))
            .width(10)
            .aspectRatio(1)
            .fillColor(Color.Black)
        }
        .position({
          y:50,
          x:5
        })
      }
    }

  }

  @Builder
  toolBuilder(tool:Tool){
    Row(){
      Row(){
        Image(tool.img)
          .width(16)
          .margin({right:10})
        Text(tool.text)
          .fontSize(12)
      }

      Image($r('sys.media.ohos_ic_public_arrow_right'))
        .width(10)
        .aspectRatio(1)
        .fillColor(Color.Black)

    }
    .justifyContent(FlexAlign.SpaceBetween)
    .width('100%')
  }




  build() {
    Column(){
      Row({space:30}){
        this.navBuilder({
          img:$r('app.media.ic_mine_history'),
          text:'历史记录'
        })
        this.navBuilder({
          img:$r('app.media.ic_mine_collect'),
          text:'我的收藏'
        })
        this.navBuilder({
          img:$r('app.media.ic_mine_like'),
          text:'我的点赞'
        })
        this.navBuilder({
          img:$r('app.media.ic_mine_study'),
          text:'累计学时',
          other:'10小时'
        })
      }
      .backgroundColor(Color.White)
      .width('90%')
      .height(80)
      .justifyContent(FlexAlign.Center)
      .borderRadius(10)
      .margin({bottom:10})


      Column({space:20}){
        this.toolBuilder({
          img:$r('app.media.ic_mine_history'),
          text:'历史记录'
        })
        this.toolBuilder({
          img:$r('app.media.ic_mine_history'),
          text:'历史记录'
        })
        this.toolBuilder({
          img:$r('app.media.ic_mine_history'),
          text:'历史记录'
        })
        this.toolBuilder({
          img:$r('app.media.ic_mine_history'),
          text:'历史记录'
        })
        this.toolBuilder({
          img:$r('app.media.ic_mine_history'),
          text:'历史记录'
        })
        this.toolBuilder({
          img:$r('app.media.ic_mine_history'),
          text:'历史记录'
        })

      }
      .backgroundColor(Color.White)
      .width('90%')
      .padding(10)
      .borderRadius(10)

    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.Pink)



  }
}