DROP DATABASE IF EXISTS hospital_users;
DROP DATABASE IF EXISTS hospital_patients;
DROP DATABASE IF EXISTS hospital_appointments;
DROP DATABASE IF EXISTS hospital_pharmacy;
DROP DATABASE IF EXISTS hospital_lab;
DROP DATABASE IF EXISTS hospital_billing;
DROP DATABASE IF EXISTS hospital_audit;
DROP DATABASE IF EXISTS hospital_policies;
DROP DATABASE IF EXISTS hospital_notifications;

-- =====================================================
-- Hospital Users Database
-- For User Service (Port 8090)
-- Hybrid RBAC/ABAC Role-Centric
-- =====================================================

CREATE DATABASE IF NOT EXISTS hospital_users CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE hospital_users;

-- =====================================================
-- 1. Users Table (Common - Link with Keycloak)
-- =====================================================
CREATE TABLE IF NOT EXISTS users (
    user_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    keycloak_user_id VARCHAR(255) UNIQUE NOT NULL COMMENT 'Keycloak UUID',
    email VARCHAR(100) UNIQUE NOT NULL,
    phone_number VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_keycloak_user (keycloak_user_id),
    INDEX idx_email (email)
) ENGINE=InnoDB COMMENT='Common users table linked with Keycloak';

-- =====================================================
-- 2. Departments Table
-- =====================================================
CREATE TABLE IF NOT EXISTS departments (
    department_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    location VARCHAR(100),
    hospital_id VARCHAR(50) COMMENT 'For multi-hospital support',
    description TEXT,
    creation_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updation_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_hospital (hospital_id),
    INDEX idx_name (name)
) ENGINE=InnoDB COMMENT='Hospital departments/khoa';

-- =====================================================
-- 3. Doctors Table (ROLE_DOCTOR)
-- =====================================================
CREATE TABLE IF NOT EXISTS doctors (
    doctor_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    gender ENUM('Male', 'Female', 'Other'),
    field VARCHAR(100) COMMENT 'Specialization/Chuyên khoa',
    birthday DATE,
    email_address VARCHAR(100),
    phone_number VARCHAR(20),
    
    -- ABAC Attributes
    department_id BIGINT,
    hospital_id VARCHAR(50) COMMENT 'ABAC: Hospital ID',
    position_level INT DEFAULT 2 COMMENT 'ABAC: 1=Junior, 2=Senior, 3=Head',
    
    -- Employment
    is_active BOOLEAN DEFAULT TRUE,
    
    -- Audit
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (department_id) REFERENCES departments(department_id) ON DELETE SET NULL,
    
    INDEX idx_user (user_id),
    INDEX idx_department (department_id),
    INDEX idx_hospital (hospital_id),
    INDEX idx_field (field),
    INDEX idx_active (is_active)
) ENGINE=InnoDB COMMENT='Doctors - ROLE_DOCTOR';

-- =====================================================
-- 4. Nurses Table (ROLE_NURSE)
-- =====================================================
CREATE TABLE IF NOT EXISTS nurses (
    nurse_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    gender ENUM('Male', 'Female', 'Other'),
    birthday DATE,
    phone_number VARCHAR(20),
    email VARCHAR(100),
    
    -- ABAC Attributes
    department_id BIGINT,
    hospital_id VARCHAR(50) COMMENT 'ABAC: Hospital ID',
    position_level INT DEFAULT 1 COMMENT 'ABAC: 1=Staff, 2=Senior, 3=Head Nurse',
    
    -- Employment
    is_active BOOLEAN DEFAULT TRUE,
    
    -- Audit
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (department_id) REFERENCES departments(department_id) ON DELETE SET NULL,
    
    INDEX idx_user (user_id),
    INDEX idx_department (department_id),
    INDEX idx_hospital (hospital_id),
    INDEX idx_active (is_active)
) ENGINE=InnoDB COMMENT='Nurses - ROLE_NURSE';

-- =====================================================
-- 5. Admins Table (ROLE_ADMIN)
-- =====================================================
CREATE TABLE IF NOT EXISTS admins (
    admin_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    birthday DATE,
    phone_number VARCHAR(20),
    email VARCHAR(100),
    gender ENUM('Male', 'Female', 'Other'),
    
    -- ABAC Attributes
    hospital_id VARCHAR(50) COMMENT 'ABAC: Hospital ID (NULL = system admin)',
    admin_level ENUM('SYSTEM', 'HOSPITAL', 'DEPARTMENT') DEFAULT 'HOSPITAL',
    
    -- Employment (required by BaseStaffProfile)
    is_active BOOLEAN DEFAULT TRUE,
    
    -- Audit
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    
    INDEX idx_user (user_id),
    INDEX idx_hospital (hospital_id),
    INDEX idx_admin_level (admin_level)
) ENGINE=InnoDB COMMENT='System and Hospital Admins';

-- =====================================================
-- 6. Lab Technicians Table (ROLE_LAB_TECH)
-- =====================================================
CREATE TABLE IF NOT EXISTS lab_technicians (
    lab_tech_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100),
    phone_number VARCHAR(20),
    
    -- ABAC Attributes
    department_id BIGINT COMMENT 'Lab Department',
    hospital_id VARCHAR(50),
    specialization VARCHAR(100) COMMENT 'Lab specialization',
    
    is_active BOOLEAN DEFAULT TRUE,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (department_id) REFERENCES departments(department_id) ON DELETE SET NULL,
    
    INDEX idx_user (user_id),
    INDEX idx_hospital (hospital_id)
) ENGINE=InnoDB COMMENT='Lab Technicians - ROLE_LAB_TECH';

-- =====================================================
-- 7. Pharmacists Table (ROLE_PHARMACIST)
-- =====================================================
CREATE TABLE IF NOT EXISTS pharmacists (
    pharmacist_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100),
    phone_number VARCHAR(20),
    
    -- ABAC Attributes
    hospital_id VARCHAR(50),
    license_number VARCHAR(50),
    
    is_active BOOLEAN DEFAULT TRUE,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    
    INDEX idx_user (user_id),
    INDEX idx_hospital (hospital_id)
) ENGINE=InnoDB COMMENT='Pharmacists - ROLE_PHARMACIST';

-- =====================================================
-- 8. Receptionists Table (ROLE_RECEPTIONIST)
-- =====================================================
CREATE TABLE IF NOT EXISTS receptionists (
    receptionist_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100),
    phone_number VARCHAR(20),
    
    -- ABAC Attributes
    hospital_id VARCHAR(50),
    
    is_active BOOLEAN DEFAULT TRUE,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    
    INDEX idx_user (user_id),
    INDEX idx_hospital (hospital_id)
) ENGINE=InnoDB COMMENT='Receptionists - ROLE_RECEPTIONIST';

-- =====================================================
-- 9. Billing Clerks Table (ROLE_BILLING_CLERK)
-- =====================================================
CREATE TABLE IF NOT EXISTS billing_clerks (
    billing_clerk_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100),
    phone_number VARCHAR(20),
    
    -- ABAC Attributes
    hospital_id VARCHAR(50),
    
    is_active BOOLEAN DEFAULT TRUE,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    
    INDEX idx_user (user_id),
    INDEX idx_hospital (hospital_id)
) ENGINE=InnoDB COMMENT='Billing Clerks - ROLE_BILLING_CLERK';

-- =====================================================

-- =====================================================
-- Hospital Patients Database
-- For Patient Service (Port 8085)
-- Based on ERD - Patients, MedicalHistory
-- =====================================================

CREATE DATABASE IF NOT EXISTS hospital_patients CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE hospital_patients;

-- =====================================================
-- 1. Patients Table (theo ERD)
-- =====================================================
CREATE TABLE IF NOT EXISTS patients (
    patient_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    firstname VARCHAR(50) NOT NULL,
    lastname VARCHAR(50) NOT NULL,
    address TEXT,
    birthday DATE NOT NULL,
    gender VARCHAR(50) NOT NULL,
    phone_number VARCHAR(50) NOT NULL,
    emergency_contact VARCHAR(50),
    photo_image LONGBLOB,
    created_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    last_visited DATETIME,
    -- Link account (không lưu Password, dùng Keycloak)
    keycloak_user_id VARCHAR(255) UNIQUE,
    hospital_id VARCHAR(50) DEFAULT 'HOSPITAL_A',
    created_by_keycloak_id VARCHAR(255) NULL COMMENT 'Keycloak subject of creator',
    INDEX idx_keycloak_user (keycloak_user_id),
    INDEX idx_phone (phone_number),
    INDEX idx_name (lastname, firstname)
) ENGINE=InnoDB COMMENT='Patients - theo ERD';

-- =====================================================
-- 2. Medical History Table (theo ERD)
-- =====================================================
CREATE TABLE IF NOT EXISTS medical_history (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    patient_id BIGINT NOT NULL,
    blood_pressure FLOAT,
    blood_sugar FLOAT,
    weight FLOAT,
    height FLOAT,
    temperature VARCHAR(100),
    medical_pres TEXT,
    creation_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,
    INDEX idx_patient (patient_id),
    INDEX idx_creation_date (creation_date)
) ENGINE=InnoDB COMMENT='Medical history - theo ERD';

-- =====================================================
-- 3. Patient Allergies (chuẩn hóa từ ERD)
-- =====================================================
CREATE TABLE IF NOT EXISTS patient_allergies (
    allergy_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    patient_id BIGINT NOT NULL,
    allergen VARCHAR(100) NOT NULL,
    severity VARCHAR(50) DEFAULT 'MILD',
    reaction TEXT,
    diagnosed_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,
    INDEX idx_patient (patient_id)
) ENGINE=InnoDB COMMENT='Patient allergies';

-- =====================================================

-- =====================================================
-- Hospital Appointments Database
-- For Appointment Service (Port 8092)
-- Hybrid RBAC/ABAC Role-Centric
-- =====================================================

CREATE DATABASE IF NOT EXISTS hospital_appointments CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE hospital_appointments;

-- =====================================================
-- 1. Appointments Table
-- =====================================================
CREATE TABLE IF NOT EXISTS appointments (
    appointment_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    
    -- Participants (Reference to other services)
    doctor_id BIGINT NOT NULL COMMENT 'Doctor from user-service',
    patient_id BIGINT NOT NULL COMMENT 'Patient from patient-service',
    doctor_specialization VARCHAR(100) COMMENT 'Doctor field/specialization',
    
    -- Appointment Details
    appointment_date DATE NOT NULL,
    appointment_time TIME NOT NULL,
    duration_minutes INT DEFAULT 30 COMMENT 'Appointment duration',
    
    -- Reason
    reason TEXT COMMENT 'Reason for appointment',
    notes TEXT COMMENT 'Additional notes',
    
    -- Status
    status ENUM('PENDING', 'CONFIRMED', 'CANCELLED', 'COMPLETED', 'NO_SHOW') DEFAULT 'PENDING',
    
    -- ABAC Attributes
    hospital_id VARCHAR(50) DEFAULT 'HOSPITAL_A' COMMENT 'ABAC: Hospital',
    department_id BIGINT COMMENT 'Department',
    
    -- Timestamps
    create_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    approve_date TIMESTAMP NULL COMMENT 'When confirmed',
    cancel_date TIMESTAMP NULL COMMENT 'When cancelled',
    completed_date TIMESTAMP NULL COMMENT 'When completed',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Created by
    created_by_keycloak_id VARCHAR(255) COMMENT 'Who created (patient/receptionist)',
    
    INDEX idx_doctor (doctor_id),
    INDEX idx_patient (patient_id),
    INDEX idx_date (appointment_date),
    INDEX idx_status (status),
    INDEX idx_hospital (hospital_id),
    INDEX idx_department (department_id),
    INDEX idx_doctor_date (doctor_id, appointment_date)
) ENGINE=InnoDB COMMENT='Appointments';

-- =====================================================
-- 2. Appointment Slots Table (for scheduling)
-- =====================================================
CREATE TABLE IF NOT EXISTS appointment_slots (
    slot_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    doctor_id BIGINT NOT NULL,
    
    slot_date DATE NOT NULL,
    slot_time TIME NOT NULL,
    duration_minutes INT DEFAULT 30,
    
    is_available BOOLEAN DEFAULT TRUE,
    max_patients INT DEFAULT 1,
    booked_count INT DEFAULT 0,
    
    hospital_id VARCHAR(50),
    department_id BIGINT,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_doctor_date (doctor_id, slot_date),
    INDEX idx_available (is_available),
    INDEX idx_hospital (hospital_id),
    UNIQUE KEY uk_doctor_slot (doctor_id, slot_date, slot_time)
) ENGINE=InnoDB COMMENT='Available appointment slots';

-- =====================================================
-- 3. Appointment Reminders Table
-- =====================================================
CREATE TABLE IF NOT EXISTS appointment_reminders (
    reminder_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    appointment_id BIGINT NOT NULL,
    
    reminder_type ENUM('EMAIL', 'SMS', 'PUSH') NOT NULL,
    reminder_time TIMESTAMP NOT NULL,
    sent BOOLEAN DEFAULT FALSE,
    sent_at TIMESTAMP NULL,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id) ON DELETE CASCADE,
    
    INDEX idx_appointment (appointment_id),
    INDEX idx_reminder_time (reminder_time),
    INDEX idx_sent (sent)
) ENGINE=InnoDB COMMENT='Appointment reminders';

-- =====================================================
-- 4. Appointment History/Changes Table (Audit)
-- =====================================================
CREATE TABLE IF NOT EXISTS appointment_history (
    history_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    appointment_id BIGINT NOT NULL,
    
    changed_by_keycloak_id VARCHAR(255),
    action ENUM('CREATED', 'CONFIRMED', 'CANCELLED', 'RESCHEDULED', 'COMPLETED') NOT NULL,
    previous_status VARCHAR(20),
    new_status VARCHAR(20),
    
    previous_date DATE,
    previous_time TIME,
    new_date DATE,
    new_time TIME,
    
    reason TEXT COMMENT 'Reason for change',
    notes TEXT,
    
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id) ON DELETE CASCADE,
    
    INDEX idx_appointment (appointment_id),
    INDEX idx_changed_at (changed_at)
) ENGINE=InnoDB COMMENT='Appointment change history';

SELECT 'Hospital Appointments Database created successfully!' AS status;

-- =====================================================
-- Hospital Pharmacy Database
-- For Pharmacy Service (Port 8095)
-- Hybrid RBAC/ABAC Role-Centric
-- =====================================================

CREATE DATABASE IF NOT EXISTS hospital_pharmacy CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE hospital_pharmacy;

-- =====================================================
-- 1. Medicine Table
-- =====================================================
CREATE TABLE IF NOT EXISTS medicine (
    medicine_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    
    -- Basic Information
    name VARCHAR(200) NOT NULL,
    generic_name VARCHAR(200),
    brand_name VARCHAR(200),
    
    -- Details
    description TEXT,
    side_effect TEXT COMMENT 'Side effects',
    
    -- Classification
    category VARCHAR(100) COMMENT 'Antibiotic, Painkiller, etc.',
    dosage_form VARCHAR(50) COMMENT 'Tablet, Capsule, Syrup, Injection',
    strength VARCHAR(50) COMMENT 'e.g., 500mg, 10ml',
    
    -- Inventory
    unit VARCHAR(20) DEFAULT 'PIECE' COMMENT 'PIECE, BOX, BOTTLE',
    unit_price DECIMAL(10,2),
    stock_quantity INT DEFAULT 0,
    reorder_level INT DEFAULT 10,
    
    -- Regulation
    requires_prescription BOOLEAN DEFAULT TRUE,
    controlled_substance BOOLEAN DEFAULT FALSE,
    
    -- ABAC
    hospital_id VARCHAR(50) DEFAULT 'HOSPITAL_A' COMMENT 'If hospital-specific',
    
    -- Status
    is_active BOOLEAN DEFAULT TRUE,
    
    -- Audit
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_name (name),
    INDEX idx_generic (generic_name),
    INDEX idx_category (category),
    INDEX idx_active (is_active),
    INDEX idx_stock (stock_quantity)
) ENGINE=InnoDB COMMENT='Medicine/Drug catalog';

-- =====================================================
-- 2. Prescriptions Table
-- =====================================================
CREATE TABLE IF NOT EXISTS prescriptions (
    prescription_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    
    -- Participants (Reference to other services)
    doctor_id BIGINT NOT NULL COMMENT 'Doctor from user-service',
    patient_id BIGINT NOT NULL COMMENT 'Patient from patient-service',
    appointment_id BIGINT COMMENT 'Related appointment',
    
    -- Prescription Details
    prescription_date DATE NOT NULL,
    diagnosis TEXT COMMENT 'Diagnosis for this prescription',
    notes TEXT COMMENT 'Additional instructions',
    
    -- Status
    status ENUM('PENDING', 'APPROVED', 'DISPENSED', 'CANCELLED') DEFAULT 'PENDING',
    
    -- Dispensing Information
    dispensed_by_pharmacist_id BIGINT COMMENT 'Pharmacist who dispensed',
    dispensed_at TIMESTAMP NULL,
    
    -- ABAC Attributes
    hospital_id VARCHAR(50) DEFAULT 'HOSPITAL_A',
    sensitivity_level ENUM('NORMAL', 'HIGH', 'CRITICAL') DEFAULT 'NORMAL' COMMENT 'For controlled substances',
    created_by_keycloak_id VARCHAR(255) NULL COMMENT 'Keycloak subject who created prescription',
    
    -- Audit
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_doctor (doctor_id),
    INDEX idx_patient (patient_id),
    INDEX idx_appointment (appointment_id),
    INDEX idx_status (status),
    INDEX idx_date (prescription_date),
    INDEX idx_hospital (hospital_id)
) ENGINE=InnoDB COMMENT='Medical prescriptions';

-- =====================================================
-- 3. Prescription Items Table (Line items)
-- =====================================================
CREATE TABLE IF NOT EXISTS prescription_items (
    item_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    prescription_id BIGINT NOT NULL,
    medicine_id BIGINT NOT NULL,
    
    -- Dosage Instructions
    dosage VARCHAR(100) NOT NULL COMMENT 'e.g., 500mg',
    frequency VARCHAR(100) NOT NULL COMMENT 'e.g., 3 times daily',
    duration_days INT COMMENT 'Number of days',
    
    -- Timing
    start_date DATE NOT NULL,
    end_date DATE,
    
    -- Quantity
    quantity INT NOT NULL COMMENT 'Number of units to dispense',
    quantity_dispensed INT DEFAULT 0,
    
    -- Instructions
    instructions TEXT COMMENT 'How to take the medicine',
    before_after_meal ENUM('BEFORE', 'AFTER', 'WITH', 'ANYTIME'),
    
    -- Pricing
    unit_price DECIMAL(10,2),
    total_price DECIMAL(10,2),
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (prescription_id) REFERENCES prescriptions(prescription_id) ON DELETE CASCADE,
    FOREIGN KEY (medicine_id) REFERENCES medicine(medicine_id),
    
    INDEX idx_prescription (prescription_id),
    INDEX idx_medicine (medicine_id)
) ENGINE=InnoDB COMMENT='Prescription line items';

-- =====================================================
-- 4. Medicine Inventory Transactions Table
-- =====================================================
CREATE TABLE IF NOT EXISTS medicine_inventory_transactions (
    transaction_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    medicine_id BIGINT NOT NULL,
    
    transaction_type ENUM('IN', 'OUT', 'ADJUSTMENT', 'EXPIRED') NOT NULL,
    quantity INT NOT NULL COMMENT 'Positive for IN, Negative for OUT',
    
    reference_id BIGINT COMMENT 'Prescription ID or Purchase Order ID',
    reference_type VARCHAR(50) COMMENT 'PRESCRIPTION, PURCHASE, ADJUSTMENT',
    
    performed_by_keycloak_id VARCHAR(255),
    hospital_id VARCHAR(50),
    
    notes TEXT,
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (medicine_id) REFERENCES medicine(medicine_id),
    
    INDEX idx_medicine (medicine_id),
    INDEX idx_type (transaction_type),
    INDEX idx_date (transaction_date)
) ENGINE=InnoDB COMMENT='Medicine stock movements';

-- =====================================================

-- =====================================================
-- Hospital Lab & Orders Database
-- For Order Entry Service (Port 8093) & Lab Service (Port 8094)
-- Hybrid RBAC/ABAC Role-Centric
-- =====================================================

CREATE DATABASE IF NOT EXISTS hospital_lab CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE hospital_lab;

-- =====================================================
-- 1. Lab Orders Table
-- =====================================================
CREATE TABLE IF NOT EXISTS lab_orders (
    lab_order_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    
    -- Participants (Reference to other services)
    patient_id BIGINT NOT NULL COMMENT 'Patient from patient-service',
    doctor_id BIGINT NOT NULL COMMENT 'Ordering doctor from user-service',
    appointment_id BIGINT COMMENT 'Related appointment',
    
    -- Order Details
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    order_type ENUM('LAB', 'IMAGING', 'PATHOLOGY') DEFAULT 'LAB',
    
    -- Clinical Information
    clinical_diagnosis TEXT COMMENT 'Provisional diagnosis',
    clinical_notes TEXT COMMENT 'Clinical notes',
    urgency ENUM('ROUTINE', 'URGENT', 'STAT') DEFAULT 'ROUTINE',
    
    -- Status
    status ENUM('PENDING', 'COLLECTED', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED') DEFAULT 'PENDING',
    
    -- Specimen Collection
    specimen_collected_at TIMESTAMP NULL,
    specimen_collected_by_keycloak_id VARCHAR(255),
    
    -- Processing
    processed_by_lab_tech_id BIGINT COMMENT 'Lab technician',
    started_at TIMESTAMP NULL,
    completed_at TIMESTAMP NULL,
    
    -- ABAC Attributes
    hospital_id VARCHAR(50) DEFAULT 'HOSPITAL_A',
    department_id BIGINT,
    sensitivity_level ENUM('NORMAL', 'HIGH', 'CRITICAL') DEFAULT 'NORMAL',
    created_by_keycloak_id VARCHAR(255) NULL COMMENT 'Keycloak subject who created order',
    
    -- Audit
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_patient (patient_id),
    INDEX idx_doctor (doctor_id),
    INDEX idx_appointment (appointment_id),
    INDEX idx_status (status),
    INDEX idx_urgency (urgency),
    INDEX idx_order_date (order_date),
    INDEX idx_hospital (hospital_id)
) ENGINE=InnoDB COMMENT='Lab and imaging orders';

-- =====================================================
-- 2. Lab Tests Catalog Table
-- =====================================================
CREATE TABLE IF NOT EXISTS lab_tests_catalog (
    test_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    
    -- Test Information
    test_code VARCHAR(50) UNIQUE NOT NULL,
    test_name VARCHAR(200) NOT NULL,
    test_category VARCHAR(100) COMMENT 'Hematology, Chemistry, Microbiology, etc.',
    
    -- Details
    description TEXT,
    specimen_type VARCHAR(100) COMMENT 'Blood, Urine, etc.',
    specimen_volume VARCHAR(50),
    
    -- Processing
    turnaround_time_hours INT COMMENT 'Expected TAT',
    requires_fasting BOOLEAN DEFAULT FALSE,
    special_preparation TEXT,
    
    -- Pricing
    price DECIMAL(10,2),
    
    -- Status
    is_active BOOLEAN DEFAULT TRUE,
    
    -- Audit
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_code (test_code),
    INDEX idx_name (test_name),
    INDEX idx_category (test_category),
    INDEX idx_active (is_active)
) ENGINE=InnoDB COMMENT='Catalog of available lab tests';

-- =====================================================
-- 3. Lab Order Items Table (Line items)
-- =====================================================
CREATE TABLE IF NOT EXISTS lab_order_items (
    order_item_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    lab_order_id BIGINT NOT NULL,
    test_id BIGINT NOT NULL,
    
    -- Status per test
    status ENUM('PENDING', 'COLLECTED', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED') DEFAULT 'PENDING',
    
    -- Priority
    priority INT DEFAULT 1 COMMENT 'Order of processing',
    
    -- Pricing
    price DECIMAL(10,2),
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (lab_order_id) REFERENCES lab_orders(lab_order_id) ON DELETE CASCADE,
    FOREIGN KEY (test_id) REFERENCES lab_tests_catalog(test_id),
    
    INDEX idx_order (lab_order_id),
    INDEX idx_test (test_id),
    INDEX idx_status (status)
) ENGINE=InnoDB COMMENT='Individual tests in a lab order';

-- =====================================================
-- 4. Lab Results Table
-- =====================================================
CREATE TABLE IF NOT EXISTS lab_results (
    result_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    lab_order_id BIGINT NOT NULL,
    order_item_id BIGINT NOT NULL,
    test_id BIGINT NOT NULL,
    
    -- Result Details
    result_value VARCHAR(500) COMMENT 'Test result value',
    result_unit VARCHAR(50) COMMENT 'Unit of measurement',
    reference_range VARCHAR(200) COMMENT 'Normal range',
    
    -- Interpretation
    result_status ENUM('NORMAL', 'ABNORMAL', 'CRITICAL', 'PENDING') DEFAULT 'PENDING',
    interpretation TEXT COMMENT 'Lab technician interpretation',
    flags VARCHAR(50) COMMENT 'H (High), L (Low), C (Critical)',
    
    -- Quality Control
    specimen_adequacy ENUM('ADEQUATE', 'INADEQUATE', 'HEMOLYZED', 'CLOTTED'),
    comments TEXT,
    
    -- Personnel
    performed_by_lab_tech_id BIGINT COMMENT 'Lab technician who performed test',
    verified_by_lab_tech_id BIGINT COMMENT 'Lab technician who verified',
    approved_by_pathologist_id BIGINT COMMENT 'Pathologist who approved',
    
    -- ABAC
    sensitivity_level ENUM('NORMAL', 'HIGH', 'CRITICAL') DEFAULT 'NORMAL',
    
    -- Timestamps
    result_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    verified_at TIMESTAMP NULL,
    approved_at TIMESTAMP NULL,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (lab_order_id) REFERENCES lab_orders(lab_order_id) ON DELETE CASCADE,
    FOREIGN KEY (order_item_id) REFERENCES lab_order_items(order_item_id) ON DELETE CASCADE,
    FOREIGN KEY (test_id) REFERENCES lab_tests_catalog(test_id),
    
    INDEX idx_order (lab_order_id),
    INDEX idx_test (test_id),
    INDEX idx_status (result_status),
    INDEX idx_result_date (result_date),
    INDEX idx_sensitivity (sensitivity_level)
) ENGINE=InnoDB COMMENT='Lab test results';

-- =====================================================

-- =====================================================
-- Hospital Billing Database
-- For Billing Service (Port 8096)
-- Hybrid RBAC/ABAC Role-Centric
-- =====================================================

CREATE DATABASE IF NOT EXISTS hospital_billing CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE hospital_billing;

-- =====================================================
-- 1. Invoices Table
-- =====================================================
CREATE TABLE IF NOT EXISTS invoices (
    invoice_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    invoice_number VARCHAR(50) UNIQUE NOT NULL,
    
    -- Participant (Reference to other services)
    patient_id BIGINT NOT NULL COMMENT 'Patient from patient-service',
    appointment_id BIGINT COMMENT 'Related appointment',
    
    -- Invoice Details
    invoice_date DATE NOT NULL,
    due_date DATE,
    
    -- Amounts
    subtotal DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    discount_amount DECIMAL(12,2) DEFAULT 0.00,
    tax_amount DECIMAL(12,2) DEFAULT 0.00,
    total_amount DECIMAL(12,2) NOT NULL,
    
    -- Status
    status ENUM('PENDING', 'PAID', 'PARTIALLY_PAID', 'CANCELLED', 'REFUNDED') DEFAULT 'PENDING',
    
    -- Payment Information
    paid_amount DECIMAL(12,2) DEFAULT 0.00,
    outstanding_amount DECIMAL(12,2),
    paid_date TIMESTAMP NULL,
    
    -- Insurance
    insurance_company VARCHAR(100),
    insurance_policy_number VARCHAR(100),
    insurance_coverage_amount DECIMAL(12,2) DEFAULT 0.00,
    
    -- Notes
    notes TEXT,
    internal_notes TEXT COMMENT 'For staff only',
    
    -- ABAC Attributes
    hospital_id VARCHAR(50) DEFAULT 'HOSPITAL_A',
    created_by_keycloak_id VARCHAR(255),
    
    -- Audit
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_patient (patient_id),
    INDEX idx_appointment (appointment_id),
    INDEX idx_invoice_number (invoice_number),
    INDEX idx_status (status),
    INDEX idx_invoice_date (invoice_date),
    INDEX idx_hospital (hospital_id)
) ENGINE=InnoDB COMMENT='Patient invoices';

-- =====================================================
-- 2. Invoice Items Table (Line items)
-- =====================================================
CREATE TABLE IF NOT EXISTS invoice_items (
    item_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    invoice_id BIGINT NOT NULL,
    
    -- Item Details
    item_type ENUM('CONSULTATION', 'LAB_TEST', 'IMAGING', 'PROCEDURE', 'MEDICATION', 'ROOM_CHARGE', 'OTHER') NOT NULL,
    item_code VARCHAR(50),
    item_description VARCHAR(500) NOT NULL,
    
    -- Reference
    reference_id BIGINT COMMENT 'Lab order ID, Prescription ID, etc.',
    reference_type VARCHAR(50) COMMENT 'LAB_ORDER, PRESCRIPTION, PROCEDURE',
    
    -- Pricing
    quantity INT DEFAULT 1,
    unit_price DECIMAL(10,2) NOT NULL,
    discount_percent DECIMAL(5,2) DEFAULT 0.00,
    discount_amount DECIMAL(10,2) DEFAULT 0.00,
    tax_percent DECIMAL(5,2) DEFAULT 0.00,
    tax_amount DECIMAL(10,2) DEFAULT 0.00,
    total_price DECIMAL(10,2) NOT NULL,
    
    -- Service Provider
    provider_id BIGINT COMMENT 'Doctor/Lab Tech who provided service',
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id) ON DELETE CASCADE,
    
    INDEX idx_invoice (invoice_id),
    INDEX idx_item_type (item_type),
    INDEX idx_reference (reference_type, reference_id)
) ENGINE=InnoDB COMMENT='Invoice line items';

-- =====================================================
-- 3. Payments Table
-- =====================================================
CREATE TABLE IF NOT EXISTS payments (
    payment_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    invoice_id BIGINT NOT NULL,
    
    -- Payment Details
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    payment_method ENUM('CASH', 'CREDIT_CARD', 'DEBIT_CARD', 'BANK_TRANSFER', 'INSURANCE', 'OTHER') NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    
    -- Payment Reference
    transaction_id VARCHAR(100) COMMENT 'External transaction ID',
    payment_reference VARCHAR(200) COMMENT 'Check number, transfer reference',
    
    -- Status
    status ENUM('PENDING', 'COMPLETED', 'FAILED', 'REFUNDED') DEFAULT 'PENDING',
    
    -- Card Information (if applicable, encrypted)
    card_last_four VARCHAR(4),
    card_type VARCHAR(20),
    
    -- Personnel
    received_by_billing_clerk_id BIGINT,
    received_by_keycloak_id VARCHAR(255),
    
    -- Notes
    notes TEXT,
    
    -- Audit
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id),
    
    INDEX idx_invoice (invoice_id),
    INDEX idx_payment_date (payment_date),
    INDEX idx_method (payment_method),
    INDEX idx_status (status),
    INDEX idx_transaction (transaction_id)
) ENGINE=InnoDB COMMENT='Payment records';

-- =====================================================
-- 4. Service Pricing Catalog Table
-- =====================================================
CREATE TABLE IF NOT EXISTS service_pricing (
    pricing_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    
    -- Service Details
    service_code VARCHAR(50) UNIQUE NOT NULL,
    service_name VARCHAR(200) NOT NULL,
    service_category ENUM('CONSULTATION', 'LAB', 'IMAGING', 'PROCEDURE', 'ROOM', 'OTHER') NOT NULL,
    description TEXT,
    
    -- Pricing
    base_price DECIMAL(10,2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'VND',
    
    -- Insurance
    insurance_covered BOOLEAN DEFAULT FALSE,
    insurance_coverage_percent DECIMAL(5,2),
    
    -- Department
    department_id BIGINT,
    
    -- Status
    is_active BOOLEAN DEFAULT TRUE,
    effective_from DATE,
    effective_to DATE,
    
    -- ABAC
    hospital_id VARCHAR(50),
    
    -- Audit
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_code (service_code),
    INDEX idx_name (service_name),
    INDEX idx_category (service_category),
    INDEX idx_active (is_active),
    INDEX idx_hospital (hospital_id)
) ENGINE=InnoDB COMMENT='Service pricing catalog';

-- =====================================================
-- 5. Payment Refunds Table
-- =====================================================
CREATE TABLE IF NOT EXISTS payment_refunds (
    refund_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    payment_id BIGINT NOT NULL,
    invoice_id BIGINT NOT NULL,
    
    refund_amount DECIMAL(12,2) NOT NULL,
    refund_reason TEXT,
    refund_method ENUM('CASH', 'CREDIT_CARD', 'BANK_TRANSFER', 'OTHER'),
    
    status ENUM('PENDING', 'APPROVED', 'REJECTED', 'COMPLETED') DEFAULT 'PENDING',
    
    requested_by_keycloak_id VARCHAR(255),
    approved_by_keycloak_id VARCHAR(255),
    processed_by_keycloak_id VARCHAR(255),
    
    refund_date TIMESTAMP NULL,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (payment_id) REFERENCES payments(payment_id),
    FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id),
    
    INDEX idx_payment (payment_id),
    INDEX idx_invoice (invoice_id),
    INDEX idx_status (status)
) ENGINE=InnoDB COMMENT='Payment refunds';

-- =====================================================

-- =====================================================
-- Hospital Audit Database
-- For Audit Service (Port 8091)
-- Hybrid RBAC/ABAC Role-Centric
-- =====================================================
CREATE DATABASE IF NOT EXISTS hospital_audit CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE hospital_audit;

-- =====================================================
-- 1. Audit Logs Table
-- Schema aligned with Java AuditLog entity
-- =====================================================
CREATE TABLE IF NOT EXISTS audit_logs (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,

    -- Event Information
    event_type VARCHAR(50) NOT NULL COMMENT 'AuditEventType enum: AUTHORIZATION_SUCCESS, LOGIN_FAILED, etc.',
    severity VARCHAR(20) NOT NULL DEFAULT 'MEDIUM' COMMENT 'AuditSeverity enum stored as String: LOW|MEDIUM|HIGH|CRITICAL',
    action VARCHAR(100) NOT NULL COMMENT 'CREATE, READ, UPDATE, DELETE, APPROVE, etc.',
    description TEXT,

    -- User Information (from Keycloak + our DB)
    employee_number VARCHAR(50) COMMENT 'Staff employee number',
    email VARCHAR(255) COMMENT 'User email',
    keycloak_id VARCHAR(100) COMMENT 'Keycloak UUID',
    user_role VARCHAR(50) COMMENT 'RBAC: ROLE_DOCTOR, ROLE_NURSE, etc.',
    job_title VARCHAR(100) COMMENT 'ABAC: Job title/position',

    -- Legacy fields (backward compat)
    user_id BIGINT COMMENT 'Internal user ID',
    username VARCHAR(100) COMMENT 'Username',

    -- Resource Information
    resource_type VARCHAR(50) COMMENT 'ResourceType enum: PATIENT_RECORD, APPOINTMENT, etc.',
    resource_id BIGINT COMMENT 'ID of the resource',

    -- Request Information
    ip_address VARCHAR(45) COMMENT 'IPv4/IPv6',
    user_agent VARCHAR(255) COMMENT 'Browser/client',
    session_id VARCHAR(100),

    -- Result Information
    success BOOLEAN NOT NULL DEFAULT TRUE,
    failure_reason TEXT,

    -- State Tracking (JSON)
    before_state JSON COMMENT 'State before the action',
    after_state JSON COMMENT 'State after the action',
    metadata JSON COMMENT 'Additional metadata',

    -- Correlation and Tracing
    correlation_id VARCHAR(100) COMMENT 'Trace related events',

    -- Tamper-evident hash chain
    prev_hash VARCHAR(128) COMMENT 'SHA-256 hash of previous log entry',
    curr_hash VARCHAR(128) COMMENT 'SHA-256 hash of current entry (data + prevHash)',

    -- Timestamp
    timestamp TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    INDEX idx_event_type (event_type),
    INDEX idx_employee_number (employee_number),
    INDEX idx_email (email),
    INDEX idx_keycloak_id (keycloak_id),
    INDEX idx_resource_type (resource_type),
    INDEX idx_resource_id (resource_id),
    INDEX idx_timestamp (timestamp),
    INDEX idx_severity (severity)
) ENGINE=InnoDB COMMENT='Audit trail - schema matches AuditLog.java entity';

-- =====================================================
-- 2. Security Events Table (Failed logins, suspicious activities)
-- =====================================================
CREATE TABLE IF NOT EXISTS security_events (
    security_event_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    
    event_type ENUM('FAILED_LOGIN', 'SUSPICIOUS_ACTIVITY', 'UNAUTHORIZED_ACCESS', 'DATA_BREACH_ATTEMPT', 'PRIVILEGE_ESCALATION') NOT NULL,
    severity ENUM('LOW', 'MEDIUM', 'HIGH', 'CRITICAL') DEFAULT 'HIGH',
    
    -- User attempting
    attempted_username VARCHAR(100),
    keycloak_user_id VARCHAR(255),
    
    -- Context
    ip_address VARCHAR(45) NOT NULL,
    user_agent VARCHAR(500),
    
    -- Details
    description TEXT,
    resource_attempted VARCHAR(200),
    
    -- Response
    action_taken VARCHAR(200) COMMENT 'Account locked, IP blocked, etc.',
    resolved BOOLEAN DEFAULT FALSE,
    resolved_at TIMESTAMP NULL,
    resolved_by_keycloak_id VARCHAR(255),
    
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_type (event_type),
    INDEX idx_severity (severity),
    INDEX idx_ip (ip_address),
    INDEX idx_timestamp (timestamp),
    INDEX idx_resolved (resolved)
) ENGINE=InnoDB COMMENT='Security-related audit events';

-- =====================================================
-- 3. Data Access Logs (PHI/Sensitive data access)
-- =====================================================
CREATE TABLE IF NOT EXISTS data_access_logs (
    access_log_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    
    -- User accessing
    keycloak_user_id VARCHAR(255) NOT NULL,
    user_email VARCHAR(100),
    user_role VARCHAR(50),
    
    -- Data accessed
    data_type ENUM('PATIENT_RECORD', 'MEDICAL_HISTORY', 'LAB_RESULT', 'PRESCRIPTION', 'IMAGING', 'BILLING') NOT NULL,
    patient_id BIGINT NOT NULL COMMENT 'Patient whose data was accessed',
    record_id BIGINT COMMENT 'Specific record ID',
    
    -- Access details
    access_type ENUM('VIEW', 'EXPORT', 'PRINT', 'DOWNLOAD') NOT NULL,
    sensitivity_level ENUM('NORMAL', 'HIGH', 'CRITICAL'),
    
    -- Context
    reason TEXT COMMENT 'Reason for access',
    hospital_id VARCHAR(50),
    department_id VARCHAR(50),
    
    -- Technical
    ip_address VARCHAR(45),
    session_id VARCHAR(100),
    
    access_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_user (keycloak_user_id),
    INDEX idx_patient (patient_id),
    INDEX idx_data_type (data_type),
    INDEX idx_access_type (access_type),
    INDEX idx_sensitivity (sensitivity_level),
    INDEX idx_timestamp (access_timestamp),
    INDEX idx_patient_timestamp (patient_id, access_timestamp)
) ENGINE=InnoDB COMMENT='Detailed PHI/sensitive data access logs for HIPAA compliance';

-- =====================================================
-- 4. Compliance Reports Table
-- =====================================================
CREATE TABLE IF NOT EXISTS compliance_reports (
    report_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    
    report_type ENUM('DAILY', 'WEEKLY', 'MONTHLY', 'QUARTERLY', 'ANNUAL', 'ADHOC') NOT NULL,
    report_period_start DATE NOT NULL,
    report_period_end DATE NOT NULL,
    
    -- Metrics
    total_events BIGINT,
    failed_events BIGINT,
    security_incidents BIGINT,
    sensitive_data_accesses BIGINT,
    
    -- Report Data (JSON)
    report_data JSON COMMENT 'Detailed report data',
    
    -- Generation
    generated_by_keycloak_id VARCHAR(255),
    generated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- File
    report_file_path VARCHAR(500) COMMENT 'Path to generated report file',
    
    INDEX idx_type (report_type),
    INDEX idx_period (report_period_start, report_period_end),
    INDEX idx_generated_at (generated_at)
) ENGINE=InnoDB COMMENT='Compliance and audit reports';

-- =====================================================
-- Views for Quick Access
-- =====================================================

-- High Severity Events (last 30 days)
CREATE OR REPLACE VIEW vw_high_severity_events AS
SELECT
    id, event_type, severity, action, description,
    email, user_role, resource_type, resource_id,
    success, timestamp
FROM audit_logs
WHERE severity IN ('HIGH', 'CRITICAL')
    AND timestamp >= DATE_SUB(NOW(), INTERVAL 30 DAY)
ORDER BY timestamp DESC;

-- Failed Actions (last 7 days)
CREATE OR REPLACE VIEW vw_failed_actions AS
SELECT
    id, event_type, action, email, user_role,
    resource_type, resource_id, failure_reason,
    timestamp
FROM audit_logs
WHERE success = FALSE
    AND timestamp >= DATE_SUB(NOW(), INTERVAL 7 DAY)
ORDER BY timestamp DESC;

-- User Activity Summary
CREATE OR REPLACE VIEW vw_user_activity_summary AS
SELECT
    keycloak_id,
    email,
    user_role,
    COUNT(*) AS total_events,
    SUM(CASE WHEN success = TRUE THEN 1 ELSE 0 END) AS successful_events,
    SUM(CASE WHEN success = FALSE THEN 1 ELSE 0 END) AS failed_events,
    SUM(CASE WHEN severity = 'CRITICAL' THEN 1 ELSE 0 END) AS critical_events,
    MIN(timestamp) AS first_event,
    MAX(timestamp) AS last_event
FROM audit_logs
WHERE keycloak_id IS NOT NULL
    AND timestamp >= DATE_SUB(NOW(), INTERVAL 30 DAY)
GROUP BY keycloak_id, email, user_role;

SELECT 'Hospital Audit Database created successfully!' AS status;

-- Schema from 08-hospital-policies.sql
-- =====================================================
-- Hospital Policies Database (NORMALIZED)
-- For Policy Service (Port 8101)
-- Hybrid RBAC/ABAC Role-Centric - IAM-style Policies
-- ARCHITECTURE: Policy (container) → PolicyRules (1-to-many)
-- =====================================================

CREATE DATABASE IF NOT EXISTS hospital_policies CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE hospital_policies;

-- =====================================================
-- 1. Policies Table (Policy = container with combining algorithm)
-- =====================================================
CREATE TABLE IF NOT EXISTS policies (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    
    -- Policy Identification
    tenant_id VARCHAR(50) NOT NULL COMMENT 'HOSPITAL_A, HOSPITAL_B, etc.',
    policy_id VARCHAR(100) UNIQUE NOT NULL COMMENT 'policy-001, policy-doctor-view-patients, etc.',
    policy_name VARCHAR(200) NOT NULL,
    description TEXT,
    
    -- Combining algorithm: how to resolve conflicts WITHIN this policy's rules
    -- deny-overrides (default): if any rule denies, policy denies
    -- allow-overrides: if any rule allows, policy allows (deny rules suppressed)
    -- first-applicable: use highest-priority matching rule only
    combining_algorithm VARCHAR(50) DEFAULT 'deny-overrides' COMMENT 'deny-overrides | allow-overrides | first-applicable',

    -- Priority (higher = evaluated first at policy level)
    priority INT DEFAULT 0,
    
    -- Status
    enabled BOOLEAN DEFAULT TRUE,
    
    -- Version Control
    version INT DEFAULT 1,
    
    -- Tags for organization
    tags JSON COMMENT '["production", "emergency-department"]',
    
    -- Audit
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    created_by_keycloak_id VARCHAR(255),
    updated_by_keycloak_id VARCHAR(255),
    
    INDEX idx_tenant (tenant_id),
    INDEX idx_policy_id (policy_id),
    INDEX idx_enabled (enabled),
    INDEX idx_priority (priority DESC),
    INDEX idx_tenant_enabled (tenant_id, enabled),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB COMMENT='Policy containers with combining algorithms';

-- =====================================================
-- 2. Policy Rules Table (Rules belong to a Policy)
-- =====================================================
CREATE TABLE IF NOT EXISTS policy_rules (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    
    -- Rule Identification
    rule_id VARCHAR(100) NOT NULL COMMENT 'r1, r2, rule-allow-read, etc.',
    policy_id VARCHAR(100) NOT NULL COMMENT 'Foreign key to policies.policy_id',
    rule_name VARCHAR(200) COMMENT 'Human-readable rule name',
    
    -- Effect: Allow or Deny
    effect ENUM('Allow', 'Deny') NOT NULL DEFAULT 'Allow',
    
    -- Subjects (WHO) - JSON object with roles, users, groups
    subjects JSON NOT NULL COMMENT '{"roles": ["DOCTOR"], "departments": ["CARDIOLOGY"]}',
    
    -- Actions (WHAT) - JSON array of actions
    actions JSON NOT NULL COMMENT '["patient:view", "patient:edit", "prescription:create"]',
    
    -- Resources (ON WHAT) - JSON object
    resources JSON NOT NULL COMMENT '{"type": "patient_record", "hospital_ids": ["HOSPITAL_A"]}',
    
    -- Conditions (WHEN/WHERE) - JSON object (ABAC constraints)
    conditions JSON COMMENT '{"same_department": true, "time_range": "8:00-17:00", ...}',
    
    -- Priority (higher = evaluated first within the policy; relevant for first-applicable)
    priority INT DEFAULT 0,
    
    -- Status
    enabled BOOLEAN DEFAULT TRUE,
    
    -- Audit
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id) ON DELETE CASCADE,
    
    UNIQUE KEY uk_policy_rule (policy_id, rule_id),
    INDEX idx_policy (policy_id),
    INDEX idx_effect (effect),
    INDEX idx_enabled (enabled),
    INDEX idx_priority (priority DESC)
) ENGINE=InnoDB COMMENT='Authorization rules belonging to policies';

-- =====================================================
-- 3. Policy Versions Table (History)
-- =====================================================
CREATE TABLE IF NOT EXISTS policy_versions (
    version_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    policy_id VARCHAR(100) NOT NULL,
    version INT NOT NULL,
    
    -- Full policy data snapshot (includes rules as JSON for history)
    policy_data JSON NOT NULL COMMENT 'Complete policy + rules at this version',
    
    -- Change tracking
    change_type ENUM('CREATED', 'UPDATED', 'DELETED', 'ENABLED', 'DISABLED') NOT NULL,
    change_summary TEXT,
    
    -- Audit
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by_keycloak_id VARCHAR(255),
    
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id) ON DELETE CASCADE,
    
    INDEX idx_policy (policy_id),
    INDEX idx_version (policy_id, version),
    INDEX idx_created_at (created_at),
    UNIQUE KEY uk_policy_version (policy_id, version)
) ENGINE=InnoDB COMMENT='Policy version history for audit and rollback';

-- =====================================================
-- 4. Policy Conflicts Table (Detected conflicts)
-- =====================================================
CREATE TABLE IF NOT EXISTS policy_conflicts (
    conflict_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    
    -- Conflicting policies (can be policyId or policyId__ruleId)
    policy_id_1 VARCHAR(100) NOT NULL,
    policy_id_2 VARCHAR(100) NOT NULL,
    
    -- Conflict details
    conflict_type ENUM('ALLOW_DENY_SAME_ACTION', 'OVERLAPPING_CONDITIONS', 'AMBIGUOUS_PRIORITY') NOT NULL,
    conflict_description TEXT,
    
    -- Severity
    severity ENUM('LOW', 'MEDIUM', 'HIGH', 'CRITICAL') DEFAULT 'MEDIUM',
    
    -- Resolution
    resolved BOOLEAN DEFAULT FALSE,
    resolution_notes TEXT,
    resolved_at TIMESTAMP NULL,
    resolved_by_keycloak_id VARCHAR(255),
    
    -- Detection
    detected_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    detected_by VARCHAR(100) COMMENT 'System or user',
    
    INDEX idx_policy_1 (policy_id_1),
    INDEX idx_policy_2 (policy_id_2),
    INDEX idx_resolved (resolved),
    INDEX idx_severity (severity),
    INDEX idx_detected_at (detected_at)
) ENGINE=InnoDB COMMENT='Detected policy conflicts';

-- =====================================================
-- 5. Policy Evaluation Logs (for testing and debugging)
-- =====================================================
CREATE TABLE IF NOT EXISTS policy_evaluation_logs (
    log_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    
    -- Request Context
    request_id VARCHAR(100),
    user_keycloak_id VARCHAR(255),
    user_role VARCHAR(50),
    action VARCHAR(100) NOT NULL,
    resource_type VARCHAR(50),
    resource_id VARCHAR(100),
    
    -- Evaluation Result
    decision ENUM('ALLOW', 'DENY', 'NOT_APPLICABLE') NOT NULL,
    matched_policies JSON COMMENT 'Array of policy IDs that matched',
    evaluation_time_ms INT COMMENT 'Time taken to evaluate',
    
    -- Context (ABAC attributes)
    context JSON COMMENT 'hospital_id, department_id, etc.',
    
    -- Audit
    evaluated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_user (user_keycloak_id),
    INDEX idx_action (action),
    INDEX idx_resource (resource_type, resource_id),
    INDEX idx_decision (decision),
    INDEX idx_evaluated_at (evaluated_at),
    INDEX idx_request (request_id)
) ENGINE=InnoDB COMMENT='Policy evaluation logs for debugging';

-- =====================================================
-- 6. Policy Templates Table (Reusable templates)
-- =====================================================
CREATE TABLE IF NOT EXISTS policy_templates (
    template_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    
    template_name VARCHAR(200) NOT NULL,
    template_category VARCHAR(100) COMMENT 'Clinical, Administrative, Emergency',
    description TEXT,
    
    -- Template structure (will have rules array format)
    template_json JSON NOT NULL COMMENT 'Policy template with placeholders',
    
    -- Usage
    usage_count INT DEFAULT 0,
    is_system_template BOOLEAN DEFAULT FALSE COMMENT 'Cannot be deleted',
    
    -- Status
    is_active BOOLEAN DEFAULT TRUE,
    
    -- Audit
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    created_by_keycloak_id VARCHAR(255),
    
    INDEX idx_name (template_name),
    INDEX idx_category (template_category),
    INDEX idx_active (is_active)
) ENGINE=InnoDB COMMENT='Policy templates for quick policy creation';

-- =====================================================

-- Schema from 09-hospital-notifications.sql
-- =====================================================
-- Hospital Notifications Database
-- For Notification Service (Port 8088)
-- Hybrid RBAC/ABAC Role-Centric
-- =====================================================

CREATE DATABASE IF NOT EXISTS hospital_notifications CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE hospital_notifications;

-- =====================================================
-- 1. Notifications Table
-- Schema aligned with Java Notification entity
-- =====================================================
CREATE TABLE IF NOT EXISTS notifications (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,

    -- Recipient (user_id = internal user DB id)
    user_id BIGINT NOT NULL COMMENT 'Internal user ID (from user-service)',
    user_type VARCHAR(20) NOT NULL COMMENT 'UserType enum: CUSTOMER|EMPLOYEE (extend as needed)',

    -- Notification Details
    type VARCHAR(50) NOT NULL COMMENT 'Free-text type: TRANSACTION, ACCOUNT, SECURITY, APPOINTMENT, etc.',
    title VARCHAR(200) NOT NULL,
    message TEXT NOT NULL,

    -- Email-specific content
    email_subject VARCHAR(200),
    email_body TEXT COMMENT 'HTML email body',

    -- Status & Channel
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING' COMMENT 'NotificationStatus: PENDING|SENT|DELIVERED|FAILED',
    channel VARCHAR(20) NOT NULL DEFAULT 'IN_APP' COMMENT 'NotificationChannel: IN_APP|EMAIL|BOTH',

    -- Timestamps
    read_at DATETIME,
    sent_at DATETIME,
    email_sent_at DATETIME,

    -- Metadata
    metadata JSON COMMENT 'Additional data as JSON string',

    -- Audit
    created_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL,

    INDEX idx_user_id (user_id),
    INDEX idx_user_type (user_type),
    INDEX idx_type (type),
    INDEX idx_status (status),
    INDEX idx_channel (channel),
    INDEX idx_created_at (created_at),
    INDEX idx_user_unread (user_id, status, created_at)
) ENGINE=InnoDB COMMENT='Notifications - schema matches Notification.java entity';

-- =====================================================
-- 2. Notification Preferences Table (future use - no Repository yet)
-- =====================================================
CREATE TABLE IF NOT EXISTS notification_preferences (
    preference_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    keycloak_user_id VARCHAR(255) UNIQUE NOT NULL,
    
    -- Channel Preferences
    email_enabled BOOLEAN DEFAULT TRUE,
    sms_enabled BOOLEAN DEFAULT TRUE,
    push_enabled BOOLEAN DEFAULT TRUE,
    in_app_enabled BOOLEAN DEFAULT TRUE,
    
    -- Type Preferences (JSON for flexibility)
    type_preferences JSON COMMENT '{"APPOINTMENT": {"email": true, "sms": false}, ...}',
    
    -- Quiet Hours
    quiet_hours_enabled BOOLEAN DEFAULT FALSE,
    quiet_hours_start TIME COMMENT 'e.g., 22:00',
    quiet_hours_end TIME COMMENT 'e.g., 08:00',
    
    -- Frequency
    digest_enabled BOOLEAN DEFAULT FALSE COMMENT 'Bundle notifications into digest',
    digest_frequency ENUM('HOURLY', 'DAILY', 'WEEKLY') DEFAULT 'DAILY',
    
    -- Audit
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_user (keycloak_user_id)
) ENGINE=InnoDB COMMENT='User notification preferences';

-- =====================================================
-- 3. Notification Templates Table
-- =====================================================
CREATE TABLE IF NOT EXISTS notification_templates (
    template_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    
    template_key VARCHAR(100) UNIQUE NOT NULL COMMENT 'APPOINTMENT_REMINDER, LAB_RESULT_READY, etc.',
    template_name VARCHAR(200) NOT NULL,
    notification_type ENUM('APPOINTMENT', 'LAB_RESULT', 'PRESCRIPTION', 'BILLING', 'ALERT', 'REMINDER', 'SYSTEM') NOT NULL,
    
    -- Template Content (with placeholders)
    subject_template TEXT COMMENT 'Email subject or SMS/Push title',
    body_template TEXT NOT NULL COMMENT 'Body with {{PATIENT_NAME}}, {{DATE}}, etc.',
    
    -- Channel-specific templates
    email_template TEXT,
    sms_template TEXT,
    push_template TEXT,
    
    -- Language
    language VARCHAR(10) DEFAULT 'en' COMMENT 'en, vi, etc.',
    
    -- Status
    is_active BOOLEAN DEFAULT TRUE,
    is_system_template BOOLEAN DEFAULT FALSE,
    
    -- Audit
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    created_by_keycloak_id VARCHAR(255),
    
    INDEX idx_key (template_key),
    INDEX idx_type (notification_type),
    INDEX idx_active (is_active),
    INDEX idx_language (language)
) ENGINE=InnoDB COMMENT='Notification templates';

-- =====================================================
-- 4. Notification Batches Table (for bulk sending)
-- =====================================================
CREATE TABLE IF NOT EXISTS notification_batches (
    batch_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    
    batch_name VARCHAR(200),
    notification_type ENUM('APPOINTMENT', 'LAB_RESULT', 'PRESCRIPTION', 'BILLING', 'ALERT', 'REMINDER', 'SYSTEM') NOT NULL,
    
    -- Recipients
    total_recipients INT DEFAULT 0,
    sent_count INT DEFAULT 0,
    delivered_count INT DEFAULT 0,
    failed_count INT DEFAULT 0,
    
    -- Status
    status ENUM('PENDING', 'IN_PROGRESS', 'COMPLETED', 'FAILED') DEFAULT 'PENDING',
    
    -- Scheduling
    scheduled_at TIMESTAMP NULL,
    started_at TIMESTAMP NULL,
    completed_at TIMESTAMP NULL,
    
    -- Created by
    created_by_keycloak_id VARCHAR(255),
    hospital_id VARCHAR(50),
    
    -- Audit
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_status (status),
    INDEX idx_scheduled_at (scheduled_at),
    INDEX idx_hospital (hospital_id)
) ENGINE=InnoDB COMMENT='Bulk notification batches';

-- =====================================================
-- 5. Contact Us / Feedback Table
-- =====================================================
CREATE TABLE IF NOT EXISTS contact_messages (
    message_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    
    -- Sender
    fullname VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,
    phone_number VARCHAR(20),
    
    -- Message
    subject VARCHAR(200),
    message TEXT NOT NULL,
    
    -- Status
    status ENUM('NEW', 'IN_PROGRESS', 'RESOLVED', 'CLOSED') DEFAULT 'NEW',
    priority ENUM('LOW', 'NORMAL', 'HIGH') DEFAULT 'NORMAL',
    
    -- Response
    response TEXT,
    responded_by_keycloak_id VARCHAR(255),
    responded_at TIMESTAMP NULL,
    
    -- Timestamps
    posting_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_updation TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_email (email),
    INDEX idx_status (status),
    INDEX idx_posting_date (posting_date)
) ENGINE=InnoDB COMMENT='Contact us messages and feedback';

-- =====================================================

