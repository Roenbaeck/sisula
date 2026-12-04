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
-- 1st key of ST_Scen
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`key_ST_Scen_1st` AS
SELECT
    `ST`.`Positor` AS `Positor`,
    `ST`.`ST_ID` AS `ST_ID`,
    `ST`.`ST_LOC_Scen_Plats` AS `ST_LOC_Scen_Plats`,
    `ST`.`ST_LOC_Checksum` AS `ST_LOC_Checksum`
FROM
    `anchors`.`lST_Scen` `ST`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 1st key of ST_Scen
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`ic_key_ST_Scen_1st` AS
SELECT
    'key_ST_Scen_1st' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'ST_LOC_Checksum', CAST(`ST_LOC_Checksum` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `ST_ID`) AS `Occurrences`
FROM
    `anchors`.`key_ST_Scen_1st`
WHERE
    `ST_LOC_Checksum` IS NOT NULL
GROUP BY
    `Positor`,
    `ST_LOC_Checksum`
HAVING
    COUNT(DISTINCT `ST_ID`) > 1
UNION ALL
SELECT
    'key_ST_Scen_1st',
    'more than one natural key',
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'ST_ID', CAST(`ST_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `anchors`.`key_ST_Scen_1st`
GROUP BY
    `Positor`,
    `ST_ID`
HAVING
    COUNT(*) > 1;
-- Key view -----------------------------------------------------------------------------------------------------------
-- 2nd key of ST_Scen
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`key_ST_Scen_2nd` AS
SELECT
    `ST`.`Positor` AS `Positor`,
    `ST`.`ST_ID` AS `ST_ID`,
    `ST`.`ST_NAM_Scen_Namn` AS `ST_NAM_Scen_Namn`
FROM
    `anchors`.`lST_Scen` `ST`
;
-- Point-in-time key --------------------------------------------------------------------------------------------------
-- 2nd key of ST_Scen at @changingTimepoint
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`pkey_ST_Scen_2nd` AS
SELECT
    `ST`.`Positor` AS `Positor`,
    `ST`.`ST_ID` AS `ST_ID`,
    `ST`.`ST_NAM_Scen_Namn` AS `ST_NAM_Scen_Namn`
FROM
    `anchors`.`pST_Scen` `ST`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 2nd key of ST_Scen
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`ic_key_ST_Scen_2nd` AS
SELECT
    'key_ST_Scen_2nd' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'ST_NAM_Scen_Namn', CAST(`ST_NAM_Scen_Namn` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `ST_ID`) AS `Occurrences`
FROM
    `anchors`.`key_ST_Scen_2nd`
WHERE
    `ST_NAM_Scen_Namn` IS NOT NULL
GROUP BY
    `Positor`,
    `ST_NAM_Scen_Namn`
HAVING
    COUNT(DISTINCT `ST_ID`) > 1
UNION ALL
SELECT
    'key_ST_Scen_2nd',
    'more than one natural key',
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'ST_ID', CAST(`ST_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `anchors`.`key_ST_Scen_2nd`
GROUP BY
    `Positor`,
    `ST_ID`
HAVING
    COUNT(*) > 1;
-- Key view -----------------------------------------------------------------------------------------------------------
-- 1st key of AC_Skådespelare
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`key_AC_Skådespelare_1st` AS
SELECT
    `AC`.`Positor` AS `Positor`,
    `AC`.`AC_ID` AS `AC_ID`,
    `AC`.`AC_NAM_Skådespelare_Namn` AS `AC_NAM_Skådespelare_Namn`
FROM
    `anchors`.`lAC_Skådespelare` `AC`
;
-- Point-in-time key --------------------------------------------------------------------------------------------------
-- 1st key of AC_Skådespelare at @changingTimepoint
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`pkey_AC_Skådespelare_1st` AS
SELECT
    `AC`.`Positor` AS `Positor`,
    `AC`.`AC_ID` AS `AC_ID`,
    `AC`.`AC_NAM_Skådespelare_Namn` AS `AC_NAM_Skådespelare_Namn`
FROM
    `anchors`.`pAC_Skådespelare` `AC`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 1st key of AC_Skådespelare
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`ic_key_AC_Skådespelare_1st` AS
SELECT
    'key_AC_Skådespelare_1st' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'AC_NAM_Skådespelare_Namn', CAST(`AC_NAM_Skådespelare_Namn` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `AC_ID`) AS `Occurrences`
FROM
    `anchors`.`key_AC_Skådespelare_1st`
WHERE
    `AC_NAM_Skådespelare_Namn` IS NOT NULL
GROUP BY
    `Positor`,
    `AC_NAM_Skådespelare_Namn`
HAVING
    COUNT(DISTINCT `AC_ID`) > 1
UNION ALL
SELECT
    'key_AC_Skådespelare_1st',
    'more than one natural key',
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'AC_ID', CAST(`AC_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `anchors`.`key_AC_Skådespelare_1st`
GROUP BY
    `Positor`,
    `AC_ID`
HAVING
    COUNT(*) > 1;
-- Key view -----------------------------------------------------------------------------------------------------------
-- 1st key of PR_Föreställning
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`key_PR_Föreställning_1st` AS
SELECT
    `PR`.`Positor` AS `Positor`,
    `PR`.`PR_ID` AS `PR_ID`,
    `PR`.`PR_NAM_Föreställning_Namn` AS `PR_NAM_Föreställning_Namn`
FROM
    `anchors`.`lPR_Föreställning` `PR`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 1st key of PR_Föreställning
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`ic_key_PR_Föreställning_1st` AS
SELECT
    'key_PR_Föreställning_1st' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'PR_NAM_Föreställning_Namn', CAST(`PR_NAM_Föreställning_Namn` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `PR_ID`) AS `Occurrences`
FROM
    `anchors`.`key_PR_Föreställning_1st`
WHERE
    `PR_NAM_Föreställning_Namn` IS NOT NULL
GROUP BY
    `Positor`,
    `PR_NAM_Föreställning_Namn`
HAVING
    COUNT(DISTINCT `PR_ID`) > 1
UNION ALL
SELECT
    'key_PR_Föreställning_1st',
    'more than one natural key',
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'PR_ID', CAST(`PR_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `anchors`.`key_PR_Föreställning_1st`
GROUP BY
    `Positor`,
    `PR_ID`
HAVING
    COUNT(*) > 1;
-- Key view -----------------------------------------------------------------------------------------------------------
-- 1st key of EV_Händelse
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `nexuses`.`key_EV_Händelse_1st` AS
SELECT
    `EV`.`Positor` AS `Positor`,
    `EV`.`EV_ID` AS `EV_ID`,
    `EV`.`EV_DAT_Händelse_Datum` AS `EV_DAT_Händelse_Datum`,
    `s2`.`ST_LOC_Scen_Plats` AS `hölls_ST_LOC_Scen_Plats`,
    `s2`.`ST_LOC_Checksum` AS `hölls_ST_LOC_Checksum`,
    `s4`.`PR_NAM_Föreställning_Namn` AS `spelades_PR_NAM_Föreställning_Namn`
FROM
    `nexuses`.`lEV_Händelse` `EV`
LEFT JOIN
    `anchors`.`lST_Scen` `s2`
ON
    `s2`.`ST_ID` = `EV`.`ST_ID_hölls`
AND
    `s2`.`Positor` = `EV`.`Positor`
LEFT JOIN
    `anchors`.`lPR_Föreställning` `s4`
ON
    `s4`.`PR_ID` = `EV`.`PR_ID_spelades`
AND
    `s4`.`Positor` = `EV`.`Positor`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 1st key of EV_Händelse
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `nexuses`.`ic_key_EV_Händelse_1st` AS
SELECT
    'key_EV_Händelse_1st' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'EV_DAT_Händelse_Datum', CAST(`EV_DAT_Händelse_Datum` AS VARCHAR),
        'hölls_ST_LOC_Checksum', CAST(`hölls_ST_LOC_Checksum` AS VARCHAR),
        'spelades_PR_NAM_Föreställning_Namn', CAST(`spelades_PR_NAM_Föreställning_Namn` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `EV_ID`) AS `Occurrences`
FROM
    `nexuses`.`key_EV_Händelse_1st`
WHERE
    `EV_DAT_Händelse_Datum` IS NOT NULL
AND
    `hölls_ST_LOC_Checksum` IS NOT NULL
AND
    `spelades_PR_NAM_Föreställning_Namn` IS NOT NULL
GROUP BY
    `Positor`,
    `EV_DAT_Händelse_Datum`,
    `hölls_ST_LOC_Checksum`,
    `spelades_PR_NAM_Föreställning_Namn`
HAVING
    COUNT(DISTINCT `EV_ID`) > 1
UNION ALL
SELECT
    'key_EV_Händelse_1st',
    'more than one natural key',
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'EV_ID', CAST(`EV_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `nexuses`.`key_EV_Händelse_1st`
GROUP BY
    `Positor`,
    `EV_ID`
HAVING
    COUNT(*) > 1;
