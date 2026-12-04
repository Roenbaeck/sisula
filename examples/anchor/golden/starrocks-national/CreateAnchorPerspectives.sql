-- ANCHOR TEMPORAL PERSPECTIVES ----------------------------------------------------------------------------------------
--
-- Uni-temporal anchor perspectives: latest (l) and now (n). StarRocks has no function that returns a table, so the
-- perspectives that take a time (point-in-time and difference) are not made; the latest and the now perspectives take
-- none, and are views. The latest shows the value with the latest changing time of every historized attribute, which may
-- be in the future; the now shows the latest that is not.
--
-- The latest version of a historized attribute is found with one GROUP BY of its identity: max() of the changing time,
-- and max_by(column, changing time) of every other column, which is the column of the row with that time. A knot of the
-- attribute is joined inside the GROUP BY, and its columns are taken in the same way. StarRocks leaves out a join that a
-- query does not use (table pruning) when it knows that the joined side has at most one row for each identity, which a
-- GROUP BY and a primary key tell it, and a window does not. It does not when a column of the joined side is used by a
-- later join, which is why the knot of a historized attribute is not joined after it. Table pruning is off by default:
-- see the beginning of the script.
--
CREATE OR REPLACE VIEW `anchors`.`lST_Scen` AS
SELECT
    `ST`.`ST_ID`,
    `ST`.`Metadata_ST`,
    `NAM`.`ST_NAM_ST_ID`,
    `NAM`.`Metadata_ST_NAM`,
    `NAM`.`ST_NAM_ChangedAt`,
    `NAM`.`ST_NAM_Scen_Namn`,
    `LOC`.`ST_LOC_ST_ID`,
    `LOC`.`Metadata_ST_LOC`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Scen_Plats`,
    `AVG`.`ST_AVG_ST_ID`,
    `AVG`.`Metadata_ST_AVG`,
    `AVG`.`ST_AVG_ChangedAt`,
    `AVG`.`ST_AVG_UTL_Utnyttjande`,
    `AVG`.`ST_AVG_Metadata_UTL`,
    `AVG`.`ST_AVG_UTL_ID`,
    `MIN`.`ST_MIN_ST_ID`,
    `MIN`.`Metadata_ST_MIN`,
    `kMIN`.`UTL_Utnyttjande` AS `ST_MIN_UTL_Utnyttjande`,
    `kMIN`.`Metadata_UTL` AS `ST_MIN_Metadata_UTL`,
    `MIN`.`ST_MIN_UTL_ID`
FROM
    `anchors`.`ST_Scen` `ST`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`ST_NAM_ST_ID`,
        max(h.`ST_NAM_ChangedAt`) AS `ST_NAM_ChangedAt`,
        max_by(h.`Metadata_ST_NAM`, h.`ST_NAM_ChangedAt`) AS `Metadata_ST_NAM`,
        max_by(h.`ST_NAM_Scen_Namn`, h.`ST_NAM_ChangedAt`) AS `ST_NAM_Scen_Namn`
    FROM
        `attributes`.`ST_NAM_Scen_Namn` h
    GROUP BY
        h.`ST_NAM_ST_ID`
) `NAM`
ON
    `NAM`.`ST_NAM_ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `attributes`.`ST_LOC_Scen_Plats` `LOC`
ON
    `LOC`.`ST_LOC_ST_ID` = `ST`.`ST_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`ST_AVG_ST_ID`,
        max(h.`ST_AVG_ChangedAt`) AS `ST_AVG_ChangedAt`,
        max_by(h.`Metadata_ST_AVG`, h.`ST_AVG_ChangedAt`) AS `Metadata_ST_AVG`,
        max_by(k.`UTL_Utnyttjande`, h.`ST_AVG_ChangedAt`) AS `ST_AVG_UTL_Utnyttjande`,
        max_by(k.`Metadata_UTL`, h.`ST_AVG_ChangedAt`) AS `ST_AVG_Metadata_UTL`,
        max_by(h.`ST_AVG_UTL_ID`, h.`ST_AVG_ChangedAt`) AS `ST_AVG_UTL_ID`
    FROM
        `attributes`.`ST_AVG_Scen_Medel` h
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = h.`ST_AVG_UTL_ID`
    GROUP BY
        h.`ST_AVG_ST_ID`
) `AVG`
ON
    `AVG`.`ST_AVG_ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `attributes`.`ST_MIN_Scen_Minimum` `MIN`
ON
    `MIN`.`ST_MIN_ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `knots`.`UTL_Utnyttjande` `kMIN`
ON
    `kMIN`.`UTL_ID` = `MIN`.`ST_MIN_UTL_ID`
;
CREATE OR REPLACE VIEW `anchors`.`nST_Scen` AS
SELECT
    `ST`.`ST_ID`,
    `ST`.`Metadata_ST`,
    `NAM`.`ST_NAM_ST_ID`,
    `NAM`.`Metadata_ST_NAM`,
    `NAM`.`ST_NAM_ChangedAt`,
    `NAM`.`ST_NAM_Scen_Namn`,
    `LOC`.`ST_LOC_ST_ID`,
    `LOC`.`Metadata_ST_LOC`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Scen_Plats`,
    `AVG`.`ST_AVG_ST_ID`,
    `AVG`.`Metadata_ST_AVG`,
    `AVG`.`ST_AVG_ChangedAt`,
    `AVG`.`ST_AVG_UTL_Utnyttjande`,
    `AVG`.`ST_AVG_Metadata_UTL`,
    `AVG`.`ST_AVG_UTL_ID`,
    `MIN`.`ST_MIN_ST_ID`,
    `MIN`.`Metadata_ST_MIN`,
    `kMIN`.`UTL_Utnyttjande` AS `ST_MIN_UTL_Utnyttjande`,
    `kMIN`.`Metadata_UTL` AS `ST_MIN_Metadata_UTL`,
    `MIN`.`ST_MIN_UTL_ID`
FROM
    `anchors`.`ST_Scen` `ST`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`ST_NAM_ST_ID`,
        max(h.`ST_NAM_ChangedAt`) AS `ST_NAM_ChangedAt`,
        max_by(h.`Metadata_ST_NAM`, h.`ST_NAM_ChangedAt`) AS `Metadata_ST_NAM`,
        max_by(h.`ST_NAM_Scen_Namn`, h.`ST_NAM_ChangedAt`) AS `ST_NAM_Scen_Namn`
    FROM
        `attributes`.`ST_NAM_Scen_Namn` h
    WHERE
        h.`ST_NAM_ChangedAt` <= CAST(utc_timestamp() AS datetime)
    GROUP BY
        h.`ST_NAM_ST_ID`
) `NAM`
ON
    `NAM`.`ST_NAM_ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `attributes`.`ST_LOC_Scen_Plats` `LOC`
ON
    `LOC`.`ST_LOC_ST_ID` = `ST`.`ST_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`ST_AVG_ST_ID`,
        max(h.`ST_AVG_ChangedAt`) AS `ST_AVG_ChangedAt`,
        max_by(h.`Metadata_ST_AVG`, h.`ST_AVG_ChangedAt`) AS `Metadata_ST_AVG`,
        max_by(k.`UTL_Utnyttjande`, h.`ST_AVG_ChangedAt`) AS `ST_AVG_UTL_Utnyttjande`,
        max_by(k.`Metadata_UTL`, h.`ST_AVG_ChangedAt`) AS `ST_AVG_Metadata_UTL`,
        max_by(h.`ST_AVG_UTL_ID`, h.`ST_AVG_ChangedAt`) AS `ST_AVG_UTL_ID`
    FROM
        `attributes`.`ST_AVG_Scen_Medel` h
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = h.`ST_AVG_UTL_ID`
    WHERE
        h.`ST_AVG_ChangedAt` <= CAST(utc_timestamp() AS datetime)
    GROUP BY
        h.`ST_AVG_ST_ID`
) `AVG`
ON
    `AVG`.`ST_AVG_ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `attributes`.`ST_MIN_Scen_Minimum` `MIN`
ON
    `MIN`.`ST_MIN_ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `knots`.`UTL_Utnyttjande` `kMIN`
ON
    `kMIN`.`UTL_ID` = `MIN`.`ST_MIN_UTL_ID`
;
CREATE OR REPLACE VIEW `anchors`.`lAC_Skådespelare` AS
SELECT
    `AC`.`AC_ID`,
    `AC`.`Metadata_AC`,
    `NAM`.`AC_NAM_AC_ID`,
    `NAM`.`Metadata_AC_NAM`,
    `NAM`.`AC_NAM_ChangedAt`,
    `NAM`.`AC_NAM_Skådespelare_Namn`,
    `GEN`.`AC_GEN_AC_ID`,
    `GEN`.`Metadata_AC_GEN`,
    `kGEN`.`GEN_Checksum` AS `AC_GEN_GEN_Checksum`,
    `kGEN`.`GEN_Kön` AS `AC_GEN_GEN_Kön`,
    `kGEN`.`Metadata_GEN` AS `AC_GEN_Metadata_GEN`,
    `GEN`.`AC_GEN_GEN_ID`,
    `PLV`.`AC_PLV_AC_ID`,
    `PLV`.`Metadata_AC_PLV`,
    `PLV`.`AC_PLV_ChangedAt`,
    `PLV`.`AC_PLV_PLV_Checksum`,
    `PLV`.`AC_PLV_PLV_Yrkesnivå`,
    `PLV`.`AC_PLV_Metadata_PLV`,
    `PLV`.`AC_PLV_PLV_ID`
FROM
    `anchors`.`AC_Skådespelare` `AC`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`AC_NAM_AC_ID`,
        max(h.`AC_NAM_ChangedAt`) AS `AC_NAM_ChangedAt`,
        max_by(h.`Metadata_AC_NAM`, h.`AC_NAM_ChangedAt`) AS `Metadata_AC_NAM`,
        max_by(h.`AC_NAM_Skådespelare_Namn`, h.`AC_NAM_ChangedAt`) AS `AC_NAM_Skådespelare_Namn`
    FROM
        `attributes`.`AC_NAM_Skådespelare_Namn` h
    GROUP BY
        h.`AC_NAM_AC_ID`
) `NAM`
ON
    `NAM`.`AC_NAM_AC_ID` = `AC`.`AC_ID`
LEFT JOIN
    `attributes`.`AC_GEN_Skådespelare_Kön` `GEN`
ON
    `GEN`.`AC_GEN_AC_ID` = `AC`.`AC_ID`
LEFT JOIN
    `knots`.`GEN_Kön` `kGEN`
ON
    `kGEN`.`GEN_ID` = `GEN`.`AC_GEN_GEN_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`AC_PLV_AC_ID`,
        max(h.`AC_PLV_ChangedAt`) AS `AC_PLV_ChangedAt`,
        max_by(h.`Metadata_AC_PLV`, h.`AC_PLV_ChangedAt`) AS `Metadata_AC_PLV`,
        max_by(k.`PLV_Checksum`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_Checksum`,
        max_by(k.`PLV_Yrkesnivå`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_Yrkesnivå`,
        max_by(k.`Metadata_PLV`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_Metadata_PLV`,
        max_by(h.`AC_PLV_PLV_ID`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_ID`
    FROM
        `attributes`.`AC_PLV_Skådespelare_Yrkesnivå` h
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = h.`AC_PLV_PLV_ID`
    GROUP BY
        h.`AC_PLV_AC_ID`
) `PLV`
ON
    `PLV`.`AC_PLV_AC_ID` = `AC`.`AC_ID`
;
CREATE OR REPLACE VIEW `anchors`.`nAC_Skådespelare` AS
SELECT
    `AC`.`AC_ID`,
    `AC`.`Metadata_AC`,
    `NAM`.`AC_NAM_AC_ID`,
    `NAM`.`Metadata_AC_NAM`,
    `NAM`.`AC_NAM_ChangedAt`,
    `NAM`.`AC_NAM_Skådespelare_Namn`,
    `GEN`.`AC_GEN_AC_ID`,
    `GEN`.`Metadata_AC_GEN`,
    `kGEN`.`GEN_Checksum` AS `AC_GEN_GEN_Checksum`,
    `kGEN`.`GEN_Kön` AS `AC_GEN_GEN_Kön`,
    `kGEN`.`Metadata_GEN` AS `AC_GEN_Metadata_GEN`,
    `GEN`.`AC_GEN_GEN_ID`,
    `PLV`.`AC_PLV_AC_ID`,
    `PLV`.`Metadata_AC_PLV`,
    `PLV`.`AC_PLV_ChangedAt`,
    `PLV`.`AC_PLV_PLV_Checksum`,
    `PLV`.`AC_PLV_PLV_Yrkesnivå`,
    `PLV`.`AC_PLV_Metadata_PLV`,
    `PLV`.`AC_PLV_PLV_ID`
FROM
    `anchors`.`AC_Skådespelare` `AC`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`AC_NAM_AC_ID`,
        max(h.`AC_NAM_ChangedAt`) AS `AC_NAM_ChangedAt`,
        max_by(h.`Metadata_AC_NAM`, h.`AC_NAM_ChangedAt`) AS `Metadata_AC_NAM`,
        max_by(h.`AC_NAM_Skådespelare_Namn`, h.`AC_NAM_ChangedAt`) AS `AC_NAM_Skådespelare_Namn`
    FROM
        `attributes`.`AC_NAM_Skådespelare_Namn` h
    WHERE
        h.`AC_NAM_ChangedAt` <= CAST(utc_timestamp() AS datetime)
    GROUP BY
        h.`AC_NAM_AC_ID`
) `NAM`
ON
    `NAM`.`AC_NAM_AC_ID` = `AC`.`AC_ID`
LEFT JOIN
    `attributes`.`AC_GEN_Skådespelare_Kön` `GEN`
ON
    `GEN`.`AC_GEN_AC_ID` = `AC`.`AC_ID`
LEFT JOIN
    `knots`.`GEN_Kön` `kGEN`
ON
    `kGEN`.`GEN_ID` = `GEN`.`AC_GEN_GEN_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`AC_PLV_AC_ID`,
        max(h.`AC_PLV_ChangedAt`) AS `AC_PLV_ChangedAt`,
        max_by(h.`Metadata_AC_PLV`, h.`AC_PLV_ChangedAt`) AS `Metadata_AC_PLV`,
        max_by(k.`PLV_Checksum`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_Checksum`,
        max_by(k.`PLV_Yrkesnivå`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_Yrkesnivå`,
        max_by(k.`Metadata_PLV`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_Metadata_PLV`,
        max_by(h.`AC_PLV_PLV_ID`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_ID`
    FROM
        `attributes`.`AC_PLV_Skådespelare_Yrkesnivå` h
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = h.`AC_PLV_PLV_ID`
    WHERE
        h.`AC_PLV_ChangedAt` <= CAST(utc_timestamp() AS datetime)
    GROUP BY
        h.`AC_PLV_AC_ID`
) `PLV`
ON
    `PLV`.`AC_PLV_AC_ID` = `AC`.`AC_ID`
;
CREATE OR REPLACE VIEW `anchors`.`lPR_Föreställning` AS
SELECT
    `PR`.`PR_ID`,
    `PR`.`Metadata_PR`,
    `NAM`.`PR_NAM_PR_ID`,
    `NAM`.`Metadata_PR_NAM`,
    `NAM`.`PR_NAM_Föreställning_Namn`,
    `LEN`.`PR_LEN_PR_ID`,
    `LEN`.`Metadata_PR_LEN`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_Föreställning_Längd`
FROM
    `anchors`.`PR_Föreställning` `PR`
LEFT JOIN
    `attributes`.`PR_NAM_Föreställning_Namn` `NAM`
ON
    `NAM`.`PR_NAM_PR_ID` = `PR`.`PR_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`PR_LEN_PR_ID`,
        max(h.`PR_LEN_ChangedAt`) AS `PR_LEN_ChangedAt`,
        max_by(h.`Metadata_PR_LEN`, h.`PR_LEN_ChangedAt`) AS `Metadata_PR_LEN`,
        max_by(h.`PR_LEN_Föreställning_Längd`, h.`PR_LEN_ChangedAt`) AS `PR_LEN_Föreställning_Längd`
    FROM
        `attributes`.`PR_LEN_Föreställning_Längd` h
    GROUP BY
        h.`PR_LEN_PR_ID`
) `LEN`
ON
    `LEN`.`PR_LEN_PR_ID` = `PR`.`PR_ID`
;
CREATE OR REPLACE VIEW `anchors`.`nPR_Föreställning` AS
SELECT
    `PR`.`PR_ID`,
    `PR`.`Metadata_PR`,
    `NAM`.`PR_NAM_PR_ID`,
    `NAM`.`Metadata_PR_NAM`,
    `NAM`.`PR_NAM_Föreställning_Namn`,
    `LEN`.`PR_LEN_PR_ID`,
    `LEN`.`Metadata_PR_LEN`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_Föreställning_Längd`
FROM
    `anchors`.`PR_Föreställning` `PR`
LEFT JOIN
    `attributes`.`PR_NAM_Föreställning_Namn` `NAM`
ON
    `NAM`.`PR_NAM_PR_ID` = `PR`.`PR_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`PR_LEN_PR_ID`,
        max(h.`PR_LEN_ChangedAt`) AS `PR_LEN_ChangedAt`,
        max_by(h.`Metadata_PR_LEN`, h.`PR_LEN_ChangedAt`) AS `Metadata_PR_LEN`,
        max_by(h.`PR_LEN_Föreställning_Längd`, h.`PR_LEN_ChangedAt`) AS `PR_LEN_Föreställning_Längd`
    FROM
        `attributes`.`PR_LEN_Föreställning_Längd` h
    WHERE
        h.`PR_LEN_ChangedAt` <= CAST(utc_timestamp() AS date)
    GROUP BY
        h.`PR_LEN_PR_ID`
) `LEN`
ON
    `LEN`.`PR_LEN_PR_ID` = `PR`.`PR_ID`
;
