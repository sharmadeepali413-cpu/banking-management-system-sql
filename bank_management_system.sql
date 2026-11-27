-- ROLES
-- drop database bank_managment_system;
create database bank_managment_system;
use bank_managment_system;
CREATE TABLE roles (
    role_id INT PRIMARY KEY AUTO_INCREMENT,
    role_name VARCHAR(50) UNIQUE NOT NULL
);

-- PERMISSIONS
CREATE TABLE permissions (
    permission_id INT PRIMARY KEY AUTO_INCREMENT,
    permission_name VARCHAR(100) NOT NULL,
    description TEXT
);

-- ROLE-PERMISSIONS
CREATE TABLE role_permissions (
    role_id INT,
    permission_id INT,
    PRIMARY KEY (role_id, permission_id),
    FOREIGN KEY (role_id) REFERENCES roles(role_id),
    FOREIGN KEY (permission_id) REFERENCES permissions(permission_id)
);

-- USERS (LOGIN CREDENTIALS)
CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    employee_id INT UNIQUE,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL, -- Use bcrypt
    role_id INT NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id),
    FOREIGN KEY (role_id) REFERENCES roles(role_id)
);

-- CUSTOMERS
CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    address TEXT,
    national_id VARCHAR(50) UNIQUE NOT NULL,
    date_of_birth DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- BRANCHES
CREATE TABLE branches (
    branch_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    location TEXT,
    phone VARCHAR(20)
);

-- EMPLOYEES
CREATE TABLE employees (
    employee_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    position VARCHAR(50),
    branch_id INT,
    hire_date DATE,
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
);

-- ACCOUNTS
CREATE TABLE accounts (
    account_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    branch_id INT NOT NULL,
    account_type ENUM('Savings', 'Checking', 'Fixed Deposit') NOT NULL,
    balance DECIMAL(15,2) DEFAULT 0.00,
    status ENUM('Active', 'Closed', 'Frozen') DEFAULT 'Active',
    opened_date DATETIME DEFAULT current_timestamp,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
);

-- TRANSACTIONS
CREATE TABLE transactions (
    transaction_id INT PRIMARY KEY AUTO_INCREMENT,
    account_id INT NOT NULL,
    transaction_type ENUM('Deposit', 'Withdrawal', 'Transfer') NOT NULL,
    amount DECIMAL(15, 2) NOT NULL,
    transaction_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    performed_by INT, -- User ID who performed the transaction
    description TEXT,
    FOREIGN KEY (account_id) REFERENCES accounts(account_id),
    FOREIGN KEY (performed_by) REFERENCES users(user_id)
);

-- LOANS
CREATE TABLE loans (
    loan_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    branch_id INT NOT NULL,
    amount DECIMAL(15, 2) NOT NULL,
    interest_rate DECIMAL(5, 2),
    start_date DATE,
    end_date DATE,
    status ENUM('Pending', 'Approved', 'Rejected', 'Closed') DEFAULT 'Pending',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
);

-- LOAN PAYMENTS
CREATE TABLE loan_payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    loan_id INT NOT NULL,
    payment_date DATE,
    amount DECIMAL(15, 2),
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id)
);

-- AUDIT LOGS (Security Critical)
CREATE TABLE audit_logs (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    action VARCHAR(100),
    table_name VARCHAR(50),
    record_id INT,
    action_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ip_address VARCHAR(45),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

select * from accounts;
select * from audit_logs;
select * from branches;
select * from customers;
select * from employees;
select * from loan_payments;
select * from loans;
select * from permissions;
select * from role_permissions;
select * from roles;
select * from transactions;
select * from users;


select * from users;
select * from role_permissions;
select * from permissions;

-- Identify users who have all permissions assigned in the system.


select u.username from users u join role_permissions rp
on u.role_id=rp.role_id 
join permissions p on 
p.permission_id=rp.permission_id
group by u.username
having count(distinct rp.permission_id)=(select count(*) from permissions);


select u.username,count(*) from users u join role_permissions rp
on u.role_id=rp.role_id 
join permissions p on 
p.permission_id=rp.permission_id
group by u.username
having count(distinct rp.permission_id);



select * from users;
select * from permissions;
select * from roles;
select * from role_permissions;

-- List users whose roles have conflicting permissions (e.g., “Approve Loan” vs “Reject Loan”).

select r.role_name,u.username from users u join roles r
on u.role_id=r.role_id join role_permissions rp on 
rp.role_id=u.role_id join permissions p on
p.permission_id=rp.permission_id
WHERE p.permission_name IN ('Approve Loan', 'Reject Loan')
group by r.role_name,u.username
HAVING COUNT(DISTINCT p.permission_name) = 2;

select * from users;
select * from permissions;
select * from roles;
select * from role_permissions;

-- List users with permissions but no assigned role.

select u.username,p.permission_name from users u left join roles r 
on u.role_id=r.role_id left join role_permissions rp on 
rp.role_id=r.role_id left join permissions p on 
p.permission_id=rp.permission_id 
where role_name is  null;
-- group by u.role_id,u.username,p.permission_name;

-- Identify roles that are subsets of other roles (all permissions of Role A are in Role B).
select * from roles r join role_permissions rp
on r.role_id=rp.role_id;
SELECT 
    r1.role_name AS subset_role,
    r2.role_name AS superset_role
FROM role_permissions rp1
JOIN role_permissions rp2 
    ON rp1.permission_id = rp2.permission_id
JOIN roles r1 
    ON rp1.role_id = r1.role_id
JOIN roles r2 
    ON rp2.role_id = r2.role_id
WHERE r1.role_id <> r2.role_id
GROUP BY r1.role_id, r2.role_id
HAVING COUNT(DISTINCT rp1.permission_id) = (
    SELECT COUNT(DISTINCT rp.permission_id)
    FROM role_permissions rp
    WHERE rp.role_id <>r1.role_id
);

select r.role_name from roles r join role_permissions rp on 
r.role_id<>rp.role_id
group by r.role_id,rp.role_id;


-- Find users with overlapping permissions from multiple roles.

SELECT 
    r1.role_name AS role_1,
     r2.role_name AS role_2,
     p.permission_name AS overlapping_permission
 FROM role_permissions rp1
JOIN role_permissions rp2 
    ON rp1.permission_id = rp2.permission_id
JOIN roles r1 ON rp1.role_id = r1.role_id
JOIN roles r2 ON rp2.role_id = r2.role_id
JOIN permissions p ON rp1.permission_id = p.permission_id
WHERE r1.role_id < r2.role_id;

-- Identify users whose role permissions have changed in the last 30 days (via audit_logs).
select * from audit_logs;
select u.username,a.action_time from users u join audit_logs a on 
u.user_id=a.user_id join roles r on 
u.role_id=r.role_id join role_permissions rp on 
r.role_id=rp.role_id join permissions p on
p.permission_id=rp.permission_id
WHERE a.action_time >= CURDATE() - INTERVAL 30 DAY
order by u.username,a.action_time;
-

-- Detect permissions that are only assigned to a single user.
select p.permission_name from users u join roles r on 
u.role_id=r.role_id join role_permissions rp on 
r.role_id=rp.role_id join permissions p on 
rp.permission_id=p.permission_id
group by p.permission_id
having count(distinct u.user_id)=1;

-- Detect permissions assigned to inactive users.
select p.permission_name from users u join  roles r on 
u.role_id=r.role_id join role_permissions rp on 
r.role_id=rp.role_id join permissions p
on p.permission_id=rp.permission_id
where u.is_active=0;

-- Find roles that have at least one permission not assigned to any user.
select distinct r.role_name from users u left join  roles r on 
u.role_id=r.role_id join role_permissions rp on 
r.role_id=rp.role_id 
where u.user_id is null;


SELECT DISTINCT r.role_name
FROM roles r
JOIN role_permissions rp ON r.role_id = rp.role_id
LEFT JOIN users u ON u.role_id = r.role_id
WHERE u.user_id IS NULL;

-- 11 Find the top 5 customers whose total balance across multiple accounts exceeds 10 lakh.
select * from customers;
select * from accounts;

select concat(c.first_name,c.last_name) as cus_name,sum(a.balance) as total from customers c join accounts a on
c.customer_id=a.customer_id
group by  c.customer_id
having sum(a.balance)>1000000
order by total desc limit 5;

select * from accounts;
select * from customers;
select * from branches;
-- Detect customers with accounts in multiple branches.
select c.customer_id,concat(c.first_name,c.last_name) as cus_name,COUNT(DISTINCT b.branch_id) AS branch_count
from accounts a join customers c
on a.customer_id=c.customer_id join branches b on
a.branch_id=b.branch_id 
group by c.customer_id
having COUNT(DISTINCT b.branch_id)>1;

-- Identify accounts with no deposits in the last 6 months.
select * from accounts;
select * from transactions;
select a.customer_id,a.balance,a.account_id from accounts a left join transactions t on 
a.account_id=t.account_id
and t.transaction_type="deposit" 
and transaction_time>=date_sub(curdate(),interval 6 month)
where t.transaction_id is null;

select * from accounts where status="reopened";
select * from transactions where transaction_type="freeze";
select * from customers;


-- Find customers whose accounts were frozen and later reopened.

select c.customer_id,concat(c.first_name,c.last_name) as cus_name from accounts a join transactions t on 
a.account_id=t.account_id
join customers c on 
a.customer_id=c.customer_id
where t.transaction_type="frozen"
and a.status in ("Active","reopened");

select c.customer_id,concat(c.first_name,c.last_name) as cus_name from customers c join accounts a on
c.customer_id=a.customer_id
join transactions t1 on 
a.account_id=t1.account_id join transactions t2
on a.account_id=t2.account_id
where t1.transaction_type="frozen"
and a.status in("reopened");

-- Calculate average balance growth per customer per month.
select *from customers;
select * from accounts;
select concat(c.first_name,' ',c.last_name) as cus_name,avg(a.balance) as avg_balance,month(opened_date) as mon from customers c
 join accounts a  on
c.customer_id=a.customer_id
group by c.customer_id,mon order by c.customer_id,mon desc;

-- Identify customers whose account balance decreased consecutively for 3 months.

select concat(c.first_name,' ',c.last_name) as cus_name,sum(a.balance) as total,
month(a.opened_date) as mon,year(a.opened_date) as yer,
lag(sum(a.balance)) over(partition by c.customer_id order by yer) as prev_month
 from customers c join accounts a on
c.customer_id=a.customer_id
group by a.customer_id,month(a.opened_date),year(a.opened_date);

with monthly_balance as(
select customer_id,month(opened_date) as mon,
year(opened_date) as yer,
sum(balance) as total_balance
from accounts group by  customer_id,month(opened_date),
year(opened_date)),
 balance_lag as(
 select customer_id,yer,mon,
 lag(total_balance,1) over(partition by customer_id order by yer,mon) as prv_month,
  lag(total_balance,2) over(partition by customer_id order by yer,mon) as prv_month2
 from monthly_balance)
select customer_id from balance_lag
WHERE total_balance < prv_month 
  AND prv_month < prvv_2_month;
  
  -- Identify accounts that have never been used for any transaction.
select * from accounts;
select * from transactions;
select a.account_id,
    a.customer_id,
    a.balance from accounts a left join transactions t on
a.account_id=t.account_id
where transaction_id is null;

-- Find accounts opened on weekends or holidays.
select * from accounts where dayofweek(opened_date) in(1,7) or dayofweek(opened_date) in("sunday");

-- Detect customers with duplicate national_id (data anomaly).
select national_id,count(*)  as duplivate from customers
group by national_id having count(*)>1;

use bank_managment_system;

select * from branches;
select * from employees;
select * from transactions;
select * from accounts;
  
  -- Find branches where no employee has performed a transaction in the last month.

select b.name from branches b join employees e on 
b.branch_id=e.branch_id join accounts a on
b.branch_id=a.branch_id join transactions t on 
a.account_id=t.account_id
where t.transaction_time>=date_sub(CURDATE(),interval 1 month)
and b.branch_id is null;

SELECT b.name
FROM branches b
WHERE b.branch_id NOT IN (
    SELECT DISTINCT b2.branch_id
    FROM branches b2
    JOIN employees e ON b2.branch_id = e.branch_id
    JOIN accounts a ON b2.branch_id = a.branch_id
    JOIN transactions t ON a.account_id = t.account_id
    WHERE t.transaction_time >= DATE_SUB(CURDATE(), INTERVAL 1 MONTH)
);

select * from accounts;
select * from employees;

-- Detect employees managing accounts across multiple branches.
select b.name,count(distinct a.branch_id),concat(e.first_name,' ',e.last_name) from branches b join accounts a on
b.branch_id=a.branch_id join employees e on a.branch_id=e.branch_id group by e.employee_id,e.first_name,e.last_name
having count(distinct a.branch_id)>1;

SELECT 
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    COUNT(DISTINCT a.branch_id) AS branch_count
FROM employees e
JOIN accounts a ON e.branch_id = a.branch_id
GROUP BY e.employee_id, e.first_name, e.last_name
HAVING COUNT(DISTINCT a.branch_id) > 1;


-- Identify employees with the highest number of loan approvals.
select   CONCAT(e.first_name, ' ', e.last_name) AS employee_name,count(l.loan_id) as total_approvals 
from loans l 
 join employees e on
l.branch_id=e.branch_id
 where l.status="Approved"
GROUP BY e.employee_id, e.first_name, e.last_name
order by total_approvals desc limit 1;


SELECT 
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    COUNT(l.loan_id) AS total_approvals
FROM loans l
JOIN employees e ON l.branch_id = e.branch_id
WHERE l.status = 'Approved'
GROUP BY e.employee_id, employee_name
ORDER BY total_approvals DESC
LIMIT 1;

use bank_managment_system;

select * from employees;
select * from branches;

-- List employees who were hired but never assigned to a branch.

select concat(e.first_name,' ',e.last_name) as employee from employees e left join branches b on 
e.branch_id=b.branch_id
where b.branch_id is null;


-- Find employees with overlapping account management responsibilities.
select * from accounts;
select * from employees;
select * from branches;

select group_concat(distinct e.employee_id)as employe from accounts a join employees e on
a.branch_id =e.branch_id
group by a.account_id
having count(distinct e.employee_id)>1;

-- Detect branch locations with duplicate entries (data cleaning).
select name,count(*) as duplicate_count from branches group by name having count(*)>1 ;

--

-- Find employees handling high-value transactions (>5 lakh) without authorization.
select * from transactions t join accounts a on t.account_id=a.account_id
 where amount>500000 and status is null or status in ('pending','Unverified');
 
 
--  Identify branches with highest total customer balance but least employees.

select * from branches;
select * from accounts;
select * from employees;

select b.branch_id,sum(a.balance)as total_bal ,count(distinct e.employee_id) as total_emp from branches b left join accounts a on
b.branch_id=a.branch_id
left join employees e on b.branch_id=e.branch_id
group by b.branch_id order by total_bal desc ,total_emp desc;

-- Detect employees whose email or phone violates format constraints (data validation).

SELECT employee_id, first_name, last_name, email, phone
FROM employees
WHERE email NOT LIKE '%_@_%._%'
   OR phone NOT REGEXP '^[0-9]{10}$';


-- Identify loans pending approval for more than 90 days.
select *from loans where status='Pending' and datediff(curdate(),end_date)>90;


-- Detect customers with multiple overlapping loans exceeding credit limit.
select * from customers;
select * from loans;
select * from accounts;
select * from loan_payments;



-- Find loans that have not received any payment past the due date.
select * from loans;
select * from loan_payments;
select * from loans l left join loan_payments lp on 
lp.loan_id=l.loan_id
where lp.payment_id is null;

SELECT 
    l.loan_id,
    l.customer_id,
    l.amount,
    l.start_date
FROM loans l
LEFT JOIN loan_payments p
    ON l.loan_id = p.loan_id
       AND p.payment_date <= l.start_date
WHERE p.payment_id IS NULL
  AND l.start_date < CURRENT_DATE;
  
  -- Calculate effective interest rate per customer considering partial payments.

SELECT 
    l.loan_id,
    l.customer_id,
    l.amount AS principal,
    l.interest_rate,
    COALESCE(SUM(lp.amount), 0) AS total_paid,
    l.amount - COALESCE(SUM(lp.amount), 0) AS remaining_balance
FROM loans l
LEFT JOIN loan_payments lp
    ON l.loan_id = lp.loan_id
GROUP BY l.loan_id, l.customer_id, l.amount, l.interest_rate;

-- Detect loans that were approved but never disbursed.
select loan_id,customer_id,status from loans where status='Approved';

select * from users;
select * from accounts;
select * from loans;
select * from loan_payments;
select * from transactions;
select * from audit_logs;
select * from branches;
select * from roles;

-- Find users who performed actions on accounts or loans they don’t own.

select a.log_id,u.user_id,u.username,ac.account_id from audit_logs a join users u on
a.user_id=u.user_id join accounts ac
on a.log_id=ac.account_id
where table_name='accounts' or 'loans'
and a.log_id<>u.user_id;


select a.log_id,u.user_id,u.username,ac.account_id from audit_logs a join users u on
a.user_id=u.user_id join accounts ac
on a.log_id=ac.account_id
where table_name='loans'
and a.log_id!=u.user_id;


-- Detect users performing more than 50 actions in 1 hour (potential fraud).
select u.user_id,u.username, count(*) as action_count from audit_logs a join users u on
a.user_id=u.user_id 
where action_time>=now()-interval 1 hour
group by u.user_id,u.username
having count(*)>50;

-- List all transactions linked to users flagged in audit_logs for suspicious activity.
select * from audit_logs;
select * from transactions;
select * from users;

select * from users


