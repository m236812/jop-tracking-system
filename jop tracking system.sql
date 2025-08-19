-- Create database and use it
CREATE DATABASE IF NOT EXISTS job_tracking;
USE job_tracking;

-- Create tables first before inserts

CREATE TABLE Applicants (
    applicant_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    resume_path VARCHAR(255),
    skills TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Jobs (
    job_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(100) NOT NULL,
    department VARCHAR(50),
    description TEXT,
    requirements TEXT,
    location VARCHAR(100),
    salary_range VARCHAR(50),
    posted_date DATE,
    status ENUM('Open', 'Closed', 'On Hold') DEFAULT 'Open'
);

CREATE TABLE Recruiters (
    recruiter_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    department VARCHAR(50),
    position VARCHAR(50),
    is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE Applications (
    application_id INT PRIMARY KEY AUTO_INCREMENT,
    job_id INT,
    applicant_id INT,
    recruiter_id INT, -- add recruiter_id to link applications to recruiters
    application_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status ENUM('Submitted', 'Under Review', 'Interview Scheduled', 'Rejected', 'Hired'),
    notes TEXT,
    FOREIGN KEY (job_id) REFERENCES Jobs(job_id),
    FOREIGN KEY (applicant_id) REFERENCES Applicants(applicant_id),
    FOREIGN KEY (recruiter_id) REFERENCES Recruiters(recruiter_id)
);

CREATE TABLE Interviews (
    interview_id INT PRIMARY KEY AUTO_INCREMENT,
    application_id INT,
    interview_date DATETIME,
    interviewer VARCHAR(100),
    type ENUM('Phone', 'Technical', 'Behavioral', 'Final'),
    feedback TEXT,
    result ENUM('Passed', 'Failed', 'Pending'),
    FOREIGN KEY (application_id) REFERENCES Applications(application_id)
);

CREATE TABLE Skills (
    skill_id INT PRIMARY KEY AUTO_INCREMENT,
    skill_name VARCHAR(50) UNIQUE NOT NULL,
    category VARCHAR(50)
);

CREATE TABLE ApplicantSkills (
    applicant_id INT,
    skill_id INT,
    proficiency ENUM('Beginner','Intermediate','Advanced','Expert') DEFAULT 'Intermediate',
    PRIMARY KEY (applicant_id, skill_id),
    FOREIGN KEY (applicant_id) REFERENCES Applicants(applicant_id) ON DELETE CASCADE,
    FOREIGN KEY (skill_id) REFERENCES Skills(skill_id) ON DELETE CASCADE
);

CREATE TABLE JobRequirements (
    job_id INT,
    skill_id INT,
    is_required BOOLEAN DEFAULT TRUE,
    minimum_proficiency ENUM('Beginner','Intermediate','Advanced','Expert') DEFAULT 'Intermediate',
    PRIMARY KEY (job_id, skill_id),
    FOREIGN KEY (job_id) REFERENCES Jobs(job_id) ON DELETE CASCADE,
    FOREIGN KEY (skill_id) REFERENCES Skills(skill_id) ON DELETE CASCADE
);

-- Disable foreign key checks for truncating data
SET FOREIGN_KEY_CHECKS = 0;

-- Clear existing data (optional)
TRUNCATE TABLE ApplicantSkills;
TRUNCATE TABLE JobRequirements;
TRUNCATE TABLE Interviews;
TRUNCATE TABLE Applications;
TRUNCATE TABLE Recruiters;
TRUNCATE TABLE Skills;
TRUNCATE TABLE Jobs;
TRUNCATE TABLE Applicants;

SET FOREIGN_KEY_CHECKS = 1;

-- Now insert data

INSERT INTO Applicants (first_name, last_name, email, phone, resume_path, skills) VALUES
('Mohamed', 'El-Sayed', 'mohamed.elsayed@email.com', '01001234567', '/resumes/mohamed_elsayed.pdf', 'Java, Arabic/English translation, Odoo ERP'),
('Aya', 'Abdullah', 'aya.abdullah@email.com', '01011223344', '/resumes/aya_abdullah.pdf', 'Digital Marketing, Facebook Ads, Instagram growth'),
('Omar', 'Hassan', 'omar.hassan@email.com', '01022334455', '/resumes/omar_hassan.pdf', 'Python, Data Analysis, Excel (advanced)'),
('Fatma', 'Mahmoud', 'fatma.mahmoud@email.com', '01033445566', '/resumes/fatma_mahmoud.pdf', 'HR Management, Labor Law, Talent Acquisition'),
('Ahmed', 'Ibrahim', 'ahmed.ibrahim@email.com', '01044556677', '/resumes/ahmed_ibrahim.pdf', 'Flutter, Mobile Development, Firebase'),
('Mariam', 'Farouk', 'mariam.farouk@email.com', '01055667788', '/resumes/mariam_farouk.pdf', 'Accounting, QuickBooks, VAT filing'),
('Karim', 'Adel', 'karim.adel@email.com', '01066778899', '/resumes/karim_adel.pdf', 'Network Security, CCNA, Ethical Hacking'),
('Yasmin', 'Osman', 'yasmin.osman@email.com', '01077889900', '/resumes/yasmin_osman.pdf', 'Content Writing, SEO, Arabic copywriting'),
('Hassan', 'Mohsen', 'hassan.mohsen@email.com', '01088990011', '/resumes/hassan_mohsen.pdf', 'Sales, CRM, B2B sales strategies'),
('Nourhan', 'Ali', 'nourhan.ali@email.com', '01099001122', '/resumes/nourhan_ali.pdf', 'UI/UX Design, Figma, Adobe XD'),
('Amr', 'Soliman', 'amr.soliman@email.com', '01100112233', '/resumes/amr_soliman.pdf', 'DevOps, AWS, Docker, CI/CD'),
('Dina', 'Sherif', 'dina.sherif@email.com', '01111223344', '/resumes/dina_sherif.pdf', 'Customer Support, Zendesk, English/Arabic'),
('Khaled', 'Samir', 'khaled.samir@email.com', '01122334455', '/resumes/khaled_samir.pdf', 'AutoCAD, 3D Modeling, Architecture'),
('Rania', 'Hussein', 'rania.hussein@email.com', '01133445566', '/resumes/rania_hussein.pdf', 'Pharmaceutical Sales, Medical Rep'),
('Tamer', 'Nagy', 'tamer.nagy@email.com', '01144556677', '/resumes/tamer_nagy.pdf', 'Logistics, Supply Chain, SAP MM');

INSERT INTO Jobs (title, department, description, requirements, location, salary_range, posted_date, status) VALUES
('Software Engineer', 'Engineering', 'Develop and maintain web applications using modern technologies', 'Bachelor''s in CS, 2+ years experience with JavaScript/React', 'Cairo', 'EGP 25,000 - EGP 35,000', '2023-10-15', 'Open'),
('Data Analyst', 'Analytics', 'Analyze business data and create reports', 'Bachelor''s in Statistics, Excel, SQL', 'Alexandria', 'EGP 18,000 - EGP 25,000', '2023-10-10', 'Open'),
('Marketing Specialist', 'Marketing', 'Manage social media and digital marketing campaigns', '2+ years experience, Arabic/English content creation', 'Giza', 'EGP 15,000 - EGP 22,000', '2023-10-05', 'Open'),
('HR Generalist', 'Human Resources', 'Handle recruitment and employee relations', 'HR diploma, 3+ years experience', 'New Cairo', 'EGP 12,000 - EGP 18,000', '2023-09-28', 'Open'),
('Network Engineer', 'IT', 'Maintain and troubleshoot network infrastructure', 'CCNA certified, 3+ years experience', '6th of October', 'EGP 20,000 - EGP 30,000', '2023-09-20', 'Open'),
('Accountant', 'Finance', 'Handle financial records and tax reporting', 'Accounting degree, 2+ years experience', 'Mansoura', 'EGP 10,000 - EGP 15,000', '2023-09-15', 'On Hold'),
('Graphic Designer', 'Creative', 'Create visual content for marketing materials', 'Portfolio required, Adobe Creative Suite', 'Remote', 'EGP 8,000 - EGP 15,000', '2023-09-10', 'Open'),
('Sales Executive', 'Sales', 'Acquire new clients and maintain relationships', 'Excellent communication skills', 'Nasr City', 'EGP 6,000 + commission', '2023-09-05', 'Closed'),
('Technical Support', 'Customer Service', 'Provide technical assistance to customers', 'IT background, fluent in English', 'Remote', 'EGP 7,000 - EGP 12,000', '2023-08-28', 'Open'),
('Cybersecurity Specialist', 'IT Security', 'Implement security measures and monitor systems', 'Cybersecurity certification, 3+ years experience', 'Smart Village', 'EGP 30,000 - EGP 45,000', '2023-08-20', 'Open'),
('Operations Manager', 'Management', 'Oversee daily business operations', '5+ years management experience', 'Heliopolis', 'EGP 35,000 - EGP 50,000', '2023-08-15', 'Open'),
('Customer Service Rep', 'Operations', 'Handle customer inquiries and complaints', 'Excellent Arabic/English, 1+ year experience', 'Maadi', 'EGP 5,000 - EGP 8,000', '2023-08-10', 'Open'),
('Mobile Developer', 'Engineering', 'Develop Android/iOS applications', 'Kotlin/Swift experience, portfolio', 'Zamalek', 'EGP 22,000 - EGP 35,000', '2023-08-05', 'Closed'),
('Database Administrator', 'IT', 'Maintain and optimize database systems', 'SQL expertise, 3+ years experience', 'Sheikh Zayed', 'EGP 20,000 - EGP 28,000', '2023-07-28', 'Open'),
('Content Writer', 'Marketing', 'Create engaging Arabic/English content', 'Writing samples required', 'Remote', 'EGP 6,000 - EGP 10,000', '2023-07-20', 'On Hold');

INSERT INTO Recruiters (first_name, last_name, email, phone, department, position, is_active) VALUES
('Ahmed', 'Salah', 'ahmed.salah@careers.eg', '01001234567', 'Engineering', 'Senior Technical Recruiter', TRUE),
('Mona', 'Hassan', 'mona.hassan@careers.eg', '01011223344', 'Executive', 'Head of Talent Acquisition', TRUE),
('Yara', 'Mahmoud', 'yara.mahmoud@careers.eg', '01022334455', 'Marketing', 'Marketing Recruiter', TRUE),
('Omar', 'Farouk', 'omar.farouk@careers.eg', '01033445566', 'HR', 'HR Recruitment Specialist', TRUE),
('Karim', 'Adly', 'karim.adly@careers.eg', '01044556677', 'IT', 'IT Recruitment Lead', TRUE),
('Hana', 'Samir', 'hana.samir@careers.eg', '01055667788', 'Finance', 'Finance Recruiter', TRUE),
('Layla', 'Gamal', 'layla.gamal@careers.eg', '01066778899', 'Creative', 'Creative Talent Scout', TRUE),
('Tarek', 'Nasser', 'tarek.nasser@careers.eg', '01077889900', 'Operations', 'Operations Recruiter', TRUE),
('Nadia', 'Fawzy', 'nadia.fawzy@careers.eg', '01088990011', 'Analytics', 'Data Talent Specialist', TRUE),
('Amir', 'Hakim', 'amir.hakim@careers.eg', '01099001122', 'Engineering', 'Junior Technical Recruiter', TRUE),
('Dina', 'Sherif', 'dina.sherif@careers.eg', '01100112233', 'Sales', 'Sales Recruitment Partner', FALSE),
('Hassan', 'Mansour', 'hassan.mansour@careers.eg', '01111223344', 'Legal', 'Legal Recruitment Consultant', TRUE),
('Farida', 'Wahba', 'farida.wahba@careers.eg', '01122334455', 'Healthcare', 'Medical Recruiter', TRUE),
('Khalid', 'Zaki', 'khalid.zaki@careers.eg', '01133445566', 'Engineering', 'Technical Sourcing Specialist', TRUE),
('Salma', 'Rashad', 'salma.rashad@careers.eg', '01144556677', 'Executive', 'Executive Search Consultant', TRUE);

INSERT INTO Applications (job_id, applicant_id, recruiter_id, status, notes) VALUES
(1, 1, 1, 'Under Review', 'Strong React portfolio with 3 years experience'),
(1, 2, 2, 'Interview Scheduled', 'Technical screening passed - schedule final interview'),
(2, 3, 3, 'Submitted', 'Fresh graduate with excellent academic records'),
(2, 4, 4, 'Rejected', 'Lacks required SQL experience'),
(3, 5, 5, 'Hired', 'Exceptional social media campaign samples'),
(3, 6, 6, 'Under Review', 'Previous experience with Egyptian market'),
(4, 7, 7, 'Interview Scheduled', 'Second round with HR manager scheduled'),
(4, 8, 8, 'Rejected', 'Salary expectations too high'),
(5, 9, 9, 'Submitted', 'CCNP certified with 5 years experience'),
(5, 10, 10, 'Under Review', 'Strong references from previous employer'),
(6, 11, 11, 'Hired', 'Immediate start available - perfect fit'),
(6, 12, 12, 'Rejected', 'Lacking tax specialization'),
(7, 13, 13, 'Interview Scheduled', 'Creative test assignment excelled'),
(7, 14, 14, 'Under Review', 'Bilingual Arabic/English portfolio'),
(9, 15, 15, 'Hired', 'Fluent in English with IT diploma'),
(9, 1, 1, 'Rejected', 'Overqualified for position');

INSERT INTO Interviews (application_id, interview_date, interviewer, type, feedback, result) VALUES
(2, '2023-11-15 10:00:00', 'Ahmed Salah', 'Technical', 'Excellent problem-solving skills, strong React knowledge', 'Passed'),
(2, '2023-11-20 14:30:00', 'Mona Hassan', 'Final', 'Cultural fit excellent, offered position', 'Passed'),
(5, '2023-11-10 11:00:00', 'Yara Mahmoud', 'Behavioral', 'Creative campaign ideas, needs more analytics experience', 'Pending'),
(7, '2023-11-18 09:30:00', 'Omar Farouk', 'Phone', 'Good communication skills, scheduled in-person', 'Passed'),
(7, '2023-11-25 13:00:00', 'Omar Farouk', 'Behavioral', 'Handled HR scenarios well, checking references', 'Pending'),
(9, '2023-11-12 15:00:00', 'Karim Adly', 'Technical', 'Network troubleshooting skills exceptional', 'Passed'),
(10, '2023-11-14 10:30:00', 'Karim Adly', 'Technical', 'Struggled with advanced routing questions', 'Failed'),
(11, '2023-11-08 12:00:00', 'Hana Samir', 'Behavioral', 'Perfect fit for team, immediate offer made', 'Passed'),
(13, '2023-11-17 16:00:00', 'Layla Gamal', 'Technical', 'Design skills outstanding, technical test perfect', 'Passed'),
(13, '2023-11-22 11:00:00', 'Layla Gamal', 'Final', 'Salary negotiation in progress', 'Pending'),
(14, '2023-11-19 14:00:00', 'Layla Gamal', 'Technical', 'Good aesthetic sense but weak technical execution', 'Failed'),
(15, '2023-11-09 10:00:00', 'Tarek Nasser', 'Phone', 'English fluency excellent, technical knowledge good', 'Passed'),
(15, '2023-11-16 09:00:00', 'Tarek Nasser', 'Behavioral', 'Customer service skills outstanding', 'Passed'),
(3, '2023-11-21 13:30:00', 'Nadia Fawzy', 'Technical', 'Basic SQL knowledge only, needs more training', 'Failed'),
(6, '2023-11-23 15:30:00', 'Yara Mahmoud', 'Behavioral', 'Good strategic thinking, second interview needed', 'Pending'),
(8, '2023-11-24 10:00:00', 'Omar Farouk', 'Phone', 'Candidate withdrew application', 'Failed');

INSERT INTO Skills (skill_name, category) VALUES
('Java', 'Programming'),
('Python', 'Programming'),
('React', 'Web Development'),
('Flutter', 'Mobile Development'),
('SQL', 'Database'),
('Network Security', 'IT'),
('CCNA', 'Networking'),
('AWS', 'Cloud Computing'),
('QuickBooks', 'Accounting'),
('Excel Advanced', 'Office'),
('Arabic Copywriting', 'Content Creation'),
('Figma', 'Design'),
('Adobe Photoshop', 'Design'),
('English Fluency', 'Language'),
('French', 'Language'),
('Odoo ERP', 'Business Software'),
('VAT Filing', 'Accounting');

INSERT INTO ApplicantSkills (applicant_id, skill_id, proficiency) VALUES
(1, 1, 'Advanced'),  
(1, 3, 'Intermediate'),
(1, 15, 'Expert'), 
(2, 11, 'Advanced'), 
(2, 10, 'Expert'), 
(2, 13, 'Advanced'), 
(3, 2, 'Advanced'),
(3, 5, 'Expert'), 
(3, 10, 'Advanced'), 
(4, 13, 'Expert'), 
(4, 14, 'Intermediate'),
(5, 4, 'Advanced'), 
(5, 1, 'Intermediate'), 
(6, 8, 'Expert'), 
(6, 16, 'Advanced'),
(6, 10, 'Advanced'); 

INSERT INTO JobRequirements (job_id, skill_id, is_required, minimum_proficiency) VALUES
(1, 1, TRUE, 'Advanced'),  
(1, 3, TRUE, 'Intermediate'), 
(1, 5, FALSE, 'Intermediate'),
(2, 2, TRUE, 'Intermediate'),
(2, 5, TRUE, 'Advanced'),  
(2, 10, TRUE, 'Advanced'),   
(3, 11, TRUE, 'Advanced'),  
(3, 13, TRUE, 'Advanced'),   
(4, 13, TRUE, 'Expert'),    
(4, 14, FALSE, 'Intermediate'),
(5, 6, TRUE, 'Advanced'),     
(5, 7, TRUE, 'Intermediate'),  
(6, 8, TRUE, 'Advanced'),  
(6, 16, TRUE, 'Intermediate'), 
(7, 12, TRUE, 'Advanced'), 
(7, 11, FALSE, 'Intermediate'); 

-- Add constraints after data inserted (optional)
ALTER TABLE Applicants 
ADD CONSTRAINT chk_phone_format_2 
CHECK (phone REGEXP '^01[0-9]{9}$'); 

ALTER TABLE Applicants
MODIFY COLUMN first_name VARCHAR(50) NOT NULL,
MODIFY COLUMN last_name VARCHAR(50) NOT NULL;

ALTER TABLE Applicants
ADD CONSTRAINT chk_email_format_3
CHECK (email LIKE '%@%.%');

-- Example queries remain the same, e.g.:

SELECT i.interview_id, a.application_id, 
       CONCAT(ap.first_name, ' ', ap.last_name) AS applicant,
       j.title AS position,
       i.interview_date, i.type, i.result
FROM Interviews i
JOIN Applications a ON i.application_id = a.application_id
JOIN Applicants ap ON a.applicant_id = ap.applicant_id
JOIN Jobs j ON a.job_id = j.job_id;

-- And the recruiter success rate query updated to join Applications via recruiter_id:

SELECT 
    CONCAT(r.first_name, ' ', r.last_name) AS recruiter,
    COUNT(DISTINCT a.application_id) AS total_applications,
    SUM(CASE WHEN a.status = 'Hired' THEN 1 ELSE 0 END) AS hires,
    ROUND(SUM(CASE WHEN a.status = 'Hired' THEN 1 ELSE 0 END) / COUNT(DISTINCT a.application_id) * 100, 2) AS success_rate
FROM Recruiters r
LEFT JOIN Applications a ON r.recruiter_id = a.recruiter_id
WHERE r.is_active = TRUE
GROUP BY r.recruiter_id
ORDER BY success_rate DESC;
