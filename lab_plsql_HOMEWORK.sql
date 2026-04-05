1. napisz procedurę, której zadaniem będzie wstawianie danych nowego pracownika do tabeli EMPLOYEES
   Procedura ma przyjmować następujące parametry
   p_last_name - nazwisko
   p_first_name - imię
   p_job_id     - stanowisko pracy
   p_department_id - numer departamentu
   
   procedura, przed wstawianiem pow. danych ma 
   - ustalać datę zatrudnienia na bieżącą datę systemową
   - ustalać pensję pracownika na najniższą pensję na danym stanowisku w całej firmie
   - ustalać id przełożonego danego pracownika - powinien być nim kierownik danego departamentu (kol. manager_id w tabeli DEPARTMENTS)
   - jeśli stanowisko danego pracownika to SA_REP, to jego commission_pct oraz bonus powinny być również ustalane na najniższe wartości w stosownych kolumnach w całej tabeli EMPLOYEES
   - jeśli stanowisko pracy owego pracownika to SA_MAN, to procedura nie powinna wstawiać wiersza, a zamiast tego winna generować wyjątek zdefiniowany przez programistę TOO_MANY_SA_MANAGERS
   - wartość dla kolumny EMAIL powinna być konstruowana wg schemau pierwszaliteraimienia||nazwisko skonwertowana do dużych liter
   - numer pracowniczy na maksymalną wartość employee_id + 1
   

create or replace procedure add_employee (
    p_last_name       varchar2,
    p_first_name      varchar2,
    p_job_id          varchar2,
    p_department_id   number
)
is
    v_employee_id     employees.employee_id%type;
    v_hire_date       date := sysdate;
    v_salary          employees.salary%type;
    v_manager_id      departments.manager_id%type;
    v_email           varchar2(100);
    v_commission_pct  employees.commission_pct%type;
    v_bonus           employees.bonus%type;

    too_many_sa_managers exception;

begin
    if p_job_id = 'SA_MAN' then
        raise too_many_sa_managers;
    end if;

    select max(employee_id)+1 into v_employee_id from employees;
    select min(salary) into v_salary from employees where job_id = p_job_id;
    select manager_id into v_manager_id from departments where department_id = p_department_id;
    v_email := upper(substr(p_first_name,1,1) || p_last_name);

    if p_job_id = 'SA_REP' then
        select min(commission_pct), min(bonus)
        into v_commission_pct, v_bonus
        from employees
        where job_id = 'SA_REP';
    end if;

    insert into employees (
        employee_id, last_name, first_name, job_id, department_id,
        hire_date, salary, manager_id, email, commission_pct, bonus
    )
    values (
        v_employee_id, p_last_name, p_first_name, p_job_id, p_department_id,
        v_hire_date, v_salary, v_manager_id, v_email, v_commission_pct, v_bonus
    );
end;

     
2. napisz funkcję, której zadaniem będzie zwrócenie miejsca pracownika na liście rankingowej najlepiej zarabiających
   funkcja ma przyjmować 1 parametr: p_employee_id

create or replace function get_salary_rank (p_employee_id number)
return number
is
    v_rank     number;
    v_counter  number;

    cursor c_emp is
        select employee_id from employees order by salary desc;

begin
    v_rank := 0;
    v_counter := 0;

    for r in c_emp loop
        v_counter := v_counter + 1;
        if r.employee_id = p_employee_id then
            v_rank := v_counter;
        end if;
    end loop;

    return v_rank;
end;

