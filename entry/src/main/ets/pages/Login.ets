import { Prompt, router } from '@kit.ArkUI'
import { selectAccount } from '../data/DB'
import { common } from '@kit.AbilityKit'
import { User } from '../data/User'

@Entry
@Component
struct Login {

  @State account: string =''
  @State passwd: string =''

  private context: common.UIAbilityContext =
    getContext(this ) as common.UIAbilityContext

  aboutToAppear(): void {
    try{
      let Obj = router.getParams() as Record<string, string>
      this.account = Obj['username']
      this.passwd = Obj['password']
    }
    catch (e){
      console.error(e)
    }

  }

  build() {
    RelativeContainer() {
      Image($rawfile('日记-笔.png'))
        .id('icon')
        .width(80)
        .alignRules({
          top: {anchor: '__container__', align: VerticalAlign.Top},
          middle: {anchor: '__container__', align: HorizontalAlign.Center}
        })
        .margin({top: 120})

      Row(){
        Text('账号: ')
          .fontSize(18)
          .margin({left: 60})
        TextInput({placeholder: this.account})
          .fontSize(18)
          .width('60%')
          .backgroundColor('#9affffff')
          .onChange((value)=> {
            this.account = value
          })
      }
      .id('account')
      .width('90%')
      .height('10%')
      .linearGradient({
        direction: GradientDirection.Bottom,
        colors: [['#ff6af2ff', 0.0], ['#ff194b51', 1.0]]
      })
      .borderRadius(10)
      .border({radius: 10, color: Color.Transparent})
      .alignRules({
        top :{anchor: 'icon', align: VerticalAlign.Bottom},
        middle: {anchor: 'icon', align: HorizontalAlign.Center}
      })
      .margin({top: 80})

      Row(){
        Text('密码: ')
          .fontSize(18)
          .margin({left: 60})
        TextInput({placeholder: this.passwd})
          .fontSize(18)
          .width('60%')
          .backgroundColor('#9affffff')
          .onChange((value)=> {
            this.passwd = value
          })
      }
      .id('passwd')
      .width('90%')
      .height('10%')
      .linearGradient({
        direction: GradientDirection.Bottom,
        colors: [['#ff6af2ff', 0.0], ['#ff194b51', 1.0]]
      })
      .borderRadius(10)
      .border({radius: 10, color: Color.Transparent})
      .alignRules({
        top :{anchor: 'account', align: VerticalAlign.Bottom},
        middle: {anchor: 'account', align: HorizontalAlign.Center}
      })
      .margin({top: 20})


      Row(){
        Button(){
          Text('登录')
            .fontSize(18)
            .fontColor(Color.Black)
        }
        .width(80)
        .height(38)
        .buttonStyle(ButtonStyleMode.NORMAL)
        .backgroundColor('#99133c41')
        .borderRadius(10)
        .border({radius: 10, color: Color.Transparent})
        .onClick(async ()=> {

          if(this.account.length === 0 || this.passwd.length === 0){
            Prompt.showToast({
              message: '登录失败:请填写完整信息',
              duration: 1000
            })

            return
          }

          let Obj = await selectAccount(this.context, this.account)
          if(Obj.length === 0){
            Prompt.showToast({
              message: '登录失败:用户不存在',
              duration: 1000
            })

            return
          }

          Obj.forEach((item: User)=>{

            if(this.passwd !== item.ppasswd){
              Prompt.showToast({
                message: '登录失败:密码不正确',
                duration: 1000
              })

              return
            }
            else{
              router.replaceUrl({
                url: 'pages/MainPage',
                params:
                { username: this.account,
                  password: this.passwd
                }

              })
            }

          })

        })
      }
      .id('Btn')
      .width('80%')
      .height('20%')
      .justifyContent(FlexAlign.SpaceAround)
      .alignRules({
        top :{anchor: 'passwd', align: VerticalAlign.Bottom},
        middle: {anchor: 'passwd', align: HorizontalAlign.Center}
      })

      Column(){
        Text('没有帐号?注册一个!')
          .fontSize(18)
          .fontColor(Color.Black)
      }
      .width('50%')
      .height('5%')
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
      .alignRules({
        bottom :{anchor: '__container__', align: VerticalAlign.Bottom},
        middle: {anchor: 'Btn', align: HorizontalAlign.Center}
      })
      .margin({bottom: 80})
      .onClick(()=> {
        router.pushUrl({ url: 'pages/Register' })
      })
    }
    .height('100%')
    .width('100%')
    .linearGradient({
      direction: GradientDirection.Bottom,
      colors: [['#ff6af2ff', 0.0], ['#ff194b51', 1.0]]
    })
  }
}