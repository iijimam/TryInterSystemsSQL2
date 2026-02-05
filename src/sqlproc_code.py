import iris
import re
import csv

#含まれているかをチェックする
def by_symptomfunc1(symptom:str) -> int:
    keywords = ["インフル","胃腸炎","RS","ＲＳ","熱"]
    return 1 if any(k in symptom for k in keywords) else 0

# 正規表現でチェックする
def by_symptomfunc2(symptom:str) -> int:
    pattern = re.compile(r"(インフル|胃腸炎|RS|ＲＳ|熱)")
    if pattern.search(symptom):
        return 1
    else :
        return 0

# 検索結果をファイル出力
def getby_date_symptom1(outfile:str):
    sql="""
SELECT VisitDate,Symptom,Count(*) as visitnum
FROM Training.Visit
Group by VisitDate,Symptom
Order by VisitDate Desc   
    """
    rset=iris.sql.exec(sql)

    with open(outfile, "w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        # ヘッダ
        writer.writerow(["通院日付","症状","通院数"])
        # 本体
        for row in rset:
            writer.writerow(row)
    return

# 作成した関数を使って絞り込んだ結果をファイル出力
def getby_date_symptom2(outfile:str):
    sql="""
SELECT VisitDate,Symptom,Count(*) as visitnum
FROM Training.Visit
WHERE BySymptomFunction(Symptom)=1
Group by VisitDate,Symptom
Order by VisitDate Desc
    """
    stmt=iris.sql.prepare(sql)
    stmt.Stetement._SelectMode=1  # 表示形式をODBCモードに変更
    rset=stmt.execute()

    with open(outfile, "w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        # ヘッダ
        writer.writerow(["通院日付","症状","通院数"])
        # 本体
        for row in rset:
            writer.writerow(row)
    return

# 引数のtriggerはIRISの処理内で作成されるオブジェクト
# 必ず引数に指定すること
def triggertest(trigger):
    with open('C:/WorkSpace/TryInterSystemsSQL2/src/log.txt', 'a+',encoding="utf-8") as file:
        file.write("名前が更新されました")
        file.write("\nID: " + str(trigger.getfield("ID")))
        # BEFORE UPDATE DELETE のいずれか
        file.write("\nOperation: " + trigger.operation)
        oldname = trigger.getfield("Name",0)
        newname = trigger.getfield("Name",1)
        file.write("\nOld Name: " + oldname)
        file.write("\nNew Name: " + newname)
        file.write("\nChange in Name: " + str(oldname != newname) + "\n\n")

