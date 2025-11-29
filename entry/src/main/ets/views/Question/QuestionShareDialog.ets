import { UserStoreKey } from '../../commons/utils/Auth'
import { QuestionDetail, User } from '../../models'
import { ComponentSnapshot } from '@ohos.arkui.UIContext'
import { componentSnapshot, promptAction } from '@kit.ArkUI'
import image from '@ohos.multimedia.image'
import { fileIo, fileUri } from '@kit.CoreFileKit'
import { photoAccessHelper } from '@kit.MediaLibraryKit'

@CustomDialog
@Preview
export struct QuestionShareDialog {
  @Prop
  @Require
  item:QuestionDetail
  @StorageProp(UserStoreKey)
  user:User = {} as User
  controller:CustomDialogController

  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Column({ space: 20 }) {
        Image($r('app.media.ic_interview_logo'))
          .width(40)
          .height(40)
        Text('面试通，搞定企业面试题')
        Divider()
          .strokeWidth(0.5)
          .color($r('app.color.common_gray_border'))
        Text('大厂面试题：' + this.item.stem)
          .fontSize(12)
          .maxLines(2)
          .fontWeight(600)
          .width('100%')
          .lineHeight(24)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        QRCode(this.item.id.toString())
          .width(160)
          .height(160)
          .alignSelf(ItemAlign.Center)
        Text('扫码查看答案')
          .fontSize(12)
          .alignSelf(ItemAlign.Center)
        Blank()
        Text('分享来自：' +  this.user.username||this.user.nickName )
          .fontSize(12)
      }
      .id('share')
      .padding(20)
      .alignItems(HorizontalAlign.Start)
      .width(300)
      .height(500)
      .backgroundColor($r('app.color.white'))


      Row() {
        // Text('保存到本地')


        SaveButton()
          .fontColor($r('app.color.white'))
          .fontSize(14)
          .padding(12)
          .backgroundColor($r('app.color.common_main_color'))
          .onClick(async ()=>{
            //1将图片保存到缓存
            //1.1截图
            const pixelmap=componentSnapshot.getSync('share')
            //1.2打包压缩
            const imagePacker = image.createImagePacker()
            const arrayBuffer = await imagePacker.packing(pixelmap, { format: 'image/jpeg', quality: 98 })
            //1.3存储图片

            const imagePath = this.getUIContext().getHostContext()?.cacheDir+'/'+Date.now()+'.jpeg'
            const file=fileIo.openSync(imagePath,fileIo.OpenMode.READ_WRITE|fileIo.OpenMode.CREATE)
            fileIo.writeSync(file.fd,arrayBuffer)
            fileIo.closeSync(file.fd)
            // promptAction.showToast({message:'图片保存成功'})


            //2缓存图片放到相册中
            const uri = fileUri.getUriFromPath(imagePath)
            const assetChangeRequest = photoAccessHelper.MediaAssetChangeRequest.createImageAssetRequest(this.getUIContext().getHostContext(),uri)
            const phAccessHelper = photoAccessHelper.getPhotoAccessHelper(this.getUIContext().getHostContext())
            await phAccessHelper.applyChanges(assetChangeRequest)
            this.controller.close()

            promptAction.showToast({message:'图片保存成功'})
          })


      }
      .borderRadius({ topLeft: 8 })
      .clip(true)
    }
    .borderRadius(8)
    .clip(true)
  }
}