-- =====================================================================
-- 1. DATABASE CREATION & SELECTION
-- =====================================================================
CREATE DATABASE IF NOT EXISTS PublicHealthClinicDB;
USE PublicHealthClinicDB;

-- =====================================================================
-- 2. TABLE CREATION WITH EXACT CONSTRAINTS
-- =====================================================================

-- Table: PATIENT
CREATE TABLE PATIENT (
    PatientID INT AUTO_INCREMENT,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    DateOfBirth DATE NOT NULL,
    Gender VARCHAR(10) NOT NULL,
    PhoneNumber VARCHAR(20),
    Address VARCHAR(50),
    BloodGroup VARCHAR(20),
    CONSTRAINT PK_PATIENT PRIMARY KEY (PatientID)
);

-- Table: HEALTH_WORKER
CREATE TABLE HEALTH_WORKER (
    WorkerID INT AUTO_INCREMENT,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Role VARCHAR(50) NOT NULL,
    Department VARCHAR(50),
    CONSTRAINT PK_HEALTH_WORKER PRIMARY KEY (WorkerID)
);

-- Table: VISIT
CREATE TABLE VISIT (
    VisitID INT AUTO_INCREMENT,
    PatientID INT NOT NULL,
    WorkerID INT NOT NULL,
    VisitDate DATE NOT NULL,
    VisitTime TIME NOT NULL,
    Purpose VARCHAR(100) NOT NULL,
    Note VARCHAR(255),
    CONSTRAINT PK_VISIT PRIMARY KEY (VisitID),
    CONSTRAINT FK_VISIT_PATIENT FOREIGN KEY (PatientID) REFERENCES PATIENT(PatientID) ON DELETE CASCADE,
    CONSTRAINT FK_VISIT_HEALTH_WORKER FOREIGN KEY (WorkerID) REFERENCES HEALTH_WORKER(WorkerID) ON DELETE CASCADE
);

-- Table: DIAGNOSIS
CREATE TABLE DIAGNOSIS (
    DiagnosisID INT AUTO_INCREMENT,
    VisitID INT NOT NULL,
    ConditionName VARCHAR(100) NOT NULL,
    Severity VARCHAR(50) NOT NULL,
    DiagnosisDate DATE NOT NULL,
    Note VARCHAR(255),
    CONSTRAINT PK_DIAGNOSIS PRIMARY KEY (DiagnosisID),
    CONSTRAINT FK_DIAGNOSIS_VISIT FOREIGN KEY (VisitID) REFERENCES VISIT(VisitID) ON DELETE CASCADE
);

-- Table: TREATMENT
CREATE TABLE TREATMENT (
    TreatmentID INT AUTO_INCREMENT,
    VisitID INT NOT NULL,
    TreatmentType VARCHAR(50) NOT NULL,
    Medication VARCHAR(50) NOT NULL,
    Dosage VARCHAR(50) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE,
    CONSTRAINT PK_TREATMENT PRIMARY KEY (TreatmentID),
    CONSTRAINT FK_TREATMENT_VISIT FOREIGN KEY (VisitID) REFERENCES VISIT(VisitID) ON DELETE CASCADE
);

-- =====================================================================
-- 3. DATA MANIPULATION (INSERT, UPDATE, DELETE)
-- =====================================================================

-- Insert Meaningful Sample Data into PATIENT
INSERT INTO PATIENT (FirstName, LastName, DateOfBirth, Gender, PhoneNumber, Address, BloodGroup) VALUES
('Mariama', 'Kallon', '1995-04-12', 'Female', '+23277111222', '32 Kissy Road, Freetown', 'A+'),
('Alimamy', 'Kamara', '1988-11-23', 'Male', '+23276333444', '15 Wilkinson Road, Freetown', 'O+'),
('Fatmata', 'Bangura', '2001-07-05', 'Female', '+23230555666', '7 Aberdeen Village', 'B-'),
('Sahr', 'Gando', '1975-01-30', 'Male', '+23288444555', '56 Campbell Street', 'O-');

-- Insert Meaningful Sample Data into HEALTH_WORKER
INSERT INTO HEALTH_WORKER (FirstName, LastName, Role, Department) VALUES
('Mohamed', 'Sankoh', 'Medical Doctor', 'General Medicine'),
('Sarah', 'Conteh', 'Pediatrician', 'Pediatrics'),
('John', 'Massaquoi', 'Nurse Practitioner', 'Outpatient Clinic');

-- Insert Meaningful Sample Data into VISIT
INSERT INTO VISIT (PatientID, WorkerID, VisitDate, VisitTime, Purpose, Note) VALUES
(1, 1, '2026-06-01', '09:15:00', 'Routine Medical Checkup', 'Patient complaining of fatigue.'),
(1, 3, '2026-06-08', '11:30:00', 'Follow-up Consultation', 'Checking response to previous advice.'),
(2, 1, '2026-06-02', '10:00:00', 'Emergency Admission', 'High fever and chills.'),
(3, 2, '2026-06-03', '14:20:00', 'Specialist Consultation', 'Chronic joint pain symptoms.');

-- Insert Meaningful Sample Data into DIAGNOSIS
INSERT INTO DIAGNOSIS (VisitID, ConditionName, Severity, DiagnosisDate, Note) VALUES
(1, 'Iron Deficiency Anemia', 'Mild', '2026-06-01', 'Advised dietary changes alongside treatment.'),
(3, 'Malaria', 'Severe', '2026-06-02', 'Confirmed via rapid diagnostic blood test.'),
(4, 'Early-Onset Rheumatoid Arthritis', 'Moderate', '2026-06-03', 'Referral to rheumatologist suggested.');

-- Insert Meaningful Sample Data into TREATMENT
INSERT INTO TREATMENT (VisitID, TreatmentType, Medication, Dosage, StartDate, EndDate) VALUES
(1, 'Supplementation', 'Ferrous Sulfate', '200mg once daily', '2026-06-01', '2026-09-01'),
(3, 'Antimalarial therapy', 'Artesunate-Amodiaquine', '2 tablets twice daily', '2026-06-02', '2026-06-05'),
(4, 'Anti-inflammatory therapy', 'Ibuprofen', '400mg three times daily', '2026-06-03', '2026-06-17');

-- Demonstration of an UPDATE Statement (Updating a patient's address)
UPDATE PATIENT 
SET Address = '88 Pademba Road, Freetown' 
WHERE PatientID = 2;

-- Demonstration of a DELETE Statement (Kept commented out for testing integrity)
-- DELETE FROM TREATMENT WHERE TreatmentID = 1;


-- =====================================================================
-- 4. REQUIRED SQL QUERIES (Filtering, Sorting, Aggregates, Limits)
-- =====================================================================

-- Query 1: Filtering Patients (Find all Female Patients)
SELECT PatientID, FirstName, LastName, Gender, PhoneNumber 
FROM PATIENT 
WHERE Gender = 'Female';

-- Query 2: Sorting Results (List all health workers alphabetically by last name)
SELECT WorkerID, FirstName, LastName, Role, Department 
FROM HEALTH_WORKER 
ORDER BY LastName ASC;

-- Query 3: Aggregate Functions with JOIN (Count total clinic visits managed per Health Worker)
SELECT 
    hw.WorkerID, 
    CONCAT(hw.FirstName, ' ', hw.LastName) AS WorkerName, 
    hw.Role,
    COUNT(v.VisitID) AS TotalVisitsHandled
FROM HEALTH_WORKER hw
LEFT JOIN VISIT v ON hw.WorkerID = v.WorkerID
GROUP BY hw.WorkerID, hw.FirstName, hw.LastName, hw.Role
ORDER BY TotalVisitsHandled DESC;

-- Query 4: Scenario-Based Query with LIMIT (Find the 2 most recent severe/moderate diagnoses)
SELECT 
    p.PatientID, 
    CONCAT(p.FirstName, ' ', p.LastName) AS PatientName, 
    d.ConditionName, 
    d.Severity, 
    v.VisitDate
FROM DIAGNOSIS d
JOIN VISIT v ON d.VisitID = v.VisitID
JOIN PATIENT p ON v.PatientID = p.PatientID
WHERE d.Severity IN ('Severe', 'Moderate')
ORDER BY v.VisitDate DESC
LIMIT 2;


-- =====================================================================
-- 5. BASIC USER MANAGEMENT & SECURITY
-- =====================================================================
-- Creating user accounts for a group member
CREATE USER 'clinic_admin'@'localhost' IDENTIFIED BY 'SecurePass2026!';

-- Granting read, write, and modification access to our specific schema
GRANT SELECT, INSERT, UPDATE, DELETE ON PublicHealthClinicDB.* TO 'clinic_admin'@'localhost';

-- Refresh privileges to apply immediately
FLUSH PRIVILEGES;