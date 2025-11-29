import { HmNavBar } from '../commons/components';
import { faceDetector } from '@kit.CoreVisionKit';
import { sendablePhotoAccessHelper } from '@kit.MediaLibraryKit';
import { http } from '../commons/utils/Http';
import { ItemStuProgress, StudDataList, StudyRes } from '../models';
import { logger } from '../commons/utils';

@Entry
@Component
@Preview
struct StudyTimePage {
  @State message: string = 'Hello World';
  @State
  totalTime:number = 0
  @State
  studyData:StudDataList[] = []
  @State
  ItemStuProgress:ItemStuProgress[] = []
  @State
  proStuProgress:ItemStuProgress[] = []




  @Builder
  ProgressBuilder(text: string, done: number, total: number, color: string = '#87E0CD') {
    GridCol() {
      Column() {
        Row() {
          Text(text)
          Text(Math.floor(done / total * 100) + '%')
        }
        .justifyContent(FlexAlign.SpaceBetween)
        .width('100%')

        Progress({ value: done, total, type: ProgressType.Linear })
          .color(color)
          .width('100%')
      }
    }

  }

  @Builder
  DotBuilder(color: string, isDark: boolean) {
    Row() {
      Text()
        .width(7)
        .aspectRatio(1)
        .borderRadius(4)
        .backgroundColor(isDark ? color : $r('app.color.common_gray_01'))
        .margin({ right: 4 })
      Text(isDark ? '已学占比' : '未学占比')
        .fontSize(12)
        .fontColor(isDark ? $r('app.color.common_gray_03') : $r('app.color.common_gray_01'))
    }
  }

  async aboutToAppear(): Promise<void> {
    const studyRes = await http.request<StudyRes>({url:'/hm/studyInfo',method:'get'})
    logger.info(JSON.stringify(studyRes))
    this.totalTime = studyRes.totalTime
    this.studyData = studyRes.studyData
    this.ItemStuProgress = this.studyData[0].list
    this.proStuProgress = this.studyData[1].list


  }
  build() {
    Column() {
      HmNavBar({ title: '学习数据', showRightIcon: false })

      Scroll() {

        Column() {

          //
          Row() {
            Text('累计学习时长')
            Image($r('sys.media.ohos_ic_public_clock'))
              .width(14)
              .fillColor($r('app.color.common_green'))
          }
          .width('100%')
          .padding({ left: 20 })

          Row({ space: 5 }) {
            Text(Math.ceil(this.totalTime/1000/6).toString())
              .fontSize(40)
              .fontColor($r('app.color.common_green'))
              .fontWeight(FontWeight.Bold)
            Text('分钟')
              .fontSize(16)
              .fontColor($r('app.color.common_green'))
          }
          .width('100%')
          .height(40)
          .alignItems(VerticalAlign.Bottom)
          .padding({ left: 20 })

          //
          Text('知识点学习进度')
            .width('100%')
            .padding({ top: 30, left: 20 })
            .margin({ bottom: 5 })

          Column({ space: 10 }) {
            GridRow({ columns: 2, gutter: 20 }) {
              ForEach(this.ItemStuProgress,(item:ItemStuProgress)=>{
                this.ProgressBuilder(item.name,item.done,item.total)
              })
            }
            // .width('90%')
            .padding(10)

            Row({ space: 10 }) {
              this.DotBuilder('#87E0CD', true)
              this.DotBuilder('#87E0CD', false)
            }
          }
          .width('90%')
          .backgroundColor('#ffe9e9e9')
          .borderRadius(10)
          .padding(5)

          //
          //
          Text('项目学习进度')
          // .backgroundColor(Color.Pink)
            .width('90%')
            .margin({ top: 10, bottom: 10 })
          //   //
          Column({ space: 20 }) {
            GridRow({ columns: 1, gutter: 20 }) {
              ForEach(this.proStuProgress,(item:ItemStuProgress)=>{
                this.ProgressBuilder(item.name,item.done,item.total,'#C7B5ED')
              })
              GridCol() {
                Row() {
                  this.DotBuilder('#C7B5ED', true)
                  this.DotBuilder('#C7B5ED', false)
                }
              }

            }

          }
          .padding(30)

          //
        }

        // .height('120%')
        .backgroundImageSize({ width: '100%' })

      }
      // .backgroundColor(Color.Pink)
      // .scrollBar(BarState.Off)
      .width('100%')

      // .height('100%')
    }
    .padding({ top: 20 })
    .backgroundImage($r('app.media.study_time_bg'))
    .backgroundImageSize({width:'100%'})

  }
}
