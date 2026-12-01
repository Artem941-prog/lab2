-- Лабораторная работа №2. Вариант 10
-- Самостоятельная демонстрационная база для PostgreSQL / pgAdmin 4.
-- Скрипт создаёт таблицы и пример данных, затем выполняет все 7 заданий.
-- ВНИМАНИЕ: повторный запуск заново создаёт демонстрационные таблицы и удаляет старые.

-- 0. Подготовка демонстрационных таблиц
DROP TABLE IF EXISTS public."MathDepartments";
DROP TABLE IF EXISTS public."Departments";
DROP TABLE IF EXISTS public."Faculties";

CREATE TABLE public."Faculties" (
    faculty_id SERIAL PRIMARY KEY,
    faculty_name VARCHAR(100) NOT NULL,
    foundation_date DATE NOT NULL,
    activity_type VARCHAR(150) NOT NULL,
    max_students INTEGER NOT NULL
);

CREATE TABLE public."Departments" (
    department_id SERIAL PRIMARY KEY,
    faculty_id INTEGER NOT NULL REFERENCES public."Faculties"(faculty_id),
    department_name VARCHAR(100) NOT NULL,
    head_of_department VARCHAR(100) NOT NULL,
    graduating_department BOOLEAN NOT NULL,
    website VARCHAR(150),
    phone VARCHAR(20)
);

INSERT INTO public."Faculties"
    (faculty_id, faculty_name, foundation_date, activity_type, max_students)
VALUES
    (1, 'Математический факультет', '1995-09-01', 'Математика и прикладные исследования', 800),
    (2, 'Физический факультет', '1980-09-01', 'Исследования в области физики', 600),
    (3, 'Факультет информатики', '2018-09-01', 'Информационные технологии', 700),
    (4, 'Инженерный факультет', '2000-09-01', 'Технические исследования', 500);

INSERT INTO public."Departments"
    (department_id, faculty_id, department_name, head_of_department,
     graduating_department, website, phone)
VALUES
    (1, 1, 'Кафедра высшей математики', 'Иванов И.И.', TRUE, 'https://math.example.ru', '+7-900-111-11-11'),
    (2, 1, 'Кафедра прикладной математики', 'Петров П.П.', TRUE, 'https://applied-math.example.ru', '+7-900-222-22-22'),
    (3, 1, 'Кафедра математического анализа', 'Сидоров С.С.', FALSE, 'https://analysis.example.ru', '+7-900-333-33-33'),
    (4, 1, 'Кафедра алгебры', 'Кузнецов А.А.', TRUE, NULL, '+7-900-444-44-44'),
    (5, 2, 'Кафедра общей физики', 'Смирнов Д.Д.', TRUE, 'https://physics.example.ru', '+7-900-555-55-55'),
    (6, 2, 'Кафедра теоретической физики', 'Волков В.В.', TRUE, 'https://theory.example.ru', NULL),
    (7, 3, 'Кафедра информатики', 'Попов П.П.', TRUE, 'https://cs.example.ru', '+7-900-777-77-77'),
    (8, 3, 'Кафедра информационных систем', 'Орлов О.О.', FALSE, 'https://is.example.ru', '+7-900-888-88-88'),
    (9, 4, 'Кафедра инженерных технологий', 'Фёдоров Ф.Ф.', TRUE, 'https://engineering.example.ru', '+7-900-999-99-99');

-- 1.Выбрать факультеты, основанные более 10 лет назад, деятельность которых связана с исследованиями в области физики
SELECT faculty_id, faculty_name, foundation_date, activity_type, max_students
FROM public."Faculties"
WHERE foundation_date < CURRENT_DATE - INTERVAL '10 years'
  AND activity_type ILIKE '%физик%';

-- 2.Выбрать кафедры,входящие в состав математического факультета, у которых есть веб-сайт
SELECT d.department_id, d.faculty_id, d.department_name,
       d.head_of_department, d.graduating_department, d.website, d.phone
FROM public."Departments" AS d
JOIN public."Faculties" AS f ON f.faculty_id = d.faculty_id
WHERE f.faculty_name = 'Математический факультет'
  AND d.website IS NOT NULL
  AND BTRIM(d.website) <> '';

-- 3. Создать таблицу,содержащую данные 2 запроса,является ли кафедра выпукаещей и номер телефона
CREATE TABLE public."MathDepartments" AS
SELECT d.department_id, d.faculty_id, d.department_name,
       d.head_of_department, d.website,
       d.graduating_department, d.phone
FROM public."Departments" AS d
JOIN public."Faculties" AS f ON f.faculty_id = d.faculty_id
WHERE f.faculty_name = 'Математический факультет'
  AND d.website IS NOT NULL
  AND BTRIM(d.website) <> '';

-- 4. Добавить в созданную таблицу кафедры, в названии которых входит слово «информатика»
INSERT INTO public."MathDepartments"
    (department_id, faculty_id, department_name, head_of_department,
     website, graduating_department, phone)
SELECT d.department_id, d.faculty_id, d.department_name,
       d.head_of_department, d.website,
       d.graduating_department, d.phone
FROM public."Departments" AS d
WHERE d.department_name ILIKE '%информатика%'
  AND NOT EXISTS (
      SELECT 1
      FROM public."MathDepartments" AS md
      WHERE md.department_id = d.department_id
  );

-- 5. В созданной таблице для всех кафедр с чётными номерами убрать отметку выпускающей кафедры
UPDATE public."MathDepartments"
SET graduating_department = FALSE
WHERE department_id % 2 = 0;

-- 6. Удалить из созданной таблицы все записи для кафедр,у которых отсутсвует  номер телефона
DELETE FROM public."MathDepartments"
WHERE phone IS NULL OR BTRIM(phone) = '';

-- Результат созданной и изменённой таблицы
SELECT *
FROM public."MathDepartments"
ORDER BY department_id;

-- 7. Посчитать сколько выпускающих кафедр находится на каждом факультете
SELECT f.faculty_id,
       f.faculty_name,
       COUNT(d.department_id) FILTER (WHERE d.graduating_department = TRUE)
           AS graduating_departments_count
FROM public."Faculties" AS f
LEFT JOIN public."Departments" AS d
       ON d.faculty_id = f.faculty_id
GROUP BY f.faculty_id, f.faculty_name
ORDER BY f.faculty_id;

-- Конец демонстрационной лабораторной работы №2, вариант 10.
