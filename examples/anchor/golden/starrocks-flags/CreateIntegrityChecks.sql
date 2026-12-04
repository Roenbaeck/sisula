-- INTEGRITY CHECKS ---------------------------------------------------------------------------------------------------
--
-- Every table is a Primary Key table, so a key is never stored twice: a row with a key that is there already replaces
-- it. StarRocks does not enforce the unique and foreign keys that the tables declare in their properties, which only tell
-- the optimizer what it may assume. A violation is therefore not an error, but wrong results. A table that declares
-- something that can be broken has a view, ic_<table>, that returns the rows that break it:
--
--   duplicate unique key                          the value of a knot, or the anchor of a tie that is one to one,
--                                                 more than once
--   no row in <table> for <column>                a reference to a row that does not exist
--   restatement                                   in an attribute or a tie that may not store them, a value
--                                                 that is the same as the one before it in changing time
--
-- A view that returns nothing has nothing wrong. IntegrityViolations is all of them together; it reads every table.
-- It also has the checks of the natural keys, ic_key_<anchor or nexus>_<route>, which are made with the keys: a key
-- that more than one identity has (duplicate natural key), and an identity with more than one key (more than one
-- natural key).
--
--   Construct     the table
--   Violation     what is wrong
--   ViolationKey  the key of the rows, as a JSON object of column and value (as text: a date or time cannot be a JSON value)
--   Occurrences   how many rows
--
-- The orphan checks join to the table that is referred to and look for the rows without a match. They use a
-- column of the referred table in the WHERE clause, so a foreign key cannot make the optimizer drop the join.
--
-- The checks of a unique key count with a window, not with a GROUP BY. The optimizer takes a declared unique key to be
-- true, so a GROUP BY of it is one row for each group, and COUNT(*) is 1: the check would find nothing, whatever is
-- stored. A window is not changed so, and of each group that is there more than once, the first row is shown.
--
-- PAT_ParentalType integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_PAT_ParentalType` AS
SELECT
    'PAT_ParentalType' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('PAT_ParentalType', CAST(d.`PAT_ParentalType` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `PAT_ParentalType`,
        COUNT(*) OVER (PARTITION BY `PAT_ParentalType`) AS `occurrences`,
        row_number() OVER (PARTITION BY `PAT_ParentalType` ORDER BY `PAT_ID`) AS `occurrence`
    FROM
        `knots`.`PAT_ParentalType`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- GEN_Gender integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_GEN_Gender` AS
SELECT
    'GEN_Gender' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('GEN_Checksum', CAST(d.`GEN_Checksum` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `GEN_Checksum`,
        COUNT(*) OVER (PARTITION BY `GEN_Checksum`) AS `occurrences`,
        row_number() OVER (PARTITION BY `GEN_Checksum` ORDER BY `GEN_ID`) AS `occurrence`
    FROM
        `knots`.`GEN_Gender`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- PLV_ProfessionalLevel integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_PLV_ProfessionalLevel` AS
SELECT
    'PLV_ProfessionalLevel' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('PLV_Checksum', CAST(d.`PLV_Checksum` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `PLV_Checksum`,
        COUNT(*) OVER (PARTITION BY `PLV_Checksum`) AS `occurrences`,
        row_number() OVER (PARTITION BY `PLV_Checksum` ORDER BY `PLV_ID`) AS `occurrence`
    FROM
        `knots`.`PLV_ProfessionalLevel`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- UTL_Utilization integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_UTL_Utilization` AS
SELECT
    'UTL_Utilization' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('UTL_Utilization', CAST(d.`UTL_Utilization` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `UTL_Utilization`,
        COUNT(*) OVER (PARTITION BY `UTL_Utilization`) AS `occurrences`,
        row_number() OVER (PARTITION BY `UTL_Utilization` ORDER BY `UTL_ID`) AS `occurrence`
    FROM
        `knots`.`UTL_Utilization`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- ONG_Ongoing integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_ONG_Ongoing` AS
SELECT
    'ONG_Ongoing' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('ONG_Ongoing', CAST(d.`ONG_Ongoing` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `ONG_Ongoing`,
        COUNT(*) OVER (PARTITION BY `ONG_Ongoing`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ONG_Ongoing` ORDER BY `ONG_ID`) AS `occurrence`
    FROM
        `knots`.`ONG_Ongoing`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- RAT_Rating integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_RAT_Rating` AS
SELECT
    'RAT_Rating' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('RAT_Checksum', CAST(d.`RAT_Checksum` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `RAT_Checksum`,
        COUNT(*) OVER (PARTITION BY `RAT_Checksum`) AS `occurrences`,
        row_number() OVER (PARTITION BY `RAT_Checksum` ORDER BY `RAT_ID`) AS `occurrence`
    FROM
        `knots`.`RAT_Rating`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- ETY_EventType integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_ETY_EventType` AS
SELECT
    'ETY_EventType' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('ETY_Checksum', CAST(d.`ETY_Checksum` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `ETY_Checksum`,
        COUNT(*) OVER (PARTITION BY `ETY_Checksum`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ETY_Checksum` ORDER BY `ETY_ID`) AS `occurrence`
    FROM
        `knots`.`ETY_EventType`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- EV_Event integrity -------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `nexuses`.`ic_EV_Event` AS
SELECT
    'EV_Event' AS `Construct`,
    'no row in ST_Stage for ST_ID_wasHeldAt' AS `Violation`,
    CAST(json_object('ST_ID_wasHeldAt', CAST(c.`ST_ID_wasHeldAt` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `nexuses`.`EV_Event` c
LEFT JOIN
    `anchors`.`ST_Stage` p
ON
    p.`ST_ID` = c.`ST_ID_wasHeldAt`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_ID_wasHeldAt`
UNION ALL
SELECT
    'EV_Event' AS `Construct`,
    'no row in PR_Program for PR_ID_wasPlayed' AS `Violation`,
    CAST(json_object('PR_ID_wasPlayed', CAST(c.`PR_ID_wasPlayed` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `nexuses`.`EV_Event` c
LEFT JOIN
    `anchors`.`PR_Program` p
ON
    p.`PR_ID` = c.`PR_ID_wasPlayed`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_ID_wasPlayed`
UNION ALL
SELECT
    'EV_Event' AS `Construct`,
    'no row in ETY_EventType for ETY_ID_of' AS `Violation`,
    CAST(json_object('ETY_ID_of', CAST(c.`ETY_ID_of` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `nexuses`.`EV_Event` c
LEFT JOIN
    `knots`.`ETY_EventType` p
ON
    p.`ETY_ID` = c.`ETY_ID_of`
WHERE
    p.`ETY_ID` IS NULL
GROUP BY
    c.`ETY_ID_of`
;
-- EV_DAT_Event_Date integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_DAT_Event_Date` AS
SELECT
    'EV_DAT_Event_Date' AS `Construct`,
    'no row in EV_Event for EV_DAT_EV_ID' AS `Violation`,
    CAST(json_object('EV_DAT_EV_ID', CAST(c.`EV_DAT_EV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_DAT_Event_Date` c
LEFT JOIN
    `nexuses`.`EV_Event` p
ON
    p.`EV_ID` = c.`EV_DAT_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_DAT_EV_ID`
;
-- EV_AUD_Event_Audience integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_AUD_Event_Audience` AS
SELECT
    'EV_AUD_Event_Audience' AS `Construct`,
    'no row in EV_Event for EV_AUD_EV_ID' AS `Violation`,
    CAST(json_object('EV_AUD_EV_ID', CAST(c.`EV_AUD_EV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_AUD_Event_Audience` c
LEFT JOIN
    `nexuses`.`EV_Event` p
ON
    p.`EV_ID` = c.`EV_AUD_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_AUD_EV_ID`
;
-- EV_REV_Event_Revenue integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_REV_Event_Revenue` AS
SELECT
    'EV_REV_Event_Revenue' AS `Construct`,
    'no row in EV_Event for EV_REV_EV_ID' AS `Violation`,
    CAST(json_object('EV_REV_EV_ID', CAST(c.`EV_REV_EV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_REV_Event_Revenue` c
LEFT JOIN
    `nexuses`.`EV_Event` p
ON
    p.`EV_ID` = c.`EV_REV_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_REV_EV_ID`
;
-- EV_STA_Event_Status integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_STA_Event_Status` AS
SELECT
    'EV_STA_Event_Status' AS `Construct`,
    'no row in EV_Event for EV_STA_EV_ID' AS `Violation`,
    CAST(json_object('EV_STA_EV_ID', CAST(c.`EV_STA_EV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_STA_Event_Status` c
LEFT JOIN
    `nexuses`.`EV_Event` p
ON
    p.`EV_ID` = c.`EV_STA_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_STA_EV_ID`
UNION ALL
SELECT
    'EV_STA_Event_Status',
    'restatement',
    CAST(json_object(
        'EV_STA_EV_ID', CAST(`EV_STA_EV_ID` AS VARCHAR),
        'EV_STA_ChangedAt', CAST(`EV_STA_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    1
FROM (
    SELECT
        `EV_STA_EV_ID`,
        `EV_STA_ChangedAt`,
        `EV_STA_Event_Status` AS `compared`,
        LAG(`EV_STA_Event_Status`) OVER (
            PARTITION BY
                `EV_STA_EV_ID`
            ORDER BY
                `EV_STA_ChangedAt`
        ) AS `previous`
    FROM
        `attributes`.`EV_STA_Event_Status`
) v
WHERE
    v.`compared` = v.`previous`
;
-- EV_UTL_Event_Utilization integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_UTL_Event_Utilization` AS
SELECT
    'EV_UTL_Event_Utilization' AS `Construct`,
    'no row in EV_Event for EV_UTL_EV_ID' AS `Violation`,
    CAST(json_object('EV_UTL_EV_ID', CAST(c.`EV_UTL_EV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_UTL_Event_Utilization` c
LEFT JOIN
    `nexuses`.`EV_Event` p
ON
    p.`EV_ID` = c.`EV_UTL_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_UTL_EV_ID`
UNION ALL
SELECT
    'EV_UTL_Event_Utilization',
    'no row in UTL_Utilization for EV_UTL_UTL_ID',
    CAST(json_object('EV_UTL_UTL_ID', CAST(c.`EV_UTL_UTL_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_UTL_Event_Utilization` c
LEFT JOIN
    `knots`.`UTL_Utilization` p
ON
    p.`UTL_ID` = c.`EV_UTL_UTL_ID`
WHERE
    p.`UTL_ID` IS NULL
GROUP BY
    c.`EV_UTL_UTL_ID`
;
-- EV_LVL_Event_Level integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_LVL_Event_Level` AS
SELECT
    'EV_LVL_Event_Level' AS `Construct`,
    'no row in EV_Event for EV_LVL_EV_ID' AS `Violation`,
    CAST(json_object('EV_LVL_EV_ID', CAST(c.`EV_LVL_EV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_LVL_Event_Level` c
LEFT JOIN
    `nexuses`.`EV_Event` p
ON
    p.`EV_ID` = c.`EV_LVL_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_LVL_EV_ID`
UNION ALL
SELECT
    'EV_LVL_Event_Level',
    'no row in PLV_ProfessionalLevel for EV_LVL_PLV_ID',
    CAST(json_object('EV_LVL_PLV_ID', CAST(c.`EV_LVL_PLV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_LVL_Event_Level` c
LEFT JOIN
    `knots`.`PLV_ProfessionalLevel` p
ON
    p.`PLV_ID` = c.`EV_LVL_PLV_ID`
WHERE
    p.`PLV_ID` IS NULL
GROUP BY
    c.`EV_LVL_PLV_ID`
UNION ALL
SELECT
    'EV_LVL_Event_Level',
    'restatement',
    CAST(json_object(
        'EV_LVL_EV_ID', CAST(`EV_LVL_EV_ID` AS VARCHAR),
        'EV_LVL_ChangedAt', CAST(`EV_LVL_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    1
FROM (
    SELECT
        `EV_LVL_EV_ID`,
        `EV_LVL_ChangedAt`,
        `EV_LVL_PLV_ID` AS `compared`,
        LAG(`EV_LVL_PLV_ID`) OVER (
            PARTITION BY
                `EV_LVL_EV_ID`
            ORDER BY
                `EV_LVL_ChangedAt`
        ) AS `previous`
    FROM
        `attributes`.`EV_LVL_Event_Level`
) v
WHERE
    v.`compared` = v.`previous`
;
-- ST_NAM_Stage_Name integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_NAM_Stage_Name` AS
SELECT
    'ST_NAM_Stage_Name' AS `Construct`,
    'no row in ST_Stage for ST_NAM_ST_ID' AS `Violation`,
    CAST(json_object('ST_NAM_ST_ID', CAST(c.`ST_NAM_ST_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_NAM_Stage_Name` c
LEFT JOIN
    `anchors`.`ST_Stage` p
ON
    p.`ST_ID` = c.`ST_NAM_ST_ID`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_NAM_ST_ID`
;
-- ST_LOC_Stage_Location integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_LOC_Stage_Location` AS
SELECT
    'ST_LOC_Stage_Location' AS `Construct`,
    'no row in ST_Stage for ST_LOC_ST_ID' AS `Violation`,
    CAST(json_object('ST_LOC_ST_ID', CAST(c.`ST_LOC_ST_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_LOC_Stage_Location` c
LEFT JOIN
    `anchors`.`ST_Stage` p
ON
    p.`ST_ID` = c.`ST_LOC_ST_ID`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_LOC_ST_ID`
;
-- ST_AVG_Stage_Average integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_AVG_Stage_Average` AS
SELECT
    'ST_AVG_Stage_Average' AS `Construct`,
    'no row in ST_Stage for ST_AVG_ST_ID' AS `Violation`,
    CAST(json_object('ST_AVG_ST_ID', CAST(c.`ST_AVG_ST_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_AVG_Stage_Average` c
LEFT JOIN
    `anchors`.`ST_Stage` p
ON
    p.`ST_ID` = c.`ST_AVG_ST_ID`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_AVG_ST_ID`
UNION ALL
SELECT
    'ST_AVG_Stage_Average',
    'no row in UTL_Utilization for ST_AVG_UTL_ID',
    CAST(json_object('ST_AVG_UTL_ID', CAST(c.`ST_AVG_UTL_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_AVG_Stage_Average` c
LEFT JOIN
    `knots`.`UTL_Utilization` p
ON
    p.`UTL_ID` = c.`ST_AVG_UTL_ID`
WHERE
    p.`UTL_ID` IS NULL
GROUP BY
    c.`ST_AVG_UTL_ID`
UNION ALL
SELECT
    'ST_AVG_Stage_Average',
    'restatement',
    CAST(json_object(
        'ST_AVG_ST_ID', CAST(`ST_AVG_ST_ID` AS VARCHAR),
        'ST_AVG_ChangedAt', CAST(`ST_AVG_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    1
FROM (
    SELECT
        `ST_AVG_ST_ID`,
        `ST_AVG_ChangedAt`,
        `ST_AVG_UTL_ID` AS `compared`,
        LAG(`ST_AVG_UTL_ID`) OVER (
            PARTITION BY
                `ST_AVG_ST_ID`
            ORDER BY
                `ST_AVG_ChangedAt`
        ) AS `previous`
    FROM
        `attributes`.`ST_AVG_Stage_Average`
) v
WHERE
    v.`compared` = v.`previous`
;
-- ST_MIN_Stage_Minimum integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_MIN_Stage_Minimum` AS
SELECT
    'ST_MIN_Stage_Minimum' AS `Construct`,
    'no row in ST_Stage for ST_MIN_ST_ID' AS `Violation`,
    CAST(json_object('ST_MIN_ST_ID', CAST(c.`ST_MIN_ST_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_MIN_Stage_Minimum` c
LEFT JOIN
    `anchors`.`ST_Stage` p
ON
    p.`ST_ID` = c.`ST_MIN_ST_ID`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_MIN_ST_ID`
UNION ALL
SELECT
    'ST_MIN_Stage_Minimum',
    'no row in UTL_Utilization for ST_MIN_UTL_ID',
    CAST(json_object('ST_MIN_UTL_ID', CAST(c.`ST_MIN_UTL_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_MIN_Stage_Minimum` c
LEFT JOIN
    `knots`.`UTL_Utilization` p
ON
    p.`UTL_ID` = c.`ST_MIN_UTL_ID`
WHERE
    p.`UTL_ID` IS NULL
GROUP BY
    c.`ST_MIN_UTL_ID`
;
-- AC_NAM_Actor_Name integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_NAM_Actor_Name` AS
SELECT
    'AC_NAM_Actor_Name' AS `Construct`,
    'no row in AC_Actor for AC_NAM_AC_ID' AS `Violation`,
    CAST(json_object('AC_NAM_AC_ID', CAST(c.`AC_NAM_AC_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_NAM_Actor_Name` c
LEFT JOIN
    `anchors`.`AC_Actor` p
ON
    p.`AC_ID` = c.`AC_NAM_AC_ID`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_NAM_AC_ID`
UNION ALL
SELECT
    'AC_NAM_Actor_Name',
    'restatement',
    CAST(json_object(
        'AC_NAM_AC_ID', CAST(`AC_NAM_AC_ID` AS VARCHAR),
        'AC_NAM_ChangedAt', CAST(`AC_NAM_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    1
FROM (
    SELECT
        `AC_NAM_AC_ID`,
        `AC_NAM_ChangedAt`,
        `AC_NAM_Actor_Name` AS `compared`,
        LAG(`AC_NAM_Actor_Name`) OVER (
            PARTITION BY
                `AC_NAM_AC_ID`
            ORDER BY
                `AC_NAM_ChangedAt`
        ) AS `previous`
    FROM
        `attributes`.`AC_NAM_Actor_Name`
) v
WHERE
    v.`compared` = v.`previous`
;
-- AC_GEN_Actor_Gender integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_GEN_Actor_Gender` AS
SELECT
    'AC_GEN_Actor_Gender' AS `Construct`,
    'no row in AC_Actor for AC_GEN_AC_ID' AS `Violation`,
    CAST(json_object('AC_GEN_AC_ID', CAST(c.`AC_GEN_AC_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_GEN_Actor_Gender` c
LEFT JOIN
    `anchors`.`AC_Actor` p
ON
    p.`AC_ID` = c.`AC_GEN_AC_ID`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_GEN_AC_ID`
UNION ALL
SELECT
    'AC_GEN_Actor_Gender',
    'no row in GEN_Gender for AC_GEN_GEN_ID',
    CAST(json_object('AC_GEN_GEN_ID', CAST(c.`AC_GEN_GEN_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_GEN_Actor_Gender` c
LEFT JOIN
    `knots`.`GEN_Gender` p
ON
    p.`GEN_ID` = c.`AC_GEN_GEN_ID`
WHERE
    p.`GEN_ID` IS NULL
GROUP BY
    c.`AC_GEN_GEN_ID`
;
-- AC_PLV_Actor_ProfessionalLevel integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_PLV_Actor_ProfessionalLevel` AS
SELECT
    'AC_PLV_Actor_ProfessionalLevel' AS `Construct`,
    'no row in AC_Actor for AC_PLV_AC_ID' AS `Violation`,
    CAST(json_object('AC_PLV_AC_ID', CAST(c.`AC_PLV_AC_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_PLV_Actor_ProfessionalLevel` c
LEFT JOIN
    `anchors`.`AC_Actor` p
ON
    p.`AC_ID` = c.`AC_PLV_AC_ID`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_PLV_AC_ID`
UNION ALL
SELECT
    'AC_PLV_Actor_ProfessionalLevel',
    'no row in PLV_ProfessionalLevel for AC_PLV_PLV_ID',
    CAST(json_object('AC_PLV_PLV_ID', CAST(c.`AC_PLV_PLV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_PLV_Actor_ProfessionalLevel` c
LEFT JOIN
    `knots`.`PLV_ProfessionalLevel` p
ON
    p.`PLV_ID` = c.`AC_PLV_PLV_ID`
WHERE
    p.`PLV_ID` IS NULL
GROUP BY
    c.`AC_PLV_PLV_ID`
;
-- PR_NAM_Program_Name integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_PR_NAM_Program_Name` AS
SELECT
    'PR_NAM_Program_Name' AS `Construct`,
    'no row in PR_Program for PR_NAM_PR_ID' AS `Violation`,
    CAST(json_object('PR_NAM_PR_ID', CAST(c.`PR_NAM_PR_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`PR_NAM_Program_Name` c
LEFT JOIN
    `anchors`.`PR_Program` p
ON
    p.`PR_ID` = c.`PR_NAM_PR_ID`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_NAM_PR_ID`
;
-- PR_LEN_Program_Length integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_PR_LEN_Program_Length` AS
SELECT
    'PR_LEN_Program_Length' AS `Construct`,
    'no row in PR_Program for PR_LEN_PR_ID' AS `Violation`,
    CAST(json_object('PR_LEN_PR_ID', CAST(c.`PR_LEN_PR_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`PR_LEN_Program_Length` c
LEFT JOIN
    `anchors`.`PR_Program` p
ON
    p.`PR_ID` = c.`PR_LEN_PR_ID`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_LEN_PR_ID`
;
-- AC_partner_AC_with_ONG_currently integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_partner_AC_with_ONG_currently` AS
SELECT
    'AC_partner_AC_with_ONG_currently' AS `Construct`,
    'no row in AC_Actor for AC_ID_partner' AS `Violation`,
    CAST(json_object('AC_ID_partner', CAST(c.`AC_ID_partner` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently` c
LEFT JOIN
    `anchors`.`AC_Actor` p
ON
    p.`AC_ID` = c.`AC_ID_partner`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_partner`
UNION ALL
SELECT
    'AC_partner_AC_with_ONG_currently' AS `Construct`,
    'no row in AC_Actor for AC_ID_with' AS `Violation`,
    CAST(json_object('AC_ID_with', CAST(c.`AC_ID_with` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently` c
LEFT JOIN
    `anchors`.`AC_Actor` p
ON
    p.`AC_ID` = c.`AC_ID_with`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_with`
UNION ALL
SELECT
    'AC_partner_AC_with_ONG_currently' AS `Construct`,
    'no row in ONG_Ongoing for ONG_ID_currently' AS `Violation`,
    CAST(json_object('ONG_ID_currently', CAST(c.`ONG_ID_currently` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently` c
LEFT JOIN
    `knots`.`ONG_Ongoing` p
ON
    p.`ONG_ID` = c.`ONG_ID_currently`
WHERE
    p.`ONG_ID` IS NULL
GROUP BY
    c.`ONG_ID_currently`
UNION ALL
SELECT
    'AC_partner_AC_with_ONG_currently',
    'duplicate unique key (AC_partner)',
    CAST(json_object(
        'AC_ID_partner', CAST(d.`AC_ID_partner` AS VARCHAR),
        'AC_partner_AC_with_ONG_currently_ChangedAt', CAST(d.`AC_partner_AC_with_ONG_currently_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    d.`occurrences`
FROM (
    SELECT
        `AC_ID_partner`,
        `AC_partner_AC_with_ONG_currently_ChangedAt`,
        COUNT(*) OVER (PARTITION BY `AC_ID_partner`, `AC_partner_AC_with_ONG_currently_ChangedAt`) AS `occurrences`,
        row_number() OVER (PARTITION BY `AC_ID_partner`, `AC_partner_AC_with_ONG_currently_ChangedAt`ORDER BY `AC_ID_partner`) AS `occurrence`
    FROM
        `ties`.`AC_partner_AC_with_ONG_currently`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'AC_partner_AC_with_ONG_currently',
    'duplicate unique key (AC_with)',
    CAST(json_object(
        'AC_ID_with', CAST(d.`AC_ID_with` AS VARCHAR),
        'AC_partner_AC_with_ONG_currently_ChangedAt', CAST(d.`AC_partner_AC_with_ONG_currently_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    d.`occurrences`
FROM (
    SELECT
        `AC_ID_with`,
        `AC_partner_AC_with_ONG_currently_ChangedAt`,
        COUNT(*) OVER (PARTITION BY `AC_ID_with`, `AC_partner_AC_with_ONG_currently_ChangedAt`) AS `occurrences`,
        row_number() OVER (PARTITION BY `AC_ID_with`, `AC_partner_AC_with_ONG_currently_ChangedAt`ORDER BY `AC_ID_with`) AS `occurrence`
    FROM
        `ties`.`AC_partner_AC_with_ONG_currently`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
;
-- AC_subset_PN_of integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_subset_PN_of` AS
SELECT
    'AC_subset_PN_of' AS `Construct`,
    'no row in AC_Actor for AC_ID_subset' AS `Violation`,
    CAST(json_object('AC_ID_subset', CAST(c.`AC_ID_subset` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_subset_PN_of` c
LEFT JOIN
    `anchors`.`AC_Actor` p
ON
    p.`AC_ID` = c.`AC_ID_subset`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_subset`
UNION ALL
SELECT
    'AC_subset_PN_of' AS `Construct`,
    'no row in PN_Person for PN_ID_of' AS `Violation`,
    CAST(json_object('PN_ID_of', CAST(c.`PN_ID_of` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_subset_PN_of` c
LEFT JOIN
    `anchors`.`PN_Person` p
ON
    p.`PN_ID` = c.`PN_ID_of`
WHERE
    p.`PN_ID` IS NULL
GROUP BY
    c.`PN_ID_of`
UNION ALL
SELECT
    'AC_subset_PN_of',
    'duplicate unique key (AC_subset)',
    CAST(json_object(
        'AC_ID_subset', CAST(d.`AC_ID_subset` AS VARCHAR)
    ) AS VARCHAR),
    d.`occurrences`
FROM (
    SELECT
        `AC_ID_subset`,
        COUNT(*) OVER (PARTITION BY `AC_ID_subset`) AS `occurrences`,
        row_number() OVER (PARTITION BY `AC_ID_subset`ORDER BY `AC_ID_subset`) AS `occurrence`
    FROM
        `ties`.`AC_subset_PN_of`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'AC_subset_PN_of',
    'duplicate unique key (PN_of)',
    CAST(json_object(
        'PN_ID_of', CAST(d.`PN_ID_of` AS VARCHAR)
    ) AS VARCHAR),
    d.`occurrences`
FROM (
    SELECT
        `PN_ID_of`,
        COUNT(*) OVER (PARTITION BY `PN_ID_of`) AS `occurrences`,
        row_number() OVER (PARTITION BY `PN_ID_of`ORDER BY `PN_ID_of`) AS `occurrence`
    FROM
        `ties`.`AC_subset_PN_of`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
;
-- EV_in_AC_wasCast integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_EV_in_AC_wasCast` AS
SELECT
    'EV_in_AC_wasCast' AS `Construct`,
    'no row in EV_Event for EV_ID_in' AS `Violation`,
    CAST(json_object('EV_ID_in', CAST(c.`EV_ID_in` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`EV_in_AC_wasCast` c
LEFT JOIN
    `nexuses`.`EV_Event` p
ON
    p.`EV_ID` = c.`EV_ID_in`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_ID_in`
UNION ALL
SELECT
    'EV_in_AC_wasCast' AS `Construct`,
    'no row in AC_Actor for AC_ID_wasCast' AS `Violation`,
    CAST(json_object('AC_ID_wasCast', CAST(c.`AC_ID_wasCast` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`EV_in_AC_wasCast` c
LEFT JOIN
    `anchors`.`AC_Actor` p
ON
    p.`AC_ID` = c.`AC_ID_wasCast`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_wasCast`
;
-- AC_part_PR_in_RAT_got integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_part_PR_in_RAT_got` AS
SELECT
    'AC_part_PR_in_RAT_got' AS `Construct`,
    'no row in AC_Actor for AC_ID_part' AS `Violation`,
    CAST(json_object('AC_ID_part', CAST(c.`AC_ID_part` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_part_PR_in_RAT_got` c
LEFT JOIN
    `anchors`.`AC_Actor` p
ON
    p.`AC_ID` = c.`AC_ID_part`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_part`
UNION ALL
SELECT
    'AC_part_PR_in_RAT_got' AS `Construct`,
    'no row in PR_Program for PR_ID_in' AS `Violation`,
    CAST(json_object('PR_ID_in', CAST(c.`PR_ID_in` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_part_PR_in_RAT_got` c
LEFT JOIN
    `anchors`.`PR_Program` p
ON
    p.`PR_ID` = c.`PR_ID_in`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_ID_in`
UNION ALL
SELECT
    'AC_part_PR_in_RAT_got' AS `Construct`,
    'no row in RAT_Rating for RAT_ID_got' AS `Violation`,
    CAST(json_object('RAT_ID_got', CAST(c.`RAT_ID_got` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_part_PR_in_RAT_got` c
LEFT JOIN
    `knots`.`RAT_Rating` p
ON
    p.`RAT_ID` = c.`RAT_ID_got`
WHERE
    p.`RAT_ID` IS NULL
GROUP BY
    c.`RAT_ID_got`
UNION ALL
SELECT
    'AC_part_PR_in_RAT_got',
    'restatement',
    CAST(json_object(
        'AC_ID_part', CAST(`AC_ID_part` AS VARCHAR),
        'PR_ID_in', CAST(`PR_ID_in` AS VARCHAR),
        'AC_part_PR_in_RAT_got_ChangedAt', CAST(`AC_part_PR_in_RAT_got_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    1
FROM (
    SELECT
        `AC_ID_part`,
        `PR_ID_in`,
        `RAT_ID_got`,
        LAG(`RAT_ID_got`) OVER (
            PARTITION BY
                `AC_ID_part`,
                `PR_ID_in`
            ORDER BY
                `AC_part_PR_in_RAT_got_ChangedAt`
        ) AS `previous_RAT_ID_got`,
        `AC_part_PR_in_RAT_got_ChangedAt`
    FROM
        `ties`.`AC_part_PR_in_RAT_got`
) v
WHERE
    v.`RAT_ID_got` = v.`previous_RAT_ID_got`
;
-- ST_at_PR_isPlaying integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_ST_at_PR_isPlaying` AS
SELECT
    'ST_at_PR_isPlaying' AS `Construct`,
    'no row in ST_Stage for ST_ID_at' AS `Violation`,
    CAST(json_object('ST_ID_at', CAST(c.`ST_ID_at` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`ST_at_PR_isPlaying` c
LEFT JOIN
    `anchors`.`ST_Stage` p
ON
    p.`ST_ID` = c.`ST_ID_at`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_ID_at`
UNION ALL
SELECT
    'ST_at_PR_isPlaying' AS `Construct`,
    'no row in PR_Program for PR_ID_isPlaying' AS `Violation`,
    CAST(json_object('PR_ID_isPlaying', CAST(c.`PR_ID_isPlaying` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`ST_at_PR_isPlaying` c
LEFT JOIN
    `anchors`.`PR_Program` p
ON
    p.`PR_ID` = c.`PR_ID_isPlaying`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_ID_isPlaying`
;
-- AC_parent_AC_child_PAT_having integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_parent_AC_child_PAT_having` AS
SELECT
    'AC_parent_AC_child_PAT_having' AS `Construct`,
    'no row in AC_Actor for AC_ID_parent' AS `Violation`,
    CAST(json_object('AC_ID_parent', CAST(c.`AC_ID_parent` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_parent_AC_child_PAT_having` c
LEFT JOIN
    `anchors`.`AC_Actor` p
ON
    p.`AC_ID` = c.`AC_ID_parent`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_parent`
UNION ALL
SELECT
    'AC_parent_AC_child_PAT_having' AS `Construct`,
    'no row in AC_Actor for AC_ID_child' AS `Violation`,
    CAST(json_object('AC_ID_child', CAST(c.`AC_ID_child` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_parent_AC_child_PAT_having` c
LEFT JOIN
    `anchors`.`AC_Actor` p
ON
    p.`AC_ID` = c.`AC_ID_child`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_child`
UNION ALL
SELECT
    'AC_parent_AC_child_PAT_having' AS `Construct`,
    'no row in PAT_ParentalType for PAT_ID_having' AS `Violation`,
    CAST(json_object('PAT_ID_having', CAST(c.`PAT_ID_having` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_parent_AC_child_PAT_having` c
LEFT JOIN
    `knots`.`PAT_ParentalType` p
ON
    p.`PAT_ID` = c.`PAT_ID_having`
WHERE
    p.`PAT_ID` IS NULL
GROUP BY
    c.`PAT_ID_having`
;
-- PR_content_ST_location_EV_of integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_PR_content_ST_location_EV_of` AS
SELECT
    'PR_content_ST_location_EV_of' AS `Construct`,
    'no row in PR_Program for PR_ID_content' AS `Violation`,
    CAST(json_object('PR_ID_content', CAST(c.`PR_ID_content` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`PR_content_ST_location_EV_of` c
LEFT JOIN
    `anchors`.`PR_Program` p
ON
    p.`PR_ID` = c.`PR_ID_content`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_ID_content`
UNION ALL
SELECT
    'PR_content_ST_location_EV_of' AS `Construct`,
    'no row in ST_Stage for ST_ID_location' AS `Violation`,
    CAST(json_object('ST_ID_location', CAST(c.`ST_ID_location` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`PR_content_ST_location_EV_of` c
LEFT JOIN
    `anchors`.`ST_Stage` p
ON
    p.`ST_ID` = c.`ST_ID_location`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_ID_location`
UNION ALL
SELECT
    'PR_content_ST_location_EV_of' AS `Construct`,
    'no row in EV_Event for EV_ID_of' AS `Violation`,
    CAST(json_object('EV_ID_of', CAST(c.`EV_ID_of` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`PR_content_ST_location_EV_of` c
LEFT JOIN
    `nexuses`.`EV_Event` p
ON
    p.`EV_ID` = c.`EV_ID_of`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_ID_of`
UNION ALL
SELECT
    'PR_content_ST_location_EV_of',
    'duplicate unique key (PR_content)',
    CAST(json_object(
        'PR_ID_content', CAST(d.`PR_ID_content` AS VARCHAR),
        'PR_content_ST_location_EV_of_ChangedAt', CAST(d.`PR_content_ST_location_EV_of_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    d.`occurrences`
FROM (
    SELECT
        `PR_ID_content`,
        `PR_content_ST_location_EV_of_ChangedAt`,
        COUNT(*) OVER (PARTITION BY `PR_ID_content`, `PR_content_ST_location_EV_of_ChangedAt`) AS `occurrences`,
        row_number() OVER (PARTITION BY `PR_ID_content`, `PR_content_ST_location_EV_of_ChangedAt`ORDER BY `PR_ID_content`) AS `occurrence`
    FROM
        `ties`.`PR_content_ST_location_EV_of`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'PR_content_ST_location_EV_of',
    'duplicate unique key (ST_location)',
    CAST(json_object(
        'ST_ID_location', CAST(d.`ST_ID_location` AS VARCHAR),
        'PR_content_ST_location_EV_of_ChangedAt', CAST(d.`PR_content_ST_location_EV_of_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    d.`occurrences`
FROM (
    SELECT
        `ST_ID_location`,
        `PR_content_ST_location_EV_of_ChangedAt`,
        COUNT(*) OVER (PARTITION BY `ST_ID_location`, `PR_content_ST_location_EV_of_ChangedAt`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ST_ID_location`, `PR_content_ST_location_EV_of_ChangedAt`ORDER BY `ST_ID_location`) AS `occurrence`
    FROM
        `ties`.`PR_content_ST_location_EV_of`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
;
-- IntegrityViolations ------------------------------------------------------------------------------------------------
-- Every integrity check of the model, in one view.
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `dw`.`IntegrityViolations` AS
SELECT
    CAST(NULL AS VARCHAR(65533)) AS `Construct`,
    CAST(NULL AS VARCHAR(65533)) AS `Violation`,
    CAST(NULL AS VARCHAR(65533)) AS `ViolationKey`,
    CAST(NULL AS BIGINT) AS `Occurrences`
WHERE
    false
UNION ALL SELECT * FROM `knots`.`ic_PAT_ParentalType`
UNION ALL SELECT * FROM `knots`.`ic_GEN_Gender`
UNION ALL SELECT * FROM `knots`.`ic_PLV_ProfessionalLevel`
UNION ALL SELECT * FROM `knots`.`ic_UTL_Utilization`
UNION ALL SELECT * FROM `knots`.`ic_ONG_Ongoing`
UNION ALL SELECT * FROM `knots`.`ic_RAT_Rating`
UNION ALL SELECT * FROM `knots`.`ic_ETY_EventType`
UNION ALL SELECT * FROM `nexuses`.`ic_EV_Event`
UNION ALL SELECT * FROM `attributes`.`ic_EV_DAT_Event_Date`
UNION ALL SELECT * FROM `attributes`.`ic_EV_AUD_Event_Audience`
UNION ALL SELECT * FROM `attributes`.`ic_EV_REV_Event_Revenue`
UNION ALL SELECT * FROM `attributes`.`ic_EV_STA_Event_Status`
UNION ALL SELECT * FROM `attributes`.`ic_EV_UTL_Event_Utilization`
UNION ALL SELECT * FROM `attributes`.`ic_EV_LVL_Event_Level`
UNION ALL SELECT * FROM `attributes`.`ic_ST_NAM_Stage_Name`
UNION ALL SELECT * FROM `attributes`.`ic_ST_LOC_Stage_Location`
UNION ALL SELECT * FROM `attributes`.`ic_ST_AVG_Stage_Average`
UNION ALL SELECT * FROM `attributes`.`ic_ST_MIN_Stage_Minimum`
UNION ALL SELECT * FROM `attributes`.`ic_AC_NAM_Actor_Name`
UNION ALL SELECT * FROM `attributes`.`ic_AC_GEN_Actor_Gender`
UNION ALL SELECT * FROM `attributes`.`ic_AC_PLV_Actor_ProfessionalLevel`
UNION ALL SELECT * FROM `attributes`.`ic_PR_NAM_Program_Name`
UNION ALL SELECT * FROM `attributes`.`ic_PR_LEN_Program_Length`
UNION ALL SELECT * FROM `ties`.`ic_AC_partner_AC_with_ONG_currently`
UNION ALL SELECT * FROM `ties`.`ic_AC_subset_PN_of`
UNION ALL SELECT * FROM `ties`.`ic_EV_in_AC_wasCast`
UNION ALL SELECT * FROM `ties`.`ic_AC_part_PR_in_RAT_got`
UNION ALL SELECT * FROM `ties`.`ic_ST_at_PR_isPlaying`
UNION ALL SELECT * FROM `ties`.`ic_AC_parent_AC_child_PAT_having`
UNION ALL SELECT * FROM `ties`.`ic_PR_content_ST_location_EV_of`
UNION ALL SELECT * FROM `anchors`.`ic_key_ST_Stage_1st`
UNION ALL SELECT * FROM `anchors`.`ic_key_ST_Stage_2nd`
UNION ALL SELECT * FROM `anchors`.`ic_key_AC_Actor_1st`
UNION ALL SELECT * FROM `anchors`.`ic_key_PR_Program_1st`
UNION ALL SELECT * FROM `nexuses`.`ic_key_EV_Event_1st`
;
