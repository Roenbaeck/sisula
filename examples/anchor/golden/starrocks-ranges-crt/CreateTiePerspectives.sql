-- TIE TEMPORAL PERSPECTIVES ------------------------------------------------------------------------------------------
--
-- Concurrent-reliance-temporal tie perspectives: time traveling (t), latest (l), point-in-time (p), now (n) and
-- difference (d), all views. They read the same variables as the anchor perspectives: @positor, @changingTimepoint,
-- @positingTimepoint and @assertion, and @intervalStart and @intervalEnd. For each positor and the identifiers of the tie
-- (each of its anchors, for a tie without identifiers, which is one to one) a perspective shows, of the latest annex row
-- of each posit (up to the positing time), the assertion asked for at the latest changing time (up to the changing time)
-- that has an assertion which is not a retraction, and of those the one posited last, the most reliable, and the posit
-- with the highest identity. The time-traveling perspective shows the view of @positor; the others show the view of every
-- positor in the table of positors, and the positive assertions. The difference perspective of a historized tie shows,
-- for each changing time in the interval, the posits in effect then as they are known now. A tie perspective is not
-- joined into another view, so the posit is picked with a window here.
--
CREATE OR REPLACE VIEW `ties`.`tAC_partner_AC_with_ONG_currently` AS
SELECT
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Ongoing` AS `currently_ONG_Ongoing`,
    `kONG_currently`.`Metadata_ONG` AS `currently_Metadata_ONG`,
    t.`ONG_ID_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_partner_AC_with_ONG_currently_PositedAt`,
    t.`AC_partner_AC_with_ONG_currently_Who`,
    t.`AC_partner_AC_with_ONG_currently_Confidence`,
    t.`AC_partner_AC_with_ONG_currently_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`AC_partner_AC_with_ONG_currently_Who`, s.`AC_ID_partner`
            ORDER BY
                s.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_Confidence` DESC,
                s.`AC_partner_AC_with_ONG_currently_ID` DESC
        ) AS `shownAC_ID_partner`,
        row_number() OVER (
            PARTITION BY s.`AC_partner_AC_with_ONG_currently_Who`, s.`AC_ID_with`
            ORDER BY
                s.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_Confidence` DESC,
                s.`AC_partner_AC_with_ONG_currently_ID` DESC
        ) AS `shownAC_ID_with`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`AC_partner_AC_with_ONG_currently_Stance` <> '?', r.`AC_partner_AC_with_ONG_currently_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`AC_partner_AC_with_ONG_currently_Who`,
                    r.`AC_ID_partner`,
                    r.`AC_ID_with`,
                    r.`ONG_ID_currently`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_partner_AC_with_ONG_currently`,
                a.`AC_partner_AC_with_ONG_currently_Who`,
                a.`AC_partner_AC_with_ONG_currently_PositedAt`,
                a.`AC_partner_AC_with_ONG_currently_Confidence`,
                a.`AC_partner_AC_with_ONG_currently_Stance`
            FROM
                `ties`.`AC_partner_AC_with_ONG_currently_Fact` p
            JOIN (
                SELECT
                    `AC_partner_AC_with_ONG_currently_ID`,
                    `AC_partner_AC_with_ONG_currently_Who`,
                    max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
                    max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
                    max_by(`AC_partner_AC_with_ONG_currently_Confidence`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Confidence`,
                    max_by(`AC_partner_AC_with_ONG_currently_Stance`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Stance`
                FROM
                    `ties`.`AC_partner_AC_with_ONG_currently_Meta`
                WHERE
                    `AC_partner_AC_with_ONG_currently_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `AC_partner_AC_with_ONG_currently_ID`,
                    `AC_partner_AC_with_ONG_currently_Who`
            ) a
            ON
                a.`AC_partner_AC_with_ONG_currently_ID` = p.`AC_partner_AC_with_ONG_currently_ID`
            WHERE
                p.`AC_partner_AC_with_ONG_currently_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) r
    ) s
    WHERE
        s.`AC_partner_AC_with_ONG_currently_Stance` = COALESCE(@assertion, s.`AC_partner_AC_with_ONG_currently_Stance`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE(@assertion, '?') = '?'
    OR
        s.`AC_partner_AC_with_ONG_currently_ChangedAt` = s.`inEffect`
    )
) t
LEFT JOIN
    `knots`.`ONG_Ongoing` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
WHERE
    t.`shownAC_ID_partner` = 1
AND
    t.`shownAC_ID_with` = 1
AND
    t.`AC_partner_AC_with_ONG_currently_Who` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `ties`.`lAC_partner_AC_with_ONG_currently` AS
SELECT
    positors.`Who`,
    CAST(NULL AS decimal(7,3)) AS `Confidence`,
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Ongoing` AS `currently_ONG_Ongoing`,
    `kONG_currently`.`Metadata_ONG` AS `currently_Metadata_ONG`,
    t.`ONG_ID_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_partner_AC_with_ONG_currently_PositedAt`,
    t.`AC_partner_AC_with_ONG_currently_Who`,
    t.`AC_partner_AC_with_ONG_currently_Confidence`,
    t.`AC_partner_AC_with_ONG_currently_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`AC_partner_AC_with_ONG_currently_Who`, s.`AC_ID_partner`
            ORDER BY
                s.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_Confidence` DESC,
                s.`AC_partner_AC_with_ONG_currently_ID` DESC
        ) AS `shownAC_ID_partner`,
        row_number() OVER (
            PARTITION BY s.`AC_partner_AC_with_ONG_currently_Who`, s.`AC_ID_with`
            ORDER BY
                s.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_Confidence` DESC,
                s.`AC_partner_AC_with_ONG_currently_ID` DESC
        ) AS `shownAC_ID_with`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`AC_partner_AC_with_ONG_currently_Stance` <> '?', r.`AC_partner_AC_with_ONG_currently_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`AC_partner_AC_with_ONG_currently_Who`,
                    r.`AC_ID_partner`,
                    r.`AC_ID_with`,
                    r.`ONG_ID_currently`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_partner_AC_with_ONG_currently`,
                a.`AC_partner_AC_with_ONG_currently_Who`,
                a.`AC_partner_AC_with_ONG_currently_PositedAt`,
                a.`AC_partner_AC_with_ONG_currently_Confidence`,
                a.`AC_partner_AC_with_ONG_currently_Stance`
            FROM
                `ties`.`AC_partner_AC_with_ONG_currently_Fact` p
            JOIN (
                SELECT
                    `AC_partner_AC_with_ONG_currently_ID`,
                    `AC_partner_AC_with_ONG_currently_Who`,
                    max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
                    max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
                    max_by(`AC_partner_AC_with_ONG_currently_Confidence`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Confidence`,
                    max_by(`AC_partner_AC_with_ONG_currently_Stance`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Stance`
                FROM
                    `ties`.`AC_partner_AC_with_ONG_currently_Meta`
                GROUP BY
                    `AC_partner_AC_with_ONG_currently_ID`,
                    `AC_partner_AC_with_ONG_currently_Who`
            ) a
            ON
                a.`AC_partner_AC_with_ONG_currently_ID` = p.`AC_partner_AC_with_ONG_currently_ID`
        ) r
    ) s
    WHERE
        s.`AC_partner_AC_with_ONG_currently_Stance` = COALESCE('+', s.`AC_partner_AC_with_ONG_currently_Stance`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`AC_partner_AC_with_ONG_currently_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Who` positors
ON
    positors.`Who` = t.`AC_partner_AC_with_ONG_currently_Who`
LEFT JOIN
    `knots`.`ONG_Ongoing` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
WHERE
    t.`shownAC_ID_partner` = 1
AND
    t.`shownAC_ID_with` = 1
;
CREATE OR REPLACE VIEW `ties`.`pAC_partner_AC_with_ONG_currently` AS
SELECT
    positors.`Who`,
    CAST(NULL AS decimal(7,3)) AS `Confidence`,
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Ongoing` AS `currently_ONG_Ongoing`,
    `kONG_currently`.`Metadata_ONG` AS `currently_Metadata_ONG`,
    t.`ONG_ID_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_partner_AC_with_ONG_currently_PositedAt`,
    t.`AC_partner_AC_with_ONG_currently_Who`,
    t.`AC_partner_AC_with_ONG_currently_Confidence`,
    t.`AC_partner_AC_with_ONG_currently_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`AC_partner_AC_with_ONG_currently_Who`, s.`AC_ID_partner`
            ORDER BY
                s.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_Confidence` DESC,
                s.`AC_partner_AC_with_ONG_currently_ID` DESC
        ) AS `shownAC_ID_partner`,
        row_number() OVER (
            PARTITION BY s.`AC_partner_AC_with_ONG_currently_Who`, s.`AC_ID_with`
            ORDER BY
                s.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_Confidence` DESC,
                s.`AC_partner_AC_with_ONG_currently_ID` DESC
        ) AS `shownAC_ID_with`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`AC_partner_AC_with_ONG_currently_Stance` <> '?', r.`AC_partner_AC_with_ONG_currently_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`AC_partner_AC_with_ONG_currently_Who`,
                    r.`AC_ID_partner`,
                    r.`AC_ID_with`,
                    r.`ONG_ID_currently`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_partner_AC_with_ONG_currently`,
                a.`AC_partner_AC_with_ONG_currently_Who`,
                a.`AC_partner_AC_with_ONG_currently_PositedAt`,
                a.`AC_partner_AC_with_ONG_currently_Confidence`,
                a.`AC_partner_AC_with_ONG_currently_Stance`
            FROM
                `ties`.`AC_partner_AC_with_ONG_currently_Fact` p
            JOIN (
                SELECT
                    `AC_partner_AC_with_ONG_currently_ID`,
                    `AC_partner_AC_with_ONG_currently_Who`,
                    max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
                    max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
                    max_by(`AC_partner_AC_with_ONG_currently_Confidence`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Confidence`,
                    max_by(`AC_partner_AC_with_ONG_currently_Stance`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Stance`
                FROM
                    `ties`.`AC_partner_AC_with_ONG_currently_Meta`
                GROUP BY
                    `AC_partner_AC_with_ONG_currently_ID`,
                    `AC_partner_AC_with_ONG_currently_Who`
            ) a
            ON
                a.`AC_partner_AC_with_ONG_currently_ID` = p.`AC_partner_AC_with_ONG_currently_ID`
            WHERE
                p.`AC_partner_AC_with_ONG_currently_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) r
    ) s
    WHERE
        s.`AC_partner_AC_with_ONG_currently_Stance` = COALESCE('+', s.`AC_partner_AC_with_ONG_currently_Stance`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`AC_partner_AC_with_ONG_currently_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Who` positors
ON
    positors.`Who` = t.`AC_partner_AC_with_ONG_currently_Who`
LEFT JOIN
    `knots`.`ONG_Ongoing` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
WHERE
    t.`shownAC_ID_partner` = 1
AND
    t.`shownAC_ID_with` = 1
;
CREATE OR REPLACE VIEW `ties`.`nAC_partner_AC_with_ONG_currently` AS
SELECT
    positors.`Who`,
    CAST(NULL AS decimal(7,3)) AS `Confidence`,
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Ongoing` AS `currently_ONG_Ongoing`,
    `kONG_currently`.`Metadata_ONG` AS `currently_Metadata_ONG`,
    t.`ONG_ID_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_partner_AC_with_ONG_currently_PositedAt`,
    t.`AC_partner_AC_with_ONG_currently_Who`,
    t.`AC_partner_AC_with_ONG_currently_Confidence`,
    t.`AC_partner_AC_with_ONG_currently_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`AC_partner_AC_with_ONG_currently_Who`, s.`AC_ID_partner`
            ORDER BY
                s.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_Confidence` DESC,
                s.`AC_partner_AC_with_ONG_currently_ID` DESC
        ) AS `shownAC_ID_partner`,
        row_number() OVER (
            PARTITION BY s.`AC_partner_AC_with_ONG_currently_Who`, s.`AC_ID_with`
            ORDER BY
                s.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_Confidence` DESC,
                s.`AC_partner_AC_with_ONG_currently_ID` DESC
        ) AS `shownAC_ID_with`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`AC_partner_AC_with_ONG_currently_Stance` <> '?', r.`AC_partner_AC_with_ONG_currently_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`AC_partner_AC_with_ONG_currently_Who`,
                    r.`AC_ID_partner`,
                    r.`AC_ID_with`,
                    r.`ONG_ID_currently`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_partner_AC_with_ONG_currently`,
                a.`AC_partner_AC_with_ONG_currently_Who`,
                a.`AC_partner_AC_with_ONG_currently_PositedAt`,
                a.`AC_partner_AC_with_ONG_currently_Confidence`,
                a.`AC_partner_AC_with_ONG_currently_Stance`
            FROM
                `ties`.`AC_partner_AC_with_ONG_currently_Fact` p
            JOIN (
                SELECT
                    `AC_partner_AC_with_ONG_currently_ID`,
                    `AC_partner_AC_with_ONG_currently_Who`,
                    max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
                    max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
                    max_by(`AC_partner_AC_with_ONG_currently_Confidence`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Confidence`,
                    max_by(`AC_partner_AC_with_ONG_currently_Stance`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Stance`
                FROM
                    `ties`.`AC_partner_AC_with_ONG_currently_Meta`
                GROUP BY
                    `AC_partner_AC_with_ONG_currently_ID`,
                    `AC_partner_AC_with_ONG_currently_Who`
            ) a
            ON
                a.`AC_partner_AC_with_ONG_currently_ID` = p.`AC_partner_AC_with_ONG_currently_ID`
            WHERE
                p.`AC_partner_AC_with_ONG_currently_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        ) r
    ) s
    WHERE
        s.`AC_partner_AC_with_ONG_currently_Stance` = COALESCE('+', s.`AC_partner_AC_with_ONG_currently_Stance`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`AC_partner_AC_with_ONG_currently_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Who` positors
ON
    positors.`Who` = t.`AC_partner_AC_with_ONG_currently_Who`
LEFT JOIN
    `knots`.`ONG_Ongoing` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
WHERE
    t.`shownAC_ID_partner` = 1
AND
    t.`shownAC_ID_with` = 1
;
-- the difference perspective: each changing time in the interval, with the posits in effect then as they are known now,
-- for each positor: the posit shown at each changing time is joined with the changing time until which it holds, when the
-- next changing time with an assertion that is not a retraction is
CREATE OR REPLACE VIEW `ties`.`dAC_partner_AC_with_ONG_currently` AS
SELECT
    d.`Who`,
    d.`inspectedTimepoint`,
    d.`Metadata_AC_partner_AC_with_ONG_currently`,
    d.`AC_ID_partner`,
    d.`AC_ID_with`,
    d.`currently_ONG_Ongoing`,
    d.`currently_Metadata_ONG`,
    d.`ONG_ID_currently`,
    d.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    d.`AC_partner_AC_with_ONG_currently_PositedAt`,
    d.`AC_partner_AC_with_ONG_currently_Who`,
    d.`AC_partner_AC_with_ONG_currently_Confidence`,
    d.`AC_partner_AC_with_ONG_currently_Stance`
FROM (
SELECT
    positors.`Who`,
    tp.`inspectedTimepoint`,
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Ongoing` AS `currently_ONG_Ongoing`,
    `kONG_currently`.`Metadata_ONG` AS `currently_Metadata_ONG`,
    t.`ONG_ID_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_partner_AC_with_ONG_currently_PositedAt`,
    t.`AC_partner_AC_with_ONG_currently_Who`,
    t.`AC_partner_AC_with_ONG_currently_Confidence`,
    t.`AC_partner_AC_with_ONG_currently_Stance`,
    -- a tie without identifiers is one to one: of the posits shown at the time, the latest for each of its anchors
    row_number() OVER (
        PARTITION BY tp.`positor`, tp.`inspectedTimepoint`, t.`AC_ID_partner`
        ORDER BY
            t.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
            t.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
            t.`AC_partner_AC_with_ONG_currently_Confidence` DESC,
            t.`AC_partner_AC_with_ONG_currently_ID` DESC
    ) AS `shownAC_ID_partner`,
    row_number() OVER (
        PARTITION BY tp.`positor`, tp.`inspectedTimepoint`, t.`AC_ID_with`
        ORDER BY
            t.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
            t.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
            t.`AC_partner_AC_with_ONG_currently_Confidence` DESC,
            t.`AC_partner_AC_with_ONG_currently_ID` DESC
    ) AS `shownAC_ID_with`
FROM
    `dw`.`_Who` positors
JOIN (
    SELECT DISTINCT
        `AC_partner_AC_with_ONG_currently_Who` AS `positor`,
        CAST(`AC_partner_AC_with_ONG_currently_ChangedAt` AS datetime) AS `inspectedTimepoint`
    FROM
        `ties`.`AC_partner_AC_with_ONG_currently`
    WHERE
        `AC_partner_AC_with_ONG_currently_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
) tp
ON
    tp.`positor` = positors.`Who`
JOIN (
    SELECT
        y.*,
        lead(y.`AC_partner_AC_with_ONG_currently_ChangedAt`) OVER (
            PARTITION BY
                y.`AC_partner_AC_with_ONG_currently_Who`,
                y.`AC_ID_partner`,
                y.`AC_ID_with`,
                y.`ONG_ID_currently`
            ORDER BY y.`AC_partner_AC_with_ONG_currently_ChangedAt`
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
                    PARTITION BY
                        r.`AC_partner_AC_with_ONG_currently_Who`,
                        r.`AC_ID_partner`,
                        r.`AC_ID_with`,
                        r.`ONG_ID_currently`,
                        r.`AC_partner_AC_with_ONG_currently_ChangedAt`
                    ORDER BY
                        IF(r.`AC_partner_AC_with_ONG_currently_Stance` = '+', 0, 1),
                        r.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                        r.`AC_partner_AC_with_ONG_currently_Confidence` DESC,
                        r.`AC_partner_AC_with_ONG_currently_ID` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.*,
                    a.`Metadata_AC_partner_AC_with_ONG_currently`,
                    a.`AC_partner_AC_with_ONG_currently_Who`,
                    a.`AC_partner_AC_with_ONG_currently_PositedAt`,
                    a.`AC_partner_AC_with_ONG_currently_Confidence`,
                    a.`AC_partner_AC_with_ONG_currently_Stance`
                FROM
                    `ties`.`AC_partner_AC_with_ONG_currently_Fact` p
                JOIN (
                    SELECT
                        `AC_partner_AC_with_ONG_currently_ID`,
                        `AC_partner_AC_with_ONG_currently_Who`,
                        max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
                        max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
                        max_by(`AC_partner_AC_with_ONG_currently_Confidence`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Confidence`,
                        max_by(`AC_partner_AC_with_ONG_currently_Stance`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Stance`
                    FROM
                        `ties`.`AC_partner_AC_with_ONG_currently_Meta`
                    GROUP BY
                        `AC_partner_AC_with_ONG_currently_ID`,
                        `AC_partner_AC_with_ONG_currently_Who`
                ) a
                ON
                    a.`AC_partner_AC_with_ONG_currently_ID` = p.`AC_partner_AC_with_ONG_currently_ID`
            ) r
            WHERE
                r.`AC_partner_AC_with_ONG_currently_Stance` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) t
ON
    t.`AC_partner_AC_with_ONG_currently_Who` = tp.`positor`
AND
    t.`AC_partner_AC_with_ONG_currently_Stance` = '+'
AND
    t.`AC_partner_AC_with_ONG_currently_ChangedAt` <= CAST(tp.`inspectedTimepoint` AS datetime)
AND (
    t.`until` IS NULL
OR
    t.`until` > CAST(tp.`inspectedTimepoint` AS datetime)
)
LEFT JOIN
    `knots`.`ONG_Ongoing` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
) d
WHERE
    d.`shownAC_ID_partner` = 1
AND
    d.`shownAC_ID_with` = 1
;
CREATE OR REPLACE VIEW `ties`.`tAC_subset_PN_of` AS
SELECT
    t.`Metadata_AC_subset_PN_of`,
    t.`AC_ID_subset`,
    t.`PN_ID_of`,
    t.`AC_subset_PN_of_PositedAt`,
    t.`AC_subset_PN_of_Who`,
    t.`AC_subset_PN_of_Confidence`,
    t.`AC_subset_PN_of_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`AC_subset_PN_of_Who`, s.`AC_ID_subset`
            ORDER BY
                s.`AC_subset_PN_of_PositedAt` DESC,
                s.`AC_subset_PN_of_Confidence` DESC,
                s.`AC_subset_PN_of_ID` DESC
        ) AS `shownAC_ID_subset`,
        row_number() OVER (
            PARTITION BY s.`AC_subset_PN_of_Who`, s.`PN_ID_of`
            ORDER BY
                s.`AC_subset_PN_of_PositedAt` DESC,
                s.`AC_subset_PN_of_Confidence` DESC,
                s.`AC_subset_PN_of_ID` DESC
        ) AS `shownPN_ID_of`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_subset_PN_of`,
                a.`AC_subset_PN_of_Who`,
                a.`AC_subset_PN_of_PositedAt`,
                a.`AC_subset_PN_of_Confidence`,
                a.`AC_subset_PN_of_Stance`
            FROM
                `ties`.`AC_subset_PN_of_Fact` p
            JOIN (
                SELECT
                    `AC_subset_PN_of_ID`,
                    `AC_subset_PN_of_Who`,
                    max(`AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_PositedAt`,
                    max_by(`Metadata_AC_subset_PN_of`, `AC_subset_PN_of_PositedAt`) AS `Metadata_AC_subset_PN_of`,
                    max_by(`AC_subset_PN_of_Confidence`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Confidence`,
                    max_by(`AC_subset_PN_of_Stance`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Stance`
                FROM
                    `ties`.`AC_subset_PN_of_Meta`
                WHERE
                    `AC_subset_PN_of_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `AC_subset_PN_of_ID`,
                    `AC_subset_PN_of_Who`
            ) a
            ON
                a.`AC_subset_PN_of_ID` = p.`AC_subset_PN_of_ID`
        ) r
    ) s
    WHERE
        s.`AC_subset_PN_of_Stance` = COALESCE(@assertion, s.`AC_subset_PN_of_Stance`)
) t
WHERE
    t.`shownAC_ID_subset` = 1
AND
    t.`shownPN_ID_of` = 1
AND
    t.`AC_subset_PN_of_Who` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `ties`.`lAC_subset_PN_of` AS
SELECT
    positors.`Who`,
    CAST(NULL AS decimal(7,3)) AS `Confidence`,
    t.`Metadata_AC_subset_PN_of`,
    t.`AC_ID_subset`,
    t.`PN_ID_of`,
    t.`AC_subset_PN_of_PositedAt`,
    t.`AC_subset_PN_of_Who`,
    t.`AC_subset_PN_of_Confidence`,
    t.`AC_subset_PN_of_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`AC_subset_PN_of_Who`, s.`AC_ID_subset`
            ORDER BY
                s.`AC_subset_PN_of_PositedAt` DESC,
                s.`AC_subset_PN_of_Confidence` DESC,
                s.`AC_subset_PN_of_ID` DESC
        ) AS `shownAC_ID_subset`,
        row_number() OVER (
            PARTITION BY s.`AC_subset_PN_of_Who`, s.`PN_ID_of`
            ORDER BY
                s.`AC_subset_PN_of_PositedAt` DESC,
                s.`AC_subset_PN_of_Confidence` DESC,
                s.`AC_subset_PN_of_ID` DESC
        ) AS `shownPN_ID_of`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_subset_PN_of`,
                a.`AC_subset_PN_of_Who`,
                a.`AC_subset_PN_of_PositedAt`,
                a.`AC_subset_PN_of_Confidence`,
                a.`AC_subset_PN_of_Stance`
            FROM
                `ties`.`AC_subset_PN_of_Fact` p
            JOIN (
                SELECT
                    `AC_subset_PN_of_ID`,
                    `AC_subset_PN_of_Who`,
                    max(`AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_PositedAt`,
                    max_by(`Metadata_AC_subset_PN_of`, `AC_subset_PN_of_PositedAt`) AS `Metadata_AC_subset_PN_of`,
                    max_by(`AC_subset_PN_of_Confidence`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Confidence`,
                    max_by(`AC_subset_PN_of_Stance`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Stance`
                FROM
                    `ties`.`AC_subset_PN_of_Meta`
                GROUP BY
                    `AC_subset_PN_of_ID`,
                    `AC_subset_PN_of_Who`
            ) a
            ON
                a.`AC_subset_PN_of_ID` = p.`AC_subset_PN_of_ID`
        ) r
    ) s
    WHERE
        s.`AC_subset_PN_of_Stance` = COALESCE('+', s.`AC_subset_PN_of_Stance`)
) t
JOIN
    `dw`.`_Who` positors
ON
    positors.`Who` = t.`AC_subset_PN_of_Who`
WHERE
    t.`shownAC_ID_subset` = 1
AND
    t.`shownPN_ID_of` = 1
;
CREATE OR REPLACE VIEW `ties`.`pAC_subset_PN_of` AS
SELECT
    positors.`Who`,
    CAST(NULL AS decimal(7,3)) AS `Confidence`,
    t.`Metadata_AC_subset_PN_of`,
    t.`AC_ID_subset`,
    t.`PN_ID_of`,
    t.`AC_subset_PN_of_PositedAt`,
    t.`AC_subset_PN_of_Who`,
    t.`AC_subset_PN_of_Confidence`,
    t.`AC_subset_PN_of_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`AC_subset_PN_of_Who`, s.`AC_ID_subset`
            ORDER BY
                s.`AC_subset_PN_of_PositedAt` DESC,
                s.`AC_subset_PN_of_Confidence` DESC,
                s.`AC_subset_PN_of_ID` DESC
        ) AS `shownAC_ID_subset`,
        row_number() OVER (
            PARTITION BY s.`AC_subset_PN_of_Who`, s.`PN_ID_of`
            ORDER BY
                s.`AC_subset_PN_of_PositedAt` DESC,
                s.`AC_subset_PN_of_Confidence` DESC,
                s.`AC_subset_PN_of_ID` DESC
        ) AS `shownPN_ID_of`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_subset_PN_of`,
                a.`AC_subset_PN_of_Who`,
                a.`AC_subset_PN_of_PositedAt`,
                a.`AC_subset_PN_of_Confidence`,
                a.`AC_subset_PN_of_Stance`
            FROM
                `ties`.`AC_subset_PN_of_Fact` p
            JOIN (
                SELECT
                    `AC_subset_PN_of_ID`,
                    `AC_subset_PN_of_Who`,
                    max(`AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_PositedAt`,
                    max_by(`Metadata_AC_subset_PN_of`, `AC_subset_PN_of_PositedAt`) AS `Metadata_AC_subset_PN_of`,
                    max_by(`AC_subset_PN_of_Confidence`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Confidence`,
                    max_by(`AC_subset_PN_of_Stance`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Stance`
                FROM
                    `ties`.`AC_subset_PN_of_Meta`
                GROUP BY
                    `AC_subset_PN_of_ID`,
                    `AC_subset_PN_of_Who`
            ) a
            ON
                a.`AC_subset_PN_of_ID` = p.`AC_subset_PN_of_ID`
        ) r
    ) s
    WHERE
        s.`AC_subset_PN_of_Stance` = COALESCE('+', s.`AC_subset_PN_of_Stance`)
) t
JOIN
    `dw`.`_Who` positors
ON
    positors.`Who` = t.`AC_subset_PN_of_Who`
WHERE
    t.`shownAC_ID_subset` = 1
AND
    t.`shownPN_ID_of` = 1
;
CREATE OR REPLACE VIEW `ties`.`nAC_subset_PN_of` AS
SELECT
    positors.`Who`,
    CAST(NULL AS decimal(7,3)) AS `Confidence`,
    t.`Metadata_AC_subset_PN_of`,
    t.`AC_ID_subset`,
    t.`PN_ID_of`,
    t.`AC_subset_PN_of_PositedAt`,
    t.`AC_subset_PN_of_Who`,
    t.`AC_subset_PN_of_Confidence`,
    t.`AC_subset_PN_of_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`AC_subset_PN_of_Who`, s.`AC_ID_subset`
            ORDER BY
                s.`AC_subset_PN_of_PositedAt` DESC,
                s.`AC_subset_PN_of_Confidence` DESC,
                s.`AC_subset_PN_of_ID` DESC
        ) AS `shownAC_ID_subset`,
        row_number() OVER (
            PARTITION BY s.`AC_subset_PN_of_Who`, s.`PN_ID_of`
            ORDER BY
                s.`AC_subset_PN_of_PositedAt` DESC,
                s.`AC_subset_PN_of_Confidence` DESC,
                s.`AC_subset_PN_of_ID` DESC
        ) AS `shownPN_ID_of`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_subset_PN_of`,
                a.`AC_subset_PN_of_Who`,
                a.`AC_subset_PN_of_PositedAt`,
                a.`AC_subset_PN_of_Confidence`,
                a.`AC_subset_PN_of_Stance`
            FROM
                `ties`.`AC_subset_PN_of_Fact` p
            JOIN (
                SELECT
                    `AC_subset_PN_of_ID`,
                    `AC_subset_PN_of_Who`,
                    max(`AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_PositedAt`,
                    max_by(`Metadata_AC_subset_PN_of`, `AC_subset_PN_of_PositedAt`) AS `Metadata_AC_subset_PN_of`,
                    max_by(`AC_subset_PN_of_Confidence`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Confidence`,
                    max_by(`AC_subset_PN_of_Stance`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Stance`
                FROM
                    `ties`.`AC_subset_PN_of_Meta`
                GROUP BY
                    `AC_subset_PN_of_ID`,
                    `AC_subset_PN_of_Who`
            ) a
            ON
                a.`AC_subset_PN_of_ID` = p.`AC_subset_PN_of_ID`
        ) r
    ) s
    WHERE
        s.`AC_subset_PN_of_Stance` = COALESCE('+', s.`AC_subset_PN_of_Stance`)
) t
JOIN
    `dw`.`_Who` positors
ON
    positors.`Who` = t.`AC_subset_PN_of_Who`
WHERE
    t.`shownAC_ID_subset` = 1
AND
    t.`shownPN_ID_of` = 1
;
CREATE OR REPLACE VIEW `ties`.`tEV_in_AC_wasCast` AS
SELECT
    t.`Metadata_EV_in_AC_wasCast`,
    t.`EV_ID_in`,
    t.`AC_ID_wasCast`,
    t.`EV_in_AC_wasCast_PositedAt`,
    t.`EV_in_AC_wasCast_Who`,
    t.`EV_in_AC_wasCast_Confidence`,
    t.`EV_in_AC_wasCast_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`EV_in_AC_wasCast_Who`,
                s.`EV_ID_in`,
                s.`AC_ID_wasCast`
            ORDER BY
                s.`EV_in_AC_wasCast_PositedAt` DESC,
                s.`EV_in_AC_wasCast_Confidence` DESC,
                s.`EV_in_AC_wasCast_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_EV_in_AC_wasCast`,
                a.`EV_in_AC_wasCast_Who`,
                a.`EV_in_AC_wasCast_PositedAt`,
                a.`EV_in_AC_wasCast_Confidence`,
                a.`EV_in_AC_wasCast_Stance`
            FROM
                `ties`.`EV_in_AC_wasCast_Fact` p
            JOIN (
                SELECT
                    `EV_in_AC_wasCast_ID`,
                    `EV_in_AC_wasCast_Who`,
                    max(`EV_in_AC_wasCast_PositedAt`) AS `EV_in_AC_wasCast_PositedAt`,
                    max_by(`Metadata_EV_in_AC_wasCast`, `EV_in_AC_wasCast_PositedAt`) AS `Metadata_EV_in_AC_wasCast`,
                    max_by(`EV_in_AC_wasCast_Confidence`, `EV_in_AC_wasCast_PositedAt`) AS `EV_in_AC_wasCast_Confidence`,
                    max_by(`EV_in_AC_wasCast_Stance`, `EV_in_AC_wasCast_PositedAt`) AS `EV_in_AC_wasCast_Stance`
                FROM
                    `ties`.`EV_in_AC_wasCast_Meta`
                WHERE
                    `EV_in_AC_wasCast_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `EV_in_AC_wasCast_ID`,
                    `EV_in_AC_wasCast_Who`
            ) a
            ON
                a.`EV_in_AC_wasCast_ID` = p.`EV_in_AC_wasCast_ID`
        ) r
    ) s
    WHERE
        s.`EV_in_AC_wasCast_Stance` = COALESCE(@assertion, s.`EV_in_AC_wasCast_Stance`)
) t
WHERE
    t.`shown` = 1
AND
    t.`EV_in_AC_wasCast_Who` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `ties`.`lEV_in_AC_wasCast` AS
SELECT
    positors.`Who`,
    CAST(NULL AS decimal(7,3)) AS `Confidence`,
    t.`Metadata_EV_in_AC_wasCast`,
    t.`EV_ID_in`,
    t.`AC_ID_wasCast`,
    t.`EV_in_AC_wasCast_PositedAt`,
    t.`EV_in_AC_wasCast_Who`,
    t.`EV_in_AC_wasCast_Confidence`,
    t.`EV_in_AC_wasCast_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`EV_in_AC_wasCast_Who`,
                s.`EV_ID_in`,
                s.`AC_ID_wasCast`
            ORDER BY
                s.`EV_in_AC_wasCast_PositedAt` DESC,
                s.`EV_in_AC_wasCast_Confidence` DESC,
                s.`EV_in_AC_wasCast_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_EV_in_AC_wasCast`,
                a.`EV_in_AC_wasCast_Who`,
                a.`EV_in_AC_wasCast_PositedAt`,
                a.`EV_in_AC_wasCast_Confidence`,
                a.`EV_in_AC_wasCast_Stance`
            FROM
                `ties`.`EV_in_AC_wasCast_Fact` p
            JOIN (
                SELECT
                    `EV_in_AC_wasCast_ID`,
                    `EV_in_AC_wasCast_Who`,
                    max(`EV_in_AC_wasCast_PositedAt`) AS `EV_in_AC_wasCast_PositedAt`,
                    max_by(`Metadata_EV_in_AC_wasCast`, `EV_in_AC_wasCast_PositedAt`) AS `Metadata_EV_in_AC_wasCast`,
                    max_by(`EV_in_AC_wasCast_Confidence`, `EV_in_AC_wasCast_PositedAt`) AS `EV_in_AC_wasCast_Confidence`,
                    max_by(`EV_in_AC_wasCast_Stance`, `EV_in_AC_wasCast_PositedAt`) AS `EV_in_AC_wasCast_Stance`
                FROM
                    `ties`.`EV_in_AC_wasCast_Meta`
                GROUP BY
                    `EV_in_AC_wasCast_ID`,
                    `EV_in_AC_wasCast_Who`
            ) a
            ON
                a.`EV_in_AC_wasCast_ID` = p.`EV_in_AC_wasCast_ID`
        ) r
    ) s
    WHERE
        s.`EV_in_AC_wasCast_Stance` = COALESCE('+', s.`EV_in_AC_wasCast_Stance`)
) t
JOIN
    `dw`.`_Who` positors
ON
    positors.`Who` = t.`EV_in_AC_wasCast_Who`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`pEV_in_AC_wasCast` AS
SELECT
    positors.`Who`,
    CAST(NULL AS decimal(7,3)) AS `Confidence`,
    t.`Metadata_EV_in_AC_wasCast`,
    t.`EV_ID_in`,
    t.`AC_ID_wasCast`,
    t.`EV_in_AC_wasCast_PositedAt`,
    t.`EV_in_AC_wasCast_Who`,
    t.`EV_in_AC_wasCast_Confidence`,
    t.`EV_in_AC_wasCast_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`EV_in_AC_wasCast_Who`,
                s.`EV_ID_in`,
                s.`AC_ID_wasCast`
            ORDER BY
                s.`EV_in_AC_wasCast_PositedAt` DESC,
                s.`EV_in_AC_wasCast_Confidence` DESC,
                s.`EV_in_AC_wasCast_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_EV_in_AC_wasCast`,
                a.`EV_in_AC_wasCast_Who`,
                a.`EV_in_AC_wasCast_PositedAt`,
                a.`EV_in_AC_wasCast_Confidence`,
                a.`EV_in_AC_wasCast_Stance`
            FROM
                `ties`.`EV_in_AC_wasCast_Fact` p
            JOIN (
                SELECT
                    `EV_in_AC_wasCast_ID`,
                    `EV_in_AC_wasCast_Who`,
                    max(`EV_in_AC_wasCast_PositedAt`) AS `EV_in_AC_wasCast_PositedAt`,
                    max_by(`Metadata_EV_in_AC_wasCast`, `EV_in_AC_wasCast_PositedAt`) AS `Metadata_EV_in_AC_wasCast`,
                    max_by(`EV_in_AC_wasCast_Confidence`, `EV_in_AC_wasCast_PositedAt`) AS `EV_in_AC_wasCast_Confidence`,
                    max_by(`EV_in_AC_wasCast_Stance`, `EV_in_AC_wasCast_PositedAt`) AS `EV_in_AC_wasCast_Stance`
                FROM
                    `ties`.`EV_in_AC_wasCast_Meta`
                GROUP BY
                    `EV_in_AC_wasCast_ID`,
                    `EV_in_AC_wasCast_Who`
            ) a
            ON
                a.`EV_in_AC_wasCast_ID` = p.`EV_in_AC_wasCast_ID`
        ) r
    ) s
    WHERE
        s.`EV_in_AC_wasCast_Stance` = COALESCE('+', s.`EV_in_AC_wasCast_Stance`)
) t
JOIN
    `dw`.`_Who` positors
ON
    positors.`Who` = t.`EV_in_AC_wasCast_Who`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`nEV_in_AC_wasCast` AS
SELECT
    positors.`Who`,
    CAST(NULL AS decimal(7,3)) AS `Confidence`,
    t.`Metadata_EV_in_AC_wasCast`,
    t.`EV_ID_in`,
    t.`AC_ID_wasCast`,
    t.`EV_in_AC_wasCast_PositedAt`,
    t.`EV_in_AC_wasCast_Who`,
    t.`EV_in_AC_wasCast_Confidence`,
    t.`EV_in_AC_wasCast_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`EV_in_AC_wasCast_Who`,
                s.`EV_ID_in`,
                s.`AC_ID_wasCast`
            ORDER BY
                s.`EV_in_AC_wasCast_PositedAt` DESC,
                s.`EV_in_AC_wasCast_Confidence` DESC,
                s.`EV_in_AC_wasCast_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_EV_in_AC_wasCast`,
                a.`EV_in_AC_wasCast_Who`,
                a.`EV_in_AC_wasCast_PositedAt`,
                a.`EV_in_AC_wasCast_Confidence`,
                a.`EV_in_AC_wasCast_Stance`
            FROM
                `ties`.`EV_in_AC_wasCast_Fact` p
            JOIN (
                SELECT
                    `EV_in_AC_wasCast_ID`,
                    `EV_in_AC_wasCast_Who`,
                    max(`EV_in_AC_wasCast_PositedAt`) AS `EV_in_AC_wasCast_PositedAt`,
                    max_by(`Metadata_EV_in_AC_wasCast`, `EV_in_AC_wasCast_PositedAt`) AS `Metadata_EV_in_AC_wasCast`,
                    max_by(`EV_in_AC_wasCast_Confidence`, `EV_in_AC_wasCast_PositedAt`) AS `EV_in_AC_wasCast_Confidence`,
                    max_by(`EV_in_AC_wasCast_Stance`, `EV_in_AC_wasCast_PositedAt`) AS `EV_in_AC_wasCast_Stance`
                FROM
                    `ties`.`EV_in_AC_wasCast_Meta`
                GROUP BY
                    `EV_in_AC_wasCast_ID`,
                    `EV_in_AC_wasCast_Who`
            ) a
            ON
                a.`EV_in_AC_wasCast_ID` = p.`EV_in_AC_wasCast_ID`
        ) r
    ) s
    WHERE
        s.`EV_in_AC_wasCast_Stance` = COALESCE('+', s.`EV_in_AC_wasCast_Stance`)
) t
JOIN
    `dw`.`_Who` positors
ON
    positors.`Who` = t.`EV_in_AC_wasCast_Who`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`tAC_part_PR_in_RAT_got` AS
SELECT
    t.`Metadata_AC_part_PR_in_RAT_got`,
    t.`AC_ID_part`,
    t.`PR_ID_in`,
    `kRAT_got`.`RAT_Checksum` AS `got_RAT_Checksum`,
    `kRAT_got`.`RAT_Rating` AS `got_RAT_Rating`,
    `kRAT_got`.`Metadata_RAT` AS `got_Metadata_RAT`,
    t.`RAT_ID_got`,
    t.`AC_part_PR_in_RAT_got_ChangedAt`,
    t.`AC_part_PR_in_RAT_got_PositedAt`,
    t.`AC_part_PR_in_RAT_got_Who`,
    t.`AC_part_PR_in_RAT_got_Confidence`,
    t.`AC_part_PR_in_RAT_got_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`AC_part_PR_in_RAT_got_Who`,
                s.`AC_ID_part`,
                s.`PR_ID_in`
            ORDER BY
                s.`AC_part_PR_in_RAT_got_ChangedAt` DESC,
                s.`AC_part_PR_in_RAT_got_PositedAt` DESC,
                s.`AC_part_PR_in_RAT_got_Confidence` DESC,
                s.`AC_part_PR_in_RAT_got_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`AC_part_PR_in_RAT_got_Stance` <> '?', r.`AC_part_PR_in_RAT_got_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`AC_part_PR_in_RAT_got_Who`,
                    r.`AC_ID_part`,
                    r.`PR_ID_in`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_part_PR_in_RAT_got`,
                a.`AC_part_PR_in_RAT_got_Who`,
                a.`AC_part_PR_in_RAT_got_PositedAt`,
                a.`AC_part_PR_in_RAT_got_Confidence`,
                a.`AC_part_PR_in_RAT_got_Stance`
            FROM
                `ties`.`AC_part_PR_in_RAT_got_Fact` p
            JOIN (
                SELECT
                    `AC_part_PR_in_RAT_got_ID`,
                    `AC_part_PR_in_RAT_got_Who`,
                    max(`AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_PositedAt`,
                    max_by(`Metadata_AC_part_PR_in_RAT_got`, `AC_part_PR_in_RAT_got_PositedAt`) AS `Metadata_AC_part_PR_in_RAT_got`,
                    max_by(`AC_part_PR_in_RAT_got_Confidence`, `AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_Confidence`,
                    max_by(`AC_part_PR_in_RAT_got_Stance`, `AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_Stance`
                FROM
                    `ties`.`AC_part_PR_in_RAT_got_Meta`
                WHERE
                    `AC_part_PR_in_RAT_got_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `AC_part_PR_in_RAT_got_ID`,
                    `AC_part_PR_in_RAT_got_Who`
            ) a
            ON
                a.`AC_part_PR_in_RAT_got_ID` = p.`AC_part_PR_in_RAT_got_ID`
            WHERE
                p.`AC_part_PR_in_RAT_got_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) r
    ) s
    WHERE
        s.`AC_part_PR_in_RAT_got_Stance` = COALESCE(@assertion, s.`AC_part_PR_in_RAT_got_Stance`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE(@assertion, '?') = '?'
    OR
        s.`AC_part_PR_in_RAT_got_ChangedAt` = s.`inEffect`
    )
) t
LEFT JOIN
    `knots`.`RAT_Rating` `kRAT_got`
ON
    `kRAT_got`.`RAT_ID` = t.`RAT_ID_got`
WHERE
    t.`shown` = 1
AND
    t.`AC_part_PR_in_RAT_got_Who` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `ties`.`lAC_part_PR_in_RAT_got` AS
SELECT
    positors.`Who`,
    CAST(NULL AS decimal(7,3)) AS `Confidence`,
    t.`Metadata_AC_part_PR_in_RAT_got`,
    t.`AC_ID_part`,
    t.`PR_ID_in`,
    `kRAT_got`.`RAT_Checksum` AS `got_RAT_Checksum`,
    `kRAT_got`.`RAT_Rating` AS `got_RAT_Rating`,
    `kRAT_got`.`Metadata_RAT` AS `got_Metadata_RAT`,
    t.`RAT_ID_got`,
    t.`AC_part_PR_in_RAT_got_ChangedAt`,
    t.`AC_part_PR_in_RAT_got_PositedAt`,
    t.`AC_part_PR_in_RAT_got_Who`,
    t.`AC_part_PR_in_RAT_got_Confidence`,
    t.`AC_part_PR_in_RAT_got_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`AC_part_PR_in_RAT_got_Who`,
                s.`AC_ID_part`,
                s.`PR_ID_in`
            ORDER BY
                s.`AC_part_PR_in_RAT_got_ChangedAt` DESC,
                s.`AC_part_PR_in_RAT_got_PositedAt` DESC,
                s.`AC_part_PR_in_RAT_got_Confidence` DESC,
                s.`AC_part_PR_in_RAT_got_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`AC_part_PR_in_RAT_got_Stance` <> '?', r.`AC_part_PR_in_RAT_got_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`AC_part_PR_in_RAT_got_Who`,
                    r.`AC_ID_part`,
                    r.`PR_ID_in`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_part_PR_in_RAT_got`,
                a.`AC_part_PR_in_RAT_got_Who`,
                a.`AC_part_PR_in_RAT_got_PositedAt`,
                a.`AC_part_PR_in_RAT_got_Confidence`,
                a.`AC_part_PR_in_RAT_got_Stance`
            FROM
                `ties`.`AC_part_PR_in_RAT_got_Fact` p
            JOIN (
                SELECT
                    `AC_part_PR_in_RAT_got_ID`,
                    `AC_part_PR_in_RAT_got_Who`,
                    max(`AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_PositedAt`,
                    max_by(`Metadata_AC_part_PR_in_RAT_got`, `AC_part_PR_in_RAT_got_PositedAt`) AS `Metadata_AC_part_PR_in_RAT_got`,
                    max_by(`AC_part_PR_in_RAT_got_Confidence`, `AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_Confidence`,
                    max_by(`AC_part_PR_in_RAT_got_Stance`, `AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_Stance`
                FROM
                    `ties`.`AC_part_PR_in_RAT_got_Meta`
                GROUP BY
                    `AC_part_PR_in_RAT_got_ID`,
                    `AC_part_PR_in_RAT_got_Who`
            ) a
            ON
                a.`AC_part_PR_in_RAT_got_ID` = p.`AC_part_PR_in_RAT_got_ID`
        ) r
    ) s
    WHERE
        s.`AC_part_PR_in_RAT_got_Stance` = COALESCE('+', s.`AC_part_PR_in_RAT_got_Stance`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`AC_part_PR_in_RAT_got_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Who` positors
ON
    positors.`Who` = t.`AC_part_PR_in_RAT_got_Who`
LEFT JOIN
    `knots`.`RAT_Rating` `kRAT_got`
ON
    `kRAT_got`.`RAT_ID` = t.`RAT_ID_got`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`pAC_part_PR_in_RAT_got` AS
SELECT
    positors.`Who`,
    CAST(NULL AS decimal(7,3)) AS `Confidence`,
    t.`Metadata_AC_part_PR_in_RAT_got`,
    t.`AC_ID_part`,
    t.`PR_ID_in`,
    `kRAT_got`.`RAT_Checksum` AS `got_RAT_Checksum`,
    `kRAT_got`.`RAT_Rating` AS `got_RAT_Rating`,
    `kRAT_got`.`Metadata_RAT` AS `got_Metadata_RAT`,
    t.`RAT_ID_got`,
    t.`AC_part_PR_in_RAT_got_ChangedAt`,
    t.`AC_part_PR_in_RAT_got_PositedAt`,
    t.`AC_part_PR_in_RAT_got_Who`,
    t.`AC_part_PR_in_RAT_got_Confidence`,
    t.`AC_part_PR_in_RAT_got_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`AC_part_PR_in_RAT_got_Who`,
                s.`AC_ID_part`,
                s.`PR_ID_in`
            ORDER BY
                s.`AC_part_PR_in_RAT_got_ChangedAt` DESC,
                s.`AC_part_PR_in_RAT_got_PositedAt` DESC,
                s.`AC_part_PR_in_RAT_got_Confidence` DESC,
                s.`AC_part_PR_in_RAT_got_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`AC_part_PR_in_RAT_got_Stance` <> '?', r.`AC_part_PR_in_RAT_got_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`AC_part_PR_in_RAT_got_Who`,
                    r.`AC_ID_part`,
                    r.`PR_ID_in`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_part_PR_in_RAT_got`,
                a.`AC_part_PR_in_RAT_got_Who`,
                a.`AC_part_PR_in_RAT_got_PositedAt`,
                a.`AC_part_PR_in_RAT_got_Confidence`,
                a.`AC_part_PR_in_RAT_got_Stance`
            FROM
                `ties`.`AC_part_PR_in_RAT_got_Fact` p
            JOIN (
                SELECT
                    `AC_part_PR_in_RAT_got_ID`,
                    `AC_part_PR_in_RAT_got_Who`,
                    max(`AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_PositedAt`,
                    max_by(`Metadata_AC_part_PR_in_RAT_got`, `AC_part_PR_in_RAT_got_PositedAt`) AS `Metadata_AC_part_PR_in_RAT_got`,
                    max_by(`AC_part_PR_in_RAT_got_Confidence`, `AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_Confidence`,
                    max_by(`AC_part_PR_in_RAT_got_Stance`, `AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_Stance`
                FROM
                    `ties`.`AC_part_PR_in_RAT_got_Meta`
                GROUP BY
                    `AC_part_PR_in_RAT_got_ID`,
                    `AC_part_PR_in_RAT_got_Who`
            ) a
            ON
                a.`AC_part_PR_in_RAT_got_ID` = p.`AC_part_PR_in_RAT_got_ID`
            WHERE
                p.`AC_part_PR_in_RAT_got_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) r
    ) s
    WHERE
        s.`AC_part_PR_in_RAT_got_Stance` = COALESCE('+', s.`AC_part_PR_in_RAT_got_Stance`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`AC_part_PR_in_RAT_got_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Who` positors
ON
    positors.`Who` = t.`AC_part_PR_in_RAT_got_Who`
LEFT JOIN
    `knots`.`RAT_Rating` `kRAT_got`
ON
    `kRAT_got`.`RAT_ID` = t.`RAT_ID_got`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`nAC_part_PR_in_RAT_got` AS
SELECT
    positors.`Who`,
    CAST(NULL AS decimal(7,3)) AS `Confidence`,
    t.`Metadata_AC_part_PR_in_RAT_got`,
    t.`AC_ID_part`,
    t.`PR_ID_in`,
    `kRAT_got`.`RAT_Checksum` AS `got_RAT_Checksum`,
    `kRAT_got`.`RAT_Rating` AS `got_RAT_Rating`,
    `kRAT_got`.`Metadata_RAT` AS `got_Metadata_RAT`,
    t.`RAT_ID_got`,
    t.`AC_part_PR_in_RAT_got_ChangedAt`,
    t.`AC_part_PR_in_RAT_got_PositedAt`,
    t.`AC_part_PR_in_RAT_got_Who`,
    t.`AC_part_PR_in_RAT_got_Confidence`,
    t.`AC_part_PR_in_RAT_got_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`AC_part_PR_in_RAT_got_Who`,
                s.`AC_ID_part`,
                s.`PR_ID_in`
            ORDER BY
                s.`AC_part_PR_in_RAT_got_ChangedAt` DESC,
                s.`AC_part_PR_in_RAT_got_PositedAt` DESC,
                s.`AC_part_PR_in_RAT_got_Confidence` DESC,
                s.`AC_part_PR_in_RAT_got_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`AC_part_PR_in_RAT_got_Stance` <> '?', r.`AC_part_PR_in_RAT_got_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`AC_part_PR_in_RAT_got_Who`,
                    r.`AC_ID_part`,
                    r.`PR_ID_in`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_part_PR_in_RAT_got`,
                a.`AC_part_PR_in_RAT_got_Who`,
                a.`AC_part_PR_in_RAT_got_PositedAt`,
                a.`AC_part_PR_in_RAT_got_Confidence`,
                a.`AC_part_PR_in_RAT_got_Stance`
            FROM
                `ties`.`AC_part_PR_in_RAT_got_Fact` p
            JOIN (
                SELECT
                    `AC_part_PR_in_RAT_got_ID`,
                    `AC_part_PR_in_RAT_got_Who`,
                    max(`AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_PositedAt`,
                    max_by(`Metadata_AC_part_PR_in_RAT_got`, `AC_part_PR_in_RAT_got_PositedAt`) AS `Metadata_AC_part_PR_in_RAT_got`,
                    max_by(`AC_part_PR_in_RAT_got_Confidence`, `AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_Confidence`,
                    max_by(`AC_part_PR_in_RAT_got_Stance`, `AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_Stance`
                FROM
                    `ties`.`AC_part_PR_in_RAT_got_Meta`
                GROUP BY
                    `AC_part_PR_in_RAT_got_ID`,
                    `AC_part_PR_in_RAT_got_Who`
            ) a
            ON
                a.`AC_part_PR_in_RAT_got_ID` = p.`AC_part_PR_in_RAT_got_ID`
            WHERE
                p.`AC_part_PR_in_RAT_got_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        ) r
    ) s
    WHERE
        s.`AC_part_PR_in_RAT_got_Stance` = COALESCE('+', s.`AC_part_PR_in_RAT_got_Stance`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`AC_part_PR_in_RAT_got_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Who` positors
ON
    positors.`Who` = t.`AC_part_PR_in_RAT_got_Who`
LEFT JOIN
    `knots`.`RAT_Rating` `kRAT_got`
ON
    `kRAT_got`.`RAT_ID` = t.`RAT_ID_got`
WHERE
    t.`shown` = 1
;
-- the difference perspective: each changing time in the interval, with the posits in effect then as they are known now,
-- for each positor: the posit shown at each changing time is joined with the changing time until which it holds, when the
-- next changing time with an assertion that is not a retraction is
CREATE OR REPLACE VIEW `ties`.`dAC_part_PR_in_RAT_got` AS
SELECT
    d.`Who`,
    d.`inspectedTimepoint`,
    d.`Metadata_AC_part_PR_in_RAT_got`,
    d.`AC_ID_part`,
    d.`PR_ID_in`,
    d.`got_RAT_Checksum`,
    d.`got_RAT_Rating`,
    d.`got_Metadata_RAT`,
    d.`RAT_ID_got`,
    d.`AC_part_PR_in_RAT_got_ChangedAt`,
    d.`AC_part_PR_in_RAT_got_PositedAt`,
    d.`AC_part_PR_in_RAT_got_Who`,
    d.`AC_part_PR_in_RAT_got_Confidence`,
    d.`AC_part_PR_in_RAT_got_Stance`
FROM (
SELECT
    positors.`Who`,
    tp.`inspectedTimepoint`,
    t.`Metadata_AC_part_PR_in_RAT_got`,
    t.`AC_ID_part`,
    t.`PR_ID_in`,
    `kRAT_got`.`RAT_Checksum` AS `got_RAT_Checksum`,
    `kRAT_got`.`RAT_Rating` AS `got_RAT_Rating`,
    `kRAT_got`.`Metadata_RAT` AS `got_Metadata_RAT`,
    t.`RAT_ID_got`,
    t.`AC_part_PR_in_RAT_got_ChangedAt`,
    t.`AC_part_PR_in_RAT_got_PositedAt`,
    t.`AC_part_PR_in_RAT_got_Who`,
    t.`AC_part_PR_in_RAT_got_Confidence`,
    t.`AC_part_PR_in_RAT_got_Stance`
FROM
    `dw`.`_Who` positors
JOIN (
    SELECT DISTINCT
        `AC_part_PR_in_RAT_got_Who` AS `positor`,
        CAST(`AC_part_PR_in_RAT_got_ChangedAt` AS datetime) AS `inspectedTimepoint`
    FROM
        `ties`.`AC_part_PR_in_RAT_got`
    WHERE
        `AC_part_PR_in_RAT_got_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
) tp
ON
    tp.`positor` = positors.`Who`
JOIN (
    SELECT
        y.*,
        lead(y.`AC_part_PR_in_RAT_got_ChangedAt`) OVER (
            PARTITION BY
                y.`AC_part_PR_in_RAT_got_Who`,
                y.`AC_ID_part`,
                y.`PR_ID_in`
            ORDER BY y.`AC_part_PR_in_RAT_got_ChangedAt`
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
                    PARTITION BY
                        r.`AC_part_PR_in_RAT_got_Who`,
                        r.`AC_ID_part`,
                        r.`PR_ID_in`,
                        r.`AC_part_PR_in_RAT_got_ChangedAt`
                    ORDER BY
                        IF(r.`AC_part_PR_in_RAT_got_Stance` = '+', 0, 1),
                        r.`AC_part_PR_in_RAT_got_PositedAt` DESC,
                        r.`AC_part_PR_in_RAT_got_Confidence` DESC,
                        r.`AC_part_PR_in_RAT_got_ID` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.*,
                    a.`Metadata_AC_part_PR_in_RAT_got`,
                    a.`AC_part_PR_in_RAT_got_Who`,
                    a.`AC_part_PR_in_RAT_got_PositedAt`,
                    a.`AC_part_PR_in_RAT_got_Confidence`,
                    a.`AC_part_PR_in_RAT_got_Stance`
                FROM
                    `ties`.`AC_part_PR_in_RAT_got_Fact` p
                JOIN (
                    SELECT
                        `AC_part_PR_in_RAT_got_ID`,
                        `AC_part_PR_in_RAT_got_Who`,
                        max(`AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_PositedAt`,
                        max_by(`Metadata_AC_part_PR_in_RAT_got`, `AC_part_PR_in_RAT_got_PositedAt`) AS `Metadata_AC_part_PR_in_RAT_got`,
                        max_by(`AC_part_PR_in_RAT_got_Confidence`, `AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_Confidence`,
                        max_by(`AC_part_PR_in_RAT_got_Stance`, `AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_Stance`
                    FROM
                        `ties`.`AC_part_PR_in_RAT_got_Meta`
                    GROUP BY
                        `AC_part_PR_in_RAT_got_ID`,
                        `AC_part_PR_in_RAT_got_Who`
                ) a
                ON
                    a.`AC_part_PR_in_RAT_got_ID` = p.`AC_part_PR_in_RAT_got_ID`
            ) r
            WHERE
                r.`AC_part_PR_in_RAT_got_Stance` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) t
ON
    t.`AC_part_PR_in_RAT_got_Who` = tp.`positor`
AND
    t.`AC_part_PR_in_RAT_got_Stance` = '+'
AND
    t.`AC_part_PR_in_RAT_got_ChangedAt` <= CAST(tp.`inspectedTimepoint` AS datetime)
AND (
    t.`until` IS NULL
OR
    t.`until` > CAST(tp.`inspectedTimepoint` AS datetime)
)
LEFT JOIN
    `knots`.`RAT_Rating` `kRAT_got`
ON
    `kRAT_got`.`RAT_ID` = t.`RAT_ID_got`
) d
;
CREATE OR REPLACE VIEW `ties`.`tST_at_PR_isPlaying` AS
SELECT
    t.`Metadata_ST_at_PR_isPlaying`,
    t.`ST_ID_at`,
    t.`PR_ID_isPlaying`,
    t.`ST_at_PR_isPlaying_ChangedAt`,
    t.`ST_at_PR_isPlaying_PositedAt`,
    t.`ST_at_PR_isPlaying_Who`,
    t.`ST_at_PR_isPlaying_Confidence`,
    t.`ST_at_PR_isPlaying_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`ST_at_PR_isPlaying_Who`,
                s.`ST_ID_at`,
                s.`PR_ID_isPlaying`
            ORDER BY
                s.`ST_at_PR_isPlaying_ChangedAt` DESC,
                s.`ST_at_PR_isPlaying_PositedAt` DESC,
                s.`ST_at_PR_isPlaying_Confidence` DESC,
                s.`ST_at_PR_isPlaying_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`ST_at_PR_isPlaying_Stance` <> '?', r.`ST_at_PR_isPlaying_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`ST_at_PR_isPlaying_Who`,
                    r.`ST_ID_at`,
                    r.`PR_ID_isPlaying`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_ST_at_PR_isPlaying`,
                a.`ST_at_PR_isPlaying_Who`,
                a.`ST_at_PR_isPlaying_PositedAt`,
                a.`ST_at_PR_isPlaying_Confidence`,
                a.`ST_at_PR_isPlaying_Stance`
            FROM
                `ties`.`ST_at_PR_isPlaying_Fact` p
            JOIN (
                SELECT
                    `ST_at_PR_isPlaying_ID`,
                    `ST_at_PR_isPlaying_Who`,
                    max(`ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_PositedAt`,
                    max_by(`Metadata_ST_at_PR_isPlaying`, `ST_at_PR_isPlaying_PositedAt`) AS `Metadata_ST_at_PR_isPlaying`,
                    max_by(`ST_at_PR_isPlaying_Confidence`, `ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_Confidence`,
                    max_by(`ST_at_PR_isPlaying_Stance`, `ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_Stance`
                FROM
                    `ties`.`ST_at_PR_isPlaying_Meta`
                WHERE
                    `ST_at_PR_isPlaying_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `ST_at_PR_isPlaying_ID`,
                    `ST_at_PR_isPlaying_Who`
            ) a
            ON
                a.`ST_at_PR_isPlaying_ID` = p.`ST_at_PR_isPlaying_ID`
            WHERE
                p.`ST_at_PR_isPlaying_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) r
    ) s
    WHERE
        s.`ST_at_PR_isPlaying_Stance` = COALESCE(@assertion, s.`ST_at_PR_isPlaying_Stance`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE(@assertion, '?') = '?'
    OR
        s.`ST_at_PR_isPlaying_ChangedAt` = s.`inEffect`
    )
) t
WHERE
    t.`shown` = 1
AND
    t.`ST_at_PR_isPlaying_Who` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `ties`.`lST_at_PR_isPlaying` AS
SELECT
    positors.`Who`,
    CAST(NULL AS decimal(7,3)) AS `Confidence`,
    t.`Metadata_ST_at_PR_isPlaying`,
    t.`ST_ID_at`,
    t.`PR_ID_isPlaying`,
    t.`ST_at_PR_isPlaying_ChangedAt`,
    t.`ST_at_PR_isPlaying_PositedAt`,
    t.`ST_at_PR_isPlaying_Who`,
    t.`ST_at_PR_isPlaying_Confidence`,
    t.`ST_at_PR_isPlaying_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`ST_at_PR_isPlaying_Who`,
                s.`ST_ID_at`,
                s.`PR_ID_isPlaying`
            ORDER BY
                s.`ST_at_PR_isPlaying_ChangedAt` DESC,
                s.`ST_at_PR_isPlaying_PositedAt` DESC,
                s.`ST_at_PR_isPlaying_Confidence` DESC,
                s.`ST_at_PR_isPlaying_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`ST_at_PR_isPlaying_Stance` <> '?', r.`ST_at_PR_isPlaying_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`ST_at_PR_isPlaying_Who`,
                    r.`ST_ID_at`,
                    r.`PR_ID_isPlaying`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_ST_at_PR_isPlaying`,
                a.`ST_at_PR_isPlaying_Who`,
                a.`ST_at_PR_isPlaying_PositedAt`,
                a.`ST_at_PR_isPlaying_Confidence`,
                a.`ST_at_PR_isPlaying_Stance`
            FROM
                `ties`.`ST_at_PR_isPlaying_Fact` p
            JOIN (
                SELECT
                    `ST_at_PR_isPlaying_ID`,
                    `ST_at_PR_isPlaying_Who`,
                    max(`ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_PositedAt`,
                    max_by(`Metadata_ST_at_PR_isPlaying`, `ST_at_PR_isPlaying_PositedAt`) AS `Metadata_ST_at_PR_isPlaying`,
                    max_by(`ST_at_PR_isPlaying_Confidence`, `ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_Confidence`,
                    max_by(`ST_at_PR_isPlaying_Stance`, `ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_Stance`
                FROM
                    `ties`.`ST_at_PR_isPlaying_Meta`
                GROUP BY
                    `ST_at_PR_isPlaying_ID`,
                    `ST_at_PR_isPlaying_Who`
            ) a
            ON
                a.`ST_at_PR_isPlaying_ID` = p.`ST_at_PR_isPlaying_ID`
        ) r
    ) s
    WHERE
        s.`ST_at_PR_isPlaying_Stance` = COALESCE('+', s.`ST_at_PR_isPlaying_Stance`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`ST_at_PR_isPlaying_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Who` positors
ON
    positors.`Who` = t.`ST_at_PR_isPlaying_Who`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`pST_at_PR_isPlaying` AS
SELECT
    positors.`Who`,
    CAST(NULL AS decimal(7,3)) AS `Confidence`,
    t.`Metadata_ST_at_PR_isPlaying`,
    t.`ST_ID_at`,
    t.`PR_ID_isPlaying`,
    t.`ST_at_PR_isPlaying_ChangedAt`,
    t.`ST_at_PR_isPlaying_PositedAt`,
    t.`ST_at_PR_isPlaying_Who`,
    t.`ST_at_PR_isPlaying_Confidence`,
    t.`ST_at_PR_isPlaying_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`ST_at_PR_isPlaying_Who`,
                s.`ST_ID_at`,
                s.`PR_ID_isPlaying`
            ORDER BY
                s.`ST_at_PR_isPlaying_ChangedAt` DESC,
                s.`ST_at_PR_isPlaying_PositedAt` DESC,
                s.`ST_at_PR_isPlaying_Confidence` DESC,
                s.`ST_at_PR_isPlaying_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`ST_at_PR_isPlaying_Stance` <> '?', r.`ST_at_PR_isPlaying_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`ST_at_PR_isPlaying_Who`,
                    r.`ST_ID_at`,
                    r.`PR_ID_isPlaying`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_ST_at_PR_isPlaying`,
                a.`ST_at_PR_isPlaying_Who`,
                a.`ST_at_PR_isPlaying_PositedAt`,
                a.`ST_at_PR_isPlaying_Confidence`,
                a.`ST_at_PR_isPlaying_Stance`
            FROM
                `ties`.`ST_at_PR_isPlaying_Fact` p
            JOIN (
                SELECT
                    `ST_at_PR_isPlaying_ID`,
                    `ST_at_PR_isPlaying_Who`,
                    max(`ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_PositedAt`,
                    max_by(`Metadata_ST_at_PR_isPlaying`, `ST_at_PR_isPlaying_PositedAt`) AS `Metadata_ST_at_PR_isPlaying`,
                    max_by(`ST_at_PR_isPlaying_Confidence`, `ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_Confidence`,
                    max_by(`ST_at_PR_isPlaying_Stance`, `ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_Stance`
                FROM
                    `ties`.`ST_at_PR_isPlaying_Meta`
                GROUP BY
                    `ST_at_PR_isPlaying_ID`,
                    `ST_at_PR_isPlaying_Who`
            ) a
            ON
                a.`ST_at_PR_isPlaying_ID` = p.`ST_at_PR_isPlaying_ID`
            WHERE
                p.`ST_at_PR_isPlaying_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) r
    ) s
    WHERE
        s.`ST_at_PR_isPlaying_Stance` = COALESCE('+', s.`ST_at_PR_isPlaying_Stance`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`ST_at_PR_isPlaying_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Who` positors
ON
    positors.`Who` = t.`ST_at_PR_isPlaying_Who`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`nST_at_PR_isPlaying` AS
SELECT
    positors.`Who`,
    CAST(NULL AS decimal(7,3)) AS `Confidence`,
    t.`Metadata_ST_at_PR_isPlaying`,
    t.`ST_ID_at`,
    t.`PR_ID_isPlaying`,
    t.`ST_at_PR_isPlaying_ChangedAt`,
    t.`ST_at_PR_isPlaying_PositedAt`,
    t.`ST_at_PR_isPlaying_Who`,
    t.`ST_at_PR_isPlaying_Confidence`,
    t.`ST_at_PR_isPlaying_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`ST_at_PR_isPlaying_Who`,
                s.`ST_ID_at`,
                s.`PR_ID_isPlaying`
            ORDER BY
                s.`ST_at_PR_isPlaying_ChangedAt` DESC,
                s.`ST_at_PR_isPlaying_PositedAt` DESC,
                s.`ST_at_PR_isPlaying_Confidence` DESC,
                s.`ST_at_PR_isPlaying_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`ST_at_PR_isPlaying_Stance` <> '?', r.`ST_at_PR_isPlaying_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`ST_at_PR_isPlaying_Who`,
                    r.`ST_ID_at`,
                    r.`PR_ID_isPlaying`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_ST_at_PR_isPlaying`,
                a.`ST_at_PR_isPlaying_Who`,
                a.`ST_at_PR_isPlaying_PositedAt`,
                a.`ST_at_PR_isPlaying_Confidence`,
                a.`ST_at_PR_isPlaying_Stance`
            FROM
                `ties`.`ST_at_PR_isPlaying_Fact` p
            JOIN (
                SELECT
                    `ST_at_PR_isPlaying_ID`,
                    `ST_at_PR_isPlaying_Who`,
                    max(`ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_PositedAt`,
                    max_by(`Metadata_ST_at_PR_isPlaying`, `ST_at_PR_isPlaying_PositedAt`) AS `Metadata_ST_at_PR_isPlaying`,
                    max_by(`ST_at_PR_isPlaying_Confidence`, `ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_Confidence`,
                    max_by(`ST_at_PR_isPlaying_Stance`, `ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_Stance`
                FROM
                    `ties`.`ST_at_PR_isPlaying_Meta`
                GROUP BY
                    `ST_at_PR_isPlaying_ID`,
                    `ST_at_PR_isPlaying_Who`
            ) a
            ON
                a.`ST_at_PR_isPlaying_ID` = p.`ST_at_PR_isPlaying_ID`
            WHERE
                p.`ST_at_PR_isPlaying_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        ) r
    ) s
    WHERE
        s.`ST_at_PR_isPlaying_Stance` = COALESCE('+', s.`ST_at_PR_isPlaying_Stance`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`ST_at_PR_isPlaying_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Who` positors
ON
    positors.`Who` = t.`ST_at_PR_isPlaying_Who`
WHERE
    t.`shown` = 1
;
-- the difference perspective: each changing time in the interval, with the posits in effect then as they are known now,
-- for each positor: the posit shown at each changing time is joined with the changing time until which it holds, when the
-- next changing time with an assertion that is not a retraction is
CREATE OR REPLACE VIEW `ties`.`dST_at_PR_isPlaying` AS
SELECT
    d.`Who`,
    d.`inspectedTimepoint`,
    d.`Metadata_ST_at_PR_isPlaying`,
    d.`ST_ID_at`,
    d.`PR_ID_isPlaying`,
    d.`ST_at_PR_isPlaying_ChangedAt`,
    d.`ST_at_PR_isPlaying_PositedAt`,
    d.`ST_at_PR_isPlaying_Who`,
    d.`ST_at_PR_isPlaying_Confidence`,
    d.`ST_at_PR_isPlaying_Stance`
FROM (
SELECT
    positors.`Who`,
    tp.`inspectedTimepoint`,
    t.`Metadata_ST_at_PR_isPlaying`,
    t.`ST_ID_at`,
    t.`PR_ID_isPlaying`,
    t.`ST_at_PR_isPlaying_ChangedAt`,
    t.`ST_at_PR_isPlaying_PositedAt`,
    t.`ST_at_PR_isPlaying_Who`,
    t.`ST_at_PR_isPlaying_Confidence`,
    t.`ST_at_PR_isPlaying_Stance`
FROM
    `dw`.`_Who` positors
JOIN (
    SELECT DISTINCT
        `ST_at_PR_isPlaying_Who` AS `positor`,
        CAST(`ST_at_PR_isPlaying_ChangedAt` AS datetime) AS `inspectedTimepoint`
    FROM
        `ties`.`ST_at_PR_isPlaying`
    WHERE
        `ST_at_PR_isPlaying_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
) tp
ON
    tp.`positor` = positors.`Who`
JOIN (
    SELECT
        y.*,
        lead(y.`ST_at_PR_isPlaying_ChangedAt`) OVER (
            PARTITION BY
                y.`ST_at_PR_isPlaying_Who`,
                y.`ST_ID_at`,
                y.`PR_ID_isPlaying`
            ORDER BY y.`ST_at_PR_isPlaying_ChangedAt`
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
                    PARTITION BY
                        r.`ST_at_PR_isPlaying_Who`,
                        r.`ST_ID_at`,
                        r.`PR_ID_isPlaying`,
                        r.`ST_at_PR_isPlaying_ChangedAt`
                    ORDER BY
                        IF(r.`ST_at_PR_isPlaying_Stance` = '+', 0, 1),
                        r.`ST_at_PR_isPlaying_PositedAt` DESC,
                        r.`ST_at_PR_isPlaying_Confidence` DESC,
                        r.`ST_at_PR_isPlaying_ID` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.*,
                    a.`Metadata_ST_at_PR_isPlaying`,
                    a.`ST_at_PR_isPlaying_Who`,
                    a.`ST_at_PR_isPlaying_PositedAt`,
                    a.`ST_at_PR_isPlaying_Confidence`,
                    a.`ST_at_PR_isPlaying_Stance`
                FROM
                    `ties`.`ST_at_PR_isPlaying_Fact` p
                JOIN (
                    SELECT
                        `ST_at_PR_isPlaying_ID`,
                        `ST_at_PR_isPlaying_Who`,
                        max(`ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_PositedAt`,
                        max_by(`Metadata_ST_at_PR_isPlaying`, `ST_at_PR_isPlaying_PositedAt`) AS `Metadata_ST_at_PR_isPlaying`,
                        max_by(`ST_at_PR_isPlaying_Confidence`, `ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_Confidence`,
                        max_by(`ST_at_PR_isPlaying_Stance`, `ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_Stance`
                    FROM
                        `ties`.`ST_at_PR_isPlaying_Meta`
                    GROUP BY
                        `ST_at_PR_isPlaying_ID`,
                        `ST_at_PR_isPlaying_Who`
                ) a
                ON
                    a.`ST_at_PR_isPlaying_ID` = p.`ST_at_PR_isPlaying_ID`
            ) r
            WHERE
                r.`ST_at_PR_isPlaying_Stance` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) t
ON
    t.`ST_at_PR_isPlaying_Who` = tp.`positor`
AND
    t.`ST_at_PR_isPlaying_Stance` = '+'
AND
    t.`ST_at_PR_isPlaying_ChangedAt` <= CAST(tp.`inspectedTimepoint` AS datetime)
AND (
    t.`until` IS NULL
OR
    t.`until` > CAST(tp.`inspectedTimepoint` AS datetime)
)
) d
;
CREATE OR REPLACE VIEW `ties`.`tAC_parent_AC_child_PAT_having` AS
SELECT
    t.`Metadata_AC_parent_AC_child_PAT_having`,
    t.`AC_ID_parent`,
    t.`AC_ID_child`,
    `kPAT_having`.`PAT_ParentalType` AS `having_PAT_ParentalType`,
    `kPAT_having`.`Metadata_PAT` AS `having_Metadata_PAT`,
    t.`PAT_ID_having`,
    t.`AC_parent_AC_child_PAT_having_PositedAt`,
    t.`AC_parent_AC_child_PAT_having_Who`,
    t.`AC_parent_AC_child_PAT_having_Confidence`,
    t.`AC_parent_AC_child_PAT_having_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`AC_parent_AC_child_PAT_having_Who`,
                s.`AC_ID_parent`,
                s.`AC_ID_child`,
                s.`PAT_ID_having`
            ORDER BY
                s.`AC_parent_AC_child_PAT_having_PositedAt` DESC,
                s.`AC_parent_AC_child_PAT_having_Confidence` DESC,
                s.`AC_parent_AC_child_PAT_having_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_parent_AC_child_PAT_having`,
                a.`AC_parent_AC_child_PAT_having_Who`,
                a.`AC_parent_AC_child_PAT_having_PositedAt`,
                a.`AC_parent_AC_child_PAT_having_Confidence`,
                a.`AC_parent_AC_child_PAT_having_Stance`
            FROM
                `ties`.`AC_parent_AC_child_PAT_having_Fact` p
            JOIN (
                SELECT
                    `AC_parent_AC_child_PAT_having_ID`,
                    `AC_parent_AC_child_PAT_having_Who`,
                    max(`AC_parent_AC_child_PAT_having_PositedAt`) AS `AC_parent_AC_child_PAT_having_PositedAt`,
                    max_by(`Metadata_AC_parent_AC_child_PAT_having`, `AC_parent_AC_child_PAT_having_PositedAt`) AS `Metadata_AC_parent_AC_child_PAT_having`,
                    max_by(`AC_parent_AC_child_PAT_having_Confidence`, `AC_parent_AC_child_PAT_having_PositedAt`) AS `AC_parent_AC_child_PAT_having_Confidence`,
                    max_by(`AC_parent_AC_child_PAT_having_Stance`, `AC_parent_AC_child_PAT_having_PositedAt`) AS `AC_parent_AC_child_PAT_having_Stance`
                FROM
                    `ties`.`AC_parent_AC_child_PAT_having_Meta`
                WHERE
                    `AC_parent_AC_child_PAT_having_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `AC_parent_AC_child_PAT_having_ID`,
                    `AC_parent_AC_child_PAT_having_Who`
            ) a
            ON
                a.`AC_parent_AC_child_PAT_having_ID` = p.`AC_parent_AC_child_PAT_having_ID`
        ) r
    ) s
    WHERE
        s.`AC_parent_AC_child_PAT_having_Stance` = COALESCE(@assertion, s.`AC_parent_AC_child_PAT_having_Stance`)
) t
LEFT JOIN
    `knots`.`PAT_ParentalType` `kPAT_having`
ON
    `kPAT_having`.`PAT_ID` = t.`PAT_ID_having`
WHERE
    t.`shown` = 1
AND
    t.`AC_parent_AC_child_PAT_having_Who` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `ties`.`lAC_parent_AC_child_PAT_having` AS
SELECT
    positors.`Who`,
    CAST(NULL AS decimal(7,3)) AS `Confidence`,
    t.`Metadata_AC_parent_AC_child_PAT_having`,
    t.`AC_ID_parent`,
    t.`AC_ID_child`,
    `kPAT_having`.`PAT_ParentalType` AS `having_PAT_ParentalType`,
    `kPAT_having`.`Metadata_PAT` AS `having_Metadata_PAT`,
    t.`PAT_ID_having`,
    t.`AC_parent_AC_child_PAT_having_PositedAt`,
    t.`AC_parent_AC_child_PAT_having_Who`,
    t.`AC_parent_AC_child_PAT_having_Confidence`,
    t.`AC_parent_AC_child_PAT_having_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`AC_parent_AC_child_PAT_having_Who`,
                s.`AC_ID_parent`,
                s.`AC_ID_child`,
                s.`PAT_ID_having`
            ORDER BY
                s.`AC_parent_AC_child_PAT_having_PositedAt` DESC,
                s.`AC_parent_AC_child_PAT_having_Confidence` DESC,
                s.`AC_parent_AC_child_PAT_having_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_parent_AC_child_PAT_having`,
                a.`AC_parent_AC_child_PAT_having_Who`,
                a.`AC_parent_AC_child_PAT_having_PositedAt`,
                a.`AC_parent_AC_child_PAT_having_Confidence`,
                a.`AC_parent_AC_child_PAT_having_Stance`
            FROM
                `ties`.`AC_parent_AC_child_PAT_having_Fact` p
            JOIN (
                SELECT
                    `AC_parent_AC_child_PAT_having_ID`,
                    `AC_parent_AC_child_PAT_having_Who`,
                    max(`AC_parent_AC_child_PAT_having_PositedAt`) AS `AC_parent_AC_child_PAT_having_PositedAt`,
                    max_by(`Metadata_AC_parent_AC_child_PAT_having`, `AC_parent_AC_child_PAT_having_PositedAt`) AS `Metadata_AC_parent_AC_child_PAT_having`,
                    max_by(`AC_parent_AC_child_PAT_having_Confidence`, `AC_parent_AC_child_PAT_having_PositedAt`) AS `AC_parent_AC_child_PAT_having_Confidence`,
                    max_by(`AC_parent_AC_child_PAT_having_Stance`, `AC_parent_AC_child_PAT_having_PositedAt`) AS `AC_parent_AC_child_PAT_having_Stance`
                FROM
                    `ties`.`AC_parent_AC_child_PAT_having_Meta`
                GROUP BY
                    `AC_parent_AC_child_PAT_having_ID`,
                    `AC_parent_AC_child_PAT_having_Who`
            ) a
            ON
                a.`AC_parent_AC_child_PAT_having_ID` = p.`AC_parent_AC_child_PAT_having_ID`
        ) r
    ) s
    WHERE
        s.`AC_parent_AC_child_PAT_having_Stance` = COALESCE('+', s.`AC_parent_AC_child_PAT_having_Stance`)
) t
JOIN
    `dw`.`_Who` positors
ON
    positors.`Who` = t.`AC_parent_AC_child_PAT_having_Who`
LEFT JOIN
    `knots`.`PAT_ParentalType` `kPAT_having`
ON
    `kPAT_having`.`PAT_ID` = t.`PAT_ID_having`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`pAC_parent_AC_child_PAT_having` AS
SELECT
    positors.`Who`,
    CAST(NULL AS decimal(7,3)) AS `Confidence`,
    t.`Metadata_AC_parent_AC_child_PAT_having`,
    t.`AC_ID_parent`,
    t.`AC_ID_child`,
    `kPAT_having`.`PAT_ParentalType` AS `having_PAT_ParentalType`,
    `kPAT_having`.`Metadata_PAT` AS `having_Metadata_PAT`,
    t.`PAT_ID_having`,
    t.`AC_parent_AC_child_PAT_having_PositedAt`,
    t.`AC_parent_AC_child_PAT_having_Who`,
    t.`AC_parent_AC_child_PAT_having_Confidence`,
    t.`AC_parent_AC_child_PAT_having_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`AC_parent_AC_child_PAT_having_Who`,
                s.`AC_ID_parent`,
                s.`AC_ID_child`,
                s.`PAT_ID_having`
            ORDER BY
                s.`AC_parent_AC_child_PAT_having_PositedAt` DESC,
                s.`AC_parent_AC_child_PAT_having_Confidence` DESC,
                s.`AC_parent_AC_child_PAT_having_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_parent_AC_child_PAT_having`,
                a.`AC_parent_AC_child_PAT_having_Who`,
                a.`AC_parent_AC_child_PAT_having_PositedAt`,
                a.`AC_parent_AC_child_PAT_having_Confidence`,
                a.`AC_parent_AC_child_PAT_having_Stance`
            FROM
                `ties`.`AC_parent_AC_child_PAT_having_Fact` p
            JOIN (
                SELECT
                    `AC_parent_AC_child_PAT_having_ID`,
                    `AC_parent_AC_child_PAT_having_Who`,
                    max(`AC_parent_AC_child_PAT_having_PositedAt`) AS `AC_parent_AC_child_PAT_having_PositedAt`,
                    max_by(`Metadata_AC_parent_AC_child_PAT_having`, `AC_parent_AC_child_PAT_having_PositedAt`) AS `Metadata_AC_parent_AC_child_PAT_having`,
                    max_by(`AC_parent_AC_child_PAT_having_Confidence`, `AC_parent_AC_child_PAT_having_PositedAt`) AS `AC_parent_AC_child_PAT_having_Confidence`,
                    max_by(`AC_parent_AC_child_PAT_having_Stance`, `AC_parent_AC_child_PAT_having_PositedAt`) AS `AC_parent_AC_child_PAT_having_Stance`
                FROM
                    `ties`.`AC_parent_AC_child_PAT_having_Meta`
                GROUP BY
                    `AC_parent_AC_child_PAT_having_ID`,
                    `AC_parent_AC_child_PAT_having_Who`
            ) a
            ON
                a.`AC_parent_AC_child_PAT_having_ID` = p.`AC_parent_AC_child_PAT_having_ID`
        ) r
    ) s
    WHERE
        s.`AC_parent_AC_child_PAT_having_Stance` = COALESCE('+', s.`AC_parent_AC_child_PAT_having_Stance`)
) t
JOIN
    `dw`.`_Who` positors
ON
    positors.`Who` = t.`AC_parent_AC_child_PAT_having_Who`
LEFT JOIN
    `knots`.`PAT_ParentalType` `kPAT_having`
ON
    `kPAT_having`.`PAT_ID` = t.`PAT_ID_having`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`nAC_parent_AC_child_PAT_having` AS
SELECT
    positors.`Who`,
    CAST(NULL AS decimal(7,3)) AS `Confidence`,
    t.`Metadata_AC_parent_AC_child_PAT_having`,
    t.`AC_ID_parent`,
    t.`AC_ID_child`,
    `kPAT_having`.`PAT_ParentalType` AS `having_PAT_ParentalType`,
    `kPAT_having`.`Metadata_PAT` AS `having_Metadata_PAT`,
    t.`PAT_ID_having`,
    t.`AC_parent_AC_child_PAT_having_PositedAt`,
    t.`AC_parent_AC_child_PAT_having_Who`,
    t.`AC_parent_AC_child_PAT_having_Confidence`,
    t.`AC_parent_AC_child_PAT_having_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`AC_parent_AC_child_PAT_having_Who`,
                s.`AC_ID_parent`,
                s.`AC_ID_child`,
                s.`PAT_ID_having`
            ORDER BY
                s.`AC_parent_AC_child_PAT_having_PositedAt` DESC,
                s.`AC_parent_AC_child_PAT_having_Confidence` DESC,
                s.`AC_parent_AC_child_PAT_having_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_parent_AC_child_PAT_having`,
                a.`AC_parent_AC_child_PAT_having_Who`,
                a.`AC_parent_AC_child_PAT_having_PositedAt`,
                a.`AC_parent_AC_child_PAT_having_Confidence`,
                a.`AC_parent_AC_child_PAT_having_Stance`
            FROM
                `ties`.`AC_parent_AC_child_PAT_having_Fact` p
            JOIN (
                SELECT
                    `AC_parent_AC_child_PAT_having_ID`,
                    `AC_parent_AC_child_PAT_having_Who`,
                    max(`AC_parent_AC_child_PAT_having_PositedAt`) AS `AC_parent_AC_child_PAT_having_PositedAt`,
                    max_by(`Metadata_AC_parent_AC_child_PAT_having`, `AC_parent_AC_child_PAT_having_PositedAt`) AS `Metadata_AC_parent_AC_child_PAT_having`,
                    max_by(`AC_parent_AC_child_PAT_having_Confidence`, `AC_parent_AC_child_PAT_having_PositedAt`) AS `AC_parent_AC_child_PAT_having_Confidence`,
                    max_by(`AC_parent_AC_child_PAT_having_Stance`, `AC_parent_AC_child_PAT_having_PositedAt`) AS `AC_parent_AC_child_PAT_having_Stance`
                FROM
                    `ties`.`AC_parent_AC_child_PAT_having_Meta`
                GROUP BY
                    `AC_parent_AC_child_PAT_having_ID`,
                    `AC_parent_AC_child_PAT_having_Who`
            ) a
            ON
                a.`AC_parent_AC_child_PAT_having_ID` = p.`AC_parent_AC_child_PAT_having_ID`
        ) r
    ) s
    WHERE
        s.`AC_parent_AC_child_PAT_having_Stance` = COALESCE('+', s.`AC_parent_AC_child_PAT_having_Stance`)
) t
JOIN
    `dw`.`_Who` positors
ON
    positors.`Who` = t.`AC_parent_AC_child_PAT_having_Who`
LEFT JOIN
    `knots`.`PAT_ParentalType` `kPAT_having`
ON
    `kPAT_having`.`PAT_ID` = t.`PAT_ID_having`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`tPR_content_ST_location_EV_of` AS
SELECT
    t.`Metadata_PR_content_ST_location_EV_of`,
    t.`PR_ID_content`,
    t.`ST_ID_location`,
    t.`EV_ID_of`,
    t.`PR_content_ST_location_EV_of_ChangedAt`,
    t.`PR_content_ST_location_EV_of_PositedAt`,
    t.`PR_content_ST_location_EV_of_Who`,
    t.`PR_content_ST_location_EV_of_Confidence`,
    t.`PR_content_ST_location_EV_of_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`PR_content_ST_location_EV_of_Who`, s.`PR_ID_content`
            ORDER BY
                s.`PR_content_ST_location_EV_of_ChangedAt` DESC,
                s.`PR_content_ST_location_EV_of_PositedAt` DESC,
                s.`PR_content_ST_location_EV_of_Confidence` DESC,
                s.`PR_content_ST_location_EV_of_ID` DESC
        ) AS `shownPR_ID_content`,
        row_number() OVER (
            PARTITION BY s.`PR_content_ST_location_EV_of_Who`, s.`ST_ID_location`
            ORDER BY
                s.`PR_content_ST_location_EV_of_ChangedAt` DESC,
                s.`PR_content_ST_location_EV_of_PositedAt` DESC,
                s.`PR_content_ST_location_EV_of_Confidence` DESC,
                s.`PR_content_ST_location_EV_of_ID` DESC
        ) AS `shownST_ID_location`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`PR_content_ST_location_EV_of_Stance` <> '?', r.`PR_content_ST_location_EV_of_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`PR_content_ST_location_EV_of_Who`,
                    r.`PR_ID_content`,
                    r.`ST_ID_location`,
                    r.`EV_ID_of`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_PR_content_ST_location_EV_of`,
                a.`PR_content_ST_location_EV_of_Who`,
                a.`PR_content_ST_location_EV_of_PositedAt`,
                a.`PR_content_ST_location_EV_of_Confidence`,
                a.`PR_content_ST_location_EV_of_Stance`
            FROM
                `ties`.`PR_content_ST_location_EV_of_Fact` p
            JOIN (
                SELECT
                    `PR_content_ST_location_EV_of_ID`,
                    `PR_content_ST_location_EV_of_Who`,
                    max(`PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_PositedAt`,
                    max_by(`Metadata_PR_content_ST_location_EV_of`, `PR_content_ST_location_EV_of_PositedAt`) AS `Metadata_PR_content_ST_location_EV_of`,
                    max_by(`PR_content_ST_location_EV_of_Confidence`, `PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_Confidence`,
                    max_by(`PR_content_ST_location_EV_of_Stance`, `PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_Stance`
                FROM
                    `ties`.`PR_content_ST_location_EV_of_Meta`
                WHERE
                    `PR_content_ST_location_EV_of_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `PR_content_ST_location_EV_of_ID`,
                    `PR_content_ST_location_EV_of_Who`
            ) a
            ON
                a.`PR_content_ST_location_EV_of_ID` = p.`PR_content_ST_location_EV_of_ID`
            WHERE
                p.`PR_content_ST_location_EV_of_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) r
    ) s
    WHERE
        s.`PR_content_ST_location_EV_of_Stance` = COALESCE(@assertion, s.`PR_content_ST_location_EV_of_Stance`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE(@assertion, '?') = '?'
    OR
        s.`PR_content_ST_location_EV_of_ChangedAt` = s.`inEffect`
    )
) t
WHERE
    t.`shownPR_ID_content` = 1
AND
    t.`shownST_ID_location` = 1
AND
    t.`PR_content_ST_location_EV_of_Who` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `ties`.`lPR_content_ST_location_EV_of` AS
SELECT
    positors.`Who`,
    CAST(NULL AS decimal(7,3)) AS `Confidence`,
    t.`Metadata_PR_content_ST_location_EV_of`,
    t.`PR_ID_content`,
    t.`ST_ID_location`,
    t.`EV_ID_of`,
    t.`PR_content_ST_location_EV_of_ChangedAt`,
    t.`PR_content_ST_location_EV_of_PositedAt`,
    t.`PR_content_ST_location_EV_of_Who`,
    t.`PR_content_ST_location_EV_of_Confidence`,
    t.`PR_content_ST_location_EV_of_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`PR_content_ST_location_EV_of_Who`, s.`PR_ID_content`
            ORDER BY
                s.`PR_content_ST_location_EV_of_ChangedAt` DESC,
                s.`PR_content_ST_location_EV_of_PositedAt` DESC,
                s.`PR_content_ST_location_EV_of_Confidence` DESC,
                s.`PR_content_ST_location_EV_of_ID` DESC
        ) AS `shownPR_ID_content`,
        row_number() OVER (
            PARTITION BY s.`PR_content_ST_location_EV_of_Who`, s.`ST_ID_location`
            ORDER BY
                s.`PR_content_ST_location_EV_of_ChangedAt` DESC,
                s.`PR_content_ST_location_EV_of_PositedAt` DESC,
                s.`PR_content_ST_location_EV_of_Confidence` DESC,
                s.`PR_content_ST_location_EV_of_ID` DESC
        ) AS `shownST_ID_location`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`PR_content_ST_location_EV_of_Stance` <> '?', r.`PR_content_ST_location_EV_of_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`PR_content_ST_location_EV_of_Who`,
                    r.`PR_ID_content`,
                    r.`ST_ID_location`,
                    r.`EV_ID_of`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_PR_content_ST_location_EV_of`,
                a.`PR_content_ST_location_EV_of_Who`,
                a.`PR_content_ST_location_EV_of_PositedAt`,
                a.`PR_content_ST_location_EV_of_Confidence`,
                a.`PR_content_ST_location_EV_of_Stance`
            FROM
                `ties`.`PR_content_ST_location_EV_of_Fact` p
            JOIN (
                SELECT
                    `PR_content_ST_location_EV_of_ID`,
                    `PR_content_ST_location_EV_of_Who`,
                    max(`PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_PositedAt`,
                    max_by(`Metadata_PR_content_ST_location_EV_of`, `PR_content_ST_location_EV_of_PositedAt`) AS `Metadata_PR_content_ST_location_EV_of`,
                    max_by(`PR_content_ST_location_EV_of_Confidence`, `PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_Confidence`,
                    max_by(`PR_content_ST_location_EV_of_Stance`, `PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_Stance`
                FROM
                    `ties`.`PR_content_ST_location_EV_of_Meta`
                GROUP BY
                    `PR_content_ST_location_EV_of_ID`,
                    `PR_content_ST_location_EV_of_Who`
            ) a
            ON
                a.`PR_content_ST_location_EV_of_ID` = p.`PR_content_ST_location_EV_of_ID`
        ) r
    ) s
    WHERE
        s.`PR_content_ST_location_EV_of_Stance` = COALESCE('+', s.`PR_content_ST_location_EV_of_Stance`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`PR_content_ST_location_EV_of_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Who` positors
ON
    positors.`Who` = t.`PR_content_ST_location_EV_of_Who`
WHERE
    t.`shownPR_ID_content` = 1
AND
    t.`shownST_ID_location` = 1
;
CREATE OR REPLACE VIEW `ties`.`pPR_content_ST_location_EV_of` AS
SELECT
    positors.`Who`,
    CAST(NULL AS decimal(7,3)) AS `Confidence`,
    t.`Metadata_PR_content_ST_location_EV_of`,
    t.`PR_ID_content`,
    t.`ST_ID_location`,
    t.`EV_ID_of`,
    t.`PR_content_ST_location_EV_of_ChangedAt`,
    t.`PR_content_ST_location_EV_of_PositedAt`,
    t.`PR_content_ST_location_EV_of_Who`,
    t.`PR_content_ST_location_EV_of_Confidence`,
    t.`PR_content_ST_location_EV_of_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`PR_content_ST_location_EV_of_Who`, s.`PR_ID_content`
            ORDER BY
                s.`PR_content_ST_location_EV_of_ChangedAt` DESC,
                s.`PR_content_ST_location_EV_of_PositedAt` DESC,
                s.`PR_content_ST_location_EV_of_Confidence` DESC,
                s.`PR_content_ST_location_EV_of_ID` DESC
        ) AS `shownPR_ID_content`,
        row_number() OVER (
            PARTITION BY s.`PR_content_ST_location_EV_of_Who`, s.`ST_ID_location`
            ORDER BY
                s.`PR_content_ST_location_EV_of_ChangedAt` DESC,
                s.`PR_content_ST_location_EV_of_PositedAt` DESC,
                s.`PR_content_ST_location_EV_of_Confidence` DESC,
                s.`PR_content_ST_location_EV_of_ID` DESC
        ) AS `shownST_ID_location`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`PR_content_ST_location_EV_of_Stance` <> '?', r.`PR_content_ST_location_EV_of_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`PR_content_ST_location_EV_of_Who`,
                    r.`PR_ID_content`,
                    r.`ST_ID_location`,
                    r.`EV_ID_of`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_PR_content_ST_location_EV_of`,
                a.`PR_content_ST_location_EV_of_Who`,
                a.`PR_content_ST_location_EV_of_PositedAt`,
                a.`PR_content_ST_location_EV_of_Confidence`,
                a.`PR_content_ST_location_EV_of_Stance`
            FROM
                `ties`.`PR_content_ST_location_EV_of_Fact` p
            JOIN (
                SELECT
                    `PR_content_ST_location_EV_of_ID`,
                    `PR_content_ST_location_EV_of_Who`,
                    max(`PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_PositedAt`,
                    max_by(`Metadata_PR_content_ST_location_EV_of`, `PR_content_ST_location_EV_of_PositedAt`) AS `Metadata_PR_content_ST_location_EV_of`,
                    max_by(`PR_content_ST_location_EV_of_Confidence`, `PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_Confidence`,
                    max_by(`PR_content_ST_location_EV_of_Stance`, `PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_Stance`
                FROM
                    `ties`.`PR_content_ST_location_EV_of_Meta`
                GROUP BY
                    `PR_content_ST_location_EV_of_ID`,
                    `PR_content_ST_location_EV_of_Who`
            ) a
            ON
                a.`PR_content_ST_location_EV_of_ID` = p.`PR_content_ST_location_EV_of_ID`
            WHERE
                p.`PR_content_ST_location_EV_of_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) r
    ) s
    WHERE
        s.`PR_content_ST_location_EV_of_Stance` = COALESCE('+', s.`PR_content_ST_location_EV_of_Stance`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`PR_content_ST_location_EV_of_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Who` positors
ON
    positors.`Who` = t.`PR_content_ST_location_EV_of_Who`
WHERE
    t.`shownPR_ID_content` = 1
AND
    t.`shownST_ID_location` = 1
;
CREATE OR REPLACE VIEW `ties`.`nPR_content_ST_location_EV_of` AS
SELECT
    positors.`Who`,
    CAST(NULL AS decimal(7,3)) AS `Confidence`,
    t.`Metadata_PR_content_ST_location_EV_of`,
    t.`PR_ID_content`,
    t.`ST_ID_location`,
    t.`EV_ID_of`,
    t.`PR_content_ST_location_EV_of_ChangedAt`,
    t.`PR_content_ST_location_EV_of_PositedAt`,
    t.`PR_content_ST_location_EV_of_Who`,
    t.`PR_content_ST_location_EV_of_Confidence`,
    t.`PR_content_ST_location_EV_of_Stance`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`PR_content_ST_location_EV_of_Who`, s.`PR_ID_content`
            ORDER BY
                s.`PR_content_ST_location_EV_of_ChangedAt` DESC,
                s.`PR_content_ST_location_EV_of_PositedAt` DESC,
                s.`PR_content_ST_location_EV_of_Confidence` DESC,
                s.`PR_content_ST_location_EV_of_ID` DESC
        ) AS `shownPR_ID_content`,
        row_number() OVER (
            PARTITION BY s.`PR_content_ST_location_EV_of_Who`, s.`ST_ID_location`
            ORDER BY
                s.`PR_content_ST_location_EV_of_ChangedAt` DESC,
                s.`PR_content_ST_location_EV_of_PositedAt` DESC,
                s.`PR_content_ST_location_EV_of_Confidence` DESC,
                s.`PR_content_ST_location_EV_of_ID` DESC
        ) AS `shownST_ID_location`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`PR_content_ST_location_EV_of_Stance` <> '?', r.`PR_content_ST_location_EV_of_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`PR_content_ST_location_EV_of_Who`,
                    r.`PR_ID_content`,
                    r.`ST_ID_location`,
                    r.`EV_ID_of`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_PR_content_ST_location_EV_of`,
                a.`PR_content_ST_location_EV_of_Who`,
                a.`PR_content_ST_location_EV_of_PositedAt`,
                a.`PR_content_ST_location_EV_of_Confidence`,
                a.`PR_content_ST_location_EV_of_Stance`
            FROM
                `ties`.`PR_content_ST_location_EV_of_Fact` p
            JOIN (
                SELECT
                    `PR_content_ST_location_EV_of_ID`,
                    `PR_content_ST_location_EV_of_Who`,
                    max(`PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_PositedAt`,
                    max_by(`Metadata_PR_content_ST_location_EV_of`, `PR_content_ST_location_EV_of_PositedAt`) AS `Metadata_PR_content_ST_location_EV_of`,
                    max_by(`PR_content_ST_location_EV_of_Confidence`, `PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_Confidence`,
                    max_by(`PR_content_ST_location_EV_of_Stance`, `PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_Stance`
                FROM
                    `ties`.`PR_content_ST_location_EV_of_Meta`
                GROUP BY
                    `PR_content_ST_location_EV_of_ID`,
                    `PR_content_ST_location_EV_of_Who`
            ) a
            ON
                a.`PR_content_ST_location_EV_of_ID` = p.`PR_content_ST_location_EV_of_ID`
            WHERE
                p.`PR_content_ST_location_EV_of_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        ) r
    ) s
    WHERE
        s.`PR_content_ST_location_EV_of_Stance` = COALESCE('+', s.`PR_content_ST_location_EV_of_Stance`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`PR_content_ST_location_EV_of_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Who` positors
ON
    positors.`Who` = t.`PR_content_ST_location_EV_of_Who`
WHERE
    t.`shownPR_ID_content` = 1
AND
    t.`shownST_ID_location` = 1
;
-- the difference perspective: each changing time in the interval, with the posits in effect then as they are known now,
-- for each positor: the posit shown at each changing time is joined with the changing time until which it holds, when the
-- next changing time with an assertion that is not a retraction is
CREATE OR REPLACE VIEW `ties`.`dPR_content_ST_location_EV_of` AS
SELECT
    d.`Who`,
    d.`inspectedTimepoint`,
    d.`Metadata_PR_content_ST_location_EV_of`,
    d.`PR_ID_content`,
    d.`ST_ID_location`,
    d.`EV_ID_of`,
    d.`PR_content_ST_location_EV_of_ChangedAt`,
    d.`PR_content_ST_location_EV_of_PositedAt`,
    d.`PR_content_ST_location_EV_of_Who`,
    d.`PR_content_ST_location_EV_of_Confidence`,
    d.`PR_content_ST_location_EV_of_Stance`
FROM (
SELECT
    positors.`Who`,
    tp.`inspectedTimepoint`,
    t.`Metadata_PR_content_ST_location_EV_of`,
    t.`PR_ID_content`,
    t.`ST_ID_location`,
    t.`EV_ID_of`,
    t.`PR_content_ST_location_EV_of_ChangedAt`,
    t.`PR_content_ST_location_EV_of_PositedAt`,
    t.`PR_content_ST_location_EV_of_Who`,
    t.`PR_content_ST_location_EV_of_Confidence`,
    t.`PR_content_ST_location_EV_of_Stance`,
    -- a tie without identifiers is one to one: of the posits shown at the time, the latest for each of its anchors
    row_number() OVER (
        PARTITION BY tp.`positor`, tp.`inspectedTimepoint`, t.`PR_ID_content`
        ORDER BY
            t.`PR_content_ST_location_EV_of_ChangedAt` DESC,
            t.`PR_content_ST_location_EV_of_PositedAt` DESC,
            t.`PR_content_ST_location_EV_of_Confidence` DESC,
            t.`PR_content_ST_location_EV_of_ID` DESC
    ) AS `shownPR_ID_content`,
    row_number() OVER (
        PARTITION BY tp.`positor`, tp.`inspectedTimepoint`, t.`ST_ID_location`
        ORDER BY
            t.`PR_content_ST_location_EV_of_ChangedAt` DESC,
            t.`PR_content_ST_location_EV_of_PositedAt` DESC,
            t.`PR_content_ST_location_EV_of_Confidence` DESC,
            t.`PR_content_ST_location_EV_of_ID` DESC
    ) AS `shownST_ID_location`
FROM
    `dw`.`_Who` positors
JOIN (
    SELECT DISTINCT
        `PR_content_ST_location_EV_of_Who` AS `positor`,
        CAST(`PR_content_ST_location_EV_of_ChangedAt` AS datetime) AS `inspectedTimepoint`
    FROM
        `ties`.`PR_content_ST_location_EV_of`
    WHERE
        `PR_content_ST_location_EV_of_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
) tp
ON
    tp.`positor` = positors.`Who`
JOIN (
    SELECT
        y.*,
        lead(y.`PR_content_ST_location_EV_of_ChangedAt`) OVER (
            PARTITION BY
                y.`PR_content_ST_location_EV_of_Who`,
                y.`PR_ID_content`,
                y.`ST_ID_location`,
                y.`EV_ID_of`
            ORDER BY y.`PR_content_ST_location_EV_of_ChangedAt`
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
                    PARTITION BY
                        r.`PR_content_ST_location_EV_of_Who`,
                        r.`PR_ID_content`,
                        r.`ST_ID_location`,
                        r.`EV_ID_of`,
                        r.`PR_content_ST_location_EV_of_ChangedAt`
                    ORDER BY
                        IF(r.`PR_content_ST_location_EV_of_Stance` = '+', 0, 1),
                        r.`PR_content_ST_location_EV_of_PositedAt` DESC,
                        r.`PR_content_ST_location_EV_of_Confidence` DESC,
                        r.`PR_content_ST_location_EV_of_ID` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.*,
                    a.`Metadata_PR_content_ST_location_EV_of`,
                    a.`PR_content_ST_location_EV_of_Who`,
                    a.`PR_content_ST_location_EV_of_PositedAt`,
                    a.`PR_content_ST_location_EV_of_Confidence`,
                    a.`PR_content_ST_location_EV_of_Stance`
                FROM
                    `ties`.`PR_content_ST_location_EV_of_Fact` p
                JOIN (
                    SELECT
                        `PR_content_ST_location_EV_of_ID`,
                        `PR_content_ST_location_EV_of_Who`,
                        max(`PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_PositedAt`,
                        max_by(`Metadata_PR_content_ST_location_EV_of`, `PR_content_ST_location_EV_of_PositedAt`) AS `Metadata_PR_content_ST_location_EV_of`,
                        max_by(`PR_content_ST_location_EV_of_Confidence`, `PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_Confidence`,
                        max_by(`PR_content_ST_location_EV_of_Stance`, `PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_Stance`
                    FROM
                        `ties`.`PR_content_ST_location_EV_of_Meta`
                    GROUP BY
                        `PR_content_ST_location_EV_of_ID`,
                        `PR_content_ST_location_EV_of_Who`
                ) a
                ON
                    a.`PR_content_ST_location_EV_of_ID` = p.`PR_content_ST_location_EV_of_ID`
            ) r
            WHERE
                r.`PR_content_ST_location_EV_of_Stance` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) t
ON
    t.`PR_content_ST_location_EV_of_Who` = tp.`positor`
AND
    t.`PR_content_ST_location_EV_of_Stance` = '+'
AND
    t.`PR_content_ST_location_EV_of_ChangedAt` <= CAST(tp.`inspectedTimepoint` AS datetime)
AND (
    t.`until` IS NULL
OR
    t.`until` > CAST(tp.`inspectedTimepoint` AS datetime)
)
) d
WHERE
    d.`shownPR_ID_content` = 1
AND
    d.`shownST_ID_location` = 1
;
