
ALTER TABLE drivers ADD COLUMN IF NOT EXISTS phone_number VARCHAR(20);


CREATE INDEX IF NOT EXISTS idx_students_bus_vin ON students (bus_vin);
CREATE INDEX IF NOT EXISTS idx_students_stop_id ON students (stop_id);
CREATE INDEX IF NOT EXISTS idx_students_school_id ON students (school_id);
CREATE INDEX IF NOT EXISTS idx_buses_school_id ON buses (school_id);
CREATE INDEX IF NOT EXISTS idx_buses_route_name ON buses (route_name);
CREATE INDEX IF NOT EXISTS idx_route_stops_route_order ON route_stops (route_name, stop_order, arrival_time);


CREATE OR REPLACE VIEW v_student_transport_details AS
SELECT
    st.student_id,
    st.student_name,
    sc.school_name,
    b.vin AS bus_vin,
    b.plate_letters,
    b.plate_digits,
    r.route_name,
    s.address AS stop_address,
    rs.stop_order,
    rs.arrival_time
FROM students st
JOIN schools sc ON st.school_id = sc.school_id
JOIN buses b ON st.bus_vin = b.vin
LEFT JOIN routes r ON b.route_name = r.route_name
JOIN stops s ON st.stop_id = s.stop_id
LEFT JOIN route_stops rs ON b.route_name = rs.route_name AND st.stop_id = rs.stop_id;


CREATE MATERIALIZED VIEW IF NOT EXISTS mv_bus_utilization AS
SELECT
    b.vin,
    b.school_id,
    b.route_name,
    b.capacity,
    COUNT(st.student_id) AS assigned_students,
    (b.capacity - COUNT(st.student_id)) AS vacancies
FROM buses b
LEFT JOIN students st ON b.vin = st.bus_vin
GROUP BY b.vin, b.school_id, b.route_name, b.capacity;

-- Function: Return available vacancies for a given bus VIN
CREATE OR REPLACE FUNCTION fn_bus_vacancies(p_bus_vin VARCHAR)
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_capacity SMALLINT;
    v_assigned INTEGER;
BEGIN
    SELECT capacity INTO v_capacity
    FROM buses
    WHERE vin = p_bus_vin;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Bus with VIN % not found', p_bus_vin;
    END IF;

    SELECT COUNT(*) INTO v_assigned
    FROM students
    WHERE bus_vin = p_bus_vin;

    RETURN v_capacity - v_assigned;
END;
$$;

-- Stored Procedure: Reassign a student's bus and boarding stop
CREATE OR REPLACE PROCEDURE sp_reassign_student_transport(
    p_student_id BIGINT,
    p_new_bus_vin VARCHAR,
    p_new_stop_id BIGINT
)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE students
    SET bus_vin = p_new_bus_vin,
        stop_id = p_new_stop_id
    WHERE student_id = p_student_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Student with ID % not found', p_student_id;
    END IF;
END;
$$;
