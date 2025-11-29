@Component
@Preview
export struct ClockIn {
  @State
  clockNum:number=0
  build() {
    Row(){
      if (this.clockNum==0){
        Column(){
          Text('打卡')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
        }
        .position({
          x:30,
          y:0
        })

      } else {
        Column(){
          Text('已连续打卡')
            .fontSize(8)
            .translate({
              x:10,
              y:1
            })
          Text(`${this.clockNum} 天`)
            .fontSize(10)
            .fontWeight(FontWeight.Bold)
            .translate({
              x:8,
              y:1
            })

        }
      }
    }
    .width(80)
    .height(28)
    .backgroundImage(this.clockNum==0?$r('app.media.ic_common_unclock'):$r('app.media.ic_common_clocked'))
    .justifyContent(FlexAlign.Center)



  }
}