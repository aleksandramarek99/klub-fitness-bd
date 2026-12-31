SELECT 'Tabele' AS element, COUNT(*) AS liczba
FROM user_tables
UNION ALL
SELECT 'PRIMARY KEY', COUNT(*)
FROM user_constraints
WHERE constraint_type = 'P'
UNION ALL
SELECT 'FOREIGN KEY', COUNT(*)
FROM user_constraints
WHERE constraint_type = 'R'
UNION ALL
SELECT 'UNIQUE', COUNT(*)
FROM user_constraints
WHERE constraint_type = 'U'
UNION ALL
SELECT 'CHECK', COUNT(*)
FROM user_constraints
WHERE constraint_type = 'C'
AND constraint_name LIKE '%\_CK' ESCAPE '\'
UNION ALL
SELECT 'IDENTITY', COUNT(*)
FROM user_tab_identity_cols
UNION ALL
SELECT 'Wylaczone ograniczenia', COUNT(*)
FROM user_constraints
WHERE status = 'DISABLED'
UNION ALL
SELECT 'Niezweryfikowane ograniczenia', COUNT(*)
FROM user_constraints
WHERE validated = 'NOT VALIDATED';



SELECT index_type, uniqueness, status,
       COUNT(*) AS liczba_indeksow
FROM user_indexes
GROUP BY index_type, uniqueness, status
ORDER BY uniqueness;











