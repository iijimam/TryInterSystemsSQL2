CREATE TABLE Test.Person (
    Name VARCHAR(50),
    Email VARCHAR(50)
)

INSERT Test.Person (Name) VALUES('AAA')
INSERT Test.Person (Name) VALUES('BBB')


CREATE FUNCTION Func1(account VARCHAR)
RETURNS VARCHAR
FOR Test.Utils
LANGUAGE Python
{
    return account+"@mail.com"
}

CREATE FUNCTION Func2(moji VARCHAR)
RETURNS VARCHAR
FOR Test.Utils
LANGUAGE Python
{
    return moji
}

CREATE FUNCTION Func3(account VARCHAR)
RETURNS VARCHAR
FOR Utils
LANGUAGE Python
{
    return account+"@mail.com"
}

CREATE PROCEDURE Proc1(account VARCHAR)
RETURNS VARCHAR
FOR Test.Utils
LANGUAGE Python
{
    import iris
    sql="select Test.Func1(?)"
    stmt=iris.sql.prepare(sql)
    rset=stmt.execute(account)
    return next(rset)[0]
}

CREATE PROCEDURE Proc1()
RETURNS VARCHAR
FOR Test.Utils
LANGUAGE Python
{
    import iris
    sql="select Test.Func1('a')"
    rset=iris.sql.exec(sql)
    return next(rset)[0]
}
CREATE PROCEDURE Proc2()
RETURNS VARCHAR
LANGUAGE Python
{
    import iris
    sql="select Func2('a')"
    rset=iris.sql.exec(sql)
    return next(rset)[0]
}

CREATE PROCEDURE Proc3()
RETURNS VARCHAR
FOR Utils
LANGUAGE Python
{
    import iris
    sql="select Func3('a')"
    rset=iris.sql.exec(sql)
    return next(rset)[0]
}


CREATE PROCEDURE Proc2()
RETURNS VARCHAR
LANGUAGE Python
{
    import iris
    sql="select Func1('a')"
    rset=iris.sql.exec(sql)
    return next(rset)[0]
}

CREATE PROCEDURE Proc2(moji VARCHAR)
FOR Test.Utils
LANGUAGE Python
{
    import iris
    sql="select Test.Func2(?)"
    stmt=iris.sql.prepare(sql)
    rset=stmt.execute(moji)
    return next(rset)
}

--- エラーが出たらそのままraiseでストアドのエラー拾える
--- [SQLCODE: <-149>:<SQL 関数でエラーが発生しました>]
--- [%msg: <SQL Function SQLUSER.ERR1 failed with error: SQLCODE=-400,%msg=エラー #5002: ObjectScript エラー:<PYTHON EXCEPTION> *<class 'ZeroDivisionError'>: division by zero>]
CREATE PROCEDURE Err1(a INT,b INT)
RETURNS INT
LANGUAGE Python
{
    try:
        sum=a/b
        return sum
    except:
        raise
}

--- トリガテスト
 
CREATE TRIGGER LOG AFTER UPDATE ON Training.Patient
 LANGUAGE PYTHON
 {
    with open('/opt/src/loglog.txt', 'a+') as file:
        file.write("名前が更新されました")
        file.write("\nID: " + str(trigger.getfield("ID")))
        # BEFORE UPDATE　DELETEのいずれか
        file.write("\nOperation: " + trigger.operation)
        oldname = trigger.getfield("Name",0)
        newname = trigger.getfield("Name",1)
        changed = (oldname != newname)
        file.write("\nOld Name: " + oldname)
        file.write("\nNew Name: " + newname)
        file.write("\nChange in Name: " + str(oldname != newname) + "\n\n")
 }