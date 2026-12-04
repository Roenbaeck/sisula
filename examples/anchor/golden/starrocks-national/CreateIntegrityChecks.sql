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
-- PAT_Föräldratyp integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_PAT_Föräldratyp` AS
SELECT
    'PAT_Föräldratyp' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('PAT_Föräldratyp', CAST(d.`PAT_Föräldratyp` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `PAT_Föräldratyp`,
        COUNT(*) OVER (PARTITION BY `PAT_Föräldratyp`) AS `occurrences`,
        row_number() OVER (PARTITION BY `PAT_Föräldratyp` ORDER BY `PAT_ID`) AS `occurrence`
    FROM
        `knots`.`PAT_Föräldratyp`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- GEN_Kön integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_GEN_Kön` AS
SELECT
    'GEN_Kön' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('GEN_Checksum', CAST(d.`GEN_Checksum` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `GEN_Checksum`,
        COUNT(*) OVER (PARTITION BY `GEN_Checksum`) AS `occurrences`,
        row_number() OVER (PARTITION BY `GEN_Checksum` ORDER BY `GEN_ID`) AS `occurrence`
    FROM
        `knots`.`GEN_Kön`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- PLV_Yrkesnivå integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_PLV_Yrkesnivå` AS
SELECT
    'PLV_Yrkesnivå' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('PLV_Checksum', CAST(d.`PLV_Checksum` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `PLV_Checksum`,
        COUNT(*) OVER (PARTITION BY `PLV_Checksum`) AS `occurrences`,
        row_number() OVER (PARTITION BY `PLV_Checksum` ORDER BY `PLV_ID`) AS `occurrence`
    FROM
        `knots`.`PLV_Yrkesnivå`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- UTL_Utnyttjande integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_UTL_Utnyttjande` AS
SELECT
    'UTL_Utnyttjande' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('UTL_Utnyttjande', CAST(d.`UTL_Utnyttjande` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `UTL_Utnyttjande`,
        COUNT(*) OVER (PARTITION BY `UTL_Utnyttjande`) AS `occurrences`,
        row_number() OVER (PARTITION BY `UTL_Utnyttjande` ORDER BY `UTL_ID`) AS `occurrence`
    FROM
        `knots`.`UTL_Utnyttjande`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- ONG_Pågående integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_ONG_Pågående` AS
SELECT
    'ONG_Pågående' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('ONG_Pågående', CAST(d.`ONG_Pågående` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `ONG_Pågående`,
        COUNT(*) OVER (PARTITION BY `ONG_Pågående`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ONG_Pågående` ORDER BY `ONG_ID`) AS `occurrence`
    FROM
        `knots`.`ONG_Pågående`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- RAT_Betyg integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_RAT_Betyg` AS
SELECT
    'RAT_Betyg' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('RAT_Checksum', CAST(d.`RAT_Checksum` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `RAT_Checksum`,
        COUNT(*) OVER (PARTITION BY `RAT_Checksum`) AS `occurrences`,
        row_number() OVER (PARTITION BY `RAT_Checksum` ORDER BY `RAT_ID`) AS `occurrence`
    FROM
        `knots`.`RAT_Betyg`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- ETY_Händelsetyp integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_ETY_Händelsetyp` AS
SELECT
    'ETY_Händelsetyp' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('ETY_Checksum', CAST(d.`ETY_Checksum` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `ETY_Checksum`,
        COUNT(*) OVER (PARTITION BY `ETY_Checksum`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ETY_Checksum` ORDER BY `ETY_ID`) AS `occurrence`
    FROM
        `knots`.`ETY_Händelsetyp`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- EV_Händelse integrity -------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `nexuses`.`ic_EV_Händelse` AS
SELECT
    'EV_Händelse' AS `Construct`,
    'no row in ST_Scen for ST_ID_hölls' AS `Violation`,
    CAST(json_object('ST_ID_hölls', CAST(c.`ST_ID_hölls` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `nexuses`.`EV_Händelse` c
LEFT JOIN
    `anchors`.`ST_Scen` p
ON
    p.`ST_ID` = c.`ST_ID_hölls`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_ID_hölls`
UNION ALL
SELECT
    'EV_Händelse' AS `Construct`,
    'no row in PR_Föreställning for PR_ID_spelades' AS `Violation`,
    CAST(json_object('PR_ID_spelades', CAST(c.`PR_ID_spelades` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `nexuses`.`EV_Händelse` c
LEFT JOIN
    `anchors`.`PR_Föreställning` p
ON
    p.`PR_ID` = c.`PR_ID_spelades`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_ID_spelades`
UNION ALL
SELECT
    'EV_Händelse' AS `Construct`,
    'no row in ETY_Händelsetyp for ETY_ID_of' AS `Violation`,
    CAST(json_object('ETY_ID_of', CAST(c.`ETY_ID_of` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `nexuses`.`EV_Händelse` c
LEFT JOIN
    `knots`.`ETY_Händelsetyp` p
ON
    p.`ETY_ID` = c.`ETY_ID_of`
WHERE
    p.`ETY_ID` IS NULL
GROUP BY
    c.`ETY_ID_of`
;
-- EV_DAT_Händelse_Datum integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_DAT_Händelse_Datum` AS
SELECT
    'EV_DAT_Händelse_Datum' AS `Construct`,
    'no row in EV_Händelse for EV_DAT_EV_ID' AS `Violation`,
    CAST(json_object('EV_DAT_EV_ID', CAST(c.`EV_DAT_EV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_DAT_Händelse_Datum` c
LEFT JOIN
    `nexuses`.`EV_Händelse` p
ON
    p.`EV_ID` = c.`EV_DAT_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_DAT_EV_ID`
;
-- EV_AUD_Händelse_Publik integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_AUD_Händelse_Publik` AS
SELECT
    'EV_AUD_Händelse_Publik' AS `Construct`,
    'no row in EV_Händelse for EV_AUD_EV_ID' AS `Violation`,
    CAST(json_object('EV_AUD_EV_ID', CAST(c.`EV_AUD_EV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_AUD_Händelse_Publik` c
LEFT JOIN
    `nexuses`.`EV_Händelse` p
ON
    p.`EV_ID` = c.`EV_AUD_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_AUD_EV_ID`
;
-- EV_REV_Händelse_Intäkt integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_REV_Händelse_Intäkt` AS
SELECT
    'EV_REV_Händelse_Intäkt' AS `Construct`,
    'no row in EV_Händelse for EV_REV_EV_ID' AS `Violation`,
    CAST(json_object('EV_REV_EV_ID', CAST(c.`EV_REV_EV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_REV_Händelse_Intäkt` c
LEFT JOIN
    `nexuses`.`EV_Händelse` p
ON
    p.`EV_ID` = c.`EV_REV_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_REV_EV_ID`
;
-- EV_STA_Händelse_Status integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_STA_Händelse_Status` AS
SELECT
    'EV_STA_Händelse_Status' AS `Construct`,
    'no row in EV_Händelse for EV_STA_EV_ID' AS `Violation`,
    CAST(json_object('EV_STA_EV_ID', CAST(c.`EV_STA_EV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_STA_Händelse_Status` c
LEFT JOIN
    `nexuses`.`EV_Händelse` p
ON
    p.`EV_ID` = c.`EV_STA_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_STA_EV_ID`
;
-- EV_UTL_Händelse_Utnyttjande integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_UTL_Händelse_Utnyttjande` AS
SELECT
    'EV_UTL_Händelse_Utnyttjande' AS `Construct`,
    'no row in EV_Händelse for EV_UTL_EV_ID' AS `Violation`,
    CAST(json_object('EV_UTL_EV_ID', CAST(c.`EV_UTL_EV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_UTL_Händelse_Utnyttjande` c
LEFT JOIN
    `nexuses`.`EV_Händelse` p
ON
    p.`EV_ID` = c.`EV_UTL_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_UTL_EV_ID`
UNION ALL
SELECT
    'EV_UTL_Händelse_Utnyttjande',
    'no row in UTL_Utnyttjande for EV_UTL_UTL_ID',
    CAST(json_object('EV_UTL_UTL_ID', CAST(c.`EV_UTL_UTL_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_UTL_Händelse_Utnyttjande` c
LEFT JOIN
    `knots`.`UTL_Utnyttjande` p
ON
    p.`UTL_ID` = c.`EV_UTL_UTL_ID`
WHERE
    p.`UTL_ID` IS NULL
GROUP BY
    c.`EV_UTL_UTL_ID`
;
-- EV_LVL_Händelse_Level integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_LVL_Händelse_Level` AS
SELECT
    'EV_LVL_Händelse_Level' AS `Construct`,
    'no row in EV_Händelse for EV_LVL_EV_ID' AS `Violation`,
    CAST(json_object('EV_LVL_EV_ID', CAST(c.`EV_LVL_EV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_LVL_Händelse_Level` c
LEFT JOIN
    `nexuses`.`EV_Händelse` p
ON
    p.`EV_ID` = c.`EV_LVL_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_LVL_EV_ID`
UNION ALL
SELECT
    'EV_LVL_Händelse_Level',
    'no row in PLV_Yrkesnivå for EV_LVL_PLV_ID',
    CAST(json_object('EV_LVL_PLV_ID', CAST(c.`EV_LVL_PLV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_LVL_Händelse_Level` c
LEFT JOIN
    `knots`.`PLV_Yrkesnivå` p
ON
    p.`PLV_ID` = c.`EV_LVL_PLV_ID`
WHERE
    p.`PLV_ID` IS NULL
GROUP BY
    c.`EV_LVL_PLV_ID`
;
-- ST_NAM_Scen_Namn integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_NAM_Scen_Namn` AS
SELECT
    'ST_NAM_Scen_Namn' AS `Construct`,
    'no row in ST_Scen for ST_NAM_ST_ID' AS `Violation`,
    CAST(json_object('ST_NAM_ST_ID', CAST(c.`ST_NAM_ST_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_NAM_Scen_Namn` c
LEFT JOIN
    `anchors`.`ST_Scen` p
ON
    p.`ST_ID` = c.`ST_NAM_ST_ID`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_NAM_ST_ID`
;
-- ST_LOC_Scen_Plats integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_LOC_Scen_Plats` AS
SELECT
    'ST_LOC_Scen_Plats' AS `Construct`,
    'no row in ST_Scen for ST_LOC_ST_ID' AS `Violation`,
    CAST(json_object('ST_LOC_ST_ID', CAST(c.`ST_LOC_ST_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_LOC_Scen_Plats` c
LEFT JOIN
    `anchors`.`ST_Scen` p
ON
    p.`ST_ID` = c.`ST_LOC_ST_ID`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_LOC_ST_ID`
;
-- ST_AVG_Scen_Medel integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_AVG_Scen_Medel` AS
SELECT
    'ST_AVG_Scen_Medel' AS `Construct`,
    'no row in ST_Scen for ST_AVG_ST_ID' AS `Violation`,
    CAST(json_object('ST_AVG_ST_ID', CAST(c.`ST_AVG_ST_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_AVG_Scen_Medel` c
LEFT JOIN
    `anchors`.`ST_Scen` p
ON
    p.`ST_ID` = c.`ST_AVG_ST_ID`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_AVG_ST_ID`
UNION ALL
SELECT
    'ST_AVG_Scen_Medel',
    'no row in UTL_Utnyttjande for ST_AVG_UTL_ID',
    CAST(json_object('ST_AVG_UTL_ID', CAST(c.`ST_AVG_UTL_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_AVG_Scen_Medel` c
LEFT JOIN
    `knots`.`UTL_Utnyttjande` p
ON
    p.`UTL_ID` = c.`ST_AVG_UTL_ID`
WHERE
    p.`UTL_ID` IS NULL
GROUP BY
    c.`ST_AVG_UTL_ID`
UNION ALL
SELECT
    'ST_AVG_Scen_Medel',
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
        `attributes`.`ST_AVG_Scen_Medel`
) v
WHERE
    v.`compared` = v.`previous`
;
-- ST_MIN_Scen_Minimum integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_MIN_Scen_Minimum` AS
SELECT
    'ST_MIN_Scen_Minimum' AS `Construct`,
    'no row in ST_Scen for ST_MIN_ST_ID' AS `Violation`,
    CAST(json_object('ST_MIN_ST_ID', CAST(c.`ST_MIN_ST_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_MIN_Scen_Minimum` c
LEFT JOIN
    `anchors`.`ST_Scen` p
ON
    p.`ST_ID` = c.`ST_MIN_ST_ID`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_MIN_ST_ID`
UNION ALL
SELECT
    'ST_MIN_Scen_Minimum',
    'no row in UTL_Utnyttjande for ST_MIN_UTL_ID',
    CAST(json_object('ST_MIN_UTL_ID', CAST(c.`ST_MIN_UTL_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_MIN_Scen_Minimum` c
LEFT JOIN
    `knots`.`UTL_Utnyttjande` p
ON
    p.`UTL_ID` = c.`ST_MIN_UTL_ID`
WHERE
    p.`UTL_ID` IS NULL
GROUP BY
    c.`ST_MIN_UTL_ID`
;
-- AC_NAM_Skådespelare_Namn integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_NAM_Skådespelare_Namn` AS
SELECT
    'AC_NAM_Skådespelare_Namn' AS `Construct`,
    'no row in AC_Skådespelare for AC_NAM_AC_ID' AS `Violation`,
    CAST(json_object('AC_NAM_AC_ID', CAST(c.`AC_NAM_AC_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_NAM_Skådespelare_Namn` c
LEFT JOIN
    `anchors`.`AC_Skådespelare` p
ON
    p.`AC_ID` = c.`AC_NAM_AC_ID`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_NAM_AC_ID`
UNION ALL
SELECT
    'AC_NAM_Skådespelare_Namn',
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
        `AC_NAM_Skådespelare_Namn` AS `compared`,
        LAG(`AC_NAM_Skådespelare_Namn`) OVER (
            PARTITION BY
                `AC_NAM_AC_ID`
            ORDER BY
                `AC_NAM_ChangedAt`
        ) AS `previous`
    FROM
        `attributes`.`AC_NAM_Skådespelare_Namn`
) v
WHERE
    v.`compared` = v.`previous`
;
-- AC_GEN_Skådespelare_Kön integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_GEN_Skådespelare_Kön` AS
SELECT
    'AC_GEN_Skådespelare_Kön' AS `Construct`,
    'no row in AC_Skådespelare for AC_GEN_AC_ID' AS `Violation`,
    CAST(json_object('AC_GEN_AC_ID', CAST(c.`AC_GEN_AC_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_GEN_Skådespelare_Kön` c
LEFT JOIN
    `anchors`.`AC_Skådespelare` p
ON
    p.`AC_ID` = c.`AC_GEN_AC_ID`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_GEN_AC_ID`
UNION ALL
SELECT
    'AC_GEN_Skådespelare_Kön',
    'no row in GEN_Kön for AC_GEN_GEN_ID',
    CAST(json_object('AC_GEN_GEN_ID', CAST(c.`AC_GEN_GEN_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_GEN_Skådespelare_Kön` c
LEFT JOIN
    `knots`.`GEN_Kön` p
ON
    p.`GEN_ID` = c.`AC_GEN_GEN_ID`
WHERE
    p.`GEN_ID` IS NULL
GROUP BY
    c.`AC_GEN_GEN_ID`
;
-- AC_PLV_Skådespelare_Yrkesnivå integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_PLV_Skådespelare_Yrkesnivå` AS
SELECT
    'AC_PLV_Skådespelare_Yrkesnivå' AS `Construct`,
    'no row in AC_Skådespelare for AC_PLV_AC_ID' AS `Violation`,
    CAST(json_object('AC_PLV_AC_ID', CAST(c.`AC_PLV_AC_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå` c
LEFT JOIN
    `anchors`.`AC_Skådespelare` p
ON
    p.`AC_ID` = c.`AC_PLV_AC_ID`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_PLV_AC_ID`
UNION ALL
SELECT
    'AC_PLV_Skådespelare_Yrkesnivå',
    'no row in PLV_Yrkesnivå for AC_PLV_PLV_ID',
    CAST(json_object('AC_PLV_PLV_ID', CAST(c.`AC_PLV_PLV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå` c
LEFT JOIN
    `knots`.`PLV_Yrkesnivå` p
ON
    p.`PLV_ID` = c.`AC_PLV_PLV_ID`
WHERE
    p.`PLV_ID` IS NULL
GROUP BY
    c.`AC_PLV_PLV_ID`
;
-- PR_NAM_Föreställning_Namn integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_PR_NAM_Föreställning_Namn` AS
SELECT
    'PR_NAM_Föreställning_Namn' AS `Construct`,
    'no row in PR_Föreställning for PR_NAM_PR_ID' AS `Violation`,
    CAST(json_object('PR_NAM_PR_ID', CAST(c.`PR_NAM_PR_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`PR_NAM_Föreställning_Namn` c
LEFT JOIN
    `anchors`.`PR_Föreställning` p
ON
    p.`PR_ID` = c.`PR_NAM_PR_ID`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_NAM_PR_ID`
;
-- PR_LEN_Föreställning_Längd integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_PR_LEN_Föreställning_Längd` AS
SELECT
    'PR_LEN_Föreställning_Längd' AS `Construct`,
    'no row in PR_Föreställning for PR_LEN_PR_ID' AS `Violation`,
    CAST(json_object('PR_LEN_PR_ID', CAST(c.`PR_LEN_PR_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`PR_LEN_Föreställning_Längd` c
LEFT JOIN
    `anchors`.`PR_Föreställning` p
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
    'no row in AC_Skådespelare for AC_ID_partner' AS `Violation`,
    CAST(json_object('AC_ID_partner', CAST(c.`AC_ID_partner` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently` c
LEFT JOIN
    `anchors`.`AC_Skådespelare` p
ON
    p.`AC_ID` = c.`AC_ID_partner`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_partner`
UNION ALL
SELECT
    'AC_partner_AC_with_ONG_currently' AS `Construct`,
    'no row in AC_Skådespelare for AC_ID_with' AS `Violation`,
    CAST(json_object('AC_ID_with', CAST(c.`AC_ID_with` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently` c
LEFT JOIN
    `anchors`.`AC_Skådespelare` p
ON
    p.`AC_ID` = c.`AC_ID_with`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_with`
UNION ALL
SELECT
    'AC_partner_AC_with_ONG_currently' AS `Construct`,
    'no row in ONG_Pågående for ONG_ID_currently' AS `Violation`,
    CAST(json_object('ONG_ID_currently', CAST(c.`ONG_ID_currently` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently` c
LEFT JOIN
    `knots`.`ONG_Pågående` p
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
    'no row in AC_Skådespelare for AC_ID_subset' AS `Violation`,
    CAST(json_object('AC_ID_subset', CAST(c.`AC_ID_subset` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_subset_PN_of` c
LEFT JOIN
    `anchors`.`AC_Skådespelare` p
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
-- EV_in_AC_rollsattes integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_EV_in_AC_rollsattes` AS
SELECT
    'EV_in_AC_rollsattes' AS `Construct`,
    'no row in EV_Händelse for EV_ID_in' AS `Violation`,
    CAST(json_object('EV_ID_in', CAST(c.`EV_ID_in` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`EV_in_AC_rollsattes` c
LEFT JOIN
    `nexuses`.`EV_Händelse` p
ON
    p.`EV_ID` = c.`EV_ID_in`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_ID_in`
UNION ALL
SELECT
    'EV_in_AC_rollsattes' AS `Construct`,
    'no row in AC_Skådespelare for AC_ID_rollsattes' AS `Violation`,
    CAST(json_object('AC_ID_rollsattes', CAST(c.`AC_ID_rollsattes` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`EV_in_AC_rollsattes` c
LEFT JOIN
    `anchors`.`AC_Skådespelare` p
ON
    p.`AC_ID` = c.`AC_ID_rollsattes`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_rollsattes`
;
-- AC_deltar_PR_in_RAT_fick integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_deltar_PR_in_RAT_fick` AS
SELECT
    'AC_deltar_PR_in_RAT_fick' AS `Construct`,
    'no row in AC_Skådespelare for AC_ID_deltar' AS `Violation`,
    CAST(json_object('AC_ID_deltar', CAST(c.`AC_ID_deltar` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick` c
LEFT JOIN
    `anchors`.`AC_Skådespelare` p
ON
    p.`AC_ID` = c.`AC_ID_deltar`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_deltar`
UNION ALL
SELECT
    'AC_deltar_PR_in_RAT_fick' AS `Construct`,
    'no row in PR_Föreställning for PR_ID_in' AS `Violation`,
    CAST(json_object('PR_ID_in', CAST(c.`PR_ID_in` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick` c
LEFT JOIN
    `anchors`.`PR_Föreställning` p
ON
    p.`PR_ID` = c.`PR_ID_in`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_ID_in`
UNION ALL
SELECT
    'AC_deltar_PR_in_RAT_fick' AS `Construct`,
    'no row in RAT_Betyg for RAT_ID_fick' AS `Violation`,
    CAST(json_object('RAT_ID_fick', CAST(c.`RAT_ID_fick` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick` c
LEFT JOIN
    `knots`.`RAT_Betyg` p
ON
    p.`RAT_ID` = c.`RAT_ID_fick`
WHERE
    p.`RAT_ID` IS NULL
GROUP BY
    c.`RAT_ID_fick`
;
-- ST_at_PR_spelas integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_ST_at_PR_spelas` AS
SELECT
    'ST_at_PR_spelas' AS `Construct`,
    'no row in ST_Scen for ST_ID_at' AS `Violation`,
    CAST(json_object('ST_ID_at', CAST(c.`ST_ID_at` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`ST_at_PR_spelas` c
LEFT JOIN
    `anchors`.`ST_Scen` p
ON
    p.`ST_ID` = c.`ST_ID_at`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_ID_at`
UNION ALL
SELECT
    'ST_at_PR_spelas' AS `Construct`,
    'no row in PR_Föreställning for PR_ID_spelas' AS `Violation`,
    CAST(json_object('PR_ID_spelas', CAST(c.`PR_ID_spelas` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`ST_at_PR_spelas` c
LEFT JOIN
    `anchors`.`PR_Föreställning` p
ON
    p.`PR_ID` = c.`PR_ID_spelas`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_ID_spelas`
;
-- AC_förälder_AC_barn_PAT_har integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_förälder_AC_barn_PAT_har` AS
SELECT
    'AC_förälder_AC_barn_PAT_har' AS `Construct`,
    'no row in AC_Skådespelare for AC_ID_förälder' AS `Violation`,
    CAST(json_object('AC_ID_förälder', CAST(c.`AC_ID_förälder` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_förälder_AC_barn_PAT_har` c
LEFT JOIN
    `anchors`.`AC_Skådespelare` p
ON
    p.`AC_ID` = c.`AC_ID_förälder`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_förälder`
UNION ALL
SELECT
    'AC_förälder_AC_barn_PAT_har' AS `Construct`,
    'no row in AC_Skådespelare for AC_ID_barn' AS `Violation`,
    CAST(json_object('AC_ID_barn', CAST(c.`AC_ID_barn` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_förälder_AC_barn_PAT_har` c
LEFT JOIN
    `anchors`.`AC_Skådespelare` p
ON
    p.`AC_ID` = c.`AC_ID_barn`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_barn`
UNION ALL
SELECT
    'AC_förälder_AC_barn_PAT_har' AS `Construct`,
    'no row in PAT_Föräldratyp for PAT_ID_har' AS `Violation`,
    CAST(json_object('PAT_ID_har', CAST(c.`PAT_ID_har` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_förälder_AC_barn_PAT_har` c
LEFT JOIN
    `knots`.`PAT_Föräldratyp` p
ON
    p.`PAT_ID` = c.`PAT_ID_har`
WHERE
    p.`PAT_ID` IS NULL
GROUP BY
    c.`PAT_ID_har`
;
-- PR_innehåll_ST_plats_EV_of integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_PR_innehåll_ST_plats_EV_of` AS
SELECT
    'PR_innehåll_ST_plats_EV_of' AS `Construct`,
    'no row in PR_Föreställning for PR_ID_innehåll' AS `Violation`,
    CAST(json_object('PR_ID_innehåll', CAST(c.`PR_ID_innehåll` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of` c
LEFT JOIN
    `anchors`.`PR_Föreställning` p
ON
    p.`PR_ID` = c.`PR_ID_innehåll`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_ID_innehåll`
UNION ALL
SELECT
    'PR_innehåll_ST_plats_EV_of' AS `Construct`,
    'no row in ST_Scen for ST_ID_plats' AS `Violation`,
    CAST(json_object('ST_ID_plats', CAST(c.`ST_ID_plats` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of` c
LEFT JOIN
    `anchors`.`ST_Scen` p
ON
    p.`ST_ID` = c.`ST_ID_plats`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_ID_plats`
UNION ALL
SELECT
    'PR_innehåll_ST_plats_EV_of' AS `Construct`,
    'no row in EV_Händelse for EV_ID_of' AS `Violation`,
    CAST(json_object('EV_ID_of', CAST(c.`EV_ID_of` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of` c
LEFT JOIN
    `nexuses`.`EV_Händelse` p
ON
    p.`EV_ID` = c.`EV_ID_of`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_ID_of`
UNION ALL
SELECT
    'PR_innehåll_ST_plats_EV_of',
    'duplicate unique key (PR_innehåll)',
    CAST(json_object(
        'PR_ID_innehåll', CAST(d.`PR_ID_innehåll` AS VARCHAR),
        'PR_innehåll_ST_plats_EV_of_ChangedAt', CAST(d.`PR_innehåll_ST_plats_EV_of_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    d.`occurrences`
FROM (
    SELECT
        `PR_ID_innehåll`,
        `PR_innehåll_ST_plats_EV_of_ChangedAt`,
        COUNT(*) OVER (PARTITION BY `PR_ID_innehåll`, `PR_innehåll_ST_plats_EV_of_ChangedAt`) AS `occurrences`,
        row_number() OVER (PARTITION BY `PR_ID_innehåll`, `PR_innehåll_ST_plats_EV_of_ChangedAt`ORDER BY `PR_ID_innehåll`) AS `occurrence`
    FROM
        `ties`.`PR_innehåll_ST_plats_EV_of`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'PR_innehåll_ST_plats_EV_of',
    'duplicate unique key (ST_plats)',
    CAST(json_object(
        'ST_ID_plats', CAST(d.`ST_ID_plats` AS VARCHAR),
        'PR_innehåll_ST_plats_EV_of_ChangedAt', CAST(d.`PR_innehåll_ST_plats_EV_of_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    d.`occurrences`
FROM (
    SELECT
        `ST_ID_plats`,
        `PR_innehåll_ST_plats_EV_of_ChangedAt`,
        COUNT(*) OVER (PARTITION BY `ST_ID_plats`, `PR_innehåll_ST_plats_EV_of_ChangedAt`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ST_ID_plats`, `PR_innehåll_ST_plats_EV_of_ChangedAt`ORDER BY `ST_ID_plats`) AS `occurrence`
    FROM
        `ties`.`PR_innehåll_ST_plats_EV_of`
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
UNION ALL SELECT * FROM `knots`.`ic_PAT_Föräldratyp`
UNION ALL SELECT * FROM `knots`.`ic_GEN_Kön`
UNION ALL SELECT * FROM `knots`.`ic_PLV_Yrkesnivå`
UNION ALL SELECT * FROM `knots`.`ic_UTL_Utnyttjande`
UNION ALL SELECT * FROM `knots`.`ic_ONG_Pågående`
UNION ALL SELECT * FROM `knots`.`ic_RAT_Betyg`
UNION ALL SELECT * FROM `knots`.`ic_ETY_Händelsetyp`
UNION ALL SELECT * FROM `nexuses`.`ic_EV_Händelse`
UNION ALL SELECT * FROM `attributes`.`ic_EV_DAT_Händelse_Datum`
UNION ALL SELECT * FROM `attributes`.`ic_EV_AUD_Händelse_Publik`
UNION ALL SELECT * FROM `attributes`.`ic_EV_REV_Händelse_Intäkt`
UNION ALL SELECT * FROM `attributes`.`ic_EV_STA_Händelse_Status`
UNION ALL SELECT * FROM `attributes`.`ic_EV_UTL_Händelse_Utnyttjande`
UNION ALL SELECT * FROM `attributes`.`ic_EV_LVL_Händelse_Level`
UNION ALL SELECT * FROM `attributes`.`ic_ST_NAM_Scen_Namn`
UNION ALL SELECT * FROM `attributes`.`ic_ST_LOC_Scen_Plats`
UNION ALL SELECT * FROM `attributes`.`ic_ST_AVG_Scen_Medel`
UNION ALL SELECT * FROM `attributes`.`ic_ST_MIN_Scen_Minimum`
UNION ALL SELECT * FROM `attributes`.`ic_AC_NAM_Skådespelare_Namn`
UNION ALL SELECT * FROM `attributes`.`ic_AC_GEN_Skådespelare_Kön`
UNION ALL SELECT * FROM `attributes`.`ic_AC_PLV_Skådespelare_Yrkesnivå`
UNION ALL SELECT * FROM `attributes`.`ic_PR_NAM_Föreställning_Namn`
UNION ALL SELECT * FROM `attributes`.`ic_PR_LEN_Föreställning_Längd`
UNION ALL SELECT * FROM `ties`.`ic_AC_partner_AC_with_ONG_currently`
UNION ALL SELECT * FROM `ties`.`ic_AC_subset_PN_of`
UNION ALL SELECT * FROM `ties`.`ic_EV_in_AC_rollsattes`
UNION ALL SELECT * FROM `ties`.`ic_AC_deltar_PR_in_RAT_fick`
UNION ALL SELECT * FROM `ties`.`ic_ST_at_PR_spelas`
UNION ALL SELECT * FROM `ties`.`ic_AC_förälder_AC_barn_PAT_har`
UNION ALL SELECT * FROM `ties`.`ic_PR_innehåll_ST_plats_EV_of`
UNION ALL SELECT * FROM `anchors`.`ic_key_ST_Scen_1st`
UNION ALL SELECT * FROM `anchors`.`ic_key_ST_Scen_2nd`
UNION ALL SELECT * FROM `anchors`.`ic_key_AC_Skådespelare_1st`
UNION ALL SELECT * FROM `anchors`.`ic_key_PR_Föreställning_1st`
UNION ALL SELECT * FROM `nexuses`.`ic_key_EV_Händelse_1st`
;
