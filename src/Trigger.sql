--- Training.Patientの更新後トリガを作成
--- ログファイルを作成する例
--- https://docs.intersystems.com/irislatestj/csp/docbook/DocBook.UI.Page.cls?KEY=GSQL_triggers#GSQL_triggers_python

--- トリガ実行時に作成されるtriggerオブジェクトをPythonスクリプトの関数に必ず渡すこと
CREATE TRIGGER LOG AFTER UPDATE ON Training.Patient
 FOR EACH ROW_AND_OBJECT
 LANGUAGE PYTHON
 {
    import sys
    sys.path+=["C:/WorkSpace/TryInterSystemsSQL2/src"]
    import sqlproc_code
    sqlproc_code.triggertest(trigger)
 }

--- トリガのコードを直接記入した例
CREATE TRIGGER LOG2 AFTER UPDATE ON Training.Patient
 FOR EACH ROW_AND_OBJECT
 LANGUAGE PYTHON
 {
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
 }

--- トリガのテスト
--- ファイルが更新されることを確認
UPDATE Training.Patient
 SET Name='テスト'
 WHERE PID='P0001'

