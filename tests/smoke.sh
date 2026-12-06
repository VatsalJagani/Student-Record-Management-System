#!/bin/bash
# Smoke and security test. It DROPS and recreates the student_db database, so never run it
# against real data. Usage: tests/smoke.sh http://127.0.0.1:8099
# Set MYSQL to the client command, e.g. MYSQL="mysql -uroot -proot" (default: mysql -uroot).
set -u
B=${1:?base URL}; R=$(cd "$(dirname "$0")/.." && pwd)
MYSQL=${MYSQL:-mysql -uroot}
$MYSQL -e "drop database if exists student_db" && $MYSQL < "$R/user_help/database/student_db.sql"
pass=0; fail=0
ok(){ if eval "$2"; then echo "PASS $1"; pass=$((pass+1)); else echo "FAIL $1"; fail=$((fail+1)); fi; }
post(){ curl -s -o /dev/null -w "%{http_code} %{redirect_url}" -d "$2" "$B$1"; }
XSS='<script>alert(1)</script>'
post /b/add_bank_sql.php "bank_name=SBI&place=Rajkot" >/dev/null
BANK=$($MYSQL -N student_db -e "select max(bank_no) from banks")
post /s/add_student_sql.php "name=Asha $XSS&mother_name=Mira'q&gender=F&birthdate=2015-05-01&cast=GEN&bank_no=$BANK&bank_ac_no=12345&aadhar_no=&uid_no=&contact_no=&rashan_no=&apl_bpl=A" >/dev/null
SID=$($MYSQL -N student_db -e "select max(sid) from students")
code=$(curl -s -o /tmp/page.html -w "%{http_code}" "$B/s/admission.php?sid=$SID"); ok "page admission loads" '[ "$code" = 200 ] && grep -q "</html>" /tmp/page.html && ! grep -qF "$XSS" /tmp/page.html'
post "/s/admission_sql.php?sid=$SID" "gr_no=101&admission_date=2021-06-10&std=3" >/dev/null
post /s/add_student_sql.php "name=Ravi&mother_name=Gita&gender=M&birthdate=2014-01-02&cast=OBC&aadhar_no=&uid_no=&contact_no=&rashan_no=&apl_bpl=B" >/dev/null
SID2=$($MYSQL -N student_db -e "select max(sid) from students")
post "/s/admission_sql.php?sid=$SID2" "gr_no=102&admission_date=2020-06-10&std=8" >/dev/null
ok "two students admitted" '[ "$($MYSQL -N student_db -e "select count(*) from gr_list")" = 2 ]'
for p in default.php s/home.php s/students.php s/list.php s/find.php s/counts.php s/std_upgrade.php s/add_student.php b/bank_details.php b/add_bank.php "s/details.php?sid=$SID" "s/details.php?gr_no=101" "s/add_student.php?sid=$SID" "b/update_bank.php?bank_no=$BANK" "s/leave_school.php?gr_no=101"; do
  code=$(curl -s -o /tmp/page.html -w "%{http_code}" "$B/$p"); ok "page $p loads" '[ "$code" = 200 ] && grep -q "</html>" /tmp/page.html'
  ok "page $p has no raw script" '! grep -qF "$XSS" /tmp/page.html'
done
ok "students list shows escaped name" 'curl -s $B/s/students.php | grep -qF "Asha &lt;script&gt;"'
ok "reflected msg escaped" '! curl -s "$B/s/home.php?msg=%3Cscript%3Ealert(1)%3C/script%3E" | grep -qF "$XSS"'
ok "reflected msg escaped (home page)" '! curl -s "$B/default.php?msg=%3Cscript%3Ealert(1)%3C/script%3E" | grep -qF "$XSS"'
n(){ curl -s "$B/s/list.php?$1" | grep -o "details.php?gr_no=" | wc -l; }
ok "list all = 2" '[ "$(n "")" = 2 ]'
ok "find name Asha = 1" '[ "$(n "f=1&find=name&value=Asha&current=2")" = 1 ]'
ok "find name SQLi = 0" '[ "$(n "f=1&find=name&value=zzz%25%27%20or%201=1%20or%20%271%27=%27&current=2")" = 0 ]'
ok "find name with quote works" '[ "$(n "f=1&find=mother_name&value=Mira%27q&current=2")" = 1 ]'
ok "find bank = 1" '[ "$(n "f=1&find=bank&value=$BANK&current=2")" = 1 ]'
ok "find std 3 current = 1" '[ "$(n "f=1&find=std&value=3&current=1")" = 1 ]'
ok "find std SQLi = 0" '[ "$(n "f=1&find=std&value=9%20or%201=1&current=2")" = 0 ]'
ok "find gender M = 1" '[ "$(n "f=1&find=gender&value=M&current=2")" = 1 ]'
ok "current list = 2" '[ "$(n "q=1&current=1")" = 2 ]'
ok "find_sql redirect encodes value" 'post /s/find_sql.php "what_select=2&find_by=name&value=a%26b" | grep -q "value=a%26b"'
post /s/leave_school_sql.php "gr_no=102&school_leaving_date=2026-04-30" >/dev/null
ok "leave school saved" '[ "$($MYSQL -N student_db -e "select school_leaving_date from gr_list where gr_no=102")" = 2026-04-30 ]'
post /s/leave_school_sql.php "gr_no=101 or 1=1&school_leaving_date=2026-01-01" >/dev/null
ok "leave school SQLi blocked" '[ "$($MYSQL -N student_db -e "select count(*) from gr_list where school_leaving_date=\"2026-01-01\"")" = 0 ]'
ok "current list = 1 after leaving" '[ "$(n "q=1&current=1")" = 1 ]'
$MYSQL student_db -e "update students set bank_no='0||1' where sid=$SID2"
ok "details with bad bank_no no SQLi" 'curl -s "$B/s/details.php?sid=$SID2" | grep -q "</html>" && ! curl -s "$B/s/details.php?sid=$SID2" | grep -q "Rajkot"'
ok "details bank shown" 'curl -s "$B/s/details.php?sid=$SID" | grep -q "Rajkot"'
ok "cross-site POST rejected" '[ "$(curl -s -o /dev/null -w "%{http_code}" -H "Origin: https://evil.example" -d "sid=$SID" $B/s/delete_student_sql.php)" = 403 ] && [ "$($MYSQL -N student_db -e "select count(*) from students where sid=$SID")" = 1 ]'
post /b/update_bank_sql.php?bank_no=$BANK "bank_name=SBI Main&place=Rajkot" >/dev/null
ok "update bank" '[ "$($MYSQL -N student_db -e "select bank_name from banks where bank_no=$BANK")" = "SBI Main" ]'
post /s/std_upgrade_sql.php "all=0&std_from=3&std_to=4" >/dev/null
ok "std upgrade" '[ "$($MYSQL -N student_db -e "select std from gr_list where gr_no=101")" = 4 ]'
post /s/delete_gr_sql.php "gr_no=102" >/dev/null
ok "delete gr (same origin)" '[ "$($MYSQL -N student_db -e "select count(*) from gr_list where gr_no=102")" = 0 ]'
post /s/delete_student_sql.php "sid=$SID2" >/dev/null
ok "delete student (same origin)" '[ "$($MYSQL -N student_db -e "select count(*) from students where sid=$SID2")" = 0 ]'
echo "passed=$pass failed=$fail"
[ "$fail" = 0 ]
