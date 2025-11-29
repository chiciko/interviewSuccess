import { hilog } from '@kit.PerformanceAnalysisKit';
import { fullScreen, logger,statusBar,auth } from '../commons/utils';
import { HomePage } from './HomePage';
import { InterviewPage } from './InterviewPage';
import { MinePage } from './MinePage';
import { ProjectPage } from './ProjectPage';

// 满足persistentStorage的限制条件：UI结构已经有了，满足persistentStorage
// 加载页面前就会执行

auth.initUser()

interface TabItem{
  icon:Resource
  activeIcon:Resource
  name:string
}
@Entry
@Component
struct Index {
  //数据结构定义
  tabList:TabItem[]=[
    {
      icon:$r('app.media.tabbar_home'),
      activeIcon:$r('app.media.tabbar_home_fill'),
      name:'首页'
    },
    {
      icon:$r('app.media.tabbar_project'),
      activeIcon:$r('app.media.tabbar_project_fill'),
      name:'项目'
    },
    {
      icon:$r('app.media.tabbar_interview'),
      activeIcon:$r('app.media.tabbar_interview_fill'),
      name:'面经'
    },
    {
      icon:$r('app.media.tabbar_mine'),
      activeIcon:$r('app.media.tabbar_mine_fill'),
      name:'我的'
    }
  ]

  //当前tab
  @State
  activeIndex:number =0

  //自定义builder
  @Builder
  TabBarBuilder(item:TabItem,index:number){
    //index是已选中的索引
    Column(){
      Image(this.activeIndex==index?item.activeIcon:item.icon)
        .width(24)
        .aspectRatio(1)
      Text(item.name)
        .fontSize(12)
        .fontColor(this.activeIndex==index?$r('app.color.black'):$r('app.color.common_gray_01'))
        .margin({top:5})
    }
  }

  build() {
      Column() {
        // Button('深色').onClick((event: ClickEvent) => {
        //   fullScreen.enable(this.getUIContext())
        //   statusBar.setDarkBar(this.getUIContext(),{statusBarContentColor:'#000000'})
        // })
        // Button('浅色').onClick((event: ClickEvent) => {
        //   fullScreen.disable(this.getUIContext())
        //   statusBar.setLightBar(this.getUIContext(),{statusBarContentColor: '#ffa02020' })
        // })
        // Button('自定义颜色').onClick((event: ClickEvent) => {
        //   statusBar.setBar(this.getUIContext(),{statusBarContentColor:'#ff00ff0f'})
        // })

        Tabs(){
          ForEach(this.tabList,(i:TabItem,index:number)=>{
            TabContent(){
              if (index==0) {
                //第一个页面
                HomePage()
              } else if(index==1){
                //第二个页面
                ProjectPage()
              } else if(index==2){
                //第三个页面
                InterviewPage()
              } else if(index==3){
                //第四个页面
                MinePage()
              }

            }
            .tabBar(this.TabBarBuilder(i,index))
          })

        }
        .barPosition(BarPosition.End) //设置bar所在位置
        .divider({strokeWidth:2,color:$r('app.color.common_gray_border')}) //分割线，由于这个设置的位置是在下面，所以分割线在bar的上方
        // .tabIndex(this.activeIndex)
        .onTabBarClick((index)=>{
          this.activeIndex = index
        })
        .scrollable(false)
        .margin({bottom:15})
    }
    .height('100%')
    .width('100%')

  }
}