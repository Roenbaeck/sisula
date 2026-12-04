-- Perspective tests, concurrent-reliance-temporal: what the time-traveling, latest, point-in-time and difference
-- perspectives show, for more than one positor.
--
-- The checks of snowflake-tests/perspectives-crt.sql, with the same rows and expectations, written for StarRocks. Runs
-- against golden/starrocks-distinct-crt/_full.sql on an empty server; starrocks-tests/run.sh does both, in one session.
-- The posits and their assertions go straight into the posit and annex tables; the annex works out the assertion from
-- the reliability. A check is a row of PASS or FAIL, the test and what the perspective showed, written out as a string.
-- A perspective that takes an argument reads it from a variable of the session, so each is a SET and a check of its own.
-- The rules are in Anchor's docs/ANCHOR.md, "What the crt views show".

-- setup: a second positor (positor 0 is there from the start), and the knot values that the checks use
INSERT INTO dw.`_Positor` (`Positor`) VALUES (1);
INSERT INTO knots.`ONG_Ongoing` (`ONG_ID`, `ONG_Ongoing`, `Metadata_ONG`) VALUES (1, 'yes', 0);
INSERT INTO knots.`RAT_Rating` (`RAT_ID`, `RAT_Rating`, `Metadata_RAT`) VALUES (1, 'good', 0), (2, 'bad', 0);
INSERT INTO knots.`ETY_EventType` (`ETY_ID`, `ETY_EventType`, `Metadata_ETY`) VALUES (1, 'premiere', 0);

-- c01 each positor has a view of its own
INSERT INTO anchors.`ST_Stage` (`ST_ID`, `Metadata_ST`) VALUES (501, 0);
INSERT INTO attributes.`ST_NAM_Stage_Name_Posit` (`ST_NAM_ID`, `ST_NAM_ST_ID`, `ST_NAM_Stage_Name`, `ST_NAM_ChangedAt`) VALUES
    (206, 501, 'Hall', '2020-01-01'), (207, 501, 'Salle', '2020-01-01');
INSERT INTO attributes.`ST_NAM_Stage_Name_Annex` (`ST_NAM_ID`, `ST_NAM_PositedAt`, `ST_NAM_Positor`, `ST_NAM_Reliability`, `Metadata_ST_NAM`) VALUES
    (206, '2020-01-01', 0, 1, 0), (207, '2020-01-02', 1, 0.75, 0);
SELECT IF(shown = '0 501 Hall 1.00, 1 501 Salle 0.75', 'PASS', 'FAIL'), 'c01 each positor has a view of its own', shown
FROM (
    SELECT COALESCE(group_concat(concat(`Positor`, ' ', `ST_ID`, ' ', COALESCE(`ST_NAM_Stage_Name`, '-'), ' ', COALESCE(CAST(`ST_NAM_Reliability` AS VARCHAR), '-'))
        ORDER BY `Positor` SEPARATOR ', '), '') AS shown
    FROM anchors.`lST_Stage` WHERE `ST_ID` = 501
) x;

-- c02 an assertion supersedes those at earlier changing times whatever its sign: Green from 2001, first asserted and
--     then denied, leaves nothing to show from 2001 on, and Red has to be asserted from 2001 to be shown again
INSERT INTO anchors.`ST_Stage` (`ST_ID`, `Metadata_ST`) VALUES (502, 0);
INSERT INTO attributes.`ST_NAM_Stage_Name_Posit` (`ST_NAM_ID`, `ST_NAM_ST_ID`, `ST_NAM_Stage_Name`, `ST_NAM_ChangedAt`) VALUES
    (201, 502, 'Red', '2000-01-01'), (202, 502, 'Green', '2001-01-01');
INSERT INTO attributes.`ST_NAM_Stage_Name_Annex` (`ST_NAM_ID`, `ST_NAM_PositedAt`, `ST_NAM_Positor`, `ST_NAM_Reliability`, `Metadata_ST_NAM`) VALUES
    (201, '2012-12-11', 0, 1, 0), (202, '2012-12-12', 0, 1, 0), (202, '2012-12-13', 0, -1, 0);
SELECT IF(shown = '502 -', 'PASS', 'FAIL'), 'c02 the latest view shows nothing after the denial', shown
FROM (
    SELECT COALESCE(group_concat(concat(`ST_ID`, ' ', COALESCE(`ST_NAM_Stage_Name`, '-')) SEPARATOR ', '), '') AS shown
    FROM anchors.`lST_Stage` WHERE `ST_ID` = 502 AND `Positor` = 0
) x;
SET @changingTimepoint = '2000-06-01';
SELECT IF(shown = '502 Red', 'PASS', 'FAIL'), 'c02 the point-in-time perspective shows Red before 2001', shown
FROM (
    SELECT COALESCE(group_concat(concat(`ST_ID`, ' ', COALESCE(`ST_NAM_Stage_Name`, '-')) SEPARATOR ', '), '') AS shown
    FROM anchors.`pST_Stage` WHERE `ST_ID` = 502 AND `Positor` = 0
) x;
SET @positor = 0, @changingTimepoint = '9999-12-31', @positingTimepoint = '9999-12-31', @assertion = '-';
SELECT IF(shown = '502 Green -1.00 -', 'PASS', 'FAIL'), 'c02 the time-traveling perspective shows the denial when asked for negative assertions', shown
FROM (
    SELECT COALESCE(group_concat(concat(`ST_ID`, ' ', COALESCE(`ST_NAM_Stage_Name`, '-'), ' ', COALESCE(CAST(`ST_NAM_Reliability` AS VARCHAR), '-'), ' ',
        COALESCE(`ST_NAM_Assertion`, '-')) SEPARATOR ', '), '') AS shown
    FROM anchors.`tST_Stage` WHERE `ST_ID` = 502
) x;
SET @positingTimepoint = '2012-12-12 12:00', @assertion = '+';
SELECT IF(shown = '502 Green', 'PASS', 'FAIL'), 'c02 the time-traveling perspective shows Green as known before the denial', shown
FROM (
    SELECT COALESCE(group_concat(concat(`ST_ID`, ' ', COALESCE(`ST_NAM_Stage_Name`, '-')) SEPARATOR ', '), '') AS shown
    FROM anchors.`tST_Stage` WHERE `ST_ID` = 502
) x;
INSERT INTO attributes.`ST_NAM_Stage_Name_Posit` (`ST_NAM_ID`, `ST_NAM_ST_ID`, `ST_NAM_Stage_Name`, `ST_NAM_ChangedAt`) VALUES (203, 502, 'Red', '2001-01-01');
INSERT INTO attributes.`ST_NAM_Stage_Name_Annex` (`ST_NAM_ID`, `ST_NAM_PositedAt`, `ST_NAM_Positor`, `ST_NAM_Reliability`, `Metadata_ST_NAM`) VALUES
    (203, '2012-12-14', 0, 1, 0);
SELECT IF(shown = '502 Red', 'PASS', 'FAIL'), 'c02 the latest view shows Red when it is asserted from 2001', shown
FROM (
    SELECT COALESCE(group_concat(concat(`ST_ID`, ' ', COALESCE(`ST_NAM_Stage_Name`, '-')) SEPARATOR ', '), '') AS shown
    FROM anchors.`lST_Stage` WHERE `ST_ID` = 502 AND `Positor` = 0
) x;

-- c03 a retraction supersedes nothing: with Green from 2001 retracted, Red from 2000 is shown
INSERT INTO anchors.`ST_Stage` (`ST_ID`, `Metadata_ST`) VALUES (503, 0);
INSERT INTO attributes.`ST_NAM_Stage_Name_Posit` (`ST_NAM_ID`, `ST_NAM_ST_ID`, `ST_NAM_Stage_Name`, `ST_NAM_ChangedAt`) VALUES
    (204, 503, 'Red', '2000-01-01'), (205, 503, 'Green', '2001-01-01');
INSERT INTO attributes.`ST_NAM_Stage_Name_Annex` (`ST_NAM_ID`, `ST_NAM_PositedAt`, `ST_NAM_Positor`, `ST_NAM_Reliability`, `Metadata_ST_NAM`) VALUES
    (204, '2012-12-11', 0, 1, 0), (205, '2012-12-12', 0, 1, 0), (205, '2012-12-13', 0, 0, 0);
SELECT IF(shown = '503 Red', 'PASS', 'FAIL'), 'c03 a retraction supersedes nothing', shown
FROM (
    SELECT COALESCE(group_concat(concat(`ST_ID`, ' ', COALESCE(`ST_NAM_Stage_Name`, '-')) SEPARATOR ', '), '') AS shown
    FROM anchors.`lST_Stage` WHERE `ST_ID` = 503 AND `Positor` = 0
) x;

-- c04 the difference perspective shows each changing time in the interval for each positor, with what is known now
--     about it
SET @intervalStart = '1999-01-01', @intervalEnd = '2021-12-31', @selection = NULL;
SELECT IF(shown = '0 501 2020-01-01 Hall, 0 502 2000-01-01 Red, 0 502 2001-01-01 Red, 0 503 2000-01-01 Red, 0 503 2001-01-01 Red, 1 501 2020-01-01 Salle', 'PASS', 'FAIL'),
    'c04 the difference perspective of an anchor', shown
FROM (
    SELECT COALESCE(group_concat(s ORDER BY s SEPARATOR ', '), '') AS shown
    FROM (
        SELECT DISTINCT concat(`Positor`, ' ', `ST_ID`, ' ', date_format(`inspectedTimepoint`, '%Y-%m-%d'), ' ', COALESCE(`ST_NAM_Stage_Name`, '-')) AS s
        FROM anchors.`dST_Stage` WHERE `ST_ID` BETWEEN 501 AND 503
    ) d
) x;

-- c05 a historized tie without identifiers is one to one, in the view of each positor
INSERT INTO anchors.`AC_Actor` (`AC_ID`, `Metadata_AC`) VALUES (601, 0), (602, 0), (603, 0);
INSERT INTO ties.`AC_partner_AC_with_ONG_currently_Posit` (`AC_partner_AC_with_ONG_currently_ID`, `AC_ID_partner`, `AC_ID_with`, `ONG_ID_currently`,
    `AC_partner_AC_with_ONG_currently_ChangedAt`) VALUES (201, 601, 602, 1, '2020-01-01'), (202, 601, 603, 1, '2021-01-01');
INSERT INTO ties.`AC_partner_AC_with_ONG_currently_Annex` (`AC_partner_AC_with_ONG_currently_ID`, `AC_partner_AC_with_ONG_currently_PositedAt`,
    `AC_partner_AC_with_ONG_currently_Positor`, `AC_partner_AC_with_ONG_currently_Reliability`, `Metadata_AC_partner_AC_with_ONG_currently`) VALUES
    (201, '2020-01-01', 0, 1, 0), (202, '2021-01-01', 0, 1, 0), (201, '2020-01-02', 1, 1, 0);
SELECT IF(shown = '0 601 603, 1 601 602', 'PASS', 'FAIL'), 'c05 a tie without identifiers, latest', shown
FROM (
    SELECT COALESCE(group_concat(concat(`Positor`, ' ', `AC_ID_partner`, ' ', `AC_ID_with`) ORDER BY `Positor` SEPARATOR ', '), '') AS shown
    FROM ties.`lAC_partner_AC_with_ONG_currently` WHERE `AC_ID_partner` = 601
) x;
SET @changingTimepoint = '2020-06-01';
SELECT IF(shown = '0 601 602, 1 601 602', 'PASS', 'FAIL'), 'c05 a tie without identifiers, at 2020-06-01', shown
FROM (
    SELECT COALESCE(group_concat(concat(`Positor`, ' ', `AC_ID_partner`, ' ', `AC_ID_with`) ORDER BY `Positor` SEPARATOR ', '), '') AS shown
    FROM ties.`pAC_partner_AC_with_ONG_currently` WHERE `AC_ID_partner` = 601
) x;
SET @intervalStart = '2020-01-01', @intervalEnd = '2021-12-31';
SELECT IF(shown = '0 2020-01-01 601 602, 0 2021-01-01 601 603, 1 2020-01-01 601 602', 'PASS', 'FAIL'), 'c05 a tie without identifiers, difference', shown
FROM (
    SELECT COALESCE(group_concat(concat(`Positor`, ' ', date_format(`inspectedTimepoint`, '%Y-%m-%d'), ' ', `AC_ID_partner`, ' ', `AC_ID_with`)
        ORDER BY `Positor`, `inspectedTimepoint` SEPARATOR ', '), '') AS shown
    FROM ties.`dAC_partner_AC_with_ONG_currently` WHERE `AC_ID_partner` = 601
) x;

-- c06 a historized tie with identifiers: a denial supersedes the earlier posit, in every perspective
INSERT INTO anchors.`PR_Program` (`PR_ID`, `Metadata_PR`) VALUES (607, 0);
INSERT INTO ties.`AC_part_PR_in_RAT_got_Posit` (`AC_part_PR_in_RAT_got_ID`, `AC_ID_part`, `PR_ID_in`, `RAT_ID_got`, `AC_part_PR_in_RAT_got_ChangedAt`) VALUES
    (203, 601, 607, 1, '2020-01-01'), (204, 601, 607, 2, '2021-01-01');
INSERT INTO ties.`AC_part_PR_in_RAT_got_Annex` (`AC_part_PR_in_RAT_got_ID`, `AC_part_PR_in_RAT_got_PositedAt`, `AC_part_PR_in_RAT_got_Positor`,
    `AC_part_PR_in_RAT_got_Reliability`, `Metadata_AC_part_PR_in_RAT_got`) VALUES
    (203, '2020-01-01', 0, 1, 0), (204, '2021-01-01', 0, 1, 0), (204, '2021-02-01', 0, -1, 0);
SELECT IF(shown = '', 'PASS', 'FAIL'), 'c06 a tie with identifiers, latest', shown
FROM (
    SELECT COALESCE(group_concat(concat(`AC_ID_part`, ' ', `PR_ID_in`, ' ', `got_RAT_Rating`) SEPARATOR ', '), '') AS shown
    FROM ties.`lAC_part_PR_in_RAT_got` WHERE `PR_ID_in` = 607 AND `Positor` = 0
) x;
SET @changingTimepoint = '2020-06-01';
SELECT IF(shown = '601 607 good', 'PASS', 'FAIL'), 'c06 a tie with identifiers, at 2020-06-01', shown
FROM (
    SELECT COALESCE(group_concat(concat(`AC_ID_part`, ' ', `PR_ID_in`, ' ', `got_RAT_Rating`) SEPARATOR ', '), '') AS shown
    FROM ties.`pAC_part_PR_in_RAT_got` WHERE `PR_ID_in` = 607 AND `Positor` = 0
) x;
SET @intervalStart = '2020-01-01', @intervalEnd = '2021-12-31';
SELECT IF(shown = '2020-01-01 601 607 good', 'PASS', 'FAIL'), 'c06 a tie with identifiers, difference', shown
FROM (
    SELECT COALESCE(group_concat(concat(date_format(`inspectedTimepoint`, '%Y-%m-%d'), ' ', `AC_ID_part`, ' ', `PR_ID_in`, ' ', `got_RAT_Rating`)
        ORDER BY `inspectedTimepoint` SEPARATOR ', '), '') AS shown
    FROM ties.`dAC_part_PR_in_RAT_got` WHERE `PR_ID_in` = 607 AND `Positor` = 0
) x;

-- c07 the perspectives of a nexus with a historized attribute
INSERT INTO anchors.`ST_Stage` (`ST_ID`, `Metadata_ST`) VALUES (507, 0);
INSERT INTO anchors.`PR_Program` (`PR_ID`, `Metadata_PR`) VALUES (507, 0);
INSERT INTO nexuses.`EV_Event` (`EV_ID`, `ST_ID_wasHeldAt`, `PR_ID_wasPlayed`, `ETY_ID_of`, `Metadata_EV`) VALUES (507, 507, 507, 1, 0);
INSERT INTO attributes.`EV_STA_Event_Status_Posit` (`EV_STA_ID`, `EV_STA_EV_ID`, `EV_STA_Event_Status`, `EV_STA_ChangedAt`) VALUES
    (207, 507, 'planned', '2020-01-01'), (208, 507, 'sold out', '2020-06-01');
INSERT INTO attributes.`EV_STA_Event_Status_Annex` (`EV_STA_ID`, `EV_STA_PositedAt`, `EV_STA_Positor`, `EV_STA_Reliability`, `Metadata_EV_STA`) VALUES
    (207, '2020-01-01', 0, 1, 0), (208, '2020-06-01', 0, 1, 0), (207, '2020-01-02', 1, 0.5, 0);
SELECT IF(shown = '0 507 premiere sold out, 1 507 premiere planned', 'PASS', 'FAIL'), 'c07 a nexus, latest', shown
FROM (
    SELECT COALESCE(group_concat(concat(`Positor`, ' ', `EV_ID`, ' ', COALESCE(`of_ETY_EventType`, '-'), ' ', COALESCE(`EV_STA_Event_Status`, '-'))
        ORDER BY `Positor` SEPARATOR ', '), '') AS shown
    FROM nexuses.`lEV_Event` WHERE `EV_ID` = 507
) x;
SET @intervalStart = '2020-01-01', @intervalEnd = '2020-12-31', @selection = NULL;
SELECT IF(shown = '0 2020-01-01 premiere planned, 0 2020-06-01 premiere sold out, 1 2020-01-01 premiere planned', 'PASS', 'FAIL'), 'c07 a nexus, difference', shown
FROM (
    SELECT COALESCE(group_concat(concat(`Positor`, ' ', date_format(`inspectedTimepoint`, '%Y-%m-%d'), ' ', COALESCE(`of_ETY_EventType`, '-'), ' ',
        COALESCE(`EV_STA_Event_Status`, '-')) ORDER BY `Positor`, `inspectedTimepoint` SEPARATOR ', '), '') AS shown
    FROM nexuses.`dEV_Event` WHERE `EV_ID` = 507
) x;
