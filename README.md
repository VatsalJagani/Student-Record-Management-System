# Student Record Management System

[![Test](https://github.com/VatsalJagani/Student-Record-Management-System/actions/workflows/test.yml/badge.svg)](https://github.com/VatsalJagani/Student-Record-Management-System/actions/workflows/test.yml)

A small PHP and MySQL app for primary schools to keep student records, the General Register (GR), admissions, school leaving and bank details.

**Author:** Vatsal Jagani

## Features

- **Students:** add, update, view and delete student details.
- **General Register:** admissions, GR numbers, school leaving dates.
- **Find:** search by name, GR no., STD, gender, cast, bank, dates and more.
- **Mass STD update:** move every class up one STD in one click (STD 8 students leave automatically).
- **Banks:** keep the bank list used in student details.
- **Counts:** totals per STD at a glance.

## Run it

### Windows (XAMPP)

1. Install [XAMPP](https://www.apachefriends.org/) and start **Apache** and **MySQL**.
2. Copy the `school` folder to `C:\xampp\htdocs\`.
3. Click **Admin** next to MySQL, open **Import** and choose `user_help\database\student_db.sql` from this repo.
4. Open <http://localhost/school>.

### Any OS (PHP built-in server)

```bash
mysql -uroot < user_help/database/student_db.sql
cd school
SRMS_DB_PASSWORD=yourpassword php -d output_buffering=4096 -S 127.0.0.1:8099
```

Then open <http://127.0.0.1:8099>. `SRMS_DB_HOST`, `SRMS_DB_USER` and `SRMS_DB_PASSWORD` set the database account (default: XAMPP's `root` with no password).

## Keep it safe

The app has no login. Anyone who can open it can read and change student records, including Aadhaar numbers and parents' phone numbers.

- Run it on the school's own computer and open it only as `localhost`. Don't expose it to the internet or the school network.
- Set a MySQL root password in XAMPP and pass it with `SRMS_DB_PASSWORD`.
- Back up regularly (below).

## Backup and restore

- **Backup:** in phpMyAdmin select `student_db`, click **Export**, then **Go**.
- **Restore:** select `student_db`, drop its tables, click **Import** and choose the backup file.

## Using the app

- Add banks first, then students.
- In a student table, click a column header to hide that column, and the button that appears to show it again.
- Messages show at the bottom of the page. Click **×** to close them.

## Tests

`tests/smoke.sh` loads every page and checks adding, finding, updating and deleting records, plus protection against SQL injection, script injection (XSS) and cross-site form posts. It **drops and recreates `student_db`**, so run it only on a test database:

```bash
MYSQL="mysql -uroot" tests/smoke.sh http://127.0.0.1:8099
```

GitHub Actions runs it on every pull request.
