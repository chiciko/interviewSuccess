@Component
@Preview
export struct Calender {
  //枚举
  monthArr:string[]=[
    'JAN','FEB','MAR','APR','MAY','JUN','JUL','AUG','SEP','OCT','NOV','DEC'
  ]

  @State
  month:number =0 //0-11 monthArr索引
  @State
  day:number =0 // 1-31 日期

  //获取当前月的天数
  getCurrentMonthDays(){
    let date = new Date()
    date.setDate(1)
    let month = date.getMonth() //当月
    date.setMonth(month+1) //设置为下个月
    date.setDate(0)//设置为上月（当前月）最后一天
    return date.getDate()
  }

  getFirstDayOfWeek(){
    let date = new Date()
    date.setDate(1)//设置为1号
    return (date.getDay()==0?6:date.getDay()-1)

  }

  aboutToAppear(): void {
    const date=new Date()
    this.month=date.getMonth() //获取到的月份比月份少1，可以直接用于 monthArr索引
    this.day=date.getDate() //获取到当前日，不会少1

  }

  build() {
    Row(){
      //左侧文字日历
      Column({space:10}){
        Text(this.monthArr[this.month])
          .fontColor('#ffc83f39')
        Text(this.day.toString().padStart(2,'0'))//转成字符串，长度为2，否则在前面补0

      }
      .padding(12)
      .backgroundColor(Color.White)
      .borderRadius(10)
      .translate({
        y:-10
      })
      .shadow({
        radius:10,
        color: '#ffb0b0b0'
      })


      //每日推荐内容
      Column({space:5}){
        Text('每日1题')
        Text('ArkTs是否支持结构？')
          .fontWeight(FontWeight.Bold)
          .fontSize(14)

      }
      .alignItems(HorizontalAlign.Start)
      .margin({left:16})


      //图形日历
      Column(){
        GridRow({columns:7,gutter:4}){

          ForEach(Array(this.getCurrentMonthDays()).fill(()=>1),(item:number,index:number)=>{
            GridCol({
              offset:index==0?this.getFirstDayOfWeek():0
            }){
              Row()
                .width(6)
                .aspectRatio(1)
                .borderRadius('50%')
                .backgroundColor(this.day==(index+1)?'#ff27ca55':'#ffd9d8d8')
            }
          })
        }

      }
      .width(100)
      .margin({
        left:12
      })
      .justifyContent(FlexAlign.Center)

    }
    .width('90%')
    .padding({
      left:16,
      right:16
    })
    .backgroundColor($r('app.color.common_gray_bg'))
    .borderRadius(10)
    .margin({
      top:10
    })
  }
}