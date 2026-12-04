-- Integrity tests, concurrent reliance temporal, decisive: what the checks of attributes say when a positor holds a single
-- assertion at a time, positive or negative, and the model has entity integrity.
--
-- The checks of snowflake-tests/decisive-crt.sql, with the same rows and expectations, written for StarRocks. Runs against
-- golden/starrocks-distinct-crt/_full.sql on an empty server, where an actor's name (AC_NAM) and a stage's average (ST_AVG)
-- may not be restated; starrocks-tests/run.sh does both, in one session. What counts is the number of assertions that a
-- positor has at a time, whatever their reliabilities are: a reliability above zero asserts, one below denies, and zero is
-- neither. The checks are the views ic_<attribute>. ViolationKey is JSON as text, read with get_json_string(). A check is a
-- row of PASS or FAIL, the test and what was found.

-- d01 nothing is wrong with a history of values, nor with a correction that withdraws what it corrects at its own positing time
INSERT INTO attributes.`AC_NAM_Actor_Name_Posit` (`AC_NAM_ID`, `AC_NAM_AC_ID`, `AC_NAM_Actor_Name`, `AC_NAM_ChangedAt`) VALUES
    (101, 901, 'A', '2020-01-01'), (102, 901, 'B', '2021-01-01'), (103, 901, 'B2', '2021-01-01');
INSERT INTO attributes.`AC_NAM_Actor_Name_Annex` (`AC_NAM_ID`, `AC_NAM_PositedAt`, `AC_NAM_Positor`, `AC_NAM_Reliability`, `Metadata_AC_NAM`) VALUES
    (101, '2020-01-01', 1, 1, 0), (102, '2021-01-01', 1, 1, 0), (102, '2022-01-01', 1, 0, 0), (103, '2022-01-01', 1, 1, 0);
SELECT IF(n = 0, 'PASS', 'FAIL'), 'd01 a history and a correction break nothing', concat(n, ' violations, expected none')
FROM (SELECT count(*) AS n FROM attributes.`ic_AC_NAM_Actor_Name` WHERE CAST(get_json_string(`ViolationKey`, '$.AC_NAM_AC_ID') AS INT) = 901) x;

-- d02 two assertions of one positor for the same actor and time are too many when it is decisive, whatever their weights:
--     the violation is where the second begins, and it counts them
INSERT INTO attributes.`AC_NAM_Actor_Name_Posit` (`AC_NAM_ID`, `AC_NAM_AC_ID`, `AC_NAM_Actor_Name`, `AC_NAM_ChangedAt`) VALUES
    (104, 902, 'X', '2020-01-01'), (105, 902, 'Y', '2020-01-01');
INSERT INTO attributes.`AC_NAM_Actor_Name_Annex` (`AC_NAM_ID`, `AC_NAM_PositedAt`, `AC_NAM_Positor`, `AC_NAM_Reliability`, `Metadata_AC_NAM`) VALUES
    (104, '2020-01-01', 1, 0.10, 0), (105, '2020-02-01', 1, 0.10, 0);
SELECT IF(n = 1 AND occurrences = 2 AND at = '2020-02-01', 'PASS', 'FAIL'), 'd02 two assertions are too many, even of 0.10',
    concat(n, ' violations of ', COALESCE(CAST(occurrences AS VARCHAR), 'none'), ' at ', COALESCE(at, 'never'), ', expected one of 2 at 2020-02-01')
FROM (
    SELECT count(*) AS n, max(`Occurrences`) AS occurrences, max(left(get_json_string(`ViolationKey`, '$.AC_NAM_PositedAt'), 10)) AS at
    FROM attributes.`ic_AC_NAM_Actor_Name`
    WHERE CAST(get_json_string(`ViolationKey`, '$.AC_NAM_AC_ID') AS INT) = 902 AND `Violation` = 'more than one assertion at a time'
) x;

-- d03 a denial is an assertion as well, and a reliability of zero is none
INSERT INTO attributes.`AC_NAM_Actor_Name_Posit` (`AC_NAM_ID`, `AC_NAM_AC_ID`, `AC_NAM_Actor_Name`, `AC_NAM_ChangedAt`) VALUES
    (106, 903, 'P', '2020-01-01'), (107, 903, 'Q', '2020-01-01'),
    (108, 904, 'R', '2020-01-01'), (109, 904, 'S', '2020-01-01');
INSERT INTO attributes.`AC_NAM_Actor_Name_Annex` (`AC_NAM_ID`, `AC_NAM_PositedAt`, `AC_NAM_Positor`, `AC_NAM_Reliability`, `Metadata_AC_NAM`) VALUES
    (106, '2020-01-01', 1, 1, 0), (107, '2020-01-01', 1, -0.50, 0),
    (108, '2020-01-01', 1, 1, 0), (109, '2020-01-01', 1, 0, 0);
SELECT IF(denial = 1 AND zero = 0, 'PASS', 'FAIL'), 'd03 an assertion and a denial are two, an assertion and a zero are one',
    concat(denial, ' for the denial, ', zero, ' for the zero, expected 1 and 0')
FROM (
    SELECT COALESCE(sum(IF(CAST(get_json_string(`ViolationKey`, '$.AC_NAM_AC_ID') AS INT) = 903, 1, 0)), 0) AS denial,
        COALESCE(sum(IF(CAST(get_json_string(`ViolationKey`, '$.AC_NAM_AC_ID') AS INT) = 904, 1, 0)), 0) AS zero
    FROM attributes.`ic_AC_NAM_Actor_Name` WHERE `Violation` = 'more than one assertion at a time'
) x;

-- d04 two positors do not count against each other
INSERT INTO attributes.`AC_NAM_Actor_Name_Posit` (`AC_NAM_ID`, `AC_NAM_AC_ID`, `AC_NAM_Actor_Name`, `AC_NAM_ChangedAt`) VALUES
    (110, 905, 'M', '2020-01-01'), (111, 905, 'N', '2020-01-01');
INSERT INTO attributes.`AC_NAM_Actor_Name_Annex` (`AC_NAM_ID`, `AC_NAM_PositedAt`, `AC_NAM_Positor`, `AC_NAM_Reliability`, `Metadata_AC_NAM`) VALUES
    (110, '2020-01-01', 1, 1, 0), (111, '2020-01-01', 2, 1, 0);
SELECT IF(n = 0, 'PASS', 'FAIL'), 'd04 two positors may disagree', concat(n, ' violations, expected none')
FROM (SELECT count(*) AS n FROM attributes.`ic_AC_NAM_Actor_Name` WHERE CAST(get_json_string(`ViolationKey`, '$.AC_NAM_AC_ID') AS INT) = 905) x;

-- d05 entity integrity: two posits of the same actor, changing time, positing time, positor and assertion are a temporal
--     duplicate, which the assembled view of SQL Server has a unique key against
INSERT INTO attributes.`AC_NAM_Actor_Name_Posit` (`AC_NAM_ID`, `AC_NAM_AC_ID`, `AC_NAM_Actor_Name`, `AC_NAM_ChangedAt`) VALUES
    (112, 906, 'T', '2020-01-01'), (113, 906, 'U', '2020-01-01');
INSERT INTO attributes.`AC_NAM_Actor_Name_Annex` (`AC_NAM_ID`, `AC_NAM_PositedAt`, `AC_NAM_Positor`, `AC_NAM_Reliability`, `Metadata_AC_NAM`) VALUES
    (112, '2020-01-01', 1, 1, 0), (113, '2020-01-01', 1, 1, 0);
SELECT IF(n = 1 AND occurrences = 2, 'PASS', 'FAIL'), 'd05 a temporal duplicate is reported', concat(n, ' violations of ', COALESCE(CAST(occurrences AS VARCHAR), 'none'), ', expected one of 2')
FROM (SELECT count(*) AS n, max(`Occurrences`) AS occurrences FROM attributes.`ic_AC_NAM_Actor_Name`
    WHERE CAST(get_json_string(`ViolationKey`, '$.AC_NAM_AC_ID') AS INT) = 906 AND `Violation` = 'temporal duplicate') x;
SELECT IF(n = 1, 'PASS', 'FAIL'), 'd05 and they are two assertions at once', concat(n, ' violations, expected 1')
FROM (SELECT count(*) AS n FROM attributes.`ic_AC_NAM_Actor_Name`
    WHERE CAST(get_json_string(`ViolationKey`, '$.AC_NAM_AC_ID') AS INT) = 906 AND `Violation` = 'more than one assertion at a time') x;

-- d06 a value that a positor asserts again at a later changing time is a restatement, and it is gone when that assertion is
--     withdrawn
INSERT INTO attributes.`AC_NAM_Actor_Name_Posit` (`AC_NAM_ID`, `AC_NAM_AC_ID`, `AC_NAM_Actor_Name`, `AC_NAM_ChangedAt`) VALUES
    (114, 907, 'V', '2020-01-01'), (115, 907, 'V', '2021-01-01');
INSERT INTO attributes.`AC_NAM_Actor_Name_Annex` (`AC_NAM_ID`, `AC_NAM_PositedAt`, `AC_NAM_Positor`, `AC_NAM_Reliability`, `Metadata_AC_NAM`) VALUES
    (114, '2020-01-01', 1, 1, 0), (115, '2021-06-01', 1, 1, 0);
SELECT IF(n = 1, 'PASS', 'FAIL'), 'd06 a restatement is reported', concat(n, ' violations, expected 1')
FROM (SELECT count(*) AS n FROM attributes.`ic_AC_NAM_Actor_Name` WHERE CAST(get_json_string(`ViolationKey`, '$.AC_NAM_AC_ID') AS INT) = 907 AND `Violation` = 'restatement') x;
INSERT INTO attributes.`AC_NAM_Actor_Name_Annex` (`AC_NAM_ID`, `AC_NAM_PositedAt`, `AC_NAM_Positor`, `AC_NAM_Reliability`, `Metadata_AC_NAM`) VALUES (115, '2021-07-01', 1, 0, 0);
SELECT IF(n = 0, 'PASS', 'FAIL'), 'd06 a withdrawn restatement is not one', concat(n, ' violations, expected none')
FROM (SELECT count(*) AS n FROM attributes.`ic_AC_NAM_Actor_Name` WHERE CAST(get_json_string(`ViolationKey`, '$.AC_NAM_AC_ID') AS INT) = 907 AND `Violation` = 'restatement') x;

-- d07 a knotted attribute that may not be restated is checked on the value of its knot
INSERT INTO knots.`UTL_Utilization` (`UTL_ID`, `UTL_Utilization`, `Metadata_UTL`) VALUES (1, 50, 0), (2, 80, 0);
INSERT INTO attributes.`ST_AVG_Stage_Average_Posit` (`ST_AVG_ID`, `ST_AVG_ST_ID`, `ST_AVG_UTL_ID`, `ST_AVG_ChangedAt`) VALUES
    (101, 951, 1, '2020-01-01'), (102, 951, 1, '2021-01-01'), (103, 952, 1, '2020-01-01'), (104, 952, 2, '2021-01-01');
INSERT INTO attributes.`ST_AVG_Stage_Average_Annex` (`ST_AVG_ID`, `ST_AVG_PositedAt`, `ST_AVG_Positor`, `ST_AVG_Reliability`, `Metadata_ST_AVG`) VALUES
    (101, '2020-01-01', 1, 1, 0), (102, '2021-01-01', 1, 1, 0), (103, '2020-01-01', 1, 1, 0), (104, '2021-01-01', 1, 1, 0);
SELECT IF(one = 1 AND other = 0, 'PASS', 'FAIL'), 'd07 a knotted restatement is reported, and another value is not',
    concat(one, ' for the repeated value, ', other, ' for the changed one, expected 1 and 0')
FROM (
    SELECT COALESCE(sum(IF(CAST(get_json_string(`ViolationKey`, '$.ST_AVG_ST_ID') AS INT) = 951, 1, 0)), 0) AS one,
        COALESCE(sum(IF(CAST(get_json_string(`ViolationKey`, '$.ST_AVG_ST_ID') AS INT) = 952, 1, 0)), 0) AS other
    FROM attributes.`ic_ST_AVG_Stage_Average` WHERE `Violation` = 'restatement'
) x;

-- d08 the checks are in IntegrityViolations
SELECT IF(n = 4, 'PASS', 'FAIL'), 'd08 IntegrityViolations has them', concat(n, ' of the violations above, expected 4')
FROM (
    SELECT count(*) AS n FROM dw.`IntegrityViolations`
    WHERE `Construct` = 'AC_NAM_Actor_Name' AND CAST(get_json_string(`ViolationKey`, '$.AC_NAM_AC_ID') AS INT) IN (902, 903, 906)
      AND `Violation` IN ('more than one assertion at a time', 'temporal duplicate')
) x;
