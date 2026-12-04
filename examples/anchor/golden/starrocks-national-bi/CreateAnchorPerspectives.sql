-- ANCHOR TEMPORAL PERSPECTIVES ----------------------------------------------------------------------------------------
--
-- Bitemporal anchor perspectives: time traveling (t), latest (l), point-in-time (p), now (n) and difference (d), all
-- views. StarRocks has no function that returns a table, so a perspective that takes a time reads it from a user variable,
-- which a view reads from the session that queries it, when it is queried:
--
--   SET @changingTimepoint = '2024-06-01', @positingTimepoint = '2024-07-01';
--   SELECT * FROM tAC_Actor;                              what was known at the positing time about the changing time
--   SELECT * FROM pAC_Actor;                              what is known now about the changing time
--
--   SET @intervalStart = '2024-01-01', @intervalEnd = '2024-12-31';
--   SET @selection = 'NAM PLV';                           the mnemonics of the attributes whose changes to show (NULL: all)
--   SELECT * FROM dAC_Actor;
--
-- A variable that is not set is NULL, and then a perspective that reads it has no value of a historized attribute (and of
-- any attribute, for an unset @positingTimepoint), and a difference perspective no row. For each attribute a perspective
-- shows the posit that is asserted (its latest annex row, up to the positing time, has the reliability 1) with the latest
-- changing time (up to the changing time), and of those at that changing time, the one posited last. The latest, the
-- point-in-time and the now perspective show what is known now: the latest up to no changing time, @changingTimepoint, or
-- now. The difference perspective shows, for each change in the interval of a selected attribute, the anchor with what is
-- known now to be in effect then.
--
-- The posit of an attribute is found with GROUP BYs and max_by(), the last of them on the anchor's identity, and its knot
-- is joined inside it. StarRocks then knows that there is one row for each anchor, and leaves the join out of a query that
-- does not use the attribute (table pruning, off by default: see the beginning of the script).
--
CREATE OR REPLACE VIEW `anchors`.`tST_Scen` AS
SELECT
    `ST`.`ST_ID`,
    `ST`.`Metadata_ST`,
    `NAM`.`ST_NAM_ST_ID`,
    `NAM`.`Metadata_ST_NAM`,
    `NAM`.`ST_NAM_ID`,
    `NAM`.`ST_NAM_ChangedAt`,
    `NAM`.`ST_NAM_PositedAt`,
    `NAM`.`ST_NAM_Reliability`,
    `NAM`.`ST_NAM_Scen_Namn`,
    `LOC`.`ST_LOC_ST_ID`,
    `LOC`.`Metadata_ST_LOC`,
    `LOC`.`ST_LOC_ID`,
    `LOC`.`ST_LOC_PositedAt`,
    `LOC`.`ST_LOC_Reliability`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Scen_Plats`,
    `AVG`.`ST_AVG_ST_ID`,
    `AVG`.`Metadata_ST_AVG`,
    `AVG`.`ST_AVG_ID`,
    `AVG`.`ST_AVG_ChangedAt`,
    `AVG`.`ST_AVG_PositedAt`,
    `AVG`.`ST_AVG_Reliability`,
    `AVG`.`ST_AVG_UTL_Utnyttjande`,
    `AVG`.`ST_AVG_Metadata_UTL`,
    `AVG`.`ST_AVG_UTL_ID`,
    `MIN`.`ST_MIN_ST_ID`,
    `MIN`.`Metadata_ST_MIN`,
    `MIN`.`ST_MIN_ID`,
    `MIN`.`ST_MIN_PositedAt`,
    `MIN`.`ST_MIN_Reliability`,
    `MIN`.`ST_MIN_UTL_Utnyttjande`,
    `MIN`.`ST_MIN_Metadata_UTL`,
    `MIN`.`ST_MIN_UTL_ID`
FROM
    `anchors`.`ST_Scen` `ST`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`ST_NAM_ST_ID`,
        max_by(v.`Metadata_ST_NAM`, v.`ST_NAM_ChangedAt`) AS `Metadata_ST_NAM`,
        max_by(v.`ST_NAM_ID`, v.`ST_NAM_ChangedAt`) AS `ST_NAM_ID`,
        max(v.`ST_NAM_ChangedAt`) AS `ST_NAM_ChangedAt`,
        max_by(v.`ST_NAM_PositedAt`, v.`ST_NAM_ChangedAt`) AS `ST_NAM_PositedAt`,
        max_by(v.`ST_NAM_Reliability`, v.`ST_NAM_ChangedAt`) AS `ST_NAM_Reliability`,
        max_by(v.`ST_NAM_Scen_Namn`, v.`ST_NAM_ChangedAt`) AS `ST_NAM_Scen_Namn`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`ST_NAM_ST_ID`,
            p.`ST_NAM_ChangedAt`,
            max_by(a.`Metadata_ST_NAM`, a.`ST_NAM_PositedAt`) AS `Metadata_ST_NAM`,
            max_by(p.`ST_NAM_ID`, a.`ST_NAM_PositedAt`) AS `ST_NAM_ID`,
            max(a.`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
            max_by(a.`ST_NAM_Reliability`, a.`ST_NAM_PositedAt`) AS `ST_NAM_Reliability`,
            max_by(p.`ST_NAM_Scen_Namn`, a.`ST_NAM_PositedAt`) AS `ST_NAM_Scen_Namn`
        FROM
            `attributes`.`ST_NAM_Scen_Namn_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `ST_NAM_ID`,
                max(`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
                max_by(`Metadata_ST_NAM`, `ST_NAM_PositedAt`) AS `Metadata_ST_NAM`,
                max_by(`ST_NAM_Reliability`, `ST_NAM_PositedAt`) AS `ST_NAM_Reliability`
            FROM
                `attributes`.`ST_NAM_Scen_Namn_Annex`
            WHERE
                `ST_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
            GROUP BY
                `ST_NAM_ID`
        ) a
        ON
            a.`ST_NAM_ID` = p.`ST_NAM_ID`
        WHERE
            a.`ST_NAM_Reliability` = 1
        AND
            p.`ST_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        GROUP BY
            p.`ST_NAM_ST_ID`,
            p.`ST_NAM_ChangedAt`
    ) v
    GROUP BY
        v.`ST_NAM_ST_ID`
) `NAM`
ON
    `NAM`.`ST_NAM_ST_ID` = `ST`.`ST_ID`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`ST_LOC_ST_ID`,
        max_by(a.`Metadata_ST_LOC`, a.`ST_LOC_PositedAt`) AS `Metadata_ST_LOC`,
        max_by(p.`ST_LOC_ID`, a.`ST_LOC_PositedAt`) AS `ST_LOC_ID`,
        max(a.`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
        max_by(a.`ST_LOC_Reliability`, a.`ST_LOC_PositedAt`) AS `ST_LOC_Reliability`,
        max_by(p.`ST_LOC_Checksum`, a.`ST_LOC_PositedAt`) AS `ST_LOC_Checksum`,
        max_by(p.`ST_LOC_Scen_Plats`, a.`ST_LOC_PositedAt`) AS `ST_LOC_Scen_Plats`
    FROM
        `attributes`.`ST_LOC_Scen_Plats_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `ST_LOC_ID`,
            max(`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
            max_by(`Metadata_ST_LOC`, `ST_LOC_PositedAt`) AS `Metadata_ST_LOC`,
            max_by(`ST_LOC_Reliability`, `ST_LOC_PositedAt`) AS `ST_LOC_Reliability`
        FROM
            `attributes`.`ST_LOC_Scen_Plats_Annex`
        WHERE
            `ST_LOC_PositedAt` <= CAST(@positingTimepoint AS datetime)
        GROUP BY
            `ST_LOC_ID`
    ) a
    ON
        a.`ST_LOC_ID` = p.`ST_LOC_ID`
    WHERE
        a.`ST_LOC_Reliability` = 1
    GROUP BY
        p.`ST_LOC_ST_ID`
) `LOC`
ON
    `LOC`.`ST_LOC_ST_ID` = `ST`.`ST_ID`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`ST_AVG_ST_ID`,
        max_by(v.`Metadata_ST_AVG`, v.`ST_AVG_ChangedAt`) AS `Metadata_ST_AVG`,
        max_by(v.`ST_AVG_ID`, v.`ST_AVG_ChangedAt`) AS `ST_AVG_ID`,
        max(v.`ST_AVG_ChangedAt`) AS `ST_AVG_ChangedAt`,
        max_by(v.`ST_AVG_PositedAt`, v.`ST_AVG_ChangedAt`) AS `ST_AVG_PositedAt`,
        max_by(v.`ST_AVG_Reliability`, v.`ST_AVG_ChangedAt`) AS `ST_AVG_Reliability`,
        max_by(k.`UTL_Utnyttjande`, v.`ST_AVG_ChangedAt`) AS `ST_AVG_UTL_Utnyttjande`,
        max_by(k.`Metadata_UTL`, v.`ST_AVG_ChangedAt`) AS `ST_AVG_Metadata_UTL`,
        max_by(v.`ST_AVG_UTL_ID`, v.`ST_AVG_ChangedAt`) AS `ST_AVG_UTL_ID`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`ST_AVG_ST_ID`,
            p.`ST_AVG_ChangedAt`,
            max_by(a.`Metadata_ST_AVG`, a.`ST_AVG_PositedAt`) AS `Metadata_ST_AVG`,
            max_by(p.`ST_AVG_ID`, a.`ST_AVG_PositedAt`) AS `ST_AVG_ID`,
            max(a.`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
            max_by(a.`ST_AVG_Reliability`, a.`ST_AVG_PositedAt`) AS `ST_AVG_Reliability`,
            max_by(p.`ST_AVG_UTL_ID`, a.`ST_AVG_PositedAt`) AS `ST_AVG_UTL_ID`
        FROM
            `attributes`.`ST_AVG_Scen_Medel_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `ST_AVG_ID`,
                max(`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
                max_by(`Metadata_ST_AVG`, `ST_AVG_PositedAt`) AS `Metadata_ST_AVG`,
                max_by(`ST_AVG_Reliability`, `ST_AVG_PositedAt`) AS `ST_AVG_Reliability`
            FROM
                `attributes`.`ST_AVG_Scen_Medel_Annex`
            WHERE
                `ST_AVG_PositedAt` <= CAST(@positingTimepoint AS datetime)
            GROUP BY
                `ST_AVG_ID`
        ) a
        ON
            a.`ST_AVG_ID` = p.`ST_AVG_ID`
        WHERE
            a.`ST_AVG_Reliability` = 1
        AND
            p.`ST_AVG_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        GROUP BY
            p.`ST_AVG_ST_ID`,
            p.`ST_AVG_ChangedAt`
    ) v
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = v.`ST_AVG_UTL_ID`
    GROUP BY
        v.`ST_AVG_ST_ID`
) `AVG`
ON
    `AVG`.`ST_AVG_ST_ID` = `ST`.`ST_ID`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`ST_MIN_ST_ID`,
        max_by(a.`Metadata_ST_MIN`, a.`ST_MIN_PositedAt`) AS `Metadata_ST_MIN`,
        max_by(p.`ST_MIN_ID`, a.`ST_MIN_PositedAt`) AS `ST_MIN_ID`,
        max(a.`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
        max_by(a.`ST_MIN_Reliability`, a.`ST_MIN_PositedAt`) AS `ST_MIN_Reliability`,
        max_by(k.`UTL_Utnyttjande`, a.`ST_MIN_PositedAt`) AS `ST_MIN_UTL_Utnyttjande`,
        max_by(k.`Metadata_UTL`, a.`ST_MIN_PositedAt`) AS `ST_MIN_Metadata_UTL`,
        max_by(p.`ST_MIN_UTL_ID`, a.`ST_MIN_PositedAt`) AS `ST_MIN_UTL_ID`
    FROM
        `attributes`.`ST_MIN_Scen_Minimum_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `ST_MIN_ID`,
            max(`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
            max_by(`Metadata_ST_MIN`, `ST_MIN_PositedAt`) AS `Metadata_ST_MIN`,
            max_by(`ST_MIN_Reliability`, `ST_MIN_PositedAt`) AS `ST_MIN_Reliability`
        FROM
            `attributes`.`ST_MIN_Scen_Minimum_Annex`
        WHERE
            `ST_MIN_PositedAt` <= CAST(@positingTimepoint AS datetime)
        GROUP BY
            `ST_MIN_ID`
    ) a
    ON
        a.`ST_MIN_ID` = p.`ST_MIN_ID`
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = p.`ST_MIN_UTL_ID`
    WHERE
        a.`ST_MIN_Reliability` = 1
    GROUP BY
        p.`ST_MIN_ST_ID`
) `MIN`
ON
    `MIN`.`ST_MIN_ST_ID` = `ST`.`ST_ID`
;
CREATE OR REPLACE VIEW `anchors`.`lST_Scen` AS
SELECT
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `ST`.`ST_ID`,
    `ST`.`Metadata_ST`,
    `NAM`.`ST_NAM_ST_ID`,
    `NAM`.`Metadata_ST_NAM`,
    `NAM`.`ST_NAM_ID`,
    `NAM`.`ST_NAM_ChangedAt`,
    `NAM`.`ST_NAM_PositedAt`,
    `NAM`.`ST_NAM_Reliability`,
    `NAM`.`ST_NAM_Scen_Namn`,
    `LOC`.`ST_LOC_ST_ID`,
    `LOC`.`Metadata_ST_LOC`,
    `LOC`.`ST_LOC_ID`,
    `LOC`.`ST_LOC_PositedAt`,
    `LOC`.`ST_LOC_Reliability`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Scen_Plats`,
    `AVG`.`ST_AVG_ST_ID`,
    `AVG`.`Metadata_ST_AVG`,
    `AVG`.`ST_AVG_ID`,
    `AVG`.`ST_AVG_ChangedAt`,
    `AVG`.`ST_AVG_PositedAt`,
    `AVG`.`ST_AVG_Reliability`,
    `AVG`.`ST_AVG_UTL_Utnyttjande`,
    `AVG`.`ST_AVG_Metadata_UTL`,
    `AVG`.`ST_AVG_UTL_ID`,
    `MIN`.`ST_MIN_ST_ID`,
    `MIN`.`Metadata_ST_MIN`,
    `MIN`.`ST_MIN_ID`,
    `MIN`.`ST_MIN_PositedAt`,
    `MIN`.`ST_MIN_Reliability`,
    `MIN`.`ST_MIN_UTL_Utnyttjande`,
    `MIN`.`ST_MIN_Metadata_UTL`,
    `MIN`.`ST_MIN_UTL_ID`
FROM
    `anchors`.`ST_Scen` `ST`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`ST_NAM_ST_ID`,
        max_by(v.`Metadata_ST_NAM`, v.`ST_NAM_ChangedAt`) AS `Metadata_ST_NAM`,
        max_by(v.`ST_NAM_ID`, v.`ST_NAM_ChangedAt`) AS `ST_NAM_ID`,
        max(v.`ST_NAM_ChangedAt`) AS `ST_NAM_ChangedAt`,
        max_by(v.`ST_NAM_PositedAt`, v.`ST_NAM_ChangedAt`) AS `ST_NAM_PositedAt`,
        max_by(v.`ST_NAM_Reliability`, v.`ST_NAM_ChangedAt`) AS `ST_NAM_Reliability`,
        max_by(v.`ST_NAM_Scen_Namn`, v.`ST_NAM_ChangedAt`) AS `ST_NAM_Scen_Namn`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`ST_NAM_ST_ID`,
            p.`ST_NAM_ChangedAt`,
            max_by(a.`Metadata_ST_NAM`, a.`ST_NAM_PositedAt`) AS `Metadata_ST_NAM`,
            max_by(p.`ST_NAM_ID`, a.`ST_NAM_PositedAt`) AS `ST_NAM_ID`,
            max(a.`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
            max_by(a.`ST_NAM_Reliability`, a.`ST_NAM_PositedAt`) AS `ST_NAM_Reliability`,
            max_by(p.`ST_NAM_Scen_Namn`, a.`ST_NAM_PositedAt`) AS `ST_NAM_Scen_Namn`
        FROM
            `attributes`.`ST_NAM_Scen_Namn_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `ST_NAM_ID`,
                max(`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
                max_by(`Metadata_ST_NAM`, `ST_NAM_PositedAt`) AS `Metadata_ST_NAM`,
                max_by(`ST_NAM_Reliability`, `ST_NAM_PositedAt`) AS `ST_NAM_Reliability`
            FROM
                `attributes`.`ST_NAM_Scen_Namn_Annex`
            GROUP BY
                `ST_NAM_ID`
        ) a
        ON
            a.`ST_NAM_ID` = p.`ST_NAM_ID`
        WHERE
            a.`ST_NAM_Reliability` = 1
        GROUP BY
            p.`ST_NAM_ST_ID`,
            p.`ST_NAM_ChangedAt`
    ) v
    GROUP BY
        v.`ST_NAM_ST_ID`
) `NAM`
ON
    `NAM`.`ST_NAM_ST_ID` = `ST`.`ST_ID`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`ST_LOC_ST_ID`,
        max_by(a.`Metadata_ST_LOC`, a.`ST_LOC_PositedAt`) AS `Metadata_ST_LOC`,
        max_by(p.`ST_LOC_ID`, a.`ST_LOC_PositedAt`) AS `ST_LOC_ID`,
        max(a.`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
        max_by(a.`ST_LOC_Reliability`, a.`ST_LOC_PositedAt`) AS `ST_LOC_Reliability`,
        max_by(p.`ST_LOC_Checksum`, a.`ST_LOC_PositedAt`) AS `ST_LOC_Checksum`,
        max_by(p.`ST_LOC_Scen_Plats`, a.`ST_LOC_PositedAt`) AS `ST_LOC_Scen_Plats`
    FROM
        `attributes`.`ST_LOC_Scen_Plats_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `ST_LOC_ID`,
            max(`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
            max_by(`Metadata_ST_LOC`, `ST_LOC_PositedAt`) AS `Metadata_ST_LOC`,
            max_by(`ST_LOC_Reliability`, `ST_LOC_PositedAt`) AS `ST_LOC_Reliability`
        FROM
            `attributes`.`ST_LOC_Scen_Plats_Annex`
        GROUP BY
            `ST_LOC_ID`
    ) a
    ON
        a.`ST_LOC_ID` = p.`ST_LOC_ID`
    WHERE
        a.`ST_LOC_Reliability` = 1
    GROUP BY
        p.`ST_LOC_ST_ID`
) `LOC`
ON
    `LOC`.`ST_LOC_ST_ID` = `ST`.`ST_ID`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`ST_AVG_ST_ID`,
        max_by(v.`Metadata_ST_AVG`, v.`ST_AVG_ChangedAt`) AS `Metadata_ST_AVG`,
        max_by(v.`ST_AVG_ID`, v.`ST_AVG_ChangedAt`) AS `ST_AVG_ID`,
        max(v.`ST_AVG_ChangedAt`) AS `ST_AVG_ChangedAt`,
        max_by(v.`ST_AVG_PositedAt`, v.`ST_AVG_ChangedAt`) AS `ST_AVG_PositedAt`,
        max_by(v.`ST_AVG_Reliability`, v.`ST_AVG_ChangedAt`) AS `ST_AVG_Reliability`,
        max_by(k.`UTL_Utnyttjande`, v.`ST_AVG_ChangedAt`) AS `ST_AVG_UTL_Utnyttjande`,
        max_by(k.`Metadata_UTL`, v.`ST_AVG_ChangedAt`) AS `ST_AVG_Metadata_UTL`,
        max_by(v.`ST_AVG_UTL_ID`, v.`ST_AVG_ChangedAt`) AS `ST_AVG_UTL_ID`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`ST_AVG_ST_ID`,
            p.`ST_AVG_ChangedAt`,
            max_by(a.`Metadata_ST_AVG`, a.`ST_AVG_PositedAt`) AS `Metadata_ST_AVG`,
            max_by(p.`ST_AVG_ID`, a.`ST_AVG_PositedAt`) AS `ST_AVG_ID`,
            max(a.`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
            max_by(a.`ST_AVG_Reliability`, a.`ST_AVG_PositedAt`) AS `ST_AVG_Reliability`,
            max_by(p.`ST_AVG_UTL_ID`, a.`ST_AVG_PositedAt`) AS `ST_AVG_UTL_ID`
        FROM
            `attributes`.`ST_AVG_Scen_Medel_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `ST_AVG_ID`,
                max(`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
                max_by(`Metadata_ST_AVG`, `ST_AVG_PositedAt`) AS `Metadata_ST_AVG`,
                max_by(`ST_AVG_Reliability`, `ST_AVG_PositedAt`) AS `ST_AVG_Reliability`
            FROM
                `attributes`.`ST_AVG_Scen_Medel_Annex`
            GROUP BY
                `ST_AVG_ID`
        ) a
        ON
            a.`ST_AVG_ID` = p.`ST_AVG_ID`
        WHERE
            a.`ST_AVG_Reliability` = 1
        GROUP BY
            p.`ST_AVG_ST_ID`,
            p.`ST_AVG_ChangedAt`
    ) v
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = v.`ST_AVG_UTL_ID`
    GROUP BY
        v.`ST_AVG_ST_ID`
) `AVG`
ON
    `AVG`.`ST_AVG_ST_ID` = `ST`.`ST_ID`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`ST_MIN_ST_ID`,
        max_by(a.`Metadata_ST_MIN`, a.`ST_MIN_PositedAt`) AS `Metadata_ST_MIN`,
        max_by(p.`ST_MIN_ID`, a.`ST_MIN_PositedAt`) AS `ST_MIN_ID`,
        max(a.`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
        max_by(a.`ST_MIN_Reliability`, a.`ST_MIN_PositedAt`) AS `ST_MIN_Reliability`,
        max_by(k.`UTL_Utnyttjande`, a.`ST_MIN_PositedAt`) AS `ST_MIN_UTL_Utnyttjande`,
        max_by(k.`Metadata_UTL`, a.`ST_MIN_PositedAt`) AS `ST_MIN_Metadata_UTL`,
        max_by(p.`ST_MIN_UTL_ID`, a.`ST_MIN_PositedAt`) AS `ST_MIN_UTL_ID`
    FROM
        `attributes`.`ST_MIN_Scen_Minimum_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `ST_MIN_ID`,
            max(`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
            max_by(`Metadata_ST_MIN`, `ST_MIN_PositedAt`) AS `Metadata_ST_MIN`,
            max_by(`ST_MIN_Reliability`, `ST_MIN_PositedAt`) AS `ST_MIN_Reliability`
        FROM
            `attributes`.`ST_MIN_Scen_Minimum_Annex`
        GROUP BY
            `ST_MIN_ID`
    ) a
    ON
        a.`ST_MIN_ID` = p.`ST_MIN_ID`
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = p.`ST_MIN_UTL_ID`
    WHERE
        a.`ST_MIN_Reliability` = 1
    GROUP BY
        p.`ST_MIN_ST_ID`
) `MIN`
ON
    `MIN`.`ST_MIN_ST_ID` = `ST`.`ST_ID`
;
CREATE OR REPLACE VIEW `anchors`.`pST_Scen` AS
SELECT
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `ST`.`ST_ID`,
    `ST`.`Metadata_ST`,
    `NAM`.`ST_NAM_ST_ID`,
    `NAM`.`Metadata_ST_NAM`,
    `NAM`.`ST_NAM_ID`,
    `NAM`.`ST_NAM_ChangedAt`,
    `NAM`.`ST_NAM_PositedAt`,
    `NAM`.`ST_NAM_Reliability`,
    `NAM`.`ST_NAM_Scen_Namn`,
    `LOC`.`ST_LOC_ST_ID`,
    `LOC`.`Metadata_ST_LOC`,
    `LOC`.`ST_LOC_ID`,
    `LOC`.`ST_LOC_PositedAt`,
    `LOC`.`ST_LOC_Reliability`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Scen_Plats`,
    `AVG`.`ST_AVG_ST_ID`,
    `AVG`.`Metadata_ST_AVG`,
    `AVG`.`ST_AVG_ID`,
    `AVG`.`ST_AVG_ChangedAt`,
    `AVG`.`ST_AVG_PositedAt`,
    `AVG`.`ST_AVG_Reliability`,
    `AVG`.`ST_AVG_UTL_Utnyttjande`,
    `AVG`.`ST_AVG_Metadata_UTL`,
    `AVG`.`ST_AVG_UTL_ID`,
    `MIN`.`ST_MIN_ST_ID`,
    `MIN`.`Metadata_ST_MIN`,
    `MIN`.`ST_MIN_ID`,
    `MIN`.`ST_MIN_PositedAt`,
    `MIN`.`ST_MIN_Reliability`,
    `MIN`.`ST_MIN_UTL_Utnyttjande`,
    `MIN`.`ST_MIN_Metadata_UTL`,
    `MIN`.`ST_MIN_UTL_ID`
FROM
    `anchors`.`ST_Scen` `ST`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`ST_NAM_ST_ID`,
        max_by(v.`Metadata_ST_NAM`, v.`ST_NAM_ChangedAt`) AS `Metadata_ST_NAM`,
        max_by(v.`ST_NAM_ID`, v.`ST_NAM_ChangedAt`) AS `ST_NAM_ID`,
        max(v.`ST_NAM_ChangedAt`) AS `ST_NAM_ChangedAt`,
        max_by(v.`ST_NAM_PositedAt`, v.`ST_NAM_ChangedAt`) AS `ST_NAM_PositedAt`,
        max_by(v.`ST_NAM_Reliability`, v.`ST_NAM_ChangedAt`) AS `ST_NAM_Reliability`,
        max_by(v.`ST_NAM_Scen_Namn`, v.`ST_NAM_ChangedAt`) AS `ST_NAM_Scen_Namn`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`ST_NAM_ST_ID`,
            p.`ST_NAM_ChangedAt`,
            max_by(a.`Metadata_ST_NAM`, a.`ST_NAM_PositedAt`) AS `Metadata_ST_NAM`,
            max_by(p.`ST_NAM_ID`, a.`ST_NAM_PositedAt`) AS `ST_NAM_ID`,
            max(a.`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
            max_by(a.`ST_NAM_Reliability`, a.`ST_NAM_PositedAt`) AS `ST_NAM_Reliability`,
            max_by(p.`ST_NAM_Scen_Namn`, a.`ST_NAM_PositedAt`) AS `ST_NAM_Scen_Namn`
        FROM
            `attributes`.`ST_NAM_Scen_Namn_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `ST_NAM_ID`,
                max(`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
                max_by(`Metadata_ST_NAM`, `ST_NAM_PositedAt`) AS `Metadata_ST_NAM`,
                max_by(`ST_NAM_Reliability`, `ST_NAM_PositedAt`) AS `ST_NAM_Reliability`
            FROM
                `attributes`.`ST_NAM_Scen_Namn_Annex`
            GROUP BY
                `ST_NAM_ID`
        ) a
        ON
            a.`ST_NAM_ID` = p.`ST_NAM_ID`
        WHERE
            a.`ST_NAM_Reliability` = 1
        AND
            p.`ST_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        GROUP BY
            p.`ST_NAM_ST_ID`,
            p.`ST_NAM_ChangedAt`
    ) v
    GROUP BY
        v.`ST_NAM_ST_ID`
) `NAM`
ON
    `NAM`.`ST_NAM_ST_ID` = `ST`.`ST_ID`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`ST_LOC_ST_ID`,
        max_by(a.`Metadata_ST_LOC`, a.`ST_LOC_PositedAt`) AS `Metadata_ST_LOC`,
        max_by(p.`ST_LOC_ID`, a.`ST_LOC_PositedAt`) AS `ST_LOC_ID`,
        max(a.`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
        max_by(a.`ST_LOC_Reliability`, a.`ST_LOC_PositedAt`) AS `ST_LOC_Reliability`,
        max_by(p.`ST_LOC_Checksum`, a.`ST_LOC_PositedAt`) AS `ST_LOC_Checksum`,
        max_by(p.`ST_LOC_Scen_Plats`, a.`ST_LOC_PositedAt`) AS `ST_LOC_Scen_Plats`
    FROM
        `attributes`.`ST_LOC_Scen_Plats_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `ST_LOC_ID`,
            max(`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
            max_by(`Metadata_ST_LOC`, `ST_LOC_PositedAt`) AS `Metadata_ST_LOC`,
            max_by(`ST_LOC_Reliability`, `ST_LOC_PositedAt`) AS `ST_LOC_Reliability`
        FROM
            `attributes`.`ST_LOC_Scen_Plats_Annex`
        GROUP BY
            `ST_LOC_ID`
    ) a
    ON
        a.`ST_LOC_ID` = p.`ST_LOC_ID`
    WHERE
        a.`ST_LOC_Reliability` = 1
    GROUP BY
        p.`ST_LOC_ST_ID`
) `LOC`
ON
    `LOC`.`ST_LOC_ST_ID` = `ST`.`ST_ID`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`ST_AVG_ST_ID`,
        max_by(v.`Metadata_ST_AVG`, v.`ST_AVG_ChangedAt`) AS `Metadata_ST_AVG`,
        max_by(v.`ST_AVG_ID`, v.`ST_AVG_ChangedAt`) AS `ST_AVG_ID`,
        max(v.`ST_AVG_ChangedAt`) AS `ST_AVG_ChangedAt`,
        max_by(v.`ST_AVG_PositedAt`, v.`ST_AVG_ChangedAt`) AS `ST_AVG_PositedAt`,
        max_by(v.`ST_AVG_Reliability`, v.`ST_AVG_ChangedAt`) AS `ST_AVG_Reliability`,
        max_by(k.`UTL_Utnyttjande`, v.`ST_AVG_ChangedAt`) AS `ST_AVG_UTL_Utnyttjande`,
        max_by(k.`Metadata_UTL`, v.`ST_AVG_ChangedAt`) AS `ST_AVG_Metadata_UTL`,
        max_by(v.`ST_AVG_UTL_ID`, v.`ST_AVG_ChangedAt`) AS `ST_AVG_UTL_ID`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`ST_AVG_ST_ID`,
            p.`ST_AVG_ChangedAt`,
            max_by(a.`Metadata_ST_AVG`, a.`ST_AVG_PositedAt`) AS `Metadata_ST_AVG`,
            max_by(p.`ST_AVG_ID`, a.`ST_AVG_PositedAt`) AS `ST_AVG_ID`,
            max(a.`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
            max_by(a.`ST_AVG_Reliability`, a.`ST_AVG_PositedAt`) AS `ST_AVG_Reliability`,
            max_by(p.`ST_AVG_UTL_ID`, a.`ST_AVG_PositedAt`) AS `ST_AVG_UTL_ID`
        FROM
            `attributes`.`ST_AVG_Scen_Medel_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `ST_AVG_ID`,
                max(`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
                max_by(`Metadata_ST_AVG`, `ST_AVG_PositedAt`) AS `Metadata_ST_AVG`,
                max_by(`ST_AVG_Reliability`, `ST_AVG_PositedAt`) AS `ST_AVG_Reliability`
            FROM
                `attributes`.`ST_AVG_Scen_Medel_Annex`
            GROUP BY
                `ST_AVG_ID`
        ) a
        ON
            a.`ST_AVG_ID` = p.`ST_AVG_ID`
        WHERE
            a.`ST_AVG_Reliability` = 1
        AND
            p.`ST_AVG_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        GROUP BY
            p.`ST_AVG_ST_ID`,
            p.`ST_AVG_ChangedAt`
    ) v
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = v.`ST_AVG_UTL_ID`
    GROUP BY
        v.`ST_AVG_ST_ID`
) `AVG`
ON
    `AVG`.`ST_AVG_ST_ID` = `ST`.`ST_ID`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`ST_MIN_ST_ID`,
        max_by(a.`Metadata_ST_MIN`, a.`ST_MIN_PositedAt`) AS `Metadata_ST_MIN`,
        max_by(p.`ST_MIN_ID`, a.`ST_MIN_PositedAt`) AS `ST_MIN_ID`,
        max(a.`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
        max_by(a.`ST_MIN_Reliability`, a.`ST_MIN_PositedAt`) AS `ST_MIN_Reliability`,
        max_by(k.`UTL_Utnyttjande`, a.`ST_MIN_PositedAt`) AS `ST_MIN_UTL_Utnyttjande`,
        max_by(k.`Metadata_UTL`, a.`ST_MIN_PositedAt`) AS `ST_MIN_Metadata_UTL`,
        max_by(p.`ST_MIN_UTL_ID`, a.`ST_MIN_PositedAt`) AS `ST_MIN_UTL_ID`
    FROM
        `attributes`.`ST_MIN_Scen_Minimum_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `ST_MIN_ID`,
            max(`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
            max_by(`Metadata_ST_MIN`, `ST_MIN_PositedAt`) AS `Metadata_ST_MIN`,
            max_by(`ST_MIN_Reliability`, `ST_MIN_PositedAt`) AS `ST_MIN_Reliability`
        FROM
            `attributes`.`ST_MIN_Scen_Minimum_Annex`
        GROUP BY
            `ST_MIN_ID`
    ) a
    ON
        a.`ST_MIN_ID` = p.`ST_MIN_ID`
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = p.`ST_MIN_UTL_ID`
    WHERE
        a.`ST_MIN_Reliability` = 1
    GROUP BY
        p.`ST_MIN_ST_ID`
) `MIN`
ON
    `MIN`.`ST_MIN_ST_ID` = `ST`.`ST_ID`
;
CREATE OR REPLACE VIEW `anchors`.`nST_Scen` AS
SELECT
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `ST`.`ST_ID`,
    `ST`.`Metadata_ST`,
    `NAM`.`ST_NAM_ST_ID`,
    `NAM`.`Metadata_ST_NAM`,
    `NAM`.`ST_NAM_ID`,
    `NAM`.`ST_NAM_ChangedAt`,
    `NAM`.`ST_NAM_PositedAt`,
    `NAM`.`ST_NAM_Reliability`,
    `NAM`.`ST_NAM_Scen_Namn`,
    `LOC`.`ST_LOC_ST_ID`,
    `LOC`.`Metadata_ST_LOC`,
    `LOC`.`ST_LOC_ID`,
    `LOC`.`ST_LOC_PositedAt`,
    `LOC`.`ST_LOC_Reliability`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Scen_Plats`,
    `AVG`.`ST_AVG_ST_ID`,
    `AVG`.`Metadata_ST_AVG`,
    `AVG`.`ST_AVG_ID`,
    `AVG`.`ST_AVG_ChangedAt`,
    `AVG`.`ST_AVG_PositedAt`,
    `AVG`.`ST_AVG_Reliability`,
    `AVG`.`ST_AVG_UTL_Utnyttjande`,
    `AVG`.`ST_AVG_Metadata_UTL`,
    `AVG`.`ST_AVG_UTL_ID`,
    `MIN`.`ST_MIN_ST_ID`,
    `MIN`.`Metadata_ST_MIN`,
    `MIN`.`ST_MIN_ID`,
    `MIN`.`ST_MIN_PositedAt`,
    `MIN`.`ST_MIN_Reliability`,
    `MIN`.`ST_MIN_UTL_Utnyttjande`,
    `MIN`.`ST_MIN_Metadata_UTL`,
    `MIN`.`ST_MIN_UTL_ID`
FROM
    `anchors`.`ST_Scen` `ST`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`ST_NAM_ST_ID`,
        max_by(v.`Metadata_ST_NAM`, v.`ST_NAM_ChangedAt`) AS `Metadata_ST_NAM`,
        max_by(v.`ST_NAM_ID`, v.`ST_NAM_ChangedAt`) AS `ST_NAM_ID`,
        max(v.`ST_NAM_ChangedAt`) AS `ST_NAM_ChangedAt`,
        max_by(v.`ST_NAM_PositedAt`, v.`ST_NAM_ChangedAt`) AS `ST_NAM_PositedAt`,
        max_by(v.`ST_NAM_Reliability`, v.`ST_NAM_ChangedAt`) AS `ST_NAM_Reliability`,
        max_by(v.`ST_NAM_Scen_Namn`, v.`ST_NAM_ChangedAt`) AS `ST_NAM_Scen_Namn`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`ST_NAM_ST_ID`,
            p.`ST_NAM_ChangedAt`,
            max_by(a.`Metadata_ST_NAM`, a.`ST_NAM_PositedAt`) AS `Metadata_ST_NAM`,
            max_by(p.`ST_NAM_ID`, a.`ST_NAM_PositedAt`) AS `ST_NAM_ID`,
            max(a.`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
            max_by(a.`ST_NAM_Reliability`, a.`ST_NAM_PositedAt`) AS `ST_NAM_Reliability`,
            max_by(p.`ST_NAM_Scen_Namn`, a.`ST_NAM_PositedAt`) AS `ST_NAM_Scen_Namn`
        FROM
            `attributes`.`ST_NAM_Scen_Namn_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `ST_NAM_ID`,
                max(`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
                max_by(`Metadata_ST_NAM`, `ST_NAM_PositedAt`) AS `Metadata_ST_NAM`,
                max_by(`ST_NAM_Reliability`, `ST_NAM_PositedAt`) AS `ST_NAM_Reliability`
            FROM
                `attributes`.`ST_NAM_Scen_Namn_Annex`
            GROUP BY
                `ST_NAM_ID`
        ) a
        ON
            a.`ST_NAM_ID` = p.`ST_NAM_ID`
        WHERE
            a.`ST_NAM_Reliability` = 1
        AND
            p.`ST_NAM_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        GROUP BY
            p.`ST_NAM_ST_ID`,
            p.`ST_NAM_ChangedAt`
    ) v
    GROUP BY
        v.`ST_NAM_ST_ID`
) `NAM`
ON
    `NAM`.`ST_NAM_ST_ID` = `ST`.`ST_ID`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`ST_LOC_ST_ID`,
        max_by(a.`Metadata_ST_LOC`, a.`ST_LOC_PositedAt`) AS `Metadata_ST_LOC`,
        max_by(p.`ST_LOC_ID`, a.`ST_LOC_PositedAt`) AS `ST_LOC_ID`,
        max(a.`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
        max_by(a.`ST_LOC_Reliability`, a.`ST_LOC_PositedAt`) AS `ST_LOC_Reliability`,
        max_by(p.`ST_LOC_Checksum`, a.`ST_LOC_PositedAt`) AS `ST_LOC_Checksum`,
        max_by(p.`ST_LOC_Scen_Plats`, a.`ST_LOC_PositedAt`) AS `ST_LOC_Scen_Plats`
    FROM
        `attributes`.`ST_LOC_Scen_Plats_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `ST_LOC_ID`,
            max(`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
            max_by(`Metadata_ST_LOC`, `ST_LOC_PositedAt`) AS `Metadata_ST_LOC`,
            max_by(`ST_LOC_Reliability`, `ST_LOC_PositedAt`) AS `ST_LOC_Reliability`
        FROM
            `attributes`.`ST_LOC_Scen_Plats_Annex`
        GROUP BY
            `ST_LOC_ID`
    ) a
    ON
        a.`ST_LOC_ID` = p.`ST_LOC_ID`
    WHERE
        a.`ST_LOC_Reliability` = 1
    GROUP BY
        p.`ST_LOC_ST_ID`
) `LOC`
ON
    `LOC`.`ST_LOC_ST_ID` = `ST`.`ST_ID`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`ST_AVG_ST_ID`,
        max_by(v.`Metadata_ST_AVG`, v.`ST_AVG_ChangedAt`) AS `Metadata_ST_AVG`,
        max_by(v.`ST_AVG_ID`, v.`ST_AVG_ChangedAt`) AS `ST_AVG_ID`,
        max(v.`ST_AVG_ChangedAt`) AS `ST_AVG_ChangedAt`,
        max_by(v.`ST_AVG_PositedAt`, v.`ST_AVG_ChangedAt`) AS `ST_AVG_PositedAt`,
        max_by(v.`ST_AVG_Reliability`, v.`ST_AVG_ChangedAt`) AS `ST_AVG_Reliability`,
        max_by(k.`UTL_Utnyttjande`, v.`ST_AVG_ChangedAt`) AS `ST_AVG_UTL_Utnyttjande`,
        max_by(k.`Metadata_UTL`, v.`ST_AVG_ChangedAt`) AS `ST_AVG_Metadata_UTL`,
        max_by(v.`ST_AVG_UTL_ID`, v.`ST_AVG_ChangedAt`) AS `ST_AVG_UTL_ID`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`ST_AVG_ST_ID`,
            p.`ST_AVG_ChangedAt`,
            max_by(a.`Metadata_ST_AVG`, a.`ST_AVG_PositedAt`) AS `Metadata_ST_AVG`,
            max_by(p.`ST_AVG_ID`, a.`ST_AVG_PositedAt`) AS `ST_AVG_ID`,
            max(a.`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
            max_by(a.`ST_AVG_Reliability`, a.`ST_AVG_PositedAt`) AS `ST_AVG_Reliability`,
            max_by(p.`ST_AVG_UTL_ID`, a.`ST_AVG_PositedAt`) AS `ST_AVG_UTL_ID`
        FROM
            `attributes`.`ST_AVG_Scen_Medel_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `ST_AVG_ID`,
                max(`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
                max_by(`Metadata_ST_AVG`, `ST_AVG_PositedAt`) AS `Metadata_ST_AVG`,
                max_by(`ST_AVG_Reliability`, `ST_AVG_PositedAt`) AS `ST_AVG_Reliability`
            FROM
                `attributes`.`ST_AVG_Scen_Medel_Annex`
            GROUP BY
                `ST_AVG_ID`
        ) a
        ON
            a.`ST_AVG_ID` = p.`ST_AVG_ID`
        WHERE
            a.`ST_AVG_Reliability` = 1
        AND
            p.`ST_AVG_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        GROUP BY
            p.`ST_AVG_ST_ID`,
            p.`ST_AVG_ChangedAt`
    ) v
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = v.`ST_AVG_UTL_ID`
    GROUP BY
        v.`ST_AVG_ST_ID`
) `AVG`
ON
    `AVG`.`ST_AVG_ST_ID` = `ST`.`ST_ID`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`ST_MIN_ST_ID`,
        max_by(a.`Metadata_ST_MIN`, a.`ST_MIN_PositedAt`) AS `Metadata_ST_MIN`,
        max_by(p.`ST_MIN_ID`, a.`ST_MIN_PositedAt`) AS `ST_MIN_ID`,
        max(a.`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
        max_by(a.`ST_MIN_Reliability`, a.`ST_MIN_PositedAt`) AS `ST_MIN_Reliability`,
        max_by(k.`UTL_Utnyttjande`, a.`ST_MIN_PositedAt`) AS `ST_MIN_UTL_Utnyttjande`,
        max_by(k.`Metadata_UTL`, a.`ST_MIN_PositedAt`) AS `ST_MIN_Metadata_UTL`,
        max_by(p.`ST_MIN_UTL_ID`, a.`ST_MIN_PositedAt`) AS `ST_MIN_UTL_ID`
    FROM
        `attributes`.`ST_MIN_Scen_Minimum_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `ST_MIN_ID`,
            max(`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
            max_by(`Metadata_ST_MIN`, `ST_MIN_PositedAt`) AS `Metadata_ST_MIN`,
            max_by(`ST_MIN_Reliability`, `ST_MIN_PositedAt`) AS `ST_MIN_Reliability`
        FROM
            `attributes`.`ST_MIN_Scen_Minimum_Annex`
        GROUP BY
            `ST_MIN_ID`
    ) a
    ON
        a.`ST_MIN_ID` = p.`ST_MIN_ID`
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = p.`ST_MIN_UTL_ID`
    WHERE
        a.`ST_MIN_Reliability` = 1
    GROUP BY
        p.`ST_MIN_ST_ID`
) `MIN`
ON
    `MIN`.`ST_MIN_ST_ID` = `ST`.`ST_ID`
;
-- the difference perspective: each change in the interval, with what is known now to be in effect then, every posit
-- joined with the changing time until which it holds, when the next one does
CREATE OR REPLACE VIEW `anchors`.`dST_Scen` AS
SELECT
    timepoints.`inspectedTimepoint`,
    timepoints.`mnemonic`,
    `ST`.`ST_ID`,
    `ST`.`Metadata_ST`,
    `NAM`.`ST_NAM_ST_ID`,
    `NAM`.`Metadata_ST_NAM`,
    `NAM`.`ST_NAM_ID`,
    `NAM`.`ST_NAM_ChangedAt`,
    `NAM`.`ST_NAM_PositedAt`,
    `NAM`.`ST_NAM_Reliability`,
    `NAM`.`ST_NAM_Scen_Namn`,
    `LOC`.`ST_LOC_ST_ID`,
    `LOC`.`Metadata_ST_LOC`,
    `LOC`.`ST_LOC_ID`,
    `LOC`.`ST_LOC_PositedAt`,
    `LOC`.`ST_LOC_Reliability`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Scen_Plats`,
    `AVG`.`ST_AVG_ST_ID`,
    `AVG`.`Metadata_ST_AVG`,
    `AVG`.`ST_AVG_ID`,
    `AVG`.`ST_AVG_ChangedAt`,
    `AVG`.`ST_AVG_PositedAt`,
    `AVG`.`ST_AVG_Reliability`,
    `kAVG`.`UTL_Utnyttjande` AS `ST_AVG_UTL_Utnyttjande`,
    `kAVG`.`Metadata_UTL` AS `ST_AVG_Metadata_UTL`,
    `AVG`.`ST_AVG_UTL_ID`,
    `MIN`.`ST_MIN_ST_ID`,
    `MIN`.`Metadata_ST_MIN`,
    `MIN`.`ST_MIN_ID`,
    `MIN`.`ST_MIN_PositedAt`,
    `MIN`.`ST_MIN_Reliability`,
    `kMIN`.`UTL_Utnyttjande` AS `ST_MIN_UTL_Utnyttjande`,
    `kMIN`.`Metadata_UTL` AS `ST_MIN_Metadata_UTL`,
    `MIN`.`ST_MIN_UTL_ID`
FROM (
    SELECT DISTINCT
        h.`ST_NAM_ST_ID` AS `ST_ID`,
        CAST(h.`ST_NAM_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'NAM' AS `mnemonic`
    FROM
        `attributes`.`ST_NAM_Scen_Namn_Posit` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%NAM%')
    AND
        h.`ST_NAM_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
    UNION
    SELECT DISTINCT
        h.`ST_AVG_ST_ID` AS `ST_ID`,
        CAST(h.`ST_AVG_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'AVG' AS `mnemonic`
    FROM
        `attributes`.`ST_AVG_Scen_Medel_Posit` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%AVG%')
    AND
        h.`ST_AVG_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
) timepoints
JOIN
    `anchors`.`ST_Scen` `ST`
ON
    `ST`.`ST_ID` = timepoints.`ST_ID`
LEFT JOIN (
    SELECT
        v.*,
        lead(v.`ST_NAM_ChangedAt`) OVER (
            PARTITION BY v.`ST_NAM_ST_ID`
            ORDER BY v.`ST_NAM_ChangedAt`
        ) AS `until`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`ST_NAM_ST_ID`,
            p.`ST_NAM_ChangedAt`,
            max_by(a.`Metadata_ST_NAM`, a.`ST_NAM_PositedAt`) AS `Metadata_ST_NAM`,
            max_by(p.`ST_NAM_ID`, a.`ST_NAM_PositedAt`) AS `ST_NAM_ID`,
            max(a.`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
            max_by(a.`ST_NAM_Reliability`, a.`ST_NAM_PositedAt`) AS `ST_NAM_Reliability`,
            max_by(p.`ST_NAM_Scen_Namn`, a.`ST_NAM_PositedAt`) AS `ST_NAM_Scen_Namn`
        FROM
            `attributes`.`ST_NAM_Scen_Namn_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `ST_NAM_ID`,
                max(`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
                max_by(`Metadata_ST_NAM`, `ST_NAM_PositedAt`) AS `Metadata_ST_NAM`,
                max_by(`ST_NAM_Reliability`, `ST_NAM_PositedAt`) AS `ST_NAM_Reliability`
            FROM
                `attributes`.`ST_NAM_Scen_Namn_Annex`
            GROUP BY
                `ST_NAM_ID`
        ) a
        ON
            a.`ST_NAM_ID` = p.`ST_NAM_ID`
        WHERE
            a.`ST_NAM_Reliability` = 1
        GROUP BY
            p.`ST_NAM_ST_ID`,
            p.`ST_NAM_ChangedAt`
    ) v
) `NAM`
ON
    `NAM`.`ST_NAM_ST_ID` = `ST`.`ST_ID`
AND
    `NAM`.`ST_NAM_ChangedAt` <= CAST(timepoints.`inspectedTimepoint` AS datetime)
AND (
    `NAM`.`until` IS NULL
OR
    `NAM`.`until` > CAST(timepoints.`inspectedTimepoint` AS datetime)
)
LEFT JOIN (
    -- the posit asserted for each anchor, the one posited last
    SELECT
        p.`ST_LOC_ST_ID`,
        max_by(a.`Metadata_ST_LOC`, a.`ST_LOC_PositedAt`) AS `Metadata_ST_LOC`,
        max_by(p.`ST_LOC_ID`, a.`ST_LOC_PositedAt`) AS `ST_LOC_ID`,
        max(a.`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
        max_by(a.`ST_LOC_Reliability`, a.`ST_LOC_PositedAt`) AS `ST_LOC_Reliability`,
        max_by(p.`ST_LOC_Checksum`, a.`ST_LOC_PositedAt`) AS `ST_LOC_Checksum`,
        max_by(p.`ST_LOC_Scen_Plats`, a.`ST_LOC_PositedAt`) AS `ST_LOC_Scen_Plats`
    FROM
        `attributes`.`ST_LOC_Scen_Plats_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `ST_LOC_ID`,
            max(`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
            max_by(`Metadata_ST_LOC`, `ST_LOC_PositedAt`) AS `Metadata_ST_LOC`,
            max_by(`ST_LOC_Reliability`, `ST_LOC_PositedAt`) AS `ST_LOC_Reliability`
        FROM
            `attributes`.`ST_LOC_Scen_Plats_Annex`
        GROUP BY
            `ST_LOC_ID`
    ) a
    ON
        a.`ST_LOC_ID` = p.`ST_LOC_ID`
    WHERE
        a.`ST_LOC_Reliability` = 1
    GROUP BY
        p.`ST_LOC_ST_ID`
) `LOC`
ON
    `LOC`.`ST_LOC_ST_ID` = `ST`.`ST_ID`
LEFT JOIN (
    SELECT
        v.*,
        lead(v.`ST_AVG_ChangedAt`) OVER (
            PARTITION BY v.`ST_AVG_ST_ID`
            ORDER BY v.`ST_AVG_ChangedAt`
        ) AS `until`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`ST_AVG_ST_ID`,
            p.`ST_AVG_ChangedAt`,
            max_by(a.`Metadata_ST_AVG`, a.`ST_AVG_PositedAt`) AS `Metadata_ST_AVG`,
            max_by(p.`ST_AVG_ID`, a.`ST_AVG_PositedAt`) AS `ST_AVG_ID`,
            max(a.`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
            max_by(a.`ST_AVG_Reliability`, a.`ST_AVG_PositedAt`) AS `ST_AVG_Reliability`,
            max_by(p.`ST_AVG_UTL_ID`, a.`ST_AVG_PositedAt`) AS `ST_AVG_UTL_ID`
        FROM
            `attributes`.`ST_AVG_Scen_Medel_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `ST_AVG_ID`,
                max(`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
                max_by(`Metadata_ST_AVG`, `ST_AVG_PositedAt`) AS `Metadata_ST_AVG`,
                max_by(`ST_AVG_Reliability`, `ST_AVG_PositedAt`) AS `ST_AVG_Reliability`
            FROM
                `attributes`.`ST_AVG_Scen_Medel_Annex`
            GROUP BY
                `ST_AVG_ID`
        ) a
        ON
            a.`ST_AVG_ID` = p.`ST_AVG_ID`
        WHERE
            a.`ST_AVG_Reliability` = 1
        GROUP BY
            p.`ST_AVG_ST_ID`,
            p.`ST_AVG_ChangedAt`
    ) v
) `AVG`
ON
    `AVG`.`ST_AVG_ST_ID` = `ST`.`ST_ID`
AND
    `AVG`.`ST_AVG_ChangedAt` <= CAST(timepoints.`inspectedTimepoint` AS datetime)
AND (
    `AVG`.`until` IS NULL
OR
    `AVG`.`until` > CAST(timepoints.`inspectedTimepoint` AS datetime)
)
LEFT JOIN
    `knots`.`UTL_Utnyttjande` `kAVG`
ON
    `kAVG`.`UTL_ID` = `AVG`.`ST_AVG_UTL_ID`
LEFT JOIN (
    -- the posit asserted for each anchor, the one posited last
    SELECT
        p.`ST_MIN_ST_ID`,
        max_by(a.`Metadata_ST_MIN`, a.`ST_MIN_PositedAt`) AS `Metadata_ST_MIN`,
        max_by(p.`ST_MIN_ID`, a.`ST_MIN_PositedAt`) AS `ST_MIN_ID`,
        max(a.`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
        max_by(a.`ST_MIN_Reliability`, a.`ST_MIN_PositedAt`) AS `ST_MIN_Reliability`,
        max_by(p.`ST_MIN_UTL_ID`, a.`ST_MIN_PositedAt`) AS `ST_MIN_UTL_ID`
    FROM
        `attributes`.`ST_MIN_Scen_Minimum_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `ST_MIN_ID`,
            max(`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
            max_by(`Metadata_ST_MIN`, `ST_MIN_PositedAt`) AS `Metadata_ST_MIN`,
            max_by(`ST_MIN_Reliability`, `ST_MIN_PositedAt`) AS `ST_MIN_Reliability`
        FROM
            `attributes`.`ST_MIN_Scen_Minimum_Annex`
        GROUP BY
            `ST_MIN_ID`
    ) a
    ON
        a.`ST_MIN_ID` = p.`ST_MIN_ID`
    WHERE
        a.`ST_MIN_Reliability` = 1
    GROUP BY
        p.`ST_MIN_ST_ID`
) `MIN`
ON
    `MIN`.`ST_MIN_ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `knots`.`UTL_Utnyttjande` `kMIN`
ON
    `kMIN`.`UTL_ID` = `MIN`.`ST_MIN_UTL_ID`
;
CREATE OR REPLACE VIEW `anchors`.`tAC_Skådespelare` AS
SELECT
    `AC`.`AC_ID`,
    `AC`.`Metadata_AC`,
    `NAM`.`AC_NAM_AC_ID`,
    `NAM`.`Metadata_AC_NAM`,
    `NAM`.`AC_NAM_ID`,
    `NAM`.`AC_NAM_ChangedAt`,
    `NAM`.`AC_NAM_PositedAt`,
    `NAM`.`AC_NAM_Reliability`,
    `NAM`.`AC_NAM_Skådespelare_Namn`,
    `GEN`.`AC_GEN_AC_ID`,
    `GEN`.`Metadata_AC_GEN`,
    `GEN`.`AC_GEN_ID`,
    `GEN`.`AC_GEN_PositedAt`,
    `GEN`.`AC_GEN_Reliability`,
    `GEN`.`AC_GEN_GEN_Checksum`,
    `GEN`.`AC_GEN_GEN_Kön`,
    `GEN`.`AC_GEN_Metadata_GEN`,
    `GEN`.`AC_GEN_GEN_ID`,
    `PLV`.`AC_PLV_AC_ID`,
    `PLV`.`Metadata_AC_PLV`,
    `PLV`.`AC_PLV_ID`,
    `PLV`.`AC_PLV_ChangedAt`,
    `PLV`.`AC_PLV_PositedAt`,
    `PLV`.`AC_PLV_Reliability`,
    `PLV`.`AC_PLV_PLV_Checksum`,
    `PLV`.`AC_PLV_PLV_Yrkesnivå`,
    `PLV`.`AC_PLV_Metadata_PLV`,
    `PLV`.`AC_PLV_PLV_ID`
FROM
    `anchors`.`AC_Skådespelare` `AC`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`AC_NAM_AC_ID`,
        max_by(v.`Metadata_AC_NAM`, v.`AC_NAM_ChangedAt`) AS `Metadata_AC_NAM`,
        max_by(v.`AC_NAM_ID`, v.`AC_NAM_ChangedAt`) AS `AC_NAM_ID`,
        max(v.`AC_NAM_ChangedAt`) AS `AC_NAM_ChangedAt`,
        max_by(v.`AC_NAM_PositedAt`, v.`AC_NAM_ChangedAt`) AS `AC_NAM_PositedAt`,
        max_by(v.`AC_NAM_Reliability`, v.`AC_NAM_ChangedAt`) AS `AC_NAM_Reliability`,
        max_by(v.`AC_NAM_Skådespelare_Namn`, v.`AC_NAM_ChangedAt`) AS `AC_NAM_Skådespelare_Namn`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`AC_NAM_AC_ID`,
            p.`AC_NAM_ChangedAt`,
            max_by(a.`Metadata_AC_NAM`, a.`AC_NAM_PositedAt`) AS `Metadata_AC_NAM`,
            max_by(p.`AC_NAM_ID`, a.`AC_NAM_PositedAt`) AS `AC_NAM_ID`,
            max(a.`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
            max_by(a.`AC_NAM_Reliability`, a.`AC_NAM_PositedAt`) AS `AC_NAM_Reliability`,
            max_by(p.`AC_NAM_Skådespelare_Namn`, a.`AC_NAM_PositedAt`) AS `AC_NAM_Skådespelare_Namn`
        FROM
            `attributes`.`AC_NAM_Skådespelare_Namn_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `AC_NAM_ID`,
                max(`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
                max_by(`Metadata_AC_NAM`, `AC_NAM_PositedAt`) AS `Metadata_AC_NAM`,
                max_by(`AC_NAM_Reliability`, `AC_NAM_PositedAt`) AS `AC_NAM_Reliability`
            FROM
                `attributes`.`AC_NAM_Skådespelare_Namn_Annex`
            WHERE
                `AC_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
            GROUP BY
                `AC_NAM_ID`
        ) a
        ON
            a.`AC_NAM_ID` = p.`AC_NAM_ID`
        WHERE
            a.`AC_NAM_Reliability` = 1
        AND
            p.`AC_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        GROUP BY
            p.`AC_NAM_AC_ID`,
            p.`AC_NAM_ChangedAt`
    ) v
    GROUP BY
        v.`AC_NAM_AC_ID`
) `NAM`
ON
    `NAM`.`AC_NAM_AC_ID` = `AC`.`AC_ID`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`AC_GEN_AC_ID`,
        max_by(a.`Metadata_AC_GEN`, a.`AC_GEN_PositedAt`) AS `Metadata_AC_GEN`,
        max_by(p.`AC_GEN_ID`, a.`AC_GEN_PositedAt`) AS `AC_GEN_ID`,
        max(a.`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
        max_by(a.`AC_GEN_Reliability`, a.`AC_GEN_PositedAt`) AS `AC_GEN_Reliability`,
        max_by(k.`GEN_Checksum`, a.`AC_GEN_PositedAt`) AS `AC_GEN_GEN_Checksum`,
        max_by(k.`GEN_Kön`, a.`AC_GEN_PositedAt`) AS `AC_GEN_GEN_Kön`,
        max_by(k.`Metadata_GEN`, a.`AC_GEN_PositedAt`) AS `AC_GEN_Metadata_GEN`,
        max_by(p.`AC_GEN_GEN_ID`, a.`AC_GEN_PositedAt`) AS `AC_GEN_GEN_ID`
    FROM
        `attributes`.`AC_GEN_Skådespelare_Kön_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `AC_GEN_ID`,
            max(`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
            max_by(`Metadata_AC_GEN`, `AC_GEN_PositedAt`) AS `Metadata_AC_GEN`,
            max_by(`AC_GEN_Reliability`, `AC_GEN_PositedAt`) AS `AC_GEN_Reliability`
        FROM
            `attributes`.`AC_GEN_Skådespelare_Kön_Annex`
        WHERE
            `AC_GEN_PositedAt` <= CAST(@positingTimepoint AS datetime)
        GROUP BY
            `AC_GEN_ID`
    ) a
    ON
        a.`AC_GEN_ID` = p.`AC_GEN_ID`
    LEFT JOIN
        `knots`.`GEN_Kön` k
    ON
        k.`GEN_ID` = p.`AC_GEN_GEN_ID`
    WHERE
        a.`AC_GEN_Reliability` = 1
    GROUP BY
        p.`AC_GEN_AC_ID`
) `GEN`
ON
    `GEN`.`AC_GEN_AC_ID` = `AC`.`AC_ID`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`AC_PLV_AC_ID`,
        max_by(v.`Metadata_AC_PLV`, v.`AC_PLV_ChangedAt`) AS `Metadata_AC_PLV`,
        max_by(v.`AC_PLV_ID`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_ID`,
        max(v.`AC_PLV_ChangedAt`) AS `AC_PLV_ChangedAt`,
        max_by(v.`AC_PLV_PositedAt`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_PositedAt`,
        max_by(v.`AC_PLV_Reliability`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_Reliability`,
        max_by(k.`PLV_Checksum`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_Checksum`,
        max_by(k.`PLV_Yrkesnivå`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_Yrkesnivå`,
        max_by(k.`Metadata_PLV`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_Metadata_PLV`,
        max_by(v.`AC_PLV_PLV_ID`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_ID`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`AC_PLV_AC_ID`,
            p.`AC_PLV_ChangedAt`,
            max_by(a.`Metadata_AC_PLV`, a.`AC_PLV_PositedAt`) AS `Metadata_AC_PLV`,
            max_by(p.`AC_PLV_ID`, a.`AC_PLV_PositedAt`) AS `AC_PLV_ID`,
            max(a.`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
            max_by(a.`AC_PLV_Reliability`, a.`AC_PLV_PositedAt`) AS `AC_PLV_Reliability`,
            max_by(p.`AC_PLV_PLV_ID`, a.`AC_PLV_PositedAt`) AS `AC_PLV_PLV_ID`
        FROM
            `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `AC_PLV_ID`,
                max(`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
                max_by(`Metadata_AC_PLV`, `AC_PLV_PositedAt`) AS `Metadata_AC_PLV`,
                max_by(`AC_PLV_Reliability`, `AC_PLV_PositedAt`) AS `AC_PLV_Reliability`
            FROM
                `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Annex`
            WHERE
                `AC_PLV_PositedAt` <= CAST(@positingTimepoint AS datetime)
            GROUP BY
                `AC_PLV_ID`
        ) a
        ON
            a.`AC_PLV_ID` = p.`AC_PLV_ID`
        WHERE
            a.`AC_PLV_Reliability` = 1
        AND
            p.`AC_PLV_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        GROUP BY
            p.`AC_PLV_AC_ID`,
            p.`AC_PLV_ChangedAt`
    ) v
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = v.`AC_PLV_PLV_ID`
    GROUP BY
        v.`AC_PLV_AC_ID`
) `PLV`
ON
    `PLV`.`AC_PLV_AC_ID` = `AC`.`AC_ID`
;
CREATE OR REPLACE VIEW `anchors`.`lAC_Skådespelare` AS
SELECT
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `AC`.`AC_ID`,
    `AC`.`Metadata_AC`,
    `NAM`.`AC_NAM_AC_ID`,
    `NAM`.`Metadata_AC_NAM`,
    `NAM`.`AC_NAM_ID`,
    `NAM`.`AC_NAM_ChangedAt`,
    `NAM`.`AC_NAM_PositedAt`,
    `NAM`.`AC_NAM_Reliability`,
    `NAM`.`AC_NAM_Skådespelare_Namn`,
    `GEN`.`AC_GEN_AC_ID`,
    `GEN`.`Metadata_AC_GEN`,
    `GEN`.`AC_GEN_ID`,
    `GEN`.`AC_GEN_PositedAt`,
    `GEN`.`AC_GEN_Reliability`,
    `GEN`.`AC_GEN_GEN_Checksum`,
    `GEN`.`AC_GEN_GEN_Kön`,
    `GEN`.`AC_GEN_Metadata_GEN`,
    `GEN`.`AC_GEN_GEN_ID`,
    `PLV`.`AC_PLV_AC_ID`,
    `PLV`.`Metadata_AC_PLV`,
    `PLV`.`AC_PLV_ID`,
    `PLV`.`AC_PLV_ChangedAt`,
    `PLV`.`AC_PLV_PositedAt`,
    `PLV`.`AC_PLV_Reliability`,
    `PLV`.`AC_PLV_PLV_Checksum`,
    `PLV`.`AC_PLV_PLV_Yrkesnivå`,
    `PLV`.`AC_PLV_Metadata_PLV`,
    `PLV`.`AC_PLV_PLV_ID`
FROM
    `anchors`.`AC_Skådespelare` `AC`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`AC_NAM_AC_ID`,
        max_by(v.`Metadata_AC_NAM`, v.`AC_NAM_ChangedAt`) AS `Metadata_AC_NAM`,
        max_by(v.`AC_NAM_ID`, v.`AC_NAM_ChangedAt`) AS `AC_NAM_ID`,
        max(v.`AC_NAM_ChangedAt`) AS `AC_NAM_ChangedAt`,
        max_by(v.`AC_NAM_PositedAt`, v.`AC_NAM_ChangedAt`) AS `AC_NAM_PositedAt`,
        max_by(v.`AC_NAM_Reliability`, v.`AC_NAM_ChangedAt`) AS `AC_NAM_Reliability`,
        max_by(v.`AC_NAM_Skådespelare_Namn`, v.`AC_NAM_ChangedAt`) AS `AC_NAM_Skådespelare_Namn`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`AC_NAM_AC_ID`,
            p.`AC_NAM_ChangedAt`,
            max_by(a.`Metadata_AC_NAM`, a.`AC_NAM_PositedAt`) AS `Metadata_AC_NAM`,
            max_by(p.`AC_NAM_ID`, a.`AC_NAM_PositedAt`) AS `AC_NAM_ID`,
            max(a.`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
            max_by(a.`AC_NAM_Reliability`, a.`AC_NAM_PositedAt`) AS `AC_NAM_Reliability`,
            max_by(p.`AC_NAM_Skådespelare_Namn`, a.`AC_NAM_PositedAt`) AS `AC_NAM_Skådespelare_Namn`
        FROM
            `attributes`.`AC_NAM_Skådespelare_Namn_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `AC_NAM_ID`,
                max(`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
                max_by(`Metadata_AC_NAM`, `AC_NAM_PositedAt`) AS `Metadata_AC_NAM`,
                max_by(`AC_NAM_Reliability`, `AC_NAM_PositedAt`) AS `AC_NAM_Reliability`
            FROM
                `attributes`.`AC_NAM_Skådespelare_Namn_Annex`
            GROUP BY
                `AC_NAM_ID`
        ) a
        ON
            a.`AC_NAM_ID` = p.`AC_NAM_ID`
        WHERE
            a.`AC_NAM_Reliability` = 1
        GROUP BY
            p.`AC_NAM_AC_ID`,
            p.`AC_NAM_ChangedAt`
    ) v
    GROUP BY
        v.`AC_NAM_AC_ID`
) `NAM`
ON
    `NAM`.`AC_NAM_AC_ID` = `AC`.`AC_ID`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`AC_GEN_AC_ID`,
        max_by(a.`Metadata_AC_GEN`, a.`AC_GEN_PositedAt`) AS `Metadata_AC_GEN`,
        max_by(p.`AC_GEN_ID`, a.`AC_GEN_PositedAt`) AS `AC_GEN_ID`,
        max(a.`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
        max_by(a.`AC_GEN_Reliability`, a.`AC_GEN_PositedAt`) AS `AC_GEN_Reliability`,
        max_by(k.`GEN_Checksum`, a.`AC_GEN_PositedAt`) AS `AC_GEN_GEN_Checksum`,
        max_by(k.`GEN_Kön`, a.`AC_GEN_PositedAt`) AS `AC_GEN_GEN_Kön`,
        max_by(k.`Metadata_GEN`, a.`AC_GEN_PositedAt`) AS `AC_GEN_Metadata_GEN`,
        max_by(p.`AC_GEN_GEN_ID`, a.`AC_GEN_PositedAt`) AS `AC_GEN_GEN_ID`
    FROM
        `attributes`.`AC_GEN_Skådespelare_Kön_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `AC_GEN_ID`,
            max(`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
            max_by(`Metadata_AC_GEN`, `AC_GEN_PositedAt`) AS `Metadata_AC_GEN`,
            max_by(`AC_GEN_Reliability`, `AC_GEN_PositedAt`) AS `AC_GEN_Reliability`
        FROM
            `attributes`.`AC_GEN_Skådespelare_Kön_Annex`
        GROUP BY
            `AC_GEN_ID`
    ) a
    ON
        a.`AC_GEN_ID` = p.`AC_GEN_ID`
    LEFT JOIN
        `knots`.`GEN_Kön` k
    ON
        k.`GEN_ID` = p.`AC_GEN_GEN_ID`
    WHERE
        a.`AC_GEN_Reliability` = 1
    GROUP BY
        p.`AC_GEN_AC_ID`
) `GEN`
ON
    `GEN`.`AC_GEN_AC_ID` = `AC`.`AC_ID`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`AC_PLV_AC_ID`,
        max_by(v.`Metadata_AC_PLV`, v.`AC_PLV_ChangedAt`) AS `Metadata_AC_PLV`,
        max_by(v.`AC_PLV_ID`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_ID`,
        max(v.`AC_PLV_ChangedAt`) AS `AC_PLV_ChangedAt`,
        max_by(v.`AC_PLV_PositedAt`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_PositedAt`,
        max_by(v.`AC_PLV_Reliability`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_Reliability`,
        max_by(k.`PLV_Checksum`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_Checksum`,
        max_by(k.`PLV_Yrkesnivå`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_Yrkesnivå`,
        max_by(k.`Metadata_PLV`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_Metadata_PLV`,
        max_by(v.`AC_PLV_PLV_ID`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_ID`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`AC_PLV_AC_ID`,
            p.`AC_PLV_ChangedAt`,
            max_by(a.`Metadata_AC_PLV`, a.`AC_PLV_PositedAt`) AS `Metadata_AC_PLV`,
            max_by(p.`AC_PLV_ID`, a.`AC_PLV_PositedAt`) AS `AC_PLV_ID`,
            max(a.`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
            max_by(a.`AC_PLV_Reliability`, a.`AC_PLV_PositedAt`) AS `AC_PLV_Reliability`,
            max_by(p.`AC_PLV_PLV_ID`, a.`AC_PLV_PositedAt`) AS `AC_PLV_PLV_ID`
        FROM
            `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `AC_PLV_ID`,
                max(`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
                max_by(`Metadata_AC_PLV`, `AC_PLV_PositedAt`) AS `Metadata_AC_PLV`,
                max_by(`AC_PLV_Reliability`, `AC_PLV_PositedAt`) AS `AC_PLV_Reliability`
            FROM
                `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Annex`
            GROUP BY
                `AC_PLV_ID`
        ) a
        ON
            a.`AC_PLV_ID` = p.`AC_PLV_ID`
        WHERE
            a.`AC_PLV_Reliability` = 1
        GROUP BY
            p.`AC_PLV_AC_ID`,
            p.`AC_PLV_ChangedAt`
    ) v
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = v.`AC_PLV_PLV_ID`
    GROUP BY
        v.`AC_PLV_AC_ID`
) `PLV`
ON
    `PLV`.`AC_PLV_AC_ID` = `AC`.`AC_ID`
;
CREATE OR REPLACE VIEW `anchors`.`pAC_Skådespelare` AS
SELECT
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `AC`.`AC_ID`,
    `AC`.`Metadata_AC`,
    `NAM`.`AC_NAM_AC_ID`,
    `NAM`.`Metadata_AC_NAM`,
    `NAM`.`AC_NAM_ID`,
    `NAM`.`AC_NAM_ChangedAt`,
    `NAM`.`AC_NAM_PositedAt`,
    `NAM`.`AC_NAM_Reliability`,
    `NAM`.`AC_NAM_Skådespelare_Namn`,
    `GEN`.`AC_GEN_AC_ID`,
    `GEN`.`Metadata_AC_GEN`,
    `GEN`.`AC_GEN_ID`,
    `GEN`.`AC_GEN_PositedAt`,
    `GEN`.`AC_GEN_Reliability`,
    `GEN`.`AC_GEN_GEN_Checksum`,
    `GEN`.`AC_GEN_GEN_Kön`,
    `GEN`.`AC_GEN_Metadata_GEN`,
    `GEN`.`AC_GEN_GEN_ID`,
    `PLV`.`AC_PLV_AC_ID`,
    `PLV`.`Metadata_AC_PLV`,
    `PLV`.`AC_PLV_ID`,
    `PLV`.`AC_PLV_ChangedAt`,
    `PLV`.`AC_PLV_PositedAt`,
    `PLV`.`AC_PLV_Reliability`,
    `PLV`.`AC_PLV_PLV_Checksum`,
    `PLV`.`AC_PLV_PLV_Yrkesnivå`,
    `PLV`.`AC_PLV_Metadata_PLV`,
    `PLV`.`AC_PLV_PLV_ID`
FROM
    `anchors`.`AC_Skådespelare` `AC`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`AC_NAM_AC_ID`,
        max_by(v.`Metadata_AC_NAM`, v.`AC_NAM_ChangedAt`) AS `Metadata_AC_NAM`,
        max_by(v.`AC_NAM_ID`, v.`AC_NAM_ChangedAt`) AS `AC_NAM_ID`,
        max(v.`AC_NAM_ChangedAt`) AS `AC_NAM_ChangedAt`,
        max_by(v.`AC_NAM_PositedAt`, v.`AC_NAM_ChangedAt`) AS `AC_NAM_PositedAt`,
        max_by(v.`AC_NAM_Reliability`, v.`AC_NAM_ChangedAt`) AS `AC_NAM_Reliability`,
        max_by(v.`AC_NAM_Skådespelare_Namn`, v.`AC_NAM_ChangedAt`) AS `AC_NAM_Skådespelare_Namn`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`AC_NAM_AC_ID`,
            p.`AC_NAM_ChangedAt`,
            max_by(a.`Metadata_AC_NAM`, a.`AC_NAM_PositedAt`) AS `Metadata_AC_NAM`,
            max_by(p.`AC_NAM_ID`, a.`AC_NAM_PositedAt`) AS `AC_NAM_ID`,
            max(a.`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
            max_by(a.`AC_NAM_Reliability`, a.`AC_NAM_PositedAt`) AS `AC_NAM_Reliability`,
            max_by(p.`AC_NAM_Skådespelare_Namn`, a.`AC_NAM_PositedAt`) AS `AC_NAM_Skådespelare_Namn`
        FROM
            `attributes`.`AC_NAM_Skådespelare_Namn_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `AC_NAM_ID`,
                max(`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
                max_by(`Metadata_AC_NAM`, `AC_NAM_PositedAt`) AS `Metadata_AC_NAM`,
                max_by(`AC_NAM_Reliability`, `AC_NAM_PositedAt`) AS `AC_NAM_Reliability`
            FROM
                `attributes`.`AC_NAM_Skådespelare_Namn_Annex`
            GROUP BY
                `AC_NAM_ID`
        ) a
        ON
            a.`AC_NAM_ID` = p.`AC_NAM_ID`
        WHERE
            a.`AC_NAM_Reliability` = 1
        AND
            p.`AC_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        GROUP BY
            p.`AC_NAM_AC_ID`,
            p.`AC_NAM_ChangedAt`
    ) v
    GROUP BY
        v.`AC_NAM_AC_ID`
) `NAM`
ON
    `NAM`.`AC_NAM_AC_ID` = `AC`.`AC_ID`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`AC_GEN_AC_ID`,
        max_by(a.`Metadata_AC_GEN`, a.`AC_GEN_PositedAt`) AS `Metadata_AC_GEN`,
        max_by(p.`AC_GEN_ID`, a.`AC_GEN_PositedAt`) AS `AC_GEN_ID`,
        max(a.`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
        max_by(a.`AC_GEN_Reliability`, a.`AC_GEN_PositedAt`) AS `AC_GEN_Reliability`,
        max_by(k.`GEN_Checksum`, a.`AC_GEN_PositedAt`) AS `AC_GEN_GEN_Checksum`,
        max_by(k.`GEN_Kön`, a.`AC_GEN_PositedAt`) AS `AC_GEN_GEN_Kön`,
        max_by(k.`Metadata_GEN`, a.`AC_GEN_PositedAt`) AS `AC_GEN_Metadata_GEN`,
        max_by(p.`AC_GEN_GEN_ID`, a.`AC_GEN_PositedAt`) AS `AC_GEN_GEN_ID`
    FROM
        `attributes`.`AC_GEN_Skådespelare_Kön_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `AC_GEN_ID`,
            max(`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
            max_by(`Metadata_AC_GEN`, `AC_GEN_PositedAt`) AS `Metadata_AC_GEN`,
            max_by(`AC_GEN_Reliability`, `AC_GEN_PositedAt`) AS `AC_GEN_Reliability`
        FROM
            `attributes`.`AC_GEN_Skådespelare_Kön_Annex`
        GROUP BY
            `AC_GEN_ID`
    ) a
    ON
        a.`AC_GEN_ID` = p.`AC_GEN_ID`
    LEFT JOIN
        `knots`.`GEN_Kön` k
    ON
        k.`GEN_ID` = p.`AC_GEN_GEN_ID`
    WHERE
        a.`AC_GEN_Reliability` = 1
    GROUP BY
        p.`AC_GEN_AC_ID`
) `GEN`
ON
    `GEN`.`AC_GEN_AC_ID` = `AC`.`AC_ID`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`AC_PLV_AC_ID`,
        max_by(v.`Metadata_AC_PLV`, v.`AC_PLV_ChangedAt`) AS `Metadata_AC_PLV`,
        max_by(v.`AC_PLV_ID`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_ID`,
        max(v.`AC_PLV_ChangedAt`) AS `AC_PLV_ChangedAt`,
        max_by(v.`AC_PLV_PositedAt`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_PositedAt`,
        max_by(v.`AC_PLV_Reliability`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_Reliability`,
        max_by(k.`PLV_Checksum`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_Checksum`,
        max_by(k.`PLV_Yrkesnivå`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_Yrkesnivå`,
        max_by(k.`Metadata_PLV`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_Metadata_PLV`,
        max_by(v.`AC_PLV_PLV_ID`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_ID`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`AC_PLV_AC_ID`,
            p.`AC_PLV_ChangedAt`,
            max_by(a.`Metadata_AC_PLV`, a.`AC_PLV_PositedAt`) AS `Metadata_AC_PLV`,
            max_by(p.`AC_PLV_ID`, a.`AC_PLV_PositedAt`) AS `AC_PLV_ID`,
            max(a.`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
            max_by(a.`AC_PLV_Reliability`, a.`AC_PLV_PositedAt`) AS `AC_PLV_Reliability`,
            max_by(p.`AC_PLV_PLV_ID`, a.`AC_PLV_PositedAt`) AS `AC_PLV_PLV_ID`
        FROM
            `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `AC_PLV_ID`,
                max(`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
                max_by(`Metadata_AC_PLV`, `AC_PLV_PositedAt`) AS `Metadata_AC_PLV`,
                max_by(`AC_PLV_Reliability`, `AC_PLV_PositedAt`) AS `AC_PLV_Reliability`
            FROM
                `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Annex`
            GROUP BY
                `AC_PLV_ID`
        ) a
        ON
            a.`AC_PLV_ID` = p.`AC_PLV_ID`
        WHERE
            a.`AC_PLV_Reliability` = 1
        AND
            p.`AC_PLV_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        GROUP BY
            p.`AC_PLV_AC_ID`,
            p.`AC_PLV_ChangedAt`
    ) v
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = v.`AC_PLV_PLV_ID`
    GROUP BY
        v.`AC_PLV_AC_ID`
) `PLV`
ON
    `PLV`.`AC_PLV_AC_ID` = `AC`.`AC_ID`
;
CREATE OR REPLACE VIEW `anchors`.`nAC_Skådespelare` AS
SELECT
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `AC`.`AC_ID`,
    `AC`.`Metadata_AC`,
    `NAM`.`AC_NAM_AC_ID`,
    `NAM`.`Metadata_AC_NAM`,
    `NAM`.`AC_NAM_ID`,
    `NAM`.`AC_NAM_ChangedAt`,
    `NAM`.`AC_NAM_PositedAt`,
    `NAM`.`AC_NAM_Reliability`,
    `NAM`.`AC_NAM_Skådespelare_Namn`,
    `GEN`.`AC_GEN_AC_ID`,
    `GEN`.`Metadata_AC_GEN`,
    `GEN`.`AC_GEN_ID`,
    `GEN`.`AC_GEN_PositedAt`,
    `GEN`.`AC_GEN_Reliability`,
    `GEN`.`AC_GEN_GEN_Checksum`,
    `GEN`.`AC_GEN_GEN_Kön`,
    `GEN`.`AC_GEN_Metadata_GEN`,
    `GEN`.`AC_GEN_GEN_ID`,
    `PLV`.`AC_PLV_AC_ID`,
    `PLV`.`Metadata_AC_PLV`,
    `PLV`.`AC_PLV_ID`,
    `PLV`.`AC_PLV_ChangedAt`,
    `PLV`.`AC_PLV_PositedAt`,
    `PLV`.`AC_PLV_Reliability`,
    `PLV`.`AC_PLV_PLV_Checksum`,
    `PLV`.`AC_PLV_PLV_Yrkesnivå`,
    `PLV`.`AC_PLV_Metadata_PLV`,
    `PLV`.`AC_PLV_PLV_ID`
FROM
    `anchors`.`AC_Skådespelare` `AC`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`AC_NAM_AC_ID`,
        max_by(v.`Metadata_AC_NAM`, v.`AC_NAM_ChangedAt`) AS `Metadata_AC_NAM`,
        max_by(v.`AC_NAM_ID`, v.`AC_NAM_ChangedAt`) AS `AC_NAM_ID`,
        max(v.`AC_NAM_ChangedAt`) AS `AC_NAM_ChangedAt`,
        max_by(v.`AC_NAM_PositedAt`, v.`AC_NAM_ChangedAt`) AS `AC_NAM_PositedAt`,
        max_by(v.`AC_NAM_Reliability`, v.`AC_NAM_ChangedAt`) AS `AC_NAM_Reliability`,
        max_by(v.`AC_NAM_Skådespelare_Namn`, v.`AC_NAM_ChangedAt`) AS `AC_NAM_Skådespelare_Namn`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`AC_NAM_AC_ID`,
            p.`AC_NAM_ChangedAt`,
            max_by(a.`Metadata_AC_NAM`, a.`AC_NAM_PositedAt`) AS `Metadata_AC_NAM`,
            max_by(p.`AC_NAM_ID`, a.`AC_NAM_PositedAt`) AS `AC_NAM_ID`,
            max(a.`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
            max_by(a.`AC_NAM_Reliability`, a.`AC_NAM_PositedAt`) AS `AC_NAM_Reliability`,
            max_by(p.`AC_NAM_Skådespelare_Namn`, a.`AC_NAM_PositedAt`) AS `AC_NAM_Skådespelare_Namn`
        FROM
            `attributes`.`AC_NAM_Skådespelare_Namn_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `AC_NAM_ID`,
                max(`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
                max_by(`Metadata_AC_NAM`, `AC_NAM_PositedAt`) AS `Metadata_AC_NAM`,
                max_by(`AC_NAM_Reliability`, `AC_NAM_PositedAt`) AS `AC_NAM_Reliability`
            FROM
                `attributes`.`AC_NAM_Skådespelare_Namn_Annex`
            GROUP BY
                `AC_NAM_ID`
        ) a
        ON
            a.`AC_NAM_ID` = p.`AC_NAM_ID`
        WHERE
            a.`AC_NAM_Reliability` = 1
        AND
            p.`AC_NAM_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        GROUP BY
            p.`AC_NAM_AC_ID`,
            p.`AC_NAM_ChangedAt`
    ) v
    GROUP BY
        v.`AC_NAM_AC_ID`
) `NAM`
ON
    `NAM`.`AC_NAM_AC_ID` = `AC`.`AC_ID`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`AC_GEN_AC_ID`,
        max_by(a.`Metadata_AC_GEN`, a.`AC_GEN_PositedAt`) AS `Metadata_AC_GEN`,
        max_by(p.`AC_GEN_ID`, a.`AC_GEN_PositedAt`) AS `AC_GEN_ID`,
        max(a.`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
        max_by(a.`AC_GEN_Reliability`, a.`AC_GEN_PositedAt`) AS `AC_GEN_Reliability`,
        max_by(k.`GEN_Checksum`, a.`AC_GEN_PositedAt`) AS `AC_GEN_GEN_Checksum`,
        max_by(k.`GEN_Kön`, a.`AC_GEN_PositedAt`) AS `AC_GEN_GEN_Kön`,
        max_by(k.`Metadata_GEN`, a.`AC_GEN_PositedAt`) AS `AC_GEN_Metadata_GEN`,
        max_by(p.`AC_GEN_GEN_ID`, a.`AC_GEN_PositedAt`) AS `AC_GEN_GEN_ID`
    FROM
        `attributes`.`AC_GEN_Skådespelare_Kön_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `AC_GEN_ID`,
            max(`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
            max_by(`Metadata_AC_GEN`, `AC_GEN_PositedAt`) AS `Metadata_AC_GEN`,
            max_by(`AC_GEN_Reliability`, `AC_GEN_PositedAt`) AS `AC_GEN_Reliability`
        FROM
            `attributes`.`AC_GEN_Skådespelare_Kön_Annex`
        GROUP BY
            `AC_GEN_ID`
    ) a
    ON
        a.`AC_GEN_ID` = p.`AC_GEN_ID`
    LEFT JOIN
        `knots`.`GEN_Kön` k
    ON
        k.`GEN_ID` = p.`AC_GEN_GEN_ID`
    WHERE
        a.`AC_GEN_Reliability` = 1
    GROUP BY
        p.`AC_GEN_AC_ID`
) `GEN`
ON
    `GEN`.`AC_GEN_AC_ID` = `AC`.`AC_ID`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`AC_PLV_AC_ID`,
        max_by(v.`Metadata_AC_PLV`, v.`AC_PLV_ChangedAt`) AS `Metadata_AC_PLV`,
        max_by(v.`AC_PLV_ID`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_ID`,
        max(v.`AC_PLV_ChangedAt`) AS `AC_PLV_ChangedAt`,
        max_by(v.`AC_PLV_PositedAt`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_PositedAt`,
        max_by(v.`AC_PLV_Reliability`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_Reliability`,
        max_by(k.`PLV_Checksum`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_Checksum`,
        max_by(k.`PLV_Yrkesnivå`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_Yrkesnivå`,
        max_by(k.`Metadata_PLV`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_Metadata_PLV`,
        max_by(v.`AC_PLV_PLV_ID`, v.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_ID`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`AC_PLV_AC_ID`,
            p.`AC_PLV_ChangedAt`,
            max_by(a.`Metadata_AC_PLV`, a.`AC_PLV_PositedAt`) AS `Metadata_AC_PLV`,
            max_by(p.`AC_PLV_ID`, a.`AC_PLV_PositedAt`) AS `AC_PLV_ID`,
            max(a.`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
            max_by(a.`AC_PLV_Reliability`, a.`AC_PLV_PositedAt`) AS `AC_PLV_Reliability`,
            max_by(p.`AC_PLV_PLV_ID`, a.`AC_PLV_PositedAt`) AS `AC_PLV_PLV_ID`
        FROM
            `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `AC_PLV_ID`,
                max(`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
                max_by(`Metadata_AC_PLV`, `AC_PLV_PositedAt`) AS `Metadata_AC_PLV`,
                max_by(`AC_PLV_Reliability`, `AC_PLV_PositedAt`) AS `AC_PLV_Reliability`
            FROM
                `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Annex`
            GROUP BY
                `AC_PLV_ID`
        ) a
        ON
            a.`AC_PLV_ID` = p.`AC_PLV_ID`
        WHERE
            a.`AC_PLV_Reliability` = 1
        AND
            p.`AC_PLV_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        GROUP BY
            p.`AC_PLV_AC_ID`,
            p.`AC_PLV_ChangedAt`
    ) v
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = v.`AC_PLV_PLV_ID`
    GROUP BY
        v.`AC_PLV_AC_ID`
) `PLV`
ON
    `PLV`.`AC_PLV_AC_ID` = `AC`.`AC_ID`
;
-- the difference perspective: each change in the interval, with what is known now to be in effect then, every posit
-- joined with the changing time until which it holds, when the next one does
CREATE OR REPLACE VIEW `anchors`.`dAC_Skådespelare` AS
SELECT
    timepoints.`inspectedTimepoint`,
    timepoints.`mnemonic`,
    `AC`.`AC_ID`,
    `AC`.`Metadata_AC`,
    `NAM`.`AC_NAM_AC_ID`,
    `NAM`.`Metadata_AC_NAM`,
    `NAM`.`AC_NAM_ID`,
    `NAM`.`AC_NAM_ChangedAt`,
    `NAM`.`AC_NAM_PositedAt`,
    `NAM`.`AC_NAM_Reliability`,
    `NAM`.`AC_NAM_Skådespelare_Namn`,
    `GEN`.`AC_GEN_AC_ID`,
    `GEN`.`Metadata_AC_GEN`,
    `GEN`.`AC_GEN_ID`,
    `GEN`.`AC_GEN_PositedAt`,
    `GEN`.`AC_GEN_Reliability`,
    `kGEN`.`GEN_Checksum` AS `AC_GEN_GEN_Checksum`,
    `kGEN`.`GEN_Kön` AS `AC_GEN_GEN_Kön`,
    `kGEN`.`Metadata_GEN` AS `AC_GEN_Metadata_GEN`,
    `GEN`.`AC_GEN_GEN_ID`,
    `PLV`.`AC_PLV_AC_ID`,
    `PLV`.`Metadata_AC_PLV`,
    `PLV`.`AC_PLV_ID`,
    `PLV`.`AC_PLV_ChangedAt`,
    `PLV`.`AC_PLV_PositedAt`,
    `PLV`.`AC_PLV_Reliability`,
    `kPLV`.`PLV_Checksum` AS `AC_PLV_PLV_Checksum`,
    `kPLV`.`PLV_Yrkesnivå` AS `AC_PLV_PLV_Yrkesnivå`,
    `kPLV`.`Metadata_PLV` AS `AC_PLV_Metadata_PLV`,
    `PLV`.`AC_PLV_PLV_ID`
FROM (
    SELECT DISTINCT
        h.`AC_NAM_AC_ID` AS `AC_ID`,
        CAST(h.`AC_NAM_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'NAM' AS `mnemonic`
    FROM
        `attributes`.`AC_NAM_Skådespelare_Namn_Posit` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%NAM%')
    AND
        h.`AC_NAM_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
    UNION
    SELECT DISTINCT
        h.`AC_PLV_AC_ID` AS `AC_ID`,
        CAST(h.`AC_PLV_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'PLV' AS `mnemonic`
    FROM
        `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%PLV%')
    AND
        h.`AC_PLV_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
) timepoints
JOIN
    `anchors`.`AC_Skådespelare` `AC`
ON
    `AC`.`AC_ID` = timepoints.`AC_ID`
LEFT JOIN (
    SELECT
        v.*,
        lead(v.`AC_NAM_ChangedAt`) OVER (
            PARTITION BY v.`AC_NAM_AC_ID`
            ORDER BY v.`AC_NAM_ChangedAt`
        ) AS `until`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`AC_NAM_AC_ID`,
            p.`AC_NAM_ChangedAt`,
            max_by(a.`Metadata_AC_NAM`, a.`AC_NAM_PositedAt`) AS `Metadata_AC_NAM`,
            max_by(p.`AC_NAM_ID`, a.`AC_NAM_PositedAt`) AS `AC_NAM_ID`,
            max(a.`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
            max_by(a.`AC_NAM_Reliability`, a.`AC_NAM_PositedAt`) AS `AC_NAM_Reliability`,
            max_by(p.`AC_NAM_Skådespelare_Namn`, a.`AC_NAM_PositedAt`) AS `AC_NAM_Skådespelare_Namn`
        FROM
            `attributes`.`AC_NAM_Skådespelare_Namn_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `AC_NAM_ID`,
                max(`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
                max_by(`Metadata_AC_NAM`, `AC_NAM_PositedAt`) AS `Metadata_AC_NAM`,
                max_by(`AC_NAM_Reliability`, `AC_NAM_PositedAt`) AS `AC_NAM_Reliability`
            FROM
                `attributes`.`AC_NAM_Skådespelare_Namn_Annex`
            GROUP BY
                `AC_NAM_ID`
        ) a
        ON
            a.`AC_NAM_ID` = p.`AC_NAM_ID`
        WHERE
            a.`AC_NAM_Reliability` = 1
        GROUP BY
            p.`AC_NAM_AC_ID`,
            p.`AC_NAM_ChangedAt`
    ) v
) `NAM`
ON
    `NAM`.`AC_NAM_AC_ID` = `AC`.`AC_ID`
AND
    `NAM`.`AC_NAM_ChangedAt` <= CAST(timepoints.`inspectedTimepoint` AS datetime)
AND (
    `NAM`.`until` IS NULL
OR
    `NAM`.`until` > CAST(timepoints.`inspectedTimepoint` AS datetime)
)
LEFT JOIN (
    -- the posit asserted for each anchor, the one posited last
    SELECT
        p.`AC_GEN_AC_ID`,
        max_by(a.`Metadata_AC_GEN`, a.`AC_GEN_PositedAt`) AS `Metadata_AC_GEN`,
        max_by(p.`AC_GEN_ID`, a.`AC_GEN_PositedAt`) AS `AC_GEN_ID`,
        max(a.`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
        max_by(a.`AC_GEN_Reliability`, a.`AC_GEN_PositedAt`) AS `AC_GEN_Reliability`,
        max_by(p.`AC_GEN_GEN_ID`, a.`AC_GEN_PositedAt`) AS `AC_GEN_GEN_ID`
    FROM
        `attributes`.`AC_GEN_Skådespelare_Kön_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `AC_GEN_ID`,
            max(`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
            max_by(`Metadata_AC_GEN`, `AC_GEN_PositedAt`) AS `Metadata_AC_GEN`,
            max_by(`AC_GEN_Reliability`, `AC_GEN_PositedAt`) AS `AC_GEN_Reliability`
        FROM
            `attributes`.`AC_GEN_Skådespelare_Kön_Annex`
        GROUP BY
            `AC_GEN_ID`
    ) a
    ON
        a.`AC_GEN_ID` = p.`AC_GEN_ID`
    WHERE
        a.`AC_GEN_Reliability` = 1
    GROUP BY
        p.`AC_GEN_AC_ID`
) `GEN`
ON
    `GEN`.`AC_GEN_AC_ID` = `AC`.`AC_ID`
LEFT JOIN
    `knots`.`GEN_Kön` `kGEN`
ON
    `kGEN`.`GEN_ID` = `GEN`.`AC_GEN_GEN_ID`
LEFT JOIN (
    SELECT
        v.*,
        lead(v.`AC_PLV_ChangedAt`) OVER (
            PARTITION BY v.`AC_PLV_AC_ID`
            ORDER BY v.`AC_PLV_ChangedAt`
        ) AS `until`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`AC_PLV_AC_ID`,
            p.`AC_PLV_ChangedAt`,
            max_by(a.`Metadata_AC_PLV`, a.`AC_PLV_PositedAt`) AS `Metadata_AC_PLV`,
            max_by(p.`AC_PLV_ID`, a.`AC_PLV_PositedAt`) AS `AC_PLV_ID`,
            max(a.`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
            max_by(a.`AC_PLV_Reliability`, a.`AC_PLV_PositedAt`) AS `AC_PLV_Reliability`,
            max_by(p.`AC_PLV_PLV_ID`, a.`AC_PLV_PositedAt`) AS `AC_PLV_PLV_ID`
        FROM
            `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `AC_PLV_ID`,
                max(`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
                max_by(`Metadata_AC_PLV`, `AC_PLV_PositedAt`) AS `Metadata_AC_PLV`,
                max_by(`AC_PLV_Reliability`, `AC_PLV_PositedAt`) AS `AC_PLV_Reliability`
            FROM
                `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Annex`
            GROUP BY
                `AC_PLV_ID`
        ) a
        ON
            a.`AC_PLV_ID` = p.`AC_PLV_ID`
        WHERE
            a.`AC_PLV_Reliability` = 1
        GROUP BY
            p.`AC_PLV_AC_ID`,
            p.`AC_PLV_ChangedAt`
    ) v
) `PLV`
ON
    `PLV`.`AC_PLV_AC_ID` = `AC`.`AC_ID`
AND
    `PLV`.`AC_PLV_ChangedAt` <= CAST(timepoints.`inspectedTimepoint` AS datetime)
AND (
    `PLV`.`until` IS NULL
OR
    `PLV`.`until` > CAST(timepoints.`inspectedTimepoint` AS datetime)
)
LEFT JOIN
    `knots`.`PLV_Yrkesnivå` `kPLV`
ON
    `kPLV`.`PLV_ID` = `PLV`.`AC_PLV_PLV_ID`
;
CREATE OR REPLACE VIEW `anchors`.`tPR_Föreställning` AS
SELECT
    `PR`.`PR_ID`,
    `PR`.`Metadata_PR`,
    `NAM`.`PR_NAM_PR_ID`,
    `NAM`.`Metadata_PR_NAM`,
    `NAM`.`PR_NAM_ID`,
    `NAM`.`PR_NAM_PositedAt`,
    `NAM`.`PR_NAM_Reliability`,
    `NAM`.`PR_NAM_Föreställning_Namn`,
    `LEN`.`PR_LEN_PR_ID`,
    `LEN`.`Metadata_PR_LEN`,
    `LEN`.`PR_LEN_ID`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_PositedAt`,
    `LEN`.`PR_LEN_Reliability`,
    `LEN`.`PR_LEN_Föreställning_Längd`
FROM
    `anchors`.`PR_Föreställning` `PR`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`PR_NAM_PR_ID`,
        max_by(a.`Metadata_PR_NAM`, a.`PR_NAM_PositedAt`) AS `Metadata_PR_NAM`,
        max_by(p.`PR_NAM_ID`, a.`PR_NAM_PositedAt`) AS `PR_NAM_ID`,
        max(a.`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
        max_by(a.`PR_NAM_Reliability`, a.`PR_NAM_PositedAt`) AS `PR_NAM_Reliability`,
        max_by(p.`PR_NAM_Föreställning_Namn`, a.`PR_NAM_PositedAt`) AS `PR_NAM_Föreställning_Namn`
    FROM
        `attributes`.`PR_NAM_Föreställning_Namn_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `PR_NAM_ID`,
            max(`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
            max_by(`Metadata_PR_NAM`, `PR_NAM_PositedAt`) AS `Metadata_PR_NAM`,
            max_by(`PR_NAM_Reliability`, `PR_NAM_PositedAt`) AS `PR_NAM_Reliability`
        FROM
            `attributes`.`PR_NAM_Föreställning_Namn_Annex`
        WHERE
            `PR_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
        GROUP BY
            `PR_NAM_ID`
    ) a
    ON
        a.`PR_NAM_ID` = p.`PR_NAM_ID`
    WHERE
        a.`PR_NAM_Reliability` = 1
    GROUP BY
        p.`PR_NAM_PR_ID`
) `NAM`
ON
    `NAM`.`PR_NAM_PR_ID` = `PR`.`PR_ID`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`PR_LEN_PR_ID`,
        max_by(v.`Metadata_PR_LEN`, v.`PR_LEN_ChangedAt`) AS `Metadata_PR_LEN`,
        max_by(v.`PR_LEN_ID`, v.`PR_LEN_ChangedAt`) AS `PR_LEN_ID`,
        max(v.`PR_LEN_ChangedAt`) AS `PR_LEN_ChangedAt`,
        max_by(v.`PR_LEN_PositedAt`, v.`PR_LEN_ChangedAt`) AS `PR_LEN_PositedAt`,
        max_by(v.`PR_LEN_Reliability`, v.`PR_LEN_ChangedAt`) AS `PR_LEN_Reliability`,
        max_by(v.`PR_LEN_Föreställning_Längd`, v.`PR_LEN_ChangedAt`) AS `PR_LEN_Föreställning_Längd`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`PR_LEN_PR_ID`,
            p.`PR_LEN_ChangedAt`,
            max_by(a.`Metadata_PR_LEN`, a.`PR_LEN_PositedAt`) AS `Metadata_PR_LEN`,
            max_by(p.`PR_LEN_ID`, a.`PR_LEN_PositedAt`) AS `PR_LEN_ID`,
            max(a.`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
            max_by(a.`PR_LEN_Reliability`, a.`PR_LEN_PositedAt`) AS `PR_LEN_Reliability`,
            max_by(p.`PR_LEN_Föreställning_Längd`, a.`PR_LEN_PositedAt`) AS `PR_LEN_Föreställning_Längd`
        FROM
            `attributes`.`PR_LEN_Föreställning_Längd_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `PR_LEN_ID`,
                max(`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
                max_by(`Metadata_PR_LEN`, `PR_LEN_PositedAt`) AS `Metadata_PR_LEN`,
                max_by(`PR_LEN_Reliability`, `PR_LEN_PositedAt`) AS `PR_LEN_Reliability`
            FROM
                `attributes`.`PR_LEN_Föreställning_Längd_Annex`
            WHERE
                `PR_LEN_PositedAt` <= CAST(@positingTimepoint AS datetime)
            GROUP BY
                `PR_LEN_ID`
        ) a
        ON
            a.`PR_LEN_ID` = p.`PR_LEN_ID`
        WHERE
            a.`PR_LEN_Reliability` = 1
        AND
            p.`PR_LEN_ChangedAt` <= CAST(@changingTimepoint AS date)
        GROUP BY
            p.`PR_LEN_PR_ID`,
            p.`PR_LEN_ChangedAt`
    ) v
    GROUP BY
        v.`PR_LEN_PR_ID`
) `LEN`
ON
    `LEN`.`PR_LEN_PR_ID` = `PR`.`PR_ID`
;
CREATE OR REPLACE VIEW `anchors`.`lPR_Föreställning` AS
SELECT
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `PR`.`PR_ID`,
    `PR`.`Metadata_PR`,
    `NAM`.`PR_NAM_PR_ID`,
    `NAM`.`Metadata_PR_NAM`,
    `NAM`.`PR_NAM_ID`,
    `NAM`.`PR_NAM_PositedAt`,
    `NAM`.`PR_NAM_Reliability`,
    `NAM`.`PR_NAM_Föreställning_Namn`,
    `LEN`.`PR_LEN_PR_ID`,
    `LEN`.`Metadata_PR_LEN`,
    `LEN`.`PR_LEN_ID`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_PositedAt`,
    `LEN`.`PR_LEN_Reliability`,
    `LEN`.`PR_LEN_Föreställning_Längd`
FROM
    `anchors`.`PR_Föreställning` `PR`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`PR_NAM_PR_ID`,
        max_by(a.`Metadata_PR_NAM`, a.`PR_NAM_PositedAt`) AS `Metadata_PR_NAM`,
        max_by(p.`PR_NAM_ID`, a.`PR_NAM_PositedAt`) AS `PR_NAM_ID`,
        max(a.`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
        max_by(a.`PR_NAM_Reliability`, a.`PR_NAM_PositedAt`) AS `PR_NAM_Reliability`,
        max_by(p.`PR_NAM_Föreställning_Namn`, a.`PR_NAM_PositedAt`) AS `PR_NAM_Föreställning_Namn`
    FROM
        `attributes`.`PR_NAM_Föreställning_Namn_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `PR_NAM_ID`,
            max(`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
            max_by(`Metadata_PR_NAM`, `PR_NAM_PositedAt`) AS `Metadata_PR_NAM`,
            max_by(`PR_NAM_Reliability`, `PR_NAM_PositedAt`) AS `PR_NAM_Reliability`
        FROM
            `attributes`.`PR_NAM_Föreställning_Namn_Annex`
        GROUP BY
            `PR_NAM_ID`
    ) a
    ON
        a.`PR_NAM_ID` = p.`PR_NAM_ID`
    WHERE
        a.`PR_NAM_Reliability` = 1
    GROUP BY
        p.`PR_NAM_PR_ID`
) `NAM`
ON
    `NAM`.`PR_NAM_PR_ID` = `PR`.`PR_ID`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`PR_LEN_PR_ID`,
        max_by(v.`Metadata_PR_LEN`, v.`PR_LEN_ChangedAt`) AS `Metadata_PR_LEN`,
        max_by(v.`PR_LEN_ID`, v.`PR_LEN_ChangedAt`) AS `PR_LEN_ID`,
        max(v.`PR_LEN_ChangedAt`) AS `PR_LEN_ChangedAt`,
        max_by(v.`PR_LEN_PositedAt`, v.`PR_LEN_ChangedAt`) AS `PR_LEN_PositedAt`,
        max_by(v.`PR_LEN_Reliability`, v.`PR_LEN_ChangedAt`) AS `PR_LEN_Reliability`,
        max_by(v.`PR_LEN_Föreställning_Längd`, v.`PR_LEN_ChangedAt`) AS `PR_LEN_Föreställning_Längd`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`PR_LEN_PR_ID`,
            p.`PR_LEN_ChangedAt`,
            max_by(a.`Metadata_PR_LEN`, a.`PR_LEN_PositedAt`) AS `Metadata_PR_LEN`,
            max_by(p.`PR_LEN_ID`, a.`PR_LEN_PositedAt`) AS `PR_LEN_ID`,
            max(a.`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
            max_by(a.`PR_LEN_Reliability`, a.`PR_LEN_PositedAt`) AS `PR_LEN_Reliability`,
            max_by(p.`PR_LEN_Föreställning_Längd`, a.`PR_LEN_PositedAt`) AS `PR_LEN_Föreställning_Längd`
        FROM
            `attributes`.`PR_LEN_Föreställning_Längd_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `PR_LEN_ID`,
                max(`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
                max_by(`Metadata_PR_LEN`, `PR_LEN_PositedAt`) AS `Metadata_PR_LEN`,
                max_by(`PR_LEN_Reliability`, `PR_LEN_PositedAt`) AS `PR_LEN_Reliability`
            FROM
                `attributes`.`PR_LEN_Föreställning_Längd_Annex`
            GROUP BY
                `PR_LEN_ID`
        ) a
        ON
            a.`PR_LEN_ID` = p.`PR_LEN_ID`
        WHERE
            a.`PR_LEN_Reliability` = 1
        GROUP BY
            p.`PR_LEN_PR_ID`,
            p.`PR_LEN_ChangedAt`
    ) v
    GROUP BY
        v.`PR_LEN_PR_ID`
) `LEN`
ON
    `LEN`.`PR_LEN_PR_ID` = `PR`.`PR_ID`
;
CREATE OR REPLACE VIEW `anchors`.`pPR_Föreställning` AS
SELECT
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `PR`.`PR_ID`,
    `PR`.`Metadata_PR`,
    `NAM`.`PR_NAM_PR_ID`,
    `NAM`.`Metadata_PR_NAM`,
    `NAM`.`PR_NAM_ID`,
    `NAM`.`PR_NAM_PositedAt`,
    `NAM`.`PR_NAM_Reliability`,
    `NAM`.`PR_NAM_Föreställning_Namn`,
    `LEN`.`PR_LEN_PR_ID`,
    `LEN`.`Metadata_PR_LEN`,
    `LEN`.`PR_LEN_ID`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_PositedAt`,
    `LEN`.`PR_LEN_Reliability`,
    `LEN`.`PR_LEN_Föreställning_Längd`
FROM
    `anchors`.`PR_Föreställning` `PR`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`PR_NAM_PR_ID`,
        max_by(a.`Metadata_PR_NAM`, a.`PR_NAM_PositedAt`) AS `Metadata_PR_NAM`,
        max_by(p.`PR_NAM_ID`, a.`PR_NAM_PositedAt`) AS `PR_NAM_ID`,
        max(a.`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
        max_by(a.`PR_NAM_Reliability`, a.`PR_NAM_PositedAt`) AS `PR_NAM_Reliability`,
        max_by(p.`PR_NAM_Föreställning_Namn`, a.`PR_NAM_PositedAt`) AS `PR_NAM_Föreställning_Namn`
    FROM
        `attributes`.`PR_NAM_Föreställning_Namn_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `PR_NAM_ID`,
            max(`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
            max_by(`Metadata_PR_NAM`, `PR_NAM_PositedAt`) AS `Metadata_PR_NAM`,
            max_by(`PR_NAM_Reliability`, `PR_NAM_PositedAt`) AS `PR_NAM_Reliability`
        FROM
            `attributes`.`PR_NAM_Föreställning_Namn_Annex`
        GROUP BY
            `PR_NAM_ID`
    ) a
    ON
        a.`PR_NAM_ID` = p.`PR_NAM_ID`
    WHERE
        a.`PR_NAM_Reliability` = 1
    GROUP BY
        p.`PR_NAM_PR_ID`
) `NAM`
ON
    `NAM`.`PR_NAM_PR_ID` = `PR`.`PR_ID`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`PR_LEN_PR_ID`,
        max_by(v.`Metadata_PR_LEN`, v.`PR_LEN_ChangedAt`) AS `Metadata_PR_LEN`,
        max_by(v.`PR_LEN_ID`, v.`PR_LEN_ChangedAt`) AS `PR_LEN_ID`,
        max(v.`PR_LEN_ChangedAt`) AS `PR_LEN_ChangedAt`,
        max_by(v.`PR_LEN_PositedAt`, v.`PR_LEN_ChangedAt`) AS `PR_LEN_PositedAt`,
        max_by(v.`PR_LEN_Reliability`, v.`PR_LEN_ChangedAt`) AS `PR_LEN_Reliability`,
        max_by(v.`PR_LEN_Föreställning_Längd`, v.`PR_LEN_ChangedAt`) AS `PR_LEN_Föreställning_Längd`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`PR_LEN_PR_ID`,
            p.`PR_LEN_ChangedAt`,
            max_by(a.`Metadata_PR_LEN`, a.`PR_LEN_PositedAt`) AS `Metadata_PR_LEN`,
            max_by(p.`PR_LEN_ID`, a.`PR_LEN_PositedAt`) AS `PR_LEN_ID`,
            max(a.`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
            max_by(a.`PR_LEN_Reliability`, a.`PR_LEN_PositedAt`) AS `PR_LEN_Reliability`,
            max_by(p.`PR_LEN_Föreställning_Längd`, a.`PR_LEN_PositedAt`) AS `PR_LEN_Föreställning_Längd`
        FROM
            `attributes`.`PR_LEN_Föreställning_Längd_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `PR_LEN_ID`,
                max(`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
                max_by(`Metadata_PR_LEN`, `PR_LEN_PositedAt`) AS `Metadata_PR_LEN`,
                max_by(`PR_LEN_Reliability`, `PR_LEN_PositedAt`) AS `PR_LEN_Reliability`
            FROM
                `attributes`.`PR_LEN_Föreställning_Längd_Annex`
            GROUP BY
                `PR_LEN_ID`
        ) a
        ON
            a.`PR_LEN_ID` = p.`PR_LEN_ID`
        WHERE
            a.`PR_LEN_Reliability` = 1
        AND
            p.`PR_LEN_ChangedAt` <= CAST(@changingTimepoint AS date)
        GROUP BY
            p.`PR_LEN_PR_ID`,
            p.`PR_LEN_ChangedAt`
    ) v
    GROUP BY
        v.`PR_LEN_PR_ID`
) `LEN`
ON
    `LEN`.`PR_LEN_PR_ID` = `PR`.`PR_ID`
;
CREATE OR REPLACE VIEW `anchors`.`nPR_Föreställning` AS
SELECT
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `PR`.`PR_ID`,
    `PR`.`Metadata_PR`,
    `NAM`.`PR_NAM_PR_ID`,
    `NAM`.`Metadata_PR_NAM`,
    `NAM`.`PR_NAM_ID`,
    `NAM`.`PR_NAM_PositedAt`,
    `NAM`.`PR_NAM_Reliability`,
    `NAM`.`PR_NAM_Föreställning_Namn`,
    `LEN`.`PR_LEN_PR_ID`,
    `LEN`.`Metadata_PR_LEN`,
    `LEN`.`PR_LEN_ID`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_PositedAt`,
    `LEN`.`PR_LEN_Reliability`,
    `LEN`.`PR_LEN_Föreställning_Längd`
FROM
    `anchors`.`PR_Föreställning` `PR`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`PR_NAM_PR_ID`,
        max_by(a.`Metadata_PR_NAM`, a.`PR_NAM_PositedAt`) AS `Metadata_PR_NAM`,
        max_by(p.`PR_NAM_ID`, a.`PR_NAM_PositedAt`) AS `PR_NAM_ID`,
        max(a.`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
        max_by(a.`PR_NAM_Reliability`, a.`PR_NAM_PositedAt`) AS `PR_NAM_Reliability`,
        max_by(p.`PR_NAM_Föreställning_Namn`, a.`PR_NAM_PositedAt`) AS `PR_NAM_Föreställning_Namn`
    FROM
        `attributes`.`PR_NAM_Föreställning_Namn_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `PR_NAM_ID`,
            max(`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
            max_by(`Metadata_PR_NAM`, `PR_NAM_PositedAt`) AS `Metadata_PR_NAM`,
            max_by(`PR_NAM_Reliability`, `PR_NAM_PositedAt`) AS `PR_NAM_Reliability`
        FROM
            `attributes`.`PR_NAM_Föreställning_Namn_Annex`
        GROUP BY
            `PR_NAM_ID`
    ) a
    ON
        a.`PR_NAM_ID` = p.`PR_NAM_ID`
    WHERE
        a.`PR_NAM_Reliability` = 1
    GROUP BY
        p.`PR_NAM_PR_ID`
) `NAM`
ON
    `NAM`.`PR_NAM_PR_ID` = `PR`.`PR_ID`
LEFT JOIN (
    -- the posit for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`PR_LEN_PR_ID`,
        max_by(v.`Metadata_PR_LEN`, v.`PR_LEN_ChangedAt`) AS `Metadata_PR_LEN`,
        max_by(v.`PR_LEN_ID`, v.`PR_LEN_ChangedAt`) AS `PR_LEN_ID`,
        max(v.`PR_LEN_ChangedAt`) AS `PR_LEN_ChangedAt`,
        max_by(v.`PR_LEN_PositedAt`, v.`PR_LEN_ChangedAt`) AS `PR_LEN_PositedAt`,
        max_by(v.`PR_LEN_Reliability`, v.`PR_LEN_ChangedAt`) AS `PR_LEN_Reliability`,
        max_by(v.`PR_LEN_Föreställning_Längd`, v.`PR_LEN_ChangedAt`) AS `PR_LEN_Föreställning_Längd`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`PR_LEN_PR_ID`,
            p.`PR_LEN_ChangedAt`,
            max_by(a.`Metadata_PR_LEN`, a.`PR_LEN_PositedAt`) AS `Metadata_PR_LEN`,
            max_by(p.`PR_LEN_ID`, a.`PR_LEN_PositedAt`) AS `PR_LEN_ID`,
            max(a.`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
            max_by(a.`PR_LEN_Reliability`, a.`PR_LEN_PositedAt`) AS `PR_LEN_Reliability`,
            max_by(p.`PR_LEN_Föreställning_Längd`, a.`PR_LEN_PositedAt`) AS `PR_LEN_Föreställning_Längd`
        FROM
            `attributes`.`PR_LEN_Föreställning_Längd_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `PR_LEN_ID`,
                max(`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
                max_by(`Metadata_PR_LEN`, `PR_LEN_PositedAt`) AS `Metadata_PR_LEN`,
                max_by(`PR_LEN_Reliability`, `PR_LEN_PositedAt`) AS `PR_LEN_Reliability`
            FROM
                `attributes`.`PR_LEN_Föreställning_Längd_Annex`
            GROUP BY
                `PR_LEN_ID`
        ) a
        ON
            a.`PR_LEN_ID` = p.`PR_LEN_ID`
        WHERE
            a.`PR_LEN_Reliability` = 1
        AND
            p.`PR_LEN_ChangedAt` <= CAST(utc_timestamp() AS date)
        GROUP BY
            p.`PR_LEN_PR_ID`,
            p.`PR_LEN_ChangedAt`
    ) v
    GROUP BY
        v.`PR_LEN_PR_ID`
) `LEN`
ON
    `LEN`.`PR_LEN_PR_ID` = `PR`.`PR_ID`
;
-- the difference perspective: each change in the interval, with what is known now to be in effect then, every posit
-- joined with the changing time until which it holds, when the next one does
CREATE OR REPLACE VIEW `anchors`.`dPR_Föreställning` AS
SELECT
    timepoints.`inspectedTimepoint`,
    timepoints.`mnemonic`,
    `PR`.`PR_ID`,
    `PR`.`Metadata_PR`,
    `NAM`.`PR_NAM_PR_ID`,
    `NAM`.`Metadata_PR_NAM`,
    `NAM`.`PR_NAM_ID`,
    `NAM`.`PR_NAM_PositedAt`,
    `NAM`.`PR_NAM_Reliability`,
    `NAM`.`PR_NAM_Föreställning_Namn`,
    `LEN`.`PR_LEN_PR_ID`,
    `LEN`.`Metadata_PR_LEN`,
    `LEN`.`PR_LEN_ID`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_PositedAt`,
    `LEN`.`PR_LEN_Reliability`,
    `LEN`.`PR_LEN_Föreställning_Längd`
FROM (
    SELECT DISTINCT
        h.`PR_LEN_PR_ID` AS `PR_ID`,
        CAST(h.`PR_LEN_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'LEN' AS `mnemonic`
    FROM
        `attributes`.`PR_LEN_Föreställning_Längd_Posit` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%LEN%')
    AND
        h.`PR_LEN_ChangedAt` BETWEEN CAST(@intervalStart AS date) AND CAST(@intervalEnd AS date)
) timepoints
JOIN
    `anchors`.`PR_Föreställning` `PR`
ON
    `PR`.`PR_ID` = timepoints.`PR_ID`
LEFT JOIN (
    -- the posit asserted for each anchor, the one posited last
    SELECT
        p.`PR_NAM_PR_ID`,
        max_by(a.`Metadata_PR_NAM`, a.`PR_NAM_PositedAt`) AS `Metadata_PR_NAM`,
        max_by(p.`PR_NAM_ID`, a.`PR_NAM_PositedAt`) AS `PR_NAM_ID`,
        max(a.`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
        max_by(a.`PR_NAM_Reliability`, a.`PR_NAM_PositedAt`) AS `PR_NAM_Reliability`,
        max_by(p.`PR_NAM_Föreställning_Namn`, a.`PR_NAM_PositedAt`) AS `PR_NAM_Föreställning_Namn`
    FROM
        `attributes`.`PR_NAM_Föreställning_Namn_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `PR_NAM_ID`,
            max(`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
            max_by(`Metadata_PR_NAM`, `PR_NAM_PositedAt`) AS `Metadata_PR_NAM`,
            max_by(`PR_NAM_Reliability`, `PR_NAM_PositedAt`) AS `PR_NAM_Reliability`
        FROM
            `attributes`.`PR_NAM_Föreställning_Namn_Annex`
        GROUP BY
            `PR_NAM_ID`
    ) a
    ON
        a.`PR_NAM_ID` = p.`PR_NAM_ID`
    WHERE
        a.`PR_NAM_Reliability` = 1
    GROUP BY
        p.`PR_NAM_PR_ID`
) `NAM`
ON
    `NAM`.`PR_NAM_PR_ID` = `PR`.`PR_ID`
LEFT JOIN (
    SELECT
        v.*,
        lead(v.`PR_LEN_ChangedAt`) OVER (
            PARTITION BY v.`PR_LEN_PR_ID`
            ORDER BY v.`PR_LEN_ChangedAt`
        ) AS `until`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`PR_LEN_PR_ID`,
            p.`PR_LEN_ChangedAt`,
            max_by(a.`Metadata_PR_LEN`, a.`PR_LEN_PositedAt`) AS `Metadata_PR_LEN`,
            max_by(p.`PR_LEN_ID`, a.`PR_LEN_PositedAt`) AS `PR_LEN_ID`,
            max(a.`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
            max_by(a.`PR_LEN_Reliability`, a.`PR_LEN_PositedAt`) AS `PR_LEN_Reliability`,
            max_by(p.`PR_LEN_Föreställning_Längd`, a.`PR_LEN_PositedAt`) AS `PR_LEN_Föreställning_Längd`
        FROM
            `attributes`.`PR_LEN_Föreställning_Längd_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `PR_LEN_ID`,
                max(`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
                max_by(`Metadata_PR_LEN`, `PR_LEN_PositedAt`) AS `Metadata_PR_LEN`,
                max_by(`PR_LEN_Reliability`, `PR_LEN_PositedAt`) AS `PR_LEN_Reliability`
            FROM
                `attributes`.`PR_LEN_Föreställning_Längd_Annex`
            GROUP BY
                `PR_LEN_ID`
        ) a
        ON
            a.`PR_LEN_ID` = p.`PR_LEN_ID`
        WHERE
            a.`PR_LEN_Reliability` = 1
        GROUP BY
            p.`PR_LEN_PR_ID`,
            p.`PR_LEN_ChangedAt`
    ) v
) `LEN`
ON
    `LEN`.`PR_LEN_PR_ID` = `PR`.`PR_ID`
AND
    `LEN`.`PR_LEN_ChangedAt` <= CAST(timepoints.`inspectedTimepoint` AS date)
AND (
    `LEN`.`until` IS NULL
OR
    `LEN`.`until` > CAST(timepoints.`inspectedTimepoint` AS date)
)
;
