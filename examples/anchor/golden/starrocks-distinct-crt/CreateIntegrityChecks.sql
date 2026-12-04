-- INTEGRITY CHECKS ---------------------------------------------------------------------------------------------------
--
-- Every table is a Primary Key table, so a key is never stored twice: a row with a key that is there already replaces
-- it. StarRocks does not enforce the unique and foreign keys that the tables declare in their properties, which only tell
-- the optimizer what it may assume. A violation is therefore not an error, but wrong results. Every table that declares
-- something that can be broken has a view, ic_<table>, that returns the rows that break it:
--
--   duplicate unique key                          the value of a knot, or the identity of a posit, more than once; in a
--                                                 posit table also the same value (the same roles) at the same changing
--                                                 time, and the same anchor of a tie that is one to one
--   no row in <table> for <column>                a reference to a row that does not exist
--
-- In a concurrent-reliance-temporal model an attribute and a tie are a posit table and an annex table, each with a view
-- (ic_<posit table>, ic_<annex table>), and a third view, ic_<attribute or tie>, for what the two say together:
--
--   temporal duplicate                            two annex rows of the same assertion for the same entity, changing
--                                                 time, positing time and positor (in a model with decisiveness and
--                                                 entity integrity)
--   more than one assertion at a time             a positor that has asserted more than one posit for the same entity
--                                                 (the identifiers of a tie) and changing time at a positing time,
--                                                 positive or negative, where decisiveness says one
--   assertions that contradict at a time          the same without decisiveness: the reliabilities of what a positor
--                                                 asserts add up to more than one, a positive one as it is and a
--                                                 negative one as one plus it, which is the non-contradiction of
--                                                 transitional modeling
--   restatement                                   in an attribute or a tie that may not store them, a value that the
--                                                 positor asserts at the changing time after the one that has it already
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
-- The checks of a declared unique key count with a window, not with a GROUP BY. The optimizer takes a declared unique key
-- to be true, so a GROUP BY of it is one row for each group, and COUNT(*) is 1: the check would find nothing, whatever is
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
-- EV_DAT_Event_Date_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_DAT_Event_Date_Posit` AS
SELECT
    'EV_DAT_Event_Date_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('EV_DAT_ID', CAST(d.`EV_DAT_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `EV_DAT_ID`,
        COUNT(*) OVER (PARTITION BY `EV_DAT_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `EV_DAT_ID` ORDER BY `EV_DAT_EV_ID`) AS `occurrence`
    FROM
        `attributes`.`EV_DAT_Event_Date_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'EV_DAT_Event_Date_Posit',
    'duplicate unique key',
    CAST(json_object(
        'EV_DAT_EV_ID', CAST(`EV_DAT_EV_ID` AS VARCHAR),
        'EV_DAT_Event_Date', CAST(`EV_DAT_Event_Date` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_DAT_Event_Date_Posit`
GROUP BY
    `EV_DAT_EV_ID`,
    `EV_DAT_Event_Date`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'EV_DAT_Event_Date_Posit',
    'no row in EV_Event for EV_DAT_EV_ID',
    CAST(json_object('EV_DAT_EV_ID', CAST(c.`EV_DAT_EV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_DAT_Event_Date_Posit` c
LEFT JOIN
    `nexuses`.`EV_Event` p
ON
    p.`EV_ID` = c.`EV_DAT_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_DAT_EV_ID`
;
-- EV_DAT_Event_Date_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_DAT_Event_Date_Annex` AS
SELECT
    'EV_DAT_Event_Date_Annex' AS `Construct`,
    'no row in EV_DAT_Event_Date_Posit for EV_DAT_ID' AS `Violation`,
    CAST(json_object('EV_DAT_ID', CAST(c.`EV_DAT_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_DAT_Event_Date_Annex` c
LEFT JOIN
    `attributes`.`EV_DAT_Event_Date_Posit` p
ON
    p.`EV_DAT_ID` = c.`EV_DAT_ID`
WHERE
    p.`EV_DAT_ID` IS NULL
GROUP BY
    c.`EV_DAT_ID`
;
-- EV_DAT_Event_Date integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_EV_DAT_Event_Date` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'EV_DAT_Event_Date' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'EV_DAT_Assertion', CAST(`EV_DAT_Assertion` AS VARCHAR),
        'EV_DAT_EV_ID', CAST(`EV_DAT_EV_ID` AS VARCHAR),
        'EV_DAT_PositedAt', CAST(`EV_DAT_PositedAt` AS VARCHAR),
        'EV_DAT_Positor', CAST(`EV_DAT_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_DAT_Event_Date`
GROUP BY
    `EV_DAT_Assertion`,
    `EV_DAT_EV_ID`,
    `EV_DAT_PositedAt`,
    `EV_DAT_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'EV_DAT_Event_Date' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'EV_DAT_Positor', CAST(s.`EV_DAT_Positor` AS VARCHAR),
        'EV_DAT_EV_ID', CAST(s.`EV_DAT_EV_ID` AS VARCHAR),
        'EV_DAT_PositedAt', CAST(s.`EV_DAT_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`EV_DAT_Positor`,
        c.`EV_DAT_EV_ID`,
        c.`EV_DAT_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`EV_DAT_Positor`,
                c.`EV_DAT_EV_ID`
            ORDER BY
                c.`EV_DAT_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`EV_DAT_Positor`,
                c.`EV_DAT_EV_ID`
            ORDER BY
                c.`EV_DAT_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`EV_DAT_Positor`,
            a.`EV_DAT_EV_ID`,
            a.`EV_DAT_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`EV_DAT_ID`, a.`EV_DAT_Positor` ORDER BY a.`EV_DAT_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`EV_DAT_ID`, a.`EV_DAT_Positor` ORDER BY a.`EV_DAT_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `EV_DAT_ID`,
                `EV_DAT_Positor`,
                `EV_DAT_EV_ID`,
                `EV_DAT_PositedAt`,
                IF(`EV_DAT_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `EV_DAT_Assertion`
                    WHEN '+' THEN `EV_DAT_Reliability`
                    WHEN '-' THEN 1 + `EV_DAT_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`EV_DAT_Event_Date`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`EV_DAT_Positor`,
    s.`EV_DAT_EV_ID`,
    s.`EV_DAT_PositedAt`,
    s.`asserted`
;
-- EV_AUD_Event_Audience_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_AUD_Event_Audience_Posit` AS
SELECT
    'EV_AUD_Event_Audience_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('EV_AUD_ID', CAST(d.`EV_AUD_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `EV_AUD_ID`,
        COUNT(*) OVER (PARTITION BY `EV_AUD_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `EV_AUD_ID` ORDER BY `EV_AUD_EV_ID`) AS `occurrence`
    FROM
        `attributes`.`EV_AUD_Event_Audience_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'EV_AUD_Event_Audience_Posit',
    'duplicate unique key',
    CAST(json_object(
        'EV_AUD_EV_ID', CAST(`EV_AUD_EV_ID` AS VARCHAR),
        'EV_AUD_Event_Audience', CAST(`EV_AUD_Event_Audience` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_AUD_Event_Audience_Posit`
GROUP BY
    `EV_AUD_EV_ID`,
    `EV_AUD_Event_Audience`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'EV_AUD_Event_Audience_Posit',
    'no row in EV_Event for EV_AUD_EV_ID',
    CAST(json_object('EV_AUD_EV_ID', CAST(c.`EV_AUD_EV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_AUD_Event_Audience_Posit` c
LEFT JOIN
    `nexuses`.`EV_Event` p
ON
    p.`EV_ID` = c.`EV_AUD_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_AUD_EV_ID`
;
-- EV_AUD_Event_Audience_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_AUD_Event_Audience_Annex` AS
SELECT
    'EV_AUD_Event_Audience_Annex' AS `Construct`,
    'no row in EV_AUD_Event_Audience_Posit for EV_AUD_ID' AS `Violation`,
    CAST(json_object('EV_AUD_ID', CAST(c.`EV_AUD_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_AUD_Event_Audience_Annex` c
LEFT JOIN
    `attributes`.`EV_AUD_Event_Audience_Posit` p
ON
    p.`EV_AUD_ID` = c.`EV_AUD_ID`
WHERE
    p.`EV_AUD_ID` IS NULL
GROUP BY
    c.`EV_AUD_ID`
;
-- EV_AUD_Event_Audience integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_EV_AUD_Event_Audience` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'EV_AUD_Event_Audience' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'EV_AUD_Assertion', CAST(`EV_AUD_Assertion` AS VARCHAR),
        'EV_AUD_EV_ID', CAST(`EV_AUD_EV_ID` AS VARCHAR),
        'EV_AUD_PositedAt', CAST(`EV_AUD_PositedAt` AS VARCHAR),
        'EV_AUD_Positor', CAST(`EV_AUD_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_AUD_Event_Audience`
GROUP BY
    `EV_AUD_Assertion`,
    `EV_AUD_EV_ID`,
    `EV_AUD_PositedAt`,
    `EV_AUD_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'EV_AUD_Event_Audience' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'EV_AUD_Positor', CAST(s.`EV_AUD_Positor` AS VARCHAR),
        'EV_AUD_EV_ID', CAST(s.`EV_AUD_EV_ID` AS VARCHAR),
        'EV_AUD_PositedAt', CAST(s.`EV_AUD_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`EV_AUD_Positor`,
        c.`EV_AUD_EV_ID`,
        c.`EV_AUD_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`EV_AUD_Positor`,
                c.`EV_AUD_EV_ID`
            ORDER BY
                c.`EV_AUD_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`EV_AUD_Positor`,
                c.`EV_AUD_EV_ID`
            ORDER BY
                c.`EV_AUD_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`EV_AUD_Positor`,
            a.`EV_AUD_EV_ID`,
            a.`EV_AUD_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`EV_AUD_ID`, a.`EV_AUD_Positor` ORDER BY a.`EV_AUD_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`EV_AUD_ID`, a.`EV_AUD_Positor` ORDER BY a.`EV_AUD_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `EV_AUD_ID`,
                `EV_AUD_Positor`,
                `EV_AUD_EV_ID`,
                `EV_AUD_PositedAt`,
                IF(`EV_AUD_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `EV_AUD_Assertion`
                    WHEN '+' THEN `EV_AUD_Reliability`
                    WHEN '-' THEN 1 + `EV_AUD_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`EV_AUD_Event_Audience`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`EV_AUD_Positor`,
    s.`EV_AUD_EV_ID`,
    s.`EV_AUD_PositedAt`,
    s.`asserted`
;
-- EV_REV_Event_Revenue_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_REV_Event_Revenue_Posit` AS
SELECT
    'EV_REV_Event_Revenue_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('EV_REV_ID', CAST(d.`EV_REV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `EV_REV_ID`,
        COUNT(*) OVER (PARTITION BY `EV_REV_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `EV_REV_ID` ORDER BY `EV_REV_EV_ID`) AS `occurrence`
    FROM
        `attributes`.`EV_REV_Event_Revenue_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'EV_REV_Event_Revenue_Posit',
    'duplicate unique key',
    CAST(json_object(
        'EV_REV_EV_ID', CAST(`EV_REV_EV_ID` AS VARCHAR),
        'EV_REV_Event_Revenue', CAST(`EV_REV_Event_Revenue` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_REV_Event_Revenue_Posit`
GROUP BY
    `EV_REV_EV_ID`,
    `EV_REV_Event_Revenue`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'EV_REV_Event_Revenue_Posit',
    'no row in EV_Event for EV_REV_EV_ID',
    CAST(json_object('EV_REV_EV_ID', CAST(c.`EV_REV_EV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_REV_Event_Revenue_Posit` c
LEFT JOIN
    `nexuses`.`EV_Event` p
ON
    p.`EV_ID` = c.`EV_REV_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_REV_EV_ID`
;
-- EV_REV_Event_Revenue_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_REV_Event_Revenue_Annex` AS
SELECT
    'EV_REV_Event_Revenue_Annex' AS `Construct`,
    'no row in EV_REV_Event_Revenue_Posit for EV_REV_ID' AS `Violation`,
    CAST(json_object('EV_REV_ID', CAST(c.`EV_REV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_REV_Event_Revenue_Annex` c
LEFT JOIN
    `attributes`.`EV_REV_Event_Revenue_Posit` p
ON
    p.`EV_REV_ID` = c.`EV_REV_ID`
WHERE
    p.`EV_REV_ID` IS NULL
GROUP BY
    c.`EV_REV_ID`
;
-- EV_REV_Event_Revenue integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_EV_REV_Event_Revenue` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'EV_REV_Event_Revenue' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'EV_REV_Assertion', CAST(`EV_REV_Assertion` AS VARCHAR),
        'EV_REV_EV_ID', CAST(`EV_REV_EV_ID` AS VARCHAR),
        'EV_REV_PositedAt', CAST(`EV_REV_PositedAt` AS VARCHAR),
        'EV_REV_Positor', CAST(`EV_REV_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_REV_Event_Revenue`
GROUP BY
    `EV_REV_Assertion`,
    `EV_REV_EV_ID`,
    `EV_REV_PositedAt`,
    `EV_REV_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'EV_REV_Event_Revenue' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'EV_REV_Positor', CAST(s.`EV_REV_Positor` AS VARCHAR),
        'EV_REV_EV_ID', CAST(s.`EV_REV_EV_ID` AS VARCHAR),
        'EV_REV_PositedAt', CAST(s.`EV_REV_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`EV_REV_Positor`,
        c.`EV_REV_EV_ID`,
        c.`EV_REV_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`EV_REV_Positor`,
                c.`EV_REV_EV_ID`
            ORDER BY
                c.`EV_REV_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`EV_REV_Positor`,
                c.`EV_REV_EV_ID`
            ORDER BY
                c.`EV_REV_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`EV_REV_Positor`,
            a.`EV_REV_EV_ID`,
            a.`EV_REV_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`EV_REV_ID`, a.`EV_REV_Positor` ORDER BY a.`EV_REV_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`EV_REV_ID`, a.`EV_REV_Positor` ORDER BY a.`EV_REV_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `EV_REV_ID`,
                `EV_REV_Positor`,
                `EV_REV_EV_ID`,
                `EV_REV_PositedAt`,
                IF(`EV_REV_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `EV_REV_Assertion`
                    WHEN '+' THEN `EV_REV_Reliability`
                    WHEN '-' THEN 1 + `EV_REV_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`EV_REV_Event_Revenue`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`EV_REV_Positor`,
    s.`EV_REV_EV_ID`,
    s.`EV_REV_PositedAt`,
    s.`asserted`
;
-- EV_STA_Event_Status_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_STA_Event_Status_Posit` AS
SELECT
    'EV_STA_Event_Status_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('EV_STA_ID', CAST(d.`EV_STA_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `EV_STA_ID`,
        COUNT(*) OVER (PARTITION BY `EV_STA_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `EV_STA_ID` ORDER BY `EV_STA_EV_ID`) AS `occurrence`
    FROM
        `attributes`.`EV_STA_Event_Status_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'EV_STA_Event_Status_Posit',
    'duplicate unique key',
    CAST(json_object(
        'EV_STA_EV_ID', CAST(`EV_STA_EV_ID` AS VARCHAR),
        'EV_STA_ChangedAt', CAST(`EV_STA_ChangedAt` AS VARCHAR),
        'EV_STA_Event_Status', CAST(`EV_STA_Event_Status` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_STA_Event_Status_Posit`
GROUP BY
    `EV_STA_EV_ID`,
    `EV_STA_ChangedAt`,
    `EV_STA_Event_Status`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'EV_STA_Event_Status_Posit',
    'no row in EV_Event for EV_STA_EV_ID',
    CAST(json_object('EV_STA_EV_ID', CAST(c.`EV_STA_EV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_STA_Event_Status_Posit` c
LEFT JOIN
    `nexuses`.`EV_Event` p
ON
    p.`EV_ID` = c.`EV_STA_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_STA_EV_ID`
;
-- EV_STA_Event_Status_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_STA_Event_Status_Annex` AS
SELECT
    'EV_STA_Event_Status_Annex' AS `Construct`,
    'no row in EV_STA_Event_Status_Posit for EV_STA_ID' AS `Violation`,
    CAST(json_object('EV_STA_ID', CAST(c.`EV_STA_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_STA_Event_Status_Annex` c
LEFT JOIN
    `attributes`.`EV_STA_Event_Status_Posit` p
ON
    p.`EV_STA_ID` = c.`EV_STA_ID`
WHERE
    p.`EV_STA_ID` IS NULL
GROUP BY
    c.`EV_STA_ID`
;
-- EV_STA_Event_Status integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_EV_STA_Event_Status` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'EV_STA_Event_Status' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'EV_STA_Assertion', CAST(`EV_STA_Assertion` AS VARCHAR),
        'EV_STA_EV_ID', CAST(`EV_STA_EV_ID` AS VARCHAR),
        'EV_STA_ChangedAt', CAST(`EV_STA_ChangedAt` AS VARCHAR),
        'EV_STA_PositedAt', CAST(`EV_STA_PositedAt` AS VARCHAR),
        'EV_STA_Positor', CAST(`EV_STA_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_STA_Event_Status`
GROUP BY
    `EV_STA_Assertion`,
    `EV_STA_EV_ID`,
    `EV_STA_ChangedAt`,
    `EV_STA_PositedAt`,
    `EV_STA_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'EV_STA_Event_Status' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'EV_STA_Positor', CAST(s.`EV_STA_Positor` AS VARCHAR),
        'EV_STA_EV_ID', CAST(s.`EV_STA_EV_ID` AS VARCHAR),
        'EV_STA_ChangedAt', CAST(s.`EV_STA_ChangedAt` AS VARCHAR),
        'EV_STA_PositedAt', CAST(s.`EV_STA_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`EV_STA_Positor`,
        c.`EV_STA_EV_ID`,
        c.`EV_STA_ChangedAt`,
        c.`EV_STA_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`EV_STA_Positor`,
                c.`EV_STA_EV_ID`,
                c.`EV_STA_ChangedAt`
            ORDER BY
                c.`EV_STA_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`EV_STA_Positor`,
                c.`EV_STA_EV_ID`,
                c.`EV_STA_ChangedAt`
            ORDER BY
                c.`EV_STA_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`EV_STA_Positor`,
            a.`EV_STA_EV_ID`,
            a.`EV_STA_ChangedAt`,
            a.`EV_STA_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`EV_STA_ID`, a.`EV_STA_Positor` ORDER BY a.`EV_STA_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`EV_STA_ID`, a.`EV_STA_Positor` ORDER BY a.`EV_STA_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `EV_STA_ID`,
                `EV_STA_Positor`,
                `EV_STA_EV_ID`,
                `EV_STA_ChangedAt`,
                `EV_STA_PositedAt`,
                IF(`EV_STA_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `EV_STA_Assertion`
                    WHEN '+' THEN `EV_STA_Reliability`
                    WHEN '-' THEN 1 + `EV_STA_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`EV_STA_Event_Status`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`EV_STA_Positor`,
    s.`EV_STA_EV_ID`,
    s.`EV_STA_ChangedAt`,
    s.`EV_STA_PositedAt`,
    s.`asserted`
;
-- EV_UTL_Event_Utilization_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_UTL_Event_Utilization_Posit` AS
SELECT
    'EV_UTL_Event_Utilization_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('EV_UTL_ID', CAST(d.`EV_UTL_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `EV_UTL_ID`,
        COUNT(*) OVER (PARTITION BY `EV_UTL_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `EV_UTL_ID` ORDER BY `EV_UTL_EV_ID`) AS `occurrence`
    FROM
        `attributes`.`EV_UTL_Event_Utilization_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'EV_UTL_Event_Utilization_Posit',
    'duplicate unique key',
    CAST(json_object(
        'EV_UTL_EV_ID', CAST(`EV_UTL_EV_ID` AS VARCHAR),
        'EV_UTL_UTL_ID', CAST(`EV_UTL_UTL_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_UTL_Event_Utilization_Posit`
GROUP BY
    `EV_UTL_EV_ID`,
    `EV_UTL_UTL_ID`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'EV_UTL_Event_Utilization_Posit',
    'no row in EV_Event for EV_UTL_EV_ID',
    CAST(json_object('EV_UTL_EV_ID', CAST(c.`EV_UTL_EV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_UTL_Event_Utilization_Posit` c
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
    'EV_UTL_Event_Utilization_Posit',
    'no row in UTL_Utilization for EV_UTL_UTL_ID',
    CAST(json_object('EV_UTL_UTL_ID', CAST(c.`EV_UTL_UTL_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_UTL_Event_Utilization_Posit` c
LEFT JOIN
    `knots`.`UTL_Utilization` p
ON
    p.`UTL_ID` = c.`EV_UTL_UTL_ID`
WHERE
    p.`UTL_ID` IS NULL
GROUP BY
    c.`EV_UTL_UTL_ID`
;
-- EV_UTL_Event_Utilization_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_UTL_Event_Utilization_Annex` AS
SELECT
    'EV_UTL_Event_Utilization_Annex' AS `Construct`,
    'no row in EV_UTL_Event_Utilization_Posit for EV_UTL_ID' AS `Violation`,
    CAST(json_object('EV_UTL_ID', CAST(c.`EV_UTL_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_UTL_Event_Utilization_Annex` c
LEFT JOIN
    `attributes`.`EV_UTL_Event_Utilization_Posit` p
ON
    p.`EV_UTL_ID` = c.`EV_UTL_ID`
WHERE
    p.`EV_UTL_ID` IS NULL
GROUP BY
    c.`EV_UTL_ID`
;
-- EV_UTL_Event_Utilization integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_EV_UTL_Event_Utilization` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'EV_UTL_Event_Utilization' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'EV_UTL_Assertion', CAST(`EV_UTL_Assertion` AS VARCHAR),
        'EV_UTL_EV_ID', CAST(`EV_UTL_EV_ID` AS VARCHAR),
        'EV_UTL_PositedAt', CAST(`EV_UTL_PositedAt` AS VARCHAR),
        'EV_UTL_Positor', CAST(`EV_UTL_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_UTL_Event_Utilization`
GROUP BY
    `EV_UTL_Assertion`,
    `EV_UTL_EV_ID`,
    `EV_UTL_PositedAt`,
    `EV_UTL_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'EV_UTL_Event_Utilization' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'EV_UTL_Positor', CAST(s.`EV_UTL_Positor` AS VARCHAR),
        'EV_UTL_EV_ID', CAST(s.`EV_UTL_EV_ID` AS VARCHAR),
        'EV_UTL_PositedAt', CAST(s.`EV_UTL_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`EV_UTL_Positor`,
        c.`EV_UTL_EV_ID`,
        c.`EV_UTL_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`EV_UTL_Positor`,
                c.`EV_UTL_EV_ID`
            ORDER BY
                c.`EV_UTL_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`EV_UTL_Positor`,
                c.`EV_UTL_EV_ID`
            ORDER BY
                c.`EV_UTL_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`EV_UTL_Positor`,
            a.`EV_UTL_EV_ID`,
            a.`EV_UTL_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`EV_UTL_ID`, a.`EV_UTL_Positor` ORDER BY a.`EV_UTL_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`EV_UTL_ID`, a.`EV_UTL_Positor` ORDER BY a.`EV_UTL_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `EV_UTL_ID`,
                `EV_UTL_Positor`,
                `EV_UTL_EV_ID`,
                `EV_UTL_PositedAt`,
                IF(`EV_UTL_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `EV_UTL_Assertion`
                    WHEN '+' THEN `EV_UTL_Reliability`
                    WHEN '-' THEN 1 + `EV_UTL_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`EV_UTL_Event_Utilization`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`EV_UTL_Positor`,
    s.`EV_UTL_EV_ID`,
    s.`EV_UTL_PositedAt`,
    s.`asserted`
;
-- EV_LVL_Event_Level_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_LVL_Event_Level_Posit` AS
SELECT
    'EV_LVL_Event_Level_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('EV_LVL_ID', CAST(d.`EV_LVL_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `EV_LVL_ID`,
        COUNT(*) OVER (PARTITION BY `EV_LVL_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `EV_LVL_ID` ORDER BY `EV_LVL_EV_ID`) AS `occurrence`
    FROM
        `attributes`.`EV_LVL_Event_Level_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'EV_LVL_Event_Level_Posit',
    'duplicate unique key',
    CAST(json_object(
        'EV_LVL_EV_ID', CAST(`EV_LVL_EV_ID` AS VARCHAR),
        'EV_LVL_ChangedAt', CAST(`EV_LVL_ChangedAt` AS VARCHAR),
        'EV_LVL_PLV_ID', CAST(`EV_LVL_PLV_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_LVL_Event_Level_Posit`
GROUP BY
    `EV_LVL_EV_ID`,
    `EV_LVL_ChangedAt`,
    `EV_LVL_PLV_ID`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'EV_LVL_Event_Level_Posit',
    'no row in EV_Event for EV_LVL_EV_ID',
    CAST(json_object('EV_LVL_EV_ID', CAST(c.`EV_LVL_EV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_LVL_Event_Level_Posit` c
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
    'EV_LVL_Event_Level_Posit',
    'no row in PLV_ProfessionalLevel for EV_LVL_PLV_ID',
    CAST(json_object('EV_LVL_PLV_ID', CAST(c.`EV_LVL_PLV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_LVL_Event_Level_Posit` c
LEFT JOIN
    `knots`.`PLV_ProfessionalLevel` p
ON
    p.`PLV_ID` = c.`EV_LVL_PLV_ID`
WHERE
    p.`PLV_ID` IS NULL
GROUP BY
    c.`EV_LVL_PLV_ID`
;
-- EV_LVL_Event_Level_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_LVL_Event_Level_Annex` AS
SELECT
    'EV_LVL_Event_Level_Annex' AS `Construct`,
    'no row in EV_LVL_Event_Level_Posit for EV_LVL_ID' AS `Violation`,
    CAST(json_object('EV_LVL_ID', CAST(c.`EV_LVL_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_LVL_Event_Level_Annex` c
LEFT JOIN
    `attributes`.`EV_LVL_Event_Level_Posit` p
ON
    p.`EV_LVL_ID` = c.`EV_LVL_ID`
WHERE
    p.`EV_LVL_ID` IS NULL
GROUP BY
    c.`EV_LVL_ID`
;
-- EV_LVL_Event_Level integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_EV_LVL_Event_Level` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'EV_LVL_Event_Level' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'EV_LVL_Assertion', CAST(`EV_LVL_Assertion` AS VARCHAR),
        'EV_LVL_EV_ID', CAST(`EV_LVL_EV_ID` AS VARCHAR),
        'EV_LVL_ChangedAt', CAST(`EV_LVL_ChangedAt` AS VARCHAR),
        'EV_LVL_PositedAt', CAST(`EV_LVL_PositedAt` AS VARCHAR),
        'EV_LVL_Positor', CAST(`EV_LVL_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_LVL_Event_Level`
GROUP BY
    `EV_LVL_Assertion`,
    `EV_LVL_EV_ID`,
    `EV_LVL_ChangedAt`,
    `EV_LVL_PositedAt`,
    `EV_LVL_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'EV_LVL_Event_Level' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'EV_LVL_Positor', CAST(s.`EV_LVL_Positor` AS VARCHAR),
        'EV_LVL_EV_ID', CAST(s.`EV_LVL_EV_ID` AS VARCHAR),
        'EV_LVL_ChangedAt', CAST(s.`EV_LVL_ChangedAt` AS VARCHAR),
        'EV_LVL_PositedAt', CAST(s.`EV_LVL_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`EV_LVL_Positor`,
        c.`EV_LVL_EV_ID`,
        c.`EV_LVL_ChangedAt`,
        c.`EV_LVL_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`EV_LVL_Positor`,
                c.`EV_LVL_EV_ID`,
                c.`EV_LVL_ChangedAt`
            ORDER BY
                c.`EV_LVL_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`EV_LVL_Positor`,
                c.`EV_LVL_EV_ID`,
                c.`EV_LVL_ChangedAt`
            ORDER BY
                c.`EV_LVL_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`EV_LVL_Positor`,
            a.`EV_LVL_EV_ID`,
            a.`EV_LVL_ChangedAt`,
            a.`EV_LVL_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`EV_LVL_ID`, a.`EV_LVL_Positor` ORDER BY a.`EV_LVL_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`EV_LVL_ID`, a.`EV_LVL_Positor` ORDER BY a.`EV_LVL_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `EV_LVL_ID`,
                `EV_LVL_Positor`,
                `EV_LVL_EV_ID`,
                `EV_LVL_ChangedAt`,
                `EV_LVL_PositedAt`,
                IF(`EV_LVL_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `EV_LVL_Assertion`
                    WHEN '+' THEN `EV_LVL_Reliability`
                    WHEN '-' THEN 1 + `EV_LVL_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`EV_LVL_Event_Level`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`EV_LVL_Positor`,
    s.`EV_LVL_EV_ID`,
    s.`EV_LVL_ChangedAt`,
    s.`EV_LVL_PositedAt`,
    s.`asserted`
;
-- ST_NAM_Stage_Name_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_NAM_Stage_Name_Posit` AS
SELECT
    'ST_NAM_Stage_Name_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('ST_NAM_ID', CAST(d.`ST_NAM_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `ST_NAM_ID`,
        COUNT(*) OVER (PARTITION BY `ST_NAM_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ST_NAM_ID` ORDER BY `ST_NAM_ST_ID`) AS `occurrence`
    FROM
        `attributes`.`ST_NAM_Stage_Name_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'ST_NAM_Stage_Name_Posit',
    'duplicate unique key',
    CAST(json_object(
        'ST_NAM_ST_ID', CAST(`ST_NAM_ST_ID` AS VARCHAR),
        'ST_NAM_ChangedAt', CAST(`ST_NAM_ChangedAt` AS VARCHAR),
        'ST_NAM_Stage_Name', CAST(`ST_NAM_Stage_Name` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_NAM_Stage_Name_Posit`
GROUP BY
    `ST_NAM_ST_ID`,
    `ST_NAM_ChangedAt`,
    `ST_NAM_Stage_Name`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'ST_NAM_Stage_Name_Posit',
    'no row in ST_Stage for ST_NAM_ST_ID',
    CAST(json_object('ST_NAM_ST_ID', CAST(c.`ST_NAM_ST_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_NAM_Stage_Name_Posit` c
LEFT JOIN
    `anchors`.`ST_Stage` p
ON
    p.`ST_ID` = c.`ST_NAM_ST_ID`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_NAM_ST_ID`
;
-- ST_NAM_Stage_Name_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_NAM_Stage_Name_Annex` AS
SELECT
    'ST_NAM_Stage_Name_Annex' AS `Construct`,
    'no row in ST_NAM_Stage_Name_Posit for ST_NAM_ID' AS `Violation`,
    CAST(json_object('ST_NAM_ID', CAST(c.`ST_NAM_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_NAM_Stage_Name_Annex` c
LEFT JOIN
    `attributes`.`ST_NAM_Stage_Name_Posit` p
ON
    p.`ST_NAM_ID` = c.`ST_NAM_ID`
WHERE
    p.`ST_NAM_ID` IS NULL
GROUP BY
    c.`ST_NAM_ID`
;
-- ST_NAM_Stage_Name integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_ST_NAM_Stage_Name` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'ST_NAM_Stage_Name' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'ST_NAM_Assertion', CAST(`ST_NAM_Assertion` AS VARCHAR),
        'ST_NAM_ST_ID', CAST(`ST_NAM_ST_ID` AS VARCHAR),
        'ST_NAM_ChangedAt', CAST(`ST_NAM_ChangedAt` AS VARCHAR),
        'ST_NAM_PositedAt', CAST(`ST_NAM_PositedAt` AS VARCHAR),
        'ST_NAM_Positor', CAST(`ST_NAM_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_NAM_Stage_Name`
GROUP BY
    `ST_NAM_Assertion`,
    `ST_NAM_ST_ID`,
    `ST_NAM_ChangedAt`,
    `ST_NAM_PositedAt`,
    `ST_NAM_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'ST_NAM_Stage_Name' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'ST_NAM_Positor', CAST(s.`ST_NAM_Positor` AS VARCHAR),
        'ST_NAM_ST_ID', CAST(s.`ST_NAM_ST_ID` AS VARCHAR),
        'ST_NAM_ChangedAt', CAST(s.`ST_NAM_ChangedAt` AS VARCHAR),
        'ST_NAM_PositedAt', CAST(s.`ST_NAM_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`ST_NAM_Positor`,
        c.`ST_NAM_ST_ID`,
        c.`ST_NAM_ChangedAt`,
        c.`ST_NAM_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`ST_NAM_Positor`,
                c.`ST_NAM_ST_ID`,
                c.`ST_NAM_ChangedAt`
            ORDER BY
                c.`ST_NAM_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`ST_NAM_Positor`,
                c.`ST_NAM_ST_ID`,
                c.`ST_NAM_ChangedAt`
            ORDER BY
                c.`ST_NAM_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`ST_NAM_Positor`,
            a.`ST_NAM_ST_ID`,
            a.`ST_NAM_ChangedAt`,
            a.`ST_NAM_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`ST_NAM_ID`, a.`ST_NAM_Positor` ORDER BY a.`ST_NAM_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`ST_NAM_ID`, a.`ST_NAM_Positor` ORDER BY a.`ST_NAM_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `ST_NAM_ID`,
                `ST_NAM_Positor`,
                `ST_NAM_ST_ID`,
                `ST_NAM_ChangedAt`,
                `ST_NAM_PositedAt`,
                IF(`ST_NAM_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `ST_NAM_Assertion`
                    WHEN '+' THEN `ST_NAM_Reliability`
                    WHEN '-' THEN 1 + `ST_NAM_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`ST_NAM_Stage_Name`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`ST_NAM_Positor`,
    s.`ST_NAM_ST_ID`,
    s.`ST_NAM_ChangedAt`,
    s.`ST_NAM_PositedAt`,
    s.`asserted`
;
-- ST_LOC_Stage_Location_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_LOC_Stage_Location_Posit` AS
SELECT
    'ST_LOC_Stage_Location_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('ST_LOC_ID', CAST(d.`ST_LOC_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `ST_LOC_ID`,
        COUNT(*) OVER (PARTITION BY `ST_LOC_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ST_LOC_ID` ORDER BY `ST_LOC_ST_ID`) AS `occurrence`
    FROM
        `attributes`.`ST_LOC_Stage_Location_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'ST_LOC_Stage_Location_Posit',
    'duplicate unique key',
    CAST(json_object(
        'ST_LOC_ST_ID', CAST(`ST_LOC_ST_ID` AS VARCHAR),
        'ST_LOC_Checksum', CAST(`ST_LOC_Checksum` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_LOC_Stage_Location_Posit`
GROUP BY
    `ST_LOC_ST_ID`,
    `ST_LOC_Checksum`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'ST_LOC_Stage_Location_Posit',
    'no row in ST_Stage for ST_LOC_ST_ID',
    CAST(json_object('ST_LOC_ST_ID', CAST(c.`ST_LOC_ST_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_LOC_Stage_Location_Posit` c
LEFT JOIN
    `anchors`.`ST_Stage` p
ON
    p.`ST_ID` = c.`ST_LOC_ST_ID`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_LOC_ST_ID`
;
-- ST_LOC_Stage_Location_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_LOC_Stage_Location_Annex` AS
SELECT
    'ST_LOC_Stage_Location_Annex' AS `Construct`,
    'no row in ST_LOC_Stage_Location_Posit for ST_LOC_ID' AS `Violation`,
    CAST(json_object('ST_LOC_ID', CAST(c.`ST_LOC_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_LOC_Stage_Location_Annex` c
LEFT JOIN
    `attributes`.`ST_LOC_Stage_Location_Posit` p
ON
    p.`ST_LOC_ID` = c.`ST_LOC_ID`
WHERE
    p.`ST_LOC_ID` IS NULL
GROUP BY
    c.`ST_LOC_ID`
;
-- ST_LOC_Stage_Location integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_ST_LOC_Stage_Location` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'ST_LOC_Stage_Location' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'ST_LOC_Assertion', CAST(`ST_LOC_Assertion` AS VARCHAR),
        'ST_LOC_ST_ID', CAST(`ST_LOC_ST_ID` AS VARCHAR),
        'ST_LOC_PositedAt', CAST(`ST_LOC_PositedAt` AS VARCHAR),
        'ST_LOC_Positor', CAST(`ST_LOC_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_LOC_Stage_Location`
GROUP BY
    `ST_LOC_Assertion`,
    `ST_LOC_ST_ID`,
    `ST_LOC_PositedAt`,
    `ST_LOC_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'ST_LOC_Stage_Location' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'ST_LOC_Positor', CAST(s.`ST_LOC_Positor` AS VARCHAR),
        'ST_LOC_ST_ID', CAST(s.`ST_LOC_ST_ID` AS VARCHAR),
        'ST_LOC_PositedAt', CAST(s.`ST_LOC_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`ST_LOC_Positor`,
        c.`ST_LOC_ST_ID`,
        c.`ST_LOC_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`ST_LOC_Positor`,
                c.`ST_LOC_ST_ID`
            ORDER BY
                c.`ST_LOC_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`ST_LOC_Positor`,
                c.`ST_LOC_ST_ID`
            ORDER BY
                c.`ST_LOC_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`ST_LOC_Positor`,
            a.`ST_LOC_ST_ID`,
            a.`ST_LOC_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`ST_LOC_ID`, a.`ST_LOC_Positor` ORDER BY a.`ST_LOC_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`ST_LOC_ID`, a.`ST_LOC_Positor` ORDER BY a.`ST_LOC_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `ST_LOC_ID`,
                `ST_LOC_Positor`,
                `ST_LOC_ST_ID`,
                `ST_LOC_PositedAt`,
                IF(`ST_LOC_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `ST_LOC_Assertion`
                    WHEN '+' THEN `ST_LOC_Reliability`
                    WHEN '-' THEN 1 + `ST_LOC_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`ST_LOC_Stage_Location`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`ST_LOC_Positor`,
    s.`ST_LOC_ST_ID`,
    s.`ST_LOC_PositedAt`,
    s.`asserted`
;
-- ST_AVG_Stage_Average_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_AVG_Stage_Average_Posit` AS
SELECT
    'ST_AVG_Stage_Average_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('ST_AVG_ID', CAST(d.`ST_AVG_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `ST_AVG_ID`,
        COUNT(*) OVER (PARTITION BY `ST_AVG_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ST_AVG_ID` ORDER BY `ST_AVG_ST_ID`) AS `occurrence`
    FROM
        `attributes`.`ST_AVG_Stage_Average_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'ST_AVG_Stage_Average_Posit',
    'duplicate unique key',
    CAST(json_object(
        'ST_AVG_ST_ID', CAST(`ST_AVG_ST_ID` AS VARCHAR),
        'ST_AVG_ChangedAt', CAST(`ST_AVG_ChangedAt` AS VARCHAR),
        'ST_AVG_UTL_ID', CAST(`ST_AVG_UTL_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_AVG_Stage_Average_Posit`
GROUP BY
    `ST_AVG_ST_ID`,
    `ST_AVG_ChangedAt`,
    `ST_AVG_UTL_ID`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'ST_AVG_Stage_Average_Posit',
    'no row in ST_Stage for ST_AVG_ST_ID',
    CAST(json_object('ST_AVG_ST_ID', CAST(c.`ST_AVG_ST_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_AVG_Stage_Average_Posit` c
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
    'ST_AVG_Stage_Average_Posit',
    'no row in UTL_Utilization for ST_AVG_UTL_ID',
    CAST(json_object('ST_AVG_UTL_ID', CAST(c.`ST_AVG_UTL_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_AVG_Stage_Average_Posit` c
LEFT JOIN
    `knots`.`UTL_Utilization` p
ON
    p.`UTL_ID` = c.`ST_AVG_UTL_ID`
WHERE
    p.`UTL_ID` IS NULL
GROUP BY
    c.`ST_AVG_UTL_ID`
;
-- ST_AVG_Stage_Average_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_AVG_Stage_Average_Annex` AS
SELECT
    'ST_AVG_Stage_Average_Annex' AS `Construct`,
    'no row in ST_AVG_Stage_Average_Posit for ST_AVG_ID' AS `Violation`,
    CAST(json_object('ST_AVG_ID', CAST(c.`ST_AVG_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_AVG_Stage_Average_Annex` c
LEFT JOIN
    `attributes`.`ST_AVG_Stage_Average_Posit` p
ON
    p.`ST_AVG_ID` = c.`ST_AVG_ID`
WHERE
    p.`ST_AVG_ID` IS NULL
GROUP BY
    c.`ST_AVG_ID`
;
-- ST_AVG_Stage_Average integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_ST_AVG_Stage_Average` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'ST_AVG_Stage_Average' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'ST_AVG_Assertion', CAST(`ST_AVG_Assertion` AS VARCHAR),
        'ST_AVG_ST_ID', CAST(`ST_AVG_ST_ID` AS VARCHAR),
        'ST_AVG_ChangedAt', CAST(`ST_AVG_ChangedAt` AS VARCHAR),
        'ST_AVG_PositedAt', CAST(`ST_AVG_PositedAt` AS VARCHAR),
        'ST_AVG_Positor', CAST(`ST_AVG_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_AVG_Stage_Average`
GROUP BY
    `ST_AVG_Assertion`,
    `ST_AVG_ST_ID`,
    `ST_AVG_ChangedAt`,
    `ST_AVG_PositedAt`,
    `ST_AVG_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'ST_AVG_Stage_Average' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'ST_AVG_Positor', CAST(s.`ST_AVG_Positor` AS VARCHAR),
        'ST_AVG_ST_ID', CAST(s.`ST_AVG_ST_ID` AS VARCHAR),
        'ST_AVG_ChangedAt', CAST(s.`ST_AVG_ChangedAt` AS VARCHAR),
        'ST_AVG_PositedAt', CAST(s.`ST_AVG_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`ST_AVG_Positor`,
        c.`ST_AVG_ST_ID`,
        c.`ST_AVG_ChangedAt`,
        c.`ST_AVG_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`ST_AVG_Positor`,
                c.`ST_AVG_ST_ID`,
                c.`ST_AVG_ChangedAt`
            ORDER BY
                c.`ST_AVG_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`ST_AVG_Positor`,
                c.`ST_AVG_ST_ID`,
                c.`ST_AVG_ChangedAt`
            ORDER BY
                c.`ST_AVG_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`ST_AVG_Positor`,
            a.`ST_AVG_ST_ID`,
            a.`ST_AVG_ChangedAt`,
            a.`ST_AVG_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`ST_AVG_ID`, a.`ST_AVG_Positor` ORDER BY a.`ST_AVG_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`ST_AVG_ID`, a.`ST_AVG_Positor` ORDER BY a.`ST_AVG_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `ST_AVG_ID`,
                `ST_AVG_Positor`,
                `ST_AVG_ST_ID`,
                `ST_AVG_ChangedAt`,
                `ST_AVG_PositedAt`,
                IF(`ST_AVG_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `ST_AVG_Assertion`
                    WHEN '+' THEN `ST_AVG_Reliability`
                    WHEN '-' THEN 1 + `ST_AVG_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`ST_AVG_Stage_Average`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`ST_AVG_Positor`,
    s.`ST_AVG_ST_ID`,
    s.`ST_AVG_ChangedAt`,
    s.`ST_AVG_PositedAt`,
    s.`asserted`
UNION ALL
-- restatement in what is in effect: the latest annex row of each posit of a positor, when it asserts the posit
SELECT
    'ST_AVG_Stage_Average',
    'restatement',
    CAST(json_object(
        'ST_AVG_Positor', CAST(v.`ST_AVG_Positor` AS VARCHAR),
        'ST_AVG_ST_ID', CAST(v.`ST_AVG_ST_ID` AS VARCHAR),
        'ST_AVG_ChangedAt', CAST(v.`ST_AVG_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    1
FROM (
    SELECT
        e.`ST_AVG_Positor`,
        e.`ST_AVG_ST_ID`,
        e.`ST_AVG_ChangedAt`,
        e.`ST_AVG_UTL_ID` AS `compared`,
        LAG(e.`ST_AVG_UTL_ID`) OVER (
            PARTITION BY e.`ST_AVG_Positor`, e.`ST_AVG_ST_ID`
            ORDER BY e.`ST_AVG_ChangedAt`, e.`ST_AVG_ID`
        ) AS `previous`,
        LAG(e.`ST_AVG_ChangedAt`) OVER (
            PARTITION BY e.`ST_AVG_Positor`, e.`ST_AVG_ST_ID`
            ORDER BY e.`ST_AVG_ChangedAt`, e.`ST_AVG_ID`
        ) AS `previous_changing`
    FROM (
        SELECT
            l.`ST_AVG_ID`,
            l.`ST_AVG_Positor`,
            l.`ST_AVG_ST_ID`,
            l.`ST_AVG_ChangedAt`,
            l.`ST_AVG_UTL_ID`,
            l.`ST_AVG_Assertion`,
            row_number() OVER (
                PARTITION BY l.`ST_AVG_ID`, l.`ST_AVG_Positor`
                ORDER BY l.`ST_AVG_PositedAt` DESC
            ) AS `latest`
        FROM
            `attributes`.`ST_AVG_Stage_Average` l
    ) e
    WHERE
        e.`latest` = 1
    AND
        e.`ST_AVG_Assertion` = '+'
) v
WHERE
    v.`compared` = v.`previous`
AND
    v.`previous_changing` < v.`ST_AVG_ChangedAt`
;
-- ST_MIN_Stage_Minimum_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_MIN_Stage_Minimum_Posit` AS
SELECT
    'ST_MIN_Stage_Minimum_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('ST_MIN_ID', CAST(d.`ST_MIN_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `ST_MIN_ID`,
        COUNT(*) OVER (PARTITION BY `ST_MIN_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ST_MIN_ID` ORDER BY `ST_MIN_ST_ID`) AS `occurrence`
    FROM
        `attributes`.`ST_MIN_Stage_Minimum_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'ST_MIN_Stage_Minimum_Posit',
    'duplicate unique key',
    CAST(json_object(
        'ST_MIN_ST_ID', CAST(`ST_MIN_ST_ID` AS VARCHAR),
        'ST_MIN_UTL_ID', CAST(`ST_MIN_UTL_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_MIN_Stage_Minimum_Posit`
GROUP BY
    `ST_MIN_ST_ID`,
    `ST_MIN_UTL_ID`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'ST_MIN_Stage_Minimum_Posit',
    'no row in ST_Stage for ST_MIN_ST_ID',
    CAST(json_object('ST_MIN_ST_ID', CAST(c.`ST_MIN_ST_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_MIN_Stage_Minimum_Posit` c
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
    'ST_MIN_Stage_Minimum_Posit',
    'no row in UTL_Utilization for ST_MIN_UTL_ID',
    CAST(json_object('ST_MIN_UTL_ID', CAST(c.`ST_MIN_UTL_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_MIN_Stage_Minimum_Posit` c
LEFT JOIN
    `knots`.`UTL_Utilization` p
ON
    p.`UTL_ID` = c.`ST_MIN_UTL_ID`
WHERE
    p.`UTL_ID` IS NULL
GROUP BY
    c.`ST_MIN_UTL_ID`
;
-- ST_MIN_Stage_Minimum_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_MIN_Stage_Minimum_Annex` AS
SELECT
    'ST_MIN_Stage_Minimum_Annex' AS `Construct`,
    'no row in ST_MIN_Stage_Minimum_Posit for ST_MIN_ID' AS `Violation`,
    CAST(json_object('ST_MIN_ID', CAST(c.`ST_MIN_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_MIN_Stage_Minimum_Annex` c
LEFT JOIN
    `attributes`.`ST_MIN_Stage_Minimum_Posit` p
ON
    p.`ST_MIN_ID` = c.`ST_MIN_ID`
WHERE
    p.`ST_MIN_ID` IS NULL
GROUP BY
    c.`ST_MIN_ID`
;
-- ST_MIN_Stage_Minimum integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_ST_MIN_Stage_Minimum` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'ST_MIN_Stage_Minimum' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'ST_MIN_Assertion', CAST(`ST_MIN_Assertion` AS VARCHAR),
        'ST_MIN_ST_ID', CAST(`ST_MIN_ST_ID` AS VARCHAR),
        'ST_MIN_PositedAt', CAST(`ST_MIN_PositedAt` AS VARCHAR),
        'ST_MIN_Positor', CAST(`ST_MIN_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_MIN_Stage_Minimum`
GROUP BY
    `ST_MIN_Assertion`,
    `ST_MIN_ST_ID`,
    `ST_MIN_PositedAt`,
    `ST_MIN_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'ST_MIN_Stage_Minimum' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'ST_MIN_Positor', CAST(s.`ST_MIN_Positor` AS VARCHAR),
        'ST_MIN_ST_ID', CAST(s.`ST_MIN_ST_ID` AS VARCHAR),
        'ST_MIN_PositedAt', CAST(s.`ST_MIN_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`ST_MIN_Positor`,
        c.`ST_MIN_ST_ID`,
        c.`ST_MIN_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`ST_MIN_Positor`,
                c.`ST_MIN_ST_ID`
            ORDER BY
                c.`ST_MIN_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`ST_MIN_Positor`,
                c.`ST_MIN_ST_ID`
            ORDER BY
                c.`ST_MIN_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`ST_MIN_Positor`,
            a.`ST_MIN_ST_ID`,
            a.`ST_MIN_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`ST_MIN_ID`, a.`ST_MIN_Positor` ORDER BY a.`ST_MIN_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`ST_MIN_ID`, a.`ST_MIN_Positor` ORDER BY a.`ST_MIN_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `ST_MIN_ID`,
                `ST_MIN_Positor`,
                `ST_MIN_ST_ID`,
                `ST_MIN_PositedAt`,
                IF(`ST_MIN_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `ST_MIN_Assertion`
                    WHEN '+' THEN `ST_MIN_Reliability`
                    WHEN '-' THEN 1 + `ST_MIN_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`ST_MIN_Stage_Minimum`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`ST_MIN_Positor`,
    s.`ST_MIN_ST_ID`,
    s.`ST_MIN_PositedAt`,
    s.`asserted`
;
-- AC_NAM_Actor_Name_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_NAM_Actor_Name_Posit` AS
SELECT
    'AC_NAM_Actor_Name_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('AC_NAM_ID', CAST(d.`AC_NAM_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `AC_NAM_ID`,
        COUNT(*) OVER (PARTITION BY `AC_NAM_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `AC_NAM_ID` ORDER BY `AC_NAM_AC_ID`) AS `occurrence`
    FROM
        `attributes`.`AC_NAM_Actor_Name_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'AC_NAM_Actor_Name_Posit',
    'duplicate unique key',
    CAST(json_object(
        'AC_NAM_AC_ID', CAST(`AC_NAM_AC_ID` AS VARCHAR),
        'AC_NAM_ChangedAt', CAST(`AC_NAM_ChangedAt` AS VARCHAR),
        'AC_NAM_Actor_Name', CAST(`AC_NAM_Actor_Name` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_NAM_Actor_Name_Posit`
GROUP BY
    `AC_NAM_AC_ID`,
    `AC_NAM_ChangedAt`,
    `AC_NAM_Actor_Name`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_NAM_Actor_Name_Posit',
    'no row in AC_Actor for AC_NAM_AC_ID',
    CAST(json_object('AC_NAM_AC_ID', CAST(c.`AC_NAM_AC_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_NAM_Actor_Name_Posit` c
LEFT JOIN
    `anchors`.`AC_Actor` p
ON
    p.`AC_ID` = c.`AC_NAM_AC_ID`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_NAM_AC_ID`
;
-- AC_NAM_Actor_Name_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_NAM_Actor_Name_Annex` AS
SELECT
    'AC_NAM_Actor_Name_Annex' AS `Construct`,
    'no row in AC_NAM_Actor_Name_Posit for AC_NAM_ID' AS `Violation`,
    CAST(json_object('AC_NAM_ID', CAST(c.`AC_NAM_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_NAM_Actor_Name_Annex` c
LEFT JOIN
    `attributes`.`AC_NAM_Actor_Name_Posit` p
ON
    p.`AC_NAM_ID` = c.`AC_NAM_ID`
WHERE
    p.`AC_NAM_ID` IS NULL
GROUP BY
    c.`AC_NAM_ID`
;
-- AC_NAM_Actor_Name integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_AC_NAM_Actor_Name` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'AC_NAM_Actor_Name' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'AC_NAM_Assertion', CAST(`AC_NAM_Assertion` AS VARCHAR),
        'AC_NAM_AC_ID', CAST(`AC_NAM_AC_ID` AS VARCHAR),
        'AC_NAM_ChangedAt', CAST(`AC_NAM_ChangedAt` AS VARCHAR),
        'AC_NAM_PositedAt', CAST(`AC_NAM_PositedAt` AS VARCHAR),
        'AC_NAM_Positor', CAST(`AC_NAM_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_NAM_Actor_Name`
GROUP BY
    `AC_NAM_Assertion`,
    `AC_NAM_AC_ID`,
    `AC_NAM_ChangedAt`,
    `AC_NAM_PositedAt`,
    `AC_NAM_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'AC_NAM_Actor_Name' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'AC_NAM_Positor', CAST(s.`AC_NAM_Positor` AS VARCHAR),
        'AC_NAM_AC_ID', CAST(s.`AC_NAM_AC_ID` AS VARCHAR),
        'AC_NAM_ChangedAt', CAST(s.`AC_NAM_ChangedAt` AS VARCHAR),
        'AC_NAM_PositedAt', CAST(s.`AC_NAM_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`AC_NAM_Positor`,
        c.`AC_NAM_AC_ID`,
        c.`AC_NAM_ChangedAt`,
        c.`AC_NAM_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`AC_NAM_Positor`,
                c.`AC_NAM_AC_ID`,
                c.`AC_NAM_ChangedAt`
            ORDER BY
                c.`AC_NAM_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`AC_NAM_Positor`,
                c.`AC_NAM_AC_ID`,
                c.`AC_NAM_ChangedAt`
            ORDER BY
                c.`AC_NAM_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`AC_NAM_Positor`,
            a.`AC_NAM_AC_ID`,
            a.`AC_NAM_ChangedAt`,
            a.`AC_NAM_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`AC_NAM_ID`, a.`AC_NAM_Positor` ORDER BY a.`AC_NAM_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`AC_NAM_ID`, a.`AC_NAM_Positor` ORDER BY a.`AC_NAM_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `AC_NAM_ID`,
                `AC_NAM_Positor`,
                `AC_NAM_AC_ID`,
                `AC_NAM_ChangedAt`,
                `AC_NAM_PositedAt`,
                IF(`AC_NAM_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `AC_NAM_Assertion`
                    WHEN '+' THEN `AC_NAM_Reliability`
                    WHEN '-' THEN 1 + `AC_NAM_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`AC_NAM_Actor_Name`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`AC_NAM_Positor`,
    s.`AC_NAM_AC_ID`,
    s.`AC_NAM_ChangedAt`,
    s.`AC_NAM_PositedAt`,
    s.`asserted`
UNION ALL
-- restatement in what is in effect: the latest annex row of each posit of a positor, when it asserts the posit
SELECT
    'AC_NAM_Actor_Name',
    'restatement',
    CAST(json_object(
        'AC_NAM_Positor', CAST(v.`AC_NAM_Positor` AS VARCHAR),
        'AC_NAM_AC_ID', CAST(v.`AC_NAM_AC_ID` AS VARCHAR),
        'AC_NAM_ChangedAt', CAST(v.`AC_NAM_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    1
FROM (
    SELECT
        e.`AC_NAM_Positor`,
        e.`AC_NAM_AC_ID`,
        e.`AC_NAM_ChangedAt`,
        e.`AC_NAM_Actor_Name` AS `compared`,
        LAG(e.`AC_NAM_Actor_Name`) OVER (
            PARTITION BY e.`AC_NAM_Positor`, e.`AC_NAM_AC_ID`
            ORDER BY e.`AC_NAM_ChangedAt`, e.`AC_NAM_ID`
        ) AS `previous`,
        LAG(e.`AC_NAM_ChangedAt`) OVER (
            PARTITION BY e.`AC_NAM_Positor`, e.`AC_NAM_AC_ID`
            ORDER BY e.`AC_NAM_ChangedAt`, e.`AC_NAM_ID`
        ) AS `previous_changing`
    FROM (
        SELECT
            l.`AC_NAM_ID`,
            l.`AC_NAM_Positor`,
            l.`AC_NAM_AC_ID`,
            l.`AC_NAM_ChangedAt`,
            l.`AC_NAM_Actor_Name`,
            l.`AC_NAM_Assertion`,
            row_number() OVER (
                PARTITION BY l.`AC_NAM_ID`, l.`AC_NAM_Positor`
                ORDER BY l.`AC_NAM_PositedAt` DESC
            ) AS `latest`
        FROM
            `attributes`.`AC_NAM_Actor_Name` l
    ) e
    WHERE
        e.`latest` = 1
    AND
        e.`AC_NAM_Assertion` = '+'
) v
WHERE
    v.`compared` = v.`previous`
AND
    v.`previous_changing` < v.`AC_NAM_ChangedAt`
;
-- AC_GEN_Actor_Gender_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_GEN_Actor_Gender_Posit` AS
SELECT
    'AC_GEN_Actor_Gender_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('AC_GEN_ID', CAST(d.`AC_GEN_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `AC_GEN_ID`,
        COUNT(*) OVER (PARTITION BY `AC_GEN_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `AC_GEN_ID` ORDER BY `AC_GEN_AC_ID`) AS `occurrence`
    FROM
        `attributes`.`AC_GEN_Actor_Gender_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'AC_GEN_Actor_Gender_Posit',
    'duplicate unique key',
    CAST(json_object(
        'AC_GEN_AC_ID', CAST(`AC_GEN_AC_ID` AS VARCHAR),
        'AC_GEN_GEN_ID', CAST(`AC_GEN_GEN_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_GEN_Actor_Gender_Posit`
GROUP BY
    `AC_GEN_AC_ID`,
    `AC_GEN_GEN_ID`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_GEN_Actor_Gender_Posit',
    'no row in AC_Actor for AC_GEN_AC_ID',
    CAST(json_object('AC_GEN_AC_ID', CAST(c.`AC_GEN_AC_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_GEN_Actor_Gender_Posit` c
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
    'AC_GEN_Actor_Gender_Posit',
    'no row in GEN_Gender for AC_GEN_GEN_ID',
    CAST(json_object('AC_GEN_GEN_ID', CAST(c.`AC_GEN_GEN_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_GEN_Actor_Gender_Posit` c
LEFT JOIN
    `knots`.`GEN_Gender` p
ON
    p.`GEN_ID` = c.`AC_GEN_GEN_ID`
WHERE
    p.`GEN_ID` IS NULL
GROUP BY
    c.`AC_GEN_GEN_ID`
;
-- AC_GEN_Actor_Gender_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_GEN_Actor_Gender_Annex` AS
SELECT
    'AC_GEN_Actor_Gender_Annex' AS `Construct`,
    'no row in AC_GEN_Actor_Gender_Posit for AC_GEN_ID' AS `Violation`,
    CAST(json_object('AC_GEN_ID', CAST(c.`AC_GEN_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_GEN_Actor_Gender_Annex` c
LEFT JOIN
    `attributes`.`AC_GEN_Actor_Gender_Posit` p
ON
    p.`AC_GEN_ID` = c.`AC_GEN_ID`
WHERE
    p.`AC_GEN_ID` IS NULL
GROUP BY
    c.`AC_GEN_ID`
;
-- AC_GEN_Actor_Gender integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_AC_GEN_Actor_Gender` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'AC_GEN_Actor_Gender' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'AC_GEN_Assertion', CAST(`AC_GEN_Assertion` AS VARCHAR),
        'AC_GEN_AC_ID', CAST(`AC_GEN_AC_ID` AS VARCHAR),
        'AC_GEN_PositedAt', CAST(`AC_GEN_PositedAt` AS VARCHAR),
        'AC_GEN_Positor', CAST(`AC_GEN_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_GEN_Actor_Gender`
GROUP BY
    `AC_GEN_Assertion`,
    `AC_GEN_AC_ID`,
    `AC_GEN_PositedAt`,
    `AC_GEN_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'AC_GEN_Actor_Gender' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'AC_GEN_Positor', CAST(s.`AC_GEN_Positor` AS VARCHAR),
        'AC_GEN_AC_ID', CAST(s.`AC_GEN_AC_ID` AS VARCHAR),
        'AC_GEN_PositedAt', CAST(s.`AC_GEN_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`AC_GEN_Positor`,
        c.`AC_GEN_AC_ID`,
        c.`AC_GEN_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`AC_GEN_Positor`,
                c.`AC_GEN_AC_ID`
            ORDER BY
                c.`AC_GEN_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`AC_GEN_Positor`,
                c.`AC_GEN_AC_ID`
            ORDER BY
                c.`AC_GEN_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`AC_GEN_Positor`,
            a.`AC_GEN_AC_ID`,
            a.`AC_GEN_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`AC_GEN_ID`, a.`AC_GEN_Positor` ORDER BY a.`AC_GEN_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`AC_GEN_ID`, a.`AC_GEN_Positor` ORDER BY a.`AC_GEN_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `AC_GEN_ID`,
                `AC_GEN_Positor`,
                `AC_GEN_AC_ID`,
                `AC_GEN_PositedAt`,
                IF(`AC_GEN_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `AC_GEN_Assertion`
                    WHEN '+' THEN `AC_GEN_Reliability`
                    WHEN '-' THEN 1 + `AC_GEN_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`AC_GEN_Actor_Gender`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`AC_GEN_Positor`,
    s.`AC_GEN_AC_ID`,
    s.`AC_GEN_PositedAt`,
    s.`asserted`
;
-- AC_PLV_Actor_ProfessionalLevel_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_PLV_Actor_ProfessionalLevel_Posit` AS
SELECT
    'AC_PLV_Actor_ProfessionalLevel_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('AC_PLV_ID', CAST(d.`AC_PLV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `AC_PLV_ID`,
        COUNT(*) OVER (PARTITION BY `AC_PLV_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `AC_PLV_ID` ORDER BY `AC_PLV_AC_ID`) AS `occurrence`
    FROM
        `attributes`.`AC_PLV_Actor_ProfessionalLevel_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'AC_PLV_Actor_ProfessionalLevel_Posit',
    'duplicate unique key',
    CAST(json_object(
        'AC_PLV_AC_ID', CAST(`AC_PLV_AC_ID` AS VARCHAR),
        'AC_PLV_ChangedAt', CAST(`AC_PLV_ChangedAt` AS VARCHAR),
        'AC_PLV_PLV_ID', CAST(`AC_PLV_PLV_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_PLV_Actor_ProfessionalLevel_Posit`
GROUP BY
    `AC_PLV_AC_ID`,
    `AC_PLV_ChangedAt`,
    `AC_PLV_PLV_ID`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_PLV_Actor_ProfessionalLevel_Posit',
    'no row in AC_Actor for AC_PLV_AC_ID',
    CAST(json_object('AC_PLV_AC_ID', CAST(c.`AC_PLV_AC_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_PLV_Actor_ProfessionalLevel_Posit` c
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
    'AC_PLV_Actor_ProfessionalLevel_Posit',
    'no row in PLV_ProfessionalLevel for AC_PLV_PLV_ID',
    CAST(json_object('AC_PLV_PLV_ID', CAST(c.`AC_PLV_PLV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_PLV_Actor_ProfessionalLevel_Posit` c
LEFT JOIN
    `knots`.`PLV_ProfessionalLevel` p
ON
    p.`PLV_ID` = c.`AC_PLV_PLV_ID`
WHERE
    p.`PLV_ID` IS NULL
GROUP BY
    c.`AC_PLV_PLV_ID`
;
-- AC_PLV_Actor_ProfessionalLevel_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_PLV_Actor_ProfessionalLevel_Annex` AS
SELECT
    'AC_PLV_Actor_ProfessionalLevel_Annex' AS `Construct`,
    'no row in AC_PLV_Actor_ProfessionalLevel_Posit for AC_PLV_ID' AS `Violation`,
    CAST(json_object('AC_PLV_ID', CAST(c.`AC_PLV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_PLV_Actor_ProfessionalLevel_Annex` c
LEFT JOIN
    `attributes`.`AC_PLV_Actor_ProfessionalLevel_Posit` p
ON
    p.`AC_PLV_ID` = c.`AC_PLV_ID`
WHERE
    p.`AC_PLV_ID` IS NULL
GROUP BY
    c.`AC_PLV_ID`
;
-- AC_PLV_Actor_ProfessionalLevel integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_AC_PLV_Actor_ProfessionalLevel` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'AC_PLV_Actor_ProfessionalLevel' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'AC_PLV_Assertion', CAST(`AC_PLV_Assertion` AS VARCHAR),
        'AC_PLV_AC_ID', CAST(`AC_PLV_AC_ID` AS VARCHAR),
        'AC_PLV_ChangedAt', CAST(`AC_PLV_ChangedAt` AS VARCHAR),
        'AC_PLV_PositedAt', CAST(`AC_PLV_PositedAt` AS VARCHAR),
        'AC_PLV_Positor', CAST(`AC_PLV_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_PLV_Actor_ProfessionalLevel`
GROUP BY
    `AC_PLV_Assertion`,
    `AC_PLV_AC_ID`,
    `AC_PLV_ChangedAt`,
    `AC_PLV_PositedAt`,
    `AC_PLV_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'AC_PLV_Actor_ProfessionalLevel' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'AC_PLV_Positor', CAST(s.`AC_PLV_Positor` AS VARCHAR),
        'AC_PLV_AC_ID', CAST(s.`AC_PLV_AC_ID` AS VARCHAR),
        'AC_PLV_ChangedAt', CAST(s.`AC_PLV_ChangedAt` AS VARCHAR),
        'AC_PLV_PositedAt', CAST(s.`AC_PLV_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`AC_PLV_Positor`,
        c.`AC_PLV_AC_ID`,
        c.`AC_PLV_ChangedAt`,
        c.`AC_PLV_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`AC_PLV_Positor`,
                c.`AC_PLV_AC_ID`,
                c.`AC_PLV_ChangedAt`
            ORDER BY
                c.`AC_PLV_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`AC_PLV_Positor`,
                c.`AC_PLV_AC_ID`,
                c.`AC_PLV_ChangedAt`
            ORDER BY
                c.`AC_PLV_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`AC_PLV_Positor`,
            a.`AC_PLV_AC_ID`,
            a.`AC_PLV_ChangedAt`,
            a.`AC_PLV_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`AC_PLV_ID`, a.`AC_PLV_Positor` ORDER BY a.`AC_PLV_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`AC_PLV_ID`, a.`AC_PLV_Positor` ORDER BY a.`AC_PLV_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `AC_PLV_ID`,
                `AC_PLV_Positor`,
                `AC_PLV_AC_ID`,
                `AC_PLV_ChangedAt`,
                `AC_PLV_PositedAt`,
                IF(`AC_PLV_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `AC_PLV_Assertion`
                    WHEN '+' THEN `AC_PLV_Reliability`
                    WHEN '-' THEN 1 + `AC_PLV_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`AC_PLV_Actor_ProfessionalLevel`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`AC_PLV_Positor`,
    s.`AC_PLV_AC_ID`,
    s.`AC_PLV_ChangedAt`,
    s.`AC_PLV_PositedAt`,
    s.`asserted`
;
-- PR_NAM_Program_Name_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_PR_NAM_Program_Name_Posit` AS
SELECT
    'PR_NAM_Program_Name_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('PR_NAM_ID', CAST(d.`PR_NAM_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `PR_NAM_ID`,
        COUNT(*) OVER (PARTITION BY `PR_NAM_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `PR_NAM_ID` ORDER BY `PR_NAM_PR_ID`) AS `occurrence`
    FROM
        `attributes`.`PR_NAM_Program_Name_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'PR_NAM_Program_Name_Posit',
    'duplicate unique key',
    CAST(json_object(
        'PR_NAM_PR_ID', CAST(`PR_NAM_PR_ID` AS VARCHAR),
        'PR_NAM_Program_Name', CAST(`PR_NAM_Program_Name` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`PR_NAM_Program_Name_Posit`
GROUP BY
    `PR_NAM_PR_ID`,
    `PR_NAM_Program_Name`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'PR_NAM_Program_Name_Posit',
    'no row in PR_Program for PR_NAM_PR_ID',
    CAST(json_object('PR_NAM_PR_ID', CAST(c.`PR_NAM_PR_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`PR_NAM_Program_Name_Posit` c
LEFT JOIN
    `anchors`.`PR_Program` p
ON
    p.`PR_ID` = c.`PR_NAM_PR_ID`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_NAM_PR_ID`
;
-- PR_NAM_Program_Name_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_PR_NAM_Program_Name_Annex` AS
SELECT
    'PR_NAM_Program_Name_Annex' AS `Construct`,
    'no row in PR_NAM_Program_Name_Posit for PR_NAM_ID' AS `Violation`,
    CAST(json_object('PR_NAM_ID', CAST(c.`PR_NAM_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`PR_NAM_Program_Name_Annex` c
LEFT JOIN
    `attributes`.`PR_NAM_Program_Name_Posit` p
ON
    p.`PR_NAM_ID` = c.`PR_NAM_ID`
WHERE
    p.`PR_NAM_ID` IS NULL
GROUP BY
    c.`PR_NAM_ID`
;
-- PR_NAM_Program_Name integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_PR_NAM_Program_Name` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'PR_NAM_Program_Name' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'PR_NAM_Assertion', CAST(`PR_NAM_Assertion` AS VARCHAR),
        'PR_NAM_PR_ID', CAST(`PR_NAM_PR_ID` AS VARCHAR),
        'PR_NAM_PositedAt', CAST(`PR_NAM_PositedAt` AS VARCHAR),
        'PR_NAM_Positor', CAST(`PR_NAM_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`PR_NAM_Program_Name`
GROUP BY
    `PR_NAM_Assertion`,
    `PR_NAM_PR_ID`,
    `PR_NAM_PositedAt`,
    `PR_NAM_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'PR_NAM_Program_Name' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'PR_NAM_Positor', CAST(s.`PR_NAM_Positor` AS VARCHAR),
        'PR_NAM_PR_ID', CAST(s.`PR_NAM_PR_ID` AS VARCHAR),
        'PR_NAM_PositedAt', CAST(s.`PR_NAM_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`PR_NAM_Positor`,
        c.`PR_NAM_PR_ID`,
        c.`PR_NAM_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`PR_NAM_Positor`,
                c.`PR_NAM_PR_ID`
            ORDER BY
                c.`PR_NAM_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`PR_NAM_Positor`,
                c.`PR_NAM_PR_ID`
            ORDER BY
                c.`PR_NAM_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`PR_NAM_Positor`,
            a.`PR_NAM_PR_ID`,
            a.`PR_NAM_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`PR_NAM_ID`, a.`PR_NAM_Positor` ORDER BY a.`PR_NAM_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`PR_NAM_ID`, a.`PR_NAM_Positor` ORDER BY a.`PR_NAM_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `PR_NAM_ID`,
                `PR_NAM_Positor`,
                `PR_NAM_PR_ID`,
                `PR_NAM_PositedAt`,
                IF(`PR_NAM_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `PR_NAM_Assertion`
                    WHEN '+' THEN `PR_NAM_Reliability`
                    WHEN '-' THEN 1 + `PR_NAM_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`PR_NAM_Program_Name`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`PR_NAM_Positor`,
    s.`PR_NAM_PR_ID`,
    s.`PR_NAM_PositedAt`,
    s.`asserted`
;
-- PR_LEN_Program_Length_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_PR_LEN_Program_Length_Posit` AS
SELECT
    'PR_LEN_Program_Length_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('PR_LEN_ID', CAST(d.`PR_LEN_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `PR_LEN_ID`,
        COUNT(*) OVER (PARTITION BY `PR_LEN_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `PR_LEN_ID` ORDER BY `PR_LEN_PR_ID`) AS `occurrence`
    FROM
        `attributes`.`PR_LEN_Program_Length_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'PR_LEN_Program_Length_Posit',
    'duplicate unique key',
    CAST(json_object(
        'PR_LEN_PR_ID', CAST(`PR_LEN_PR_ID` AS VARCHAR),
        'PR_LEN_ChangedAt', CAST(`PR_LEN_ChangedAt` AS VARCHAR),
        'PR_LEN_Program_Length', CAST(`PR_LEN_Program_Length` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`PR_LEN_Program_Length_Posit`
GROUP BY
    `PR_LEN_PR_ID`,
    `PR_LEN_ChangedAt`,
    `PR_LEN_Program_Length`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'PR_LEN_Program_Length_Posit',
    'no row in PR_Program for PR_LEN_PR_ID',
    CAST(json_object('PR_LEN_PR_ID', CAST(c.`PR_LEN_PR_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`PR_LEN_Program_Length_Posit` c
LEFT JOIN
    `anchors`.`PR_Program` p
ON
    p.`PR_ID` = c.`PR_LEN_PR_ID`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_LEN_PR_ID`
;
-- PR_LEN_Program_Length_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_PR_LEN_Program_Length_Annex` AS
SELECT
    'PR_LEN_Program_Length_Annex' AS `Construct`,
    'no row in PR_LEN_Program_Length_Posit for PR_LEN_ID' AS `Violation`,
    CAST(json_object('PR_LEN_ID', CAST(c.`PR_LEN_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`PR_LEN_Program_Length_Annex` c
LEFT JOIN
    `attributes`.`PR_LEN_Program_Length_Posit` p
ON
    p.`PR_LEN_ID` = c.`PR_LEN_ID`
WHERE
    p.`PR_LEN_ID` IS NULL
GROUP BY
    c.`PR_LEN_ID`
;
-- PR_LEN_Program_Length integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_PR_LEN_Program_Length` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'PR_LEN_Program_Length' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'PR_LEN_Assertion', CAST(`PR_LEN_Assertion` AS VARCHAR),
        'PR_LEN_PR_ID', CAST(`PR_LEN_PR_ID` AS VARCHAR),
        'PR_LEN_ChangedAt', CAST(`PR_LEN_ChangedAt` AS VARCHAR),
        'PR_LEN_PositedAt', CAST(`PR_LEN_PositedAt` AS VARCHAR),
        'PR_LEN_Positor', CAST(`PR_LEN_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`PR_LEN_Program_Length`
GROUP BY
    `PR_LEN_Assertion`,
    `PR_LEN_PR_ID`,
    `PR_LEN_ChangedAt`,
    `PR_LEN_PositedAt`,
    `PR_LEN_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'PR_LEN_Program_Length' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'PR_LEN_Positor', CAST(s.`PR_LEN_Positor` AS VARCHAR),
        'PR_LEN_PR_ID', CAST(s.`PR_LEN_PR_ID` AS VARCHAR),
        'PR_LEN_ChangedAt', CAST(s.`PR_LEN_ChangedAt` AS VARCHAR),
        'PR_LEN_PositedAt', CAST(s.`PR_LEN_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`PR_LEN_Positor`,
        c.`PR_LEN_PR_ID`,
        c.`PR_LEN_ChangedAt`,
        c.`PR_LEN_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`PR_LEN_Positor`,
                c.`PR_LEN_PR_ID`,
                c.`PR_LEN_ChangedAt`
            ORDER BY
                c.`PR_LEN_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`PR_LEN_Positor`,
                c.`PR_LEN_PR_ID`,
                c.`PR_LEN_ChangedAt`
            ORDER BY
                c.`PR_LEN_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`PR_LEN_Positor`,
            a.`PR_LEN_PR_ID`,
            a.`PR_LEN_ChangedAt`,
            a.`PR_LEN_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`PR_LEN_ID`, a.`PR_LEN_Positor` ORDER BY a.`PR_LEN_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`PR_LEN_ID`, a.`PR_LEN_Positor` ORDER BY a.`PR_LEN_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `PR_LEN_ID`,
                `PR_LEN_Positor`,
                `PR_LEN_PR_ID`,
                `PR_LEN_ChangedAt`,
                `PR_LEN_PositedAt`,
                IF(`PR_LEN_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `PR_LEN_Assertion`
                    WHEN '+' THEN `PR_LEN_Reliability`
                    WHEN '-' THEN 1 + `PR_LEN_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`PR_LEN_Program_Length`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`PR_LEN_Positor`,
    s.`PR_LEN_PR_ID`,
    s.`PR_LEN_ChangedAt`,
    s.`PR_LEN_PositedAt`,
    s.`asserted`
;
-- AC_partner_AC_with_ONG_currently_Posit integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_partner_AC_with_ONG_currently_Posit` AS
SELECT
    'AC_partner_AC_with_ONG_currently_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('AC_partner_AC_with_ONG_currently_ID', CAST(d.`AC_partner_AC_with_ONG_currently_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `AC_partner_AC_with_ONG_currently_ID`,
        COUNT(*) OVER (PARTITION BY `AC_partner_AC_with_ONG_currently_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `AC_partner_AC_with_ONG_currently_ID` ORDER BY `AC_ID_partner`) AS `occurrence`
    FROM
        `ties`.`AC_partner_AC_with_ONG_currently_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'AC_partner_AC_with_ONG_currently_Posit',
    'duplicate unique key',
    CAST(json_object(
        'AC_ID_partner', CAST(`AC_ID_partner` AS VARCHAR),
        'AC_ID_with', CAST(`AC_ID_with` AS VARCHAR),
        'ONG_ID_currently', CAST(`ONG_ID_currently` AS VARCHAR),
        'AC_partner_AC_with_ONG_currently_ChangedAt', CAST(`AC_partner_AC_with_ONG_currently_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Posit`
GROUP BY
    `AC_ID_partner`,
    `AC_ID_with`,
    `ONG_ID_currently`,
    `AC_partner_AC_with_ONG_currently_ChangedAt`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_partner_AC_with_ONG_currently_Posit',
    'duplicate unique key (AC_partner)',
    CAST(json_object(
        'AC_ID_partner', CAST(`AC_ID_partner` AS VARCHAR),
        'AC_partner_AC_with_ONG_currently_ChangedAt', CAST(`AC_partner_AC_with_ONG_currently_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Posit`
GROUP BY
    `AC_ID_partner`,
    `AC_partner_AC_with_ONG_currently_ChangedAt`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_partner_AC_with_ONG_currently_Posit',
    'duplicate unique key (AC_with)',
    CAST(json_object(
        'AC_ID_with', CAST(`AC_ID_with` AS VARCHAR),
        'AC_partner_AC_with_ONG_currently_ChangedAt', CAST(`AC_partner_AC_with_ONG_currently_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Posit`
GROUP BY
    `AC_ID_with`,
    `AC_partner_AC_with_ONG_currently_ChangedAt`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_partner_AC_with_ONG_currently_Posit',
    'no row in AC_Actor for AC_ID_partner',
    CAST(json_object('AC_ID_partner', CAST(c.`AC_ID_partner` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Posit` c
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
    'AC_partner_AC_with_ONG_currently_Posit',
    'no row in AC_Actor for AC_ID_with',
    CAST(json_object('AC_ID_with', CAST(c.`AC_ID_with` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Posit` c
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
    'AC_partner_AC_with_ONG_currently_Posit',
    'no row in ONG_Ongoing for ONG_ID_currently',
    CAST(json_object('ONG_ID_currently', CAST(c.`ONG_ID_currently` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Posit` c
LEFT JOIN
    `knots`.`ONG_Ongoing` p
ON
    p.`ONG_ID` = c.`ONG_ID_currently`
WHERE
    p.`ONG_ID` IS NULL
GROUP BY
    c.`ONG_ID_currently`
;
-- AC_partner_AC_with_ONG_currently_Annex integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_partner_AC_with_ONG_currently_Annex` AS
SELECT
    'AC_partner_AC_with_ONG_currently_Annex' AS `Construct`,
    'no row in AC_partner_AC_with_ONG_currently_Posit for AC_partner_AC_with_ONG_currently_ID' AS `Violation`,
    CAST(json_object('AC_partner_AC_with_ONG_currently_ID', CAST(c.`AC_partner_AC_with_ONG_currently_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Annex` c
LEFT JOIN
    `ties`.`AC_partner_AC_with_ONG_currently_Posit` p
ON
    p.`AC_partner_AC_with_ONG_currently_ID` = c.`AC_partner_AC_with_ONG_currently_ID`
WHERE
    p.`AC_partner_AC_with_ONG_currently_ID` IS NULL
GROUP BY
    c.`AC_partner_AC_with_ONG_currently_ID`
;
-- AC_partner_AC_with_ONG_currently integrity ---------------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `ties`.`ic_AC_partner_AC_with_ONG_currently` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'AC_partner_AC_with_ONG_currently' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'AC_partner_AC_with_ONG_currently_Assertion', CAST(`AC_partner_AC_with_ONG_currently_Assertion` AS VARCHAR),
        'AC_ID_partner', CAST(`AC_ID_partner` AS VARCHAR),
        'AC_ID_with', CAST(`AC_ID_with` AS VARCHAR),
        'ONG_ID_currently', CAST(`ONG_ID_currently` AS VARCHAR),
        'AC_partner_AC_with_ONG_currently_ChangedAt', CAST(`AC_partner_AC_with_ONG_currently_ChangedAt` AS VARCHAR),
        'AC_partner_AC_with_ONG_currently_PositedAt', CAST(`AC_partner_AC_with_ONG_currently_PositedAt` AS VARCHAR),
        'AC_partner_AC_with_ONG_currently_Positor', CAST(`AC_partner_AC_with_ONG_currently_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently`
GROUP BY
    `AC_partner_AC_with_ONG_currently_Assertion`,
    `AC_ID_partner`,
    `AC_ID_with`,
    `ONG_ID_currently`,
    `AC_partner_AC_with_ONG_currently_ChangedAt`,
    `AC_partner_AC_with_ONG_currently_PositedAt`,
    `AC_partner_AC_with_ONG_currently_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same identifiers (all the roles, if there are none) and changing time: a posit
-- is asserted from its annex row until the next annex row of its own, so what is asserted at a positing time is the
-- running sum of the changes up to it
SELECT
    'AC_partner_AC_with_ONG_currently' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'AC_partner_AC_with_ONG_currently_Positor', CAST(s.`AC_partner_AC_with_ONG_currently_Positor` AS VARCHAR),
        'AC_ID_partner', CAST(s.`AC_ID_partner` AS VARCHAR),
        'AC_ID_with', CAST(s.`AC_ID_with` AS VARCHAR),
        'ONG_ID_currently', CAST(s.`ONG_ID_currently` AS VARCHAR),
        'AC_partner_AC_with_ONG_currently_ChangedAt', CAST(s.`AC_partner_AC_with_ONG_currently_ChangedAt` AS VARCHAR),
        'AC_partner_AC_with_ONG_currently_PositedAt', CAST(s.`AC_partner_AC_with_ONG_currently_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`AC_partner_AC_with_ONG_currently_Positor`,
        c.`AC_ID_partner`,
        c.`AC_ID_with`,
        c.`ONG_ID_currently`,
        c.`AC_partner_AC_with_ONG_currently_ChangedAt`,
        c.`AC_partner_AC_with_ONG_currently_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`AC_partner_AC_with_ONG_currently_Positor`,
                c.`AC_ID_partner`,
                c.`AC_ID_with`,
                c.`ONG_ID_currently`,
                c.`AC_partner_AC_with_ONG_currently_ChangedAt`
            ORDER BY
                c.`AC_partner_AC_with_ONG_currently_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`AC_partner_AC_with_ONG_currently_Positor`,
                c.`AC_ID_partner`,
                c.`AC_ID_with`,
                c.`ONG_ID_currently`,
                c.`AC_partner_AC_with_ONG_currently_ChangedAt`
            ORDER BY
                c.`AC_partner_AC_with_ONG_currently_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`AC_partner_AC_with_ONG_currently_Positor`,
            a.`AC_ID_partner`,
            a.`AC_ID_with`,
            a.`ONG_ID_currently`,
            a.`AC_partner_AC_with_ONG_currently_ChangedAt`,
            a.`AC_partner_AC_with_ONG_currently_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`AC_partner_AC_with_ONG_currently_ID`, a.`AC_partner_AC_with_ONG_currently_Positor` ORDER BY a.`AC_partner_AC_with_ONG_currently_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`AC_partner_AC_with_ONG_currently_ID`, a.`AC_partner_AC_with_ONG_currently_Positor` ORDER BY a.`AC_partner_AC_with_ONG_currently_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `AC_partner_AC_with_ONG_currently_ID`,
                `AC_partner_AC_with_ONG_currently_Positor`,
                `AC_ID_partner`,
                `AC_ID_with`,
                `ONG_ID_currently`,
                `AC_partner_AC_with_ONG_currently_ChangedAt`,
                `AC_partner_AC_with_ONG_currently_PositedAt`,
                IF(`AC_partner_AC_with_ONG_currently_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `AC_partner_AC_with_ONG_currently_Assertion`
                    WHEN '+' THEN `AC_partner_AC_with_ONG_currently_Reliability`
                    WHEN '-' THEN 1 + `AC_partner_AC_with_ONG_currently_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `ties`.`AC_partner_AC_with_ONG_currently`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`AC_partner_AC_with_ONG_currently_Positor`,
    s.`AC_ID_partner`,
    s.`AC_ID_with`,
    s.`ONG_ID_currently`,
    s.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    s.`AC_partner_AC_with_ONG_currently_PositedAt`,
    s.`asserted`
;
-- AC_subset_PN_of_Posit integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_subset_PN_of_Posit` AS
SELECT
    'AC_subset_PN_of_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('AC_subset_PN_of_ID', CAST(d.`AC_subset_PN_of_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `AC_subset_PN_of_ID`,
        COUNT(*) OVER (PARTITION BY `AC_subset_PN_of_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `AC_subset_PN_of_ID` ORDER BY `AC_ID_subset`) AS `occurrence`
    FROM
        `ties`.`AC_subset_PN_of_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'AC_subset_PN_of_Posit',
    'duplicate unique key',
    CAST(json_object(
        'AC_ID_subset', CAST(`AC_ID_subset` AS VARCHAR),
        'PN_ID_of', CAST(`PN_ID_of` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_subset_PN_of_Posit`
GROUP BY
    `AC_ID_subset`,
    `PN_ID_of`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_subset_PN_of_Posit',
    'duplicate unique key (AC_subset)',
    CAST(json_object(
        'AC_ID_subset', CAST(`AC_ID_subset` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_subset_PN_of_Posit`
GROUP BY
    `AC_ID_subset`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_subset_PN_of_Posit',
    'duplicate unique key (PN_of)',
    CAST(json_object(
        'PN_ID_of', CAST(`PN_ID_of` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_subset_PN_of_Posit`
GROUP BY
    `PN_ID_of`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_subset_PN_of_Posit',
    'no row in AC_Actor for AC_ID_subset',
    CAST(json_object('AC_ID_subset', CAST(c.`AC_ID_subset` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_subset_PN_of_Posit` c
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
    'AC_subset_PN_of_Posit',
    'no row in PN_Person for PN_ID_of',
    CAST(json_object('PN_ID_of', CAST(c.`PN_ID_of` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_subset_PN_of_Posit` c
LEFT JOIN
    `anchors`.`PN_Person` p
ON
    p.`PN_ID` = c.`PN_ID_of`
WHERE
    p.`PN_ID` IS NULL
GROUP BY
    c.`PN_ID_of`
;
-- AC_subset_PN_of_Annex integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_subset_PN_of_Annex` AS
SELECT
    'AC_subset_PN_of_Annex' AS `Construct`,
    'no row in AC_subset_PN_of_Posit for AC_subset_PN_of_ID' AS `Violation`,
    CAST(json_object('AC_subset_PN_of_ID', CAST(c.`AC_subset_PN_of_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_subset_PN_of_Annex` c
LEFT JOIN
    `ties`.`AC_subset_PN_of_Posit` p
ON
    p.`AC_subset_PN_of_ID` = c.`AC_subset_PN_of_ID`
WHERE
    p.`AC_subset_PN_of_ID` IS NULL
GROUP BY
    c.`AC_subset_PN_of_ID`
;
-- AC_subset_PN_of integrity ---------------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `ties`.`ic_AC_subset_PN_of` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'AC_subset_PN_of' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'AC_subset_PN_of_Assertion', CAST(`AC_subset_PN_of_Assertion` AS VARCHAR),
        'AC_ID_subset', CAST(`AC_ID_subset` AS VARCHAR),
        'PN_ID_of', CAST(`PN_ID_of` AS VARCHAR),
        'AC_subset_PN_of_PositedAt', CAST(`AC_subset_PN_of_PositedAt` AS VARCHAR),
        'AC_subset_PN_of_Positor', CAST(`AC_subset_PN_of_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_subset_PN_of`
GROUP BY
    `AC_subset_PN_of_Assertion`,
    `AC_ID_subset`,
    `PN_ID_of`,
    `AC_subset_PN_of_PositedAt`,
    `AC_subset_PN_of_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same identifiers (all the roles, if there are none) and changing time: a posit
-- is asserted from its annex row until the next annex row of its own, so what is asserted at a positing time is the
-- running sum of the changes up to it
SELECT
    'AC_subset_PN_of' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'AC_subset_PN_of_Positor', CAST(s.`AC_subset_PN_of_Positor` AS VARCHAR),
        'AC_ID_subset', CAST(s.`AC_ID_subset` AS VARCHAR),
        'PN_ID_of', CAST(s.`PN_ID_of` AS VARCHAR),
        'AC_subset_PN_of_PositedAt', CAST(s.`AC_subset_PN_of_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`AC_subset_PN_of_Positor`,
        c.`AC_ID_subset`,
        c.`PN_ID_of`,
        c.`AC_subset_PN_of_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`AC_subset_PN_of_Positor`,
                c.`AC_ID_subset`,
                c.`PN_ID_of`
            ORDER BY
                c.`AC_subset_PN_of_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`AC_subset_PN_of_Positor`,
                c.`AC_ID_subset`,
                c.`PN_ID_of`
            ORDER BY
                c.`AC_subset_PN_of_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`AC_subset_PN_of_Positor`,
            a.`AC_ID_subset`,
            a.`PN_ID_of`,
            a.`AC_subset_PN_of_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`AC_subset_PN_of_ID`, a.`AC_subset_PN_of_Positor` ORDER BY a.`AC_subset_PN_of_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`AC_subset_PN_of_ID`, a.`AC_subset_PN_of_Positor` ORDER BY a.`AC_subset_PN_of_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `AC_subset_PN_of_ID`,
                `AC_subset_PN_of_Positor`,
                `AC_ID_subset`,
                `PN_ID_of`,
                `AC_subset_PN_of_PositedAt`,
                IF(`AC_subset_PN_of_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `AC_subset_PN_of_Assertion`
                    WHEN '+' THEN `AC_subset_PN_of_Reliability`
                    WHEN '-' THEN 1 + `AC_subset_PN_of_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `ties`.`AC_subset_PN_of`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`AC_subset_PN_of_Positor`,
    s.`AC_ID_subset`,
    s.`PN_ID_of`,
    s.`AC_subset_PN_of_PositedAt`,
    s.`asserted`
;
-- EV_in_AC_wasCast_Posit integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_EV_in_AC_wasCast_Posit` AS
SELECT
    'EV_in_AC_wasCast_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('EV_in_AC_wasCast_ID', CAST(d.`EV_in_AC_wasCast_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `EV_in_AC_wasCast_ID`,
        COUNT(*) OVER (PARTITION BY `EV_in_AC_wasCast_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `EV_in_AC_wasCast_ID` ORDER BY `EV_ID_in`) AS `occurrence`
    FROM
        `ties`.`EV_in_AC_wasCast_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'EV_in_AC_wasCast_Posit',
    'duplicate unique key',
    CAST(json_object(
        'EV_ID_in', CAST(`EV_ID_in` AS VARCHAR),
        'AC_ID_wasCast', CAST(`AC_ID_wasCast` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`EV_in_AC_wasCast_Posit`
GROUP BY
    `EV_ID_in`,
    `AC_ID_wasCast`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'EV_in_AC_wasCast_Posit',
    'no row in EV_Event for EV_ID_in',
    CAST(json_object('EV_ID_in', CAST(c.`EV_ID_in` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`EV_in_AC_wasCast_Posit` c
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
    'EV_in_AC_wasCast_Posit',
    'no row in AC_Actor for AC_ID_wasCast',
    CAST(json_object('AC_ID_wasCast', CAST(c.`AC_ID_wasCast` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`EV_in_AC_wasCast_Posit` c
LEFT JOIN
    `anchors`.`AC_Actor` p
ON
    p.`AC_ID` = c.`AC_ID_wasCast`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_wasCast`
;
-- EV_in_AC_wasCast_Annex integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_EV_in_AC_wasCast_Annex` AS
SELECT
    'EV_in_AC_wasCast_Annex' AS `Construct`,
    'no row in EV_in_AC_wasCast_Posit for EV_in_AC_wasCast_ID' AS `Violation`,
    CAST(json_object('EV_in_AC_wasCast_ID', CAST(c.`EV_in_AC_wasCast_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`EV_in_AC_wasCast_Annex` c
LEFT JOIN
    `ties`.`EV_in_AC_wasCast_Posit` p
ON
    p.`EV_in_AC_wasCast_ID` = c.`EV_in_AC_wasCast_ID`
WHERE
    p.`EV_in_AC_wasCast_ID` IS NULL
GROUP BY
    c.`EV_in_AC_wasCast_ID`
;
-- EV_in_AC_wasCast integrity ---------------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `ties`.`ic_EV_in_AC_wasCast` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'EV_in_AC_wasCast' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'EV_in_AC_wasCast_Assertion', CAST(`EV_in_AC_wasCast_Assertion` AS VARCHAR),
        'EV_ID_in', CAST(`EV_ID_in` AS VARCHAR),
        'AC_ID_wasCast', CAST(`AC_ID_wasCast` AS VARCHAR),
        'EV_in_AC_wasCast_PositedAt', CAST(`EV_in_AC_wasCast_PositedAt` AS VARCHAR),
        'EV_in_AC_wasCast_Positor', CAST(`EV_in_AC_wasCast_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`EV_in_AC_wasCast`
GROUP BY
    `EV_in_AC_wasCast_Assertion`,
    `EV_ID_in`,
    `AC_ID_wasCast`,
    `EV_in_AC_wasCast_PositedAt`,
    `EV_in_AC_wasCast_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same identifiers (all the roles, if there are none) and changing time: a posit
-- is asserted from its annex row until the next annex row of its own, so what is asserted at a positing time is the
-- running sum of the changes up to it
SELECT
    'EV_in_AC_wasCast' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'EV_in_AC_wasCast_Positor', CAST(s.`EV_in_AC_wasCast_Positor` AS VARCHAR),
        'EV_ID_in', CAST(s.`EV_ID_in` AS VARCHAR),
        'AC_ID_wasCast', CAST(s.`AC_ID_wasCast` AS VARCHAR),
        'EV_in_AC_wasCast_PositedAt', CAST(s.`EV_in_AC_wasCast_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`EV_in_AC_wasCast_Positor`,
        c.`EV_ID_in`,
        c.`AC_ID_wasCast`,
        c.`EV_in_AC_wasCast_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`EV_in_AC_wasCast_Positor`,
                c.`EV_ID_in`,
                c.`AC_ID_wasCast`
            ORDER BY
                c.`EV_in_AC_wasCast_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`EV_in_AC_wasCast_Positor`,
                c.`EV_ID_in`,
                c.`AC_ID_wasCast`
            ORDER BY
                c.`EV_in_AC_wasCast_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`EV_in_AC_wasCast_Positor`,
            a.`EV_ID_in`,
            a.`AC_ID_wasCast`,
            a.`EV_in_AC_wasCast_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`EV_in_AC_wasCast_ID`, a.`EV_in_AC_wasCast_Positor` ORDER BY a.`EV_in_AC_wasCast_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`EV_in_AC_wasCast_ID`, a.`EV_in_AC_wasCast_Positor` ORDER BY a.`EV_in_AC_wasCast_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `EV_in_AC_wasCast_ID`,
                `EV_in_AC_wasCast_Positor`,
                `EV_ID_in`,
                `AC_ID_wasCast`,
                `EV_in_AC_wasCast_PositedAt`,
                IF(`EV_in_AC_wasCast_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `EV_in_AC_wasCast_Assertion`
                    WHEN '+' THEN `EV_in_AC_wasCast_Reliability`
                    WHEN '-' THEN 1 + `EV_in_AC_wasCast_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `ties`.`EV_in_AC_wasCast`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`EV_in_AC_wasCast_Positor`,
    s.`EV_ID_in`,
    s.`AC_ID_wasCast`,
    s.`EV_in_AC_wasCast_PositedAt`,
    s.`asserted`
;
-- AC_part_PR_in_RAT_got_Posit integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_part_PR_in_RAT_got_Posit` AS
SELECT
    'AC_part_PR_in_RAT_got_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('AC_part_PR_in_RAT_got_ID', CAST(d.`AC_part_PR_in_RAT_got_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `AC_part_PR_in_RAT_got_ID`,
        COUNT(*) OVER (PARTITION BY `AC_part_PR_in_RAT_got_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `AC_part_PR_in_RAT_got_ID` ORDER BY `AC_ID_part`) AS `occurrence`
    FROM
        `ties`.`AC_part_PR_in_RAT_got_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'AC_part_PR_in_RAT_got_Posit',
    'duplicate unique key',
    CAST(json_object(
        'AC_ID_part', CAST(`AC_ID_part` AS VARCHAR),
        'PR_ID_in', CAST(`PR_ID_in` AS VARCHAR),
        'RAT_ID_got', CAST(`RAT_ID_got` AS VARCHAR),
        'AC_part_PR_in_RAT_got_ChangedAt', CAST(`AC_part_PR_in_RAT_got_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_part_PR_in_RAT_got_Posit`
GROUP BY
    `AC_ID_part`,
    `PR_ID_in`,
    `RAT_ID_got`,
    `AC_part_PR_in_RAT_got_ChangedAt`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_part_PR_in_RAT_got_Posit',
    'no row in AC_Actor for AC_ID_part',
    CAST(json_object('AC_ID_part', CAST(c.`AC_ID_part` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_part_PR_in_RAT_got_Posit` c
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
    'AC_part_PR_in_RAT_got_Posit',
    'no row in PR_Program for PR_ID_in',
    CAST(json_object('PR_ID_in', CAST(c.`PR_ID_in` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_part_PR_in_RAT_got_Posit` c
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
    'AC_part_PR_in_RAT_got_Posit',
    'no row in RAT_Rating for RAT_ID_got',
    CAST(json_object('RAT_ID_got', CAST(c.`RAT_ID_got` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_part_PR_in_RAT_got_Posit` c
LEFT JOIN
    `knots`.`RAT_Rating` p
ON
    p.`RAT_ID` = c.`RAT_ID_got`
WHERE
    p.`RAT_ID` IS NULL
GROUP BY
    c.`RAT_ID_got`
;
-- AC_part_PR_in_RAT_got_Annex integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_part_PR_in_RAT_got_Annex` AS
SELECT
    'AC_part_PR_in_RAT_got_Annex' AS `Construct`,
    'no row in AC_part_PR_in_RAT_got_Posit for AC_part_PR_in_RAT_got_ID' AS `Violation`,
    CAST(json_object('AC_part_PR_in_RAT_got_ID', CAST(c.`AC_part_PR_in_RAT_got_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_part_PR_in_RAT_got_Annex` c
LEFT JOIN
    `ties`.`AC_part_PR_in_RAT_got_Posit` p
ON
    p.`AC_part_PR_in_RAT_got_ID` = c.`AC_part_PR_in_RAT_got_ID`
WHERE
    p.`AC_part_PR_in_RAT_got_ID` IS NULL
GROUP BY
    c.`AC_part_PR_in_RAT_got_ID`
;
-- AC_part_PR_in_RAT_got integrity ---------------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `ties`.`ic_AC_part_PR_in_RAT_got` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'AC_part_PR_in_RAT_got' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'AC_part_PR_in_RAT_got_Assertion', CAST(`AC_part_PR_in_RAT_got_Assertion` AS VARCHAR),
        'AC_ID_part', CAST(`AC_ID_part` AS VARCHAR),
        'PR_ID_in', CAST(`PR_ID_in` AS VARCHAR),
        'AC_part_PR_in_RAT_got_ChangedAt', CAST(`AC_part_PR_in_RAT_got_ChangedAt` AS VARCHAR),
        'AC_part_PR_in_RAT_got_PositedAt', CAST(`AC_part_PR_in_RAT_got_PositedAt` AS VARCHAR),
        'AC_part_PR_in_RAT_got_Positor', CAST(`AC_part_PR_in_RAT_got_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_part_PR_in_RAT_got`
GROUP BY
    `AC_part_PR_in_RAT_got_Assertion`,
    `AC_ID_part`,
    `PR_ID_in`,
    `AC_part_PR_in_RAT_got_ChangedAt`,
    `AC_part_PR_in_RAT_got_PositedAt`,
    `AC_part_PR_in_RAT_got_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same identifiers (all the roles, if there are none) and changing time: a posit
-- is asserted from its annex row until the next annex row of its own, so what is asserted at a positing time is the
-- running sum of the changes up to it
SELECT
    'AC_part_PR_in_RAT_got' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'AC_part_PR_in_RAT_got_Positor', CAST(s.`AC_part_PR_in_RAT_got_Positor` AS VARCHAR),
        'AC_ID_part', CAST(s.`AC_ID_part` AS VARCHAR),
        'PR_ID_in', CAST(s.`PR_ID_in` AS VARCHAR),
        'AC_part_PR_in_RAT_got_ChangedAt', CAST(s.`AC_part_PR_in_RAT_got_ChangedAt` AS VARCHAR),
        'AC_part_PR_in_RAT_got_PositedAt', CAST(s.`AC_part_PR_in_RAT_got_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`AC_part_PR_in_RAT_got_Positor`,
        c.`AC_ID_part`,
        c.`PR_ID_in`,
        c.`AC_part_PR_in_RAT_got_ChangedAt`,
        c.`AC_part_PR_in_RAT_got_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`AC_part_PR_in_RAT_got_Positor`,
                c.`AC_ID_part`,
                c.`PR_ID_in`,
                c.`AC_part_PR_in_RAT_got_ChangedAt`
            ORDER BY
                c.`AC_part_PR_in_RAT_got_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`AC_part_PR_in_RAT_got_Positor`,
                c.`AC_ID_part`,
                c.`PR_ID_in`,
                c.`AC_part_PR_in_RAT_got_ChangedAt`
            ORDER BY
                c.`AC_part_PR_in_RAT_got_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`AC_part_PR_in_RAT_got_Positor`,
            a.`AC_ID_part`,
            a.`PR_ID_in`,
            a.`AC_part_PR_in_RAT_got_ChangedAt`,
            a.`AC_part_PR_in_RAT_got_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`AC_part_PR_in_RAT_got_ID`, a.`AC_part_PR_in_RAT_got_Positor` ORDER BY a.`AC_part_PR_in_RAT_got_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`AC_part_PR_in_RAT_got_ID`, a.`AC_part_PR_in_RAT_got_Positor` ORDER BY a.`AC_part_PR_in_RAT_got_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `AC_part_PR_in_RAT_got_ID`,
                `AC_part_PR_in_RAT_got_Positor`,
                `AC_ID_part`,
                `PR_ID_in`,
                `AC_part_PR_in_RAT_got_ChangedAt`,
                `AC_part_PR_in_RAT_got_PositedAt`,
                IF(`AC_part_PR_in_RAT_got_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `AC_part_PR_in_RAT_got_Assertion`
                    WHEN '+' THEN `AC_part_PR_in_RAT_got_Reliability`
                    WHEN '-' THEN 1 + `AC_part_PR_in_RAT_got_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `ties`.`AC_part_PR_in_RAT_got`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`AC_part_PR_in_RAT_got_Positor`,
    s.`AC_ID_part`,
    s.`PR_ID_in`,
    s.`AC_part_PR_in_RAT_got_ChangedAt`,
    s.`AC_part_PR_in_RAT_got_PositedAt`,
    s.`asserted`
;
-- ST_at_PR_isPlaying_Posit integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_ST_at_PR_isPlaying_Posit` AS
SELECT
    'ST_at_PR_isPlaying_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('ST_at_PR_isPlaying_ID', CAST(d.`ST_at_PR_isPlaying_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `ST_at_PR_isPlaying_ID`,
        COUNT(*) OVER (PARTITION BY `ST_at_PR_isPlaying_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ST_at_PR_isPlaying_ID` ORDER BY `ST_ID_at`) AS `occurrence`
    FROM
        `ties`.`ST_at_PR_isPlaying_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'ST_at_PR_isPlaying_Posit',
    'duplicate unique key',
    CAST(json_object(
        'ST_ID_at', CAST(`ST_ID_at` AS VARCHAR),
        'PR_ID_isPlaying', CAST(`PR_ID_isPlaying` AS VARCHAR),
        'ST_at_PR_isPlaying_ChangedAt', CAST(`ST_at_PR_isPlaying_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`ST_at_PR_isPlaying_Posit`
GROUP BY
    `ST_ID_at`,
    `PR_ID_isPlaying`,
    `ST_at_PR_isPlaying_ChangedAt`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'ST_at_PR_isPlaying_Posit',
    'no row in ST_Stage for ST_ID_at',
    CAST(json_object('ST_ID_at', CAST(c.`ST_ID_at` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`ST_at_PR_isPlaying_Posit` c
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
    'ST_at_PR_isPlaying_Posit',
    'no row in PR_Program for PR_ID_isPlaying',
    CAST(json_object('PR_ID_isPlaying', CAST(c.`PR_ID_isPlaying` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`ST_at_PR_isPlaying_Posit` c
LEFT JOIN
    `anchors`.`PR_Program` p
ON
    p.`PR_ID` = c.`PR_ID_isPlaying`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_ID_isPlaying`
;
-- ST_at_PR_isPlaying_Annex integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_ST_at_PR_isPlaying_Annex` AS
SELECT
    'ST_at_PR_isPlaying_Annex' AS `Construct`,
    'no row in ST_at_PR_isPlaying_Posit for ST_at_PR_isPlaying_ID' AS `Violation`,
    CAST(json_object('ST_at_PR_isPlaying_ID', CAST(c.`ST_at_PR_isPlaying_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`ST_at_PR_isPlaying_Annex` c
LEFT JOIN
    `ties`.`ST_at_PR_isPlaying_Posit` p
ON
    p.`ST_at_PR_isPlaying_ID` = c.`ST_at_PR_isPlaying_ID`
WHERE
    p.`ST_at_PR_isPlaying_ID` IS NULL
GROUP BY
    c.`ST_at_PR_isPlaying_ID`
;
-- ST_at_PR_isPlaying integrity ---------------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `ties`.`ic_ST_at_PR_isPlaying` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'ST_at_PR_isPlaying' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'ST_at_PR_isPlaying_Assertion', CAST(`ST_at_PR_isPlaying_Assertion` AS VARCHAR),
        'ST_ID_at', CAST(`ST_ID_at` AS VARCHAR),
        'PR_ID_isPlaying', CAST(`PR_ID_isPlaying` AS VARCHAR),
        'ST_at_PR_isPlaying_ChangedAt', CAST(`ST_at_PR_isPlaying_ChangedAt` AS VARCHAR),
        'ST_at_PR_isPlaying_PositedAt', CAST(`ST_at_PR_isPlaying_PositedAt` AS VARCHAR),
        'ST_at_PR_isPlaying_Positor', CAST(`ST_at_PR_isPlaying_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`ST_at_PR_isPlaying`
GROUP BY
    `ST_at_PR_isPlaying_Assertion`,
    `ST_ID_at`,
    `PR_ID_isPlaying`,
    `ST_at_PR_isPlaying_ChangedAt`,
    `ST_at_PR_isPlaying_PositedAt`,
    `ST_at_PR_isPlaying_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same identifiers (all the roles, if there are none) and changing time: a posit
-- is asserted from its annex row until the next annex row of its own, so what is asserted at a positing time is the
-- running sum of the changes up to it
SELECT
    'ST_at_PR_isPlaying' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'ST_at_PR_isPlaying_Positor', CAST(s.`ST_at_PR_isPlaying_Positor` AS VARCHAR),
        'ST_ID_at', CAST(s.`ST_ID_at` AS VARCHAR),
        'PR_ID_isPlaying', CAST(s.`PR_ID_isPlaying` AS VARCHAR),
        'ST_at_PR_isPlaying_ChangedAt', CAST(s.`ST_at_PR_isPlaying_ChangedAt` AS VARCHAR),
        'ST_at_PR_isPlaying_PositedAt', CAST(s.`ST_at_PR_isPlaying_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`ST_at_PR_isPlaying_Positor`,
        c.`ST_ID_at`,
        c.`PR_ID_isPlaying`,
        c.`ST_at_PR_isPlaying_ChangedAt`,
        c.`ST_at_PR_isPlaying_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`ST_at_PR_isPlaying_Positor`,
                c.`ST_ID_at`,
                c.`PR_ID_isPlaying`,
                c.`ST_at_PR_isPlaying_ChangedAt`
            ORDER BY
                c.`ST_at_PR_isPlaying_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`ST_at_PR_isPlaying_Positor`,
                c.`ST_ID_at`,
                c.`PR_ID_isPlaying`,
                c.`ST_at_PR_isPlaying_ChangedAt`
            ORDER BY
                c.`ST_at_PR_isPlaying_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`ST_at_PR_isPlaying_Positor`,
            a.`ST_ID_at`,
            a.`PR_ID_isPlaying`,
            a.`ST_at_PR_isPlaying_ChangedAt`,
            a.`ST_at_PR_isPlaying_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`ST_at_PR_isPlaying_ID`, a.`ST_at_PR_isPlaying_Positor` ORDER BY a.`ST_at_PR_isPlaying_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`ST_at_PR_isPlaying_ID`, a.`ST_at_PR_isPlaying_Positor` ORDER BY a.`ST_at_PR_isPlaying_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `ST_at_PR_isPlaying_ID`,
                `ST_at_PR_isPlaying_Positor`,
                `ST_ID_at`,
                `PR_ID_isPlaying`,
                `ST_at_PR_isPlaying_ChangedAt`,
                `ST_at_PR_isPlaying_PositedAt`,
                IF(`ST_at_PR_isPlaying_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `ST_at_PR_isPlaying_Assertion`
                    WHEN '+' THEN `ST_at_PR_isPlaying_Reliability`
                    WHEN '-' THEN 1 + `ST_at_PR_isPlaying_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `ties`.`ST_at_PR_isPlaying`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`ST_at_PR_isPlaying_Positor`,
    s.`ST_ID_at`,
    s.`PR_ID_isPlaying`,
    s.`ST_at_PR_isPlaying_ChangedAt`,
    s.`ST_at_PR_isPlaying_PositedAt`,
    s.`asserted`
;
-- AC_parent_AC_child_PAT_having_Posit integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_parent_AC_child_PAT_having_Posit` AS
SELECT
    'AC_parent_AC_child_PAT_having_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('AC_parent_AC_child_PAT_having_ID', CAST(d.`AC_parent_AC_child_PAT_having_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `AC_parent_AC_child_PAT_having_ID`,
        COUNT(*) OVER (PARTITION BY `AC_parent_AC_child_PAT_having_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `AC_parent_AC_child_PAT_having_ID` ORDER BY `AC_ID_parent`) AS `occurrence`
    FROM
        `ties`.`AC_parent_AC_child_PAT_having_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'AC_parent_AC_child_PAT_having_Posit',
    'duplicate unique key',
    CAST(json_object(
        'AC_ID_parent', CAST(`AC_ID_parent` AS VARCHAR),
        'AC_ID_child', CAST(`AC_ID_child` AS VARCHAR),
        'PAT_ID_having', CAST(`PAT_ID_having` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_parent_AC_child_PAT_having_Posit`
GROUP BY
    `AC_ID_parent`,
    `AC_ID_child`,
    `PAT_ID_having`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_parent_AC_child_PAT_having_Posit',
    'no row in AC_Actor for AC_ID_parent',
    CAST(json_object('AC_ID_parent', CAST(c.`AC_ID_parent` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_parent_AC_child_PAT_having_Posit` c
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
    'AC_parent_AC_child_PAT_having_Posit',
    'no row in AC_Actor for AC_ID_child',
    CAST(json_object('AC_ID_child', CAST(c.`AC_ID_child` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_parent_AC_child_PAT_having_Posit` c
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
    'AC_parent_AC_child_PAT_having_Posit',
    'no row in PAT_ParentalType for PAT_ID_having',
    CAST(json_object('PAT_ID_having', CAST(c.`PAT_ID_having` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_parent_AC_child_PAT_having_Posit` c
LEFT JOIN
    `knots`.`PAT_ParentalType` p
ON
    p.`PAT_ID` = c.`PAT_ID_having`
WHERE
    p.`PAT_ID` IS NULL
GROUP BY
    c.`PAT_ID_having`
;
-- AC_parent_AC_child_PAT_having_Annex integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_parent_AC_child_PAT_having_Annex` AS
SELECT
    'AC_parent_AC_child_PAT_having_Annex' AS `Construct`,
    'no row in AC_parent_AC_child_PAT_having_Posit for AC_parent_AC_child_PAT_having_ID' AS `Violation`,
    CAST(json_object('AC_parent_AC_child_PAT_having_ID', CAST(c.`AC_parent_AC_child_PAT_having_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_parent_AC_child_PAT_having_Annex` c
LEFT JOIN
    `ties`.`AC_parent_AC_child_PAT_having_Posit` p
ON
    p.`AC_parent_AC_child_PAT_having_ID` = c.`AC_parent_AC_child_PAT_having_ID`
WHERE
    p.`AC_parent_AC_child_PAT_having_ID` IS NULL
GROUP BY
    c.`AC_parent_AC_child_PAT_having_ID`
;
-- AC_parent_AC_child_PAT_having integrity ---------------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `ties`.`ic_AC_parent_AC_child_PAT_having` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'AC_parent_AC_child_PAT_having' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'AC_parent_AC_child_PAT_having_Assertion', CAST(`AC_parent_AC_child_PAT_having_Assertion` AS VARCHAR),
        'AC_ID_parent', CAST(`AC_ID_parent` AS VARCHAR),
        'AC_ID_child', CAST(`AC_ID_child` AS VARCHAR),
        'PAT_ID_having', CAST(`PAT_ID_having` AS VARCHAR),
        'AC_parent_AC_child_PAT_having_PositedAt', CAST(`AC_parent_AC_child_PAT_having_PositedAt` AS VARCHAR),
        'AC_parent_AC_child_PAT_having_Positor', CAST(`AC_parent_AC_child_PAT_having_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_parent_AC_child_PAT_having`
GROUP BY
    `AC_parent_AC_child_PAT_having_Assertion`,
    `AC_ID_parent`,
    `AC_ID_child`,
    `PAT_ID_having`,
    `AC_parent_AC_child_PAT_having_PositedAt`,
    `AC_parent_AC_child_PAT_having_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same identifiers (all the roles, if there are none) and changing time: a posit
-- is asserted from its annex row until the next annex row of its own, so what is asserted at a positing time is the
-- running sum of the changes up to it
SELECT
    'AC_parent_AC_child_PAT_having' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'AC_parent_AC_child_PAT_having_Positor', CAST(s.`AC_parent_AC_child_PAT_having_Positor` AS VARCHAR),
        'AC_ID_parent', CAST(s.`AC_ID_parent` AS VARCHAR),
        'AC_ID_child', CAST(s.`AC_ID_child` AS VARCHAR),
        'PAT_ID_having', CAST(s.`PAT_ID_having` AS VARCHAR),
        'AC_parent_AC_child_PAT_having_PositedAt', CAST(s.`AC_parent_AC_child_PAT_having_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`AC_parent_AC_child_PAT_having_Positor`,
        c.`AC_ID_parent`,
        c.`AC_ID_child`,
        c.`PAT_ID_having`,
        c.`AC_parent_AC_child_PAT_having_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`AC_parent_AC_child_PAT_having_Positor`,
                c.`AC_ID_parent`,
                c.`AC_ID_child`,
                c.`PAT_ID_having`
            ORDER BY
                c.`AC_parent_AC_child_PAT_having_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`AC_parent_AC_child_PAT_having_Positor`,
                c.`AC_ID_parent`,
                c.`AC_ID_child`,
                c.`PAT_ID_having`
            ORDER BY
                c.`AC_parent_AC_child_PAT_having_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`AC_parent_AC_child_PAT_having_Positor`,
            a.`AC_ID_parent`,
            a.`AC_ID_child`,
            a.`PAT_ID_having`,
            a.`AC_parent_AC_child_PAT_having_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`AC_parent_AC_child_PAT_having_ID`, a.`AC_parent_AC_child_PAT_having_Positor` ORDER BY a.`AC_parent_AC_child_PAT_having_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`AC_parent_AC_child_PAT_having_ID`, a.`AC_parent_AC_child_PAT_having_Positor` ORDER BY a.`AC_parent_AC_child_PAT_having_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `AC_parent_AC_child_PAT_having_ID`,
                `AC_parent_AC_child_PAT_having_Positor`,
                `AC_ID_parent`,
                `AC_ID_child`,
                `PAT_ID_having`,
                `AC_parent_AC_child_PAT_having_PositedAt`,
                IF(`AC_parent_AC_child_PAT_having_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `AC_parent_AC_child_PAT_having_Assertion`
                    WHEN '+' THEN `AC_parent_AC_child_PAT_having_Reliability`
                    WHEN '-' THEN 1 + `AC_parent_AC_child_PAT_having_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `ties`.`AC_parent_AC_child_PAT_having`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`AC_parent_AC_child_PAT_having_Positor`,
    s.`AC_ID_parent`,
    s.`AC_ID_child`,
    s.`PAT_ID_having`,
    s.`AC_parent_AC_child_PAT_having_PositedAt`,
    s.`asserted`
;
-- PR_content_ST_location_EV_of_Posit integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_PR_content_ST_location_EV_of_Posit` AS
SELECT
    'PR_content_ST_location_EV_of_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('PR_content_ST_location_EV_of_ID', CAST(d.`PR_content_ST_location_EV_of_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `PR_content_ST_location_EV_of_ID`,
        COUNT(*) OVER (PARTITION BY `PR_content_ST_location_EV_of_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `PR_content_ST_location_EV_of_ID` ORDER BY `PR_ID_content`) AS `occurrence`
    FROM
        `ties`.`PR_content_ST_location_EV_of_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'PR_content_ST_location_EV_of_Posit',
    'duplicate unique key',
    CAST(json_object(
        'PR_ID_content', CAST(`PR_ID_content` AS VARCHAR),
        'ST_ID_location', CAST(`ST_ID_location` AS VARCHAR),
        'EV_ID_of', CAST(`EV_ID_of` AS VARCHAR),
        'PR_content_ST_location_EV_of_ChangedAt', CAST(`PR_content_ST_location_EV_of_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`PR_content_ST_location_EV_of_Posit`
GROUP BY
    `PR_ID_content`,
    `ST_ID_location`,
    `EV_ID_of`,
    `PR_content_ST_location_EV_of_ChangedAt`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'PR_content_ST_location_EV_of_Posit',
    'duplicate unique key (PR_content)',
    CAST(json_object(
        'PR_ID_content', CAST(`PR_ID_content` AS VARCHAR),
        'PR_content_ST_location_EV_of_ChangedAt', CAST(`PR_content_ST_location_EV_of_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`PR_content_ST_location_EV_of_Posit`
GROUP BY
    `PR_ID_content`,
    `PR_content_ST_location_EV_of_ChangedAt`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'PR_content_ST_location_EV_of_Posit',
    'duplicate unique key (ST_location)',
    CAST(json_object(
        'ST_ID_location', CAST(`ST_ID_location` AS VARCHAR),
        'PR_content_ST_location_EV_of_ChangedAt', CAST(`PR_content_ST_location_EV_of_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`PR_content_ST_location_EV_of_Posit`
GROUP BY
    `ST_ID_location`,
    `PR_content_ST_location_EV_of_ChangedAt`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'PR_content_ST_location_EV_of_Posit',
    'no row in PR_Program for PR_ID_content',
    CAST(json_object('PR_ID_content', CAST(c.`PR_ID_content` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`PR_content_ST_location_EV_of_Posit` c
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
    'PR_content_ST_location_EV_of_Posit',
    'no row in ST_Stage for ST_ID_location',
    CAST(json_object('ST_ID_location', CAST(c.`ST_ID_location` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`PR_content_ST_location_EV_of_Posit` c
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
    'PR_content_ST_location_EV_of_Posit',
    'no row in EV_Event for EV_ID_of',
    CAST(json_object('EV_ID_of', CAST(c.`EV_ID_of` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`PR_content_ST_location_EV_of_Posit` c
LEFT JOIN
    `nexuses`.`EV_Event` p
ON
    p.`EV_ID` = c.`EV_ID_of`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_ID_of`
;
-- PR_content_ST_location_EV_of_Annex integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_PR_content_ST_location_EV_of_Annex` AS
SELECT
    'PR_content_ST_location_EV_of_Annex' AS `Construct`,
    'no row in PR_content_ST_location_EV_of_Posit for PR_content_ST_location_EV_of_ID' AS `Violation`,
    CAST(json_object('PR_content_ST_location_EV_of_ID', CAST(c.`PR_content_ST_location_EV_of_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`PR_content_ST_location_EV_of_Annex` c
LEFT JOIN
    `ties`.`PR_content_ST_location_EV_of_Posit` p
ON
    p.`PR_content_ST_location_EV_of_ID` = c.`PR_content_ST_location_EV_of_ID`
WHERE
    p.`PR_content_ST_location_EV_of_ID` IS NULL
GROUP BY
    c.`PR_content_ST_location_EV_of_ID`
;
-- PR_content_ST_location_EV_of integrity ---------------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `ties`.`ic_PR_content_ST_location_EV_of` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'PR_content_ST_location_EV_of' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'PR_content_ST_location_EV_of_Assertion', CAST(`PR_content_ST_location_EV_of_Assertion` AS VARCHAR),
        'PR_ID_content', CAST(`PR_ID_content` AS VARCHAR),
        'ST_ID_location', CAST(`ST_ID_location` AS VARCHAR),
        'EV_ID_of', CAST(`EV_ID_of` AS VARCHAR),
        'PR_content_ST_location_EV_of_ChangedAt', CAST(`PR_content_ST_location_EV_of_ChangedAt` AS VARCHAR),
        'PR_content_ST_location_EV_of_PositedAt', CAST(`PR_content_ST_location_EV_of_PositedAt` AS VARCHAR),
        'PR_content_ST_location_EV_of_Positor', CAST(`PR_content_ST_location_EV_of_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`PR_content_ST_location_EV_of`
GROUP BY
    `PR_content_ST_location_EV_of_Assertion`,
    `PR_ID_content`,
    `ST_ID_location`,
    `EV_ID_of`,
    `PR_content_ST_location_EV_of_ChangedAt`,
    `PR_content_ST_location_EV_of_PositedAt`,
    `PR_content_ST_location_EV_of_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same identifiers (all the roles, if there are none) and changing time: a posit
-- is asserted from its annex row until the next annex row of its own, so what is asserted at a positing time is the
-- running sum of the changes up to it
SELECT
    'PR_content_ST_location_EV_of' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'PR_content_ST_location_EV_of_Positor', CAST(s.`PR_content_ST_location_EV_of_Positor` AS VARCHAR),
        'PR_ID_content', CAST(s.`PR_ID_content` AS VARCHAR),
        'ST_ID_location', CAST(s.`ST_ID_location` AS VARCHAR),
        'EV_ID_of', CAST(s.`EV_ID_of` AS VARCHAR),
        'PR_content_ST_location_EV_of_ChangedAt', CAST(s.`PR_content_ST_location_EV_of_ChangedAt` AS VARCHAR),
        'PR_content_ST_location_EV_of_PositedAt', CAST(s.`PR_content_ST_location_EV_of_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`PR_content_ST_location_EV_of_Positor`,
        c.`PR_ID_content`,
        c.`ST_ID_location`,
        c.`EV_ID_of`,
        c.`PR_content_ST_location_EV_of_ChangedAt`,
        c.`PR_content_ST_location_EV_of_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`PR_content_ST_location_EV_of_Positor`,
                c.`PR_ID_content`,
                c.`ST_ID_location`,
                c.`EV_ID_of`,
                c.`PR_content_ST_location_EV_of_ChangedAt`
            ORDER BY
                c.`PR_content_ST_location_EV_of_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`PR_content_ST_location_EV_of_Positor`,
                c.`PR_ID_content`,
                c.`ST_ID_location`,
                c.`EV_ID_of`,
                c.`PR_content_ST_location_EV_of_ChangedAt`
            ORDER BY
                c.`PR_content_ST_location_EV_of_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`PR_content_ST_location_EV_of_Positor`,
            a.`PR_ID_content`,
            a.`ST_ID_location`,
            a.`EV_ID_of`,
            a.`PR_content_ST_location_EV_of_ChangedAt`,
            a.`PR_content_ST_location_EV_of_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`PR_content_ST_location_EV_of_ID`, a.`PR_content_ST_location_EV_of_Positor` ORDER BY a.`PR_content_ST_location_EV_of_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`PR_content_ST_location_EV_of_ID`, a.`PR_content_ST_location_EV_of_Positor` ORDER BY a.`PR_content_ST_location_EV_of_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `PR_content_ST_location_EV_of_ID`,
                `PR_content_ST_location_EV_of_Positor`,
                `PR_ID_content`,
                `ST_ID_location`,
                `EV_ID_of`,
                `PR_content_ST_location_EV_of_ChangedAt`,
                `PR_content_ST_location_EV_of_PositedAt`,
                IF(`PR_content_ST_location_EV_of_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `PR_content_ST_location_EV_of_Assertion`
                    WHEN '+' THEN `PR_content_ST_location_EV_of_Reliability`
                    WHEN '-' THEN 1 + `PR_content_ST_location_EV_of_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `ties`.`PR_content_ST_location_EV_of`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`PR_content_ST_location_EV_of_Positor`,
    s.`PR_ID_content`,
    s.`ST_ID_location`,
    s.`EV_ID_of`,
    s.`PR_content_ST_location_EV_of_ChangedAt`,
    s.`PR_content_ST_location_EV_of_PositedAt`,
    s.`asserted`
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
UNION ALL SELECT * FROM `attributes`.`ic_EV_DAT_Event_Date_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_EV_DAT_Event_Date_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_EV_DAT_Event_Date`
UNION ALL SELECT * FROM `attributes`.`ic_EV_AUD_Event_Audience_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_EV_AUD_Event_Audience_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_EV_AUD_Event_Audience`
UNION ALL SELECT * FROM `attributes`.`ic_EV_REV_Event_Revenue_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_EV_REV_Event_Revenue_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_EV_REV_Event_Revenue`
UNION ALL SELECT * FROM `attributes`.`ic_EV_STA_Event_Status_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_EV_STA_Event_Status_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_EV_STA_Event_Status`
UNION ALL SELECT * FROM `attributes`.`ic_EV_UTL_Event_Utilization_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_EV_UTL_Event_Utilization_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_EV_UTL_Event_Utilization`
UNION ALL SELECT * FROM `attributes`.`ic_EV_LVL_Event_Level_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_EV_LVL_Event_Level_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_EV_LVL_Event_Level`
UNION ALL SELECT * FROM `attributes`.`ic_ST_NAM_Stage_Name_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_ST_NAM_Stage_Name_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_ST_NAM_Stage_Name`
UNION ALL SELECT * FROM `attributes`.`ic_ST_LOC_Stage_Location_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_ST_LOC_Stage_Location_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_ST_LOC_Stage_Location`
UNION ALL SELECT * FROM `attributes`.`ic_ST_AVG_Stage_Average_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_ST_AVG_Stage_Average_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_ST_AVG_Stage_Average`
UNION ALL SELECT * FROM `attributes`.`ic_ST_MIN_Stage_Minimum_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_ST_MIN_Stage_Minimum_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_ST_MIN_Stage_Minimum`
UNION ALL SELECT * FROM `attributes`.`ic_AC_NAM_Actor_Name_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_AC_NAM_Actor_Name_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_AC_NAM_Actor_Name`
UNION ALL SELECT * FROM `attributes`.`ic_AC_GEN_Actor_Gender_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_AC_GEN_Actor_Gender_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_AC_GEN_Actor_Gender`
UNION ALL SELECT * FROM `attributes`.`ic_AC_PLV_Actor_ProfessionalLevel_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_AC_PLV_Actor_ProfessionalLevel_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_AC_PLV_Actor_ProfessionalLevel`
UNION ALL SELECT * FROM `attributes`.`ic_PR_NAM_Program_Name_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_PR_NAM_Program_Name_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_PR_NAM_Program_Name`
UNION ALL SELECT * FROM `attributes`.`ic_PR_LEN_Program_Length_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_PR_LEN_Program_Length_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_PR_LEN_Program_Length`
UNION ALL SELECT * FROM `ties`.`ic_AC_partner_AC_with_ONG_currently_Posit`
UNION ALL SELECT * FROM `ties`.`ic_AC_partner_AC_with_ONG_currently_Annex`
UNION ALL SELECT * FROM `ties`.`ic_AC_partner_AC_with_ONG_currently`
UNION ALL SELECT * FROM `ties`.`ic_AC_subset_PN_of_Posit`
UNION ALL SELECT * FROM `ties`.`ic_AC_subset_PN_of_Annex`
UNION ALL SELECT * FROM `ties`.`ic_AC_subset_PN_of`
UNION ALL SELECT * FROM `ties`.`ic_EV_in_AC_wasCast_Posit`
UNION ALL SELECT * FROM `ties`.`ic_EV_in_AC_wasCast_Annex`
UNION ALL SELECT * FROM `ties`.`ic_EV_in_AC_wasCast`
UNION ALL SELECT * FROM `ties`.`ic_AC_part_PR_in_RAT_got_Posit`
UNION ALL SELECT * FROM `ties`.`ic_AC_part_PR_in_RAT_got_Annex`
UNION ALL SELECT * FROM `ties`.`ic_AC_part_PR_in_RAT_got`
UNION ALL SELECT * FROM `ties`.`ic_ST_at_PR_isPlaying_Posit`
UNION ALL SELECT * FROM `ties`.`ic_ST_at_PR_isPlaying_Annex`
UNION ALL SELECT * FROM `ties`.`ic_ST_at_PR_isPlaying`
UNION ALL SELECT * FROM `ties`.`ic_AC_parent_AC_child_PAT_having_Posit`
UNION ALL SELECT * FROM `ties`.`ic_AC_parent_AC_child_PAT_having_Annex`
UNION ALL SELECT * FROM `ties`.`ic_AC_parent_AC_child_PAT_having`
UNION ALL SELECT * FROM `ties`.`ic_PR_content_ST_location_EV_of_Posit`
UNION ALL SELECT * FROM `ties`.`ic_PR_content_ST_location_EV_of_Annex`
UNION ALL SELECT * FROM `ties`.`ic_PR_content_ST_location_EV_of`
UNION ALL SELECT * FROM `anchors`.`ic_key_ST_Stage_1st`
UNION ALL SELECT * FROM `anchors`.`ic_key_ST_Stage_2nd`
UNION ALL SELECT * FROM `anchors`.`ic_key_AC_Actor_1st`
UNION ALL SELECT * FROM `anchors`.`ic_key_PR_Program_1st`
UNION ALL SELECT * FROM `nexuses`.`ic_key_EV_Event_1st`
;
