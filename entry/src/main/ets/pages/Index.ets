import { router } from '@kit.ArkUI';

@Entry
@Component
struct Index {
  @State countdown: number = 0
  private timerId: number = 0

  aboutToAppear(): void {
    this.countdown = 3
    this.timerId = setInterval(() => {
      this.countdown--
      if (this.countdown <= 0) {
        this.stopCountdown()
      }
    }, 1000)
  }

  // 停止倒计时
  stopCountdown() {
    clearInterval(this.timerId)
    router.replace({
      url: 'pages/Login'
    })
  }

  build() {
    RelativeContainer() {
      Column(){
        Button(`${this.countdown}`, {type: ButtonType.Circle})
          .width('38').height('38')
          .fontColor('#ff14506e')
          .onClick(() =>{
            this.stopCountdown()
          })
          .backgroundColor(Color.White)
      }
      .alignRules({
        top: { anchor: '__container__', align: VerticalAlign.Top},
        right: {anchor: '__container__', align: HorizontalAlign.End}
      })
      .margin(20)

      Image($rawfile('日记.png'))
        .id('img')
        .width('30%')
        .alignRules({
          center: { anchor: '__container__', align: VerticalAlign.Center},
          middle: {anchor: '__container__', align: HorizontalAlign.Center}
        })
        .margin({bottom: 60})

      Text('记事本')
        .fontSize(35)
        .fontColor(Color.Gray)
        .alignRules({
          top: { anchor: 'img', align: VerticalAlign.Bottom},
          middle: {anchor: 'img', align: HorizontalAlign.Center}
        })
        .margin({top: 30})

    }
    .height('100%')
    .width('100%')
    .backgroundColor('#ff71bdcd')

  }
}