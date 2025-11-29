import { HmCalendar,HmCalendarSelectedDay } from '@ohmos/calendar/src/main/ets/components/HmCalendar'
import { HmNavBar } from '../commons/components'
import { logger } from '../commons/utils'
import { http } from '../commons/utils/Http'
import { ClockInfo, ClockParams } from '../models'
import { JSON } from '@kit.ArkTS'

interface DayBuilderParams {
  day: number
  text: string
}

@Entry
@Component
struct ClockInPage {

  @State
  clockInfo:ClockInfo={
    flag:false,
    clockinNumbers:0,
    clockins:[],
    totalClockinNumber:0
  }

  @State
  selectedDays:HmCalendarSelectedDay[]=[]

  async getClockInfo(params:ClockParams){
    const res = await http.request<ClockInfo>({url:'/hm/clockinInfo',params})
    // logger.info(JSON.stringify(res))
    this.clockInfo = res
    this.selectedDays = res.clockins.map(item=>({date:item.createdAt} as HmCalendarSelectedDay))//一定要保持item.createdAt 这个变量名，与http返回的结果中的createdAt保持一致，否则无法正确解析
    logger.info(JSON.stringify(this.selectedDays))
  }

  // async getClockInfo (params: ClockParams) {
  //   const res = await http.request<ClockInfo>({ url: '/hm/clockinInfo', params })
  //   this.clockInfo = res
  //   this.selectedDays = res.clockins.map(item=>({ date: item.createdAt } as HmCalendarSelectedDay))
  // }

  aboutToAppear(): void {
    const current = new Date()
    this.getClockInfo({year:current.getFullYear().toString(),month:(current.getMonth()+1).toString()})

  }

  @Builder
  dayBuilder(params: DayBuilderParams) {
    Column() {
      Row() {
        Text(params.day.toString())
          .fontSize(40)
          .fontWeight(FontWeight.Bold)
        Text('天')
          .fontSize(10)
          .fontColor($r('app.color.common_gray_01'))
          .margin({ bottom: 8, left: 10 })
      }
      .alignItems(VerticalAlign.Bottom)

      Text(params.text)
        .fontSize(10)
        .fontColor($r('app.color.common_gray_01'))
    }.margin({ right: 36 })
  }

  build() {
    Column({ space: 16 }) {
      HmNavBar({ title: '每日打卡', showRightIcon: false })
      Row() {
        this.dayBuilder({ day: this.clockInfo.totalClockinNumber, text: '累计打卡' })
        this.dayBuilder({ day: this.clockInfo.clockinNumbers, text: '连续打卡' })
      }
      .padding({ top: 10, bottom: 25, left: 16, right: 16 })
      .width('100%')
      .justifyContent(FlexAlign.Start)

      Row() {
        Row(){
          HmCalendar({
            selectedDays: this.selectedDays,
            onChangeMonth:month=>{
              const arr = month.split('-')
              this.getClockInfo({year:arr[0],month:arr[1]})
            }
          })
            .borderRadius(8)
            .border({ width: 0.5, color: '#ededed' })
            .shadow({ color: '#ededed', radius: 16 })
            .backgroundColor($r('app.color.white'))
        }
          .width('100%')
          .height(400)
          .borderRadius(8)
          .border({ width: 0.5, color: '#ededed' })
          .shadow({ color: '#ededed', radius: 16 })
          .backgroundColor($r('app.color.white'))
      }
      .padding({ left: 16, right: 16 })
    }
    .width('100%')
    .height('100%')
    .backgroundImage($r('app.media.clocked_bg'))
    .backgroundImageSize({ width: '100%' })
    .padding({top:20})
  }
}