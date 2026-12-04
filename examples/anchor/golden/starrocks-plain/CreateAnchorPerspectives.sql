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
CREATE OR REPLACE VIEW `public`.`lST_Stage` AS
SELECT
    `ST`.`ST_ID`,
    `NAM`.`ST_NAM_ChangedAt`,
    `NAM`.`ST_NAM_Stage_Name`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Stage_Location`,
    `AVG`.`ST_AVG_ChangedAt`,
    `AVG`.`UTL_Utilization`,
    `AVG`.`UTL_ID`,
    `kMIN`.`UTL_Utilization` AS `UTL_Utilization`,
    `MIN`.`UTL_ID`
FROM
    `public`.`ST_Stage` `ST`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`ST_ID`,
        max(h.`ST_NAM_ChangedAt`) AS `ST_NAM_ChangedAt`,
        max_by(h.`ST_NAM_Stage_Name`, h.`ST_NAM_ChangedAt`) AS `ST_NAM_Stage_Name`
    FROM
        `public`.`ST_NAM_Stage_Name` h
    GROUP BY
        h.`ST_ID`
) `NAM`
ON
    `NAM`.`ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `public`.`ST_LOC_Stage_Location` `LOC`
ON
    `LOC`.`ST_ID` = `ST`.`ST_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`ST_ID`,
        max(h.`ST_AVG_ChangedAt`) AS `ST_AVG_ChangedAt`,
        max_by(k.`UTL_Utilization`, h.`ST_AVG_ChangedAt`) AS `UTL_Utilization`,
        max_by(h.`UTL_ID`, h.`ST_AVG_ChangedAt`) AS `UTL_ID`
    FROM
        `public`.`ST_AVG_Stage_Average` h
    LEFT JOIN
        `public`.`UTL_Utilization` k
    ON
        k.`UTL_ID` = h.`UTL_ID`
    GROUP BY
        h.`ST_ID`
) `AVG`
ON
    `AVG`.`ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `public`.`ST_MIN_Stage_Minimum` `MIN`
ON
    `MIN`.`ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `public`.`UTL_Utilization` `kMIN`
ON
    `kMIN`.`UTL_ID` = `MIN`.`UTL_ID`
;
CREATE OR REPLACE VIEW `public`.`nST_Stage` AS
SELECT
    `ST`.`ST_ID`,
    `NAM`.`ST_NAM_ChangedAt`,
    `NAM`.`ST_NAM_Stage_Name`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Stage_Location`,
    `AVG`.`ST_AVG_ChangedAt`,
    `AVG`.`UTL_Utilization`,
    `AVG`.`UTL_ID`,
    `kMIN`.`UTL_Utilization` AS `UTL_Utilization`,
    `MIN`.`UTL_ID`
FROM
    `public`.`ST_Stage` `ST`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`ST_ID`,
        max(h.`ST_NAM_ChangedAt`) AS `ST_NAM_ChangedAt`,
        max_by(h.`ST_NAM_Stage_Name`, h.`ST_NAM_ChangedAt`) AS `ST_NAM_Stage_Name`
    FROM
        `public`.`ST_NAM_Stage_Name` h
    WHERE
        h.`ST_NAM_ChangedAt` <= CAST(utc_timestamp() AS datetime)
    GROUP BY
        h.`ST_ID`
) `NAM`
ON
    `NAM`.`ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `public`.`ST_LOC_Stage_Location` `LOC`
ON
    `LOC`.`ST_ID` = `ST`.`ST_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`ST_ID`,
        max(h.`ST_AVG_ChangedAt`) AS `ST_AVG_ChangedAt`,
        max_by(k.`UTL_Utilization`, h.`ST_AVG_ChangedAt`) AS `UTL_Utilization`,
        max_by(h.`UTL_ID`, h.`ST_AVG_ChangedAt`) AS `UTL_ID`
    FROM
        `public`.`ST_AVG_Stage_Average` h
    LEFT JOIN
        `public`.`UTL_Utilization` k
    ON
        k.`UTL_ID` = h.`UTL_ID`
    WHERE
        h.`ST_AVG_ChangedAt` <= CAST(utc_timestamp() AS datetime)
    GROUP BY
        h.`ST_ID`
) `AVG`
ON
    `AVG`.`ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `public`.`ST_MIN_Stage_Minimum` `MIN`
ON
    `MIN`.`ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `public`.`UTL_Utilization` `kMIN`
ON
    `kMIN`.`UTL_ID` = `MIN`.`UTL_ID`
;
CREATE OR REPLACE VIEW `public`.`lAC_Actor` AS
SELECT
    `AC`.`AC_ID`,
    `NAM`.`AC_NAM_ChangedAt`,
    `NAM`.`AC_NAM_Actor_Name`,
    `kGEN`.`GEN_Gender` AS `GEN_Gender`,
    `GEN`.`GEN_ID`,
    `PLV`.`AC_PLV_ChangedAt`,
    `PLV`.`PLV_Checksum`,
    `PLV`.`PLV_ProfessionalLevel`,
    `PLV`.`PLV_ID`
FROM
    `public`.`AC_Actor` `AC`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`AC_ID`,
        max(h.`AC_NAM_ChangedAt`) AS `AC_NAM_ChangedAt`,
        max_by(h.`AC_NAM_Actor_Name`, h.`AC_NAM_ChangedAt`) AS `AC_NAM_Actor_Name`
    FROM
        `public`.`AC_NAM_Actor_Name` h
    GROUP BY
        h.`AC_ID`
) `NAM`
ON
    `NAM`.`AC_ID` = `AC`.`AC_ID`
LEFT JOIN
    `public`.`AC_GEN_Actor_Gender` `GEN`
ON
    `GEN`.`AC_ID` = `AC`.`AC_ID`
LEFT JOIN
    `public`.`GEN_Gender` `kGEN`
ON
    `kGEN`.`GEN_ID` = `GEN`.`GEN_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`AC_ID`,
        max(h.`AC_PLV_ChangedAt`) AS `AC_PLV_ChangedAt`,
        max_by(k.`PLV_Checksum`, h.`AC_PLV_ChangedAt`) AS `PLV_Checksum`,
        max_by(k.`PLV_ProfessionalLevel`, h.`AC_PLV_ChangedAt`) AS `PLV_ProfessionalLevel`,
        max_by(h.`PLV_ID`, h.`AC_PLV_ChangedAt`) AS `PLV_ID`
    FROM
        `public`.`AC_PLV_Actor_ProfessionalLevel` h
    LEFT JOIN
        `public`.`PLV_ProfessionalLevel` k
    ON
        k.`PLV_ID` = h.`PLV_ID`
    GROUP BY
        h.`AC_ID`
) `PLV`
ON
    `PLV`.`AC_ID` = `AC`.`AC_ID`
;
CREATE OR REPLACE VIEW `public`.`nAC_Actor` AS
SELECT
    `AC`.`AC_ID`,
    `NAM`.`AC_NAM_ChangedAt`,
    `NAM`.`AC_NAM_Actor_Name`,
    `kGEN`.`GEN_Gender` AS `GEN_Gender`,
    `GEN`.`GEN_ID`,
    `PLV`.`AC_PLV_ChangedAt`,
    `PLV`.`PLV_Checksum`,
    `PLV`.`PLV_ProfessionalLevel`,
    `PLV`.`PLV_ID`
FROM
    `public`.`AC_Actor` `AC`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`AC_ID`,
        max(h.`AC_NAM_ChangedAt`) AS `AC_NAM_ChangedAt`,
        max_by(h.`AC_NAM_Actor_Name`, h.`AC_NAM_ChangedAt`) AS `AC_NAM_Actor_Name`
    FROM
        `public`.`AC_NAM_Actor_Name` h
    WHERE
        h.`AC_NAM_ChangedAt` <= CAST(utc_timestamp() AS datetime)
    GROUP BY
        h.`AC_ID`
) `NAM`
ON
    `NAM`.`AC_ID` = `AC`.`AC_ID`
LEFT JOIN
    `public`.`AC_GEN_Actor_Gender` `GEN`
ON
    `GEN`.`AC_ID` = `AC`.`AC_ID`
LEFT JOIN
    `public`.`GEN_Gender` `kGEN`
ON
    `kGEN`.`GEN_ID` = `GEN`.`GEN_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`AC_ID`,
        max(h.`AC_PLV_ChangedAt`) AS `AC_PLV_ChangedAt`,
        max_by(k.`PLV_Checksum`, h.`AC_PLV_ChangedAt`) AS `PLV_Checksum`,
        max_by(k.`PLV_ProfessionalLevel`, h.`AC_PLV_ChangedAt`) AS `PLV_ProfessionalLevel`,
        max_by(h.`PLV_ID`, h.`AC_PLV_ChangedAt`) AS `PLV_ID`
    FROM
        `public`.`AC_PLV_Actor_ProfessionalLevel` h
    LEFT JOIN
        `public`.`PLV_ProfessionalLevel` k
    ON
        k.`PLV_ID` = h.`PLV_ID`
    WHERE
        h.`AC_PLV_ChangedAt` <= CAST(utc_timestamp() AS datetime)
    GROUP BY
        h.`AC_ID`
) `PLV`
ON
    `PLV`.`AC_ID` = `AC`.`AC_ID`
;
CREATE OR REPLACE VIEW `public`.`lPR_Program` AS
SELECT
    `PR`.`PR_ID`,
    `NAM`.`PR_NAM_Program_Name`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_Program_Length`
FROM
    `public`.`PR_Program` `PR`
LEFT JOIN
    `public`.`PR_NAM_Program_Name` `NAM`
ON
    `NAM`.`PR_ID` = `PR`.`PR_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`PR_ID`,
        max(h.`PR_LEN_ChangedAt`) AS `PR_LEN_ChangedAt`,
        max_by(h.`PR_LEN_Program_Length`, h.`PR_LEN_ChangedAt`) AS `PR_LEN_Program_Length`
    FROM
        `public`.`PR_LEN_Program_Length` h
    GROUP BY
        h.`PR_ID`
) `LEN`
ON
    `LEN`.`PR_ID` = `PR`.`PR_ID`
;
CREATE OR REPLACE VIEW `public`.`nPR_Program` AS
SELECT
    `PR`.`PR_ID`,
    `NAM`.`PR_NAM_Program_Name`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_Program_Length`
FROM
    `public`.`PR_Program` `PR`
LEFT JOIN
    `public`.`PR_NAM_Program_Name` `NAM`
ON
    `NAM`.`PR_ID` = `PR`.`PR_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`PR_ID`,
        max(h.`PR_LEN_ChangedAt`) AS `PR_LEN_ChangedAt`,
        max_by(h.`PR_LEN_Program_Length`, h.`PR_LEN_ChangedAt`) AS `PR_LEN_Program_Length`
    FROM
        `public`.`PR_LEN_Program_Length` h
    WHERE
        h.`PR_LEN_ChangedAt` <= CAST(utc_timestamp() AS date)
    GROUP BY
        h.`PR_ID`
) `LEN`
ON
    `LEN`.`PR_ID` = `PR`.`PR_ID`
;
