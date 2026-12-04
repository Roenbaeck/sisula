-- Integrity tests, bitemporal: what the checks of attributes and ties say about what the posit and the annex say together.
--
-- The checks of snowflake-tests/integrity-bi.sql, with the same rows and expectations, written for StarRocks. Runs against
-- golden/starrocks-flags-bi/_full.sql on an empty server, where an actor's name (AC_NAM) and the rating that an actor gave a
-- program (AC_part_PR_in_RAT_got) may not be restated; starrocks-tests/run.sh does both, in one session. The checks are the
-- views ic_<attribute> and ic_<tie>; a reliability of 1 asserts a posit and 0 retracts it. ViolationKey is JSON as text, read
-- with get_json_string(). A check is a row of PASS or FAIL, the test and what was found.

-- setup: the knot values that the checks use
INSERT INTO knots.`RAT_Rating` (`RAT_ID`, `RAT_Rating`, `Metadata_RAT`) VALUES (1, 'good', 0), (2, 'bad', 0);

-- i01 nothing is wrong with a history of values, nor with a correction that retracts what it corrects at its own positing time
INSERT INTO attributes.`AC_NAM_Actor_Name_Posit` (`AC_NAM_ID`, `AC_NAM_AC_ID`, `AC_NAM_Actor_Name`, `AC_NAM_ChangedAt`) VALUES
    (101, 701, 'A', '2020-01-01'), (102, 701, 'B', '2021-01-01'), (103, 701, 'B2', '2021-01-01');
INSERT INTO attributes.`AC_NAM_Actor_Name_Annex` (`AC_NAM_ID`, `AC_NAM_PositedAt`, `AC_NAM_Reliability`, `Metadata_AC_NAM`) VALUES
    (101, '2020-01-01', 1, 0), (102, '2021-01-01', 1, 0), (102, '2022-01-01', 0, 0), (103, '2022-01-01', 1, 0);
SELECT IF(n = 0, 'PASS', 'FAIL'), 'i01 a history and a correction break nothing', concat(n, ' violations, expected none')
FROM (SELECT count(*) AS n FROM attributes.`ic_AC_NAM_Actor_Name` WHERE CAST(get_json_string(`ViolationKey`, '$.AC_NAM_AC_ID') AS INT) = 701) x;

-- i02 two posits asserted at once for the same entity and changing time, until one of them is retracted: the violation is at
--     the positing time where it begins, and only there
INSERT INTO attributes.`AC_NAM_Actor_Name_Posit` (`AC_NAM_ID`, `AC_NAM_AC_ID`, `AC_NAM_Actor_Name`, `AC_NAM_ChangedAt`) VALUES
    (104, 702, 'X', '2020-01-01'), (105, 702, 'Y', '2020-01-01');
INSERT INTO attributes.`AC_NAM_Actor_Name_Annex` (`AC_NAM_ID`, `AC_NAM_PositedAt`, `AC_NAM_Reliability`, `Metadata_AC_NAM`) VALUES
    (104, '2020-01-01', 1, 0), (105, '2020-02-01', 1, 0), (104, '2020-03-01', 0, 0);
SELECT IF(n = 1 AND occurrences = 2 AND at = '2020-02-01', 'PASS', 'FAIL'), 'i02 two posits asserted at once are reported where they begin',
    concat(n, ' violations of ', COALESCE(CAST(occurrences AS VARCHAR), 'none'), ' at ', COALESCE(at, 'never'), ', expected one of 2 at 2020-02-01')
FROM (
    SELECT count(*) AS n, max(`Occurrences`) AS occurrences, max(left(get_json_string(`ViolationKey`, '$.AC_NAM_PositedAt'), 10)) AS at
    FROM attributes.`ic_AC_NAM_Actor_Name` WHERE CAST(get_json_string(`ViolationKey`, '$.AC_NAM_AC_ID') AS INT) = 702 AND `Violation` = 'more than one posit asserted at a time'
) x;

-- i03 two annex rows with the same entity, changing time, positing time and reliability are a temporal duplicate, which the
--     assembled view of SQL Server has a unique key against
INSERT INTO attributes.`AC_NAM_Actor_Name_Posit` (`AC_NAM_ID`, `AC_NAM_AC_ID`, `AC_NAM_Actor_Name`, `AC_NAM_ChangedAt`) VALUES
    (106, 703, 'P', '2020-01-01'), (107, 703, 'Q', '2020-01-01');
INSERT INTO attributes.`AC_NAM_Actor_Name_Annex` (`AC_NAM_ID`, `AC_NAM_PositedAt`, `AC_NAM_Reliability`, `Metadata_AC_NAM`) VALUES
    (106, '2020-01-01', 1, 0), (107, '2020-01-01', 1, 0);
SELECT IF(n = 1 AND occurrences = 2, 'PASS', 'FAIL'), 'i03 a temporal duplicate is reported', concat(n, ' violations of ', COALESCE(CAST(occurrences AS VARCHAR), 'none'), ', expected one of 2')
FROM (SELECT count(*) AS n, max(`Occurrences`) AS occurrences FROM attributes.`ic_AC_NAM_Actor_Name`
    WHERE CAST(get_json_string(`ViolationKey`, '$.AC_NAM_AC_ID') AS INT) = 703 AND `Violation` = 'temporal duplicate') x;
SELECT IF(n = 1, 'PASS', 'FAIL'), 'i03 and they are asserted at once', concat(n, ' violations, expected 1')
FROM (SELECT count(*) AS n FROM attributes.`ic_AC_NAM_Actor_Name`
    WHERE CAST(get_json_string(`ViolationKey`, '$.AC_NAM_AC_ID') AS INT) = 703 AND `Violation` = 'more than one posit asserted at a time') x;

-- i04 a value that is asserted again at a later changing time is a restatement, in an attribute that may not have them, and it
--     is gone when that posit is retracted: only what is in effect counts
INSERT INTO attributes.`AC_NAM_Actor_Name_Posit` (`AC_NAM_ID`, `AC_NAM_AC_ID`, `AC_NAM_Actor_Name`, `AC_NAM_ChangedAt`) VALUES
    (108, 704, 'S', '2020-01-01'), (109, 704, 'S', '2021-01-01');
INSERT INTO attributes.`AC_NAM_Actor_Name_Annex` (`AC_NAM_ID`, `AC_NAM_PositedAt`, `AC_NAM_Reliability`, `Metadata_AC_NAM`) VALUES
    (108, '2020-01-01', 1, 0), (109, '2021-06-01', 1, 0);
SELECT IF(n = 1, 'PASS', 'FAIL'), 'i04 a restatement is reported', concat(n, ' violations, expected 1')
FROM (SELECT count(*) AS n FROM attributes.`ic_AC_NAM_Actor_Name` WHERE CAST(get_json_string(`ViolationKey`, '$.AC_NAM_AC_ID') AS INT) = 704 AND `Violation` = 'restatement') x;
INSERT INTO attributes.`AC_NAM_Actor_Name_Annex` (`AC_NAM_ID`, `AC_NAM_PositedAt`, `AC_NAM_Reliability`, `Metadata_AC_NAM`) VALUES (109, '2021-07-01', 0, 0);
SELECT IF(n = 0, 'PASS', 'FAIL'), 'i04 a retracted restatement is not one', concat(n, ' violations, expected none')
FROM (SELECT count(*) AS n FROM attributes.`ic_AC_NAM_Actor_Name` WHERE CAST(get_json_string(`ViolationKey`, '$.AC_NAM_AC_ID') AS INT) = 704 AND `Violation` = 'restatement') x;

-- i05 a knotted attribute that may not be restated is checked on the value of its knot
INSERT INTO knots.`UTL_Utilization` (`UTL_ID`, `UTL_Utilization`, `Metadata_UTL`) VALUES (1, 50, 0), (2, 80, 0);
INSERT INTO attributes.`ST_AVG_Stage_Average_Posit` (`ST_AVG_ID`, `ST_AVG_ST_ID`, `ST_AVG_UTL_ID`, `ST_AVG_ChangedAt`) VALUES
    (101, 751, 1, '2020-01-01'), (102, 751, 1, '2021-01-01'), (103, 752, 1, '2020-01-01'), (104, 752, 2, '2021-01-01');
INSERT INTO attributes.`ST_AVG_Stage_Average_Annex` (`ST_AVG_ID`, `ST_AVG_PositedAt`, `ST_AVG_Reliability`, `Metadata_ST_AVG`) VALUES
    (101, '2020-01-01', 1, 0), (102, '2021-01-01', 1, 0), (103, '2020-01-01', 1, 0), (104, '2021-01-01', 1, 0);
SELECT IF(one = 1 AND other = 0, 'PASS', 'FAIL'), 'i05 a knotted restatement is reported, and another value is not',
    concat(one, ' for the repeated value, ', other, ' for the changed one, expected 1 and 0')
FROM (
    SELECT COALESCE(sum(IF(CAST(get_json_string(`ViolationKey`, '$.ST_AVG_ST_ID') AS INT) = 751, 1, 0)), 0) AS one,
        COALESCE(sum(IF(CAST(get_json_string(`ViolationKey`, '$.ST_AVG_ST_ID') AS INT) = 752, 1, 0)), 0) AS other
    FROM attributes.`ic_ST_AVG_Stage_Average` WHERE `Violation` = 'restatement'
) x;

-- i06 a tie with identifiers and a value that may not be restated: the same value for the same identifiers at a later changing time
INSERT INTO ties.`AC_part_PR_in_RAT_got_Posit` (`AC_part_PR_in_RAT_got_ID`, `AC_ID_part`, `PR_ID_in`, `RAT_ID_got`, `AC_part_PR_in_RAT_got_ChangedAt`) VALUES
    (101, 705, 705, 1, '2020-01-01'), (102, 705, 705, 1, '2021-01-01'), (103, 706, 706, 1, '2020-01-01'), (104, 706, 706, 2, '2021-01-01');
INSERT INTO ties.`AC_part_PR_in_RAT_got_Annex` (`AC_part_PR_in_RAT_got_ID`, `AC_part_PR_in_RAT_got_PositedAt`, `AC_part_PR_in_RAT_got_Reliability`,
    `Metadata_AC_part_PR_in_RAT_got`) VALUES (101, '2020-01-01', 1, 0), (102, '2021-01-01', 1, 0), (103, '2020-01-01', 1, 0), (104, '2021-01-01', 1, 0);
SELECT IF(one = 1 AND other = 0, 'PASS', 'FAIL'), 'i06 a tie restatement is reported, and another value is not',
    concat(one, ' for the repeated rating, ', other, ' for the changed one, expected 1 and 0')
FROM (
    SELECT COALESCE(sum(IF(CAST(get_json_string(`ViolationKey`, '$.AC_ID_part') AS INT) = 705, 1, 0)), 0) AS one,
        COALESCE(sum(IF(CAST(get_json_string(`ViolationKey`, '$.AC_ID_part') AS INT) = 706, 1, 0)), 0) AS other
    FROM ties.`ic_AC_part_PR_in_RAT_got` WHERE `Violation` = 'restatement'
) x;

-- i07 two posits of a tie asserted at once for the same identifiers and changing time
INSERT INTO ties.`AC_part_PR_in_RAT_got_Posit` (`AC_part_PR_in_RAT_got_ID`, `AC_ID_part`, `PR_ID_in`, `RAT_ID_got`, `AC_part_PR_in_RAT_got_ChangedAt`) VALUES
    (105, 707, 707, 1, '2020-01-01'), (106, 707, 707, 2, '2020-01-01');
INSERT INTO ties.`AC_part_PR_in_RAT_got_Annex` (`AC_part_PR_in_RAT_got_ID`, `AC_part_PR_in_RAT_got_PositedAt`, `AC_part_PR_in_RAT_got_Reliability`,
    `Metadata_AC_part_PR_in_RAT_got`) VALUES (105, '2020-01-01', 1, 0), (106, '2020-02-01', 1, 0);
SELECT IF(n = 1 AND occurrences = 2, 'PASS', 'FAIL'), 'i07 two posits of a tie asserted at once are reported',
    concat(n, ' violations of ', COALESCE(CAST(occurrences AS VARCHAR), 'none'), ', expected one of 2')
FROM (SELECT count(*) AS n, max(`Occurrences`) AS occurrences FROM ties.`ic_AC_part_PR_in_RAT_got`
    WHERE CAST(get_json_string(`ViolationKey`, '$.AC_ID_part') AS INT) = 707 AND `Violation` = 'more than one posit asserted at a time') x;

-- i08 the checks are in IntegrityViolations: the violation of the attribute that was retracted in i04 is not
SELECT IF(n = 3, 'PASS', 'FAIL'), 'i08 IntegrityViolations has them', concat(n, ' of the violations of the attribute and the tie, expected 3')
FROM (
    SELECT count(*) AS n FROM dw.`IntegrityViolations`
    WHERE (`Construct` = 'AC_NAM_Actor_Name' AND CAST(get_json_string(`ViolationKey`, '$.AC_NAM_AC_ID') AS INT) IN (702, 704)
           AND `Violation` IN ('more than one posit asserted at a time', 'restatement'))
       OR (`Construct` = 'AC_part_PR_in_RAT_got' AND CAST(get_json_string(`ViolationKey`, '$.AC_ID_part') AS INT) IN (705, 707)
           AND `Violation` IN ('more than one posit asserted at a time', 'restatement'))
) x;
