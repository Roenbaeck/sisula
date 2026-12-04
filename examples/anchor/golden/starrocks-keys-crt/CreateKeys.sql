-- NATURAL KEYS -------------------------------------------------------------------------------------------------------
--
-- A natural key is a route in the model: the values that identify an anchor or a nexus, reached from it through its
-- attributes, its roles and ties (see naturalKeys() in Helpers.js for the rules a route follows). For each route of
-- each anchor and nexus there is
--
--   key_<anchor or nexus>_<route>          the key of every identity, from the latest values, with one column for
--                                          each value; a value with a checksum is followed by the checksum, which is
--                                          what it is matched on
--   pkey_<anchor or nexus>_<route>         the key of every identity at @changingTimepoint, from the point-in-time
--                                          perspectives, for a route that passes something historized, since its key
--                                          can change (on other databases a function that takes the time)
--   ic_key_<anchor or nexus>_<route>       the keys that more than one identity has, and the identities that have
--                                          more than one key; part of IntegrityViolations
--
-- Nothing makes a key unique, so a lookup through a key view can find more than one identity when ic_key_ is not empty.
-- Every key is per positor, as the perspectives are.
--
-- Key view -----------------------------------------------------------------------------------------------------------
-- 1st key of PN_Person
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`key_PN_Person_1st` AS
SELECT
    p.`Positor` AS `Positor`,
    `PN`.`PN_ID` AS `PN_ID`,
    `s2`.`AC_NAM_Actor_Name` AS `subset_AC_NAM_Actor_Name`
FROM
    `public`.`_Positor` p
CROSS JOIN
    `public`.`PN_Person` `PN`
LEFT JOIN
    `public`.`lAC_subset_PN_of` `s1`
ON
    `s1`.`PN_ID_of` = `PN`.`PN_ID`
AND
    `s1`.`Positor` = p.`Positor`
LEFT JOIN
    `public`.`lAC_Actor` `s2`
ON
    `s2`.`AC_ID` = `s1`.`AC_ID_subset`
AND
    `s2`.`Positor` = p.`Positor`
;
-- Point-in-time key --------------------------------------------------------------------------------------------------
-- 1st key of PN_Person at @changingTimepoint
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`pkey_PN_Person_1st` AS
SELECT
    p.`Positor` AS `Positor`,
    `PN`.`PN_ID` AS `PN_ID`,
    `s2`.`AC_NAM_Actor_Name` AS `subset_AC_NAM_Actor_Name`
FROM
    `public`.`_Positor` p
CROSS JOIN
    `public`.`PN_Person` `PN`
LEFT JOIN
    `public`.`pAC_subset_PN_of` `s1`
ON
    `s1`.`PN_ID_of` = `PN`.`PN_ID`
AND
    `s1`.`Positor` = p.`Positor`
LEFT JOIN
    `public`.`pAC_Actor` `s2`
ON
    `s2`.`AC_ID` = `s1`.`AC_ID_subset`
AND
    `s2`.`Positor` = p.`Positor`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 1st key of PN_Person
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`ic_key_PN_Person_1st` AS
SELECT
    'key_PN_Person_1st' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'subset_AC_NAM_Actor_Name', CAST(`subset_AC_NAM_Actor_Name` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `PN_ID`) AS `Occurrences`
FROM
    `public`.`key_PN_Person_1st`
WHERE
    `subset_AC_NAM_Actor_Name` IS NOT NULL
GROUP BY
    `Positor`,
    `subset_AC_NAM_Actor_Name`
HAVING
    COUNT(DISTINCT `PN_ID`) > 1
UNION ALL
SELECT
    'key_PN_Person_1st',
    'more than one natural key',
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'PN_ID', CAST(`PN_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `public`.`key_PN_Person_1st`
GROUP BY
    `Positor`,
    `PN_ID`
HAVING
    COUNT(*) > 1;
-- Key view -----------------------------------------------------------------------------------------------------------
-- 1st key of ST_Stage
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`key_ST_Stage_1st` AS
SELECT
    `ST`.`Positor` AS `Positor`,
    `ST`.`ST_ID` AS `ST_ID`,
    `ST`.`ST_LOC_Stage_Location` AS `ST_LOC_Stage_Location`,
    `ST`.`ST_LOC_Checksum` AS `ST_LOC_Checksum`
FROM
    `public`.`lST_Stage` `ST`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 1st key of ST_Stage
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`ic_key_ST_Stage_1st` AS
SELECT
    'key_ST_Stage_1st' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'ST_LOC_Checksum', CAST(`ST_LOC_Checksum` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `ST_ID`) AS `Occurrences`
FROM
    `public`.`key_ST_Stage_1st`
WHERE
    `ST_LOC_Checksum` IS NOT NULL
GROUP BY
    `Positor`,
    `ST_LOC_Checksum`
HAVING
    COUNT(DISTINCT `ST_ID`) > 1
UNION ALL
SELECT
    'key_ST_Stage_1st',
    'more than one natural key',
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'ST_ID', CAST(`ST_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `public`.`key_ST_Stage_1st`
GROUP BY
    `Positor`,
    `ST_ID`
HAVING
    COUNT(*) > 1;
-- Key view -----------------------------------------------------------------------------------------------------------
-- 2nd key of ST_Stage
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`key_ST_Stage_2nd` AS
SELECT
    `ST`.`Positor` AS `Positor`,
    `ST`.`ST_ID` AS `ST_ID`,
    `ST`.`ST_NAM_Stage_Name` AS `ST_NAM_Stage_Name`
FROM
    `public`.`lST_Stage` `ST`
;
-- Point-in-time key --------------------------------------------------------------------------------------------------
-- 2nd key of ST_Stage at @changingTimepoint
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`pkey_ST_Stage_2nd` AS
SELECT
    `ST`.`Positor` AS `Positor`,
    `ST`.`ST_ID` AS `ST_ID`,
    `ST`.`ST_NAM_Stage_Name` AS `ST_NAM_Stage_Name`
FROM
    `public`.`pST_Stage` `ST`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 2nd key of ST_Stage
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`ic_key_ST_Stage_2nd` AS
SELECT
    'key_ST_Stage_2nd' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'ST_NAM_Stage_Name', CAST(`ST_NAM_Stage_Name` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `ST_ID`) AS `Occurrences`
FROM
    `public`.`key_ST_Stage_2nd`
WHERE
    `ST_NAM_Stage_Name` IS NOT NULL
GROUP BY
    `Positor`,
    `ST_NAM_Stage_Name`
HAVING
    COUNT(DISTINCT `ST_ID`) > 1
UNION ALL
SELECT
    'key_ST_Stage_2nd',
    'more than one natural key',
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'ST_ID', CAST(`ST_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `public`.`key_ST_Stage_2nd`
GROUP BY
    `Positor`,
    `ST_ID`
HAVING
    COUNT(*) > 1;
-- Key view -----------------------------------------------------------------------------------------------------------
-- 3rd key of ST_Stage
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`key_ST_Stage_3rd` AS
SELECT
    `ST`.`Positor` AS `Positor`,
    `ST`.`ST_ID` AS `ST_ID`,
    `ST`.`ST_MIN_UTL_Utilization` AS `ST_MIN_UTL_Utilization`,
    `ST`.`ST_NAM_Stage_Name` AS `ST_NAM_Stage_Name`
FROM
    `public`.`lST_Stage` `ST`
;
-- Point-in-time key --------------------------------------------------------------------------------------------------
-- 3rd key of ST_Stage at @changingTimepoint
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`pkey_ST_Stage_3rd` AS
SELECT
    `ST`.`Positor` AS `Positor`,
    `ST`.`ST_ID` AS `ST_ID`,
    `ST`.`ST_MIN_UTL_Utilization` AS `ST_MIN_UTL_Utilization`,
    `ST`.`ST_NAM_Stage_Name` AS `ST_NAM_Stage_Name`
FROM
    `public`.`pST_Stage` `ST`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 3rd key of ST_Stage
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`ic_key_ST_Stage_3rd` AS
SELECT
    'key_ST_Stage_3rd' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'ST_MIN_UTL_Utilization', CAST(`ST_MIN_UTL_Utilization` AS VARCHAR),
        'ST_NAM_Stage_Name', CAST(`ST_NAM_Stage_Name` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `ST_ID`) AS `Occurrences`
FROM
    `public`.`key_ST_Stage_3rd`
WHERE
    `ST_MIN_UTL_Utilization` IS NOT NULL
AND
    `ST_NAM_Stage_Name` IS NOT NULL
GROUP BY
    `Positor`,
    `ST_MIN_UTL_Utilization`,
    `ST_NAM_Stage_Name`
HAVING
    COUNT(DISTINCT `ST_ID`) > 1
UNION ALL
SELECT
    'key_ST_Stage_3rd',
    'more than one natural key',
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'ST_ID', CAST(`ST_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `public`.`key_ST_Stage_3rd`
GROUP BY
    `Positor`,
    `ST_ID`
HAVING
    COUNT(*) > 1;
-- Key view -----------------------------------------------------------------------------------------------------------
-- 4th key of ST_Stage
-- Note: ST_Stage can be wasHeldAt in more than one EV_Event, so an identity can have more than one key
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`key_ST_Stage_4th` AS
SELECT
    `ST`.`Positor` AS `Positor`,
    `ST`.`ST_ID` AS `ST_ID`,
    `s1`.`EV_DAT_Event_Date` AS `wasHeldAt_EV_DAT_Event_Date`
FROM
    `public`.`lST_Stage` `ST`
LEFT JOIN
    `public`.`lEV_Event` `s1`
ON
    `s1`.`ST_ID_wasHeldAt` = `ST`.`ST_ID`
AND
    `s1`.`Positor` = `ST`.`Positor`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 4th key of ST_Stage
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`ic_key_ST_Stage_4th` AS
SELECT
    'key_ST_Stage_4th' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'wasHeldAt_EV_DAT_Event_Date', CAST(`wasHeldAt_EV_DAT_Event_Date` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `ST_ID`) AS `Occurrences`
FROM
    `public`.`key_ST_Stage_4th`
WHERE
    `wasHeldAt_EV_DAT_Event_Date` IS NOT NULL
GROUP BY
    `Positor`,
    `wasHeldAt_EV_DAT_Event_Date`
HAVING
    COUNT(DISTINCT `ST_ID`) > 1
UNION ALL
SELECT
    'key_ST_Stage_4th',
    'more than one natural key',
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'ST_ID', CAST(`ST_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `public`.`key_ST_Stage_4th`
GROUP BY
    `Positor`,
    `ST_ID`
HAVING
    COUNT(*) > 1;
-- The 5th key of ST_Stage is not generated: more than one element is stop 1
-- Key view -----------------------------------------------------------------------------------------------------------
-- 1st key of AC_Actor
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`key_AC_Actor_1st` AS
SELECT
    `AC`.`Positor` AS `Positor`,
    `AC`.`AC_ID` AS `AC_ID`,
    `AC`.`AC_NAM_Actor_Name` AS `AC_NAM_Actor_Name`
FROM
    `public`.`lAC_Actor` `AC`
;
-- Point-in-time key --------------------------------------------------------------------------------------------------
-- 1st key of AC_Actor at @changingTimepoint
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`pkey_AC_Actor_1st` AS
SELECT
    `AC`.`Positor` AS `Positor`,
    `AC`.`AC_ID` AS `AC_ID`,
    `AC`.`AC_NAM_Actor_Name` AS `AC_NAM_Actor_Name`
FROM
    `public`.`pAC_Actor` `AC`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 1st key of AC_Actor
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`ic_key_AC_Actor_1st` AS
SELECT
    'key_AC_Actor_1st' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'AC_NAM_Actor_Name', CAST(`AC_NAM_Actor_Name` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `AC_ID`) AS `Occurrences`
FROM
    `public`.`key_AC_Actor_1st`
WHERE
    `AC_NAM_Actor_Name` IS NOT NULL
GROUP BY
    `Positor`,
    `AC_NAM_Actor_Name`
HAVING
    COUNT(DISTINCT `AC_ID`) > 1
UNION ALL
SELECT
    'key_AC_Actor_1st',
    'more than one natural key',
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'AC_ID', CAST(`AC_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `public`.`key_AC_Actor_1st`
GROUP BY
    `Positor`,
    `AC_ID`
HAVING
    COUNT(*) > 1;
-- Key view -----------------------------------------------------------------------------------------------------------
-- 2nd key of AC_Actor
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`key_AC_Actor_2nd` AS
SELECT
    `AC`.`Positor` AS `Positor`,
    `AC`.`AC_ID` AS `AC_ID`,
    `s2`.`AC_NAM_Actor_Name` AS `with_AC_NAM_Actor_Name`
FROM
    `public`.`lAC_Actor` `AC`
LEFT JOIN
    `public`.`lAC_partner_AC_with_ONG_currently` `s1`
ON
    `s1`.`AC_ID_partner` = `AC`.`AC_ID`
AND
    `s1`.`Positor` = `AC`.`Positor`
LEFT JOIN
    `public`.`lAC_Actor` `s2`
ON
    `s2`.`AC_ID` = `s1`.`AC_ID_with`
AND
    `s2`.`Positor` = `AC`.`Positor`
;
-- Point-in-time key --------------------------------------------------------------------------------------------------
-- 2nd key of AC_Actor at @changingTimepoint
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`pkey_AC_Actor_2nd` AS
SELECT
    `AC`.`Positor` AS `Positor`,
    `AC`.`AC_ID` AS `AC_ID`,
    `s2`.`AC_NAM_Actor_Name` AS `with_AC_NAM_Actor_Name`
FROM
    `public`.`pAC_Actor` `AC`
LEFT JOIN
    `public`.`pAC_partner_AC_with_ONG_currently` `s1`
ON
    `s1`.`AC_ID_partner` = `AC`.`AC_ID`
AND
    `s1`.`Positor` = `AC`.`Positor`
LEFT JOIN
    `public`.`pAC_Actor` `s2`
ON
    `s2`.`AC_ID` = `s1`.`AC_ID_with`
AND
    `s2`.`Positor` = `AC`.`Positor`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 2nd key of AC_Actor
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`ic_key_AC_Actor_2nd` AS
SELECT
    'key_AC_Actor_2nd' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'with_AC_NAM_Actor_Name', CAST(`with_AC_NAM_Actor_Name` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `AC_ID`) AS `Occurrences`
FROM
    `public`.`key_AC_Actor_2nd`
WHERE
    `with_AC_NAM_Actor_Name` IS NOT NULL
GROUP BY
    `Positor`,
    `with_AC_NAM_Actor_Name`
HAVING
    COUNT(DISTINCT `AC_ID`) > 1
UNION ALL
SELECT
    'key_AC_Actor_2nd',
    'more than one natural key',
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'AC_ID', CAST(`AC_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `public`.`key_AC_Actor_2nd`
GROUP BY
    `Positor`,
    `AC_ID`
HAVING
    COUNT(*) > 1;
-- Key view -----------------------------------------------------------------------------------------------------------
-- 3rd key of AC_Actor
-- Note: AC_parent_AC_child_PAT_having has identifiers other than parent, so it can lead to more than one child and an identity to more than one key
-- Note: AC_part_PR_in_RAT_got has identifiers other than part, so it can lead to more than one in and an identity to more than one key
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`key_AC_Actor_3rd` AS
SELECT
    `AC`.`Positor` AS `Positor`,
    `AC`.`AC_ID` AS `AC_ID`,
    `s4`.`PR_NAM_Program_Name` AS `child_in_PR_NAM_Program_Name`
FROM
    `public`.`lAC_Actor` `AC`
LEFT JOIN
    `public`.`lAC_parent_AC_child_PAT_having` `s1`
ON
    `s1`.`AC_ID_parent` = `AC`.`AC_ID`
AND
    `s1`.`Positor` = `AC`.`Positor`
LEFT JOIN
    `public`.`lAC_part_PR_in_RAT_got` `s3`
ON
    `s3`.`AC_ID_part` = `s1`.`AC_ID_child`
AND
    `s3`.`Positor` = `AC`.`Positor`
LEFT JOIN
    `public`.`lPR_Program` `s4`
ON
    `s4`.`PR_ID` = `s3`.`PR_ID_in`
AND
    `s4`.`Positor` = `AC`.`Positor`
;
-- Point-in-time key --------------------------------------------------------------------------------------------------
-- 3rd key of AC_Actor at @changingTimepoint
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`pkey_AC_Actor_3rd` AS
SELECT
    `AC`.`Positor` AS `Positor`,
    `AC`.`AC_ID` AS `AC_ID`,
    `s4`.`PR_NAM_Program_Name` AS `child_in_PR_NAM_Program_Name`
FROM
    `public`.`pAC_Actor` `AC`
LEFT JOIN
    `public`.`pAC_parent_AC_child_PAT_having` `s1`
ON
    `s1`.`AC_ID_parent` = `AC`.`AC_ID`
AND
    `s1`.`Positor` = `AC`.`Positor`
LEFT JOIN
    `public`.`pAC_part_PR_in_RAT_got` `s3`
ON
    `s3`.`AC_ID_part` = `s1`.`AC_ID_child`
AND
    `s3`.`Positor` = `AC`.`Positor`
LEFT JOIN
    `public`.`pPR_Program` `s4`
ON
    `s4`.`PR_ID` = `s3`.`PR_ID_in`
AND
    `s4`.`Positor` = `AC`.`Positor`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 3rd key of AC_Actor
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`ic_key_AC_Actor_3rd` AS
SELECT
    'key_AC_Actor_3rd' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'child_in_PR_NAM_Program_Name', CAST(`child_in_PR_NAM_Program_Name` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `AC_ID`) AS `Occurrences`
FROM
    `public`.`key_AC_Actor_3rd`
WHERE
    `child_in_PR_NAM_Program_Name` IS NOT NULL
GROUP BY
    `Positor`,
    `child_in_PR_NAM_Program_Name`
HAVING
    COUNT(DISTINCT `AC_ID`) > 1
UNION ALL
SELECT
    'key_AC_Actor_3rd',
    'more than one natural key',
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'AC_ID', CAST(`AC_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `public`.`key_AC_Actor_3rd`
GROUP BY
    `Positor`,
    `AC_ID`
HAVING
    COUNT(*) > 1;
-- The 4th key of AC_Actor is not generated: stop 1: ST_NAM_Stage_Name is not an attribute of AC_Actor
-- Key view -----------------------------------------------------------------------------------------------------------
-- 1st key of PR_Program
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`key_PR_Program_1st` AS
SELECT
    `PR`.`Positor` AS `Positor`,
    `PR`.`PR_ID` AS `PR_ID`,
    `PR`.`PR_NAM_Program_Name` AS `PR_NAM_Program_Name`
FROM
    `public`.`lPR_Program` `PR`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 1st key of PR_Program
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`ic_key_PR_Program_1st` AS
SELECT
    'key_PR_Program_1st' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'PR_NAM_Program_Name', CAST(`PR_NAM_Program_Name` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `PR_ID`) AS `Occurrences`
FROM
    `public`.`key_PR_Program_1st`
WHERE
    `PR_NAM_Program_Name` IS NOT NULL
GROUP BY
    `Positor`,
    `PR_NAM_Program_Name`
HAVING
    COUNT(DISTINCT `PR_ID`) > 1
UNION ALL
SELECT
    'key_PR_Program_1st',
    'more than one natural key',
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'PR_ID', CAST(`PR_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `public`.`key_PR_Program_1st`
GROUP BY
    `Positor`,
    `PR_ID`
HAVING
    COUNT(*) > 1;
-- Key view -----------------------------------------------------------------------------------------------------------
-- 2nd key of PR_Program
-- Note: AC_part_PR_in_RAT_got has identifiers other than in, so it can lead to more than one got and an identity to more than one key
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`key_PR_Program_2nd` AS
SELECT
    `PR`.`Positor` AS `Positor`,
    `PR`.`PR_ID` AS `PR_ID`,
    `s1`.`got_RAT_Rating` AS `got_RAT_Rating`
FROM
    `public`.`lPR_Program` `PR`
LEFT JOIN
    `public`.`lAC_part_PR_in_RAT_got` `s1`
ON
    `s1`.`PR_ID_in` = `PR`.`PR_ID`
AND
    `s1`.`Positor` = `PR`.`Positor`
;
-- Point-in-time key --------------------------------------------------------------------------------------------------
-- 2nd key of PR_Program at @changingTimepoint
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`pkey_PR_Program_2nd` AS
SELECT
    `PR`.`Positor` AS `Positor`,
    `PR`.`PR_ID` AS `PR_ID`,
    `s1`.`got_RAT_Rating` AS `got_RAT_Rating`
FROM
    `public`.`pPR_Program` `PR`
LEFT JOIN
    `public`.`pAC_part_PR_in_RAT_got` `s1`
ON
    `s1`.`PR_ID_in` = `PR`.`PR_ID`
AND
    `s1`.`Positor` = `PR`.`Positor`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 2nd key of PR_Program
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`ic_key_PR_Program_2nd` AS
SELECT
    'key_PR_Program_2nd' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'got_RAT_Rating', CAST(`got_RAT_Rating` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `PR_ID`) AS `Occurrences`
FROM
    `public`.`key_PR_Program_2nd`
WHERE
    `got_RAT_Rating` IS NOT NULL
GROUP BY
    `Positor`,
    `got_RAT_Rating`
HAVING
    COUNT(DISTINCT `PR_ID`) > 1
UNION ALL
SELECT
    'key_PR_Program_2nd',
    'more than one natural key',
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'PR_ID', CAST(`PR_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `public`.`key_PR_Program_2nd`
GROUP BY
    `Positor`,
    `PR_ID`
HAVING
    COUNT(*) > 1;
-- The 3rd key of PR_Program is not generated: branch 1 does not end in a value, an attribute or a knot
-- Key view -----------------------------------------------------------------------------------------------------------
-- 1st key of EV_Event
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`key_EV_Event_1st` AS
SELECT
    `EV`.`Positor` AS `Positor`,
    `EV`.`EV_ID` AS `EV_ID`,
    `EV`.`EV_DAT_Event_Date` AS `EV_DAT_Event_Date`,
    `s2`.`ST_LOC_Stage_Location` AS `wasHeldAt_ST_LOC_Stage_Location`,
    `s2`.`ST_LOC_Checksum` AS `wasHeldAt_ST_LOC_Checksum`,
    `s4`.`PR_NAM_Program_Name` AS `wasPlayed_PR_NAM_Program_Name`
FROM
    `public`.`lEV_Event` `EV`
LEFT JOIN
    `public`.`lST_Stage` `s2`
ON
    `s2`.`ST_ID` = `EV`.`ST_ID_wasHeldAt`
AND
    `s2`.`Positor` = `EV`.`Positor`
LEFT JOIN
    `public`.`lPR_Program` `s4`
ON
    `s4`.`PR_ID` = `EV`.`PR_ID_wasPlayed`
AND
    `s4`.`Positor` = `EV`.`Positor`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 1st key of EV_Event
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`ic_key_EV_Event_1st` AS
SELECT
    'key_EV_Event_1st' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'EV_DAT_Event_Date', CAST(`EV_DAT_Event_Date` AS VARCHAR),
        'wasHeldAt_ST_LOC_Checksum', CAST(`wasHeldAt_ST_LOC_Checksum` AS VARCHAR),
        'wasPlayed_PR_NAM_Program_Name', CAST(`wasPlayed_PR_NAM_Program_Name` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `EV_ID`) AS `Occurrences`
FROM
    `public`.`key_EV_Event_1st`
WHERE
    `EV_DAT_Event_Date` IS NOT NULL
AND
    `wasHeldAt_ST_LOC_Checksum` IS NOT NULL
AND
    `wasPlayed_PR_NAM_Program_Name` IS NOT NULL
GROUP BY
    `Positor`,
    `EV_DAT_Event_Date`,
    `wasHeldAt_ST_LOC_Checksum`,
    `wasPlayed_PR_NAM_Program_Name`
HAVING
    COUNT(DISTINCT `EV_ID`) > 1
UNION ALL
SELECT
    'key_EV_Event_1st',
    'more than one natural key',
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'EV_ID', CAST(`EV_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `public`.`key_EV_Event_1st`
GROUP BY
    `Positor`,
    `EV_ID`
HAVING
    COUNT(*) > 1;
-- Key view -----------------------------------------------------------------------------------------------------------
-- 2nd key of EV_Event
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`key_EV_Event_2nd` AS
SELECT
    `EV`.`Positor` AS `Positor`,
    `EV`.`EV_ID` AS `EV_ID`,
    `EV`.`of_ETY_EventType` AS `of_ETY_EventType`,
    `EV`.`EV_DAT_Event_Date` AS `EV_DAT_Event_Date`
FROM
    `public`.`lEV_Event` `EV`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 2nd key of EV_Event
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`ic_key_EV_Event_2nd` AS
SELECT
    'key_EV_Event_2nd' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'of_ETY_EventType', CAST(`of_ETY_EventType` AS VARCHAR),
        'EV_DAT_Event_Date', CAST(`EV_DAT_Event_Date` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `EV_ID`) AS `Occurrences`
FROM
    `public`.`key_EV_Event_2nd`
WHERE
    `of_ETY_EventType` IS NOT NULL
AND
    `EV_DAT_Event_Date` IS NOT NULL
GROUP BY
    `Positor`,
    `of_ETY_EventType`,
    `EV_DAT_Event_Date`
HAVING
    COUNT(DISTINCT `EV_ID`) > 1
UNION ALL
SELECT
    'key_EV_Event_2nd',
    'more than one natural key',
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'EV_ID', CAST(`EV_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `public`.`key_EV_Event_2nd`
GROUP BY
    `Positor`,
    `EV_ID`
HAVING
    COUNT(*) > 1;
-- Key view -----------------------------------------------------------------------------------------------------------
-- 3rd key of EV_Event
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`key_EV_Event_3rd` AS
SELECT
    `EV`.`Positor` AS `Positor`,
    `EV`.`EV_ID` AS `EV_ID`,
    `s2`.`PR_NAM_Program_Name` AS `content_PR_NAM_Program_Name`
FROM
    `public`.`lEV_Event` `EV`
LEFT JOIN
    `public`.`lPR_content_ST_location_EV_of` `s1`
ON
    `s1`.`EV_ID_of` = `EV`.`EV_ID`
AND
    `s1`.`Positor` = `EV`.`Positor`
LEFT JOIN
    `public`.`lPR_Program` `s2`
ON
    `s2`.`PR_ID` = `s1`.`PR_ID_content`
AND
    `s2`.`Positor` = `EV`.`Positor`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 3rd key of EV_Event
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `public`.`ic_key_EV_Event_3rd` AS
SELECT
    'key_EV_Event_3rd' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'content_PR_NAM_Program_Name', CAST(`content_PR_NAM_Program_Name` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `EV_ID`) AS `Occurrences`
FROM
    `public`.`key_EV_Event_3rd`
WHERE
    `content_PR_NAM_Program_Name` IS NOT NULL
GROUP BY
    `Positor`,
    `content_PR_NAM_Program_Name`
HAVING
    COUNT(DISTINCT `EV_ID`) > 1
UNION ALL
SELECT
    'key_EV_Event_3rd',
    'more than one natural key',
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'EV_ID', CAST(`EV_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `public`.`key_EV_Event_3rd`
GROUP BY
    `Positor`,
    `EV_ID`
HAVING
    COUNT(*) > 1;
-- The 4th key of EV_Event is not generated: stop 1: a tie takes two stops in a row in one branch, the role it is entered by and the role it is left by
-- The 5th key of EV_Event is not generated: stop 1 is on the knot ETY_EventType, which a route reaches through a knotted attribute or a knot role instead
