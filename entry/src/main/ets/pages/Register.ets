import { Prompt, PromptAction, router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { addAccount, selectAccount } from '../data/DB';
import { User } from '../data/User';

@Entry
@Component
struct Register {

  @State account: string =''
  @State a_count: number = 0
  @State passwd: string =''
  @State p_count: number = 0

  private context: common.UIAbilityContext =
    getContext(this) as common.UIAbilityContext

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
        TextInput()
          .fontSize(18)
          .width('60%')
          .backgroundColor('#9affffff')
          .onChange((value)=> {
            this.a_count = value.length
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
        TextInput()
          .fontSize(18)
          .width('60%')
          .backgroundColor('#9affffff')
          .onChange((value)=> {
            this.p_count = value.length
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
          Text('注册')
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
          if(this.a_count !=0 && this.p_count !=0){

            let Obj = await selectAccount(this.context, this.account) as User[]
            if(Obj.length !== 0){
              Prompt.showToast({
                message: '注册失败:用户已注册',
                duration: 1000
              })

              return
            }

            addAccount(this.context, this.account, this.passwd)

            Prompt.showToast({
              message: '注册成功',
              duration: 2000
            })

            router.replaceUrl({
              url: 'pages/Login',
              params: {
                username: this.account,
                password: this.passwd
              }
            })
          }
          else {
            let isNotNull:boolean = true
            if(this.a_count ==0){
              isNotNull = false
            }
            if(this.p_count ==0){
              isNotNull = false
            }
            if(isNotNull){
              Prompt.showToast({
                message: '注册成功',
                duration: 2000
              })
            }
            else{
              Prompt.showToast({
                message: '注册失败:请填写完整信息',
                duration: 1000
              })

              return
            }

          }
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
        Text('已有帐号?返回登录!')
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
        router.replaceUrl({ url: 'pages/Login' })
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