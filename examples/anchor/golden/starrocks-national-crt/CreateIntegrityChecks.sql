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
-- EV_DAT_Händelse_Datum_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_DAT_Händelse_Datum_Posit` AS
SELECT
    'EV_DAT_Händelse_Datum_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('EV_DAT_ID', CAST(d.`EV_DAT_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `EV_DAT_ID`,
        COUNT(*) OVER (PARTITION BY `EV_DAT_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `EV_DAT_ID` ORDER BY `EV_DAT_EV_ID`) AS `occurrence`
    FROM
        `attributes`.`EV_DAT_Händelse_Datum_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'EV_DAT_Händelse_Datum_Posit',
    'duplicate unique key',
    CAST(json_object(
        'EV_DAT_EV_ID', CAST(`EV_DAT_EV_ID` AS VARCHAR),
        'EV_DAT_Händelse_Datum', CAST(`EV_DAT_Händelse_Datum` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_DAT_Händelse_Datum_Posit`
GROUP BY
    `EV_DAT_EV_ID`,
    `EV_DAT_Händelse_Datum`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'EV_DAT_Händelse_Datum_Posit',
    'no row in EV_Händelse for EV_DAT_EV_ID',
    CAST(json_object('EV_DAT_EV_ID', CAST(c.`EV_DAT_EV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_DAT_Händelse_Datum_Posit` c
LEFT JOIN
    `nexuses`.`EV_Händelse` p
ON
    p.`EV_ID` = c.`EV_DAT_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_DAT_EV_ID`
;
-- EV_DAT_Händelse_Datum_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_DAT_Händelse_Datum_Annex` AS
SELECT
    'EV_DAT_Händelse_Datum_Annex' AS `Construct`,
    'no row in EV_DAT_Händelse_Datum_Posit for EV_DAT_ID' AS `Violation`,
    CAST(json_object('EV_DAT_ID', CAST(c.`EV_DAT_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_DAT_Händelse_Datum_Annex` c
LEFT JOIN
    `attributes`.`EV_DAT_Händelse_Datum_Posit` p
ON
    p.`EV_DAT_ID` = c.`EV_DAT_ID`
WHERE
    p.`EV_DAT_ID` IS NULL
GROUP BY
    c.`EV_DAT_ID`
;
-- EV_DAT_Händelse_Datum integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_EV_DAT_Händelse_Datum` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'EV_DAT_Händelse_Datum' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'EV_DAT_Assertion', CAST(`EV_DAT_Assertion` AS VARCHAR),
        'EV_DAT_EV_ID', CAST(`EV_DAT_EV_ID` AS VARCHAR),
        'EV_DAT_PositedAt', CAST(`EV_DAT_PositedAt` AS VARCHAR),
        'EV_DAT_Positor', CAST(`EV_DAT_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_DAT_Händelse_Datum`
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
    'EV_DAT_Händelse_Datum' AS `Construct`,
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
                `attributes`.`EV_DAT_Händelse_Datum`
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
-- EV_AUD_Händelse_Publik_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_AUD_Händelse_Publik_Posit` AS
SELECT
    'EV_AUD_Händelse_Publik_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('EV_AUD_ID', CAST(d.`EV_AUD_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `EV_AUD_ID`,
        COUNT(*) OVER (PARTITION BY `EV_AUD_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `EV_AUD_ID` ORDER BY `EV_AUD_EV_ID`) AS `occurrence`
    FROM
        `attributes`.`EV_AUD_Händelse_Publik_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'EV_AUD_Händelse_Publik_Posit',
    'duplicate unique key',
    CAST(json_object(
        'EV_AUD_EV_ID', CAST(`EV_AUD_EV_ID` AS VARCHAR),
        'EV_AUD_Händelse_Publik', CAST(`EV_AUD_Händelse_Publik` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_AUD_Händelse_Publik_Posit`
GROUP BY
    `EV_AUD_EV_ID`,
    `EV_AUD_Händelse_Publik`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'EV_AUD_Händelse_Publik_Posit',
    'no row in EV_Händelse for EV_AUD_EV_ID',
    CAST(json_object('EV_AUD_EV_ID', CAST(c.`EV_AUD_EV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_AUD_Händelse_Publik_Posit` c
LEFT JOIN
    `nexuses`.`EV_Händelse` p
ON
    p.`EV_ID` = c.`EV_AUD_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_AUD_EV_ID`
;
-- EV_AUD_Händelse_Publik_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_AUD_Händelse_Publik_Annex` AS
SELECT
    'EV_AUD_Händelse_Publik_Annex' AS `Construct`,
    'no row in EV_AUD_Händelse_Publik_Posit for EV_AUD_ID' AS `Violation`,
    CAST(json_object('EV_AUD_ID', CAST(c.`EV_AUD_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_AUD_Händelse_Publik_Annex` c
LEFT JOIN
    `attributes`.`EV_AUD_Händelse_Publik_Posit` p
ON
    p.`EV_AUD_ID` = c.`EV_AUD_ID`
WHERE
    p.`EV_AUD_ID` IS NULL
GROUP BY
    c.`EV_AUD_ID`
;
-- EV_AUD_Händelse_Publik integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_EV_AUD_Händelse_Publik` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'EV_AUD_Händelse_Publik' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'EV_AUD_Assertion', CAST(`EV_AUD_Assertion` AS VARCHAR),
        'EV_AUD_EV_ID', CAST(`EV_AUD_EV_ID` AS VARCHAR),
        'EV_AUD_PositedAt', CAST(`EV_AUD_PositedAt` AS VARCHAR),
        'EV_AUD_Positor', CAST(`EV_AUD_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_AUD_Händelse_Publik`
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
    'EV_AUD_Händelse_Publik' AS `Construct`,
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
                `attributes`.`EV_AUD_Händelse_Publik`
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
-- EV_REV_Händelse_Intäkt_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_REV_Händelse_Intäkt_Posit` AS
SELECT
    'EV_REV_Händelse_Intäkt_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('EV_REV_ID', CAST(d.`EV_REV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `EV_REV_ID`,
        COUNT(*) OVER (PARTITION BY `EV_REV_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `EV_REV_ID` ORDER BY `EV_REV_EV_ID`) AS `occurrence`
    FROM
        `attributes`.`EV_REV_Händelse_Intäkt_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'EV_REV_Händelse_Intäkt_Posit',
    'duplicate unique key',
    CAST(json_object(
        'EV_REV_EV_ID', CAST(`EV_REV_EV_ID` AS VARCHAR),
        'EV_REV_Händelse_Intäkt', CAST(`EV_REV_Händelse_Intäkt` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_REV_Händelse_Intäkt_Posit`
GROUP BY
    `EV_REV_EV_ID`,
    `EV_REV_Händelse_Intäkt`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'EV_REV_Händelse_Intäkt_Posit',
    'no row in EV_Händelse for EV_REV_EV_ID',
    CAST(json_object('EV_REV_EV_ID', CAST(c.`EV_REV_EV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_REV_Händelse_Intäkt_Posit` c
LEFT JOIN
    `nexuses`.`EV_Händelse` p
ON
    p.`EV_ID` = c.`EV_REV_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_REV_EV_ID`
;
-- EV_REV_Händelse_Intäkt_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_REV_Händelse_Intäkt_Annex` AS
SELECT
    'EV_REV_Händelse_Intäkt_Annex' AS `Construct`,
    'no row in EV_REV_Händelse_Intäkt_Posit for EV_REV_ID' AS `Violation`,
    CAST(json_object('EV_REV_ID', CAST(c.`EV_REV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_REV_Händelse_Intäkt_Annex` c
LEFT JOIN
    `attributes`.`EV_REV_Händelse_Intäkt_Posit` p
ON
    p.`EV_REV_ID` = c.`EV_REV_ID`
WHERE
    p.`EV_REV_ID` IS NULL
GROUP BY
    c.`EV_REV_ID`
;
-- EV_REV_Händelse_Intäkt integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_EV_REV_Händelse_Intäkt` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'EV_REV_Händelse_Intäkt' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'EV_REV_Assertion', CAST(`EV_REV_Assertion` AS VARCHAR),
        'EV_REV_EV_ID', CAST(`EV_REV_EV_ID` AS VARCHAR),
        'EV_REV_PositedAt', CAST(`EV_REV_PositedAt` AS VARCHAR),
        'EV_REV_Positor', CAST(`EV_REV_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_REV_Händelse_Intäkt`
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
    'EV_REV_Händelse_Intäkt' AS `Construct`,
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
                `attributes`.`EV_REV_Händelse_Intäkt`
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
-- EV_STA_Händelse_Status_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_STA_Händelse_Status_Posit` AS
SELECT
    'EV_STA_Händelse_Status_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('EV_STA_ID', CAST(d.`EV_STA_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `EV_STA_ID`,
        COUNT(*) OVER (PARTITION BY `EV_STA_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `EV_STA_ID` ORDER BY `EV_STA_EV_ID`) AS `occurrence`
    FROM
        `attributes`.`EV_STA_Händelse_Status_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'EV_STA_Händelse_Status_Posit',
    'duplicate unique key',
    CAST(json_object(
        'EV_STA_EV_ID', CAST(`EV_STA_EV_ID` AS VARCHAR),
        'EV_STA_ChangedAt', CAST(`EV_STA_ChangedAt` AS VARCHAR),
        'EV_STA_Händelse_Status', CAST(`EV_STA_Händelse_Status` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_STA_Händelse_Status_Posit`
GROUP BY
    `EV_STA_EV_ID`,
    `EV_STA_ChangedAt`,
    `EV_STA_Händelse_Status`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'EV_STA_Händelse_Status_Posit',
    'no row in EV_Händelse for EV_STA_EV_ID',
    CAST(json_object('EV_STA_EV_ID', CAST(c.`EV_STA_EV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_STA_Händelse_Status_Posit` c
LEFT JOIN
    `nexuses`.`EV_Händelse` p
ON
    p.`EV_ID` = c.`EV_STA_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_STA_EV_ID`
;
-- EV_STA_Händelse_Status_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_STA_Händelse_Status_Annex` AS
SELECT
    'EV_STA_Händelse_Status_Annex' AS `Construct`,
    'no row in EV_STA_Händelse_Status_Posit for EV_STA_ID' AS `Violation`,
    CAST(json_object('EV_STA_ID', CAST(c.`EV_STA_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_STA_Händelse_Status_Annex` c
LEFT JOIN
    `attributes`.`EV_STA_Händelse_Status_Posit` p
ON
    p.`EV_STA_ID` = c.`EV_STA_ID`
WHERE
    p.`EV_STA_ID` IS NULL
GROUP BY
    c.`EV_STA_ID`
;
-- EV_STA_Händelse_Status integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_EV_STA_Händelse_Status` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'EV_STA_Händelse_Status' AS `Construct`,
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
    `attributes`.`EV_STA_Händelse_Status`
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
    'EV_STA_Händelse_Status' AS `Construct`,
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
                `attributes`.`EV_STA_Händelse_Status`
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
-- EV_UTL_Händelse_Utnyttjande_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_UTL_Händelse_Utnyttjande_Posit` AS
SELECT
    'EV_UTL_Händelse_Utnyttjande_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('EV_UTL_ID', CAST(d.`EV_UTL_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `EV_UTL_ID`,
        COUNT(*) OVER (PARTITION BY `EV_UTL_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `EV_UTL_ID` ORDER BY `EV_UTL_EV_ID`) AS `occurrence`
    FROM
        `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'EV_UTL_Händelse_Utnyttjande_Posit',
    'duplicate unique key',
    CAST(json_object(
        'EV_UTL_EV_ID', CAST(`EV_UTL_EV_ID` AS VARCHAR),
        'EV_UTL_UTL_ID', CAST(`EV_UTL_UTL_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit`
GROUP BY
    `EV_UTL_EV_ID`,
    `EV_UTL_UTL_ID`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'EV_UTL_Händelse_Utnyttjande_Posit',
    'no row in EV_Händelse for EV_UTL_EV_ID',
    CAST(json_object('EV_UTL_EV_ID', CAST(c.`EV_UTL_EV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit` c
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
    'EV_UTL_Händelse_Utnyttjande_Posit',
    'no row in UTL_Utnyttjande for EV_UTL_UTL_ID',
    CAST(json_object('EV_UTL_UTL_ID', CAST(c.`EV_UTL_UTL_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit` c
LEFT JOIN
    `knots`.`UTL_Utnyttjande` p
ON
    p.`UTL_ID` = c.`EV_UTL_UTL_ID`
WHERE
    p.`UTL_ID` IS NULL
GROUP BY
    c.`EV_UTL_UTL_ID`
;
-- EV_UTL_Händelse_Utnyttjande_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_UTL_Händelse_Utnyttjande_Annex` AS
SELECT
    'EV_UTL_Händelse_Utnyttjande_Annex' AS `Construct`,
    'no row in EV_UTL_Händelse_Utnyttjande_Posit for EV_UTL_ID' AS `Violation`,
    CAST(json_object('EV_UTL_ID', CAST(c.`EV_UTL_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_UTL_Händelse_Utnyttjande_Annex` c
LEFT JOIN
    `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit` p
ON
    p.`EV_UTL_ID` = c.`EV_UTL_ID`
WHERE
    p.`EV_UTL_ID` IS NULL
GROUP BY
    c.`EV_UTL_ID`
;
-- EV_UTL_Händelse_Utnyttjande integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_EV_UTL_Händelse_Utnyttjande` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'EV_UTL_Händelse_Utnyttjande' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'EV_UTL_Assertion', CAST(`EV_UTL_Assertion` AS VARCHAR),
        'EV_UTL_EV_ID', CAST(`EV_UTL_EV_ID` AS VARCHAR),
        'EV_UTL_PositedAt', CAST(`EV_UTL_PositedAt` AS VARCHAR),
        'EV_UTL_Positor', CAST(`EV_UTL_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_UTL_Händelse_Utnyttjande`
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
    'EV_UTL_Händelse_Utnyttjande' AS `Construct`,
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
                `attributes`.`EV_UTL_Händelse_Utnyttjande`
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
-- EV_LVL_Händelse_Level_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_LVL_Händelse_Level_Posit` AS
SELECT
    'EV_LVL_Händelse_Level_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('EV_LVL_ID', CAST(d.`EV_LVL_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `EV_LVL_ID`,
        COUNT(*) OVER (PARTITION BY `EV_LVL_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `EV_LVL_ID` ORDER BY `EV_LVL_EV_ID`) AS `occurrence`
    FROM
        `attributes`.`EV_LVL_Händelse_Level_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'EV_LVL_Händelse_Level_Posit',
    'duplicate unique key',
    CAST(json_object(
        'EV_LVL_EV_ID', CAST(`EV_LVL_EV_ID` AS VARCHAR),
        'EV_LVL_ChangedAt', CAST(`EV_LVL_ChangedAt` AS VARCHAR),
        'EV_LVL_PLV_ID', CAST(`EV_LVL_PLV_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_LVL_Händelse_Level_Posit`
GROUP BY
    `EV_LVL_EV_ID`,
    `EV_LVL_ChangedAt`,
    `EV_LVL_PLV_ID`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'EV_LVL_Händelse_Level_Posit',
    'no row in EV_Händelse for EV_LVL_EV_ID',
    CAST(json_object('EV_LVL_EV_ID', CAST(c.`EV_LVL_EV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_LVL_Händelse_Level_Posit` c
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
    'EV_LVL_Händelse_Level_Posit',
    'no row in PLV_Yrkesnivå for EV_LVL_PLV_ID',
    CAST(json_object('EV_LVL_PLV_ID', CAST(c.`EV_LVL_PLV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_LVL_Händelse_Level_Posit` c
LEFT JOIN
    `knots`.`PLV_Yrkesnivå` p
ON
    p.`PLV_ID` = c.`EV_LVL_PLV_ID`
WHERE
    p.`PLV_ID` IS NULL
GROUP BY
    c.`EV_LVL_PLV_ID`
;
-- EV_LVL_Händelse_Level_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_LVL_Händelse_Level_Annex` AS
SELECT
    'EV_LVL_Händelse_Level_Annex' AS `Construct`,
    'no row in EV_LVL_Händelse_Level_Posit for EV_LVL_ID' AS `Violation`,
    CAST(json_object('EV_LVL_ID', CAST(c.`EV_LVL_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_LVL_Händelse_Level_Annex` c
LEFT JOIN
    `attributes`.`EV_LVL_Händelse_Level_Posit` p
ON
    p.`EV_LVL_ID` = c.`EV_LVL_ID`
WHERE
    p.`EV_LVL_ID` IS NULL
GROUP BY
    c.`EV_LVL_ID`
;
-- EV_LVL_Händelse_Level integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_EV_LVL_Händelse_Level` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'EV_LVL_Händelse_Level' AS `Construct`,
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
    `attributes`.`EV_LVL_Händelse_Level`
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
    'EV_LVL_Händelse_Level' AS `Construct`,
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
                `attributes`.`EV_LVL_Händelse_Level`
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
-- ST_NAM_Scen_Namn_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_NAM_Scen_Namn_Posit` AS
SELECT
    'ST_NAM_Scen_Namn_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('ST_NAM_ID', CAST(d.`ST_NAM_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `ST_NAM_ID`,
        COUNT(*) OVER (PARTITION BY `ST_NAM_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ST_NAM_ID` ORDER BY `ST_NAM_ST_ID`) AS `occurrence`
    FROM
        `attributes`.`ST_NAM_Scen_Namn_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'ST_NAM_Scen_Namn_Posit',
    'duplicate unique key',
    CAST(json_object(
        'ST_NAM_ST_ID', CAST(`ST_NAM_ST_ID` AS VARCHAR),
        'ST_NAM_ChangedAt', CAST(`ST_NAM_ChangedAt` AS VARCHAR),
        'ST_NAM_Scen_Namn', CAST(`ST_NAM_Scen_Namn` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_NAM_Scen_Namn_Posit`
GROUP BY
    `ST_NAM_ST_ID`,
    `ST_NAM_ChangedAt`,
    `ST_NAM_Scen_Namn`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'ST_NAM_Scen_Namn_Posit',
    'no row in ST_Scen for ST_NAM_ST_ID',
    CAST(json_object('ST_NAM_ST_ID', CAST(c.`ST_NAM_ST_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_NAM_Scen_Namn_Posit` c
LEFT JOIN
    `anchors`.`ST_Scen` p
ON
    p.`ST_ID` = c.`ST_NAM_ST_ID`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_NAM_ST_ID`
;
-- ST_NAM_Scen_Namn_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_NAM_Scen_Namn_Annex` AS
SELECT
    'ST_NAM_Scen_Namn_Annex' AS `Construct`,
    'no row in ST_NAM_Scen_Namn_Posit for ST_NAM_ID' AS `Violation`,
    CAST(json_object('ST_NAM_ID', CAST(c.`ST_NAM_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_NAM_Scen_Namn_Annex` c
LEFT JOIN
    `attributes`.`ST_NAM_Scen_Namn_Posit` p
ON
    p.`ST_NAM_ID` = c.`ST_NAM_ID`
WHERE
    p.`ST_NAM_ID` IS NULL
GROUP BY
    c.`ST_NAM_ID`
;
-- ST_NAM_Scen_Namn integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_ST_NAM_Scen_Namn` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'ST_NAM_Scen_Namn' AS `Construct`,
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
    `attributes`.`ST_NAM_Scen_Namn`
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
    'ST_NAM_Scen_Namn' AS `Construct`,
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
                `attributes`.`ST_NAM_Scen_Namn`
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
-- ST_LOC_Scen_Plats_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_LOC_Scen_Plats_Posit` AS
SELECT
    'ST_LOC_Scen_Plats_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('ST_LOC_ID', CAST(d.`ST_LOC_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `ST_LOC_ID`,
        COUNT(*) OVER (PARTITION BY `ST_LOC_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ST_LOC_ID` ORDER BY `ST_LOC_ST_ID`) AS `occurrence`
    FROM
        `attributes`.`ST_LOC_Scen_Plats_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'ST_LOC_Scen_Plats_Posit',
    'duplicate unique key',
    CAST(json_object(
        'ST_LOC_ST_ID', CAST(`ST_LOC_ST_ID` AS VARCHAR),
        'ST_LOC_Checksum', CAST(`ST_LOC_Checksum` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_LOC_Scen_Plats_Posit`
GROUP BY
    `ST_LOC_ST_ID`,
    `ST_LOC_Checksum`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'ST_LOC_Scen_Plats_Posit',
    'no row in ST_Scen for ST_LOC_ST_ID',
    CAST(json_object('ST_LOC_ST_ID', CAST(c.`ST_LOC_ST_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_LOC_Scen_Plats_Posit` c
LEFT JOIN
    `anchors`.`ST_Scen` p
ON
    p.`ST_ID` = c.`ST_LOC_ST_ID`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_LOC_ST_ID`
;
-- ST_LOC_Scen_Plats_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_LOC_Scen_Plats_Annex` AS
SELECT
    'ST_LOC_Scen_Plats_Annex' AS `Construct`,
    'no row in ST_LOC_Scen_Plats_Posit for ST_LOC_ID' AS `Violation`,
    CAST(json_object('ST_LOC_ID', CAST(c.`ST_LOC_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_LOC_Scen_Plats_Annex` c
LEFT JOIN
    `attributes`.`ST_LOC_Scen_Plats_Posit` p
ON
    p.`ST_LOC_ID` = c.`ST_LOC_ID`
WHERE
    p.`ST_LOC_ID` IS NULL
GROUP BY
    c.`ST_LOC_ID`
;
-- ST_LOC_Scen_Plats integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_ST_LOC_Scen_Plats` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'ST_LOC_Scen_Plats' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'ST_LOC_Assertion', CAST(`ST_LOC_Assertion` AS VARCHAR),
        'ST_LOC_ST_ID', CAST(`ST_LOC_ST_ID` AS VARCHAR),
        'ST_LOC_PositedAt', CAST(`ST_LOC_PositedAt` AS VARCHAR),
        'ST_LOC_Positor', CAST(`ST_LOC_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_LOC_Scen_Plats`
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
    'ST_LOC_Scen_Plats' AS `Construct`,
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
                `attributes`.`ST_LOC_Scen_Plats`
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
-- ST_AVG_Scen_Medel_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_AVG_Scen_Medel_Posit` AS
SELECT
    'ST_AVG_Scen_Medel_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('ST_AVG_ID', CAST(d.`ST_AVG_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `ST_AVG_ID`,
        COUNT(*) OVER (PARTITION BY `ST_AVG_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ST_AVG_ID` ORDER BY `ST_AVG_ST_ID`) AS `occurrence`
    FROM
        `attributes`.`ST_AVG_Scen_Medel_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'ST_AVG_Scen_Medel_Posit',
    'duplicate unique key',
    CAST(json_object(
        'ST_AVG_ST_ID', CAST(`ST_AVG_ST_ID` AS VARCHAR),
        'ST_AVG_ChangedAt', CAST(`ST_AVG_ChangedAt` AS VARCHAR),
        'ST_AVG_UTL_ID', CAST(`ST_AVG_UTL_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_AVG_Scen_Medel_Posit`
GROUP BY
    `ST_AVG_ST_ID`,
    `ST_AVG_ChangedAt`,
    `ST_AVG_UTL_ID`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'ST_AVG_Scen_Medel_Posit',
    'no row in ST_Scen for ST_AVG_ST_ID',
    CAST(json_object('ST_AVG_ST_ID', CAST(c.`ST_AVG_ST_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_AVG_Scen_Medel_Posit` c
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
    'ST_AVG_Scen_Medel_Posit',
    'no row in UTL_Utnyttjande for ST_AVG_UTL_ID',
    CAST(json_object('ST_AVG_UTL_ID', CAST(c.`ST_AVG_UTL_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_AVG_Scen_Medel_Posit` c
LEFT JOIN
    `knots`.`UTL_Utnyttjande` p
ON
    p.`UTL_ID` = c.`ST_AVG_UTL_ID`
WHERE
    p.`UTL_ID` IS NULL
GROUP BY
    c.`ST_AVG_UTL_ID`
;
-- ST_AVG_Scen_Medel_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_AVG_Scen_Medel_Annex` AS
SELECT
    'ST_AVG_Scen_Medel_Annex' AS `Construct`,
    'no row in ST_AVG_Scen_Medel_Posit for ST_AVG_ID' AS `Violation`,
    CAST(json_object('ST_AVG_ID', CAST(c.`ST_AVG_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_AVG_Scen_Medel_Annex` c
LEFT JOIN
    `attributes`.`ST_AVG_Scen_Medel_Posit` p
ON
    p.`ST_AVG_ID` = c.`ST_AVG_ID`
WHERE
    p.`ST_AVG_ID` IS NULL
GROUP BY
    c.`ST_AVG_ID`
;
-- ST_AVG_Scen_Medel integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_ST_AVG_Scen_Medel` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'ST_AVG_Scen_Medel' AS `Construct`,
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
    `attributes`.`ST_AVG_Scen_Medel`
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
    'ST_AVG_Scen_Medel' AS `Construct`,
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
                `attributes`.`ST_AVG_Scen_Medel`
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
    'ST_AVG_Scen_Medel',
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
            `attributes`.`ST_AVG_Scen_Medel` l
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
-- ST_MIN_Scen_Minimum_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_MIN_Scen_Minimum_Posit` AS
SELECT
    'ST_MIN_Scen_Minimum_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('ST_MIN_ID', CAST(d.`ST_MIN_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `ST_MIN_ID`,
        COUNT(*) OVER (PARTITION BY `ST_MIN_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ST_MIN_ID` ORDER BY `ST_MIN_ST_ID`) AS `occurrence`
    FROM
        `attributes`.`ST_MIN_Scen_Minimum_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'ST_MIN_Scen_Minimum_Posit',
    'duplicate unique key',
    CAST(json_object(
        'ST_MIN_ST_ID', CAST(`ST_MIN_ST_ID` AS VARCHAR),
        'ST_MIN_UTL_ID', CAST(`ST_MIN_UTL_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_MIN_Scen_Minimum_Posit`
GROUP BY
    `ST_MIN_ST_ID`,
    `ST_MIN_UTL_ID`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'ST_MIN_Scen_Minimum_Posit',
    'no row in ST_Scen for ST_MIN_ST_ID',
    CAST(json_object('ST_MIN_ST_ID', CAST(c.`ST_MIN_ST_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_MIN_Scen_Minimum_Posit` c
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
    'ST_MIN_Scen_Minimum_Posit',
    'no row in UTL_Utnyttjande for ST_MIN_UTL_ID',
    CAST(json_object('ST_MIN_UTL_ID', CAST(c.`ST_MIN_UTL_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_MIN_Scen_Minimum_Posit` c
LEFT JOIN
    `knots`.`UTL_Utnyttjande` p
ON
    p.`UTL_ID` = c.`ST_MIN_UTL_ID`
WHERE
    p.`UTL_ID` IS NULL
GROUP BY
    c.`ST_MIN_UTL_ID`
;
-- ST_MIN_Scen_Minimum_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_MIN_Scen_Minimum_Annex` AS
SELECT
    'ST_MIN_Scen_Minimum_Annex' AS `Construct`,
    'no row in ST_MIN_Scen_Minimum_Posit for ST_MIN_ID' AS `Violation`,
    CAST(json_object('ST_MIN_ID', CAST(c.`ST_MIN_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_MIN_Scen_Minimum_Annex` c
LEFT JOIN
    `attributes`.`ST_MIN_Scen_Minimum_Posit` p
ON
    p.`ST_MIN_ID` = c.`ST_MIN_ID`
WHERE
    p.`ST_MIN_ID` IS NULL
GROUP BY
    c.`ST_MIN_ID`
;
-- ST_MIN_Scen_Minimum integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_ST_MIN_Scen_Minimum` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'ST_MIN_Scen_Minimum' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'ST_MIN_Assertion', CAST(`ST_MIN_Assertion` AS VARCHAR),
        'ST_MIN_ST_ID', CAST(`ST_MIN_ST_ID` AS VARCHAR),
        'ST_MIN_PositedAt', CAST(`ST_MIN_PositedAt` AS VARCHAR),
        'ST_MIN_Positor', CAST(`ST_MIN_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_MIN_Scen_Minimum`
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
    'ST_MIN_Scen_Minimum' AS `Construct`,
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
                `attributes`.`ST_MIN_Scen_Minimum`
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
-- AC_NAM_Skådespelare_Namn_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_NAM_Skådespelare_Namn_Posit` AS
SELECT
    'AC_NAM_Skådespelare_Namn_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('AC_NAM_ID', CAST(d.`AC_NAM_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `AC_NAM_ID`,
        COUNT(*) OVER (PARTITION BY `AC_NAM_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `AC_NAM_ID` ORDER BY `AC_NAM_AC_ID`) AS `occurrence`
    FROM
        `attributes`.`AC_NAM_Skådespelare_Namn_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'AC_NAM_Skådespelare_Namn_Posit',
    'duplicate unique key',
    CAST(json_object(
        'AC_NAM_AC_ID', CAST(`AC_NAM_AC_ID` AS VARCHAR),
        'AC_NAM_ChangedAt', CAST(`AC_NAM_ChangedAt` AS VARCHAR),
        'AC_NAM_Skådespelare_Namn', CAST(`AC_NAM_Skådespelare_Namn` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_NAM_Skådespelare_Namn_Posit`
GROUP BY
    `AC_NAM_AC_ID`,
    `AC_NAM_ChangedAt`,
    `AC_NAM_Skådespelare_Namn`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_NAM_Skådespelare_Namn_Posit',
    'no row in AC_Skådespelare for AC_NAM_AC_ID',
    CAST(json_object('AC_NAM_AC_ID', CAST(c.`AC_NAM_AC_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_NAM_Skådespelare_Namn_Posit` c
LEFT JOIN
    `anchors`.`AC_Skådespelare` p
ON
    p.`AC_ID` = c.`AC_NAM_AC_ID`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_NAM_AC_ID`
;
-- AC_NAM_Skådespelare_Namn_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_NAM_Skådespelare_Namn_Annex` AS
SELECT
    'AC_NAM_Skådespelare_Namn_Annex' AS `Construct`,
    'no row in AC_NAM_Skådespelare_Namn_Posit for AC_NAM_ID' AS `Violation`,
    CAST(json_object('AC_NAM_ID', CAST(c.`AC_NAM_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_NAM_Skådespelare_Namn_Annex` c
LEFT JOIN
    `attributes`.`AC_NAM_Skådespelare_Namn_Posit` p
ON
    p.`AC_NAM_ID` = c.`AC_NAM_ID`
WHERE
    p.`AC_NAM_ID` IS NULL
GROUP BY
    c.`AC_NAM_ID`
;
-- AC_NAM_Skådespelare_Namn integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_AC_NAM_Skådespelare_Namn` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'AC_NAM_Skådespelare_Namn' AS `Construct`,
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
    `attributes`.`AC_NAM_Skådespelare_Namn`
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
    'AC_NAM_Skådespelare_Namn' AS `Construct`,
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
                `attributes`.`AC_NAM_Skådespelare_Namn`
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
    'AC_NAM_Skådespelare_Namn',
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
        e.`AC_NAM_Skådespelare_Namn` AS `compared`,
        LAG(e.`AC_NAM_Skådespelare_Namn`) OVER (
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
            l.`AC_NAM_Skådespelare_Namn`,
            l.`AC_NAM_Assertion`,
            row_number() OVER (
                PARTITION BY l.`AC_NAM_ID`, l.`AC_NAM_Positor`
                ORDER BY l.`AC_NAM_PositedAt` DESC
            ) AS `latest`
        FROM
            `attributes`.`AC_NAM_Skådespelare_Namn` l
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
-- AC_GEN_Skådespelare_Kön_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_GEN_Skådespelare_Kön_Posit` AS
SELECT
    'AC_GEN_Skådespelare_Kön_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('AC_GEN_ID', CAST(d.`AC_GEN_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `AC_GEN_ID`,
        COUNT(*) OVER (PARTITION BY `AC_GEN_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `AC_GEN_ID` ORDER BY `AC_GEN_AC_ID`) AS `occurrence`
    FROM
        `attributes`.`AC_GEN_Skådespelare_Kön_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'AC_GEN_Skådespelare_Kön_Posit',
    'duplicate unique key',
    CAST(json_object(
        'AC_GEN_AC_ID', CAST(`AC_GEN_AC_ID` AS VARCHAR),
        'AC_GEN_GEN_ID', CAST(`AC_GEN_GEN_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_GEN_Skådespelare_Kön_Posit`
GROUP BY
    `AC_GEN_AC_ID`,
    `AC_GEN_GEN_ID`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_GEN_Skådespelare_Kön_Posit',
    'no row in AC_Skådespelare for AC_GEN_AC_ID',
    CAST(json_object('AC_GEN_AC_ID', CAST(c.`AC_GEN_AC_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_GEN_Skådespelare_Kön_Posit` c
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
    'AC_GEN_Skådespelare_Kön_Posit',
    'no row in GEN_Kön for AC_GEN_GEN_ID',
    CAST(json_object('AC_GEN_GEN_ID', CAST(c.`AC_GEN_GEN_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_GEN_Skådespelare_Kön_Posit` c
LEFT JOIN
    `knots`.`GEN_Kön` p
ON
    p.`GEN_ID` = c.`AC_GEN_GEN_ID`
WHERE
    p.`GEN_ID` IS NULL
GROUP BY
    c.`AC_GEN_GEN_ID`
;
-- AC_GEN_Skådespelare_Kön_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_GEN_Skådespelare_Kön_Annex` AS
SELECT
    'AC_GEN_Skådespelare_Kön_Annex' AS `Construct`,
    'no row in AC_GEN_Skådespelare_Kön_Posit for AC_GEN_ID' AS `Violation`,
    CAST(json_object('AC_GEN_ID', CAST(c.`AC_GEN_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_GEN_Skådespelare_Kön_Annex` c
LEFT JOIN
    `attributes`.`AC_GEN_Skådespelare_Kön_Posit` p
ON
    p.`AC_GEN_ID` = c.`AC_GEN_ID`
WHERE
    p.`AC_GEN_ID` IS NULL
GROUP BY
    c.`AC_GEN_ID`
;
-- AC_GEN_Skådespelare_Kön integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_AC_GEN_Skådespelare_Kön` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'AC_GEN_Skådespelare_Kön' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'AC_GEN_Assertion', CAST(`AC_GEN_Assertion` AS VARCHAR),
        'AC_GEN_AC_ID', CAST(`AC_GEN_AC_ID` AS VARCHAR),
        'AC_GEN_PositedAt', CAST(`AC_GEN_PositedAt` AS VARCHAR),
        'AC_GEN_Positor', CAST(`AC_GEN_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_GEN_Skådespelare_Kön`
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
    'AC_GEN_Skådespelare_Kön' AS `Construct`,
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
                `attributes`.`AC_GEN_Skådespelare_Kön`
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
-- AC_PLV_Skådespelare_Yrkesnivå_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_PLV_Skådespelare_Yrkesnivå_Posit` AS
SELECT
    'AC_PLV_Skådespelare_Yrkesnivå_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('AC_PLV_ID', CAST(d.`AC_PLV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `AC_PLV_ID`,
        COUNT(*) OVER (PARTITION BY `AC_PLV_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `AC_PLV_ID` ORDER BY `AC_PLV_AC_ID`) AS `occurrence`
    FROM
        `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'AC_PLV_Skådespelare_Yrkesnivå_Posit',
    'duplicate unique key',
    CAST(json_object(
        'AC_PLV_AC_ID', CAST(`AC_PLV_AC_ID` AS VARCHAR),
        'AC_PLV_ChangedAt', CAST(`AC_PLV_ChangedAt` AS VARCHAR),
        'AC_PLV_PLV_ID', CAST(`AC_PLV_PLV_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit`
GROUP BY
    `AC_PLV_AC_ID`,
    `AC_PLV_ChangedAt`,
    `AC_PLV_PLV_ID`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_PLV_Skådespelare_Yrkesnivå_Posit',
    'no row in AC_Skådespelare for AC_PLV_AC_ID',
    CAST(json_object('AC_PLV_AC_ID', CAST(c.`AC_PLV_AC_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` c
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
    'AC_PLV_Skådespelare_Yrkesnivå_Posit',
    'no row in PLV_Yrkesnivå for AC_PLV_PLV_ID',
    CAST(json_object('AC_PLV_PLV_ID', CAST(c.`AC_PLV_PLV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` c
LEFT JOIN
    `knots`.`PLV_Yrkesnivå` p
ON
    p.`PLV_ID` = c.`AC_PLV_PLV_ID`
WHERE
    p.`PLV_ID` IS NULL
GROUP BY
    c.`AC_PLV_PLV_ID`
;
-- AC_PLV_Skådespelare_Yrkesnivå_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_PLV_Skådespelare_Yrkesnivå_Annex` AS
SELECT
    'AC_PLV_Skådespelare_Yrkesnivå_Annex' AS `Construct`,
    'no row in AC_PLV_Skådespelare_Yrkesnivå_Posit for AC_PLV_ID' AS `Violation`,
    CAST(json_object('AC_PLV_ID', CAST(c.`AC_PLV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Annex` c
LEFT JOIN
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` p
ON
    p.`AC_PLV_ID` = c.`AC_PLV_ID`
WHERE
    p.`AC_PLV_ID` IS NULL
GROUP BY
    c.`AC_PLV_ID`
;
-- AC_PLV_Skådespelare_Yrkesnivå integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_AC_PLV_Skådespelare_Yrkesnivå` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'AC_PLV_Skådespelare_Yrkesnivå' AS `Construct`,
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
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå`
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
    'AC_PLV_Skådespelare_Yrkesnivå' AS `Construct`,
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
                `attributes`.`AC_PLV_Skådespelare_Yrkesnivå`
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
-- PR_NAM_Föreställning_Namn_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_PR_NAM_Föreställning_Namn_Posit` AS
SELECT
    'PR_NAM_Föreställning_Namn_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('PR_NAM_ID', CAST(d.`PR_NAM_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `PR_NAM_ID`,
        COUNT(*) OVER (PARTITION BY `PR_NAM_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `PR_NAM_ID` ORDER BY `PR_NAM_PR_ID`) AS `occurrence`
    FROM
        `attributes`.`PR_NAM_Föreställning_Namn_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'PR_NAM_Föreställning_Namn_Posit',
    'duplicate unique key',
    CAST(json_object(
        'PR_NAM_PR_ID', CAST(`PR_NAM_PR_ID` AS VARCHAR),
        'PR_NAM_Föreställning_Namn', CAST(`PR_NAM_Föreställning_Namn` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`PR_NAM_Föreställning_Namn_Posit`
GROUP BY
    `PR_NAM_PR_ID`,
    `PR_NAM_Föreställning_Namn`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'PR_NAM_Föreställning_Namn_Posit',
    'no row in PR_Föreställning for PR_NAM_PR_ID',
    CAST(json_object('PR_NAM_PR_ID', CAST(c.`PR_NAM_PR_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`PR_NAM_Föreställning_Namn_Posit` c
LEFT JOIN
    `anchors`.`PR_Föreställning` p
ON
    p.`PR_ID` = c.`PR_NAM_PR_ID`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_NAM_PR_ID`
;
-- PR_NAM_Föreställning_Namn_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_PR_NAM_Föreställning_Namn_Annex` AS
SELECT
    'PR_NAM_Föreställning_Namn_Annex' AS `Construct`,
    'no row in PR_NAM_Föreställning_Namn_Posit for PR_NAM_ID' AS `Violation`,
    CAST(json_object('PR_NAM_ID', CAST(c.`PR_NAM_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`PR_NAM_Föreställning_Namn_Annex` c
LEFT JOIN
    `attributes`.`PR_NAM_Föreställning_Namn_Posit` p
ON
    p.`PR_NAM_ID` = c.`PR_NAM_ID`
WHERE
    p.`PR_NAM_ID` IS NULL
GROUP BY
    c.`PR_NAM_ID`
;
-- PR_NAM_Föreställning_Namn integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_PR_NAM_Föreställning_Namn` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'PR_NAM_Föreställning_Namn' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'PR_NAM_Assertion', CAST(`PR_NAM_Assertion` AS VARCHAR),
        'PR_NAM_PR_ID', CAST(`PR_NAM_PR_ID` AS VARCHAR),
        'PR_NAM_PositedAt', CAST(`PR_NAM_PositedAt` AS VARCHAR),
        'PR_NAM_Positor', CAST(`PR_NAM_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`PR_NAM_Föreställning_Namn`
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
    'PR_NAM_Föreställning_Namn' AS `Construct`,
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
                `attributes`.`PR_NAM_Föreställning_Namn`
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
-- PR_LEN_Föreställning_Längd_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_PR_LEN_Föreställning_Längd_Posit` AS
SELECT
    'PR_LEN_Föreställning_Längd_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('PR_LEN_ID', CAST(d.`PR_LEN_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `PR_LEN_ID`,
        COUNT(*) OVER (PARTITION BY `PR_LEN_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `PR_LEN_ID` ORDER BY `PR_LEN_PR_ID`) AS `occurrence`
    FROM
        `attributes`.`PR_LEN_Föreställning_Längd_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'PR_LEN_Föreställning_Längd_Posit',
    'duplicate unique key',
    CAST(json_object(
        'PR_LEN_PR_ID', CAST(`PR_LEN_PR_ID` AS VARCHAR),
        'PR_LEN_ChangedAt', CAST(`PR_LEN_ChangedAt` AS VARCHAR),
        'PR_LEN_Föreställning_Längd', CAST(`PR_LEN_Föreställning_Längd` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`PR_LEN_Föreställning_Längd_Posit`
GROUP BY
    `PR_LEN_PR_ID`,
    `PR_LEN_ChangedAt`,
    `PR_LEN_Föreställning_Längd`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'PR_LEN_Föreställning_Längd_Posit',
    'no row in PR_Föreställning for PR_LEN_PR_ID',
    CAST(json_object('PR_LEN_PR_ID', CAST(c.`PR_LEN_PR_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`PR_LEN_Föreställning_Längd_Posit` c
LEFT JOIN
    `anchors`.`PR_Föreställning` p
ON
    p.`PR_ID` = c.`PR_LEN_PR_ID`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_LEN_PR_ID`
;
-- PR_LEN_Föreställning_Längd_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_PR_LEN_Föreställning_Längd_Annex` AS
SELECT
    'PR_LEN_Föreställning_Längd_Annex' AS `Construct`,
    'no row in PR_LEN_Föreställning_Längd_Posit for PR_LEN_ID' AS `Violation`,
    CAST(json_object('PR_LEN_ID', CAST(c.`PR_LEN_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`PR_LEN_Föreställning_Längd_Annex` c
LEFT JOIN
    `attributes`.`PR_LEN_Föreställning_Längd_Posit` p
ON
    p.`PR_LEN_ID` = c.`PR_LEN_ID`
WHERE
    p.`PR_LEN_ID` IS NULL
GROUP BY
    c.`PR_LEN_ID`
;
-- PR_LEN_Föreställning_Längd integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_PR_LEN_Föreställning_Längd` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'PR_LEN_Föreställning_Längd' AS `Construct`,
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
    `attributes`.`PR_LEN_Föreställning_Längd`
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
    'PR_LEN_Föreställning_Längd' AS `Construct`,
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
                `attributes`.`PR_LEN_Föreställning_Längd`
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
    'no row in AC_Skådespelare for AC_ID_partner',
    CAST(json_object('AC_ID_partner', CAST(c.`AC_ID_partner` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Posit` c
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
    'AC_partner_AC_with_ONG_currently_Posit',
    'no row in AC_Skådespelare for AC_ID_with',
    CAST(json_object('AC_ID_with', CAST(c.`AC_ID_with` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Posit` c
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
    'AC_partner_AC_with_ONG_currently_Posit',
    'no row in ONG_Pågående for ONG_ID_currently',
    CAST(json_object('ONG_ID_currently', CAST(c.`ONG_ID_currently` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Posit` c
LEFT JOIN
    `knots`.`ONG_Pågående` p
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
    'no row in AC_Skådespelare for AC_ID_subset',
    CAST(json_object('AC_ID_subset', CAST(c.`AC_ID_subset` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_subset_PN_of_Posit` c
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
-- EV_in_AC_rollsattes_Posit integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_EV_in_AC_rollsattes_Posit` AS
SELECT
    'EV_in_AC_rollsattes_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('EV_in_AC_rollsattes_ID', CAST(d.`EV_in_AC_rollsattes_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `EV_in_AC_rollsattes_ID`,
        COUNT(*) OVER (PARTITION BY `EV_in_AC_rollsattes_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `EV_in_AC_rollsattes_ID` ORDER BY `EV_ID_in`) AS `occurrence`
    FROM
        `ties`.`EV_in_AC_rollsattes_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'EV_in_AC_rollsattes_Posit',
    'duplicate unique key',
    CAST(json_object(
        'EV_ID_in', CAST(`EV_ID_in` AS VARCHAR),
        'AC_ID_rollsattes', CAST(`AC_ID_rollsattes` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`EV_in_AC_rollsattes_Posit`
GROUP BY
    `EV_ID_in`,
    `AC_ID_rollsattes`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'EV_in_AC_rollsattes_Posit',
    'no row in EV_Händelse for EV_ID_in',
    CAST(json_object('EV_ID_in', CAST(c.`EV_ID_in` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`EV_in_AC_rollsattes_Posit` c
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
    'EV_in_AC_rollsattes_Posit',
    'no row in AC_Skådespelare for AC_ID_rollsattes',
    CAST(json_object('AC_ID_rollsattes', CAST(c.`AC_ID_rollsattes` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`EV_in_AC_rollsattes_Posit` c
LEFT JOIN
    `anchors`.`AC_Skådespelare` p
ON
    p.`AC_ID` = c.`AC_ID_rollsattes`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_rollsattes`
;
-- EV_in_AC_rollsattes_Annex integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_EV_in_AC_rollsattes_Annex` AS
SELECT
    'EV_in_AC_rollsattes_Annex' AS `Construct`,
    'no row in EV_in_AC_rollsattes_Posit for EV_in_AC_rollsattes_ID' AS `Violation`,
    CAST(json_object('EV_in_AC_rollsattes_ID', CAST(c.`EV_in_AC_rollsattes_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`EV_in_AC_rollsattes_Annex` c
LEFT JOIN
    `ties`.`EV_in_AC_rollsattes_Posit` p
ON
    p.`EV_in_AC_rollsattes_ID` = c.`EV_in_AC_rollsattes_ID`
WHERE
    p.`EV_in_AC_rollsattes_ID` IS NULL
GROUP BY
    c.`EV_in_AC_rollsattes_ID`
;
-- EV_in_AC_rollsattes integrity ---------------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `ties`.`ic_EV_in_AC_rollsattes` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'EV_in_AC_rollsattes' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'EV_in_AC_rollsattes_Assertion', CAST(`EV_in_AC_rollsattes_Assertion` AS VARCHAR),
        'EV_ID_in', CAST(`EV_ID_in` AS VARCHAR),
        'AC_ID_rollsattes', CAST(`AC_ID_rollsattes` AS VARCHAR),
        'EV_in_AC_rollsattes_PositedAt', CAST(`EV_in_AC_rollsattes_PositedAt` AS VARCHAR),
        'EV_in_AC_rollsattes_Positor', CAST(`EV_in_AC_rollsattes_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`EV_in_AC_rollsattes`
GROUP BY
    `EV_in_AC_rollsattes_Assertion`,
    `EV_ID_in`,
    `AC_ID_rollsattes`,
    `EV_in_AC_rollsattes_PositedAt`,
    `EV_in_AC_rollsattes_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same identifiers (all the roles, if there are none) and changing time: a posit
-- is asserted from its annex row until the next annex row of its own, so what is asserted at a positing time is the
-- running sum of the changes up to it
SELECT
    'EV_in_AC_rollsattes' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'EV_in_AC_rollsattes_Positor', CAST(s.`EV_in_AC_rollsattes_Positor` AS VARCHAR),
        'EV_ID_in', CAST(s.`EV_ID_in` AS VARCHAR),
        'AC_ID_rollsattes', CAST(s.`AC_ID_rollsattes` AS VARCHAR),
        'EV_in_AC_rollsattes_PositedAt', CAST(s.`EV_in_AC_rollsattes_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`EV_in_AC_rollsattes_Positor`,
        c.`EV_ID_in`,
        c.`AC_ID_rollsattes`,
        c.`EV_in_AC_rollsattes_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`EV_in_AC_rollsattes_Positor`,
                c.`EV_ID_in`,
                c.`AC_ID_rollsattes`
            ORDER BY
                c.`EV_in_AC_rollsattes_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`EV_in_AC_rollsattes_Positor`,
                c.`EV_ID_in`,
                c.`AC_ID_rollsattes`
            ORDER BY
                c.`EV_in_AC_rollsattes_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`EV_in_AC_rollsattes_Positor`,
            a.`EV_ID_in`,
            a.`AC_ID_rollsattes`,
            a.`EV_in_AC_rollsattes_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`EV_in_AC_rollsattes_ID`, a.`EV_in_AC_rollsattes_Positor` ORDER BY a.`EV_in_AC_rollsattes_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`EV_in_AC_rollsattes_ID`, a.`EV_in_AC_rollsattes_Positor` ORDER BY a.`EV_in_AC_rollsattes_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `EV_in_AC_rollsattes_ID`,
                `EV_in_AC_rollsattes_Positor`,
                `EV_ID_in`,
                `AC_ID_rollsattes`,
                `EV_in_AC_rollsattes_PositedAt`,
                IF(`EV_in_AC_rollsattes_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `EV_in_AC_rollsattes_Assertion`
                    WHEN '+' THEN `EV_in_AC_rollsattes_Reliability`
                    WHEN '-' THEN 1 + `EV_in_AC_rollsattes_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `ties`.`EV_in_AC_rollsattes`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`EV_in_AC_rollsattes_Positor`,
    s.`EV_ID_in`,
    s.`AC_ID_rollsattes`,
    s.`EV_in_AC_rollsattes_PositedAt`,
    s.`asserted`
;
-- AC_deltar_PR_in_RAT_fick_Posit integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_deltar_PR_in_RAT_fick_Posit` AS
SELECT
    'AC_deltar_PR_in_RAT_fick_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('AC_deltar_PR_in_RAT_fick_ID', CAST(d.`AC_deltar_PR_in_RAT_fick_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `AC_deltar_PR_in_RAT_fick_ID`,
        COUNT(*) OVER (PARTITION BY `AC_deltar_PR_in_RAT_fick_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `AC_deltar_PR_in_RAT_fick_ID` ORDER BY `AC_ID_deltar`) AS `occurrence`
    FROM
        `ties`.`AC_deltar_PR_in_RAT_fick_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'AC_deltar_PR_in_RAT_fick_Posit',
    'duplicate unique key',
    CAST(json_object(
        'AC_ID_deltar', CAST(`AC_ID_deltar` AS VARCHAR),
        'PR_ID_in', CAST(`PR_ID_in` AS VARCHAR),
        'RAT_ID_fick', CAST(`RAT_ID_fick` AS VARCHAR),
        'AC_deltar_PR_in_RAT_fick_ChangedAt', CAST(`AC_deltar_PR_in_RAT_fick_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick_Posit`
GROUP BY
    `AC_ID_deltar`,
    `PR_ID_in`,
    `RAT_ID_fick`,
    `AC_deltar_PR_in_RAT_fick_ChangedAt`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_deltar_PR_in_RAT_fick_Posit',
    'no row in AC_Skådespelare for AC_ID_deltar',
    CAST(json_object('AC_ID_deltar', CAST(c.`AC_ID_deltar` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick_Posit` c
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
    'AC_deltar_PR_in_RAT_fick_Posit',
    'no row in PR_Föreställning for PR_ID_in',
    CAST(json_object('PR_ID_in', CAST(c.`PR_ID_in` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick_Posit` c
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
    'AC_deltar_PR_in_RAT_fick_Posit',
    'no row in RAT_Betyg for RAT_ID_fick',
    CAST(json_object('RAT_ID_fick', CAST(c.`RAT_ID_fick` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick_Posit` c
LEFT JOIN
    `knots`.`RAT_Betyg` p
ON
    p.`RAT_ID` = c.`RAT_ID_fick`
WHERE
    p.`RAT_ID` IS NULL
GROUP BY
    c.`RAT_ID_fick`
;
-- AC_deltar_PR_in_RAT_fick_Annex integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_deltar_PR_in_RAT_fick_Annex` AS
SELECT
    'AC_deltar_PR_in_RAT_fick_Annex' AS `Construct`,
    'no row in AC_deltar_PR_in_RAT_fick_Posit for AC_deltar_PR_in_RAT_fick_ID' AS `Violation`,
    CAST(json_object('AC_deltar_PR_in_RAT_fick_ID', CAST(c.`AC_deltar_PR_in_RAT_fick_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick_Annex` c
LEFT JOIN
    `ties`.`AC_deltar_PR_in_RAT_fick_Posit` p
ON
    p.`AC_deltar_PR_in_RAT_fick_ID` = c.`AC_deltar_PR_in_RAT_fick_ID`
WHERE
    p.`AC_deltar_PR_in_RAT_fick_ID` IS NULL
GROUP BY
    c.`AC_deltar_PR_in_RAT_fick_ID`
;
-- AC_deltar_PR_in_RAT_fick integrity ---------------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `ties`.`ic_AC_deltar_PR_in_RAT_fick` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'AC_deltar_PR_in_RAT_fick' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'AC_deltar_PR_in_RAT_fick_Assertion', CAST(`AC_deltar_PR_in_RAT_fick_Assertion` AS VARCHAR),
        'AC_ID_deltar', CAST(`AC_ID_deltar` AS VARCHAR),
        'PR_ID_in', CAST(`PR_ID_in` AS VARCHAR),
        'AC_deltar_PR_in_RAT_fick_ChangedAt', CAST(`AC_deltar_PR_in_RAT_fick_ChangedAt` AS VARCHAR),
        'AC_deltar_PR_in_RAT_fick_PositedAt', CAST(`AC_deltar_PR_in_RAT_fick_PositedAt` AS VARCHAR),
        'AC_deltar_PR_in_RAT_fick_Positor', CAST(`AC_deltar_PR_in_RAT_fick_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick`
GROUP BY
    `AC_deltar_PR_in_RAT_fick_Assertion`,
    `AC_ID_deltar`,
    `PR_ID_in`,
    `AC_deltar_PR_in_RAT_fick_ChangedAt`,
    `AC_deltar_PR_in_RAT_fick_PositedAt`,
    `AC_deltar_PR_in_RAT_fick_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same identifiers (all the roles, if there are none) and changing time: a posit
-- is asserted from its annex row until the next annex row of its own, so what is asserted at a positing time is the
-- running sum of the changes up to it
SELECT
    'AC_deltar_PR_in_RAT_fick' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'AC_deltar_PR_in_RAT_fick_Positor', CAST(s.`AC_deltar_PR_in_RAT_fick_Positor` AS VARCHAR),
        'AC_ID_deltar', CAST(s.`AC_ID_deltar` AS VARCHAR),
        'PR_ID_in', CAST(s.`PR_ID_in` AS VARCHAR),
        'AC_deltar_PR_in_RAT_fick_ChangedAt', CAST(s.`AC_deltar_PR_in_RAT_fick_ChangedAt` AS VARCHAR),
        'AC_deltar_PR_in_RAT_fick_PositedAt', CAST(s.`AC_deltar_PR_in_RAT_fick_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`AC_deltar_PR_in_RAT_fick_Positor`,
        c.`AC_ID_deltar`,
        c.`PR_ID_in`,
        c.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
        c.`AC_deltar_PR_in_RAT_fick_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`AC_deltar_PR_in_RAT_fick_Positor`,
                c.`AC_ID_deltar`,
                c.`PR_ID_in`,
                c.`AC_deltar_PR_in_RAT_fick_ChangedAt`
            ORDER BY
                c.`AC_deltar_PR_in_RAT_fick_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`AC_deltar_PR_in_RAT_fick_Positor`,
                c.`AC_ID_deltar`,
                c.`PR_ID_in`,
                c.`AC_deltar_PR_in_RAT_fick_ChangedAt`
            ORDER BY
                c.`AC_deltar_PR_in_RAT_fick_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`AC_deltar_PR_in_RAT_fick_Positor`,
            a.`AC_ID_deltar`,
            a.`PR_ID_in`,
            a.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
            a.`AC_deltar_PR_in_RAT_fick_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`AC_deltar_PR_in_RAT_fick_ID`, a.`AC_deltar_PR_in_RAT_fick_Positor` ORDER BY a.`AC_deltar_PR_in_RAT_fick_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`AC_deltar_PR_in_RAT_fick_ID`, a.`AC_deltar_PR_in_RAT_fick_Positor` ORDER BY a.`AC_deltar_PR_in_RAT_fick_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `AC_deltar_PR_in_RAT_fick_ID`,
                `AC_deltar_PR_in_RAT_fick_Positor`,
                `AC_ID_deltar`,
                `PR_ID_in`,
                `AC_deltar_PR_in_RAT_fick_ChangedAt`,
                `AC_deltar_PR_in_RAT_fick_PositedAt`,
                IF(`AC_deltar_PR_in_RAT_fick_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `AC_deltar_PR_in_RAT_fick_Assertion`
                    WHEN '+' THEN `AC_deltar_PR_in_RAT_fick_Reliability`
                    WHEN '-' THEN 1 + `AC_deltar_PR_in_RAT_fick_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `ties`.`AC_deltar_PR_in_RAT_fick`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`AC_deltar_PR_in_RAT_fick_Positor`,
    s.`AC_ID_deltar`,
    s.`PR_ID_in`,
    s.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    s.`AC_deltar_PR_in_RAT_fick_PositedAt`,
    s.`asserted`
;
-- ST_at_PR_spelas_Posit integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_ST_at_PR_spelas_Posit` AS
SELECT
    'ST_at_PR_spelas_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('ST_at_PR_spelas_ID', CAST(d.`ST_at_PR_spelas_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `ST_at_PR_spelas_ID`,
        COUNT(*) OVER (PARTITION BY `ST_at_PR_spelas_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ST_at_PR_spelas_ID` ORDER BY `ST_ID_at`) AS `occurrence`
    FROM
        `ties`.`ST_at_PR_spelas_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'ST_at_PR_spelas_Posit',
    'duplicate unique key',
    CAST(json_object(
        'ST_ID_at', CAST(`ST_ID_at` AS VARCHAR),
        'PR_ID_spelas', CAST(`PR_ID_spelas` AS VARCHAR),
        'ST_at_PR_spelas_ChangedAt', CAST(`ST_at_PR_spelas_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`ST_at_PR_spelas_Posit`
GROUP BY
    `ST_ID_at`,
    `PR_ID_spelas`,
    `ST_at_PR_spelas_ChangedAt`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'ST_at_PR_spelas_Posit',
    'no row in ST_Scen for ST_ID_at',
    CAST(json_object('ST_ID_at', CAST(c.`ST_ID_at` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`ST_at_PR_spelas_Posit` c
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
    'ST_at_PR_spelas_Posit',
    'no row in PR_Föreställning for PR_ID_spelas',
    CAST(json_object('PR_ID_spelas', CAST(c.`PR_ID_spelas` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`ST_at_PR_spelas_Posit` c
LEFT JOIN
    `anchors`.`PR_Föreställning` p
ON
    p.`PR_ID` = c.`PR_ID_spelas`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_ID_spelas`
;
-- ST_at_PR_spelas_Annex integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_ST_at_PR_spelas_Annex` AS
SELECT
    'ST_at_PR_spelas_Annex' AS `Construct`,
    'no row in ST_at_PR_spelas_Posit for ST_at_PR_spelas_ID' AS `Violation`,
    CAST(json_object('ST_at_PR_spelas_ID', CAST(c.`ST_at_PR_spelas_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`ST_at_PR_spelas_Annex` c
LEFT JOIN
    `ties`.`ST_at_PR_spelas_Posit` p
ON
    p.`ST_at_PR_spelas_ID` = c.`ST_at_PR_spelas_ID`
WHERE
    p.`ST_at_PR_spelas_ID` IS NULL
GROUP BY
    c.`ST_at_PR_spelas_ID`
;
-- ST_at_PR_spelas integrity ---------------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `ties`.`ic_ST_at_PR_spelas` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'ST_at_PR_spelas' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'ST_at_PR_spelas_Assertion', CAST(`ST_at_PR_spelas_Assertion` AS VARCHAR),
        'ST_ID_at', CAST(`ST_ID_at` AS VARCHAR),
        'PR_ID_spelas', CAST(`PR_ID_spelas` AS VARCHAR),
        'ST_at_PR_spelas_ChangedAt', CAST(`ST_at_PR_spelas_ChangedAt` AS VARCHAR),
        'ST_at_PR_spelas_PositedAt', CAST(`ST_at_PR_spelas_PositedAt` AS VARCHAR),
        'ST_at_PR_spelas_Positor', CAST(`ST_at_PR_spelas_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`ST_at_PR_spelas`
GROUP BY
    `ST_at_PR_spelas_Assertion`,
    `ST_ID_at`,
    `PR_ID_spelas`,
    `ST_at_PR_spelas_ChangedAt`,
    `ST_at_PR_spelas_PositedAt`,
    `ST_at_PR_spelas_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same identifiers (all the roles, if there are none) and changing time: a posit
-- is asserted from its annex row until the next annex row of its own, so what is asserted at a positing time is the
-- running sum of the changes up to it
SELECT
    'ST_at_PR_spelas' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'ST_at_PR_spelas_Positor', CAST(s.`ST_at_PR_spelas_Positor` AS VARCHAR),
        'ST_ID_at', CAST(s.`ST_ID_at` AS VARCHAR),
        'PR_ID_spelas', CAST(s.`PR_ID_spelas` AS VARCHAR),
        'ST_at_PR_spelas_ChangedAt', CAST(s.`ST_at_PR_spelas_ChangedAt` AS VARCHAR),
        'ST_at_PR_spelas_PositedAt', CAST(s.`ST_at_PR_spelas_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`ST_at_PR_spelas_Positor`,
        c.`ST_ID_at`,
        c.`PR_ID_spelas`,
        c.`ST_at_PR_spelas_ChangedAt`,
        c.`ST_at_PR_spelas_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`ST_at_PR_spelas_Positor`,
                c.`ST_ID_at`,
                c.`PR_ID_spelas`,
                c.`ST_at_PR_spelas_ChangedAt`
            ORDER BY
                c.`ST_at_PR_spelas_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`ST_at_PR_spelas_Positor`,
                c.`ST_ID_at`,
                c.`PR_ID_spelas`,
                c.`ST_at_PR_spelas_ChangedAt`
            ORDER BY
                c.`ST_at_PR_spelas_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`ST_at_PR_spelas_Positor`,
            a.`ST_ID_at`,
            a.`PR_ID_spelas`,
            a.`ST_at_PR_spelas_ChangedAt`,
            a.`ST_at_PR_spelas_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`ST_at_PR_spelas_ID`, a.`ST_at_PR_spelas_Positor` ORDER BY a.`ST_at_PR_spelas_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`ST_at_PR_spelas_ID`, a.`ST_at_PR_spelas_Positor` ORDER BY a.`ST_at_PR_spelas_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `ST_at_PR_spelas_ID`,
                `ST_at_PR_spelas_Positor`,
                `ST_ID_at`,
                `PR_ID_spelas`,
                `ST_at_PR_spelas_ChangedAt`,
                `ST_at_PR_spelas_PositedAt`,
                IF(`ST_at_PR_spelas_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `ST_at_PR_spelas_Assertion`
                    WHEN '+' THEN `ST_at_PR_spelas_Reliability`
                    WHEN '-' THEN 1 + `ST_at_PR_spelas_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `ties`.`ST_at_PR_spelas`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`ST_at_PR_spelas_Positor`,
    s.`ST_ID_at`,
    s.`PR_ID_spelas`,
    s.`ST_at_PR_spelas_ChangedAt`,
    s.`ST_at_PR_spelas_PositedAt`,
    s.`asserted`
;
-- AC_förälder_AC_barn_PAT_har_Posit integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_förälder_AC_barn_PAT_har_Posit` AS
SELECT
    'AC_förälder_AC_barn_PAT_har_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('AC_förälder_AC_barn_PAT_har_ID', CAST(d.`AC_förälder_AC_barn_PAT_har_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `AC_förälder_AC_barn_PAT_har_ID`,
        COUNT(*) OVER (PARTITION BY `AC_förälder_AC_barn_PAT_har_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `AC_förälder_AC_barn_PAT_har_ID` ORDER BY `AC_ID_förälder`) AS `occurrence`
    FROM
        `ties`.`AC_förälder_AC_barn_PAT_har_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'AC_förälder_AC_barn_PAT_har_Posit',
    'duplicate unique key',
    CAST(json_object(
        'AC_ID_förälder', CAST(`AC_ID_förälder` AS VARCHAR),
        'AC_ID_barn', CAST(`AC_ID_barn` AS VARCHAR),
        'PAT_ID_har', CAST(`PAT_ID_har` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_förälder_AC_barn_PAT_har_Posit`
GROUP BY
    `AC_ID_förälder`,
    `AC_ID_barn`,
    `PAT_ID_har`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_förälder_AC_barn_PAT_har_Posit',
    'no row in AC_Skådespelare for AC_ID_förälder',
    CAST(json_object('AC_ID_förälder', CAST(c.`AC_ID_förälder` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_förälder_AC_barn_PAT_har_Posit` c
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
    'AC_förälder_AC_barn_PAT_har_Posit',
    'no row in AC_Skådespelare for AC_ID_barn',
    CAST(json_object('AC_ID_barn', CAST(c.`AC_ID_barn` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_förälder_AC_barn_PAT_har_Posit` c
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
    'AC_förälder_AC_barn_PAT_har_Posit',
    'no row in PAT_Föräldratyp for PAT_ID_har',
    CAST(json_object('PAT_ID_har', CAST(c.`PAT_ID_har` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_förälder_AC_barn_PAT_har_Posit` c
LEFT JOIN
    `knots`.`PAT_Föräldratyp` p
ON
    p.`PAT_ID` = c.`PAT_ID_har`
WHERE
    p.`PAT_ID` IS NULL
GROUP BY
    c.`PAT_ID_har`
;
-- AC_förälder_AC_barn_PAT_har_Annex integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_förälder_AC_barn_PAT_har_Annex` AS
SELECT
    'AC_förälder_AC_barn_PAT_har_Annex' AS `Construct`,
    'no row in AC_förälder_AC_barn_PAT_har_Posit for AC_förälder_AC_barn_PAT_har_ID' AS `Violation`,
    CAST(json_object('AC_förälder_AC_barn_PAT_har_ID', CAST(c.`AC_förälder_AC_barn_PAT_har_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_förälder_AC_barn_PAT_har_Annex` c
LEFT JOIN
    `ties`.`AC_förälder_AC_barn_PAT_har_Posit` p
ON
    p.`AC_förälder_AC_barn_PAT_har_ID` = c.`AC_förälder_AC_barn_PAT_har_ID`
WHERE
    p.`AC_förälder_AC_barn_PAT_har_ID` IS NULL
GROUP BY
    c.`AC_förälder_AC_barn_PAT_har_ID`
;
-- AC_förälder_AC_barn_PAT_har integrity ---------------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `ties`.`ic_AC_förälder_AC_barn_PAT_har` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'AC_förälder_AC_barn_PAT_har' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'AC_förälder_AC_barn_PAT_har_Assertion', CAST(`AC_förälder_AC_barn_PAT_har_Assertion` AS VARCHAR),
        'AC_ID_förälder', CAST(`AC_ID_förälder` AS VARCHAR),
        'AC_ID_barn', CAST(`AC_ID_barn` AS VARCHAR),
        'PAT_ID_har', CAST(`PAT_ID_har` AS VARCHAR),
        'AC_förälder_AC_barn_PAT_har_PositedAt', CAST(`AC_förälder_AC_barn_PAT_har_PositedAt` AS VARCHAR),
        'AC_förälder_AC_barn_PAT_har_Positor', CAST(`AC_förälder_AC_barn_PAT_har_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_förälder_AC_barn_PAT_har`
GROUP BY
    `AC_förälder_AC_barn_PAT_har_Assertion`,
    `AC_ID_förälder`,
    `AC_ID_barn`,
    `PAT_ID_har`,
    `AC_förälder_AC_barn_PAT_har_PositedAt`,
    `AC_förälder_AC_barn_PAT_har_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same identifiers (all the roles, if there are none) and changing time: a posit
-- is asserted from its annex row until the next annex row of its own, so what is asserted at a positing time is the
-- running sum of the changes up to it
SELECT
    'AC_förälder_AC_barn_PAT_har' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'AC_förälder_AC_barn_PAT_har_Positor', CAST(s.`AC_förälder_AC_barn_PAT_har_Positor` AS VARCHAR),
        'AC_ID_förälder', CAST(s.`AC_ID_förälder` AS VARCHAR),
        'AC_ID_barn', CAST(s.`AC_ID_barn` AS VARCHAR),
        'PAT_ID_har', CAST(s.`PAT_ID_har` AS VARCHAR),
        'AC_förälder_AC_barn_PAT_har_PositedAt', CAST(s.`AC_förälder_AC_barn_PAT_har_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`AC_förälder_AC_barn_PAT_har_Positor`,
        c.`AC_ID_förälder`,
        c.`AC_ID_barn`,
        c.`PAT_ID_har`,
        c.`AC_förälder_AC_barn_PAT_har_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`AC_förälder_AC_barn_PAT_har_Positor`,
                c.`AC_ID_förälder`,
                c.`AC_ID_barn`,
                c.`PAT_ID_har`
            ORDER BY
                c.`AC_förälder_AC_barn_PAT_har_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`AC_förälder_AC_barn_PAT_har_Positor`,
                c.`AC_ID_förälder`,
                c.`AC_ID_barn`,
                c.`PAT_ID_har`
            ORDER BY
                c.`AC_förälder_AC_barn_PAT_har_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`AC_förälder_AC_barn_PAT_har_Positor`,
            a.`AC_ID_förälder`,
            a.`AC_ID_barn`,
            a.`PAT_ID_har`,
            a.`AC_förälder_AC_barn_PAT_har_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`AC_förälder_AC_barn_PAT_har_ID`, a.`AC_förälder_AC_barn_PAT_har_Positor` ORDER BY a.`AC_förälder_AC_barn_PAT_har_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`AC_förälder_AC_barn_PAT_har_ID`, a.`AC_förälder_AC_barn_PAT_har_Positor` ORDER BY a.`AC_förälder_AC_barn_PAT_har_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `AC_förälder_AC_barn_PAT_har_ID`,
                `AC_förälder_AC_barn_PAT_har_Positor`,
                `AC_ID_förälder`,
                `AC_ID_barn`,
                `PAT_ID_har`,
                `AC_förälder_AC_barn_PAT_har_PositedAt`,
                IF(`AC_förälder_AC_barn_PAT_har_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `AC_förälder_AC_barn_PAT_har_Assertion`
                    WHEN '+' THEN `AC_förälder_AC_barn_PAT_har_Reliability`
                    WHEN '-' THEN 1 + `AC_förälder_AC_barn_PAT_har_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `ties`.`AC_förälder_AC_barn_PAT_har`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`AC_förälder_AC_barn_PAT_har_Positor`,
    s.`AC_ID_förälder`,
    s.`AC_ID_barn`,
    s.`PAT_ID_har`,
    s.`AC_förälder_AC_barn_PAT_har_PositedAt`,
    s.`asserted`
;
-- PR_innehåll_ST_plats_EV_of_Posit integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_PR_innehåll_ST_plats_EV_of_Posit` AS
SELECT
    'PR_innehåll_ST_plats_EV_of_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('PR_innehåll_ST_plats_EV_of_ID', CAST(d.`PR_innehåll_ST_plats_EV_of_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `PR_innehåll_ST_plats_EV_of_ID`,
        COUNT(*) OVER (PARTITION BY `PR_innehåll_ST_plats_EV_of_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `PR_innehåll_ST_plats_EV_of_ID` ORDER BY `PR_ID_innehåll`) AS `occurrence`
    FROM
        `ties`.`PR_innehåll_ST_plats_EV_of_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'PR_innehåll_ST_plats_EV_of_Posit',
    'duplicate unique key',
    CAST(json_object(
        'PR_ID_innehåll', CAST(`PR_ID_innehåll` AS VARCHAR),
        'ST_ID_plats', CAST(`ST_ID_plats` AS VARCHAR),
        'EV_ID_of', CAST(`EV_ID_of` AS VARCHAR),
        'PR_innehåll_ST_plats_EV_of_ChangedAt', CAST(`PR_innehåll_ST_plats_EV_of_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of_Posit`
GROUP BY
    `PR_ID_innehåll`,
    `ST_ID_plats`,
    `EV_ID_of`,
    `PR_innehåll_ST_plats_EV_of_ChangedAt`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'PR_innehåll_ST_plats_EV_of_Posit',
    'duplicate unique key (PR_innehåll)',
    CAST(json_object(
        'PR_ID_innehåll', CAST(`PR_ID_innehåll` AS VARCHAR),
        'PR_innehåll_ST_plats_EV_of_ChangedAt', CAST(`PR_innehåll_ST_plats_EV_of_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of_Posit`
GROUP BY
    `PR_ID_innehåll`,
    `PR_innehåll_ST_plats_EV_of_ChangedAt`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'PR_innehåll_ST_plats_EV_of_Posit',
    'duplicate unique key (ST_plats)',
    CAST(json_object(
        'ST_ID_plats', CAST(`ST_ID_plats` AS VARCHAR),
        'PR_innehåll_ST_plats_EV_of_ChangedAt', CAST(`PR_innehåll_ST_plats_EV_of_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of_Posit`
GROUP BY
    `ST_ID_plats`,
    `PR_innehåll_ST_plats_EV_of_ChangedAt`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'PR_innehåll_ST_plats_EV_of_Posit',
    'no row in PR_Föreställning for PR_ID_innehåll',
    CAST(json_object('PR_ID_innehåll', CAST(c.`PR_ID_innehåll` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of_Posit` c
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
    'PR_innehåll_ST_plats_EV_of_Posit',
    'no row in ST_Scen for ST_ID_plats',
    CAST(json_object('ST_ID_plats', CAST(c.`ST_ID_plats` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of_Posit` c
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
    'PR_innehåll_ST_plats_EV_of_Posit',
    'no row in EV_Händelse for EV_ID_of',
    CAST(json_object('EV_ID_of', CAST(c.`EV_ID_of` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of_Posit` c
LEFT JOIN
    `nexuses`.`EV_Händelse` p
ON
    p.`EV_ID` = c.`EV_ID_of`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_ID_of`
;
-- PR_innehåll_ST_plats_EV_of_Annex integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_PR_innehåll_ST_plats_EV_of_Annex` AS
SELECT
    'PR_innehåll_ST_plats_EV_of_Annex' AS `Construct`,
    'no row in PR_innehåll_ST_plats_EV_of_Posit for PR_innehåll_ST_plats_EV_of_ID' AS `Violation`,
    CAST(json_object('PR_innehåll_ST_plats_EV_of_ID', CAST(c.`PR_innehåll_ST_plats_EV_of_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of_Annex` c
LEFT JOIN
    `ties`.`PR_innehåll_ST_plats_EV_of_Posit` p
ON
    p.`PR_innehåll_ST_plats_EV_of_ID` = c.`PR_innehåll_ST_plats_EV_of_ID`
WHERE
    p.`PR_innehåll_ST_plats_EV_of_ID` IS NULL
GROUP BY
    c.`PR_innehåll_ST_plats_EV_of_ID`
;
-- PR_innehåll_ST_plats_EV_of integrity ---------------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `ties`.`ic_PR_innehåll_ST_plats_EV_of` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'PR_innehåll_ST_plats_EV_of' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'PR_innehåll_ST_plats_EV_of_Assertion', CAST(`PR_innehåll_ST_plats_EV_of_Assertion` AS VARCHAR),
        'PR_ID_innehåll', CAST(`PR_ID_innehåll` AS VARCHAR),
        'ST_ID_plats', CAST(`ST_ID_plats` AS VARCHAR),
        'EV_ID_of', CAST(`EV_ID_of` AS VARCHAR),
        'PR_innehåll_ST_plats_EV_of_ChangedAt', CAST(`PR_innehåll_ST_plats_EV_of_ChangedAt` AS VARCHAR),
        'PR_innehåll_ST_plats_EV_of_PositedAt', CAST(`PR_innehåll_ST_plats_EV_of_PositedAt` AS VARCHAR),
        'PR_innehåll_ST_plats_EV_of_Positor', CAST(`PR_innehåll_ST_plats_EV_of_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of`
GROUP BY
    `PR_innehåll_ST_plats_EV_of_Assertion`,
    `PR_ID_innehåll`,
    `ST_ID_plats`,
    `EV_ID_of`,
    `PR_innehåll_ST_plats_EV_of_ChangedAt`,
    `PR_innehåll_ST_plats_EV_of_PositedAt`,
    `PR_innehåll_ST_plats_EV_of_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same identifiers (all the roles, if there are none) and changing time: a posit
-- is asserted from its annex row until the next annex row of its own, so what is asserted at a positing time is the
-- running sum of the changes up to it
SELECT
    'PR_innehåll_ST_plats_EV_of' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'PR_innehåll_ST_plats_EV_of_Positor', CAST(s.`PR_innehåll_ST_plats_EV_of_Positor` AS VARCHAR),
        'PR_ID_innehåll', CAST(s.`PR_ID_innehåll` AS VARCHAR),
        'ST_ID_plats', CAST(s.`ST_ID_plats` AS VARCHAR),
        'EV_ID_of', CAST(s.`EV_ID_of` AS VARCHAR),
        'PR_innehåll_ST_plats_EV_of_ChangedAt', CAST(s.`PR_innehåll_ST_plats_EV_of_ChangedAt` AS VARCHAR),
        'PR_innehåll_ST_plats_EV_of_PositedAt', CAST(s.`PR_innehåll_ST_plats_EV_of_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`PR_innehåll_ST_plats_EV_of_Positor`,
        c.`PR_ID_innehåll`,
        c.`ST_ID_plats`,
        c.`EV_ID_of`,
        c.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
        c.`PR_innehåll_ST_plats_EV_of_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`PR_innehåll_ST_plats_EV_of_Positor`,
                c.`PR_ID_innehåll`,
                c.`ST_ID_plats`,
                c.`EV_ID_of`,
                c.`PR_innehåll_ST_plats_EV_of_ChangedAt`
            ORDER BY
                c.`PR_innehåll_ST_plats_EV_of_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`PR_innehåll_ST_plats_EV_of_Positor`,
                c.`PR_ID_innehåll`,
                c.`ST_ID_plats`,
                c.`EV_ID_of`,
                c.`PR_innehåll_ST_plats_EV_of_ChangedAt`
            ORDER BY
                c.`PR_innehåll_ST_plats_EV_of_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`PR_innehåll_ST_plats_EV_of_Positor`,
            a.`PR_ID_innehåll`,
            a.`ST_ID_plats`,
            a.`EV_ID_of`,
            a.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
            a.`PR_innehåll_ST_plats_EV_of_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`PR_innehåll_ST_plats_EV_of_ID`, a.`PR_innehåll_ST_plats_EV_of_Positor` ORDER BY a.`PR_innehåll_ST_plats_EV_of_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`PR_innehåll_ST_plats_EV_of_ID`, a.`PR_innehåll_ST_plats_EV_of_Positor` ORDER BY a.`PR_innehåll_ST_plats_EV_of_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `PR_innehåll_ST_plats_EV_of_ID`,
                `PR_innehåll_ST_plats_EV_of_Positor`,
                `PR_ID_innehåll`,
                `ST_ID_plats`,
                `EV_ID_of`,
                `PR_innehåll_ST_plats_EV_of_ChangedAt`,
                `PR_innehåll_ST_plats_EV_of_PositedAt`,
                IF(`PR_innehåll_ST_plats_EV_of_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `PR_innehåll_ST_plats_EV_of_Assertion`
                    WHEN '+' THEN `PR_innehåll_ST_plats_EV_of_Reliability`
                    WHEN '-' THEN 1 + `PR_innehåll_ST_plats_EV_of_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `ties`.`PR_innehåll_ST_plats_EV_of`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`PR_innehåll_ST_plats_EV_of_Positor`,
    s.`PR_ID_innehåll`,
    s.`ST_ID_plats`,
    s.`EV_ID_of`,
    s.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    s.`PR_innehåll_ST_plats_EV_of_PositedAt`,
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
UNION ALL SELECT * FROM `knots`.`ic_PAT_Föräldratyp`
UNION ALL SELECT * FROM `knots`.`ic_GEN_Kön`
UNION ALL SELECT * FROM `knots`.`ic_PLV_Yrkesnivå`
UNION ALL SELECT * FROM `knots`.`ic_UTL_Utnyttjande`
UNION ALL SELECT * FROM `knots`.`ic_ONG_Pågående`
UNION ALL SELECT * FROM `knots`.`ic_RAT_Betyg`
UNION ALL SELECT * FROM `knots`.`ic_ETY_Händelsetyp`
UNION ALL SELECT * FROM `nexuses`.`ic_EV_Händelse`
UNION ALL SELECT * FROM `attributes`.`ic_EV_DAT_Händelse_Datum_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_EV_DAT_Händelse_Datum_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_EV_DAT_Händelse_Datum`
UNION ALL SELECT * FROM `attributes`.`ic_EV_AUD_Händelse_Publik_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_EV_AUD_Händelse_Publik_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_EV_AUD_Händelse_Publik`
UNION ALL SELECT * FROM `attributes`.`ic_EV_REV_Händelse_Intäkt_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_EV_REV_Händelse_Intäkt_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_EV_REV_Händelse_Intäkt`
UNION ALL SELECT * FROM `attributes`.`ic_EV_STA_Händelse_Status_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_EV_STA_Händelse_Status_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_EV_STA_Händelse_Status`
UNION ALL SELECT * FROM `attributes`.`ic_EV_UTL_Händelse_Utnyttjande_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_EV_UTL_Händelse_Utnyttjande_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_EV_UTL_Händelse_Utnyttjande`
UNION ALL SELECT * FROM `attributes`.`ic_EV_LVL_Händelse_Level_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_EV_LVL_Händelse_Level_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_EV_LVL_Händelse_Level`
UNION ALL SELECT * FROM `attributes`.`ic_ST_NAM_Scen_Namn_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_ST_NAM_Scen_Namn_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_ST_NAM_Scen_Namn`
UNION ALL SELECT * FROM `attributes`.`ic_ST_LOC_Scen_Plats_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_ST_LOC_Scen_Plats_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_ST_LOC_Scen_Plats`
UNION ALL SELECT * FROM `attributes`.`ic_ST_AVG_Scen_Medel_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_ST_AVG_Scen_Medel_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_ST_AVG_Scen_Medel`
UNION ALL SELECT * FROM `attributes`.`ic_ST_MIN_Scen_Minimum_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_ST_MIN_Scen_Minimum_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_ST_MIN_Scen_Minimum`
UNION ALL SELECT * FROM `attributes`.`ic_AC_NAM_Skådespelare_Namn_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_AC_NAM_Skådespelare_Namn_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_AC_NAM_Skådespelare_Namn`
UNION ALL SELECT * FROM `attributes`.`ic_AC_GEN_Skådespelare_Kön_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_AC_GEN_Skådespelare_Kön_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_AC_GEN_Skådespelare_Kön`
UNION ALL SELECT * FROM `attributes`.`ic_AC_PLV_Skådespelare_Yrkesnivå_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_AC_PLV_Skådespelare_Yrkesnivå_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_AC_PLV_Skådespelare_Yrkesnivå`
UNION ALL SELECT * FROM `attributes`.`ic_PR_NAM_Föreställning_Namn_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_PR_NAM_Föreställning_Namn_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_PR_NAM_Föreställning_Namn`
UNION ALL SELECT * FROM `attributes`.`ic_PR_LEN_Föreställning_Längd_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_PR_LEN_Föreställning_Längd_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_PR_LEN_Föreställning_Längd`
UNION ALL SELECT * FROM `ties`.`ic_AC_partner_AC_with_ONG_currently_Posit`
UNION ALL SELECT * FROM `ties`.`ic_AC_partner_AC_with_ONG_currently_Annex`
UNION ALL SELECT * FROM `ties`.`ic_AC_partner_AC_with_ONG_currently`
UNION ALL SELECT * FROM `ties`.`ic_AC_subset_PN_of_Posit`
UNION ALL SELECT * FROM `ties`.`ic_AC_subset_PN_of_Annex`
UNION ALL SELECT * FROM `ties`.`ic_AC_subset_PN_of`
UNION ALL SELECT * FROM `ties`.`ic_EV_in_AC_rollsattes_Posit`
UNION ALL SELECT * FROM `ties`.`ic_EV_in_AC_rollsattes_Annex`
UNION ALL SELECT * FROM `ties`.`ic_EV_in_AC_rollsattes`
UNION ALL SELECT * FROM `ties`.`ic_AC_deltar_PR_in_RAT_fick_Posit`
UNION ALL SELECT * FROM `ties`.`ic_AC_deltar_PR_in_RAT_fick_Annex`
UNION ALL SELECT * FROM `ties`.`ic_AC_deltar_PR_in_RAT_fick`
UNION ALL SELECT * FROM `ties`.`ic_ST_at_PR_spelas_Posit`
UNION ALL SELECT * FROM `ties`.`ic_ST_at_PR_spelas_Annex`
UNION ALL SELECT * FROM `ties`.`ic_ST_at_PR_spelas`
UNION ALL SELECT * FROM `ties`.`ic_AC_förälder_AC_barn_PAT_har_Posit`
UNION ALL SELECT * FROM `ties`.`ic_AC_förälder_AC_barn_PAT_har_Annex`
UNION ALL SELECT * FROM `ties`.`ic_AC_förälder_AC_barn_PAT_har`
UNION ALL SELECT * FROM `ties`.`ic_PR_innehåll_ST_plats_EV_of_Posit`
UNION ALL SELECT * FROM `ties`.`ic_PR_innehåll_ST_plats_EV_of_Annex`
UNION ALL SELECT * FROM `ties`.`ic_PR_innehåll_ST_plats_EV_of`
UNION ALL SELECT * FROM `anchors`.`ic_key_ST_Scen_1st`
UNION ALL SELECT * FROM `anchors`.`ic_key_ST_Scen_2nd`
UNION ALL SELECT * FROM `anchors`.`ic_key_AC_Skådespelare_1st`
UNION ALL SELECT * FROM `anchors`.`ic_key_PR_Föreställning_1st`
UNION ALL SELECT * FROM `nexuses`.`ic_key_EV_Händelse_1st`
;
