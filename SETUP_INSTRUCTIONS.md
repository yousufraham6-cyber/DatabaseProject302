# Setup Instructions (XAMPP)

## 1. Install and start the local server
1. Install XAMPP.
2. Open XAMPP Control Panel.
3. Start **Apache** and **MySQL**.
4. Confirm that phpMyAdmin opens at `http://localhost/phpmyadmin`.

## 2. Place the project files
1. Extract the project ZIP.
2. Copy the `CSE302_PROJECT` folder into `C:\xampp\htdocs\`.
3. Confirm that `C:\xampp\htdocs\CSE302_PROJECT\index.php` exists.

## 3. Import the database
1. Open `http://localhost/phpmyadmin`.
2. Select the **Import** tab.
3. Choose this project's `database.sql` file.
4. Keep the default import settings and click **Import**.
5. Confirm that the `advising_management_db` database appears and contains the tables `users`, `students`, `instructors`, `courses`, `semesters`, `sections`, and `registrations`.

**Important:** `database.sql` recreates the project tables and replaces existing rows in those tables. Back up any database you need before importing. The script retains the account hashes and data from the supplied SQL export.

## 4. Configure the PHP database connection
Open `config.php` and check these values:

```php
$DB_HOST = 'localhost';
$DB_USER = 'root';
$DB_PASS = '';
$DB_NAME = 'advising_management_db';
```

Change the host, username, and password if your local MariaDB/MySQL installation uses different credentials. Save the file.

## 5. Open the application
Visit `http://localhost/CSE302_PROJECT/`. You should reach the home page. Use a valid account from the imported database. The SQL export contains password hashes only, not the original plaintext passwords; therefore, no demo password can be guaranteed from the supplied files.

## 6. Run the SQL validation queries
1. Open phpMyAdmin and select `advising_management_db`.
2. Open the **Import** tab and choose `validation_queries.sql`, or open the **SQL** tab and run its contents.
3. Review the result sets. In Q8, `counter_status` should show `OK` for sections whose stored enrollment counter matches their registration rows.

## 7. Troubleshooting
- **Database connection failed:** verify MySQL is running and check the four values in `config.php`.
- **Unknown database:** import `database.sql` again and confirm `advising_management_db` exists.
- **Access denied for database user:** set the correct MySQL username/password in `config.php`.
- **Blank page or PHP error:** enable PHP error reporting in your local development environment and check `C:\xampp\php\logs\php_error_log` (path may vary).
- **Stored procedure/trigger import error:** use MariaDB 10.11+ or MySQL 8.0+ and import the complete `database.sql` file through phpMyAdmin rather than executing only a selected fragment.
- **Login password unknown:** the SQL dump does not contain plaintext passwords. Reset a test account's password hash using PHP `password_hash()` and a trusted local database update, or create a new test account through a controlled process.

## 8. Stop the local server
When finished, return to XAMPP Control Panel and stop Apache and MySQL.
