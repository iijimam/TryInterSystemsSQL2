# Pythonスクリプトファイルインポート時、USERネームスペースに
# デバッグテスト用に以下名称でサンプルテーブル、データを作成します。
# 　テーブル：ISJ.DebugTest
# 　グローバル：^ISJPerson、^ISJEdge
import iris
import argparse

#デバッグテスト用準備
def prepare():
    try:
        #サンプル用テーブル作成
        
        sql="CREATE TABLE IF NOT EXISTS ISJ.DebugTest (Name VARCHAR(50), Email VARCHAR(50))"
        rset=iris.sql.exec(sql)
        #サンプルデータ登録
        rset=iris.sql.exec("TRUNCATE TABLE ISJ.DebugTest")
        sql="INSERT INTO ISJ.DebugTest (Name,Email) VALUES('テスト太郎','taro@mail.com')"
        rset=iris.sql.exec(sql)

        #サンプルグローバル作成
        person=iris.gref("ISJPerson")
        edge=iris.gref("ISJEdge")
        person.kill([None])
        edge.kill([None])
        person["サザエさん"]="主人公"
        person["マスオさん"]="サザエさんの旦那さん"
        person["タラちゃん"]="サザエさんの子供"
        person["波平"]="サザエさんの父"
        person["フネ"]="サザエさんの母"
        person["カツオ"]="サザエさんの弟"
        person["ワカメ"]="サザエさんの妹"
        edge["サザエさん","マスオさん"]=""
        edge["サザエさん","タラちゃん"]=""
        edge["サザエさん","波平"]=""
        edge["サザエさん","フネ"]=""
        edge["サザエさん","カツオ"]=""
        edge["サザエさん","ワカメ"]=""
    except:
        raise

#Email作成用関数
def create_email(input="dummy") -> str:
    email=input + "@mail.com"
    return email

#デバッグテスト用関数
def run(name="dummy"):
    try:
        sql="INSERT INTO ISJ.DebugTest (Name,Email) VALUES(?,?)"
        stmt=iris.sql.prepare(sql)
        email=create_email(name)
        rset=stmt.execute(name,email)

        print("**ISJ.DebugTestの中身は**")
        rset=iris.sql.exec("SELECT * FROM ISJ.DebugTest")
        for reco in rset:
            print(reco)
        
        #グローバルの参照
        print("\n**サザエさん登場人物は**")
        person=iris.gref("^ISJPerson")
        sub=""
        while True:
            sub=person.order([sub])
            if sub==None:
                break
            print(sub)

        print("\n**サザエさんと繋がりのある人は**")
        edge=iris.gref("^ISJEdge")
        sub=""
        while True:
            sub=edge.order(["サザエさん",sub])
            if sub==None:
                break
            print(sub)
    except:
        raise

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--mode", choices=["prepare", "run"], default=None)
    parser.add_argument("--name", default="dummy")
    args = parser.parse_args()

    mode = args.mode

    if mode == "prepare":
        prepare()
    else:
        run(args.name)

if __name__ == "__main__":
    main()