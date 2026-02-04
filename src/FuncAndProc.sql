--- インポートする.pyのパスはシステムのPythonPathに事前登録しておくと便利
--- 注意：現時点のバージョンではFORでクラス指定ができない（2025.1/2025.3）

--- テキストP4のストアド関数・プロシージャ
CREATE PROCEDURE ByVisitDate()
BEGIN
 select VisitDate,Count(*) as VisitCountByDate,Symptom
  from Training.Visit
  Group by VisitDate
  order by VisitDate Desc;
 END


CREATE FUNCTION RandomFunc()
RETURNS INTEGER
PROCEDURE
LANGUAGE PYTHON
{
   import random
   return random.randint(1,10)
}



--- 例
CREATE FUNCTION BySymptomFunctionEx(symptom VARCHAR)
RETURNS INTEGER
LANGUAGE Python
 {
    keywords = ["インフル","胃腸炎","RS","ＲＳ","熱"]
    return 1 if any(k in symptom for k in keywords) else 0
 }

--- pyをインポートする方法
CREATE FUNCTION BySymptomFunction(symptom VARCHAR)
RETURNS INTEGER
LANGUAGE Python
 {
    import sys
    sys.path+=["C:/WorkSpace/TryInterSystemsSQL2/src"]
    import sqlproc_code
    return sqlproc_code.by_symptomfunc1(symptom)
 }

--- 検索結果をファイル出力するストアド
CREATE PROCEDURE ByVisitDateSaveToCSV(outfile VARCHAR)
 LANGUAGE Python
 {
    import sys
    sys.path+=["C:/WorkSpace/TryInterSystemsSQL2/src"]
    import sqlproc_code
    return sqlproc_code.getby_date_symptom1(outfile)
 }


--- 作成した関数で絞り込んだ結果をファイル出力するストアド
CREATE PROCEDURE ByVisitDateSaveToCSV2(outfile VARCHAR)
 LANGUAGE Python
 {
    #import sys
    #sys.path+=["/src"]
    import sqlproc_code
    return sqlproc_code.getby_date_symptom2(outfile)
 }
