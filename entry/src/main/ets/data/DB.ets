import { relationalStore } from "@kit.ArkData"
import { User } from "./User"

export async function getRdb(context: Context): Promise<relationalStore.RdbStore> {
  let config: relationalStore.StoreConfig = {
    name: 'User.db',
    securityLevel: relationalStore.SecurityLevel.S1
  }

  let rdb = await relationalStore.getRdbStore(context, config)

  // 检查表是否存在，如果不存在则创建
  const sqlCreateTable = `
    CREATE TABLE IF NOT EXISTS USER (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      account TEXT,
      passwd TEXT
    )
  `
  try {
    await rdb.executeSql(sqlCreateTable)
    console.log('表创建/检查完成')
  } catch (error) {
    console.error('创建表失败:', error)
  }

  return rdb
}

export async function addAccount(context: Context, Account: string, Passwd: string) {
  try {
    let rdb: relationalStore.RdbStore = await getRdb(context)
    let value: relationalStore.ValuesBucket = {
      'account': Account,
      'passwd': Passwd
    }
    console.log('插入数据:', value)
    let r = rdb.insertSync('User', value) as number
    console.log('插入成功，行ID:', r)
    return r
  } catch (error) {
    console.error('插入数据失败:', error)
    return -1
  }
}

export async function selectAccount(context: Context, Account: string){
  let rdb: relationalStore.RdbStore = await getRdb(context)

  let AccountInfo: User[] = []

  try{
    let predicate: relationalStore.RdbPredicates =
      new relationalStore.RdbPredicates('User')
    predicate.equalTo('account', Account)
    let rs = rdb.querySync(predicate)

    while (rs.goToNextRow())
    {
      AccountInfo.push({
        pid: rs.getLong(rs.getColumnIndex('id')),
        paccount: rs.getString(rs.getColumnIndex('account')),
        ppasswd: rs.getString(rs.getColumnIndex('passwd'))
      })
    }

    console.log(`查寻成功: ${AccountInfo}`)
  }
  catch (e){
    console.error('获取失败 ' + e)
    return []
  }
  return AccountInfo
}




export async function updateAccount(context: Context, Account: string, PassWord: string){
  let num:number = 0
  try {
    let rdb: relationalStore.RdbStore = await getRdb(context)
    let value: relationalStore.ValuesBucket = {
      'account': Account,
      'passwd': PassWord
    }
    let predicate: relationalStore.RdbPredicates =
      new relationalStore.RdbPredicates('User')

    predicate.equalTo('account', Account)   //对选定数据进行修改,可以省略以全部修改

    num = rdb.updateSync(value, predicate) as number

    console.log(`更新成功: Account:${Account},Password:${PassWord}`)
  }
  catch (e){
    console.error(e)
  }


  return num

}

export async function delAccount(context: Context, Account: string){
  let rdb: relationalStore.RdbStore = await getRdb(context)
  let predicate: relationalStore.RdbPredicates =
    new relationalStore.RdbPredicates('User')
  predicate.equalTo('account', Account)   //对选定数据进行删除,可以省略以全部删除
  let sum = rdb.deleteSync(predicate) as number
  return sum
}