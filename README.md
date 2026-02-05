# InterSystems SQLの使い方～Embedded Python編～：演習補足資料

この資料は、サーバーサイドのプログラミン言語にPythonを利用した [InterSystems SQL の使い方（2日間）](https://www.intersystems.com/jp/intersystems-sql/)の演習補足資料です。

> ObjectScript用資料も別途ご用意しておりますので、必要な場合はお知らせください。

- [InterSystems SQLの使い方～Embedded Python編～：演習補足資料](#intersystems-sqlの使い方embedded-python編演習補足資料)
  - [演習1：テーブル定義の作成とデータの追加](#演習1テーブル定義の作成とデータの追加)
    - [(1)管理ポータルの起動](#1管理ポータルの起動)
    - [(2)SQLメニューを開く](#2sqlメニューを開く)
    - [(3)患者情報テーブル作成～データ登録](#3患者情報テーブル作成データ登録)
    - [(4)診察情報テーブルの作成～データ登録](#4診察情報テーブルの作成データ登録)
  - [演習2：サーバー側コードの記述](#演習2サーバー側コードの記述)
    - [(1) 事前準備](#1-事前準備)
    - [(2) Embedded PythonでSQLを実行する](#2-embedded-pythonでsqlを実行する)
      - [SQL実行方法：iris.sql.exec()](#sql実行方法irissqlexec)
      - [SQL実行方法：iris.sql.prepare()](#sql実行方法irissqlprepare)
    - [(3) ストアド関数の作成](#3-ストアド関数の作成)
    - [(4) ストアドプロシージャの作成](#4-ストアドプロシージャの作成)
    - [(5)トリガの記述方法](#5トリガの記述方法)
    - [(6)デバッグ方法](#6デバッグ方法)
  - [演習3：インデックスとチューニング](#演習3インデックスとチューニング)
    - [(1)事前準備（Training.Employeeの用意）](#1事前準備trainingemployeeの用意)
    - [(2)クエリプランを参照する](#2クエリプランを参照する)
    - [(3)選択性の計算](#3選択性の計算)
    - [(4)CREATE INDEXのDEFERオプション](#4create-indexのdeferオプション)

## 演習1：テーブル定義の作成とデータの追加

CREATE TABLE文でのテーブル定義作成と、INSERT文を利用したデータ追加、複数文の実行方法や、管理ポータルのツール使用方法を確認します。

- [(1)管理ポータルの起動](#1管理ポータルの起動)
- [(2)SQLメニューを開く](#2sqlメニューを開く)
- [(3)患者情報テーブル作成～データ登録](#3患者情報テーブル作成データ登録)
- [(4)診察情報テーブルの作成～データ登録](#4診察情報テーブルの作成データ登録)

SQL文のコピー元：[SampleTable.sql](./src/SampleTable.sql) と [insert.sql](./src/insert.sql) 

### (1)管理ポータルの起動

ブラウザを開き、以下URLを直接開くか、Windowsのタスクバーにある `IR` マークのアイコンをクリックし、**管理ポータル**を開きます。

URL：http://localhost/iris/csp/sys/UtilHome.csp または、http://localhost/irishealth/csp/sys/UtilHome.csp

<div style="page-break-before: always;"></div>

### (2)SQLメニューを開く

[管理ポータル]>[システムエクスプローラ]>[SQL] を開きます。

この時に、どのネームスペースのSQLメニューを開いているか確認します。

> 演習ではUSERネームスペースを使用していますが、開いた画面が目的のネームスペースを表示していない場合は、切り替えてください。

![](./assets/MP-SwitchNS.jpg)

<div style="page-break-before: always;"></div>

### (3)患者情報テーブル作成～データ登録

患者情報（Training.Patient）テーブルをDDL文で作成します。

![](./assets/Table-Patient-Visit.jpg)

演習で利用するSQL文全体は、[/src/SampleTable.sql](./src/SampleTable.sql)にあります。ご参照ください。

Training.Patientテーブルの作成し、サンプルデータを登録します。

```sql
CREATE TABLE Training.Patient(
    PID VARCHAR(50),
    Name NVARCHAR(50),
    DOB DATE,
    CONSTRAINT PatientPK PRIMARY KEY (PID)
)
```

サンプルデータ登録（１件）
```sql
INSERT INTO Training.Patient (PID,Name,DOB) VALUES('P0001', '赤川次郎', '2005-08-01')
```

データ登録（複数件）
```sql
INSERT INTO Training.Patient (PID, Name, DOB) VALUES
('P0002', N'川岸三郎', '2004-09-12'),
('P0003', N'百田直次郎', '2001-03-11');
```
>この実行はエラーが出ます。

💡理由：IRISは1度に複数のSQL文を実行できません。

<div style="page-break-before: always;"></div>

複数のSQLを実行する場合は、複数のSQL文を記入したファイルを用意し、SQL LOADコマンドを利用して実行します。

各SQL文の最後には、`GO` を指定します。

文例は以下の通りです。

```sql
INSERT INTO Training.Patient (PID, Name, DOB) VALUES('P0002', '川岸三郎', TO_DATE('2004-09-12', 'YYYY-MM-DD'))
go
INSERT INTO Training.Patient (PID, Name, DOB) VALUES('P0003', '百田直次郎', TO_DATE('2001-03-11', 'YYYY-MM-DD'))
go
```

ファイルのサンプルとして[insert.sql](./src/insert.sql) を用意しています。

サンプルファイルを利用して、LOAD SQLを試してみましょう。

💡LOAD SQLではファイルの文字コード指定ができません。そのためWindowsにインストールしたIRISで実行する場合は、ファイルをSJISで保存しておく必要があります（理由：ファイルI/Oの文字コードをSJISとしているため）。

管理ポータルで以下実行します。

なお、サンプルファイルのディレクトリは環境に合わせて変更してから実行してください。

```sql
LOAD SQL FROM FILE 'C:/WorkSpace/TryInterSystemsSQL2/src/insert.sql' DIALECT 'IRIS' 
 LOG TO FILE 'C:/WorkSpace/TryInterSystemsSQL2/src/insert_log.txt' IGNORE ERRORS
```
現時点で、全部で5件のデータが登録できていれば成功です。

<div style="page-break-before: always;"></div>

### (4)診察情報テーブルの作成～データ登録

診察情報テーブル（Training.Visit）テーブルをDDLで作成します。

```sql
CREATE TABLE Training.Visit(
    Patient VARCHAR(50),
    VisitDate DATE,
    Symptom VARCHAR(100),
    CONSTRAINT PatientFK FOREIGN KEY (Patient) REFERENCES Training.Patient(PID)
)
```

外部キー：`PatientFK` で設定している対象カラム：`Patient` に対してインデックスを付与します。
```sql
CREATE INDEX PatientFKIdx ON Training.Visit(Patient)
```
<div style="page-break-before: always;"></div>

次は、データ登録です。管理ポータルのインポート機能を試してみましょう。

管理ポータルのSQLメニューの[ウィザード]>[データインポート]を選択します。
![](./assets/MP-Wizard-DataImport.jpg)


インポートに使用するファイル：[VisitSample.txt](./data/VisitSample.txt)を選択します。

**サンプルファイルはUTF8で保存していますので、文字セットを「UTF8」に指定します。**

インポート対象テーブルのあるネームスペース（USER）、スキーマ名（Training）、テーブル名（Visit）を選択します。

![](./assets/MP-DataImport1.jpg)

<div style="page-break-before: always;"></div>

次の画面では、インポート対象カラムを指定します（デフォルトで全カラムが選択されています）。

![](./assets/MP-DataImport2.jpg)

<div style="page-break-before: always;"></div>

次の画面では、区切り文字の選択、日付形式を正しい形式に選択します。

![](./assets/MP-DataImport3.jpg)

<div style="page-break-before: always;"></div>

次の画面では、指定項目の確認が表示されるので間違いがなければ、完了をクリックします。
![](./assets/MP-DataImport4.jpg)

<div style="page-break-before: always;"></div>

バックグラウンドで実行されます。「バックグラウンドタスクページを参照するにはここをクリックしてください」のメッセージをクリックすると、別画面で状況確認が行えます。

![](./assets/MP-DataImport5.jpg)


正常にインポートが完了すると9行インポートされます。

試しに、SELECT文を試します。

診察日付（VisitDate）別、症状別、来院患者数を確認します。
```sql
SELECT VisitDate,Symptom,Count(*) as VisitCountByDate
FROM Training.Visit
GROUP BY VisitDate
ORDER BY VisitDate Desc
```

<div style="page-break-before: always;"></div>


## 演習2：サーバー側コードの記述

ここからは、作成したテーブルに対してストアド関数やストアドプロシージャ―を追加し、実行テストを行います。

SQL文サンプル|Pythonスクリプトファイルサンプル
--|--
[FuncAndProc.sql](./src/FuncAndProc.sql)|[sqlproc_code.py](./src/sqlproc_code.py)


### (1) 事前準備

テキスト：Module4 サーバ側コードの記述（Embedded Python）の P9～18の内容を実施します。

<br>

### (2) Embedded PythonでSQLを実行する

#### SQL実行方法：iris.sql.exec()

Embedded Pythonが実行できる Pythonシェル上で、`iris.sql.exec()`を使用してSQLを実行し結果を出力します。

IRISターミナルを開き、Pythonシェルを開きます（`:p`を入力します）。

実行例は以下の通りです。

>ターミナルへ文字列を貼り付ける時は、右クリック→貼り付け で行ってください。

```python
USER>:p
 
Python 3.12.10 (tags/v3.12.10:0cc8128, Apr  8 2025, 12:21:36) [MSC v.1943 64 bit (AMD64)] on win32
Type quit() or Ctrl-D to exit this shell.
>>>
```

Training.Patientに対するSELECT文を実行します。

```python
import iris
sql="SELECT * FROM Training.Patient"
rset=iris.sql.exec(sql)
for reco in rset:
    print(reco)
```
<div style="page-break-before: always;"></div>

引数があるパタンは以下の通りです。
```python
import iris
sql="SELECT * FROM Training.Patient WHERE PID=?"
rset=iris.sql.exec(sql,'P0001')
for reco in rset:
    print(reco)
```

ここで、DOB（誕生日）の値が数値になっていることがわかります。

これは、IRIS内では日付を内部数値して保持しているためです。

表示形形式に変更する方法がいくつかありますのでそれぞれを試します。

- TOCHAR()関数を利用する
    
  ```python
  sql="select PID,Name,TOCHAR(DOB,'YYYY-MM-DD') from Training.Patient"
  rset=iris.sql.exec(sql)
  for reco in rset:
    print(reco)
  ```
- システムユーティリティを利用する
  
  ```python
  rset=iris.sql.exec("select * from Training.Patient")
  for reco in rset:
     print(iris.system.SQL.TOCHAR(reco[2],"YYYY-MM-DD"))
  ```

<div style="page-break-before: always;"></div>

#### SQL実行方法：iris.sql.prepare()

`iris.sql.prepare()`を使用します。引数の置き換え文字として `?`（プレースホルダー）を使用します。

今回も`VisitDate`を結果で返します。

`prepare()`の実行で生成されるインスタンスに含まれている `Statement._SelectMode` プロパティ値を使って、内部日付から表示日付に変換してみましょう。

> `stmt.Statement._SelectMode=1` でモードを設定しています。

```python
sql="""
SELECT v.Patient,p.Name,v.VisitDate
FROM Training.Visit v
LEFT OUTER JOIN Training.Patient p ON p.PID=v.Patient
WHERE v.Symptom=?
"""
stmt=iris.sql.prepare(sql)
stmt.Statement._SelectMode=1
rset=stmt.execute('インフルエンザ')
for reco in rset:
  print(reco)
```

Embedded PythonでSQLの実行準備が整いましたので、いよいよ次は、ストアド関数、ストアドプロシージャの作成です。

<div style="page-break-before: always;"></div>

### (3) ストアド関数の作成

SQL文サンプル|Pythonスクリプトファイルサンプル
--|--
[FuncAndProc.sql](./src/FuncAndProc.sql)|[sqlproc_code.py](./src/sqlproc_code.py)


ストアド関数で実行する処理を、Pythonの関数として用意します。

新規でPythonスクリプトファイルを作成し、以下の名称、処理内容で関数を用意してください。

関数名|引数|処理内容
--|--|--
by_symptomfunc1|症状名（文字列）を引数とします|引数で与えられた症状を示す文字列が事前に定義された文字列<br>**["インフル","胃腸炎","RS","ＲＳ","熱“]**<br>に含まれているかをチェックし、含む場合は1、含まない場合は0を返します。

```python
def by_symptomfunc1(symptom:str) -> int:
    keywords = ["インフル","胃腸炎","RS","ＲＳ","熱"]
    return 1 if any(k in symptom for k in keywords) else 0
```

関数の作成が完了したら、ストアド関数：`BySymptomFunction()` を管理ポータルのSQL画面から作成します。

以下の例は、Pythonスクリプトファイルが `c:/WorkSpace/TryInterSystemSQL2/src/sqlproc_code.py` だった場合の例です。

※sys.pathに追加するディレクトリ、インポート名は作成名に合わせて変更してください。

```sql
CREATE FUNCTION BySymptomFunction(symptom VARCHAR)
RETURNS INTEGER
LANGUAGE Python
 {
    import sys
    sys.path+=["C:/WorkSpace/TryInterSystemsSQL2/src"]
    import sqlproc_code
    return sqlproc_code.by_symptomfunc1(symptom)
 }
```

<div style="page-break-before: always;"></div>

テスト実行します。
```sql
SELECT BySymptomFunction('インフルエンザ')
```
1が戻る予定です。

```sql
SELECT BySymptomFunction('花粉症')
```
0が戻る予定です。

または、管理ポータルのテストツールからもテストできます。

![](./assets/MP-SqlProc-test.jpg)

<div style="page-break-before: always;"></div>

### (4) ストアドプロシージャの作成
SQL文サンプル|Pythonスクリプトファイルサンプル
--|--
[FuncAndProc.sql](./src/FuncAndProc.sql)|[sqlproc_code.py](./src/sqlproc_code.py)


続いて、Training.Visitテーブルを利用して、日付別、症状別、診察数を検索し、結果をファイル出力します。ファイル名（フルパス）は引数で入力できるようにします。

実処理の内容はストアド関数の作成で用意したPythonスクリプトファイルに以下の関数を追加し、記述してください。

関数名|引数
--|--
getby_date_symptom1|出力ファイル名（フルパス）

```python
import csv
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
```

作成した関数を単体でテストしたいときは、`irispython`を使用します。

<div style="page-break-before: always;"></div>

`irispython`の配置場所は以下の通りです。

`＜IRISインストールディレクトリ＞/bin/irispython`

インストールディレクトリは任意に指定できますが、よく使われるディレクトリは以下の通りです（Windows例）。
IRIS|IRIS for Health
--|--
c:/InterSystems/IRIS/bin/irispython|c:/InterSystems/IRISHealth/bin/irispython

VSCodeのTerminalを立ち上げ、以下実行します（インストールディレクトリは環境合わせ変更してください）。
```
c:/InterSystems/IRIS/bin/irispython
```
関数実行までの流れは以下の通りです（Pythonスクリプトファイルが `c:/Workspace/TryInterSystemsSQL2/src/sqlproc_code.py` だった場合での例です）。

```python
import sys
sys.path+=["C:/WorkSpace/TryInterSystemsSQL2/src"]
import sqlproc_code
sqlproc_code.getby_date_symptom1("c:/Workspace/TryInterSystemsSQL2/src/out.txt")
```

単体テストが成功したら、次はいよいよストアドプロシージャを管理ポータルで作成します。

※sys.pathに追加するディレクトリ、インポート名は作成名に合わせて変更してください。

```sql
CREATE PROCEDURE ByVisitDateSaveToCSV(outfile VARCHAR)
 LANGUAGE Python
 {
    import sys
    sys.path+=["C:/WorkSpace/TryInterSystemsSQL2/src"]
    import sqlproc_code
    return sqlproc_code.getby_date_symptom1(outfile)
 }
```

実行後、管理ポータルのSQL入力欄で以下実行します（または、管理ポータルのテストツールからも実行できます）。

```sql
CALL ByVisitDateSaveToCSV('c:/Workspace/TryInterSystemsSQL2/src/out.txt')
```

<div style="page-break-before: always;"></div>

### (5)トリガの記述方法

トリガサンプル：[Trigger.sql](./src/Trigger.sql)

CREATE TRIGGERの中に記述する文章もLANGUAGE属性を使用すればEmbedded Pythonで記述できます。

以下の内容でトリガを作成し、動作を確認します。

トリガ名|タイミング|内容
--|--|--
LOG|AFTER UPDATE|Training.Patientの更新後トリガを作成し、更新前後の内容をログファイルに記述するようにします。<br>サンプルコードでは、Nameカラムの更新前後の内容をログファイルに記録しています。カラム名は任意に変更いただいて大丈夫です。

トリガに記述するコードについても、Pythonスクリプトファイルに関数として用意しておきます。

トリガの中では、カラムの前後の値を取得する際に使用するtriggerオブジェクトが使用できます。

そのため、関数の引数にはtriggerオブジェクトを渡すように記述します。

関数名|引数
--|--
triggertest|triggerオブジェクト

```python
def triggertest(trigger):
    with open('C:/WorkSpace/TryInterSystemsSQL2/log.txt', 'a+') as file:
        file.write("名前が更新されました")
        file.write("\nID: " + str(trigger.getfield("ID")))
        # BEFORE UPDATE DELETE のいずれか
        file.write("\nOperation: " + trigger.operation)
        oldname = trigger.getfield("Name",0)
        newname = trigger.getfield("Name",1)
        file.write("\nOld Name: " + oldname)
        file.write("\nNew Name: " + newname)
        file.write("\nChange in Name: " + str(oldname != newname) + "\n\n")
```

<div style="page-break-before: always;"></div>

続いて、トリガを管理ポータルで作成します。

```sql
CREATE TRIGGER LOG AFTER UPDATE ON Training.Patient
 FOR EACH ROW_AND_OBJECT
 LANGUAGE PYTHON
 {
    import sys
    sys.path+=["C:/WorkSpace/TryInterSystemsSQL2/src"]
    import sqlproc_code
    sqlproc_code.triggertest(trigger)
 }
```

テストとして、Training.PatientのNameの値を更新します。

```sql
UPDATE Training.Patient
 SET Name='テスト'
 WHERE PID='P0001'
```

指定の場所にログファイルができたか確認してください。

<br>

### (6)デバッグ方法

サンプルコード：[DebugTest.py](./src/DebugTest.py)

デバッグ方法詳細は、記事：[VSCode でリモートアタッチを利用して Embedded Python をデバッグする方法](https://jp.community.intersystems.com/node/587229) をご参照ください。

<div style="page-break-before: always;"></div>

## 演習3：インデックスとチューニング

現在の使用状況を確認できるSQLの実行時統計情報にも含まれている「クエリプラン」の読み方を確認します。

また、インデックス定義前後でプランがどのように変わるのかも確認します。

最後に、インデックスの維持管理方法をサンプルテーブルを利用して確認します。

SQL文のコピー元：[IndexAndTuning.sql](./src/IndexAndTuning.sql) 


<div style="page-break-before: always;"></div>

### (1)事前準備（Training.Employeeの用意）

演習で使用するテーブル：Training.Employee の作成とデータの作成を行います。

SQL文のコピー元全体はこちら：[IndexAndTuning.sql](./src/IndexAndTuning.sql)


(1) インデックス確認用テーブル（Training.Employee）を作成します。

```sql
CREATE TABLE Training.Employee (
    EmpID VARCHAR(10) COMPUTECODE {
        set {*}="EMP"_$TR($J({%%ID},4)," ","0")
    },
    Name VARCHAR(50),
    Dept VARCHAR(50),
    Location VARCHAR(50),
    Tel VARCHAR(15),
    CONSTRAINT EmployeePK PRIMARY KEY (EmpID)
)
```
(2) データ一括消去用ストアドプロシージャを用意します。

```sql
CREATE PROCEDURE DeleteAll()
FOR Training.Utils
BEGIN
    TRUNCATE TABLE Training.Employee;
END
```
実行後、ストアドプロシージャ：`Training.DeleteAll` が作成されます。

> 演習の中では使用予定はありませんが、データの再作成を行いたいときに利用できます。

(3) データ一括登録用ストアドプロシージャ（第1引数に追加したい件数を数値で入力します）

>コピー元が長いので、[IndexAndTuning.sql](./src/IndexAndTuning.sql) の以下の行以降の文章をコピーしてください。
```sql
--- (3) データ一括登録用ストアドプロシージャ（第1引数に追加したい件数を数値で入力します）
```
実行後、ストアドプロシージャ：`Training.CreateData()` が作成されます。

定義したストアドプロシージャ：`Training.CreateData()` を実行します。

引数に作成件数を指定できるので、`5000`を指定します。

<div style="page-break-before: always;"></div>

実行方法は下図の通りです。

![](./assets/MP-ProcedureRun.jpg)

成功すると、「戻り値：1」と表示されます（実行が完了したらタブを閉じで大丈夫です）。

> 💡ご参考：SQLで実行する場合は、`CALL`文を利用します。
```sql
CALL Training.CreateData(5000)
```

続いて、データが正しく作成されたか確認します。

管理ポータルのクエリ実行欄に以下入力し、結果に5000と表示されるか確認します。

```sql
select count(*) from Training.Employee
```


<div style="page-break-before: always;"></div>

### (2)クエリプランを参照する

現在、デフォルトで用意されるインデックスとユニークインデックス以外、インデックスは定義されていないことを管理ポータルを利用して確認します。

管理ポータル > システムエクスプローラ > SQL > Training.Employee選択 > 右画面で「マップ/インデックス」を✅

![](./assets/MP-Employee-MapIndex1.jpg)

この状態で、以下クエリを実行します。

```sql
SELECT 
EmpID, Name, Dept, Location, Tel
FROM Training.Employee
Where Location = '北海道'
```
実行後、クエリ入力欄のすぐ下に表示される「行数」から「グローバル参照」までをメモします。

![](./assets/MP-SQL-Employee-NoLocationIdx.jpg)

<div style="page-break-before: always;"></div>

次に、「プラン表示」ボタンをクリックします。

![](./assets/MP-SQL-Employee-NoLocationIdx-plan.jpg)

インデックスがないため、`master map` を参照し結果を表示していることがわかります（＝テーブルフルスキャンをしています）。

現在表示されている「相対コスト」をメモしてください。


<div style="page-break-before: always;"></div>

続いて、条件に指定されている `Location` に対してインデックスを定義します。

```sql
CREATE INDEX LocationIdx On Training.Employee(Location)
```

再度、クエリ実行ボタンをクリックし、「行数」から「グローバル参照」までをメモした後、「プラン表示」ボタンをクリックして、クエリプランを参照します。

![](./assets/MP-SQL-Employee-AfterLocationIdx.jpg)

インデックスが使用されているでしょうか？

>💡ヒント：Read index map Training.Employee.LocationIdx～ から始まる行が表示されていると思います。この行がある＝追加したインデックスを使用して結果を取得したことを示しています。

この他、グローバル参照数と相対コストを比較すると、インデックス追加後に両方の値が減っていることを確認できます。

この結果から、インデックスを追加したほうが良いプランであることが確認できました。

<div style="page-break-before: always;"></div>

----

⌚ お時間ある場合は、以下のクエリに対してどのインデックスが利用されるか、確認してみてください。

最初は、以下クエリの実行でインデックスが使用されているかどうか「プラン表示」ボタンを利用して確認してください。

```sql
SELECT 
EmpID, Name, Dept, Location, Tel
FROM Training.Employee
Where Location = '北海道' AND Name %Startswith '山'
```

インデックス追加前のプランを確認した後で、以下インデックスを追加します。

```sql
--- (2) Nameに対する標準インデックスを定義する
CREATE INDEX NameIdx On Training.Employee(Name)
```
```sql
--- (3) LocationとNameに対する複合インデックスを定義する
CREATE INDEX NameLocationIdx On Training.Employee(Name,Location)
```

再度、SELECT文を実行し、プランを表示します。

どのインデックスが使用されたでしょうか？？


<div style="page-break-before: always;"></div>

### (3)選択性の計算

現在のテーブル：Training.Employeeの選択性数値はどうなっているでしょうか。

管理ポータルの以下メニューを利用して確認します。

**管理ポータル > SQL > Training.Employee選択 > [フィールド]を✅**

![](./assets/MP-Employee-Selectivity1.jpg)

選択性数値が正しく入っているようです。

では、データ件数を増やして選択性数値に変化があるか確認します。

ストアドプロシージャ：Training.CreateData() を実行します。追加2000件作成したいので、引数に2000を指定します。

CALL文を利用する場合は、以下実行します。
```sql
CALL Training.CreateData(2000)
```
再度、選択性数値を確認します。

先ほどの結果を比べてどうでしょうか。変更ありましたか？

<div style="page-break-before: always;"></div>

別の画面で選択性数値の状態を確認してみます。

**Training.Employeeを選択した状態で > アクション > テーブルチューニング情報** を選択

![](./assets/MP-Employee-Selectivity2.jpg)

![](./assets/MP-Employee-Selectivity3.jpg)

**「現在のエクステントサイズ（テーブルがシャードの場合はシャード毎）」** 右側の数値を確認します。

この値は現在のレコード総数と同じでしょうか？

データが増えた後、選択性数値は未計算のため古いレコード総数のままになっています。

> パフォーマンスが劣化していない場合はこのままの数値を利用するケースがほとんどです。


<div style="page-break-before: always;"></div>

試しに、「テーブルチューニング」ボタンをクリックし、再計算してみます。

![](./assets/MP-Employee-Selectivity4.jpg)

エクステントサイズが正しいレコード数に変わったことが確認できます。

> メモ：演習で使用しているデータはランダム生成のため、図解と異なる数値になる場合もあります。


**💡まとめ**

- 選択性数値は、一度も実行したことがないテーブルに対して最初のクエリを実行する時自動計算されますが、その後は手動で計算しない限り更新されません

- 選択性数値の計算が、データが存在しないテーブルに対して実行される場合、デフォルト値を設定するため、実際の値と合わない数値が設定されます。

- 選択性数値は、データの種類数が大幅に変わった場合や、パフォーマンスが以前より劣化した場合に実行します。


<div style="page-break-before: always;"></div>

### (4)CREATE INDEXのDEFERオプション

CREATE INDEX文を実行すると、インデックス追加と既存データに対するインデックス再構築が同時に実行されます。

膨大なレコード数のテーブルに対して管理者が指定する時刻にインデックス再構築を実行したい場合、**CREATE INDEXのDEFERオプション**を使用してインデックス定義を行い、任意のタイミングで**BUILD INDEX文を使用してインデックス再構築を命令することができます。**

この演習では、DEFERオプションによりインデックスが**選択不可能**になっていること、BUILD INDEXの実行により、自動的にインデックスが**選択可能**になることを確認します。

現時点で、LocationIdxが定義されているので、一旦削除します。

```sql
DROP INDEX %NOJOURN LocationIdx ON Training.Employee
```

以下のSELECT文を管理ポータルのクエリ入力欄に指定し、「プラン表示」ボタンクリックします。

現時点ではインデックスが使用されないプランであることを確認します。
```sql
SELECT 
EmpID, Name, Dept, Location, Tel
FROM Training.Employee
Where Location = '北海道'
```
> ヒント：`Read master map Training.Employee.IDKEY, looping on the subrange of ID.` と表示されていれば、インデックス未使用のプランに変わっています。

DEFERオプションを付けたCREATE INDEX文を実行します。
```sql
CREATE INDEX LocationIdx On Training.Employee(Location) DEFER
```

実行後、管理ポータルでTraining.Employeeテーブルに対する「マップ/インデックス」の表示を確認します。

![](./assets/MP-Employee-Defer.jpg)

**「選択不可能」** と表示されていることを確認出来たら、再度同じSELECT文を「プラン表示」ボタンで確認し、まだLocationIdxが使用されていないことを確認します。

<div style="page-break-before: always;"></div>


次に、BUILD INDEXを実行し、インデックス再構築を命令します。

実行終了と同時に `LoxationIdx` が **「選択可能」** に変わるため、同じSELECT文のクエリプランが `LocationIdx` を使用するプランに変わることを確認します。

```sql
BUILD INDEX FOR TABLE Training.Employee INDEX LocationIdx
```
![](./assets/MP-Employee-BuildIndex.jpg)

同じSELECT文のクエリプランを表示します。

![](./assets/MP-Employee-BuildIndex-Plan.jpg)

`LocaionIdx` を利用するプランに変わったでしょうか？


<br>


以上で演習は終了です。

お疲れ様でした！