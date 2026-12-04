-- ANCHOR TEMPORAL PERSPECTIVES ----------------------------------------------------------------------------------------
--
-- Concurrent-reliance-temporal anchor perspectives: time traveling (t), latest (l), point-in-time (p), now (n) and
-- difference (d), all views. StarRocks has no function that returns a table, so a perspective that takes an argument reads
-- it from a user variable, which a view reads from the session that queries it, when it is queried:
--
--   SET @positor = 0, @changingTimepoint = '2024-06-01', @positingTimepoint = '2024-07-01', @assertion = '+';
--   SELECT * FROM tAC_Actor;                              what the positor knew at the positing time about the changing time
--   SET @changingTimepoint = '2024-06-01';
--   SELECT * FROM pAC_Actor;                              what every positor knows now about the changing time
--
--   SET @intervalStart = '2024-01-01', @intervalEnd = '2024-12-31';
--   SET @selection = 'NAM PLV';                           the mnemonics of the attributes whose changes to show (NULL: all)
--   SELECT * FROM dAC_Actor;
--
-- A variable that is not set is NULL. Then the time-traveling perspective shows nothing for an unset @positor, and every
-- kind of assertion for an unset @assertion ('+', '-' or '?' otherwise); and as in the other temporalizations, a
-- perspective that reads an unset time has no value of a historized attribute (of any attribute, for @positingTimepoint),
-- and a difference perspective no row. The latest, point-in-time and now perspectives show, for each positor in the table
-- of positors, the positive assertions (up to no changing time, @changingTimepoint, or now) as they are known now.
--
-- For each attribute and positor a perspective shows, of the latest annex row of each posit (up to the positing time),
-- the assertion asked for at the latest changing time (up to the changing time) that has an assertion which is not a
-- retraction, which supersedes those before it whatever its sign, and of those the one posited last, and of those the
-- most reliable. It is found with windows and a GROUP BY, the last of them on the anchor's identity and the positor, and its
-- knot is joined inside it. StarRocks then knows that there is one row for each anchor and positor, and leaves the join out
-- of a query that does not use the attribute (table pruning, off by default: see the beginning of the script).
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
    `NAM`.`ST_NAM_Positor`,
    `NAM`.`ST_NAM_Reliability`,
    `NAM`.`ST_NAM_Assertion`,
    `NAM`.`ST_NAM_Scen_Namn`,
    `LOC`.`ST_LOC_ST_ID`,
    `LOC`.`Metadata_ST_LOC`,
    `LOC`.`ST_LOC_ID`,
    `LOC`.`ST_LOC_PositedAt`,
    `LOC`.`ST_LOC_Positor`,
    `LOC`.`ST_LOC_Reliability`,
    `LOC`.`ST_LOC_Assertion`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Scen_Plats`,
    `AVG`.`ST_AVG_ST_ID`,
    `AVG`.`Metadata_ST_AVG`,
    `AVG`.`ST_AVG_ID`,
    `AVG`.`ST_AVG_ChangedAt`,
    `AVG`.`ST_AVG_PositedAt`,
    `AVG`.`ST_AVG_Positor`,
    `AVG`.`ST_AVG_Reliability`,
    `AVG`.`ST_AVG_Assertion`,
    `AVG`.`ST_AVG_UTL_Utnyttjande`,
    `AVG`.`ST_AVG_Metadata_UTL`,
    `AVG`.`ST_AVG_UTL_ID`,
    `MIN`.`ST_MIN_ST_ID`,
    `MIN`.`Metadata_ST_MIN`,
    `MIN`.`ST_MIN_ID`,
    `MIN`.`ST_MIN_PositedAt`,
    `MIN`.`ST_MIN_Positor`,
    `MIN`.`ST_MIN_Reliability`,
    `MIN`.`ST_MIN_Assertion`,
    `MIN`.`ST_MIN_UTL_Utnyttjande`,
    `MIN`.`ST_MIN_Metadata_UTL`,
    `MIN`.`ST_MIN_UTL_ID`
FROM
    `anchors`.`ST_Scen` `ST`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_NAM_ST_ID`,
        y.`ST_NAM_Positor`,
        any_value(y.`Metadata_ST_NAM`) AS `Metadata_ST_NAM`,
        any_value(y.`ST_NAM_ID`) AS `ST_NAM_ID`,
        any_value(y.`ST_NAM_ChangedAt`) AS `ST_NAM_ChangedAt`,
        any_value(y.`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
        any_value(y.`ST_NAM_Reliability`) AS `ST_NAM_Reliability`,
        any_value(y.`ST_NAM_Assertion`) AS `ST_NAM_Assertion`,
        any_value(y.`ST_NAM_Scen_Namn`) AS `ST_NAM_Scen_Namn`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_NAM_Positor`, x.`ST_NAM_ST_ID`
                ORDER BY
                    x.`ST_NAM_ChangedAt` DESC,
                    x.`ST_NAM_PositedAt` DESC,
                    x.`ST_NAM_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_NAM_ID`,
                p.`ST_NAM_ST_ID`,
                p.`ST_NAM_ChangedAt`,
                p.`ST_NAM_Scen_Namn`,
                a.`Metadata_ST_NAM`,
                a.`ST_NAM_Positor`,
                a.`ST_NAM_PositedAt`,
                a.`ST_NAM_Reliability`,
                a.`ST_NAM_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`ST_NAM_Assertion` <> '?', p.`ST_NAM_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`ST_NAM_Positor`, p.`ST_NAM_ST_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`ST_NAM_Scen_Namn_Posit` p
            JOIN (
                SELECT
                    `ST_NAM_ID`,
                    `ST_NAM_Positor`,
                    max(`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
                    max_by(`Metadata_ST_NAM`, `ST_NAM_PositedAt`) AS `Metadata_ST_NAM`,
                    max_by(`ST_NAM_Reliability`, `ST_NAM_PositedAt`) AS `ST_NAM_Reliability`,
                    max_by(`ST_NAM_Assertion`, `ST_NAM_PositedAt`) AS `ST_NAM_Assertion`
                FROM
                    `attributes`.`ST_NAM_Scen_Namn_Annex`
                WHERE
                    `ST_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `ST_NAM_ID`,
                    `ST_NAM_Positor`
            ) a
            ON
                a.`ST_NAM_ID` = p.`ST_NAM_ID`
            WHERE
                p.`ST_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) x
        WHERE
            x.`ST_NAM_Assertion` = COALESCE(@assertion, x.`ST_NAM_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE(@assertion, '?') = '?'
        OR
            x.`ST_NAM_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_NAM_ST_ID`,
        y.`ST_NAM_Positor`
) `NAM`
ON
    `NAM`.`ST_NAM_ST_ID` = `ST`.`ST_ID`
AND
    `NAM`.`ST_NAM_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_LOC_ST_ID`,
        y.`ST_LOC_Positor`,
        any_value(y.`Metadata_ST_LOC`) AS `Metadata_ST_LOC`,
        any_value(y.`ST_LOC_ID`) AS `ST_LOC_ID`,
        any_value(y.`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
        any_value(y.`ST_LOC_Reliability`) AS `ST_LOC_Reliability`,
        any_value(y.`ST_LOC_Assertion`) AS `ST_LOC_Assertion`,
        any_value(y.`ST_LOC_Checksum`) AS `ST_LOC_Checksum`,
        any_value(y.`ST_LOC_Scen_Plats`) AS `ST_LOC_Scen_Plats`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_LOC_Positor`, x.`ST_LOC_ST_ID`
                ORDER BY
                    x.`ST_LOC_PositedAt` DESC,
                    x.`ST_LOC_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_LOC_ID`,
                p.`ST_LOC_ST_ID`,
                p.`ST_LOC_Checksum`,
                p.`ST_LOC_Scen_Plats`,
                a.`Metadata_ST_LOC`,
                a.`ST_LOC_Positor`,
                a.`ST_LOC_PositedAt`,
                a.`ST_LOC_Reliability`,
                a.`ST_LOC_Assertion`
            FROM
                `attributes`.`ST_LOC_Scen_Plats_Posit` p
            JOIN (
                SELECT
                    `ST_LOC_ID`,
                    `ST_LOC_Positor`,
                    max(`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
                    max_by(`Metadata_ST_LOC`, `ST_LOC_PositedAt`) AS `Metadata_ST_LOC`,
                    max_by(`ST_LOC_Reliability`, `ST_LOC_PositedAt`) AS `ST_LOC_Reliability`,
                    max_by(`ST_LOC_Assertion`, `ST_LOC_PositedAt`) AS `ST_LOC_Assertion`
                FROM
                    `attributes`.`ST_LOC_Scen_Plats_Annex`
                WHERE
                    `ST_LOC_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `ST_LOC_ID`,
                    `ST_LOC_Positor`
            ) a
            ON
                a.`ST_LOC_ID` = p.`ST_LOC_ID`
        ) x
        WHERE
            x.`ST_LOC_Assertion` = COALESCE(@assertion, x.`ST_LOC_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_LOC_ST_ID`,
        y.`ST_LOC_Positor`
) `LOC`
ON
    `LOC`.`ST_LOC_ST_ID` = `ST`.`ST_ID`
AND
    `LOC`.`ST_LOC_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_AVG_ST_ID`,
        y.`ST_AVG_Positor`,
        any_value(y.`Metadata_ST_AVG`) AS `Metadata_ST_AVG`,
        any_value(y.`ST_AVG_ID`) AS `ST_AVG_ID`,
        any_value(y.`ST_AVG_ChangedAt`) AS `ST_AVG_ChangedAt`,
        any_value(y.`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
        any_value(y.`ST_AVG_Reliability`) AS `ST_AVG_Reliability`,
        any_value(y.`ST_AVG_Assertion`) AS `ST_AVG_Assertion`,
        any_value(k.`UTL_Utnyttjande`) AS `ST_AVG_UTL_Utnyttjande`,
        any_value(k.`Metadata_UTL`) AS `ST_AVG_Metadata_UTL`,
        any_value(y.`ST_AVG_UTL_ID`) AS `ST_AVG_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_AVG_Positor`, x.`ST_AVG_ST_ID`
                ORDER BY
                    x.`ST_AVG_ChangedAt` DESC,
                    x.`ST_AVG_PositedAt` DESC,
                    x.`ST_AVG_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_AVG_ID`,
                p.`ST_AVG_ST_ID`,
                p.`ST_AVG_ChangedAt`,
                p.`ST_AVG_UTL_ID`,
                a.`Metadata_ST_AVG`,
                a.`ST_AVG_Positor`,
                a.`ST_AVG_PositedAt`,
                a.`ST_AVG_Reliability`,
                a.`ST_AVG_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`ST_AVG_Assertion` <> '?', p.`ST_AVG_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`ST_AVG_Positor`, p.`ST_AVG_ST_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`ST_AVG_Scen_Medel_Posit` p
            JOIN (
                SELECT
                    `ST_AVG_ID`,
                    `ST_AVG_Positor`,
                    max(`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
                    max_by(`Metadata_ST_AVG`, `ST_AVG_PositedAt`) AS `Metadata_ST_AVG`,
                    max_by(`ST_AVG_Reliability`, `ST_AVG_PositedAt`) AS `ST_AVG_Reliability`,
                    max_by(`ST_AVG_Assertion`, `ST_AVG_PositedAt`) AS `ST_AVG_Assertion`
                FROM
                    `attributes`.`ST_AVG_Scen_Medel_Annex`
                WHERE
                    `ST_AVG_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `ST_AVG_ID`,
                    `ST_AVG_Positor`
            ) a
            ON
                a.`ST_AVG_ID` = p.`ST_AVG_ID`
            WHERE
                p.`ST_AVG_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) x
        WHERE
            x.`ST_AVG_Assertion` = COALESCE(@assertion, x.`ST_AVG_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE(@assertion, '?') = '?'
        OR
            x.`ST_AVG_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = y.`ST_AVG_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_AVG_ST_ID`,
        y.`ST_AVG_Positor`
) `AVG`
ON
    `AVG`.`ST_AVG_ST_ID` = `ST`.`ST_ID`
AND
    `AVG`.`ST_AVG_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_MIN_ST_ID`,
        y.`ST_MIN_Positor`,
        any_value(y.`Metadata_ST_MIN`) AS `Metadata_ST_MIN`,
        any_value(y.`ST_MIN_ID`) AS `ST_MIN_ID`,
        any_value(y.`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
        any_value(y.`ST_MIN_Reliability`) AS `ST_MIN_Reliability`,
        any_value(y.`ST_MIN_Assertion`) AS `ST_MIN_Assertion`,
        any_value(k.`UTL_Utnyttjande`) AS `ST_MIN_UTL_Utnyttjande`,
        any_value(k.`Metadata_UTL`) AS `ST_MIN_Metadata_UTL`,
        any_value(y.`ST_MIN_UTL_ID`) AS `ST_MIN_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_MIN_Positor`, x.`ST_MIN_ST_ID`
                ORDER BY
                    x.`ST_MIN_PositedAt` DESC,
                    x.`ST_MIN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_MIN_ID`,
                p.`ST_MIN_ST_ID`,
                p.`ST_MIN_UTL_ID`,
                a.`Metadata_ST_MIN`,
                a.`ST_MIN_Positor`,
                a.`ST_MIN_PositedAt`,
                a.`ST_MIN_Reliability`,
                a.`ST_MIN_Assertion`
            FROM
                `attributes`.`ST_MIN_Scen_Minimum_Posit` p
            JOIN (
                SELECT
                    `ST_MIN_ID`,
                    `ST_MIN_Positor`,
                    max(`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
                    max_by(`Metadata_ST_MIN`, `ST_MIN_PositedAt`) AS `Metadata_ST_MIN`,
                    max_by(`ST_MIN_Reliability`, `ST_MIN_PositedAt`) AS `ST_MIN_Reliability`,
                    max_by(`ST_MIN_Assertion`, `ST_MIN_PositedAt`) AS `ST_MIN_Assertion`
                FROM
                    `attributes`.`ST_MIN_Scen_Minimum_Annex`
                WHERE
                    `ST_MIN_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `ST_MIN_ID`,
                    `ST_MIN_Positor`
            ) a
            ON
                a.`ST_MIN_ID` = p.`ST_MIN_ID`
        ) x
        WHERE
            x.`ST_MIN_Assertion` = COALESCE(@assertion, x.`ST_MIN_Assertion`)
    ) y
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = y.`ST_MIN_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_MIN_ST_ID`,
        y.`ST_MIN_Positor`
) `MIN`
ON
    `MIN`.`ST_MIN_ST_ID` = `ST`.`ST_ID`
AND
    `MIN`.`ST_MIN_Positor` = positors.`Positor`
WHERE
    positors.`Positor` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `anchors`.`lST_Scen` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `ST`.`ST_ID`,
    `ST`.`Metadata_ST`,
    `NAM`.`ST_NAM_ST_ID`,
    `NAM`.`Metadata_ST_NAM`,
    `NAM`.`ST_NAM_ID`,
    `NAM`.`ST_NAM_ChangedAt`,
    `NAM`.`ST_NAM_PositedAt`,
    `NAM`.`ST_NAM_Positor`,
    `NAM`.`ST_NAM_Reliability`,
    `NAM`.`ST_NAM_Assertion`,
    `NAM`.`ST_NAM_Scen_Namn`,
    `LOC`.`ST_LOC_ST_ID`,
    `LOC`.`Metadata_ST_LOC`,
    `LOC`.`ST_LOC_ID`,
    `LOC`.`ST_LOC_PositedAt`,
    `LOC`.`ST_LOC_Positor`,
    `LOC`.`ST_LOC_Reliability`,
    `LOC`.`ST_LOC_Assertion`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Scen_Plats`,
    `AVG`.`ST_AVG_ST_ID`,
    `AVG`.`Metadata_ST_AVG`,
    `AVG`.`ST_AVG_ID`,
    `AVG`.`ST_AVG_ChangedAt`,
    `AVG`.`ST_AVG_PositedAt`,
    `AVG`.`ST_AVG_Positor`,
    `AVG`.`ST_AVG_Reliability`,
    `AVG`.`ST_AVG_Assertion`,
    `AVG`.`ST_AVG_UTL_Utnyttjande`,
    `AVG`.`ST_AVG_Metadata_UTL`,
    `AVG`.`ST_AVG_UTL_ID`,
    `MIN`.`ST_MIN_ST_ID`,
    `MIN`.`Metadata_ST_MIN`,
    `MIN`.`ST_MIN_ID`,
    `MIN`.`ST_MIN_PositedAt`,
    `MIN`.`ST_MIN_Positor`,
    `MIN`.`ST_MIN_Reliability`,
    `MIN`.`ST_MIN_Assertion`,
    `MIN`.`ST_MIN_UTL_Utnyttjande`,
    `MIN`.`ST_MIN_Metadata_UTL`,
    `MIN`.`ST_MIN_UTL_ID`
FROM
    `anchors`.`ST_Scen` `ST`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_NAM_ST_ID`,
        y.`ST_NAM_Positor`,
        any_value(y.`Metadata_ST_NAM`) AS `Metadata_ST_NAM`,
        any_value(y.`ST_NAM_ID`) AS `ST_NAM_ID`,
        any_value(y.`ST_NAM_ChangedAt`) AS `ST_NAM_ChangedAt`,
        any_value(y.`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
        any_value(y.`ST_NAM_Reliability`) AS `ST_NAM_Reliability`,
        any_value(y.`ST_NAM_Assertion`) AS `ST_NAM_Assertion`,
        any_value(y.`ST_NAM_Scen_Namn`) AS `ST_NAM_Scen_Namn`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_NAM_Positor`, x.`ST_NAM_ST_ID`
                ORDER BY
                    x.`ST_NAM_ChangedAt` DESC,
                    x.`ST_NAM_PositedAt` DESC,
                    x.`ST_NAM_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_NAM_ID`,
                p.`ST_NAM_ST_ID`,
                p.`ST_NAM_ChangedAt`,
                p.`ST_NAM_Scen_Namn`,
                a.`Metadata_ST_NAM`,
                a.`ST_NAM_Positor`,
                a.`ST_NAM_PositedAt`,
                a.`ST_NAM_Reliability`,
                a.`ST_NAM_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`ST_NAM_Assertion` <> '?', p.`ST_NAM_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`ST_NAM_Positor`, p.`ST_NAM_ST_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`ST_NAM_Scen_Namn_Posit` p
            JOIN (
                SELECT
                    `ST_NAM_ID`,
                    `ST_NAM_Positor`,
                    max(`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
                    max_by(`Metadata_ST_NAM`, `ST_NAM_PositedAt`) AS `Metadata_ST_NAM`,
                    max_by(`ST_NAM_Reliability`, `ST_NAM_PositedAt`) AS `ST_NAM_Reliability`,
                    max_by(`ST_NAM_Assertion`, `ST_NAM_PositedAt`) AS `ST_NAM_Assertion`
                FROM
                    `attributes`.`ST_NAM_Scen_Namn_Annex`
                GROUP BY
                    `ST_NAM_ID`,
                    `ST_NAM_Positor`
            ) a
            ON
                a.`ST_NAM_ID` = p.`ST_NAM_ID`
        ) x
        WHERE
            x.`ST_NAM_Assertion` = COALESCE('+', x.`ST_NAM_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`ST_NAM_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_NAM_ST_ID`,
        y.`ST_NAM_Positor`
) `NAM`
ON
    `NAM`.`ST_NAM_ST_ID` = `ST`.`ST_ID`
AND
    `NAM`.`ST_NAM_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_LOC_ST_ID`,
        y.`ST_LOC_Positor`,
        any_value(y.`Metadata_ST_LOC`) AS `Metadata_ST_LOC`,
        any_value(y.`ST_LOC_ID`) AS `ST_LOC_ID`,
        any_value(y.`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
        any_value(y.`ST_LOC_Reliability`) AS `ST_LOC_Reliability`,
        any_value(y.`ST_LOC_Assertion`) AS `ST_LOC_Assertion`,
        any_value(y.`ST_LOC_Checksum`) AS `ST_LOC_Checksum`,
        any_value(y.`ST_LOC_Scen_Plats`) AS `ST_LOC_Scen_Plats`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_LOC_Positor`, x.`ST_LOC_ST_ID`
                ORDER BY
                    x.`ST_LOC_PositedAt` DESC,
                    x.`ST_LOC_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_LOC_ID`,
                p.`ST_LOC_ST_ID`,
                p.`ST_LOC_Checksum`,
                p.`ST_LOC_Scen_Plats`,
                a.`Metadata_ST_LOC`,
                a.`ST_LOC_Positor`,
                a.`ST_LOC_PositedAt`,
                a.`ST_LOC_Reliability`,
                a.`ST_LOC_Assertion`
            FROM
                `attributes`.`ST_LOC_Scen_Plats_Posit` p
            JOIN (
                SELECT
                    `ST_LOC_ID`,
                    `ST_LOC_Positor`,
                    max(`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
                    max_by(`Metadata_ST_LOC`, `ST_LOC_PositedAt`) AS `Metadata_ST_LOC`,
                    max_by(`ST_LOC_Reliability`, `ST_LOC_PositedAt`) AS `ST_LOC_Reliability`,
                    max_by(`ST_LOC_Assertion`, `ST_LOC_PositedAt`) AS `ST_LOC_Assertion`
                FROM
                    `attributes`.`ST_LOC_Scen_Plats_Annex`
                GROUP BY
                    `ST_LOC_ID`,
                    `ST_LOC_Positor`
            ) a
            ON
                a.`ST_LOC_ID` = p.`ST_LOC_ID`
        ) x
        WHERE
            x.`ST_LOC_Assertion` = COALESCE('+', x.`ST_LOC_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_LOC_ST_ID`,
        y.`ST_LOC_Positor`
) `LOC`
ON
    `LOC`.`ST_LOC_ST_ID` = `ST`.`ST_ID`
AND
    `LOC`.`ST_LOC_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_AVG_ST_ID`,
        y.`ST_AVG_Positor`,
        any_value(y.`Metadata_ST_AVG`) AS `Metadata_ST_AVG`,
        any_value(y.`ST_AVG_ID`) AS `ST_AVG_ID`,
        any_value(y.`ST_AVG_ChangedAt`) AS `ST_AVG_ChangedAt`,
        any_value(y.`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
        any_value(y.`ST_AVG_Reliability`) AS `ST_AVG_Reliability`,
        any_value(y.`ST_AVG_Assertion`) AS `ST_AVG_Assertion`,
        any_value(k.`UTL_Utnyttjande`) AS `ST_AVG_UTL_Utnyttjande`,
        any_value(k.`Metadata_UTL`) AS `ST_AVG_Metadata_UTL`,
        any_value(y.`ST_AVG_UTL_ID`) AS `ST_AVG_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_AVG_Positor`, x.`ST_AVG_ST_ID`
                ORDER BY
                    x.`ST_AVG_ChangedAt` DESC,
                    x.`ST_AVG_PositedAt` DESC,
                    x.`ST_AVG_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_AVG_ID`,
                p.`ST_AVG_ST_ID`,
                p.`ST_AVG_ChangedAt`,
                p.`ST_AVG_UTL_ID`,
                a.`Metadata_ST_AVG`,
                a.`ST_AVG_Positor`,
                a.`ST_AVG_PositedAt`,
                a.`ST_AVG_Reliability`,
                a.`ST_AVG_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`ST_AVG_Assertion` <> '?', p.`ST_AVG_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`ST_AVG_Positor`, p.`ST_AVG_ST_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`ST_AVG_Scen_Medel_Posit` p
            JOIN (
                SELECT
                    `ST_AVG_ID`,
                    `ST_AVG_Positor`,
                    max(`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
                    max_by(`Metadata_ST_AVG`, `ST_AVG_PositedAt`) AS `Metadata_ST_AVG`,
                    max_by(`ST_AVG_Reliability`, `ST_AVG_PositedAt`) AS `ST_AVG_Reliability`,
                    max_by(`ST_AVG_Assertion`, `ST_AVG_PositedAt`) AS `ST_AVG_Assertion`
                FROM
                    `attributes`.`ST_AVG_Scen_Medel_Annex`
                GROUP BY
                    `ST_AVG_ID`,
                    `ST_AVG_Positor`
            ) a
            ON
                a.`ST_AVG_ID` = p.`ST_AVG_ID`
        ) x
        WHERE
            x.`ST_AVG_Assertion` = COALESCE('+', x.`ST_AVG_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`ST_AVG_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = y.`ST_AVG_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_AVG_ST_ID`,
        y.`ST_AVG_Positor`
) `AVG`
ON
    `AVG`.`ST_AVG_ST_ID` = `ST`.`ST_ID`
AND
    `AVG`.`ST_AVG_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_MIN_ST_ID`,
        y.`ST_MIN_Positor`,
        any_value(y.`Metadata_ST_MIN`) AS `Metadata_ST_MIN`,
        any_value(y.`ST_MIN_ID`) AS `ST_MIN_ID`,
        any_value(y.`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
        any_value(y.`ST_MIN_Reliability`) AS `ST_MIN_Reliability`,
        any_value(y.`ST_MIN_Assertion`) AS `ST_MIN_Assertion`,
        any_value(k.`UTL_Utnyttjande`) AS `ST_MIN_UTL_Utnyttjande`,
        any_value(k.`Metadata_UTL`) AS `ST_MIN_Metadata_UTL`,
        any_value(y.`ST_MIN_UTL_ID`) AS `ST_MIN_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_MIN_Positor`, x.`ST_MIN_ST_ID`
                ORDER BY
                    x.`ST_MIN_PositedAt` DESC,
                    x.`ST_MIN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_MIN_ID`,
                p.`ST_MIN_ST_ID`,
                p.`ST_MIN_UTL_ID`,
                a.`Metadata_ST_MIN`,
                a.`ST_MIN_Positor`,
                a.`ST_MIN_PositedAt`,
                a.`ST_MIN_Reliability`,
                a.`ST_MIN_Assertion`
            FROM
                `attributes`.`ST_MIN_Scen_Minimum_Posit` p
            JOIN (
                SELECT
                    `ST_MIN_ID`,
                    `ST_MIN_Positor`,
                    max(`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
                    max_by(`Metadata_ST_MIN`, `ST_MIN_PositedAt`) AS `Metadata_ST_MIN`,
                    max_by(`ST_MIN_Reliability`, `ST_MIN_PositedAt`) AS `ST_MIN_Reliability`,
                    max_by(`ST_MIN_Assertion`, `ST_MIN_PositedAt`) AS `ST_MIN_Assertion`
                FROM
                    `attributes`.`ST_MIN_Scen_Minimum_Annex`
                GROUP BY
                    `ST_MIN_ID`,
                    `ST_MIN_Positor`
            ) a
            ON
                a.`ST_MIN_ID` = p.`ST_MIN_ID`
        ) x
        WHERE
            x.`ST_MIN_Assertion` = COALESCE('+', x.`ST_MIN_Assertion`)
    ) y
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = y.`ST_MIN_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_MIN_ST_ID`,
        y.`ST_MIN_Positor`
) `MIN`
ON
    `MIN`.`ST_MIN_ST_ID` = `ST`.`ST_ID`
AND
    `MIN`.`ST_MIN_Positor` = positors.`Positor`
;
CREATE OR REPLACE VIEW `anchors`.`pST_Scen` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `ST`.`ST_ID`,
    `ST`.`Metadata_ST`,
    `NAM`.`ST_NAM_ST_ID`,
    `NAM`.`Metadata_ST_NAM`,
    `NAM`.`ST_NAM_ID`,
    `NAM`.`ST_NAM_ChangedAt`,
    `NAM`.`ST_NAM_PositedAt`,
    `NAM`.`ST_NAM_Positor`,
    `NAM`.`ST_NAM_Reliability`,
    `NAM`.`ST_NAM_Assertion`,
    `NAM`.`ST_NAM_Scen_Namn`,
    `LOC`.`ST_LOC_ST_ID`,
    `LOC`.`Metadata_ST_LOC`,
    `LOC`.`ST_LOC_ID`,
    `LOC`.`ST_LOC_PositedAt`,
    `LOC`.`ST_LOC_Positor`,
    `LOC`.`ST_LOC_Reliability`,
    `LOC`.`ST_LOC_Assertion`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Scen_Plats`,
    `AVG`.`ST_AVG_ST_ID`,
    `AVG`.`Metadata_ST_AVG`,
    `AVG`.`ST_AVG_ID`,
    `AVG`.`ST_AVG_ChangedAt`,
    `AVG`.`ST_AVG_PositedAt`,
    `AVG`.`ST_AVG_Positor`,
    `AVG`.`ST_AVG_Reliability`,
    `AVG`.`ST_AVG_Assertion`,
    `AVG`.`ST_AVG_UTL_Utnyttjande`,
    `AVG`.`ST_AVG_Metadata_UTL`,
    `AVG`.`ST_AVG_UTL_ID`,
    `MIN`.`ST_MIN_ST_ID`,
    `MIN`.`Metadata_ST_MIN`,
    `MIN`.`ST_MIN_ID`,
    `MIN`.`ST_MIN_PositedAt`,
    `MIN`.`ST_MIN_Positor`,
    `MIN`.`ST_MIN_Reliability`,
    `MIN`.`ST_MIN_Assertion`,
    `MIN`.`ST_MIN_UTL_Utnyttjande`,
    `MIN`.`ST_MIN_Metadata_UTL`,
    `MIN`.`ST_MIN_UTL_ID`
FROM
    `anchors`.`ST_Scen` `ST`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_NAM_ST_ID`,
        y.`ST_NAM_Positor`,
        any_value(y.`Metadata_ST_NAM`) AS `Metadata_ST_NAM`,
        any_value(y.`ST_NAM_ID`) AS `ST_NAM_ID`,
        any_value(y.`ST_NAM_ChangedAt`) AS `ST_NAM_ChangedAt`,
        any_value(y.`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
        any_value(y.`ST_NAM_Reliability`) AS `ST_NAM_Reliability`,
        any_value(y.`ST_NAM_Assertion`) AS `ST_NAM_Assertion`,
        any_value(y.`ST_NAM_Scen_Namn`) AS `ST_NAM_Scen_Namn`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_NAM_Positor`, x.`ST_NAM_ST_ID`
                ORDER BY
                    x.`ST_NAM_ChangedAt` DESC,
                    x.`ST_NAM_PositedAt` DESC,
                    x.`ST_NAM_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_NAM_ID`,
                p.`ST_NAM_ST_ID`,
                p.`ST_NAM_ChangedAt`,
                p.`ST_NAM_Scen_Namn`,
                a.`Metadata_ST_NAM`,
                a.`ST_NAM_Positor`,
                a.`ST_NAM_PositedAt`,
                a.`ST_NAM_Reliability`,
                a.`ST_NAM_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`ST_NAM_Assertion` <> '?', p.`ST_NAM_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`ST_NAM_Positor`, p.`ST_NAM_ST_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`ST_NAM_Scen_Namn_Posit` p
            JOIN (
                SELECT
                    `ST_NAM_ID`,
                    `ST_NAM_Positor`,
                    max(`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
                    max_by(`Metadata_ST_NAM`, `ST_NAM_PositedAt`) AS `Metadata_ST_NAM`,
                    max_by(`ST_NAM_Reliability`, `ST_NAM_PositedAt`) AS `ST_NAM_Reliability`,
                    max_by(`ST_NAM_Assertion`, `ST_NAM_PositedAt`) AS `ST_NAM_Assertion`
                FROM
                    `attributes`.`ST_NAM_Scen_Namn_Annex`
                GROUP BY
                    `ST_NAM_ID`,
                    `ST_NAM_Positor`
            ) a
            ON
                a.`ST_NAM_ID` = p.`ST_NAM_ID`
            WHERE
                p.`ST_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) x
        WHERE
            x.`ST_NAM_Assertion` = COALESCE('+', x.`ST_NAM_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`ST_NAM_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_NAM_ST_ID`,
        y.`ST_NAM_Positor`
) `NAM`
ON
    `NAM`.`ST_NAM_ST_ID` = `ST`.`ST_ID`
AND
    `NAM`.`ST_NAM_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_LOC_ST_ID`,
        y.`ST_LOC_Positor`,
        any_value(y.`Metadata_ST_LOC`) AS `Metadata_ST_LOC`,
        any_value(y.`ST_LOC_ID`) AS `ST_LOC_ID`,
        any_value(y.`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
        any_value(y.`ST_LOC_Reliability`) AS `ST_LOC_Reliability`,
        any_value(y.`ST_LOC_Assertion`) AS `ST_LOC_Assertion`,
        any_value(y.`ST_LOC_Checksum`) AS `ST_LOC_Checksum`,
        any_value(y.`ST_LOC_Scen_Plats`) AS `ST_LOC_Scen_Plats`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_LOC_Positor`, x.`ST_LOC_ST_ID`
                ORDER BY
                    x.`ST_LOC_PositedAt` DESC,
                    x.`ST_LOC_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_LOC_ID`,
                p.`ST_LOC_ST_ID`,
                p.`ST_LOC_Checksum`,
                p.`ST_LOC_Scen_Plats`,
                a.`Metadata_ST_LOC`,
                a.`ST_LOC_Positor`,
                a.`ST_LOC_PositedAt`,
                a.`ST_LOC_Reliability`,
                a.`ST_LOC_Assertion`
            FROM
                `attributes`.`ST_LOC_Scen_Plats_Posit` p
            JOIN (
                SELECT
                    `ST_LOC_ID`,
                    `ST_LOC_Positor`,
                    max(`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
                    max_by(`Metadata_ST_LOC`, `ST_LOC_PositedAt`) AS `Metadata_ST_LOC`,
                    max_by(`ST_LOC_Reliability`, `ST_LOC_PositedAt`) AS `ST_LOC_Reliability`,
                    max_by(`ST_LOC_Assertion`, `ST_LOC_PositedAt`) AS `ST_LOC_Assertion`
                FROM
                    `attributes`.`ST_LOC_Scen_Plats_Annex`
                GROUP BY
                    `ST_LOC_ID`,
                    `ST_LOC_Positor`
            ) a
            ON
                a.`ST_LOC_ID` = p.`ST_LOC_ID`
        ) x
        WHERE
            x.`ST_LOC_Assertion` = COALESCE('+', x.`ST_LOC_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_LOC_ST_ID`,
        y.`ST_LOC_Positor`
) `LOC`
ON
    `LOC`.`ST_LOC_ST_ID` = `ST`.`ST_ID`
AND
    `LOC`.`ST_LOC_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_AVG_ST_ID`,
        y.`ST_AVG_Positor`,
        any_value(y.`Metadata_ST_AVG`) AS `Metadata_ST_AVG`,
        any_value(y.`ST_AVG_ID`) AS `ST_AVG_ID`,
        any_value(y.`ST_AVG_ChangedAt`) AS `ST_AVG_ChangedAt`,
        any_value(y.`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
        any_value(y.`ST_AVG_Reliability`) AS `ST_AVG_Reliability`,
        any_value(y.`ST_AVG_Assertion`) AS `ST_AVG_Assertion`,
        any_value(k.`UTL_Utnyttjande`) AS `ST_AVG_UTL_Utnyttjande`,
        any_value(k.`Metadata_UTL`) AS `ST_AVG_Metadata_UTL`,
        any_value(y.`ST_AVG_UTL_ID`) AS `ST_AVG_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_AVG_Positor`, x.`ST_AVG_ST_ID`
                ORDER BY
                    x.`ST_AVG_ChangedAt` DESC,
                    x.`ST_AVG_PositedAt` DESC,
                    x.`ST_AVG_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_AVG_ID`,
                p.`ST_AVG_ST_ID`,
                p.`ST_AVG_ChangedAt`,
                p.`ST_AVG_UTL_ID`,
                a.`Metadata_ST_AVG`,
                a.`ST_AVG_Positor`,
                a.`ST_AVG_PositedAt`,
                a.`ST_AVG_Reliability`,
                a.`ST_AVG_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`ST_AVG_Assertion` <> '?', p.`ST_AVG_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`ST_AVG_Positor`, p.`ST_AVG_ST_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`ST_AVG_Scen_Medel_Posit` p
            JOIN (
                SELECT
                    `ST_AVG_ID`,
                    `ST_AVG_Positor`,
                    max(`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
                    max_by(`Metadata_ST_AVG`, `ST_AVG_PositedAt`) AS `Metadata_ST_AVG`,
                    max_by(`ST_AVG_Reliability`, `ST_AVG_PositedAt`) AS `ST_AVG_Reliability`,
                    max_by(`ST_AVG_Assertion`, `ST_AVG_PositedAt`) AS `ST_AVG_Assertion`
                FROM
                    `attributes`.`ST_AVG_Scen_Medel_Annex`
                GROUP BY
                    `ST_AVG_ID`,
                    `ST_AVG_Positor`
            ) a
            ON
                a.`ST_AVG_ID` = p.`ST_AVG_ID`
            WHERE
                p.`ST_AVG_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) x
        WHERE
            x.`ST_AVG_Assertion` = COALESCE('+', x.`ST_AVG_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`ST_AVG_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = y.`ST_AVG_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_AVG_ST_ID`,
        y.`ST_AVG_Positor`
) `AVG`
ON
    `AVG`.`ST_AVG_ST_ID` = `ST`.`ST_ID`
AND
    `AVG`.`ST_AVG_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_MIN_ST_ID`,
        y.`ST_MIN_Positor`,
        any_value(y.`Metadata_ST_MIN`) AS `Metadata_ST_MIN`,
        any_value(y.`ST_MIN_ID`) AS `ST_MIN_ID`,
        any_value(y.`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
        any_value(y.`ST_MIN_Reliability`) AS `ST_MIN_Reliability`,
        any_value(y.`ST_MIN_Assertion`) AS `ST_MIN_Assertion`,
        any_value(k.`UTL_Utnyttjande`) AS `ST_MIN_UTL_Utnyttjande`,
        any_value(k.`Metadata_UTL`) AS `ST_MIN_Metadata_UTL`,
        any_value(y.`ST_MIN_UTL_ID`) AS `ST_MIN_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_MIN_Positor`, x.`ST_MIN_ST_ID`
                ORDER BY
                    x.`ST_MIN_PositedAt` DESC,
                    x.`ST_MIN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_MIN_ID`,
                p.`ST_MIN_ST_ID`,
                p.`ST_MIN_UTL_ID`,
                a.`Metadata_ST_MIN`,
                a.`ST_MIN_Positor`,
                a.`ST_MIN_PositedAt`,
                a.`ST_MIN_Reliability`,
                a.`ST_MIN_Assertion`
            FROM
                `attributes`.`ST_MIN_Scen_Minimum_Posit` p
            JOIN (
                SELECT
                    `ST_MIN_ID`,
                    `ST_MIN_Positor`,
                    max(`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
                    max_by(`Metadata_ST_MIN`, `ST_MIN_PositedAt`) AS `Metadata_ST_MIN`,
                    max_by(`ST_MIN_Reliability`, `ST_MIN_PositedAt`) AS `ST_MIN_Reliability`,
                    max_by(`ST_MIN_Assertion`, `ST_MIN_PositedAt`) AS `ST_MIN_Assertion`
                FROM
                    `attributes`.`ST_MIN_Scen_Minimum_Annex`
                GROUP BY
                    `ST_MIN_ID`,
                    `ST_MIN_Positor`
            ) a
            ON
                a.`ST_MIN_ID` = p.`ST_MIN_ID`
        ) x
        WHERE
            x.`ST_MIN_Assertion` = COALESCE('+', x.`ST_MIN_Assertion`)
    ) y
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = y.`ST_MIN_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_MIN_ST_ID`,
        y.`ST_MIN_Positor`
) `MIN`
ON
    `MIN`.`ST_MIN_ST_ID` = `ST`.`ST_ID`
AND
    `MIN`.`ST_MIN_Positor` = positors.`Positor`
;
CREATE OR REPLACE VIEW `anchors`.`nST_Scen` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `ST`.`ST_ID`,
    `ST`.`Metadata_ST`,
    `NAM`.`ST_NAM_ST_ID`,
    `NAM`.`Metadata_ST_NAM`,
    `NAM`.`ST_NAM_ID`,
    `NAM`.`ST_NAM_ChangedAt`,
    `NAM`.`ST_NAM_PositedAt`,
    `NAM`.`ST_NAM_Positor`,
    `NAM`.`ST_NAM_Reliability`,
    `NAM`.`ST_NAM_Assertion`,
    `NAM`.`ST_NAM_Scen_Namn`,
    `LOC`.`ST_LOC_ST_ID`,
    `LOC`.`Metadata_ST_LOC`,
    `LOC`.`ST_LOC_ID`,
    `LOC`.`ST_LOC_PositedAt`,
    `LOC`.`ST_LOC_Positor`,
    `LOC`.`ST_LOC_Reliability`,
    `LOC`.`ST_LOC_Assertion`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Scen_Plats`,
    `AVG`.`ST_AVG_ST_ID`,
    `AVG`.`Metadata_ST_AVG`,
    `AVG`.`ST_AVG_ID`,
    `AVG`.`ST_AVG_ChangedAt`,
    `AVG`.`ST_AVG_PositedAt`,
    `AVG`.`ST_AVG_Positor`,
    `AVG`.`ST_AVG_Reliability`,
    `AVG`.`ST_AVG_Assertion`,
    `AVG`.`ST_AVG_UTL_Utnyttjande`,
    `AVG`.`ST_AVG_Metadata_UTL`,
    `AVG`.`ST_AVG_UTL_ID`,
    `MIN`.`ST_MIN_ST_ID`,
    `MIN`.`Metadata_ST_MIN`,
    `MIN`.`ST_MIN_ID`,
    `MIN`.`ST_MIN_PositedAt`,
    `MIN`.`ST_MIN_Positor`,
    `MIN`.`ST_MIN_Reliability`,
    `MIN`.`ST_MIN_Assertion`,
    `MIN`.`ST_MIN_UTL_Utnyttjande`,
    `MIN`.`ST_MIN_Metadata_UTL`,
    `MIN`.`ST_MIN_UTL_ID`
FROM
    `anchors`.`ST_Scen` `ST`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_NAM_ST_ID`,
        y.`ST_NAM_Positor`,
        any_value(y.`Metadata_ST_NAM`) AS `Metadata_ST_NAM`,
        any_value(y.`ST_NAM_ID`) AS `ST_NAM_ID`,
        any_value(y.`ST_NAM_ChangedAt`) AS `ST_NAM_ChangedAt`,
        any_value(y.`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
        any_value(y.`ST_NAM_Reliability`) AS `ST_NAM_Reliability`,
        any_value(y.`ST_NAM_Assertion`) AS `ST_NAM_Assertion`,
        any_value(y.`ST_NAM_Scen_Namn`) AS `ST_NAM_Scen_Namn`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_NAM_Positor`, x.`ST_NAM_ST_ID`
                ORDER BY
                    x.`ST_NAM_ChangedAt` DESC,
                    x.`ST_NAM_PositedAt` DESC,
                    x.`ST_NAM_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_NAM_ID`,
                p.`ST_NAM_ST_ID`,
                p.`ST_NAM_ChangedAt`,
                p.`ST_NAM_Scen_Namn`,
                a.`Metadata_ST_NAM`,
                a.`ST_NAM_Positor`,
                a.`ST_NAM_PositedAt`,
                a.`ST_NAM_Reliability`,
                a.`ST_NAM_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`ST_NAM_Assertion` <> '?', p.`ST_NAM_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`ST_NAM_Positor`, p.`ST_NAM_ST_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`ST_NAM_Scen_Namn_Posit` p
            JOIN (
                SELECT
                    `ST_NAM_ID`,
                    `ST_NAM_Positor`,
                    max(`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
                    max_by(`Metadata_ST_NAM`, `ST_NAM_PositedAt`) AS `Metadata_ST_NAM`,
                    max_by(`ST_NAM_Reliability`, `ST_NAM_PositedAt`) AS `ST_NAM_Reliability`,
                    max_by(`ST_NAM_Assertion`, `ST_NAM_PositedAt`) AS `ST_NAM_Assertion`
                FROM
                    `attributes`.`ST_NAM_Scen_Namn_Annex`
                GROUP BY
                    `ST_NAM_ID`,
                    `ST_NAM_Positor`
            ) a
            ON
                a.`ST_NAM_ID` = p.`ST_NAM_ID`
            WHERE
                p.`ST_NAM_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        ) x
        WHERE
            x.`ST_NAM_Assertion` = COALESCE('+', x.`ST_NAM_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`ST_NAM_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_NAM_ST_ID`,
        y.`ST_NAM_Positor`
) `NAM`
ON
    `NAM`.`ST_NAM_ST_ID` = `ST`.`ST_ID`
AND
    `NAM`.`ST_NAM_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_LOC_ST_ID`,
        y.`ST_LOC_Positor`,
        any_value(y.`Metadata_ST_LOC`) AS `Metadata_ST_LOC`,
        any_value(y.`ST_LOC_ID`) AS `ST_LOC_ID`,
        any_value(y.`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
        any_value(y.`ST_LOC_Reliability`) AS `ST_LOC_Reliability`,
        any_value(y.`ST_LOC_Assertion`) AS `ST_LOC_Assertion`,
        any_value(y.`ST_LOC_Checksum`) AS `ST_LOC_Checksum`,
        any_value(y.`ST_LOC_Scen_Plats`) AS `ST_LOC_Scen_Plats`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_LOC_Positor`, x.`ST_LOC_ST_ID`
                ORDER BY
                    x.`ST_LOC_PositedAt` DESC,
                    x.`ST_LOC_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_LOC_ID`,
                p.`ST_LOC_ST_ID`,
                p.`ST_LOC_Checksum`,
                p.`ST_LOC_Scen_Plats`,
                a.`Metadata_ST_LOC`,
                a.`ST_LOC_Positor`,
                a.`ST_LOC_PositedAt`,
                a.`ST_LOC_Reliability`,
                a.`ST_LOC_Assertion`
            FROM
                `attributes`.`ST_LOC_Scen_Plats_Posit` p
            JOIN (
                SELECT
                    `ST_LOC_ID`,
                    `ST_LOC_Positor`,
                    max(`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
                    max_by(`Metadata_ST_LOC`, `ST_LOC_PositedAt`) AS `Metadata_ST_LOC`,
                    max_by(`ST_LOC_Reliability`, `ST_LOC_PositedAt`) AS `ST_LOC_Reliability`,
                    max_by(`ST_LOC_Assertion`, `ST_LOC_PositedAt`) AS `ST_LOC_Assertion`
                FROM
                    `attributes`.`ST_LOC_Scen_Plats_Annex`
                GROUP BY
                    `ST_LOC_ID`,
                    `ST_LOC_Positor`
            ) a
            ON
                a.`ST_LOC_ID` = p.`ST_LOC_ID`
        ) x
        WHERE
            x.`ST_LOC_Assertion` = COALESCE('+', x.`ST_LOC_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_LOC_ST_ID`,
        y.`ST_LOC_Positor`
) `LOC`
ON
    `LOC`.`ST_LOC_ST_ID` = `ST`.`ST_ID`
AND
    `LOC`.`ST_LOC_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_AVG_ST_ID`,
        y.`ST_AVG_Positor`,
        any_value(y.`Metadata_ST_AVG`) AS `Metadata_ST_AVG`,
        any_value(y.`ST_AVG_ID`) AS `ST_AVG_ID`,
        any_value(y.`ST_AVG_ChangedAt`) AS `ST_AVG_ChangedAt`,
        any_value(y.`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
        any_value(y.`ST_AVG_Reliability`) AS `ST_AVG_Reliability`,
        any_value(y.`ST_AVG_Assertion`) AS `ST_AVG_Assertion`,
        any_value(k.`UTL_Utnyttjande`) AS `ST_AVG_UTL_Utnyttjande`,
        any_value(k.`Metadata_UTL`) AS `ST_AVG_Metadata_UTL`,
        any_value(y.`ST_AVG_UTL_ID`) AS `ST_AVG_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_AVG_Positor`, x.`ST_AVG_ST_ID`
                ORDER BY
                    x.`ST_AVG_ChangedAt` DESC,
                    x.`ST_AVG_PositedAt` DESC,
                    x.`ST_AVG_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_AVG_ID`,
                p.`ST_AVG_ST_ID`,
                p.`ST_AVG_ChangedAt`,
                p.`ST_AVG_UTL_ID`,
                a.`Metadata_ST_AVG`,
                a.`ST_AVG_Positor`,
                a.`ST_AVG_PositedAt`,
                a.`ST_AVG_Reliability`,
                a.`ST_AVG_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`ST_AVG_Assertion` <> '?', p.`ST_AVG_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`ST_AVG_Positor`, p.`ST_AVG_ST_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`ST_AVG_Scen_Medel_Posit` p
            JOIN (
                SELECT
                    `ST_AVG_ID`,
                    `ST_AVG_Positor`,
                    max(`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
                    max_by(`Metadata_ST_AVG`, `ST_AVG_PositedAt`) AS `Metadata_ST_AVG`,
                    max_by(`ST_AVG_Reliability`, `ST_AVG_PositedAt`) AS `ST_AVG_Reliability`,
                    max_by(`ST_AVG_Assertion`, `ST_AVG_PositedAt`) AS `ST_AVG_Assertion`
                FROM
                    `attributes`.`ST_AVG_Scen_Medel_Annex`
                GROUP BY
                    `ST_AVG_ID`,
                    `ST_AVG_Positor`
            ) a
            ON
                a.`ST_AVG_ID` = p.`ST_AVG_ID`
            WHERE
                p.`ST_AVG_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        ) x
        WHERE
            x.`ST_AVG_Assertion` = COALESCE('+', x.`ST_AVG_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`ST_AVG_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = y.`ST_AVG_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_AVG_ST_ID`,
        y.`ST_AVG_Positor`
) `AVG`
ON
    `AVG`.`ST_AVG_ST_ID` = `ST`.`ST_ID`
AND
    `AVG`.`ST_AVG_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_MIN_ST_ID`,
        y.`ST_MIN_Positor`,
        any_value(y.`Metadata_ST_MIN`) AS `Metadata_ST_MIN`,
        any_value(y.`ST_MIN_ID`) AS `ST_MIN_ID`,
        any_value(y.`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
        any_value(y.`ST_MIN_Reliability`) AS `ST_MIN_Reliability`,
        any_value(y.`ST_MIN_Assertion`) AS `ST_MIN_Assertion`,
        any_value(k.`UTL_Utnyttjande`) AS `ST_MIN_UTL_Utnyttjande`,
        any_value(k.`Metadata_UTL`) AS `ST_MIN_Metadata_UTL`,
        any_value(y.`ST_MIN_UTL_ID`) AS `ST_MIN_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_MIN_Positor`, x.`ST_MIN_ST_ID`
                ORDER BY
                    x.`ST_MIN_PositedAt` DESC,
                    x.`ST_MIN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_MIN_ID`,
                p.`ST_MIN_ST_ID`,
                p.`ST_MIN_UTL_ID`,
                a.`Metadata_ST_MIN`,
                a.`ST_MIN_Positor`,
                a.`ST_MIN_PositedAt`,
                a.`ST_MIN_Reliability`,
                a.`ST_MIN_Assertion`
            FROM
                `attributes`.`ST_MIN_Scen_Minimum_Posit` p
            JOIN (
                SELECT
                    `ST_MIN_ID`,
                    `ST_MIN_Positor`,
                    max(`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
                    max_by(`Metadata_ST_MIN`, `ST_MIN_PositedAt`) AS `Metadata_ST_MIN`,
                    max_by(`ST_MIN_Reliability`, `ST_MIN_PositedAt`) AS `ST_MIN_Reliability`,
                    max_by(`ST_MIN_Assertion`, `ST_MIN_PositedAt`) AS `ST_MIN_Assertion`
                FROM
                    `attributes`.`ST_MIN_Scen_Minimum_Annex`
                GROUP BY
                    `ST_MIN_ID`,
                    `ST_MIN_Positor`
            ) a
            ON
                a.`ST_MIN_ID` = p.`ST_MIN_ID`
        ) x
        WHERE
            x.`ST_MIN_Assertion` = COALESCE('+', x.`ST_MIN_Assertion`)
    ) y
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = y.`ST_MIN_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_MIN_ST_ID`,
        y.`ST_MIN_Positor`
) `MIN`
ON
    `MIN`.`ST_MIN_ST_ID` = `ST`.`ST_ID`
AND
    `MIN`.`ST_MIN_Positor` = positors.`Positor`
;
-- the difference perspective: each change in the interval, with what is known now to be in effect then, for each positor:
-- the posit shown at each changing time is joined with the changing time until which it holds, when the next changing
-- time with an assertion that is not a retraction is
CREATE OR REPLACE VIEW `anchors`.`dST_Scen` AS
SELECT
    positors.`Positor`,
    timepoints.`inspectedTimepoint`,
    timepoints.`mnemonic`,
    `ST`.`ST_ID`,
    `ST`.`Metadata_ST`,
    `NAM`.`ST_NAM_ST_ID`,
    `NAM`.`Metadata_ST_NAM`,
    `NAM`.`ST_NAM_ID`,
    `NAM`.`ST_NAM_ChangedAt`,
    `NAM`.`ST_NAM_PositedAt`,
    `NAM`.`ST_NAM_Positor`,
    `NAM`.`ST_NAM_Reliability`,
    `NAM`.`ST_NAM_Assertion`,
    `NAM`.`ST_NAM_Scen_Namn`,
    `LOC`.`ST_LOC_ST_ID`,
    `LOC`.`Metadata_ST_LOC`,
    `LOC`.`ST_LOC_ID`,
    `LOC`.`ST_LOC_PositedAt`,
    `LOC`.`ST_LOC_Positor`,
    `LOC`.`ST_LOC_Reliability`,
    `LOC`.`ST_LOC_Assertion`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Scen_Plats`,
    `AVG`.`ST_AVG_ST_ID`,
    `AVG`.`Metadata_ST_AVG`,
    `AVG`.`ST_AVG_ID`,
    `AVG`.`ST_AVG_ChangedAt`,
    `AVG`.`ST_AVG_PositedAt`,
    `AVG`.`ST_AVG_Positor`,
    `AVG`.`ST_AVG_Reliability`,
    `AVG`.`ST_AVG_Assertion`,
    `kAVG`.`UTL_Utnyttjande` AS `ST_AVG_UTL_Utnyttjande`,
    `kAVG`.`Metadata_UTL` AS `ST_AVG_Metadata_UTL`,
    `AVG`.`ST_AVG_UTL_ID`,
    `MIN`.`ST_MIN_ST_ID`,
    `MIN`.`Metadata_ST_MIN`,
    `MIN`.`ST_MIN_ID`,
    `MIN`.`ST_MIN_PositedAt`,
    `MIN`.`ST_MIN_Positor`,
    `MIN`.`ST_MIN_Reliability`,
    `MIN`.`ST_MIN_Assertion`,
    `kMIN`.`UTL_Utnyttjande` AS `ST_MIN_UTL_Utnyttjande`,
    `kMIN`.`Metadata_UTL` AS `ST_MIN_Metadata_UTL`,
    `MIN`.`ST_MIN_UTL_ID`
FROM
    `dw`.`_Positor` positors
JOIN (
    SELECT DISTINCT
        h.`ST_NAM_Positor` AS `positor`,
        h.`ST_NAM_ST_ID` AS `ST_ID`,
        CAST(h.`ST_NAM_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'NAM' AS `mnemonic`
    FROM
        `attributes`.`ST_NAM_Scen_Namn` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%NAM%')
    AND
        h.`ST_NAM_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
    UNION
    SELECT DISTINCT
        h.`ST_AVG_Positor` AS `positor`,
        h.`ST_AVG_ST_ID` AS `ST_ID`,
        CAST(h.`ST_AVG_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'AVG' AS `mnemonic`
    FROM
        `attributes`.`ST_AVG_Scen_Medel` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%AVG%')
    AND
        h.`ST_AVG_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
) timepoints
ON
    timepoints.`positor` = positors.`Positor`
JOIN
    `anchors`.`ST_Scen` `ST`
ON
    `ST`.`ST_ID` = timepoints.`ST_ID`
LEFT JOIN (
    SELECT
        y.*,
        lead(y.`ST_NAM_ChangedAt`) OVER (
            PARTITION BY y.`ST_NAM_Positor`, y.`ST_NAM_ST_ID`
            ORDER BY y.`ST_NAM_ChangedAt`
        ) AS `until`
    FROM (
        -- one posit for each changing time with an assertion that is not a retraction: the positive one that is shown
        -- if there is one, and otherwise a negative one, which means that nothing is shown from that time on
        SELECT
            x.*
        FROM (
            SELECT
                r.*,
                row_number() OVER (
                    PARTITION BY r.`ST_NAM_Positor`, r.`ST_NAM_ST_ID`, r.`ST_NAM_ChangedAt`
                    ORDER BY
                        IF(r.`ST_NAM_Assertion` = '+', 0, 1),
                        r.`ST_NAM_PositedAt` DESC,
                        r.`ST_NAM_Reliability` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.`ST_NAM_ID`,
                    p.`ST_NAM_ST_ID`,
                    p.`ST_NAM_ChangedAt`,
                    p.`ST_NAM_Scen_Namn`,
                    a.`Metadata_ST_NAM`,
                    a.`ST_NAM_Positor`,
                    a.`ST_NAM_PositedAt`,
                    a.`ST_NAM_Reliability`,
                    a.`ST_NAM_Assertion`
                FROM
                    `attributes`.`ST_NAM_Scen_Namn_Posit` p
                JOIN (
                    SELECT
                        `ST_NAM_ID`,
                        `ST_NAM_Positor`,
                        max(`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
                        max_by(`Metadata_ST_NAM`, `ST_NAM_PositedAt`) AS `Metadata_ST_NAM`,
                        max_by(`ST_NAM_Reliability`, `ST_NAM_PositedAt`) AS `ST_NAM_Reliability`,
                        max_by(`ST_NAM_Assertion`, `ST_NAM_PositedAt`) AS `ST_NAM_Assertion`
                    FROM
                        `attributes`.`ST_NAM_Scen_Namn_Annex`
                    GROUP BY
                        `ST_NAM_ID`,
                        `ST_NAM_Positor`
                ) a
                ON
                    a.`ST_NAM_ID` = p.`ST_NAM_ID`
            ) r
            WHERE
                r.`ST_NAM_Assertion` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) `NAM`
ON
    `NAM`.`ST_NAM_ST_ID` = `ST`.`ST_ID`
AND
    `NAM`.`ST_NAM_Positor` = timepoints.`positor`
AND
    `NAM`.`ST_NAM_Assertion` = '+'
AND
    `NAM`.`ST_NAM_ChangedAt` <= CAST(timepoints.`inspectedTimepoint` AS datetime)
AND (
    `NAM`.`until` IS NULL
OR
    `NAM`.`until` > CAST(timepoints.`inspectedTimepoint` AS datetime)
)
LEFT JOIN (
    -- the positive posit shown for each anchor and positor
    SELECT
        x.*
    FROM (
        SELECT
            r.*,
            row_number() OVER (
                PARTITION BY r.`ST_LOC_Positor`, r.`ST_LOC_ST_ID`
                ORDER BY
                    r.`ST_LOC_PositedAt` DESC,
                    r.`ST_LOC_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_LOC_ID`,
                p.`ST_LOC_ST_ID`,
                p.`ST_LOC_Checksum`,
                p.`ST_LOC_Scen_Plats`,
                a.`Metadata_ST_LOC`,
                a.`ST_LOC_Positor`,
                a.`ST_LOC_PositedAt`,
                a.`ST_LOC_Reliability`,
                a.`ST_LOC_Assertion`
            FROM
                `attributes`.`ST_LOC_Scen_Plats_Posit` p
            JOIN (
                SELECT
                    `ST_LOC_ID`,
                    `ST_LOC_Positor`,
                    max(`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
                    max_by(`Metadata_ST_LOC`, `ST_LOC_PositedAt`) AS `Metadata_ST_LOC`,
                    max_by(`ST_LOC_Reliability`, `ST_LOC_PositedAt`) AS `ST_LOC_Reliability`,
                    max_by(`ST_LOC_Assertion`, `ST_LOC_PositedAt`) AS `ST_LOC_Assertion`
                FROM
                    `attributes`.`ST_LOC_Scen_Plats_Annex`
                GROUP BY
                    `ST_LOC_ID`,
                    `ST_LOC_Positor`
            ) a
            ON
                a.`ST_LOC_ID` = p.`ST_LOC_ID`
        ) r
        WHERE
            r.`ST_LOC_Assertion` = '+'
    ) x
    WHERE
        x.`shown` = 1
) `LOC`
ON
    `LOC`.`ST_LOC_ST_ID` = `ST`.`ST_ID`
AND
    `LOC`.`ST_LOC_Positor` = timepoints.`positor`
LEFT JOIN (
    SELECT
        y.*,
        lead(y.`ST_AVG_ChangedAt`) OVER (
            PARTITION BY y.`ST_AVG_Positor`, y.`ST_AVG_ST_ID`
            ORDER BY y.`ST_AVG_ChangedAt`
        ) AS `until`
    FROM (
        -- one posit for each changing time with an assertion that is not a retraction: the positive one that is shown
        -- if there is one, and otherwise a negative one, which means that nothing is shown from that time on
        SELECT
            x.*
        FROM (
            SELECT
                r.*,
                row_number() OVER (
                    PARTITION BY r.`ST_AVG_Positor`, r.`ST_AVG_ST_ID`, r.`ST_AVG_ChangedAt`
                    ORDER BY
                        IF(r.`ST_AVG_Assertion` = '+', 0, 1),
                        r.`ST_AVG_PositedAt` DESC,
                        r.`ST_AVG_Reliability` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.`ST_AVG_ID`,
                    p.`ST_AVG_ST_ID`,
                    p.`ST_AVG_ChangedAt`,
                    p.`ST_AVG_UTL_ID`,
                    a.`Metadata_ST_AVG`,
                    a.`ST_AVG_Positor`,
                    a.`ST_AVG_PositedAt`,
                    a.`ST_AVG_Reliability`,
                    a.`ST_AVG_Assertion`
                FROM
                    `attributes`.`ST_AVG_Scen_Medel_Posit` p
                JOIN (
                    SELECT
                        `ST_AVG_ID`,
                        `ST_AVG_Positor`,
                        max(`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
                        max_by(`Metadata_ST_AVG`, `ST_AVG_PositedAt`) AS `Metadata_ST_AVG`,
                        max_by(`ST_AVG_Reliability`, `ST_AVG_PositedAt`) AS `ST_AVG_Reliability`,
                        max_by(`ST_AVG_Assertion`, `ST_AVG_PositedAt`) AS `ST_AVG_Assertion`
                    FROM
                        `attributes`.`ST_AVG_Scen_Medel_Annex`
                    GROUP BY
                        `ST_AVG_ID`,
                        `ST_AVG_Positor`
                ) a
                ON
                    a.`ST_AVG_ID` = p.`ST_AVG_ID`
            ) r
            WHERE
                r.`ST_AVG_Assertion` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) `AVG`
ON
    `AVG`.`ST_AVG_ST_ID` = `ST`.`ST_ID`
AND
    `AVG`.`ST_AVG_Positor` = timepoints.`positor`
AND
    `AVG`.`ST_AVG_Assertion` = '+'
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
    -- the positive posit shown for each anchor and positor
    SELECT
        x.*
    FROM (
        SELECT
            r.*,
            row_number() OVER (
                PARTITION BY r.`ST_MIN_Positor`, r.`ST_MIN_ST_ID`
                ORDER BY
                    r.`ST_MIN_PositedAt` DESC,
                    r.`ST_MIN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_MIN_ID`,
                p.`ST_MIN_ST_ID`,
                p.`ST_MIN_UTL_ID`,
                a.`Metadata_ST_MIN`,
                a.`ST_MIN_Positor`,
                a.`ST_MIN_PositedAt`,
                a.`ST_MIN_Reliability`,
                a.`ST_MIN_Assertion`
            FROM
                `attributes`.`ST_MIN_Scen_Minimum_Posit` p
            JOIN (
                SELECT
                    `ST_MIN_ID`,
                    `ST_MIN_Positor`,
                    max(`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
                    max_by(`Metadata_ST_MIN`, `ST_MIN_PositedAt`) AS `Metadata_ST_MIN`,
                    max_by(`ST_MIN_Reliability`, `ST_MIN_PositedAt`) AS `ST_MIN_Reliability`,
                    max_by(`ST_MIN_Assertion`, `ST_MIN_PositedAt`) AS `ST_MIN_Assertion`
                FROM
                    `attributes`.`ST_MIN_Scen_Minimum_Annex`
                GROUP BY
                    `ST_MIN_ID`,
                    `ST_MIN_Positor`
            ) a
            ON
                a.`ST_MIN_ID` = p.`ST_MIN_ID`
        ) r
        WHERE
            r.`ST_MIN_Assertion` = '+'
    ) x
    WHERE
        x.`shown` = 1
) `MIN`
ON
    `MIN`.`ST_MIN_ST_ID` = `ST`.`ST_ID`
AND
    `MIN`.`ST_MIN_Positor` = timepoints.`positor`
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
    `NAM`.`AC_NAM_Positor`,
    `NAM`.`AC_NAM_Reliability`,
    `NAM`.`AC_NAM_Assertion`,
    `NAM`.`AC_NAM_Skådespelare_Namn`,
    `GEN`.`AC_GEN_AC_ID`,
    `GEN`.`Metadata_AC_GEN`,
    `GEN`.`AC_GEN_ID`,
    `GEN`.`AC_GEN_PositedAt`,
    `GEN`.`AC_GEN_Positor`,
    `GEN`.`AC_GEN_Reliability`,
    `GEN`.`AC_GEN_Assertion`,
    `GEN`.`AC_GEN_GEN_Checksum`,
    `GEN`.`AC_GEN_GEN_Kön`,
    `GEN`.`AC_GEN_Metadata_GEN`,
    `GEN`.`AC_GEN_GEN_ID`,
    `PLV`.`AC_PLV_AC_ID`,
    `PLV`.`Metadata_AC_PLV`,
    `PLV`.`AC_PLV_ID`,
    `PLV`.`AC_PLV_ChangedAt`,
    `PLV`.`AC_PLV_PositedAt`,
    `PLV`.`AC_PLV_Positor`,
    `PLV`.`AC_PLV_Reliability`,
    `PLV`.`AC_PLV_Assertion`,
    `PLV`.`AC_PLV_PLV_Checksum`,
    `PLV`.`AC_PLV_PLV_Yrkesnivå`,
    `PLV`.`AC_PLV_Metadata_PLV`,
    `PLV`.`AC_PLV_PLV_ID`
FROM
    `anchors`.`AC_Skådespelare` `AC`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`AC_NAM_AC_ID`,
        y.`AC_NAM_Positor`,
        any_value(y.`Metadata_AC_NAM`) AS `Metadata_AC_NAM`,
        any_value(y.`AC_NAM_ID`) AS `AC_NAM_ID`,
        any_value(y.`AC_NAM_ChangedAt`) AS `AC_NAM_ChangedAt`,
        any_value(y.`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
        any_value(y.`AC_NAM_Reliability`) AS `AC_NAM_Reliability`,
        any_value(y.`AC_NAM_Assertion`) AS `AC_NAM_Assertion`,
        any_value(y.`AC_NAM_Skådespelare_Namn`) AS `AC_NAM_Skådespelare_Namn`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`AC_NAM_Positor`, x.`AC_NAM_AC_ID`
                ORDER BY
                    x.`AC_NAM_ChangedAt` DESC,
                    x.`AC_NAM_PositedAt` DESC,
                    x.`AC_NAM_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`AC_NAM_ID`,
                p.`AC_NAM_AC_ID`,
                p.`AC_NAM_ChangedAt`,
                p.`AC_NAM_Skådespelare_Namn`,
                a.`Metadata_AC_NAM`,
                a.`AC_NAM_Positor`,
                a.`AC_NAM_PositedAt`,
                a.`AC_NAM_Reliability`,
                a.`AC_NAM_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`AC_NAM_Assertion` <> '?', p.`AC_NAM_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`AC_NAM_Positor`, p.`AC_NAM_AC_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`AC_NAM_Skådespelare_Namn_Posit` p
            JOIN (
                SELECT
                    `AC_NAM_ID`,
                    `AC_NAM_Positor`,
                    max(`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
                    max_by(`Metadata_AC_NAM`, `AC_NAM_PositedAt`) AS `Metadata_AC_NAM`,
                    max_by(`AC_NAM_Reliability`, `AC_NAM_PositedAt`) AS `AC_NAM_Reliability`,
                    max_by(`AC_NAM_Assertion`, `AC_NAM_PositedAt`) AS `AC_NAM_Assertion`
                FROM
                    `attributes`.`AC_NAM_Skådespelare_Namn_Annex`
                WHERE
                    `AC_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `AC_NAM_ID`,
                    `AC_NAM_Positor`
            ) a
            ON
                a.`AC_NAM_ID` = p.`AC_NAM_ID`
            WHERE
                p.`AC_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) x
        WHERE
            x.`AC_NAM_Assertion` = COALESCE(@assertion, x.`AC_NAM_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE(@assertion, '?') = '?'
        OR
            x.`AC_NAM_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`AC_NAM_AC_ID`,
        y.`AC_NAM_Positor`
) `NAM`
ON
    `NAM`.`AC_NAM_AC_ID` = `AC`.`AC_ID`
AND
    `NAM`.`AC_NAM_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`AC_GEN_AC_ID`,
        y.`AC_GEN_Positor`,
        any_value(y.`Metadata_AC_GEN`) AS `Metadata_AC_GEN`,
        any_value(y.`AC_GEN_ID`) AS `AC_GEN_ID`,
        any_value(y.`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
        any_value(y.`AC_GEN_Reliability`) AS `AC_GEN_Reliability`,
        any_value(y.`AC_GEN_Assertion`) AS `AC_GEN_Assertion`,
        any_value(k.`GEN_Checksum`) AS `AC_GEN_GEN_Checksum`,
        any_value(k.`GEN_Kön`) AS `AC_GEN_GEN_Kön`,
        any_value(k.`Metadata_GEN`) AS `AC_GEN_Metadata_GEN`,
        any_value(y.`AC_GEN_GEN_ID`) AS `AC_GEN_GEN_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`AC_GEN_Positor`, x.`AC_GEN_AC_ID`
                ORDER BY
                    x.`AC_GEN_PositedAt` DESC,
                    x.`AC_GEN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`AC_GEN_ID`,
                p.`AC_GEN_AC_ID`,
                p.`AC_GEN_GEN_ID`,
                a.`Metadata_AC_GEN`,
                a.`AC_GEN_Positor`,
                a.`AC_GEN_PositedAt`,
                a.`AC_GEN_Reliability`,
                a.`AC_GEN_Assertion`
            FROM
                `attributes`.`AC_GEN_Skådespelare_Kön_Posit` p
            JOIN (
                SELECT
                    `AC_GEN_ID`,
                    `AC_GEN_Positor`,
                    max(`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
                    max_by(`Metadata_AC_GEN`, `AC_GEN_PositedAt`) AS `Metadata_AC_GEN`,
                    max_by(`AC_GEN_Reliability`, `AC_GEN_PositedAt`) AS `AC_GEN_Reliability`,
                    max_by(`AC_GEN_Assertion`, `AC_GEN_PositedAt`) AS `AC_GEN_Assertion`
                FROM
                    `attributes`.`AC_GEN_Skådespelare_Kön_Annex`
                WHERE
                    `AC_GEN_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `AC_GEN_ID`,
                    `AC_GEN_Positor`
            ) a
            ON
                a.`AC_GEN_ID` = p.`AC_GEN_ID`
        ) x
        WHERE
            x.`AC_GEN_Assertion` = COALESCE(@assertion, x.`AC_GEN_Assertion`)
    ) y
    LEFT JOIN
        `knots`.`GEN_Kön` k
    ON
        k.`GEN_ID` = y.`AC_GEN_GEN_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`AC_GEN_AC_ID`,
        y.`AC_GEN_Positor`
) `GEN`
ON
    `GEN`.`AC_GEN_AC_ID` = `AC`.`AC_ID`
AND
    `GEN`.`AC_GEN_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`AC_PLV_AC_ID`,
        y.`AC_PLV_Positor`,
        any_value(y.`Metadata_AC_PLV`) AS `Metadata_AC_PLV`,
        any_value(y.`AC_PLV_ID`) AS `AC_PLV_ID`,
        any_value(y.`AC_PLV_ChangedAt`) AS `AC_PLV_ChangedAt`,
        any_value(y.`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
        any_value(y.`AC_PLV_Reliability`) AS `AC_PLV_Reliability`,
        any_value(y.`AC_PLV_Assertion`) AS `AC_PLV_Assertion`,
        any_value(k.`PLV_Checksum`) AS `AC_PLV_PLV_Checksum`,
        any_value(k.`PLV_Yrkesnivå`) AS `AC_PLV_PLV_Yrkesnivå`,
        any_value(k.`Metadata_PLV`) AS `AC_PLV_Metadata_PLV`,
        any_value(y.`AC_PLV_PLV_ID`) AS `AC_PLV_PLV_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`AC_PLV_Positor`, x.`AC_PLV_AC_ID`
                ORDER BY
                    x.`AC_PLV_ChangedAt` DESC,
                    x.`AC_PLV_PositedAt` DESC,
                    x.`AC_PLV_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`AC_PLV_ID`,
                p.`AC_PLV_AC_ID`,
                p.`AC_PLV_ChangedAt`,
                p.`AC_PLV_PLV_ID`,
                a.`Metadata_AC_PLV`,
                a.`AC_PLV_Positor`,
                a.`AC_PLV_PositedAt`,
                a.`AC_PLV_Reliability`,
                a.`AC_PLV_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`AC_PLV_Assertion` <> '?', p.`AC_PLV_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`AC_PLV_Positor`, p.`AC_PLV_AC_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` p
            JOIN (
                SELECT
                    `AC_PLV_ID`,
                    `AC_PLV_Positor`,
                    max(`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
                    max_by(`Metadata_AC_PLV`, `AC_PLV_PositedAt`) AS `Metadata_AC_PLV`,
                    max_by(`AC_PLV_Reliability`, `AC_PLV_PositedAt`) AS `AC_PLV_Reliability`,
                    max_by(`AC_PLV_Assertion`, `AC_PLV_PositedAt`) AS `AC_PLV_Assertion`
                FROM
                    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Annex`
                WHERE
                    `AC_PLV_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `AC_PLV_ID`,
                    `AC_PLV_Positor`
            ) a
            ON
                a.`AC_PLV_ID` = p.`AC_PLV_ID`
            WHERE
                p.`AC_PLV_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) x
        WHERE
            x.`AC_PLV_Assertion` = COALESCE(@assertion, x.`AC_PLV_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE(@assertion, '?') = '?'
        OR
            x.`AC_PLV_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = y.`AC_PLV_PLV_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`AC_PLV_AC_ID`,
        y.`AC_PLV_Positor`
) `PLV`
ON
    `PLV`.`AC_PLV_AC_ID` = `AC`.`AC_ID`
AND
    `PLV`.`AC_PLV_Positor` = positors.`Positor`
WHERE
    positors.`Positor` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `anchors`.`lAC_Skådespelare` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `AC`.`AC_ID`,
    `AC`.`Metadata_AC`,
    `NAM`.`AC_NAM_AC_ID`,
    `NAM`.`Metadata_AC_NAM`,
    `NAM`.`AC_NAM_ID`,
    `NAM`.`AC_NAM_ChangedAt`,
    `NAM`.`AC_NAM_PositedAt`,
    `NAM`.`AC_NAM_Positor`,
    `NAM`.`AC_NAM_Reliability`,
    `NAM`.`AC_NAM_Assertion`,
    `NAM`.`AC_NAM_Skådespelare_Namn`,
    `GEN`.`AC_GEN_AC_ID`,
    `GEN`.`Metadata_AC_GEN`,
    `GEN`.`AC_GEN_ID`,
    `GEN`.`AC_GEN_PositedAt`,
    `GEN`.`AC_GEN_Positor`,
    `GEN`.`AC_GEN_Reliability`,
    `GEN`.`AC_GEN_Assertion`,
    `GEN`.`AC_GEN_GEN_Checksum`,
    `GEN`.`AC_GEN_GEN_Kön`,
    `GEN`.`AC_GEN_Metadata_GEN`,
    `GEN`.`AC_GEN_GEN_ID`,
    `PLV`.`AC_PLV_AC_ID`,
    `PLV`.`Metadata_AC_PLV`,
    `PLV`.`AC_PLV_ID`,
    `PLV`.`AC_PLV_ChangedAt`,
    `PLV`.`AC_PLV_PositedAt`,
    `PLV`.`AC_PLV_Positor`,
    `PLV`.`AC_PLV_Reliability`,
    `PLV`.`AC_PLV_Assertion`,
    `PLV`.`AC_PLV_PLV_Checksum`,
    `PLV`.`AC_PLV_PLV_Yrkesnivå`,
    `PLV`.`AC_PLV_Metadata_PLV`,
    `PLV`.`AC_PLV_PLV_ID`
FROM
    `anchors`.`AC_Skådespelare` `AC`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`AC_NAM_AC_ID`,
        y.`AC_NAM_Positor`,
        any_value(y.`Metadata_AC_NAM`) AS `Metadata_AC_NAM`,
        any_value(y.`AC_NAM_ID`) AS `AC_NAM_ID`,
        any_value(y.`AC_NAM_ChangedAt`) AS `AC_NAM_ChangedAt`,
        any_value(y.`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
        any_value(y.`AC_NAM_Reliability`) AS `AC_NAM_Reliability`,
        any_value(y.`AC_NAM_Assertion`) AS `AC_NAM_Assertion`,
        any_value(y.`AC_NAM_Skådespelare_Namn`) AS `AC_NAM_Skådespelare_Namn`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`AC_NAM_Positor`, x.`AC_NAM_AC_ID`
                ORDER BY
                    x.`AC_NAM_ChangedAt` DESC,
                    x.`AC_NAM_PositedAt` DESC,
                    x.`AC_NAM_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`AC_NAM_ID`,
                p.`AC_NAM_AC_ID`,
                p.`AC_NAM_ChangedAt`,
                p.`AC_NAM_Skådespelare_Namn`,
                a.`Metadata_AC_NAM`,
                a.`AC_NAM_Positor`,
                a.`AC_NAM_PositedAt`,
                a.`AC_NAM_Reliability`,
                a.`AC_NAM_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`AC_NAM_Assertion` <> '?', p.`AC_NAM_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`AC_NAM_Positor`, p.`AC_NAM_AC_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`AC_NAM_Skådespelare_Namn_Posit` p
            JOIN (
                SELECT
                    `AC_NAM_ID`,
                    `AC_NAM_Positor`,
                    max(`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
                    max_by(`Metadata_AC_NAM`, `AC_NAM_PositedAt`) AS `Metadata_AC_NAM`,
                    max_by(`AC_NAM_Reliability`, `AC_NAM_PositedAt`) AS `AC_NAM_Reliability`,
                    max_by(`AC_NAM_Assertion`, `AC_NAM_PositedAt`) AS `AC_NAM_Assertion`
                FROM
                    `attributes`.`AC_NAM_Skådespelare_Namn_Annex`
                GROUP BY
                    `AC_NAM_ID`,
                    `AC_NAM_Positor`
            ) a
            ON
                a.`AC_NAM_ID` = p.`AC_NAM_ID`
        ) x
        WHERE
            x.`AC_NAM_Assertion` = COALESCE('+', x.`AC_NAM_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`AC_NAM_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`AC_NAM_AC_ID`,
        y.`AC_NAM_Positor`
) `NAM`
ON
    `NAM`.`AC_NAM_AC_ID` = `AC`.`AC_ID`
AND
    `NAM`.`AC_NAM_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`AC_GEN_AC_ID`,
        y.`AC_GEN_Positor`,
        any_value(y.`Metadata_AC_GEN`) AS `Metadata_AC_GEN`,
        any_value(y.`AC_GEN_ID`) AS `AC_GEN_ID`,
        any_value(y.`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
        any_value(y.`AC_GEN_Reliability`) AS `AC_GEN_Reliability`,
        any_value(y.`AC_GEN_Assertion`) AS `AC_GEN_Assertion`,
        any_value(k.`GEN_Checksum`) AS `AC_GEN_GEN_Checksum`,
        any_value(k.`GEN_Kön`) AS `AC_GEN_GEN_Kön`,
        any_value(k.`Metadata_GEN`) AS `AC_GEN_Metadata_GEN`,
        any_value(y.`AC_GEN_GEN_ID`) AS `AC_GEN_GEN_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`AC_GEN_Positor`, x.`AC_GEN_AC_ID`
                ORDER BY
                    x.`AC_GEN_PositedAt` DESC,
                    x.`AC_GEN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`AC_GEN_ID`,
                p.`AC_GEN_AC_ID`,
                p.`AC_GEN_GEN_ID`,
                a.`Metadata_AC_GEN`,
                a.`AC_GEN_Positor`,
                a.`AC_GEN_PositedAt`,
                a.`AC_GEN_Reliability`,
                a.`AC_GEN_Assertion`
            FROM
                `attributes`.`AC_GEN_Skådespelare_Kön_Posit` p
            JOIN (
                SELECT
                    `AC_GEN_ID`,
                    `AC_GEN_Positor`,
                    max(`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
                    max_by(`Metadata_AC_GEN`, `AC_GEN_PositedAt`) AS `Metadata_AC_GEN`,
                    max_by(`AC_GEN_Reliability`, `AC_GEN_PositedAt`) AS `AC_GEN_Reliability`,
                    max_by(`AC_GEN_Assertion`, `AC_GEN_PositedAt`) AS `AC_GEN_Assertion`
                FROM
                    `attributes`.`AC_GEN_Skådespelare_Kön_Annex`
                GROUP BY
                    `AC_GEN_ID`,
                    `AC_GEN_Positor`
            ) a
            ON
                a.`AC_GEN_ID` = p.`AC_GEN_ID`
        ) x
        WHERE
            x.`AC_GEN_Assertion` = COALESCE('+', x.`AC_GEN_Assertion`)
    ) y
    LEFT JOIN
        `knots`.`GEN_Kön` k
    ON
        k.`GEN_ID` = y.`AC_GEN_GEN_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`AC_GEN_AC_ID`,
        y.`AC_GEN_Positor`
) `GEN`
ON
    `GEN`.`AC_GEN_AC_ID` = `AC`.`AC_ID`
AND
    `GEN`.`AC_GEN_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`AC_PLV_AC_ID`,
        y.`AC_PLV_Positor`,
        any_value(y.`Metadata_AC_PLV`) AS `Metadata_AC_PLV`,
        any_value(y.`AC_PLV_ID`) AS `AC_PLV_ID`,
        any_value(y.`AC_PLV_ChangedAt`) AS `AC_PLV_ChangedAt`,
        any_value(y.`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
        any_value(y.`AC_PLV_Reliability`) AS `AC_PLV_Reliability`,
        any_value(y.`AC_PLV_Assertion`) AS `AC_PLV_Assertion`,
        any_value(k.`PLV_Checksum`) AS `AC_PLV_PLV_Checksum`,
        any_value(k.`PLV_Yrkesnivå`) AS `AC_PLV_PLV_Yrkesnivå`,
        any_value(k.`Metadata_PLV`) AS `AC_PLV_Metadata_PLV`,
        any_value(y.`AC_PLV_PLV_ID`) AS `AC_PLV_PLV_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`AC_PLV_Positor`, x.`AC_PLV_AC_ID`
                ORDER BY
                    x.`AC_PLV_ChangedAt` DESC,
                    x.`AC_PLV_PositedAt` DESC,
                    x.`AC_PLV_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`AC_PLV_ID`,
                p.`AC_PLV_AC_ID`,
                p.`AC_PLV_ChangedAt`,
                p.`AC_PLV_PLV_ID`,
                a.`Metadata_AC_PLV`,
                a.`AC_PLV_Positor`,
                a.`AC_PLV_PositedAt`,
                a.`AC_PLV_Reliability`,
                a.`AC_PLV_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`AC_PLV_Assertion` <> '?', p.`AC_PLV_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`AC_PLV_Positor`, p.`AC_PLV_AC_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` p
            JOIN (
                SELECT
                    `AC_PLV_ID`,
                    `AC_PLV_Positor`,
                    max(`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
                    max_by(`Metadata_AC_PLV`, `AC_PLV_PositedAt`) AS `Metadata_AC_PLV`,
                    max_by(`AC_PLV_Reliability`, `AC_PLV_PositedAt`) AS `AC_PLV_Reliability`,
                    max_by(`AC_PLV_Assertion`, `AC_PLV_PositedAt`) AS `AC_PLV_Assertion`
                FROM
                    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Annex`
                GROUP BY
                    `AC_PLV_ID`,
                    `AC_PLV_Positor`
            ) a
            ON
                a.`AC_PLV_ID` = p.`AC_PLV_ID`
        ) x
        WHERE
            x.`AC_PLV_Assertion` = COALESCE('+', x.`AC_PLV_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`AC_PLV_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = y.`AC_PLV_PLV_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`AC_PLV_AC_ID`,
        y.`AC_PLV_Positor`
) `PLV`
ON
    `PLV`.`AC_PLV_AC_ID` = `AC`.`AC_ID`
AND
    `PLV`.`AC_PLV_Positor` = positors.`Positor`
;
CREATE OR REPLACE VIEW `anchors`.`pAC_Skådespelare` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `AC`.`AC_ID`,
    `AC`.`Metadata_AC`,
    `NAM`.`AC_NAM_AC_ID`,
    `NAM`.`Metadata_AC_NAM`,
    `NAM`.`AC_NAM_ID`,
    `NAM`.`AC_NAM_ChangedAt`,
    `NAM`.`AC_NAM_PositedAt`,
    `NAM`.`AC_NAM_Positor`,
    `NAM`.`AC_NAM_Reliability`,
    `NAM`.`AC_NAM_Assertion`,
    `NAM`.`AC_NAM_Skådespelare_Namn`,
    `GEN`.`AC_GEN_AC_ID`,
    `GEN`.`Metadata_AC_GEN`,
    `GEN`.`AC_GEN_ID`,
    `GEN`.`AC_GEN_PositedAt`,
    `GEN`.`AC_GEN_Positor`,
    `GEN`.`AC_GEN_Reliability`,
    `GEN`.`AC_GEN_Assertion`,
    `GEN`.`AC_GEN_GEN_Checksum`,
    `GEN`.`AC_GEN_GEN_Kön`,
    `GEN`.`AC_GEN_Metadata_GEN`,
    `GEN`.`AC_GEN_GEN_ID`,
    `PLV`.`AC_PLV_AC_ID`,
    `PLV`.`Metadata_AC_PLV`,
    `PLV`.`AC_PLV_ID`,
    `PLV`.`AC_PLV_ChangedAt`,
    `PLV`.`AC_PLV_PositedAt`,
    `PLV`.`AC_PLV_Positor`,
    `PLV`.`AC_PLV_Reliability`,
    `PLV`.`AC_PLV_Assertion`,
    `PLV`.`AC_PLV_PLV_Checksum`,
    `PLV`.`AC_PLV_PLV_Yrkesnivå`,
    `PLV`.`AC_PLV_Metadata_PLV`,
    `PLV`.`AC_PLV_PLV_ID`
FROM
    `anchors`.`AC_Skådespelare` `AC`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`AC_NAM_AC_ID`,
        y.`AC_NAM_Positor`,
        any_value(y.`Metadata_AC_NAM`) AS `Metadata_AC_NAM`,
        any_value(y.`AC_NAM_ID`) AS `AC_NAM_ID`,
        any_value(y.`AC_NAM_ChangedAt`) AS `AC_NAM_ChangedAt`,
        any_value(y.`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
        any_value(y.`AC_NAM_Reliability`) AS `AC_NAM_Reliability`,
        any_value(y.`AC_NAM_Assertion`) AS `AC_NAM_Assertion`,
        any_value(y.`AC_NAM_Skådespelare_Namn`) AS `AC_NAM_Skådespelare_Namn`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`AC_NAM_Positor`, x.`AC_NAM_AC_ID`
                ORDER BY
                    x.`AC_NAM_ChangedAt` DESC,
                    x.`AC_NAM_PositedAt` DESC,
                    x.`AC_NAM_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`AC_NAM_ID`,
                p.`AC_NAM_AC_ID`,
                p.`AC_NAM_ChangedAt`,
                p.`AC_NAM_Skådespelare_Namn`,
                a.`Metadata_AC_NAM`,
                a.`AC_NAM_Positor`,
                a.`AC_NAM_PositedAt`,
                a.`AC_NAM_Reliability`,
                a.`AC_NAM_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`AC_NAM_Assertion` <> '?', p.`AC_NAM_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`AC_NAM_Positor`, p.`AC_NAM_AC_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`AC_NAM_Skådespelare_Namn_Posit` p
            JOIN (
                SELECT
                    `AC_NAM_ID`,
                    `AC_NAM_Positor`,
                    max(`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
                    max_by(`Metadata_AC_NAM`, `AC_NAM_PositedAt`) AS `Metadata_AC_NAM`,
                    max_by(`AC_NAM_Reliability`, `AC_NAM_PositedAt`) AS `AC_NAM_Reliability`,
                    max_by(`AC_NAM_Assertion`, `AC_NAM_PositedAt`) AS `AC_NAM_Assertion`
                FROM
                    `attributes`.`AC_NAM_Skådespelare_Namn_Annex`
                GROUP BY
                    `AC_NAM_ID`,
                    `AC_NAM_Positor`
            ) a
            ON
                a.`AC_NAM_ID` = p.`AC_NAM_ID`
            WHERE
                p.`AC_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) x
        WHERE
            x.`AC_NAM_Assertion` = COALESCE('+', x.`AC_NAM_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`AC_NAM_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`AC_NAM_AC_ID`,
        y.`AC_NAM_Positor`
) `NAM`
ON
    `NAM`.`AC_NAM_AC_ID` = `AC`.`AC_ID`
AND
    `NAM`.`AC_NAM_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`AC_GEN_AC_ID`,
        y.`AC_GEN_Positor`,
        any_value(y.`Metadata_AC_GEN`) AS `Metadata_AC_GEN`,
        any_value(y.`AC_GEN_ID`) AS `AC_GEN_ID`,
        any_value(y.`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
        any_value(y.`AC_GEN_Reliability`) AS `AC_GEN_Reliability`,
        any_value(y.`AC_GEN_Assertion`) AS `AC_GEN_Assertion`,
        any_value(k.`GEN_Checksum`) AS `AC_GEN_GEN_Checksum`,
        any_value(k.`GEN_Kön`) AS `AC_GEN_GEN_Kön`,
        any_value(k.`Metadata_GEN`) AS `AC_GEN_Metadata_GEN`,
        any_value(y.`AC_GEN_GEN_ID`) AS `AC_GEN_GEN_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`AC_GEN_Positor`, x.`AC_GEN_AC_ID`
                ORDER BY
                    x.`AC_GEN_PositedAt` DESC,
                    x.`AC_GEN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`AC_GEN_ID`,
                p.`AC_GEN_AC_ID`,
                p.`AC_GEN_GEN_ID`,
                a.`Metadata_AC_GEN`,
                a.`AC_GEN_Positor`,
                a.`AC_GEN_PositedAt`,
                a.`AC_GEN_Reliability`,
                a.`AC_GEN_Assertion`
            FROM
                `attributes`.`AC_GEN_Skådespelare_Kön_Posit` p
            JOIN (
                SELECT
                    `AC_GEN_ID`,
                    `AC_GEN_Positor`,
                    max(`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
                    max_by(`Metadata_AC_GEN`, `AC_GEN_PositedAt`) AS `Metadata_AC_GEN`,
                    max_by(`AC_GEN_Reliability`, `AC_GEN_PositedAt`) AS `AC_GEN_Reliability`,
                    max_by(`AC_GEN_Assertion`, `AC_GEN_PositedAt`) AS `AC_GEN_Assertion`
                FROM
                    `attributes`.`AC_GEN_Skådespelare_Kön_Annex`
                GROUP BY
                    `AC_GEN_ID`,
                    `AC_GEN_Positor`
            ) a
            ON
                a.`AC_GEN_ID` = p.`AC_GEN_ID`
        ) x
        WHERE
            x.`AC_GEN_Assertion` = COALESCE('+', x.`AC_GEN_Assertion`)
    ) y
    LEFT JOIN
        `knots`.`GEN_Kön` k
    ON
        k.`GEN_ID` = y.`AC_GEN_GEN_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`AC_GEN_AC_ID`,
        y.`AC_GEN_Positor`
) `GEN`
ON
    `GEN`.`AC_GEN_AC_ID` = `AC`.`AC_ID`
AND
    `GEN`.`AC_GEN_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`AC_PLV_AC_ID`,
        y.`AC_PLV_Positor`,
        any_value(y.`Metadata_AC_PLV`) AS `Metadata_AC_PLV`,
        any_value(y.`AC_PLV_ID`) AS `AC_PLV_ID`,
        any_value(y.`AC_PLV_ChangedAt`) AS `AC_PLV_ChangedAt`,
        any_value(y.`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
        any_value(y.`AC_PLV_Reliability`) AS `AC_PLV_Reliability`,
        any_value(y.`AC_PLV_Assertion`) AS `AC_PLV_Assertion`,
        any_value(k.`PLV_Checksum`) AS `AC_PLV_PLV_Checksum`,
        any_value(k.`PLV_Yrkesnivå`) AS `AC_PLV_PLV_Yrkesnivå`,
        any_value(k.`Metadata_PLV`) AS `AC_PLV_Metadata_PLV`,
        any_value(y.`AC_PLV_PLV_ID`) AS `AC_PLV_PLV_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`AC_PLV_Positor`, x.`AC_PLV_AC_ID`
                ORDER BY
                    x.`AC_PLV_ChangedAt` DESC,
                    x.`AC_PLV_PositedAt` DESC,
                    x.`AC_PLV_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`AC_PLV_ID`,
                p.`AC_PLV_AC_ID`,
                p.`AC_PLV_ChangedAt`,
                p.`AC_PLV_PLV_ID`,
                a.`Metadata_AC_PLV`,
                a.`AC_PLV_Positor`,
                a.`AC_PLV_PositedAt`,
                a.`AC_PLV_Reliability`,
                a.`AC_PLV_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`AC_PLV_Assertion` <> '?', p.`AC_PLV_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`AC_PLV_Positor`, p.`AC_PLV_AC_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` p
            JOIN (
                SELECT
                    `AC_PLV_ID`,
                    `AC_PLV_Positor`,
                    max(`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
                    max_by(`Metadata_AC_PLV`, `AC_PLV_PositedAt`) AS `Metadata_AC_PLV`,
                    max_by(`AC_PLV_Reliability`, `AC_PLV_PositedAt`) AS `AC_PLV_Reliability`,
                    max_by(`AC_PLV_Assertion`, `AC_PLV_PositedAt`) AS `AC_PLV_Assertion`
                FROM
                    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Annex`
                GROUP BY
                    `AC_PLV_ID`,
                    `AC_PLV_Positor`
            ) a
            ON
                a.`AC_PLV_ID` = p.`AC_PLV_ID`
            WHERE
                p.`AC_PLV_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) x
        WHERE
            x.`AC_PLV_Assertion` = COALESCE('+', x.`AC_PLV_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`AC_PLV_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = y.`AC_PLV_PLV_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`AC_PLV_AC_ID`,
        y.`AC_PLV_Positor`
) `PLV`
ON
    `PLV`.`AC_PLV_AC_ID` = `AC`.`AC_ID`
AND
    `PLV`.`AC_PLV_Positor` = positors.`Positor`
;
CREATE OR REPLACE VIEW `anchors`.`nAC_Skådespelare` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `AC`.`AC_ID`,
    `AC`.`Metadata_AC`,
    `NAM`.`AC_NAM_AC_ID`,
    `NAM`.`Metadata_AC_NAM`,
    `NAM`.`AC_NAM_ID`,
    `NAM`.`AC_NAM_ChangedAt`,
    `NAM`.`AC_NAM_PositedAt`,
    `NAM`.`AC_NAM_Positor`,
    `NAM`.`AC_NAM_Reliability`,
    `NAM`.`AC_NAM_Assertion`,
    `NAM`.`AC_NAM_Skådespelare_Namn`,
    `GEN`.`AC_GEN_AC_ID`,
    `GEN`.`Metadata_AC_GEN`,
    `GEN`.`AC_GEN_ID`,
    `GEN`.`AC_GEN_PositedAt`,
    `GEN`.`AC_GEN_Positor`,
    `GEN`.`AC_GEN_Reliability`,
    `GEN`.`AC_GEN_Assertion`,
    `GEN`.`AC_GEN_GEN_Checksum`,
    `GEN`.`AC_GEN_GEN_Kön`,
    `GEN`.`AC_GEN_Metadata_GEN`,
    `GEN`.`AC_GEN_GEN_ID`,
    `PLV`.`AC_PLV_AC_ID`,
    `PLV`.`Metadata_AC_PLV`,
    `PLV`.`AC_PLV_ID`,
    `PLV`.`AC_PLV_ChangedAt`,
    `PLV`.`AC_PLV_PositedAt`,
    `PLV`.`AC_PLV_Positor`,
    `PLV`.`AC_PLV_Reliability`,
    `PLV`.`AC_PLV_Assertion`,
    `PLV`.`AC_PLV_PLV_Checksum`,
    `PLV`.`AC_PLV_PLV_Yrkesnivå`,
    `PLV`.`AC_PLV_Metadata_PLV`,
    `PLV`.`AC_PLV_PLV_ID`
FROM
    `anchors`.`AC_Skådespelare` `AC`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`AC_NAM_AC_ID`,
        y.`AC_NAM_Positor`,
        any_value(y.`Metadata_AC_NAM`) AS `Metadata_AC_NAM`,
        any_value(y.`AC_NAM_ID`) AS `AC_NAM_ID`,
        any_value(y.`AC_NAM_ChangedAt`) AS `AC_NAM_ChangedAt`,
        any_value(y.`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
        any_value(y.`AC_NAM_Reliability`) AS `AC_NAM_Reliability`,
        any_value(y.`AC_NAM_Assertion`) AS `AC_NAM_Assertion`,
        any_value(y.`AC_NAM_Skådespelare_Namn`) AS `AC_NAM_Skådespelare_Namn`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`AC_NAM_Positor`, x.`AC_NAM_AC_ID`
                ORDER BY
                    x.`AC_NAM_ChangedAt` DESC,
                    x.`AC_NAM_PositedAt` DESC,
                    x.`AC_NAM_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`AC_NAM_ID`,
                p.`AC_NAM_AC_ID`,
                p.`AC_NAM_ChangedAt`,
                p.`AC_NAM_Skådespelare_Namn`,
                a.`Metadata_AC_NAM`,
                a.`AC_NAM_Positor`,
                a.`AC_NAM_PositedAt`,
                a.`AC_NAM_Reliability`,
                a.`AC_NAM_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`AC_NAM_Assertion` <> '?', p.`AC_NAM_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`AC_NAM_Positor`, p.`AC_NAM_AC_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`AC_NAM_Skådespelare_Namn_Posit` p
            JOIN (
                SELECT
                    `AC_NAM_ID`,
                    `AC_NAM_Positor`,
                    max(`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
                    max_by(`Metadata_AC_NAM`, `AC_NAM_PositedAt`) AS `Metadata_AC_NAM`,
                    max_by(`AC_NAM_Reliability`, `AC_NAM_PositedAt`) AS `AC_NAM_Reliability`,
                    max_by(`AC_NAM_Assertion`, `AC_NAM_PositedAt`) AS `AC_NAM_Assertion`
                FROM
                    `attributes`.`AC_NAM_Skådespelare_Namn_Annex`
                GROUP BY
                    `AC_NAM_ID`,
                    `AC_NAM_Positor`
            ) a
            ON
                a.`AC_NAM_ID` = p.`AC_NAM_ID`
            WHERE
                p.`AC_NAM_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        ) x
        WHERE
            x.`AC_NAM_Assertion` = COALESCE('+', x.`AC_NAM_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`AC_NAM_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`AC_NAM_AC_ID`,
        y.`AC_NAM_Positor`
) `NAM`
ON
    `NAM`.`AC_NAM_AC_ID` = `AC`.`AC_ID`
AND
    `NAM`.`AC_NAM_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`AC_GEN_AC_ID`,
        y.`AC_GEN_Positor`,
        any_value(y.`Metadata_AC_GEN`) AS `Metadata_AC_GEN`,
        any_value(y.`AC_GEN_ID`) AS `AC_GEN_ID`,
        any_value(y.`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
        any_value(y.`AC_GEN_Reliability`) AS `AC_GEN_Reliability`,
        any_value(y.`AC_GEN_Assertion`) AS `AC_GEN_Assertion`,
        any_value(k.`GEN_Checksum`) AS `AC_GEN_GEN_Checksum`,
        any_value(k.`GEN_Kön`) AS `AC_GEN_GEN_Kön`,
        any_value(k.`Metadata_GEN`) AS `AC_GEN_Metadata_GEN`,
        any_value(y.`AC_GEN_GEN_ID`) AS `AC_GEN_GEN_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`AC_GEN_Positor`, x.`AC_GEN_AC_ID`
                ORDER BY
                    x.`AC_GEN_PositedAt` DESC,
                    x.`AC_GEN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`AC_GEN_ID`,
                p.`AC_GEN_AC_ID`,
                p.`AC_GEN_GEN_ID`,
                a.`Metadata_AC_GEN`,
                a.`AC_GEN_Positor`,
                a.`AC_GEN_PositedAt`,
                a.`AC_GEN_Reliability`,
                a.`AC_GEN_Assertion`
            FROM
                `attributes`.`AC_GEN_Skådespelare_Kön_Posit` p
            JOIN (
                SELECT
                    `AC_GEN_ID`,
                    `AC_GEN_Positor`,
                    max(`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
                    max_by(`Metadata_AC_GEN`, `AC_GEN_PositedAt`) AS `Metadata_AC_GEN`,
                    max_by(`AC_GEN_Reliability`, `AC_GEN_PositedAt`) AS `AC_GEN_Reliability`,
                    max_by(`AC_GEN_Assertion`, `AC_GEN_PositedAt`) AS `AC_GEN_Assertion`
                FROM
                    `attributes`.`AC_GEN_Skådespelare_Kön_Annex`
                GROUP BY
                    `AC_GEN_ID`,
                    `AC_GEN_Positor`
            ) a
            ON
                a.`AC_GEN_ID` = p.`AC_GEN_ID`
        ) x
        WHERE
            x.`AC_GEN_Assertion` = COALESCE('+', x.`AC_GEN_Assertion`)
    ) y
    LEFT JOIN
        `knots`.`GEN_Kön` k
    ON
        k.`GEN_ID` = y.`AC_GEN_GEN_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`AC_GEN_AC_ID`,
        y.`AC_GEN_Positor`
) `GEN`
ON
    `GEN`.`AC_GEN_AC_ID` = `AC`.`AC_ID`
AND
    `GEN`.`AC_GEN_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`AC_PLV_AC_ID`,
        y.`AC_PLV_Positor`,
        any_value(y.`Metadata_AC_PLV`) AS `Metadata_AC_PLV`,
        any_value(y.`AC_PLV_ID`) AS `AC_PLV_ID`,
        any_value(y.`AC_PLV_ChangedAt`) AS `AC_PLV_ChangedAt`,
        any_value(y.`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
        any_value(y.`AC_PLV_Reliability`) AS `AC_PLV_Reliability`,
        any_value(y.`AC_PLV_Assertion`) AS `AC_PLV_Assertion`,
        any_value(k.`PLV_Checksum`) AS `AC_PLV_PLV_Checksum`,
        any_value(k.`PLV_Yrkesnivå`) AS `AC_PLV_PLV_Yrkesnivå`,
        any_value(k.`Metadata_PLV`) AS `AC_PLV_Metadata_PLV`,
        any_value(y.`AC_PLV_PLV_ID`) AS `AC_PLV_PLV_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`AC_PLV_Positor`, x.`AC_PLV_AC_ID`
                ORDER BY
                    x.`AC_PLV_ChangedAt` DESC,
                    x.`AC_PLV_PositedAt` DESC,
                    x.`AC_PLV_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`AC_PLV_ID`,
                p.`AC_PLV_AC_ID`,
                p.`AC_PLV_ChangedAt`,
                p.`AC_PLV_PLV_ID`,
                a.`Metadata_AC_PLV`,
                a.`AC_PLV_Positor`,
                a.`AC_PLV_PositedAt`,
                a.`AC_PLV_Reliability`,
                a.`AC_PLV_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`AC_PLV_Assertion` <> '?', p.`AC_PLV_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`AC_PLV_Positor`, p.`AC_PLV_AC_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` p
            JOIN (
                SELECT
                    `AC_PLV_ID`,
                    `AC_PLV_Positor`,
                    max(`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
                    max_by(`Metadata_AC_PLV`, `AC_PLV_PositedAt`) AS `Metadata_AC_PLV`,
                    max_by(`AC_PLV_Reliability`, `AC_PLV_PositedAt`) AS `AC_PLV_Reliability`,
                    max_by(`AC_PLV_Assertion`, `AC_PLV_PositedAt`) AS `AC_PLV_Assertion`
                FROM
                    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Annex`
                GROUP BY
                    `AC_PLV_ID`,
                    `AC_PLV_Positor`
            ) a
            ON
                a.`AC_PLV_ID` = p.`AC_PLV_ID`
            WHERE
                p.`AC_PLV_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        ) x
        WHERE
            x.`AC_PLV_Assertion` = COALESCE('+', x.`AC_PLV_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`AC_PLV_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = y.`AC_PLV_PLV_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`AC_PLV_AC_ID`,
        y.`AC_PLV_Positor`
) `PLV`
ON
    `PLV`.`AC_PLV_AC_ID` = `AC`.`AC_ID`
AND
    `PLV`.`AC_PLV_Positor` = positors.`Positor`
;
-- the difference perspective: each change in the interval, with what is known now to be in effect then, for each positor:
-- the posit shown at each changing time is joined with the changing time until which it holds, when the next changing
-- time with an assertion that is not a retraction is
CREATE OR REPLACE VIEW `anchors`.`dAC_Skådespelare` AS
SELECT
    positors.`Positor`,
    timepoints.`inspectedTimepoint`,
    timepoints.`mnemonic`,
    `AC`.`AC_ID`,
    `AC`.`Metadata_AC`,
    `NAM`.`AC_NAM_AC_ID`,
    `NAM`.`Metadata_AC_NAM`,
    `NAM`.`AC_NAM_ID`,
    `NAM`.`AC_NAM_ChangedAt`,
    `NAM`.`AC_NAM_PositedAt`,
    `NAM`.`AC_NAM_Positor`,
    `NAM`.`AC_NAM_Reliability`,
    `NAM`.`AC_NAM_Assertion`,
    `NAM`.`AC_NAM_Skådespelare_Namn`,
    `GEN`.`AC_GEN_AC_ID`,
    `GEN`.`Metadata_AC_GEN`,
    `GEN`.`AC_GEN_ID`,
    `GEN`.`AC_GEN_PositedAt`,
    `GEN`.`AC_GEN_Positor`,
    `GEN`.`AC_GEN_Reliability`,
    `GEN`.`AC_GEN_Assertion`,
    `kGEN`.`GEN_Checksum` AS `AC_GEN_GEN_Checksum`,
    `kGEN`.`GEN_Kön` AS `AC_GEN_GEN_Kön`,
    `kGEN`.`Metadata_GEN` AS `AC_GEN_Metadata_GEN`,
    `GEN`.`AC_GEN_GEN_ID`,
    `PLV`.`AC_PLV_AC_ID`,
    `PLV`.`Metadata_AC_PLV`,
    `PLV`.`AC_PLV_ID`,
    `PLV`.`AC_PLV_ChangedAt`,
    `PLV`.`AC_PLV_PositedAt`,
    `PLV`.`AC_PLV_Positor`,
    `PLV`.`AC_PLV_Reliability`,
    `PLV`.`AC_PLV_Assertion`,
    `kPLV`.`PLV_Checksum` AS `AC_PLV_PLV_Checksum`,
    `kPLV`.`PLV_Yrkesnivå` AS `AC_PLV_PLV_Yrkesnivå`,
    `kPLV`.`Metadata_PLV` AS `AC_PLV_Metadata_PLV`,
    `PLV`.`AC_PLV_PLV_ID`
FROM
    `dw`.`_Positor` positors
JOIN (
    SELECT DISTINCT
        h.`AC_NAM_Positor` AS `positor`,
        h.`AC_NAM_AC_ID` AS `AC_ID`,
        CAST(h.`AC_NAM_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'NAM' AS `mnemonic`
    FROM
        `attributes`.`AC_NAM_Skådespelare_Namn` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%NAM%')
    AND
        h.`AC_NAM_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
    UNION
    SELECT DISTINCT
        h.`AC_PLV_Positor` AS `positor`,
        h.`AC_PLV_AC_ID` AS `AC_ID`,
        CAST(h.`AC_PLV_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'PLV' AS `mnemonic`
    FROM
        `attributes`.`AC_PLV_Skådespelare_Yrkesnivå` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%PLV%')
    AND
        h.`AC_PLV_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
) timepoints
ON
    timepoints.`positor` = positors.`Positor`
JOIN
    `anchors`.`AC_Skådespelare` `AC`
ON
    `AC`.`AC_ID` = timepoints.`AC_ID`
LEFT JOIN (
    SELECT
        y.*,
        lead(y.`AC_NAM_ChangedAt`) OVER (
            PARTITION BY y.`AC_NAM_Positor`, y.`AC_NAM_AC_ID`
            ORDER BY y.`AC_NAM_ChangedAt`
        ) AS `until`
    FROM (
        -- one posit for each changing time with an assertion that is not a retraction: the positive one that is shown
        -- if there is one, and otherwise a negative one, which means that nothing is shown from that time on
        SELECT
            x.*
        FROM (
            SELECT
                r.*,
                row_number() OVER (
                    PARTITION BY r.`AC_NAM_Positor`, r.`AC_NAM_AC_ID`, r.`AC_NAM_ChangedAt`
                    ORDER BY
                        IF(r.`AC_NAM_Assertion` = '+', 0, 1),
                        r.`AC_NAM_PositedAt` DESC,
                        r.`AC_NAM_Reliability` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.`AC_NAM_ID`,
                    p.`AC_NAM_AC_ID`,
                    p.`AC_NAM_ChangedAt`,
                    p.`AC_NAM_Skådespelare_Namn`,
                    a.`Metadata_AC_NAM`,
                    a.`AC_NAM_Positor`,
                    a.`AC_NAM_PositedAt`,
                    a.`AC_NAM_Reliability`,
                    a.`AC_NAM_Assertion`
                FROM
                    `attributes`.`AC_NAM_Skådespelare_Namn_Posit` p
                JOIN (
                    SELECT
                        `AC_NAM_ID`,
                        `AC_NAM_Positor`,
                        max(`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
                        max_by(`Metadata_AC_NAM`, `AC_NAM_PositedAt`) AS `Metadata_AC_NAM`,
                        max_by(`AC_NAM_Reliability`, `AC_NAM_PositedAt`) AS `AC_NAM_Reliability`,
                        max_by(`AC_NAM_Assertion`, `AC_NAM_PositedAt`) AS `AC_NAM_Assertion`
                    FROM
                        `attributes`.`AC_NAM_Skådespelare_Namn_Annex`
                    GROUP BY
                        `AC_NAM_ID`,
                        `AC_NAM_Positor`
                ) a
                ON
                    a.`AC_NAM_ID` = p.`AC_NAM_ID`
            ) r
            WHERE
                r.`AC_NAM_Assertion` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) `NAM`
ON
    `NAM`.`AC_NAM_AC_ID` = `AC`.`AC_ID`
AND
    `NAM`.`AC_NAM_Positor` = timepoints.`positor`
AND
    `NAM`.`AC_NAM_Assertion` = '+'
AND
    `NAM`.`AC_NAM_ChangedAt` <= CAST(timepoints.`inspectedTimepoint` AS datetime)
AND (
    `NAM`.`until` IS NULL
OR
    `NAM`.`until` > CAST(timepoints.`inspectedTimepoint` AS datetime)
)
LEFT JOIN (
    -- the positive posit shown for each anchor and positor
    SELECT
        x.*
    FROM (
        SELECT
            r.*,
            row_number() OVER (
                PARTITION BY r.`AC_GEN_Positor`, r.`AC_GEN_AC_ID`
                ORDER BY
                    r.`AC_GEN_PositedAt` DESC,
                    r.`AC_GEN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`AC_GEN_ID`,
                p.`AC_GEN_AC_ID`,
                p.`AC_GEN_GEN_ID`,
                a.`Metadata_AC_GEN`,
                a.`AC_GEN_Positor`,
                a.`AC_GEN_PositedAt`,
                a.`AC_GEN_Reliability`,
                a.`AC_GEN_Assertion`
            FROM
                `attributes`.`AC_GEN_Skådespelare_Kön_Posit` p
            JOIN (
                SELECT
                    `AC_GEN_ID`,
                    `AC_GEN_Positor`,
                    max(`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
                    max_by(`Metadata_AC_GEN`, `AC_GEN_PositedAt`) AS `Metadata_AC_GEN`,
                    max_by(`AC_GEN_Reliability`, `AC_GEN_PositedAt`) AS `AC_GEN_Reliability`,
                    max_by(`AC_GEN_Assertion`, `AC_GEN_PositedAt`) AS `AC_GEN_Assertion`
                FROM
                    `attributes`.`AC_GEN_Skådespelare_Kön_Annex`
                GROUP BY
                    `AC_GEN_ID`,
                    `AC_GEN_Positor`
            ) a
            ON
                a.`AC_GEN_ID` = p.`AC_GEN_ID`
        ) r
        WHERE
            r.`AC_GEN_Assertion` = '+'
    ) x
    WHERE
        x.`shown` = 1
) `GEN`
ON
    `GEN`.`AC_GEN_AC_ID` = `AC`.`AC_ID`
AND
    `GEN`.`AC_GEN_Positor` = timepoints.`positor`
LEFT JOIN
    `knots`.`GEN_Kön` `kGEN`
ON
    `kGEN`.`GEN_ID` = `GEN`.`AC_GEN_GEN_ID`
LEFT JOIN (
    SELECT
        y.*,
        lead(y.`AC_PLV_ChangedAt`) OVER (
            PARTITION BY y.`AC_PLV_Positor`, y.`AC_PLV_AC_ID`
            ORDER BY y.`AC_PLV_ChangedAt`
        ) AS `until`
    FROM (
        -- one posit for each changing time with an assertion that is not a retraction: the positive one that is shown
        -- if there is one, and otherwise a negative one, which means that nothing is shown from that time on
        SELECT
            x.*
        FROM (
            SELECT
                r.*,
                row_number() OVER (
                    PARTITION BY r.`AC_PLV_Positor`, r.`AC_PLV_AC_ID`, r.`AC_PLV_ChangedAt`
                    ORDER BY
                        IF(r.`AC_PLV_Assertion` = '+', 0, 1),
                        r.`AC_PLV_PositedAt` DESC,
                        r.`AC_PLV_Reliability` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.`AC_PLV_ID`,
                    p.`AC_PLV_AC_ID`,
                    p.`AC_PLV_ChangedAt`,
                    p.`AC_PLV_PLV_ID`,
                    a.`Metadata_AC_PLV`,
                    a.`AC_PLV_Positor`,
                    a.`AC_PLV_PositedAt`,
                    a.`AC_PLV_Reliability`,
                    a.`AC_PLV_Assertion`
                FROM
                    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` p
                JOIN (
                    SELECT
                        `AC_PLV_ID`,
                        `AC_PLV_Positor`,
                        max(`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
                        max_by(`Metadata_AC_PLV`, `AC_PLV_PositedAt`) AS `Metadata_AC_PLV`,
                        max_by(`AC_PLV_Reliability`, `AC_PLV_PositedAt`) AS `AC_PLV_Reliability`,
                        max_by(`AC_PLV_Assertion`, `AC_PLV_PositedAt`) AS `AC_PLV_Assertion`
                    FROM
                        `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Annex`
                    GROUP BY
                        `AC_PLV_ID`,
                        `AC_PLV_Positor`
                ) a
                ON
                    a.`AC_PLV_ID` = p.`AC_PLV_ID`
            ) r
            WHERE
                r.`AC_PLV_Assertion` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) `PLV`
ON
    `PLV`.`AC_PLV_AC_ID` = `AC`.`AC_ID`
AND
    `PLV`.`AC_PLV_Positor` = timepoints.`positor`
AND
    `PLV`.`AC_PLV_Assertion` = '+'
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
    `NAM`.`PR_NAM_Positor`,
    `NAM`.`PR_NAM_Reliability`,
    `NAM`.`PR_NAM_Assertion`,
    `NAM`.`PR_NAM_Föreställning_Namn`,
    `LEN`.`PR_LEN_PR_ID`,
    `LEN`.`Metadata_PR_LEN`,
    `LEN`.`PR_LEN_ID`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_PositedAt`,
    `LEN`.`PR_LEN_Positor`,
    `LEN`.`PR_LEN_Reliability`,
    `LEN`.`PR_LEN_Assertion`,
    `LEN`.`PR_LEN_Föreställning_Längd`
FROM
    `anchors`.`PR_Föreställning` `PR`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`PR_NAM_PR_ID`,
        y.`PR_NAM_Positor`,
        any_value(y.`Metadata_PR_NAM`) AS `Metadata_PR_NAM`,
        any_value(y.`PR_NAM_ID`) AS `PR_NAM_ID`,
        any_value(y.`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
        any_value(y.`PR_NAM_Reliability`) AS `PR_NAM_Reliability`,
        any_value(y.`PR_NAM_Assertion`) AS `PR_NAM_Assertion`,
        any_value(y.`PR_NAM_Föreställning_Namn`) AS `PR_NAM_Föreställning_Namn`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`PR_NAM_Positor`, x.`PR_NAM_PR_ID`
                ORDER BY
                    x.`PR_NAM_PositedAt` DESC,
                    x.`PR_NAM_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`PR_NAM_ID`,
                p.`PR_NAM_PR_ID`,
                p.`PR_NAM_Föreställning_Namn`,
                a.`Metadata_PR_NAM`,
                a.`PR_NAM_Positor`,
                a.`PR_NAM_PositedAt`,
                a.`PR_NAM_Reliability`,
                a.`PR_NAM_Assertion`
            FROM
                `attributes`.`PR_NAM_Föreställning_Namn_Posit` p
            JOIN (
                SELECT
                    `PR_NAM_ID`,
                    `PR_NAM_Positor`,
                    max(`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
                    max_by(`Metadata_PR_NAM`, `PR_NAM_PositedAt`) AS `Metadata_PR_NAM`,
                    max_by(`PR_NAM_Reliability`, `PR_NAM_PositedAt`) AS `PR_NAM_Reliability`,
                    max_by(`PR_NAM_Assertion`, `PR_NAM_PositedAt`) AS `PR_NAM_Assertion`
                FROM
                    `attributes`.`PR_NAM_Föreställning_Namn_Annex`
                WHERE
                    `PR_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `PR_NAM_ID`,
                    `PR_NAM_Positor`
            ) a
            ON
                a.`PR_NAM_ID` = p.`PR_NAM_ID`
        ) x
        WHERE
            x.`PR_NAM_Assertion` = COALESCE(@assertion, x.`PR_NAM_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`PR_NAM_PR_ID`,
        y.`PR_NAM_Positor`
) `NAM`
ON
    `NAM`.`PR_NAM_PR_ID` = `PR`.`PR_ID`
AND
    `NAM`.`PR_NAM_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`PR_LEN_PR_ID`,
        y.`PR_LEN_Positor`,
        any_value(y.`Metadata_PR_LEN`) AS `Metadata_PR_LEN`,
        any_value(y.`PR_LEN_ID`) AS `PR_LEN_ID`,
        any_value(y.`PR_LEN_ChangedAt`) AS `PR_LEN_ChangedAt`,
        any_value(y.`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
        any_value(y.`PR_LEN_Reliability`) AS `PR_LEN_Reliability`,
        any_value(y.`PR_LEN_Assertion`) AS `PR_LEN_Assertion`,
        any_value(y.`PR_LEN_Föreställning_Längd`) AS `PR_LEN_Föreställning_Längd`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`PR_LEN_Positor`, x.`PR_LEN_PR_ID`
                ORDER BY
                    x.`PR_LEN_ChangedAt` DESC,
                    x.`PR_LEN_PositedAt` DESC,
                    x.`PR_LEN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`PR_LEN_ID`,
                p.`PR_LEN_PR_ID`,
                p.`PR_LEN_ChangedAt`,
                p.`PR_LEN_Föreställning_Längd`,
                a.`Metadata_PR_LEN`,
                a.`PR_LEN_Positor`,
                a.`PR_LEN_PositedAt`,
                a.`PR_LEN_Reliability`,
                a.`PR_LEN_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`PR_LEN_Assertion` <> '?', p.`PR_LEN_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`PR_LEN_Positor`, p.`PR_LEN_PR_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`PR_LEN_Föreställning_Längd_Posit` p
            JOIN (
                SELECT
                    `PR_LEN_ID`,
                    `PR_LEN_Positor`,
                    max(`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
                    max_by(`Metadata_PR_LEN`, `PR_LEN_PositedAt`) AS `Metadata_PR_LEN`,
                    max_by(`PR_LEN_Reliability`, `PR_LEN_PositedAt`) AS `PR_LEN_Reliability`,
                    max_by(`PR_LEN_Assertion`, `PR_LEN_PositedAt`) AS `PR_LEN_Assertion`
                FROM
                    `attributes`.`PR_LEN_Föreställning_Längd_Annex`
                WHERE
                    `PR_LEN_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `PR_LEN_ID`,
                    `PR_LEN_Positor`
            ) a
            ON
                a.`PR_LEN_ID` = p.`PR_LEN_ID`
            WHERE
                p.`PR_LEN_ChangedAt` <= CAST(@changingTimepoint AS date)
        ) x
        WHERE
            x.`PR_LEN_Assertion` = COALESCE(@assertion, x.`PR_LEN_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE(@assertion, '?') = '?'
        OR
            x.`PR_LEN_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`PR_LEN_PR_ID`,
        y.`PR_LEN_Positor`
) `LEN`
ON
    `LEN`.`PR_LEN_PR_ID` = `PR`.`PR_ID`
AND
    `LEN`.`PR_LEN_Positor` = positors.`Positor`
WHERE
    positors.`Positor` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `anchors`.`lPR_Föreställning` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `PR`.`PR_ID`,
    `PR`.`Metadata_PR`,
    `NAM`.`PR_NAM_PR_ID`,
    `NAM`.`Metadata_PR_NAM`,
    `NAM`.`PR_NAM_ID`,
    `NAM`.`PR_NAM_PositedAt`,
    `NAM`.`PR_NAM_Positor`,
    `NAM`.`PR_NAM_Reliability`,
    `NAM`.`PR_NAM_Assertion`,
    `NAM`.`PR_NAM_Föreställning_Namn`,
    `LEN`.`PR_LEN_PR_ID`,
    `LEN`.`Metadata_PR_LEN`,
    `LEN`.`PR_LEN_ID`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_PositedAt`,
    `LEN`.`PR_LEN_Positor`,
    `LEN`.`PR_LEN_Reliability`,
    `LEN`.`PR_LEN_Assertion`,
    `LEN`.`PR_LEN_Föreställning_Längd`
FROM
    `anchors`.`PR_Föreställning` `PR`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`PR_NAM_PR_ID`,
        y.`PR_NAM_Positor`,
        any_value(y.`Metadata_PR_NAM`) AS `Metadata_PR_NAM`,
        any_value(y.`PR_NAM_ID`) AS `PR_NAM_ID`,
        any_value(y.`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
        any_value(y.`PR_NAM_Reliability`) AS `PR_NAM_Reliability`,
        any_value(y.`PR_NAM_Assertion`) AS `PR_NAM_Assertion`,
        any_value(y.`PR_NAM_Föreställning_Namn`) AS `PR_NAM_Föreställning_Namn`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`PR_NAM_Positor`, x.`PR_NAM_PR_ID`
                ORDER BY
                    x.`PR_NAM_PositedAt` DESC,
                    x.`PR_NAM_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`PR_NAM_ID`,
                p.`PR_NAM_PR_ID`,
                p.`PR_NAM_Föreställning_Namn`,
                a.`Metadata_PR_NAM`,
                a.`PR_NAM_Positor`,
                a.`PR_NAM_PositedAt`,
                a.`PR_NAM_Reliability`,
                a.`PR_NAM_Assertion`
            FROM
                `attributes`.`PR_NAM_Föreställning_Namn_Posit` p
            JOIN (
                SELECT
                    `PR_NAM_ID`,
                    `PR_NAM_Positor`,
                    max(`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
                    max_by(`Metadata_PR_NAM`, `PR_NAM_PositedAt`) AS `Metadata_PR_NAM`,
                    max_by(`PR_NAM_Reliability`, `PR_NAM_PositedAt`) AS `PR_NAM_Reliability`,
                    max_by(`PR_NAM_Assertion`, `PR_NAM_PositedAt`) AS `PR_NAM_Assertion`
                FROM
                    `attributes`.`PR_NAM_Föreställning_Namn_Annex`
                GROUP BY
                    `PR_NAM_ID`,
                    `PR_NAM_Positor`
            ) a
            ON
                a.`PR_NAM_ID` = p.`PR_NAM_ID`
        ) x
        WHERE
            x.`PR_NAM_Assertion` = COALESCE('+', x.`PR_NAM_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`PR_NAM_PR_ID`,
        y.`PR_NAM_Positor`
) `NAM`
ON
    `NAM`.`PR_NAM_PR_ID` = `PR`.`PR_ID`
AND
    `NAM`.`PR_NAM_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`PR_LEN_PR_ID`,
        y.`PR_LEN_Positor`,
        any_value(y.`Metadata_PR_LEN`) AS `Metadata_PR_LEN`,
        any_value(y.`PR_LEN_ID`) AS `PR_LEN_ID`,
        any_value(y.`PR_LEN_ChangedAt`) AS `PR_LEN_ChangedAt`,
        any_value(y.`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
        any_value(y.`PR_LEN_Reliability`) AS `PR_LEN_Reliability`,
        any_value(y.`PR_LEN_Assertion`) AS `PR_LEN_Assertion`,
        any_value(y.`PR_LEN_Föreställning_Längd`) AS `PR_LEN_Föreställning_Längd`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`PR_LEN_Positor`, x.`PR_LEN_PR_ID`
                ORDER BY
                    x.`PR_LEN_ChangedAt` DESC,
                    x.`PR_LEN_PositedAt` DESC,
                    x.`PR_LEN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`PR_LEN_ID`,
                p.`PR_LEN_PR_ID`,
                p.`PR_LEN_ChangedAt`,
                p.`PR_LEN_Föreställning_Längd`,
                a.`Metadata_PR_LEN`,
                a.`PR_LEN_Positor`,
                a.`PR_LEN_PositedAt`,
                a.`PR_LEN_Reliability`,
                a.`PR_LEN_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`PR_LEN_Assertion` <> '?', p.`PR_LEN_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`PR_LEN_Positor`, p.`PR_LEN_PR_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`PR_LEN_Föreställning_Längd_Posit` p
            JOIN (
                SELECT
                    `PR_LEN_ID`,
                    `PR_LEN_Positor`,
                    max(`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
                    max_by(`Metadata_PR_LEN`, `PR_LEN_PositedAt`) AS `Metadata_PR_LEN`,
                    max_by(`PR_LEN_Reliability`, `PR_LEN_PositedAt`) AS `PR_LEN_Reliability`,
                    max_by(`PR_LEN_Assertion`, `PR_LEN_PositedAt`) AS `PR_LEN_Assertion`
                FROM
                    `attributes`.`PR_LEN_Föreställning_Längd_Annex`
                GROUP BY
                    `PR_LEN_ID`,
                    `PR_LEN_Positor`
            ) a
            ON
                a.`PR_LEN_ID` = p.`PR_LEN_ID`
        ) x
        WHERE
            x.`PR_LEN_Assertion` = COALESCE('+', x.`PR_LEN_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`PR_LEN_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`PR_LEN_PR_ID`,
        y.`PR_LEN_Positor`
) `LEN`
ON
    `LEN`.`PR_LEN_PR_ID` = `PR`.`PR_ID`
AND
    `LEN`.`PR_LEN_Positor` = positors.`Positor`
;
CREATE OR REPLACE VIEW `anchors`.`pPR_Föreställning` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `PR`.`PR_ID`,
    `PR`.`Metadata_PR`,
    `NAM`.`PR_NAM_PR_ID`,
    `NAM`.`Metadata_PR_NAM`,
    `NAM`.`PR_NAM_ID`,
    `NAM`.`PR_NAM_PositedAt`,
    `NAM`.`PR_NAM_Positor`,
    `NAM`.`PR_NAM_Reliability`,
    `NAM`.`PR_NAM_Assertion`,
    `NAM`.`PR_NAM_Föreställning_Namn`,
    `LEN`.`PR_LEN_PR_ID`,
    `LEN`.`Metadata_PR_LEN`,
    `LEN`.`PR_LEN_ID`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_PositedAt`,
    `LEN`.`PR_LEN_Positor`,
    `LEN`.`PR_LEN_Reliability`,
    `LEN`.`PR_LEN_Assertion`,
    `LEN`.`PR_LEN_Föreställning_Längd`
FROM
    `anchors`.`PR_Föreställning` `PR`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`PR_NAM_PR_ID`,
        y.`PR_NAM_Positor`,
        any_value(y.`Metadata_PR_NAM`) AS `Metadata_PR_NAM`,
        any_value(y.`PR_NAM_ID`) AS `PR_NAM_ID`,
        any_value(y.`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
        any_value(y.`PR_NAM_Reliability`) AS `PR_NAM_Reliability`,
        any_value(y.`PR_NAM_Assertion`) AS `PR_NAM_Assertion`,
        any_value(y.`PR_NAM_Föreställning_Namn`) AS `PR_NAM_Föreställning_Namn`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`PR_NAM_Positor`, x.`PR_NAM_PR_ID`
                ORDER BY
                    x.`PR_NAM_PositedAt` DESC,
                    x.`PR_NAM_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`PR_NAM_ID`,
                p.`PR_NAM_PR_ID`,
                p.`PR_NAM_Föreställning_Namn`,
                a.`Metadata_PR_NAM`,
                a.`PR_NAM_Positor`,
                a.`PR_NAM_PositedAt`,
                a.`PR_NAM_Reliability`,
                a.`PR_NAM_Assertion`
            FROM
                `attributes`.`PR_NAM_Föreställning_Namn_Posit` p
            JOIN (
                SELECT
                    `PR_NAM_ID`,
                    `PR_NAM_Positor`,
                    max(`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
                    max_by(`Metadata_PR_NAM`, `PR_NAM_PositedAt`) AS `Metadata_PR_NAM`,
                    max_by(`PR_NAM_Reliability`, `PR_NAM_PositedAt`) AS `PR_NAM_Reliability`,
                    max_by(`PR_NAM_Assertion`, `PR_NAM_PositedAt`) AS `PR_NAM_Assertion`
                FROM
                    `attributes`.`PR_NAM_Föreställning_Namn_Annex`
                GROUP BY
                    `PR_NAM_ID`,
                    `PR_NAM_Positor`
            ) a
            ON
                a.`PR_NAM_ID` = p.`PR_NAM_ID`
        ) x
        WHERE
            x.`PR_NAM_Assertion` = COALESCE('+', x.`PR_NAM_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`PR_NAM_PR_ID`,
        y.`PR_NAM_Positor`
) `NAM`
ON
    `NAM`.`PR_NAM_PR_ID` = `PR`.`PR_ID`
AND
    `NAM`.`PR_NAM_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`PR_LEN_PR_ID`,
        y.`PR_LEN_Positor`,
        any_value(y.`Metadata_PR_LEN`) AS `Metadata_PR_LEN`,
        any_value(y.`PR_LEN_ID`) AS `PR_LEN_ID`,
        any_value(y.`PR_LEN_ChangedAt`) AS `PR_LEN_ChangedAt`,
        any_value(y.`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
        any_value(y.`PR_LEN_Reliability`) AS `PR_LEN_Reliability`,
        any_value(y.`PR_LEN_Assertion`) AS `PR_LEN_Assertion`,
        any_value(y.`PR_LEN_Föreställning_Längd`) AS `PR_LEN_Föreställning_Längd`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`PR_LEN_Positor`, x.`PR_LEN_PR_ID`
                ORDER BY
                    x.`PR_LEN_ChangedAt` DESC,
                    x.`PR_LEN_PositedAt` DESC,
                    x.`PR_LEN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`PR_LEN_ID`,
                p.`PR_LEN_PR_ID`,
                p.`PR_LEN_ChangedAt`,
                p.`PR_LEN_Föreställning_Längd`,
                a.`Metadata_PR_LEN`,
                a.`PR_LEN_Positor`,
                a.`PR_LEN_PositedAt`,
                a.`PR_LEN_Reliability`,
                a.`PR_LEN_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`PR_LEN_Assertion` <> '?', p.`PR_LEN_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`PR_LEN_Positor`, p.`PR_LEN_PR_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`PR_LEN_Föreställning_Längd_Posit` p
            JOIN (
                SELECT
                    `PR_LEN_ID`,
                    `PR_LEN_Positor`,
                    max(`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
                    max_by(`Metadata_PR_LEN`, `PR_LEN_PositedAt`) AS `Metadata_PR_LEN`,
                    max_by(`PR_LEN_Reliability`, `PR_LEN_PositedAt`) AS `PR_LEN_Reliability`,
                    max_by(`PR_LEN_Assertion`, `PR_LEN_PositedAt`) AS `PR_LEN_Assertion`
                FROM
                    `attributes`.`PR_LEN_Föreställning_Längd_Annex`
                GROUP BY
                    `PR_LEN_ID`,
                    `PR_LEN_Positor`
            ) a
            ON
                a.`PR_LEN_ID` = p.`PR_LEN_ID`
            WHERE
                p.`PR_LEN_ChangedAt` <= CAST(@changingTimepoint AS date)
        ) x
        WHERE
            x.`PR_LEN_Assertion` = COALESCE('+', x.`PR_LEN_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`PR_LEN_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`PR_LEN_PR_ID`,
        y.`PR_LEN_Positor`
) `LEN`
ON
    `LEN`.`PR_LEN_PR_ID` = `PR`.`PR_ID`
AND
    `LEN`.`PR_LEN_Positor` = positors.`Positor`
;
CREATE OR REPLACE VIEW `anchors`.`nPR_Föreställning` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `PR`.`PR_ID`,
    `PR`.`Metadata_PR`,
    `NAM`.`PR_NAM_PR_ID`,
    `NAM`.`Metadata_PR_NAM`,
    `NAM`.`PR_NAM_ID`,
    `NAM`.`PR_NAM_PositedAt`,
    `NAM`.`PR_NAM_Positor`,
    `NAM`.`PR_NAM_Reliability`,
    `NAM`.`PR_NAM_Assertion`,
    `NAM`.`PR_NAM_Föreställning_Namn`,
    `LEN`.`PR_LEN_PR_ID`,
    `LEN`.`Metadata_PR_LEN`,
    `LEN`.`PR_LEN_ID`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_PositedAt`,
    `LEN`.`PR_LEN_Positor`,
    `LEN`.`PR_LEN_Reliability`,
    `LEN`.`PR_LEN_Assertion`,
    `LEN`.`PR_LEN_Föreställning_Längd`
FROM
    `anchors`.`PR_Föreställning` `PR`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`PR_NAM_PR_ID`,
        y.`PR_NAM_Positor`,
        any_value(y.`Metadata_PR_NAM`) AS `Metadata_PR_NAM`,
        any_value(y.`PR_NAM_ID`) AS `PR_NAM_ID`,
        any_value(y.`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
        any_value(y.`PR_NAM_Reliability`) AS `PR_NAM_Reliability`,
        any_value(y.`PR_NAM_Assertion`) AS `PR_NAM_Assertion`,
        any_value(y.`PR_NAM_Föreställning_Namn`) AS `PR_NAM_Föreställning_Namn`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`PR_NAM_Positor`, x.`PR_NAM_PR_ID`
                ORDER BY
                    x.`PR_NAM_PositedAt` DESC,
                    x.`PR_NAM_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`PR_NAM_ID`,
                p.`PR_NAM_PR_ID`,
                p.`PR_NAM_Föreställning_Namn`,
                a.`Metadata_PR_NAM`,
                a.`PR_NAM_Positor`,
                a.`PR_NAM_PositedAt`,
                a.`PR_NAM_Reliability`,
                a.`PR_NAM_Assertion`
            FROM
                `attributes`.`PR_NAM_Föreställning_Namn_Posit` p
            JOIN (
                SELECT
                    `PR_NAM_ID`,
                    `PR_NAM_Positor`,
                    max(`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
                    max_by(`Metadata_PR_NAM`, `PR_NAM_PositedAt`) AS `Metadata_PR_NAM`,
                    max_by(`PR_NAM_Reliability`, `PR_NAM_PositedAt`) AS `PR_NAM_Reliability`,
                    max_by(`PR_NAM_Assertion`, `PR_NAM_PositedAt`) AS `PR_NAM_Assertion`
                FROM
                    `attributes`.`PR_NAM_Föreställning_Namn_Annex`
                GROUP BY
                    `PR_NAM_ID`,
                    `PR_NAM_Positor`
            ) a
            ON
                a.`PR_NAM_ID` = p.`PR_NAM_ID`
        ) x
        WHERE
            x.`PR_NAM_Assertion` = COALESCE('+', x.`PR_NAM_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`PR_NAM_PR_ID`,
        y.`PR_NAM_Positor`
) `NAM`
ON
    `NAM`.`PR_NAM_PR_ID` = `PR`.`PR_ID`
AND
    `NAM`.`PR_NAM_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`PR_LEN_PR_ID`,
        y.`PR_LEN_Positor`,
        any_value(y.`Metadata_PR_LEN`) AS `Metadata_PR_LEN`,
        any_value(y.`PR_LEN_ID`) AS `PR_LEN_ID`,
        any_value(y.`PR_LEN_ChangedAt`) AS `PR_LEN_ChangedAt`,
        any_value(y.`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
        any_value(y.`PR_LEN_Reliability`) AS `PR_LEN_Reliability`,
        any_value(y.`PR_LEN_Assertion`) AS `PR_LEN_Assertion`,
        any_value(y.`PR_LEN_Föreställning_Längd`) AS `PR_LEN_Föreställning_Längd`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`PR_LEN_Positor`, x.`PR_LEN_PR_ID`
                ORDER BY
                    x.`PR_LEN_ChangedAt` DESC,
                    x.`PR_LEN_PositedAt` DESC,
                    x.`PR_LEN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`PR_LEN_ID`,
                p.`PR_LEN_PR_ID`,
                p.`PR_LEN_ChangedAt`,
                p.`PR_LEN_Föreställning_Längd`,
                a.`Metadata_PR_LEN`,
                a.`PR_LEN_Positor`,
                a.`PR_LEN_PositedAt`,
                a.`PR_LEN_Reliability`,
                a.`PR_LEN_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`PR_LEN_Assertion` <> '?', p.`PR_LEN_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`PR_LEN_Positor`, p.`PR_LEN_PR_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`PR_LEN_Föreställning_Längd_Posit` p
            JOIN (
                SELECT
                    `PR_LEN_ID`,
                    `PR_LEN_Positor`,
                    max(`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
                    max_by(`Metadata_PR_LEN`, `PR_LEN_PositedAt`) AS `Metadata_PR_LEN`,
                    max_by(`PR_LEN_Reliability`, `PR_LEN_PositedAt`) AS `PR_LEN_Reliability`,
                    max_by(`PR_LEN_Assertion`, `PR_LEN_PositedAt`) AS `PR_LEN_Assertion`
                FROM
                    `attributes`.`PR_LEN_Föreställning_Längd_Annex`
                GROUP BY
                    `PR_LEN_ID`,
                    `PR_LEN_Positor`
            ) a
            ON
                a.`PR_LEN_ID` = p.`PR_LEN_ID`
            WHERE
                p.`PR_LEN_ChangedAt` <= CAST(utc_timestamp() AS date)
        ) x
        WHERE
            x.`PR_LEN_Assertion` = COALESCE('+', x.`PR_LEN_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`PR_LEN_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`PR_LEN_PR_ID`,
        y.`PR_LEN_Positor`
) `LEN`
ON
    `LEN`.`PR_LEN_PR_ID` = `PR`.`PR_ID`
AND
    `LEN`.`PR_LEN_Positor` = positors.`Positor`
;
-- the difference perspective: each change in the interval, with what is known now to be in effect then, for each positor:
-- the posit shown at each changing time is joined with the changing time until which it holds, when the next changing
-- time with an assertion that is not a retraction is
CREATE OR REPLACE VIEW `anchors`.`dPR_Föreställning` AS
SELECT
    positors.`Positor`,
    timepoints.`inspectedTimepoint`,
    timepoints.`mnemonic`,
    `PR`.`PR_ID`,
    `PR`.`Metadata_PR`,
    `NAM`.`PR_NAM_PR_ID`,
    `NAM`.`Metadata_PR_NAM`,
    `NAM`.`PR_NAM_ID`,
    `NAM`.`PR_NAM_PositedAt`,
    `NAM`.`PR_NAM_Positor`,
    `NAM`.`PR_NAM_Reliability`,
    `NAM`.`PR_NAM_Assertion`,
    `NAM`.`PR_NAM_Föreställning_Namn`,
    `LEN`.`PR_LEN_PR_ID`,
    `LEN`.`Metadata_PR_LEN`,
    `LEN`.`PR_LEN_ID`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_PositedAt`,
    `LEN`.`PR_LEN_Positor`,
    `LEN`.`PR_LEN_Reliability`,
    `LEN`.`PR_LEN_Assertion`,
    `LEN`.`PR_LEN_Föreställning_Längd`
FROM
    `dw`.`_Positor` positors
JOIN (
    SELECT DISTINCT
        h.`PR_LEN_Positor` AS `positor`,
        h.`PR_LEN_PR_ID` AS `PR_ID`,
        CAST(h.`PR_LEN_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'LEN' AS `mnemonic`
    FROM
        `attributes`.`PR_LEN_Föreställning_Längd` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%LEN%')
    AND
        h.`PR_LEN_ChangedAt` BETWEEN CAST(@intervalStart AS date) AND CAST(@intervalEnd AS date)
) timepoints
ON
    timepoints.`positor` = positors.`Positor`
JOIN
    `anchors`.`PR_Föreställning` `PR`
ON
    `PR`.`PR_ID` = timepoints.`PR_ID`
LEFT JOIN (
    -- the positive posit shown for each anchor and positor
    SELECT
        x.*
    FROM (
        SELECT
            r.*,
            row_number() OVER (
                PARTITION BY r.`PR_NAM_Positor`, r.`PR_NAM_PR_ID`
                ORDER BY
                    r.`PR_NAM_PositedAt` DESC,
                    r.`PR_NAM_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`PR_NAM_ID`,
                p.`PR_NAM_PR_ID`,
                p.`PR_NAM_Föreställning_Namn`,
                a.`Metadata_PR_NAM`,
                a.`PR_NAM_Positor`,
                a.`PR_NAM_PositedAt`,
                a.`PR_NAM_Reliability`,
                a.`PR_NAM_Assertion`
            FROM
                `attributes`.`PR_NAM_Föreställning_Namn_Posit` p
            JOIN (
                SELECT
                    `PR_NAM_ID`,
                    `PR_NAM_Positor`,
                    max(`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
                    max_by(`Metadata_PR_NAM`, `PR_NAM_PositedAt`) AS `Metadata_PR_NAM`,
                    max_by(`PR_NAM_Reliability`, `PR_NAM_PositedAt`) AS `PR_NAM_Reliability`,
                    max_by(`PR_NAM_Assertion`, `PR_NAM_PositedAt`) AS `PR_NAM_Assertion`
                FROM
                    `attributes`.`PR_NAM_Föreställning_Namn_Annex`
                GROUP BY
                    `PR_NAM_ID`,
                    `PR_NAM_Positor`
            ) a
            ON
                a.`PR_NAM_ID` = p.`PR_NAM_ID`
        ) r
        WHERE
            r.`PR_NAM_Assertion` = '+'
    ) x
    WHERE
        x.`shown` = 1
) `NAM`
ON
    `NAM`.`PR_NAM_PR_ID` = `PR`.`PR_ID`
AND
    `NAM`.`PR_NAM_Positor` = timepoints.`positor`
LEFT JOIN (
    SELECT
        y.*,
        lead(y.`PR_LEN_ChangedAt`) OVER (
            PARTITION BY y.`PR_LEN_Positor`, y.`PR_LEN_PR_ID`
            ORDER BY y.`PR_LEN_ChangedAt`
        ) AS `until`
    FROM (
        -- one posit for each changing time with an assertion that is not a retraction: the positive one that is shown
        -- if there is one, and otherwise a negative one, which means that nothing is shown from that time on
        SELECT
            x.*
        FROM (
            SELECT
                r.*,
                row_number() OVER (
                    PARTITION BY r.`PR_LEN_Positor`, r.`PR_LEN_PR_ID`, r.`PR_LEN_ChangedAt`
                    ORDER BY
                        IF(r.`PR_LEN_Assertion` = '+', 0, 1),
                        r.`PR_LEN_PositedAt` DESC,
                        r.`PR_LEN_Reliability` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.`PR_LEN_ID`,
                    p.`PR_LEN_PR_ID`,
                    p.`PR_LEN_ChangedAt`,
                    p.`PR_LEN_Föreställning_Längd`,
                    a.`Metadata_PR_LEN`,
                    a.`PR_LEN_Positor`,
                    a.`PR_LEN_PositedAt`,
                    a.`PR_LEN_Reliability`,
                    a.`PR_LEN_Assertion`
                FROM
                    `attributes`.`PR_LEN_Föreställning_Längd_Posit` p
                JOIN (
                    SELECT
                        `PR_LEN_ID`,
                        `PR_LEN_Positor`,
                        max(`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
                        max_by(`Metadata_PR_LEN`, `PR_LEN_PositedAt`) AS `Metadata_PR_LEN`,
                        max_by(`PR_LEN_Reliability`, `PR_LEN_PositedAt`) AS `PR_LEN_Reliability`,
                        max_by(`PR_LEN_Assertion`, `PR_LEN_PositedAt`) AS `PR_LEN_Assertion`
                    FROM
                        `attributes`.`PR_LEN_Föreställning_Längd_Annex`
                    GROUP BY
                        `PR_LEN_ID`,
                        `PR_LEN_Positor`
                ) a
                ON
                    a.`PR_LEN_ID` = p.`PR_LEN_ID`
            ) r
            WHERE
                r.`PR_LEN_Assertion` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) `LEN`
ON
    `LEN`.`PR_LEN_PR_ID` = `PR`.`PR_ID`
AND
    `LEN`.`PR_LEN_Positor` = timepoints.`positor`
AND
    `LEN`.`PR_LEN_Assertion` = '+'
AND
    `LEN`.`PR_LEN_ChangedAt` <= CAST(timepoints.`inspectedTimepoint` AS date)
AND (
    `LEN`.`until` IS NULL
OR
    `LEN`.`until` > CAST(timepoints.`inspectedTimepoint` AS date)
)
;
