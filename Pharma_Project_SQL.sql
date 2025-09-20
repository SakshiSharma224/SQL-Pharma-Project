Create Database Pharma;
# Table Creation

-- 1. Medicines
CREATE TABLE Medicines (medicine_id VARCHAR(10) PRIMARY KEY, medicine_name VARCHAR(100), category VARCHAR(50),
price_per_unit DECIMAL(5,2), stock_quantity INT, expiry_date DATE);

INSERT INTO Medicines (medicine_id, medicine_name, category, price_per_unit, stock_quantity, expiry_date) VALUES
('M001', 'Paracetamol', 'Analgesic', 1.50, 200, '2026-03-15'),
('M002', 'Amoxicillin', 'Antibiotic', 3.20, 150, '2025-12-01'),
('M003', 'Cetirizine', 'Antihistamine', 2.00, 80, '2024-11-30'),
('M004', 'Metformin', 'Antidiabetic', 5.00, 50, '2027-05-20'),
('M005', 'Ibuprofen', 'Analgesic', 1.75, 0, '2024-08-01');

-- 2. Doctors
CREATE TABLE Doctors ( doctor_id VARCHAR(10) PRIMARY KEY, name VARCHAR(100), specialization VARCHAR(100),
hospital_name VARCHAR(100));

INSERT INTO Doctors (doctor_id, name, specialization, hospital_name) VALUES
('D101', 'Dr. Anjali Verma', 'General', 'City Care Hospital'),
('D102', 'Dr. Rakesh Nair', 'Pediatrics', 'Rainbow Clinic'),
('D103', 'Dr. Kavita Shah', 'ENT', 'Health First Hospital');

-- 3. Patients
CREATE TABLE Patients (patient_id VARCHAR(10) PRIMARY KEY, name VARCHAR(100), gender VARCHAR(10), dob DATE, 
city VARCHAR(100));

INSERT INTO Patients (patient_id, name, gender, dob, city) VALUES
('P001', 'Rohit Mehra', 'Male', '1985-06-15', 'Delhi'),
('P002', 'Neha Sharma', 'Female', '1992-09-21', 'Mumbai'),
('P003', 'Suresh Iyer', 'Male', '1978-12-03', 'Bengaluru');

-- 4. Prescriptions
CREATE TABLE Prescriptions (prescription_id VARCHAR(10) PRIMARY KEY, doctor_id VARCHAR(10),patient_id VARCHAR(10),
prescription_date DATE, diagnosis VARCHAR(100));

INSERT INTO Prescriptions (prescription_id, doctor_id, patient_id, prescription_date, diagnosis) VALUES
('PR001', 'D101', 'P001', '2024-10-12', 'Fever'),
('PR002', 'D102', 'P002', '2024-11-05', 'Cold'),
('PR003', 'D101', 'P003', '2025-01-18', 'Diabetes');

-- 5. Prescription_Details
CREATE TABLE Prescription_Details ( prescription_detail_id VARCHAR(10) PRIMARY KEY, prescription_id VARCHAR(10),
medicine_id VARCHAR(10), dosage VARCHAR(50), duration INT );

INSERT INTO Prescription_Details (prescription_detail_id, prescription_id, medicine_id, dosage, duration) VALUES
('PD001', 'PR001', 'M001', '2 tablets/day', 5),
('PD002', 'PR002', 'M003', '1 tablet/day', 3),
('PD003', 'PR003', 'M004', '1 tablet/day', 30);

-- 6. Sales
CREATE TABLE Sales ( sale_id VARCHAR(10) PRIMARY KEY, patient_id VARCHAR(10), medicine_id VARCHAR(10), quantity INT,
sale_date DATE, payment_method VARCHAR(20));

INSERT INTO Sales (sale_id, patient_id, medicine_id, quantity, sale_date, payment_method) VALUES
('S001', 'P001', 'M001', 10, '2024-10-12', 'Cash'),
('S002', 'P002', 'M003', 5, '2024-11-05', 'Card'),
('S003', 'P003', 'M004', 30, '2025-01-18', 'UPI');

-- 7. Suppliers
CREATE TABLE Suppliers ( supplier_id VARCHAR(10) PRIMARY KEY, supplier_name VARCHAR(100), contact_number VARCHAR(15),
location VARCHAR(100));

INSERT INTO Suppliers (supplier_id, supplier_name, contact_number, location) VALUES
('S001', 'Medico Distributors', '9876543210', 'Mumbai'),
('S002', 'HealthPlus Pharma', '9123456780', 'Delhi'),
('S003', 'LifeCare Suppliers', '9988776655', 'Bengaluru'),
('S004', 'Apollo Wholesalers', '9001122334', 'Chennai'),
('S005', 'Zenith Pharma Corp', '8866442200', 'Hyderabad');

-- 8. Restock_Alerts
CREATE TABLE Restock_Alerts (alert_id VARCHAR(10) PRIMARY KEY, medicine_id VARCHAR(10), alert_date DATE, note VARCHAR(255));

-- 9. Deleted_Prescriptions
CREATE TABLE Deleted_Prescriptions (prescription_id VARCHAR(10), doctor_id VARCHAR(10), patient_id VARCHAR(10),
prescription_date DATE, deletion_time TIMESTAMP );

-- 10. Expired_Medicine_Log
CREATE TABLE Expired_Medicine_Log ( log_id VARCHAR(10) PRIMARY KEY, medicine_id VARCHAR(10), expired_on DATE,
logged_on DATE);

Select * from medicines;
Select * from Doctors;
Select * from Patients;
Select * from Prescriptions;
Select * from Prescription_Details;
Select * from Sales;
Select * from Suppliers;
Select * from Restock_Alerts;
Select * from Deleted_Prescriptions;
Select * from Expired_Medicine_Log;


#BASIC TASKS

#1
Select * from medicines where stock_quantity<10;

#2
select * from medicines where expiry_date<current_date();

#3
select medicine_id, SUM(quantity) AS total_sold from sales group by medicine_id order by total_sold desc limit 3;

#4
select medicine_id, sum(quantity*price_per_unit) as total_revenue from sales
join medicines using (medicine_id) group by medicine_id;

#5
select doctor_id,  count(distinct patient_id)  as patient_count 
from prescriptions group by doctor_id;

#6
select sale_date, sum(Sales.quantity * Medicines.price_per_unit) as daily_total from sales
join medicines ON Sales.medicine_id = Medicines.medicine_id where sale_date>=current_date()-interval 30 DAY
group by sale_date order by sale_date;

#7
select distinct medicine_id from prescription_details where medicine_id 
not in(select distinct medicine_id from sales);

#8
select doctor_id, count(*) as prescription_count from Prescriptions
where prescription_date >= current_date - interval 6 month group by doctor_id;

#9
select prescription_id from Prescription_Details group by prescription_id having count(medicine_id) > 3;

#10
select patient_id from Sales inner join Patients using(patient_id)
group by patient_id having count(distinct city) > 1;

#11
select diagnosis, medicine_id
from (select diagnosis, medicine_id, count(*) as freq, rank() 
over(partition by diagnosis order by count(*) desc) as rk from Prescriptions join Prescription_Details 
using(prescription_id) group by diagnosis, medicine_id) as ranked where rk = 1;

#12
select medicine_id, city, sum(quantity) as total_quantity from Sales
inner join Patients using(patient_id) group by medicine_id, city;

#13
select doctor_id from Doctors where doctor_id not in (select distinct doctor_id from Prescriptions);

#14
select distinct s.patient_id, s.medicine_id, s.sale_date, p.prescription_date from Sales s
inner join Prescriptions p on s.patient_id = p.patient_id and s.sale_date = p.prescription_date
inner join Prescription_Details pd on pd.prescription_id = p.prescription_id and pd.medicine_id = s.medicine_id;

#15
select s.patient_id, s.medicine_id, p.prescription_date, s.sale_date from Sales s
inner join Prescriptions p on s.patient_id = p.patient_id
inner join Prescription_Details pd on pd.prescription_id = p.prescription_id and pd.medicine_id = s.medicine_id
where s.sale_date > date_add(p.prescription_date, interval 15 day);

#16
select doctor_id, count(*) as total_medicines from Prescriptions
inner join Prescription_Details using(prescription_id) group by doctor_id order by total_medicines desc;

#17
select s.patient_id, s.medicine_id from Sales s where not exists (select * from Prescriptions p
join Prescription_Details pd on p.prescription_id = pd.prescription_id where p.patient_id = s.patient_id
and pd.medicine_id = s.medicine_id);


#INTERMEDIATE TASKS

#1
delimiter //
create trigger trg_reduce_stock
after insert on Sales
for each row
begin
update Medicines set stock_quantity = stock_quantity - new.quantity where medicine_id = new.medicine_id;
end;//
delimiter ;

#2
alter table Medicines add column last_prescribed_date date;

delimiter //
create trigger trg_update_prescribed_date
after insert on Prescription_Details
for each row
begin
 update Medicines set last_prescribed_date = current_date where medicine_id = new.medicine_id;
end //
delimiter ;

#3
delimiter //
create trigger trg_restock_alert
after update on Medicines
for each row
begin
if new.stock_quantity < 10 and old.stock_quantity >= 10 then
insert into Restock_Alerts values (concat('RA', new.medicine_id, date_format(current_date, '%Y%m%d')),
ew.medicine_id, current_date, 'Stock below minimum');
end if;
end; //
delimiter ;

#4
delimiter //
create procedure add_prescription(in doc_id varchar(10), in pat_id varchar(10), in presc_id varchar(10),
in presc_date date, in diag varchar(100))
begin
insert into Prescriptions values (presc_id, doc_id, pat_id, presc_date, diag);
end //
delimiter ;

#5
delimiter //
create procedure generate_bill( in pid varchar(10), in bill_date date)
begin
select sum(s.quantity * m.price_per_unit) as total_amount from Sales s join Medicines m on
 s.medicine_id = m.medicine_id where s.patient_id = pid and s.sale_date = bill_date;
end //
delimiter ;

#6
delimiter //
create procedure get_doctor_patients(in doc_id varchar(10))
begin
select patient_id, count(*) as total_prescriptions from Prescriptions where doctor_id = doc_id group by patient_id;
end //
delimiter ;

#7
delimiter //
create procedure expire_medicines()
begin
insert into Expired_Medicine_Log (log_id, medicine_id, expired_on, logged_on)
select concat('LOG', medicine_id), medicine_id, expiry_date, current_date  from Medicines
where expiry_date < current_date; delete from Medicines where expiry_date < current_date;
end //
delimiter ;

#8
delimiter //
create procedure sales_summary( in start_date date, in end_date date, in cat varchar(50))
begin
select m.medicine_id, m.medicine_name, sum(s.quantity) as total_qty,
sum(s.quantity * m.price_per_unit) as total_revenue
from Sales s join Medicines m on s.medicine_id = m.medicine_id
where s.sale_date between start_date and end_date
and m.category = cat
group by m.medicine_id, m.medicine_name;
end //
delimiter ;