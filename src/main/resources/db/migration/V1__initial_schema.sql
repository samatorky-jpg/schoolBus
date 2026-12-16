//src/main/resources/db/migration/V1__initial_schema.sql

-- Creating tables
CREATE TABLE schools (
    school_id BIGINT NOT NULL,
    school_name VARCHAR(100) NOT NULL
);

CREATE TABLE drivers (
    license_no BIGINT NOT NULL,
    driver_name VARCHAR(100) NOT NULL,
    birth_date DATE NOT NULL
);

CREATE TABLE routes (
    route_name VARCHAR(100) NOT NULL,
    distance NUMERIC(6,2) NOT NULL
);

CREATE TABLE buses (
    vin VARCHAR(17) NOT NULL,
    plate_letters VARCHAR(5) NOT NULL,
    plate_digits VARCHAR(5) NOT NULL,
    capacity SMALLINT NOT NULL,
    driver_license_no BIGINT,
    route_name VARCHAR(100),
    school_id BIGINT NOT NULL
);

CREATE TABLE stops (
    stop_id BIGINT NOT NULL,
    address VARCHAR(100) NOT NULL
);

CREATE TABLE students (
    student_id BIGINT NOT NULL,
    student_name VARCHAR(100) NOT NULL,
    bus_vin VARCHAR(17) NOT NULL,
    school_id BIGINT NOT NULL,
    stop_id BIGINT NOT NULL
);

CREATE TABLE streets (
    route_name VARCHAR(100) NOT NULL,
    street_name VARCHAR(100) NOT NULL
);

CREATE TABLE route_stops (
    route_name VARCHAR(100) NOT NULL,
    stop_id BIGINT NOT NULL,
    stop_order SMALLINT NOT NULL,
    arrival_time TIME NOT NULL
);

-- Primary keys
ALTER TABLE schools ADD CONSTRAINT school_pk PRIMARY KEY (school_id);
ALTER TABLE drivers ADD CONSTRAINT driver_pk PRIMARY KEY (license_no);
ALTER TABLE routes ADD CONSTRAINT route_pk PRIMARY KEY (route_name);
ALTER TABLE buses ADD CONSTRAINT bus_pk PRIMARY KEY (vin);
ALTER TABLE stops ADD CONSTRAINT stop_pk PRIMARY KEY (stop_id);
ALTER TABLE students ADD CONSTRAINT student_pk PRIMARY KEY (student_id);
ALTER TABLE streets ADD CONSTRAINT street_pk PRIMARY KEY (route_name, street_name);
ALTER TABLE route_stops ADD CONSTRAINT route_stop_pk PRIMARY KEY (route_name, stop_id);

-- Unique constraints
ALTER TABLE buses ADD CONSTRAINT bus_unique_plate UNIQUE (plate_letters, plate_digits);
ALTER TABLE buses ADD CONSTRAINT bus_unique_driver UNIQUE (driver_license_no);
ALTER TABLE route_stops ADD CONSTRAINT route_stop_unique_order UNIQUE (route_name, stop_order);

-- Check constraints
ALTER TABLE buses ADD CONSTRAINT bus_capacity CHECK (capacity >= 5);
ALTER TABLE routes ADD CONSTRAINT route_distance CHECK (distance > 0);
ALTER TABLE route_stops ADD CONSTRAINT route_stop_order CHECK (stop_order > 0);

-- Dynamic driver age check (21+ years) via trigger in PostgreSQL
CREATE OR REPLACE FUNCTION check_driver_age()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.birth_date > (CURRENT_DATE - INTERVAL '21 years') THEN
        RAISE EXCEPTION 'Driver must be at least 21 years old';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_driver_age
BEFORE INSERT OR UPDATE ON drivers
FOR EACH ROW
EXECUTE FUNCTION check_driver_age();

-- Foreign keys
ALTER TABLE buses
    ADD CONSTRAINT bus_driver_fk FOREIGN KEY (driver_license_no)
    REFERENCES drivers (license_no) ON DELETE SET NULL;

ALTER TABLE buses
    ADD CONSTRAINT bus_route_fk FOREIGN KEY (route_name)
    REFERENCES routes (route_name) ON DELETE SET NULL;

ALTER TABLE buses
    ADD CONSTRAINT bus_school_fk FOREIGN KEY (school_id)
    REFERENCES schools (school_id) ON DELETE CASCADE;

ALTER TABLE students
    ADD CONSTRAINT student_school_fk FOREIGN KEY (school_id)
    REFERENCES schools (school_id) ON DELETE CASCADE;

ALTER TABLE students
    ADD CONSTRAINT student_bus_fk FOREIGN KEY (bus_vin)
    REFERENCES buses (vin) ON DELETE RESTRICT;

ALTER TABLE students
    ADD CONSTRAINT student_stop_fk FOREIGN KEY (stop_id)
    REFERENCES stops (stop_id) ON DELETE RESTRICT;

ALTER TABLE streets
    ADD CONSTRAINT street_route_fk FOREIGN KEY (route_name)
    REFERENCES routes (route_name) ON DELETE CASCADE;

ALTER TABLE route_stops
    ADD CONSTRAINT route_stop_route_fk FOREIGN KEY (route_name)
    REFERENCES routes (route_name) ON DELETE CASCADE;

ALTER TABLE route_stops
    ADD CONSTRAINT route_stop_stop_fk FOREIGN KEY (stop_id)
    REFERENCES stops (stop_id) ON DELETE CASCADE;

