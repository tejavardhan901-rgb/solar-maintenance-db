-- =============================================
-- Solar Plant Maintenance Database
-- Author: K. Tejavardhan Kumar
-- =============================================

CREATE DATABASE IF NOT EXISTS solar_maintainance_db;
USE solar_maintainance_db;

-- TABLE CREATION
CREATE TABLE plants (
    plant_id INT AUTO_INCREMENT PRIMARY KEY,
    plant_name VARCHAR(100) NOT NULL,
    location VARCHAR(100),
    capacity_kw DECIMAL(10,2),
    commissioned_date DATE
);

CREATE TABLE panels (
    panel_id INT AUTO_INCREMENT PRIMARY KEY,
    plant_id INT NOT NULL,
    panel_type VARCHAR(50),
    install_date DATE,
    status ENUM('active', 'faulty', 'under_maintainance') DEFAULT 'active',
    FOREIGN KEY (plant_id) REFERENCES plants(plant_id)
);

CREATE TABLE inverters (
    inverter_id INT AUTO_INCREMENT PRIMARY KEY,
    plant_id INT NOT NULL,
    model VARCHAR(100),
    capacity_kw DECIMAL(10,2),
    status ENUM('active', 'faulty', 'under_maintenance') DEFAULT 'active',
    FOREIGN KEY (plant_id) REFERENCES plants(plant_id)
);

CREATE TABLE technicians (
    tech_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(15),
    specialization VARCHAR(100)
);

CREATE TABLE maintenance_logs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    panel_id INT,
    inverter_id INT,
    tech_id INT NOT NULL,
    issue_description VARCHAR(255),
    date_reported DATE NOT NULL,
    date_resolved DATE,
    status ENUM('pending', 'in_progress', 'resolved') DEFAULT 'pending',
    FOREIGN KEY (panel_id) REFERENCES panels(panel_id),
    FOREIGN KEY (inverter_id) REFERENCES inverters(inverter_id),
    FOREIGN KEY (tech_id) REFERENCES technicians(tech_id)
);

CREATE TABLE generation_reading (
    reading_id INT AUTO_INCREMENT PRIMARY KEY,
    plant_id INT NOT NULL,
    reading_date DATE NOT NULL,
    units_generated_kwh DECIMAL(10,2),
    FOREIGN KEY (plant_id) REFERENCES plants(plant_id)
);

-- SAMPLE DATA
INSERT INTO plants (plant_name, location, capacity_kw, commissioned_date) VALUES
('SolarTech Plant 1', 'Nellore, AP', 500.00, '2021-06-15'),
('GreenEnergy Plant 2', 'Kurnool, AP', 750.00, '2022-03-20'),
('SunPower Plant 3', 'Tirupati, AP', 300.00, '2023-01-10');

INSERT INTO panels (plant_id, panel_type, install_date, status) VALUES
(1, 'Monocrystalline', '2021-06-15', 'active'),
(1, 'Polycrystalline', '2021-06-15', 'faulty'),
(2, 'Monocrystalline', '2022-03-20', 'active'),
(3, 'Thin Film', '2023-01-10', 'under_maintainance');

INSERT INTO inverters (plant_id, model, capacity_kw, status) VALUES
(1, 'SMA Sunny Boy 5.0', 5.00, 'active'),
(2, 'ABB PRO-33.0', 33.00, 'faulty'),
(3, 'Fronius Primo 8.2', 8.20, 'active');

INSERT INTO technicians (name, phone, specialization) VALUES
('Ravi Kumar', '9876543210', 'Panel Maintenance'),
('Suresh Babu', '9845123456', 'Inverter Repair'),
('Nagaraju', '9823456789', 'Electrical Systems');

INSERT INTO maintenance_logs (panel_id, inverter_id, tech_id, issue_description, date_reported, date_resolved, status) VALUES
(6, NULL, 1, 'Panel cracked, output reduced', '2024-01-10', '2024-01-15', 'resolved'),
(NULL, 2, 2, 'Inverter overheating issue', '2024-02-05', NULL, 'pending'),
(7, NULL, 3, 'Panel connection loose', '2024-03-12', '2024-03-14', 'resolved'),
(NULL, 1, 2, 'Inverter display not working', '2024-04-01', NULL, 'in_progress');

INSERT INTO generation_reading (plant_id, reading_date, units_generated_kwh) VALUES
(1, '2024-01-01', 1200.50),
(1, '2024-02-01', 1150.75),
(2, '2024-01-01', 1800.00),
(2, '2024-02-01', 1750.25),
(3, '2024-01-01', 900.00),
(3, '2024-02-01', 850.50);

-- ANALYTICAL QUERIES
-- Query 1: Plant wise total faults
SELECT p.plant_name, COUNT(m.log_id) AS total_faults
FROM plants p
INNER JOIN panels pa ON p.plant_id = pa.plant_id
INNER JOIN maintenance_logs m ON pa.panel_id = m.panel_id
GROUP BY p.plant_name
ORDER BY total_faults DESC;

-- Query 2: Technician wise resolved issues
SELECT t.name, COUNT(m.log_id) AS total_resolved
FROM technicians t
INNER JOIN maintenance_logs m ON t.tech_id = m.tech_id
WHERE m.status = 'resolved'
GROUP BY t.name
ORDER BY total_resolved DESC;

-- Query 3: Average resolution time per technician
SELECT t.name,
ROUND(AVG(DATEDIFF(m.date_resolved, m.date_reported)), 1) AS avg_days_to_resolve
FROM technicians t
INNER JOIN maintenance_logs m ON t.tech_id = m.tech_id
WHERE m.date_resolved IS NOT NULL
GROUP BY t.name;

-- Query 4: Pending issues list
SELECT m.log_id, t.name AS technician, m.issue_description, m.date_reported, m.status
FROM maintenance_logs m
INNER JOIN technicians t ON m.tech_id = t.tech_id
WHERE m.status IN ('pending', 'in_progress')
ORDER BY m.date_reported ASC;

-- Query 5: Monthly generation per plant
SELECT p.plant_name, gr.reading_date, gr.units_generated_kwh
FROM plants p
INNER JOIN generation_reading gr ON p.plant_id = gr.plant_id
ORDER BY p.plant_name, gr.reading_date;