CREATE TABLE employees (
    emp_id SERIAL PRIMARY KEY,
    emp_name VARCHAR(100),
    job_level INT,
    salary NUMERIC
);

INSERT INTO employees (emp_name, job_level, salary)
VALUES  ('Nhan Vien A', 1, 1000),
        ('Nhan Vien B', 2, 2000),
        ('Nhan Vien C', 3, 3000);

CREATE PROCEDURE adjust_salary(
    p_emp_id INT,
    OUT p_new_salary NUMERIC
)
    LANGUAGE plpgsql
AS $$
DECLARE
    v_current_salary NUMERIC;
    v_job_level INT;
    v_increase_rate NUMERIC;
BEGIN
    SELECT salary, job_level
    INTO v_current_salary, v_job_level
    FROM employees
    WHERE emp_id = p_emp_id;
    IF NOT FOUND THEN
        RAISE NOTICE 'Không tìm thấy nhân viên ID: %', p_emp_id;
        p_new_salary := 0;
        RETURN;
    END IF;
    IF v_job_level = 1 THEN
        v_increase_rate := 0.05;
    ELSIF v_job_level = 2 THEN
        v_increase_rate := 0.10;
    ELSIF v_job_level = 3 THEN
        v_increase_rate := 0.15;
    ELSE
        v_increase_rate := 0;
    END IF;
    p_new_salary := v_current_salary * (1 + v_increase_rate);
    UPDATE employees
    SET salary = p_new_salary
    WHERE emp_id = p_emp_id;
    RAISE NOTICE 'Đã cập nhật lương cho ID % (Level %): % -> %',
        p_emp_id, v_job_level, v_current_salary, p_new_salary;
END;
$$;

DO $$
    DECLARE
        v_result NUMERIC;
        v_test_id INT := 3;
    BEGIN
        CALL adjust_salary(v_test_id, v_result);
        RAISE NOTICE 'Kết quả trả về: Lương mới là %', v_result;
    END;
$$;

