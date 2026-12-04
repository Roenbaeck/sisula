-- Perspective tests, bitemporal: what the time-traveling, latest, point-in-time and difference perspectives show.
--
-- The checks of snowflake-tests/perspectives-bi.sql, with the same rows and expectations, written for StarRocks. Runs
-- against golden/starrocks-distinct-bi/_full.sql on an empty server; starrocks-tests/run.sh does both, in one session.
-- The posits and their assertions go straight into the posit and annex tables. A reliability of 1 asserts a posit and 0
-- retracts it. A check is a row of PASS or FAIL, the test and what the perspective showed, written out as a string. A
-- perspective that takes a time reads it from a variable of the session, so each time is a SET and a check of its own.

-- setup: the knot values that the checks use
INSERT INTO knots.`UTL_Utilization` (`UTL_ID`, `UTL_Utilization`, `Metadata_UTL`) VALUES (1, 10, 0), (2, 20, 0), (3, 30, 0);
INSERT INTO knots.`ONG_Ongoing` (`ONG_ID`, `ONG_Ongoing`, `Metadata_ONG`) VALUES (1, 'yes', 0);
INSERT INTO knots.`RAT_Rating` (`RAT_ID`, `RAT_Rating`, `Metadata_RAT`) VALUES (1, 'good', 0), (2, 'bad', 0);
INSERT INTO knots.`ETY_EventType` (`ETY_ID`, `ETY_EventType`, `Metadata_ETY`) VALUES (1, 'premiere', 0);

-- b01 the latest view shows the latest asserted posit at the latest changing time: a correction at the same changing
--     time replaces a value, a retraction brings back the one before, and a static attribute shows its latest posit
INSERT INTO anchors.`ST_Stage` (`ST_ID`, `Metadata_ST`) VALUES (301, 0);
INSERT INTO attributes.`ST_NAM_Stage_Name_Posit` (`ST_NAM_ID`, `ST_NAM_ST_ID`, `ST_NAM_Stage_Name`, `ST_NAM_ChangedAt`) VALUES
    (101, 301, 'Hall', '2020-01-01'), (102, 301, 'Hal', '2021-01-01'), (103, 301, 'Hall B', '2021-01-01');
INSERT INTO attributes.`ST_NAM_Stage_Name_Annex` (`ST_NAM_ID`, `ST_NAM_PositedAt`, `ST_NAM_Reliability`, `Metadata_ST_NAM`) VALUES
    (101, '2020-01-01', 1, 0), (102, '2021-01-02', 1, 0), (103, '2021-02-01', 1, 0);
INSERT INTO attributes.`ST_AVG_Stage_Average_Posit` (`ST_AVG_ID`, `ST_AVG_ST_ID`, `ST_AVG_UTL_ID`, `ST_AVG_ChangedAt`) VALUES
    (101, 301, 1, '2020-01-01'), (102, 301, 2, '2021-06-01');
INSERT INTO attributes.`ST_AVG_Stage_Average_Annex` (`ST_AVG_ID`, `ST_AVG_PositedAt`, `ST_AVG_Reliability`, `Metadata_ST_AVG`) VALUES
    (101, '2020-01-01', 1, 0), (102, '2021-06-01', 1, 0), (102, '2021-07-01', 0, 0);
INSERT INTO attributes.`ST_MIN_Stage_Minimum_Posit` (`ST_MIN_ID`, `ST_MIN_ST_ID`, `ST_MIN_UTL_ID`) VALUES (101, 301, 1), (102, 301, 3);
INSERT INTO attributes.`ST_MIN_Stage_Minimum_Annex` (`ST_MIN_ID`, `ST_MIN_PositedAt`, `ST_MIN_Reliability`, `Metadata_ST_MIN`) VALUES
    (101, '2020-01-01', 1, 0), (102, '2022-01-01', 1, 0);
SELECT IF(shown = '301 Hall B 10 30', 'PASS', 'FAIL'), 'b01 the latest view shows corrections, retractions and the latest static posit', shown
FROM (
    SELECT COALESCE(group_concat(concat(`ST_ID`, ' ', COALESCE(`ST_NAM_Stage_Name`, '-'), ' ', COALESCE(CAST(`ST_AVG_UTL_Utilization` AS VARCHAR), '-'), ' ',
        COALESCE(CAST(`ST_MIN_UTL_Utilization` AS VARCHAR), '-')) SEPARATOR ', '), '') AS shown
    FROM anchors.`lST_Stage` WHERE `ST_ID` = 301
) x;

-- b02 the time-traveling perspective shows what was known at an earlier positing time
SET @changingTimepoint = '9999-12-31', @positingTimepoint = '2021-01-15';
SELECT IF(shown = '301 Hal 10 10', 'PASS', 'FAIL'), 'b02 the time-traveling perspective as known at 2021-01-15', shown
FROM (
    SELECT COALESCE(group_concat(concat(`ST_ID`, ' ', COALESCE(`ST_NAM_Stage_Name`, '-'), ' ', COALESCE(CAST(`ST_AVG_UTL_Utilization` AS VARCHAR), '-'), ' ',
        COALESCE(CAST(`ST_MIN_UTL_Utilization` AS VARCHAR), '-')) SEPARATOR ', '), '') AS shown
    FROM anchors.`tST_Stage` WHERE `ST_ID` = 301
) x;
SET @positingTimepoint = '2021-06-15';
SELECT IF(shown = '301 Hall B 20 10', 'PASS', 'FAIL'), 'b02 the time-traveling perspective as known at 2021-06-15', shown
FROM (
    SELECT COALESCE(group_concat(concat(`ST_ID`, ' ', COALESCE(`ST_NAM_Stage_Name`, '-'), ' ', COALESCE(CAST(`ST_AVG_UTL_Utilization` AS VARCHAR), '-'), ' ',
        COALESCE(CAST(`ST_MIN_UTL_Utilization` AS VARCHAR), '-')) SEPARATOR ', '), '') AS shown
    FROM anchors.`tST_Stage` WHERE `ST_ID` = 301
) x;

-- b03 the point-in-time perspective shows what is known now about a changing time
SET @changingTimepoint = '2020-06-01';
SELECT IF(shown = '301 Hall 10 30', 'PASS', 'FAIL'), 'b03 the point-in-time perspective', shown
FROM (
    SELECT COALESCE(group_concat(concat(`ST_ID`, ' ', COALESCE(`ST_NAM_Stage_Name`, '-'), ' ', COALESCE(CAST(`ST_AVG_UTL_Utilization` AS VARCHAR), '-'), ' ',
        COALESCE(CAST(`ST_MIN_UTL_Utilization` AS VARCHAR), '-')) SEPARATOR ', '), '') AS shown
    FROM anchors.`pST_Stage` WHERE `ST_ID` = 301
) x;

-- b04 the difference perspective shows each changing time in the interval with what is known now about it, a
--     retracted posit's changing time included (the same time, changed in two attributes, is shown once)
SET @intervalStart = '2020-01-01', @intervalEnd = '2021-12-31', @selection = NULL;
SELECT IF(shown = '301 2020-01-01 Hall 10, 301 2021-01-01 Hall B 10, 301 2021-06-01 Hall B 10', 'PASS', 'FAIL'), 'b04 the difference perspective of an anchor', shown
FROM (
    SELECT COALESCE(group_concat(s ORDER BY s SEPARATOR ', '), '') AS shown
    FROM (
        SELECT DISTINCT concat(`ST_ID`, ' ', date_format(`inspectedTimepoint`, '%Y-%m-%d'), ' ', COALESCE(`ST_NAM_Stage_Name`, '-'), ' ',
            COALESCE(CAST(`ST_AVG_UTL_Utilization` AS VARCHAR), '-')) AS s
        FROM anchors.`dST_Stage` WHERE `ST_ID` = 301
    ) d
) x;

-- b05 the perspectives of a nexus with a historized attribute
INSERT INTO anchors.`ST_Stage` (`ST_ID`, `Metadata_ST`) VALUES (305, 0);
INSERT INTO anchors.`PR_Program` (`PR_ID`, `Metadata_PR`) VALUES (305, 0);
INSERT INTO nexuses.`EV_Event` (`EV_ID`, `ST_ID_wasHeldAt`, `PR_ID_wasPlayed`, `ETY_ID_of`, `Metadata_EV`) VALUES (305, 305, 305, 1, 0);
INSERT INTO attributes.`EV_STA_Event_Status_Posit` (`EV_STA_ID`, `EV_STA_EV_ID`, `EV_STA_Event_Status`, `EV_STA_ChangedAt`) VALUES
    (105, 305, 'planned', '2020-01-01'), (106, 305, 'sold out', '2020-06-01');
INSERT INTO attributes.`EV_STA_Event_Status_Annex` (`EV_STA_ID`, `EV_STA_PositedAt`, `EV_STA_Reliability`, `Metadata_EV_STA`) VALUES
    (105, '2020-01-01', 1, 0), (106, '2020-06-01', 1, 0);
SELECT IF(shown = '305 premiere sold out', 'PASS', 'FAIL'), 'b05 a nexus, latest', shown
FROM (
    SELECT COALESCE(group_concat(concat(`EV_ID`, ' ', COALESCE(`of_ETY_EventType`, '-'), ' ', COALESCE(`EV_STA_Event_Status`, '-')) SEPARATOR ', '), '') AS shown
    FROM nexuses.`lEV_Event` WHERE `EV_ID` = 305
) x;
SET @intervalStart = '2020-01-01', @intervalEnd = '2020-12-31', @selection = NULL;
SELECT IF(shown = '305 2020-01-01 premiere planned, 305 2020-06-01 premiere sold out', 'PASS', 'FAIL'), 'b05 a nexus, difference', shown
FROM (
    SELECT COALESCE(group_concat(concat(`EV_ID`, ' ', date_format(`inspectedTimepoint`, '%Y-%m-%d'), ' ', COALESCE(`of_ETY_EventType`, '-'), ' ',
        COALESCE(`EV_STA_Event_Status`, '-')) ORDER BY `inspectedTimepoint` SEPARATOR ', '), '') AS shown
    FROM nexuses.`dEV_Event` WHERE `EV_ID` = 305
) x;

-- b06 a historized tie without identifiers is one to one, and a retraction brings back the posit before it
INSERT INTO anchors.`AC_Actor` (`AC_ID`, `Metadata_AC`) VALUES (301, 0), (302, 0), (303, 0);
INSERT INTO ties.`AC_partner_AC_with_ONG_currently_Posit` (`AC_partner_AC_with_ONG_currently_ID`, `AC_ID_partner`, `AC_ID_with`, `ONG_ID_currently`,
    `AC_partner_AC_with_ONG_currently_ChangedAt`) VALUES (101, 301, 302, 1, '2020-01-01'), (102, 301, 303, 1, '2021-01-01');
INSERT INTO ties.`AC_partner_AC_with_ONG_currently_Annex` (`AC_partner_AC_with_ONG_currently_ID`, `AC_partner_AC_with_ONG_currently_PositedAt`,
    `AC_partner_AC_with_ONG_currently_Reliability`, `Metadata_AC_partner_AC_with_ONG_currently`) VALUES
    (101, '2020-01-01', 1, 0), (102, '2021-01-01', 1, 0);
SELECT IF(shown = '301 303', 'PASS', 'FAIL'), 'b06 a tie without identifiers, latest', shown
FROM (
    SELECT COALESCE(group_concat(concat(`AC_ID_partner`, ' ', `AC_ID_with`) SEPARATOR ', '), '') AS shown
    FROM ties.`lAC_partner_AC_with_ONG_currently` WHERE `AC_ID_partner` = 301
) x;
SET @changingTimepoint = '2020-06-01';
SELECT IF(shown = '301 302', 'PASS', 'FAIL'), 'b06 a tie without identifiers, at 2020-06-01', shown
FROM (
    SELECT COALESCE(group_concat(concat(`AC_ID_partner`, ' ', `AC_ID_with`) SEPARATOR ', '), '') AS shown
    FROM ties.`pAC_partner_AC_with_ONG_currently` WHERE `AC_ID_partner` = 301
) x;
SET @changingTimepoint = '9999-12-31', @positingTimepoint = '2020-12-31';
SELECT IF(shown = '301 302', 'PASS', 'FAIL'), 'b06 a tie without identifiers, as known before the second posit', shown
FROM (
    SELECT COALESCE(group_concat(concat(`AC_ID_partner`, ' ', `AC_ID_with`) SEPARATOR ', '), '') AS shown
    FROM ties.`tAC_partner_AC_with_ONG_currently` WHERE `AC_ID_partner` = 301
) x;
INSERT INTO ties.`AC_partner_AC_with_ONG_currently_Annex` (`AC_partner_AC_with_ONG_currently_ID`, `AC_partner_AC_with_ONG_currently_PositedAt`,
    `AC_partner_AC_with_ONG_currently_Reliability`, `Metadata_AC_partner_AC_with_ONG_currently`) VALUES (102, '2021-02-01', 0, 0);
SELECT IF(shown = '301 302', 'PASS', 'FAIL'), 'b06 a tie without identifiers, latest after a retraction', shown
FROM (
    SELECT COALESCE(group_concat(concat(`AC_ID_partner`, ' ', `AC_ID_with`) SEPARATOR ', '), '') AS shown
    FROM ties.`lAC_partner_AC_with_ONG_currently` WHERE `AC_ID_partner` = 301
) x;

-- b07 a historized tie with identifiers, and its difference perspective
INSERT INTO anchors.`PR_Program` (`PR_ID`, `Metadata_PR`) VALUES (307, 0);
INSERT INTO ties.`AC_part_PR_in_RAT_got_Posit` (`AC_part_PR_in_RAT_got_ID`, `AC_ID_part`, `PR_ID_in`, `RAT_ID_got`, `AC_part_PR_in_RAT_got_ChangedAt`) VALUES
    (107, 301, 307, 1, '2020-01-01'), (108, 301, 307, 2, '2021-01-01');
INSERT INTO ties.`AC_part_PR_in_RAT_got_Annex` (`AC_part_PR_in_RAT_got_ID`, `AC_part_PR_in_RAT_got_PositedAt`, `AC_part_PR_in_RAT_got_Reliability`,
    `Metadata_AC_part_PR_in_RAT_got`) VALUES (107, '2020-01-01', 1, 0), (108, '2021-01-01', 1, 0);
SELECT IF(shown = '301 307 bad', 'PASS', 'FAIL'), 'b07 a tie with identifiers, latest', shown
FROM (
    SELECT COALESCE(group_concat(concat(`AC_ID_part`, ' ', `PR_ID_in`, ' ', `got_RAT_Rating`) SEPARATOR ', '), '') AS shown
    FROM ties.`lAC_part_PR_in_RAT_got` WHERE `PR_ID_in` = 307
) x;
SET @changingTimepoint = '2020-06-01';
SELECT IF(shown = '301 307 good', 'PASS', 'FAIL'), 'b07 a tie with identifiers, at 2020-06-01', shown
FROM (
    SELECT COALESCE(group_concat(concat(`AC_ID_part`, ' ', `PR_ID_in`, ' ', `got_RAT_Rating`) SEPARATOR ', '), '') AS shown
    FROM ties.`pAC_part_PR_in_RAT_got` WHERE `PR_ID_in` = 307
) x;
SET @intervalStart = '2021-01-01', @intervalEnd = '2021-12-31';
SELECT IF(shown = '301 307 bad', 'PASS', 'FAIL'), 'b07 a tie with identifiers, difference in 2021', shown
FROM (
    SELECT COALESCE(group_concat(concat(`AC_ID_part`, ' ', `PR_ID_in`, ' ', `got_RAT_Rating`) SEPARATOR ', '), '') AS shown
    FROM ties.`dAC_part_PR_in_RAT_got` WHERE `PR_ID_in` = 307
) x;
