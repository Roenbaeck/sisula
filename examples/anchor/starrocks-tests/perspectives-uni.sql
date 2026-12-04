-- Perspective tests, uni-temporal: what the latest, point-in-time, now and difference perspectives show.
--
-- The checks of snowflake-tests/perspectives-uni.sql, with the same rows and expectations, written for StarRocks. Runs
-- against golden/starrocks-distinct/_full.sql on an empty server; starrocks-tests/run.sh does both, in one session. A
-- check is a row of PASS or FAIL, the test and what the perspective showed, written out as a string. A perspective that
-- takes a time reads it from a variable of the session, so each time is a SET and a check of its own.

-- setup: the knot values that the checks use
INSERT INTO knots.`UTL_Utilization` (`UTL_ID`, `UTL_Utilization`, `Metadata_UTL`) VALUES (1, 10, 0), (2, 20, 0), (3, 30, 0);
INSERT INTO knots.`PLV_ProfessionalLevel` (`PLV_ID`, `PLV_ProfessionalLevel`, `Metadata_PLV`) VALUES (1, 'junior', 0), (2, 'senior', 0);
INSERT INTO knots.`ONG_Ongoing` (`ONG_ID`, `ONG_Ongoing`, `Metadata_ONG`) VALUES (1, 'yes', 0), (2, 'no', 0);
INSERT INTO knots.`RAT_Rating` (`RAT_ID`, `RAT_Rating`, `Metadata_RAT`) VALUES (1, 'good', 0), (2, 'bad', 0);
INSERT INTO knots.`ETY_EventType` (`ETY_ID`, `ETY_EventType`, `Metadata_ETY`) VALUES (1, 'premiere', 0), (2, 'regular', 0);

-- u01 the latest view of an anchor shows the latest value of each historized attribute, and the static ones
INSERT INTO anchors.`ST_Stage` (`ST_ID`, `Metadata_ST`) VALUES (101, 0), (102, 0), (103, 0);
INSERT INTO attributes.`ST_NAM_Stage_Name` (`ST_NAM_ST_ID`, `ST_NAM_Stage_Name`, `ST_NAM_ChangedAt`, `Metadata_ST_NAM`) VALUES
    (101, 'Old Hall', '2020-01-01', 0), (101, 'New Hall', '2022-01-01', 0), (102, 'Studio', '2021-01-01', 0);
INSERT INTO attributes.`ST_AVG_Stage_Average` (`ST_AVG_ST_ID`, `ST_AVG_UTL_ID`, `ST_AVG_ChangedAt`, `Metadata_ST_AVG`) VALUES
    (101, 1, '2020-01-01', 0), (101, 2, '2021-06-01', 0), (102, 3, '2021-01-01', 0);
INSERT INTO attributes.`ST_MIN_Stage_Minimum` (`ST_MIN_ST_ID`, `ST_MIN_UTL_ID`, `Metadata_ST_MIN`) VALUES (101, 1, 0);
INSERT INTO attributes.`ST_LOC_Stage_Location` (`ST_LOC_ST_ID`, `ST_LOC_Stage_Location`, `Metadata_ST_LOC`) VALUES (101, 'POINT(18.07 59.33)', 0);
SELECT IF(shown = '101 New Hall 20 10 located, 102 Studio 30 - -, 103 - - - -', 'PASS', 'FAIL'), 'u01 the latest view shows the latest value of each attribute', shown
FROM (
    SELECT COALESCE(group_concat(concat(`ST_ID`, ' ', COALESCE(`ST_NAM_Stage_Name`, '-'), ' ', COALESCE(CAST(`ST_AVG_UTL_Utilization` AS VARCHAR), '-'), ' ',
        COALESCE(CAST(`ST_MIN_UTL_Utilization` AS VARCHAR), '-'), ' ', IF(`ST_LOC_Stage_Location` IS NULL, '-', 'located')) ORDER BY `ST_ID` SEPARATOR ', '), '') AS shown
    FROM anchors.`lST_Stage`
    WHERE `ST_ID` BETWEEN 101 AND 103
) x;

-- u02 the point-in-time perspective of an anchor shows the values in effect at the time, a change at the time included
SET @changingTimepoint = '2019-01-01';
SELECT IF(shown = '101 - -, 102 - -, 103 - -', 'PASS', 'FAIL'), 'u02 the point-in-time perspective shows the values in effect at 2019-01-01', shown
FROM (
    SELECT COALESCE(group_concat(concat(`ST_ID`, ' ', COALESCE(`ST_NAM_Stage_Name`, '-'), ' ', COALESCE(CAST(`ST_AVG_UTL_Utilization` AS VARCHAR), '-')) ORDER BY `ST_ID` SEPARATOR ', '), '') AS shown
    FROM anchors.`pST_Stage` WHERE `ST_ID` BETWEEN 101 AND 103
) x;
SET @changingTimepoint = '2021-01-01';
SELECT IF(shown = '101 Old Hall 10, 102 Studio 30, 103 - -', 'PASS', 'FAIL'), 'u02 the point-in-time perspective shows the values in effect at 2021-01-01', shown
FROM (
    SELECT COALESCE(group_concat(concat(`ST_ID`, ' ', COALESCE(`ST_NAM_Stage_Name`, '-'), ' ', COALESCE(CAST(`ST_AVG_UTL_Utilization` AS VARCHAR), '-')) ORDER BY `ST_ID` SEPARATOR ', '), '') AS shown
    FROM anchors.`pST_Stage` WHERE `ST_ID` BETWEEN 101 AND 103
) x;
SET @changingTimepoint = '2021-07-01';
SELECT IF(shown = '101 Old Hall 20, 102 Studio 30, 103 - -', 'PASS', 'FAIL'), 'u02 the point-in-time perspective shows the values in effect at 2021-07-01', shown
FROM (
    SELECT COALESCE(group_concat(concat(`ST_ID`, ' ', COALESCE(`ST_NAM_Stage_Name`, '-'), ' ', COALESCE(CAST(`ST_AVG_UTL_Utilization` AS VARCHAR), '-')) ORDER BY `ST_ID` SEPARATOR ', '), '') AS shown
    FROM anchors.`pST_Stage` WHERE `ST_ID` BETWEEN 101 AND 103
) x;
SET @changingTimepoint = '2022-01-01';
SELECT IF(shown = '101 New Hall 20, 102 Studio 30, 103 - -', 'PASS', 'FAIL'), 'u02 the point-in-time perspective shows the values in effect at 2022-01-01', shown
FROM (
    SELECT COALESCE(group_concat(concat(`ST_ID`, ' ', COALESCE(`ST_NAM_Stage_Name`, '-'), ' ', COALESCE(CAST(`ST_AVG_UTL_Utilization` AS VARCHAR), '-')) ORDER BY `ST_ID` SEPARATOR ', '), '') AS shown
    FROM anchors.`pST_Stage` WHERE `ST_ID` BETWEEN 101 AND 103
) x;

-- u03 the now perspective leaves out a change that lies ahead, which the latest view shows
INSERT INTO anchors.`ST_Stage` (`ST_ID`, `Metadata_ST`) VALUES (104, 0);
INSERT INTO attributes.`ST_NAM_Stage_Name` (`ST_NAM_ST_ID`, `ST_NAM_Stage_Name`, `ST_NAM_ChangedAt`, `Metadata_ST_NAM`) VALUES
    (104, 'Now', '2020-01-01', 0), (104, 'Ahead', '2999-01-01', 0);
SELECT IF(shown = 'now Now, latest Ahead', 'PASS', 'FAIL'), 'u03 the now perspective leaves out a change ahead, the latest view shows it', shown
FROM (
    SELECT concat('now ', (SELECT `ST_NAM_Stage_Name` FROM anchors.`nST_Stage` WHERE `ST_ID` = 104),
        ', latest ', (SELECT `ST_NAM_Stage_Name` FROM anchors.`lST_Stage` WHERE `ST_ID` = 104)) AS shown
) x;

-- u04 the difference perspective of an anchor shows each change in the interval with the values in effect then, and
--     the selection limits it to the attributes named
SET @intervalStart = '2020-01-01', @intervalEnd = '2021-12-31', @selection = NULL;
SELECT IF(shown = '101 2020-01-01 AVG Old Hall 10, 101 2020-01-01 NAM Old Hall 10, 101 2021-06-01 AVG Old Hall 20, 102 2021-01-01 AVG Studio 30, 102 2021-01-01 NAM Studio 30, 104 2020-01-01 NAM Now -', 'PASS', 'FAIL'),
    'u04 the difference perspective shows each change in the interval', shown
FROM (
    SELECT COALESCE(group_concat(concat(`ST_ID`, ' ', date_format(`inspectedTimepoint`, '%Y-%m-%d'), ' ', `mnemonic`, ' ', COALESCE(`ST_NAM_Stage_Name`, '-'), ' ',
        COALESCE(CAST(`ST_AVG_UTL_Utilization` AS VARCHAR), '-')) ORDER BY `ST_ID`, `inspectedTimepoint`, `mnemonic` SEPARATOR ', '), '') AS shown
    FROM anchors.`dST_Stage` WHERE `ST_ID` BETWEEN 101 AND 104
) x;
SET @selection = 'AVG';
SELECT IF(shown = '101 2020-01-01 AVG, 101 2021-06-01 AVG, 102 2021-01-01 AVG', 'PASS', 'FAIL'), 'u04 the selection limits the difference perspective to the attributes named', shown
FROM (
    SELECT COALESCE(group_concat(concat(`ST_ID`, ' ', date_format(`inspectedTimepoint`, '%Y-%m-%d'), ' ', `mnemonic`) ORDER BY `ST_ID`, `inspectedTimepoint`, `mnemonic` SEPARATOR ', '), '') AS shown
    FROM anchors.`dST_Stage` WHERE `ST_ID` BETWEEN 101 AND 104
) x;

-- u05 the perspectives of a nexus: its roles, the knot of a knot role, and its historized, knotted and static attributes
INSERT INTO anchors.`ST_Stage` (`ST_ID`, `Metadata_ST`) VALUES (105, 0), (106, 0);
INSERT INTO anchors.`PR_Program` (`PR_ID`, `Metadata_PR`) VALUES (105, 0);
INSERT INTO nexuses.`EV_Event` (`EV_ID`, `ST_ID_wasHeldAt`, `PR_ID_wasPlayed`, `ETY_ID_of`, `Metadata_EV`) VALUES (105, 105, 105, 1, 0), (106, 106, 105, 2, 0);
INSERT INTO attributes.`EV_STA_Event_Status` (`EV_STA_EV_ID`, `EV_STA_Event_Status`, `EV_STA_ChangedAt`, `Metadata_EV_STA`) VALUES
    (105, 'planned', '2020-01-01', 0), (105, 'sold out', '2020-06-01', 0), (106, 'planned', '2020-03-01', 0);
INSERT INTO attributes.`EV_LVL_Event_Level` (`EV_LVL_EV_ID`, `EV_LVL_PLV_ID`, `EV_LVL_ChangedAt`, `Metadata_EV_LVL`) VALUES
    (105, 1, '2020-01-01', 0), (105, 2, '2020-02-01', 0);
INSERT INTO attributes.`EV_UTL_Event_Utilization` (`EV_UTL_EV_ID`, `EV_UTL_UTL_ID`, `Metadata_EV_UTL`) VALUES (105, 3, 0);
INSERT INTO attributes.`EV_AUD_Event_Audience` (`EV_AUD_EV_ID`, `EV_AUD_Event_Audience`, `Metadata_EV_AUD`) VALUES (105, 500, 0);
SELECT IF(shown = '105 105 105 premiere sold out senior 30 500, 106 106 105 regular planned - - -', 'PASS', 'FAIL'), 'u05 the latest view of a nexus', shown
FROM (
    SELECT COALESCE(group_concat(concat(`EV_ID`, ' ', `ST_ID_wasHeldAt`, ' ', `PR_ID_wasPlayed`, ' ', COALESCE(`of_ETY_EventType`, '-'), ' ',
        COALESCE(`EV_STA_Event_Status`, '-'), ' ', COALESCE(`EV_LVL_PLV_ProfessionalLevel`, '-'), ' ',
        COALESCE(CAST(`EV_UTL_UTL_Utilization` AS VARCHAR), '-'), ' ', COALESCE(CAST(`EV_AUD_Event_Audience` AS VARCHAR), '-')) ORDER BY `EV_ID` SEPARATOR ', '), '') AS shown
    FROM nexuses.`lEV_Event`
    WHERE `EV_ID` IN (105, 106)
) x;
SET @changingTimepoint = '2020-01-15';
SELECT IF(shown = '105 planned junior, 106 - -', 'PASS', 'FAIL'), 'u05 the point-in-time perspective of a nexus', shown
FROM (
    SELECT COALESCE(group_concat(concat(`EV_ID`, ' ', COALESCE(`EV_STA_Event_Status`, '-'), ' ', COALESCE(`EV_LVL_PLV_ProfessionalLevel`, '-')) ORDER BY `EV_ID` SEPARATOR ', '), '') AS shown
    FROM nexuses.`pEV_Event`
    WHERE `EV_ID` IN (105, 106)
) x;
SET @intervalStart = '2020-01-01', @intervalEnd = '2020-12-31', @selection = NULL;
SELECT IF(shown = '105 2020-01-01 LVL planned junior, 105 2020-01-01 STA planned junior, 105 2020-02-01 LVL planned senior, 105 2020-06-01 STA sold out senior, 106 2020-03-01 STA planned -', 'PASS', 'FAIL'),
    'u05 the difference perspective of a nexus', shown
FROM (
    SELECT COALESCE(group_concat(concat(`EV_ID`, ' ', date_format(`inspectedTimepoint`, '%Y-%m-%d'), ' ', `mnemonic`, ' ', COALESCE(`EV_STA_Event_Status`, '-'), ' ',
        COALESCE(`EV_LVL_PLV_ProfessionalLevel`, '-')) ORDER BY `EV_ID`, `inspectedTimepoint`, `mnemonic` SEPARATOR ', '), '') AS shown
    FROM nexuses.`dEV_Event`
    WHERE `EV_ID` IN (105, 106)
) x;

-- u06 a historized tie with identifiers: the latest value for each combination of identifiers
INSERT INTO anchors.`AC_Actor` (`AC_ID`, `Metadata_AC`) VALUES (101, 0), (102, 0);
INSERT INTO anchors.`PR_Program` (`PR_ID`, `Metadata_PR`) VALUES (106, 0);
INSERT INTO ties.`AC_part_PR_in_RAT_got` (`AC_ID_part`, `PR_ID_in`, `RAT_ID_got`, `AC_part_PR_in_RAT_got_ChangedAt`, `Metadata_AC_part_PR_in_RAT_got`) VALUES
    (101, 106, 1, '2020-01-01', 0), (101, 106, 2, '2021-01-01', 0), (102, 106, 1, '2020-06-01', 0);
SELECT IF(shown = '101 106 bad, 102 106 good', 'PASS', 'FAIL'), 'u06 a tie with identifiers, latest', shown
FROM (
    SELECT COALESCE(group_concat(concat(`AC_ID_part`, ' ', `PR_ID_in`, ' ', `got_RAT_Rating`) ORDER BY `AC_ID_part` SEPARATOR ', '), '') AS shown
    FROM ties.`lAC_part_PR_in_RAT_got` WHERE `PR_ID_in` = 106
) x;
SET @changingTimepoint = '2020-07-01';
SELECT IF(shown = '101 106 good, 102 106 good', 'PASS', 'FAIL'), 'u06 a tie with identifiers, at 2020-07-01', shown
FROM (
    SELECT COALESCE(group_concat(concat(`AC_ID_part`, ' ', `PR_ID_in`, ' ', `got_RAT_Rating`) ORDER BY `AC_ID_part` SEPARATOR ', '), '') AS shown
    FROM ties.`pAC_part_PR_in_RAT_got` WHERE `PR_ID_in` = 106
) x;
SET @changingTimepoint = '2020-03-01';
SELECT IF(shown = '101 106 good', 'PASS', 'FAIL'), 'u06 a tie with identifiers, at 2020-03-01', shown
FROM (
    SELECT COALESCE(group_concat(concat(`AC_ID_part`, ' ', `PR_ID_in`, ' ', `got_RAT_Rating`) ORDER BY `AC_ID_part` SEPARATOR ', '), '') AS shown
    FROM ties.`pAC_part_PR_in_RAT_got` WHERE `PR_ID_in` = 106
) x;
SET @intervalStart = '2020-01-01', @intervalEnd = '2020-12-31';
SELECT IF(shown = '101 106 good 2020-01-01, 102 106 good 2020-06-01', 'PASS', 'FAIL'), 'u06 a tie with identifiers, difference in 2020', shown
FROM (
    SELECT COALESCE(group_concat(concat(`AC_ID_part`, ' ', `PR_ID_in`, ' ', `got_RAT_Rating`, ' ', date_format(`AC_part_PR_in_RAT_got_ChangedAt`, '%Y-%m-%d')) ORDER BY `AC_ID_part` SEPARATOR ', '), '') AS shown
    FROM ties.`dAC_part_PR_in_RAT_got` WHERE `PR_ID_in` = 106
) x;

-- u07 a historized tie without identifiers is one to one: a later value for any of its anchors replaces an earlier one
INSERT INTO anchors.`AC_Actor` (`AC_ID`, `Metadata_AC`) VALUES (103, 0), (104, 0), (105, 0), (106, 0);
INSERT INTO ties.`AC_partner_AC_with_ONG_currently` (`AC_ID_partner`, `AC_ID_with`, `ONG_ID_currently`, `AC_partner_AC_with_ONG_currently_ChangedAt`,
    `Metadata_AC_partner_AC_with_ONG_currently`) VALUES
    (103, 104, 1, '2020-01-01', 0), (103, 105, 1, '2021-01-01', 0), (106, 104, 2, '2022-01-01', 0);
SELECT IF(shown = '103 105 yes, 106 104 no', 'PASS', 'FAIL'), 'u07 a tie without identifiers, latest', shown
FROM (
    SELECT COALESCE(group_concat(concat(`AC_ID_partner`, ' ', `AC_ID_with`, ' ', `currently_ONG_Ongoing`) ORDER BY `AC_ID_partner` SEPARATOR ', '), '') AS shown
    FROM ties.`lAC_partner_AC_with_ONG_currently` WHERE `AC_ID_partner` BETWEEN 103 AND 106
) x;
SET @changingTimepoint = '2020-06-01';
SELECT IF(shown = '103 104 yes', 'PASS', 'FAIL'), 'u07 a tie without identifiers, at 2020-06-01', shown
FROM (
    SELECT COALESCE(group_concat(concat(`AC_ID_partner`, ' ', `AC_ID_with`, ' ', `currently_ONG_Ongoing`) ORDER BY `AC_ID_partner` SEPARATOR ', '), '') AS shown
    FROM ties.`pAC_partner_AC_with_ONG_currently` WHERE `AC_ID_partner` BETWEEN 103 AND 106
) x;
SET @changingTimepoint = '2021-06-01';
SELECT IF(shown = '103 105 yes', 'PASS', 'FAIL'), 'u07 a tie without identifiers, at 2021-06-01', shown
FROM (
    SELECT COALESCE(group_concat(concat(`AC_ID_partner`, ' ', `AC_ID_with`, ' ', `currently_ONG_Ongoing`) ORDER BY `AC_ID_partner` SEPARATOR ', '), '') AS shown
    FROM ties.`pAC_partner_AC_with_ONG_currently` WHERE `AC_ID_partner` BETWEEN 103 AND 106
) x;

-- u08 a historized tie without identifiers that has a nexus role is one to one over all three of its roles
INSERT INTO anchors.`ST_Stage` (`ST_ID`, `Metadata_ST`) VALUES (107, 0), (108, 0);
INSERT INTO anchors.`PR_Program` (`PR_ID`, `Metadata_PR`) VALUES (107, 0);
INSERT INTO nexuses.`EV_Event` (`EV_ID`, `ST_ID_wasHeldAt`, `PR_ID_wasPlayed`, `ETY_ID_of`, `Metadata_EV`) VALUES (107, 107, 107, 1, 0), (108, 108, 107, 1, 0);
INSERT INTO ties.`PR_content_ST_location_EV_of` (`PR_ID_content`, `ST_ID_location`, `EV_ID_of`, `PR_content_ST_location_EV_of_ChangedAt`,
    `Metadata_PR_content_ST_location_EV_of`) VALUES
    (107, 107, 107, '2020-01-01', 0), (107, 108, 108, '2020-03-01', 0);
SELECT IF(shown = '107 108 108', 'PASS', 'FAIL'), 'u08 a tie with a nexus role and no identifiers, latest', shown
FROM (
    SELECT COALESCE(group_concat(concat(`PR_ID_content`, ' ', `ST_ID_location`, ' ', `EV_ID_of`) ORDER BY `ST_ID_location` SEPARATOR ', '), '') AS shown
    FROM ties.`lPR_content_ST_location_EV_of` WHERE `PR_ID_content` = 107
) x;
SET @changingTimepoint = '2020-02-01';
SELECT IF(shown = '107 107 107', 'PASS', 'FAIL'), 'u08 a tie with a nexus role and no identifiers, at 2020-02-01', shown
FROM (
    SELECT COALESCE(group_concat(concat(`PR_ID_content`, ' ', `ST_ID_location`, ' ', `EV_ID_of`) ORDER BY `ST_ID_location` SEPARATOR ', '), '') AS shown
    FROM ties.`pPR_content_ST_location_EV_of` WHERE `PR_ID_content` = 107
) x;

-- u09 a static tie shows every row
INSERT INTO ties.`EV_in_AC_wasCast` (`EV_ID_in`, `AC_ID_wasCast`, `Metadata_EV_in_AC_wasCast`) VALUES (107, 101, 0), (107, 102, 0);
SELECT IF(shown = '107 101, 107 102', 'PASS', 'FAIL'), 'u09 a static tie shows every row', shown
FROM (
    SELECT COALESCE(group_concat(concat(`EV_ID_in`, ' ', `AC_ID_wasCast`) ORDER BY `AC_ID_wasCast` SEPARATOR ', '), '') AS shown
    FROM ties.`lEV_in_AC_wasCast` WHERE `EV_ID_in` = 107
) x;
