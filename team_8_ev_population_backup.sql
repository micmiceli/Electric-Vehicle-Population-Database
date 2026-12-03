DROP DATABASE IF EXISTS ev_population;
CREATE DATABASE ev_population;
USE ev_population;

-- Parents / lookups
CREATE TABLE IF NOT EXISTS manufacturer (
  manufacturer_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(64) NOT NULL,
  UNIQUE KEY uq_manufacturer_name (name)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ev_type (
  ev_type_id INT AUTO_INCREMENT PRIMARY KEY,
  ev_type_name VARCHAR(16) NOT NULL,
  UNIQUE KEY uq_ev_type_name (ev_type_name)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS cafv_program (
  cafv_id INT AUTO_INCREMENT PRIMARY KEY,
  eligibility_status VARCHAR(64) NOT NULL,
  UNIQUE KEY uq_cafv_status (eligibility_status)
) ENGINE=InnoDB;

-- Utility lookup (recommended in your progress feedback)
CREATE TABLE IF NOT EXISTS electric_utility (
  utility_id INT AUTO_INCREMENT PRIMARY KEY,
  utility_name VARCHAR(128) NOT NULL,
  UNIQUE KEY uq_utility_name (utility_name)
) ENGINE=InnoDB;

-- Drop children if re-running
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS registration;
DROP TABLE IF EXISTS vehicle;
DROP TABLE IF EXISTS location;
DROP TABLE IF EXISTS model;
SET FOREIGN_KEY_CHECKS = 1;

-- Children
CREATE TABLE model (
  model_id INT AUTO_INCREMENT PRIMARY KEY,
  manufacturer_id INT NOT NULL,
  model_name VARCHAR(64) NOT NULL,
  model_year INT NOT NULL,
  ev_type_id INT NOT NULL,
  electric_range INT NULL,
  base_msrp DECIMAL(10,2) NULL,
  CONSTRAINT chk_model_year CHECK (model_year BETWEEN 1990 AND 2100),
  CONSTRAINT fk_model_mfr FOREIGN KEY (manufacturer_id)
    REFERENCES manufacturer(manufacturer_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_model_type FOREIGN KEY (ev_type_id)
    REFERENCES ev_type(ev_type_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  UNIQUE KEY uq_model (manufacturer_id, model_name, model_year),
  KEY ix_model_mfr (manufacturer_id),
  KEY ix_model_type (ev_type_id)
) ENGINE=InnoDB;

CREATE TABLE location (
  location_id INT AUTO_INCREMENT PRIMARY KEY,
  county VARCHAR(64) NOT NULL,
  city VARCHAR(64) NOT NULL,
  state CHAR(2) NOT NULL,
  postal_code CHAR(5) NOT NULL,
  utility_id INT NULL,
  CONSTRAINT fk_location_utility FOREIGN KEY (utility_id)
    REFERENCES electric_utility(utility_id)
    ON UPDATE CASCADE ON DELETE SET NULL,
  KEY ix_location_utility (utility_id)
) ENGINE=InnoDB;

CREATE TABLE vehicle (
  vehicle_id INT AUTO_INCREMENT PRIMARY KEY,
  vin CHAR(17) NOT NULL,
  model_id INT NOT NULL,
  cafv_id INT NOT NULL,
  UNIQUE KEY uq_vehicle_vin (vin),
  CONSTRAINT fk_vehicle_model FOREIGN KEY (model_id)
    REFERENCES model(model_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_vehicle_cafv FOREIGN KEY (cafv_id)
    REFERENCES cafv_program(cafv_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  KEY ix_vehicle_model (model_id),
  KEY ix_vehicle_cafv (cafv_id)
) ENGINE=InnoDB;

-- Linking table: a vehicle can be registered in a location in a given year
CREATE TABLE registration (
  registration_id INT AUTO_INCREMENT PRIMARY KEY,
  vehicle_id INT NOT NULL,
  location_id INT NOT NULL,
  registration_year INT NOT NULL,
  CONSTRAINT chk_reg_year CHECK (registration_year BETWEEN 1990 AND 2100),
  CONSTRAINT fk_reg_vehicle FOREIGN KEY (vehicle_id)
    REFERENCES vehicle(vehicle_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_reg_location FOREIGN KEY (location_id)
    REFERENCES location(location_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  UNIQUE KEY uq_reg_vehicle_year (vehicle_id, registration_year),
  KEY ix_reg_vehicle (vehicle_id),
  KEY ix_reg_location (location_id)
) ENGINE=InnoDB;

-- Sample data (15+ rows per non-join table; 30+ rows in linking table)

INSERT INTO manufacturer (name) VALUES
('Tesla'),
('Nissan'),
('Chevrolet'),
('Ford'),
('Toyota'),
('Hyundai'),
('Kia'),
('BMW'),
('Volkswagen'),
('Volvo'),
('Rivian'),
('Lucid'),
('Mercedes-Benz'),
('Audi'),
('Porsche');

INSERT INTO ev_type (ev_type_name) VALUES
('BEV'),
('PHEV');

INSERT INTO cafv_program (eligibility_status) VALUES
('Clean Alternative Fuel Vehicle Eligible'),
('Not eligible due to low battery range'),
('Eligibility unknown');

INSERT INTO electric_utility (utility_name) VALUES
('Puget Sound Energy'),
('Seattle City Light'),
('Tacoma Power'),
('Snohomish PUD'),
('Avista'),
('Benton PUD'),
('Chelan County PUD'),
('Clark Public Utilities'),
('Cowlitz PUD'),
('Klickitat PUD'),
('Grant County PUD'),
('Peninsula Light'),
('OPALCO'),
('Pacific Power'),
('Skagit PUD');

INSERT INTO model (manufacturer_id, model_name, model_year, ev_type_id, electric_range, base_msrp) VALUES
(1, 'Model 3', 2022, 1, 272, 42990.0),
(1, 'Model Y', 2023, 1, 330, 47990.0),
(2, 'Leaf', 2021, 1, 149, 31990.0),
(3, 'Bolt EV', 2020, 1, 259, 36990.0),
(4, 'Mustang Mach-E', 2022, 1, 300, 45995.0),
(5, 'Prius Prime', 2021, 2, 25, 28995.0),
(6, 'Ioniq 5', 2023, 1, 303, 41950.0),
(7, 'EV6', 2022, 1, 310, 43995.0),
(8, 'i4', 2023, 1, 301, 52995.0),
(9, 'ID.4', 2022, 1, 275, 39995.0),
(10, 'XC40 Recharge', 2022, 1, 223, 53900.0),
(11, 'R1T', 2023, 1, 314, 73900.0),
(12, 'Air', 2023, 1, 410, 79900.0),
(14, 'Q5 TFSI e', 2021, 2, 23, 53900.0),
(15, 'Taycan', 2022, 1, 225, 88900.0);

INSERT INTO location (county, city, state, postal_code, utility_id) VALUES
('King','Seattle','WA','98101',2),
('King','Bellevue','WA','98004',1),
('Snohomish','Everett','WA','98201',4),
('Pierce','Tacoma','WA','98402',3),
('Spokane','Spokane','WA','99201',5),
('Clark','Vancouver','WA','98660',8),
('Whatcom','Bellingham','WA','98225',1),
('Yakima','Yakima','WA','98901',14),
('Thurston','Olympia','WA','98501',1),
('Kitsap','Bremerton','WA','98310',1),
('Benton','Kennewick','WA','99336',6),
('Chelan','Wenatchee','WA','98801',7),
('Grant','Moses Lake','WA','98837',11),
('Skagit','Mount Vernon','WA','98273',15),
('San Juan','Friday Harbor','WA','98250',13);

INSERT INTO vehicle (vin, model_id, cafv_id) VALUES
('1HGCM82633A000001', 1, 1),
('1HGCM82633A000002', 2, 2),
('1HGCM82633A000003', 3, 3),
('1HGCM82633A000004', 4, 1),
('1HGCM82633A000005', 5, 2),
('1HGCM82633A000006', 6, 3),
('1HGCM82633A000007', 7, 1),
('1HGCM82633A000008', 8, 2),
('1HGCM82633A000009', 9, 3),
('1HGCM82633A000010', 10, 1),
('1HGCM82633A000011', 11, 2),
('1HGCM82633A000012', 12, 3),
('1HGCM82633A000013', 13, 1),
('1HGCM82633A000014', 14, 2),
('1HGCM82633A000015', 15, 3);

INSERT INTO registration (vehicle_id, location_id, registration_year) VALUES
(1, 1, 2021),
(1, 6, 2023),
(2, 2, 2022),
(2, 7, 2024),
(3, 3, 2023),
(3, 8, 2020),
(4, 4, 2024),
(4, 9, 2021),
(5, 5, 2020),
(5, 10, 2022),
(6, 6, 2021),
(6, 11, 2023),
(7, 7, 2022),
(7, 12, 2024),
(8, 8, 2023),
(8, 13, 2020),
(9, 9, 2024),
(9, 14, 2021),
(10, 10, 2020),
(10, 15, 2022),
(11, 11, 2021),
(11, 1, 2023),
(12, 12, 2022),
(12, 2, 2024),
(13, 13, 2023),
(13, 3, 2020),
(14, 14, 2024),
(14, 4, 2021),
(15, 15, 2020),
(15, 5, 2022);


-- Views (at least five). These are your graded sample READ/SELECT queries.

-- View 1: Registrations by county and year (JOIN + FILTER + AGGREGATION + uses linking table)
CREATE OR REPLACE VIEW vw_registrations_by_county_year AS
SELECT
  l.county,
  r.registration_year,
  COUNT(*) AS registrations
FROM registration r
JOIN location l ON r.location_id = l.location_id
JOIN vehicle v ON r.vehicle_id = v.vehicle_id
JOIN model mo ON v.model_id = mo.model_id
JOIN manufacturer mf ON mo.manufacturer_id = mf.manufacturer_id
WHERE r.registration_year >= 2020
GROUP BY l.county, r.registration_year;

-- View 2: Average electric range by manufacturer (JOIN + AGGREGATION + HAVING filter)
CREATE OR REPLACE VIEW vw_avg_range_by_manufacturer AS
SELECT
  mf.name AS manufacturer,
  AVG(mo.electric_range) AS avg_electric_range
FROM model mo
JOIN manufacturer mf ON mo.manufacturer_id = mf.manufacturer_id
WHERE mo.electric_range IS NOT NULL
GROUP BY mf.name
HAVING AVG(mo.electric_range) > 100;

-- View 3: CAFV-eligible registrations by county (JOIN + FILTER + linking table)
CREATE OR REPLACE VIEW vw_cafv_eligible_by_county AS
SELECT
  l.county,
  COUNT(*) AS cafv_eligible_registrations
FROM registration r
JOIN location l ON r.location_id = l.location_id
JOIN vehicle v ON r.vehicle_id = v.vehicle_id
JOIN cafv_program c ON v.cafv_id = c.cafv_id
WHERE c.eligibility_status LIKE 'Clean Alternative Fuel Vehicle Eligible%'
GROUP BY l.county;

-- View 4: Registration counts by model (JOIN + FILTER + AGGREGATION + linking table)
CREATE OR REPLACE VIEW vw_model_registration_counts_2022plus AS
SELECT
  mf.name AS manufacturer,
  mo.model_name,
  mo.model_year,
  COUNT(*) AS registrations
FROM registration r
JOIN vehicle v ON r.vehicle_id = v.vehicle_id
JOIN model mo ON v.model_id = mo.model_id
JOIN manufacturer mf ON mo.manufacturer_id = mf.manufacturer_id
WHERE mo.model_year >= 2022
GROUP BY mf.name, mo.model_name, mo.model_year;

-- View 5: Vehicles whose model range is above the overall average (SUBQUERY + JOIN)
CREATE OR REPLACE VIEW vw_models_above_avg_range AS
SELECT
  mf.name AS manufacturer,
  mo.model_name,
  mo.model_year,
  mo.electric_range
FROM model mo
JOIN manufacturer mf ON mo.manufacturer_id = mf.manufacturer_id
WHERE mo.electric_range IS NOT NULL
  AND mo.electric_range > (
    SELECT AVG(m2.electric_range)
    FROM model m2
    WHERE m2.electric_range IS NOT NULL
  );
