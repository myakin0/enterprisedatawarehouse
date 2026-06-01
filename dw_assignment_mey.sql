# remove # to drop and reset database
#DROP DATABASE maritime_shipping;
CREATE DATABASE IF NOT EXISTS maritime_shipping;
USE maritime_shipping;

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    company_name VARCHAR(100) NOT NULL,
    contact_person VARCHAR(100) NOT NULL,
    country VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE
);

CREATE TABLE ports (
    port_id INT AUTO_INCREMENT PRIMARY KEY,
    port_name VARCHAR(100) NOT NULL,
    country VARCHAR(100) NOT NULL,
    port_code VARCHAR(10) NOT NULL UNIQUE,
    city VARCHAR(100) NOT NULL
);

CREATE TABLE vessels (
    vessel_id INT AUTO_INCREMENT PRIMARY KEY,
    vessel_name VARCHAR(100) NOT NULL,
    imo_number VARCHAR(20) NOT NULL UNIQUE,
    capacity_teu INT NOT NULL,
    flag_country VARCHAR(100) NOT NULL
);

CREATE TABLE voyages (
    voyage_id INT AUTO_INCREMENT PRIMARY KEY,
    vessel_id INT NOT NULL,
    departure_port_id INT NOT NULL,
    arrival_port_id INT NOT NULL,
    departure_date DATE NOT NULL,
    arrival_date DATE NOT NULL,
    status VARCHAR(50) NOT NULL DEFAULT 'Scheduled',

    CONSTRAINT fk_voyages_vessel
        FOREIGN KEY (vessel_id)
        REFERENCES vessels(vessel_id),

    CONSTRAINT fk_voyages_departure_port
        FOREIGN KEY (departure_port_id)
        REFERENCES ports(port_id),

    CONSTRAINT fk_voyages_arrival_port
        FOREIGN KEY (arrival_port_id)
        REFERENCES ports(port_id)
);

CREATE TABLE containers (
    container_id INT AUTO_INCREMENT PRIMARY KEY,
    container_number VARCHAR(20) NOT NULL UNIQUE,
    container_type VARCHAR(50) NOT NULL,
    max_weight DECIMAL(10,2) NOT NULL,
    status VARCHAR(50) NOT NULL
);

CREATE TABLE bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    voyage_id INT NOT NULL,
    booking_date DATE NOT NULL,
    total_weight DECIMAL(10,2) NOT NULL,

    CONSTRAINT fk_bookings_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id),

    CONSTRAINT fk_bookings_voyage
        FOREIGN KEY (voyage_id)
        REFERENCES voyages(voyage_id)
);

CREATE TABLE booking_containers (
    booking_container_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL,
    container_id INT NOT NULL,
    cargo_type VARCHAR(100) NOT NULL,
    cargo_weight DECIMAL(10,2) NOT NULL,

    CONSTRAINT fk_booking_containers_booking
        FOREIGN KEY (booking_id)
        REFERENCES bookings(booking_id),

    CONSTRAINT fk_booking_containers_container
        FOREIGN KEY (container_id)
        REFERENCES containers(container_id)
);

CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL UNIQUE,
    amount DECIMAL(10,2) NOT NULL,
    payment_date DATE NOT NULL,
    payment_status VARCHAR(50) NOT NULL,

    CONSTRAINT fk_payments_booking
        FOREIGN KEY (booking_id)
        REFERENCES bookings(booking_id)
);

INSERT INTO customers (company_name, contact_person, country, email)
VALUES
('Baltic Trade Ltd', 'Anna Müller', 'Germany', 'anna.mueller@baltictrade.com'),
('NordSea Logistics', 'Erik Hansen', 'Denmark', 'erik.hansen@nordsea.com'),
('EuroMarine Foods', 'Sofia Rossi', 'Italy', 'sofia.rossi@euromarine.com'),
('Tallinn Export Group', 'Marko Tamm', 'Estonia', 'marko.tamm@tallinnexport.ee'),
('Scandinavian Cargo', 'Lars Johansson', 'Sweden', 'lars@scandcargo.se');

INSERT INTO ports (port_name, country, port_code, city)
VALUES
('Port of Hamburg', 'Germany', 'DEHAM', 'Hamburg'),
('Port of Helsinki', 'Finland', 'FIHEL', 'Helsinki'),
('Port of Tallinn', 'Estonia', 'EETLL', 'Tallinn'),
('Port of Rotterdam', 'Netherlands', 'NLRTM', 'Rotterdam');

INSERT INTO vessels (vessel_name, imo_number, capacity_teu, flag_country)
VALUES
('MV Baltic Star', 'IMO9123456', 1800, 'Germany'),
('MV Nordic Trader', 'IMO9234567', 2400, 'Denmark'),
('MV Euro Carrier', 'IMO9345678', 3200, 'Netherlands'),
('MV Atlantic Pioneer', 'IMO9456789', 2800, 'Norway'),
('MV Ocean Horizon', 'IMO9567890', 3500, 'United Kingdom');

INSERT INTO voyages (vessel_id, departure_port_id, arrival_port_id, departure_date, arrival_date, status)
VALUES
(1, 1, 2, '2026-05-01', '2026-05-03', 'Completed'),
(2, 2, 3, '2026-05-04', '2026-05-05', 'Completed'),
(3, 4, 1, '2026-05-07', '2026-05-09', 'Completed'),
(1, 3, 4, '2026-05-10', '2026-05-12', 'Scheduled'),
(2, 1, 4, '2026-05-15', '2026-05-17', 'Scheduled');

INSERT INTO containers (container_number, container_type, max_weight, status)
VALUES
('MSCU100001', 'Dry 20ft', 24000.00, 'Loaded'),
('MSCU100002', 'Dry 40ft', 30000.00, 'Available'),
('MSCU100003', 'Reefer 40ft', 28000.00, 'Loaded'),
('MSCU100004', 'Tank 20ft', 26000.00, 'Available'),
('MSCU100005', 'Open Top 40ft', 30000.00, 'Loaded');

INSERT INTO bookings (customer_id, voyage_id, booking_date, total_weight)
VALUES
(1, 1, '2026-04-20', 18000.00),
(2, 2, '2026-04-22', 22000.00),
(3, 3, '2026-04-25', 26000.00),
(4, 4, '2026-04-28', 15000.00),
(1, 5, '2026-04-30', 21000.00);

INSERT INTO booking_containers (booking_id, container_id, cargo_type, cargo_weight)
VALUES
(1, 1, 'Machinery Parts', 18000.00),
(2, 2, 'Electronics', 22000.00),
(3, 3, 'Frozen Food', 26000.00),
(4, 5, 'Timber', 15000.00),
(5, 4, 'Chemicals', 21000.00);

INSERT INTO payments (booking_id, amount, payment_date, payment_status)
VALUES
(1, 4200.00, '2026-04-21', 'Paid'),
(2, 5100.00, '2026-04-23', 'Paid'),
(3, 6200.00, '2026-04-26', 'Paid'),
(4, 3900.00, '2026-04-29', 'Pending'),
(5, 4800.00, '2026-05-01', 'Pending');

CREATE VIEW customer_booking_summary AS
SELECT
    c.customer_id,
    c.company_name,
    COUNT(b.booking_id) AS total_bookings,
    COALESCE(SUM(b.total_weight), 0) AS total_cargo_weight
FROM customers c
LEFT JOIN bookings b
    ON c.customer_id = b.customer_id
GROUP BY
    c.customer_id,
    c.company_name;
    
CREATE VIEW vessel_performance_summary AS
SELECT
    v.vessel_id,
    v.vessel_name,
    COUNT(DISTINCT vo.voyage_id) AS total_voyages,
    COUNT(b.booking_id) AS total_bookings
FROM vessels v
LEFT JOIN voyages vo
    ON v.vessel_id = vo.vessel_id
LEFT JOIN bookings b
    ON vo.voyage_id = b.voyage_id
GROUP BY
    v.vessel_id,
    v.vessel_name;
    
SELECT * FROM customer_booking_summary;
SELECT * FROM vessel_performance_summary;

#query 1
SELECT
    c.company_name,
    COUNT(b.booking_id) AS total_bookings,
    SUM(b.total_weight) AS total_cargo_weight
FROM customers c
JOIN bookings b
    ON c.customer_id = b.customer_id
GROUP BY
    c.company_name
ORDER BY
    total_cargo_weight DESC;
    
    #improvement code for the query 1
    CREATE INDEX idx_bookings_customer
ON bookings(customer_id);

#query 2
SELECT
    c.company_name,
    COALESCE(SUM(b.total_weight), 0) AS total_cargo_weight,
    CASE
        WHEN COALESCE(SUM(b.total_weight), 0) >= 30000 THEN 'High Volume Customer'
        WHEN COALESCE(SUM(b.total_weight), 0) >= 15000 THEN 'Medium Volume Customer'
        ELSE 'Low Volume Customer'
    END AS customer_category
FROM customers c
LEFT JOIN bookings b
    ON c.customer_id = b.customer_id
GROUP BY
    c.company_name
ORDER BY
    total_cargo_weight DESC;
    
    
#query 3
SELECT
    v.vessel_name,
    SUM(b.total_weight) AS total_cargo_weight,
    RANK() OVER (
        ORDER BY SUM(b.total_weight) DESC
    ) AS vessel_rank
FROM vessels v
JOIN voyages vo
    ON v.vessel_id = vo.vessel_id
JOIN bookings b
    ON vo.voyage_id = b.voyage_id
GROUP BY
    v.vessel_name;