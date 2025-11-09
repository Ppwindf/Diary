import { prompt, router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { User } from '../data/User';
import { selectAccount, updateAccount, delAccount, addAccount } from '../data/DB';

@Entry
@Component
struct MainPage {

  private context: common.UIAbilityContext =
    getContext(this) as common.UIAbilityContext

  @State users: User[] = []
  @State selected_Obj: User[] = []

  @State this_username: string = ''
  @State this_password: string = ''

  @State isShowPasswd: boolean = false

  // 对话框显示状态
  @State showChangePasswordDialog: boolean = false
  @State showAddUserDialog: boolean = false
  @State showDeleteConfirmDialog: boolean = false

  // 输入值
  @State newPassword: string = ''
  @State newUsername: string = ''
  @State newUserPassword: string = ''

  async aboutToAppear(): Promise<void> {
    await this.refreshData();
  }

  // 刷新数据方法
  async refreshData(): Promise<void> {
    try {
      let all_Obj = await selectAccount(this.context, '')
      this.users = [...all_Obj]

      let this_user = router.getParams() as Record<string, string>
      this.this_username = this_user['username'] || ''
      this.this_password = this_user['password'] || ''

      // 重新查询当前用户信息，确保密码是最新的
      this.selected_Obj = await selectAccount(this.context, this.this_username)

      // 如果查询到用户信息，更新当前密码显示
      if (this.selected_Obj.length > 0 && this.selected_Obj[0]) {
        this.this_password = this.selected_Obj[0].ppasswd;
      }
    }
    catch (e) {
      console.error('aboutToAppear error:', e)
    }
  }

  // 修改密码
  async onChangePassword(): Promise<void> {
    if (!this.newPassword) {
      prompt.showToast({ message: '密码不能为空', duration: 2000 });
      return;
    }

    try {
      const updateResult = await updateAccount(this.context, this.this_username, this.newPassword);
      if (updateResult > 0) {
        prompt.showToast({ message: '密码修改成功', duration: 2000 });
        // 直接更新当前密码显示
        this.this_password = this.newPassword;
        this.newPassword = '';
        this.showChangePasswordDialog = false;
        // 刷新数据确保数据库和UI同步
        await this.refreshData();
      } else {
        prompt.showToast({ message: '密码修改失败', duration: 2000 });
      }
    } catch (error) {
      console.error('修改密码失败:', error);
      prompt.showToast({ message: '修改密码失败', duration: 2000 });
    }
  }

  // 删除用户
  async onDeleteUser(): Promise<void> {
    try {
      const deleteResult = await delAccount(this.context, this.this_username);
      if (deleteResult > 0) {
        prompt.showToast({ message: '用户删除成功', duration: 2000 });
        setTimeout(() => {
          router.replaceUrl({ url: 'pages/Login' });
        }, 1500);
      } else {
        prompt.showToast({ message: '用户删除失败', duration: 2000 });
      }
    } catch (error) {
      console.error('删除用户失败:', error);
      prompt.showToast({ message: '删除用户失败', duration: 2000 });
    }
  }

  // 添加用户
  async onAddUser(): Promise<void> {
    if (!this.newUsername || !this.newUserPassword) {
      prompt.showToast({ message: '用户名和密码不能为空', duration: 2000 });
      return;
    }

    try {
      // 检查用户是否已存在
      const existingUsers = await selectAccount(this.context, this.newUsername);
      if (existingUsers.length > 0) {
        prompt.showToast({ message: '用户名已存在', duration: 2000 });
        return;
      }

      // 添加用户到数据库
      const addResult = await addAccount(this.context, this.newUsername, this.newUserPassword);
      if (addResult > 0) {
        prompt.showToast({ message: '用户添加成功', duration: 2000 });
        this.newUsername = '';
        this.newUserPassword = '';
        this.showAddUserDialog = false;
        await this.refreshData();
      } else {
        prompt.showToast({ message: '用户添加失败', duration: 2000 });
      }
    } catch (error) {
      console.error('添加用户失败:', error);
      prompt.showToast({ message: '添加用户失败', duration: 2000 });
    }
  }

  // 退出登录方法
  logout(): void {
    router.replaceUrl({ url: 'pages/Login' });
  }

  build() {
    RelativeContainer() {
      Button('退出登录')
        .id('logoutBtn')
        .width(80).height(40)
        .fontColor(Color.Black)
        .backgroundColor('#b2ff4848')
        .alignRules({
          top: { anchor: '__container__', align: VerticalAlign.Top },
          right: { anchor: '__container__', align: HorizontalAlign.End }
        })
        .margin(10)
        .onClick(() => {
          this.logout();
        })

      Column({ space: 10 }) {
        Text('用户管理')
          .fontSize(36)
          .fontColor(Color.Black)
          .alignSelf(ItemAlign.Center)
          .margin(10)

        // 当前用户信息区域
        Column() {
          Text('当前用户')
            .alignSelf(ItemAlign.Start)
            .fontSize(20)
            .fontColor(Color.Black)
            .margin(10)

          Divider()
            .strokeWidth(2)
            .width('100%')
            .color(Color.Gray)

          Row(){
            if (this.selected_Obj.length > 0 && this.selected_Obj[0]) {
              Text('ID:')
                .width(80)
                .fontSize(14)
                .fontColor(Color.Black)

              Text(`${this.selected_Obj[0].pid}`)
                .fontSize(14)
                .fontColor(Color.Black)
            } else {
              Text('ID: 未找到用户信息')
                .width('100%')
                .fontSize(14)
                .fontColor(Color.Red)
            }
          }
          .width('100%')
          .alignSelf(ItemAlign.Start)
          .margin(10)

          Divider()
            .color(Color.Gray)
            .strokeWidth(1)

          Row(){
            Text('用户名:')
              .width(80)
              .fontSize(14)
              .fontColor(Color.Black)
            Text(`${this.this_username}`)
              .fontSize(14)
              .fontColor(Color.Black)
          }
          .width('100%')
          .alignSelf(ItemAlign.Start)
          .margin(10)

          Divider()
            .color(Color.Gray)
            .strokeWidth(1)

          Row() {
            if (this.isShowPasswd) {
              Text('密码:')
                .width(80)
                .fontSize(14)
                .fontColor(Color.Black)

              Text(`${this.this_password}`)
                .fontSize(14)
                .fontColor(Color.Black)
            }
            else {
              Text(`密码:          •••`)
                .width('70%')
                .fontSize(14)
                .fontColor(Color.Black)
            }
            Button(this.isShowPasswd ? '隐藏' : '显示')
              .width('25%')
              .height('15%')
              .position({x:'65%',y: '-1%'})
              .onClick(() => {
                this.isShowPasswd = !this.isShowPasswd
              })
          }
          .width('100%')
          .margin(30)
          .alignSelf(ItemAlign.Start)
          .margin(10)

        }
        .width('90%').height('30%')
        .backgroundColor('#4d7bc3ea')
        .borderRadius(10)
        .border({ radius: 10, color: Color.Transparent })
        .alignSelf(ItemAlign.Center)

        // 按钮区域 - 优化布局
        Column({ space: 15 }) {
          // 第一行：修改密码和添加用户
          Row({ space: 20 }) {
            Button('修改密码')
              .width('48%')
              .margin({top: 30})
              .fontColor(Color.White)
              .backgroundColor('#ff172ebc')
              .fontSize(20)
              .height(65)
              .borderRadius(10)
              .onClick(() => {
                this.showChangePasswordDialog = true;
                this.newPassword = '';
              })

            Button('添加用户')
              .width('48%')
              .margin({top: 30})
              .fontColor(Color.White)
              .backgroundColor('#ff172ebc')
              .fontSize(20)
              .height(65)
              .borderRadius(10)
              .onClick(() => {
                this.showAddUserDialog = true;
                this.newUsername = '';
                this.newUserPassword = '';
              })
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)

          // 第二行：删除用户（单独居中显示）
          Button('删除用户')
            .width('80%')
            .margin({top: 30})
            .fontColor(Color.White)
            .backgroundColor('#b2ff0000')
            .fontSize(20)
            .height(60)
            .borderRadius(10)
            .onClick(() => {
              this.showDeleteConfirmDialog = true;
            })
            .alignSelf(ItemAlign.Center)

        }
        .width('90%').height('45%')
        .margin({top: 30})
        .backgroundColor('#817bc3ea')
        .borderRadius(15)
        .border({ radius: 15, color: Color.Transparent })
        .alignSelf(ItemAlign.Center)
        .padding(15)

      }
      .width('80%')
      .height('80%')
      .backgroundColor(Color.White)
      .border({ radius: 30, color: Color.Transparent })
      .borderRadius(30)
      .alignRules({
        top: { anchor: 'logoutBtn', align: VerticalAlign.Bottom },
        middle: { anchor: '__container__', align: HorizontalAlign.Center }
      })
      .margin({ top: 30 })

      // 修改密码对话框
      if (this.showChangePasswordDialog) {
        Column({ space: 20 }) {
          Text('修改密码')
            .fontSize(24)
            .fontColor(Color.Black)
            .fontWeight(FontWeight.Bold)

          Text('请输入新密码')
            .fontSize(16)
            .fontColor(Color.Gray)

          TextInput({ placeholder: '新密码', text: this.newPassword })
            .width('90%')
            .height(40)
            .backgroundColor(Color.White)
            .border({ width: 1, color: Color.Gray })
            .borderRadius(8)
            .padding(10)
            .onChange((value: string) => {
              this.newPassword = value
            })

          Row({ space: 20 }) {
            Button('取消')
              .width(120)
              .height(40)
              .backgroundColor('#cccccc')
              .fontColor(Color.Black)
              .onClick(() => {
                this.showChangePasswordDialog = false
                this.newPassword = ''
              })

            Button('确定')
              .width(120)
              .height(40)
              .backgroundColor('#007DFF')
              .fontColor(Color.White)
              .onClick(() => {
                this.onChangePassword()
              })
          }
        }
        .width('80%')
        .padding(20)
        .backgroundColor(Color.White)
        .borderRadius(16)
        .shadow({ radius: 20, color: '#1a000000', offsetX: 0, offsetY: 0 })
        .position({ x: '10%', y: '30%' })
      }

      // 添加用户对话框
      if (this.showAddUserDialog) {
        Column({ space: 20 }) {
          Text('添加用户')
            .fontSize(24)
            .fontColor(Color.Black)
            .fontWeight(FontWeight.Bold)

          Text('请输入用户信息')
            .fontSize(16)
            .fontColor(Color.Gray)

          TextInput({ placeholder: '用户名', text: this.newUsername })
            .width('90%')
            .height(40)
            .backgroundColor(Color.White)
            .border({ width: 1, color: Color.Gray })
            .borderRadius(8)
            .padding(10)
            .onChange((value: string) => {
              this.newUsername = value
            })

          TextInput({ placeholder: '密码', text: this.newUserPassword })
            .width('90%')
            .height(40)
            .backgroundColor(Color.White)
            .border({ width: 1, color: Color.Gray })
            .borderRadius(8)
            .padding(10)
            .onChange((value: string) => {
              this.newUserPassword = value
            })

          Row({ space: 20 }) {
            Button('取消')
              .width(120)
              .height(40)
              .backgroundColor('#cccccc')
              .fontColor(Color.Black)
              .onClick(() => {
                this.showAddUserDialog = false
                this.newUsername = ''
                this.newUserPassword = ''
              })

            Button('确定')
              .width(120)
              .height(40)
              .backgroundColor('#007DFF')
              .fontColor(Color.White)
              .onClick(() => {
                this.onAddUser()
              })
          }
        }
        .width('80%')
        .padding(20)
        .backgroundColor(Color.White)
        .borderRadius(16)
        .shadow({ radius: 20, color: '#1a000000', offsetX: 0, offsetY: 0 })
        .position({ x: '10%', y: '25%' })
      }

      // 删除确认对话框
      if (this.showDeleteConfirmDialog) {
        Column({ space: 20 }) {
          Text('删除用户')
            .fontSize(24)
            .fontColor(Color.Black)
            .fontWeight(FontWeight.Bold)

          Text(`确定要删除用户 "${this.this_username}" 吗？\n此操作不可恢复！`)
            .fontSize(16)
            .fontColor(Color.Gray)
            .textAlign(TextAlign.Center)

          Row({ space: 20 }) {
            Button('取消')
              .width(120)
              .height(40)
              .backgroundColor('#cccccc')
              .fontColor(Color.Black)
              .onClick(() => {
                this.showDeleteConfirmDialog = false
              })

            Button('确定删除')
              .width(120)
              .height(40)
              .backgroundColor('#FF0000')
              .fontColor(Color.White)
              .onClick(() => {
                this.showDeleteConfirmDialog = false
                this.onDeleteUser()
              })
          }
        }
        .width('80%')
        .padding(20)
        .backgroundColor(Color.White)
        .borderRadius(16)
        .shadow({ radius: 20, color: '#1a000000', offsetX: 0, offsetY: 0 })
        .position({ x: '10%', y: '35%' })
      }

    }
    .height('100%')
    .width('100%')
    .linearGradient({
      direction: GradientDirection.Bottom,
      colors: [['#ff6af2ff', 0.0], ['#ff194b51', 1.0]]
    })
  }
}