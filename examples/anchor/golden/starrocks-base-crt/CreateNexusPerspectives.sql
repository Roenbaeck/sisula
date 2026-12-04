-- NEXUS TEMPORAL PERSPECTIVES ----------------------------------------------------------------------------------------
--
-- Concurrent-reliance-temporal nexus perspectives: time traveling (t), latest (l), point-in-time (p), now (n) and
-- difference (d), all views. They are made as the anchor perspectives are, and read the same variables: @positor,
-- @changingTimepoint, @positingTimepoint and @assertion, and @intervalStart, @intervalEnd and @selection. The posit of an
-- attribute is found with windows and a GROUP BY, so that a query that does not use the attribute does not read it.
--
CREATE OR REPLACE VIEW `public`.`tEV_Event` AS
SELECT
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_wasHeldAt`,
    `EV`.`PR_ID_wasPlayed`,
    `kETY_of`.`ETY_EventType` AS `of_ETY_EventType`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_ID`,
    `DAT`.`EV_DAT_PositedAt`,
    `DAT`.`EV_DAT_Positor`,
    `DAT`.`EV_DAT_Reliability`,
    `DAT`.`EV_DAT_Assertion`,
    `DAT`.`EV_DAT_Event_Date`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Positor`,
    `AUD`.`EV_AUD_Reliability`,
    `AUD`.`EV_AUD_Assertion`,
    `AUD`.`EV_AUD_Event_Audience`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Positor`,
    `REV`.`EV_REV_Reliability`,
    `REV`.`EV_REV_Assertion`,
    `REV`.`EV_REV_Event_Revenue`
FROM
    `public`.`EV_Event` `EV`
CROSS JOIN
    `public`.`_Positor` positors
LEFT JOIN
    `public`.`ETY_EventType` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_DAT_EV_ID`,
        y.`EV_DAT_Positor`,
        any_value(y.`Metadata_EV_DAT`) AS `Metadata_EV_DAT`,
        any_value(y.`EV_DAT_ID`) AS `EV_DAT_ID`,
        any_value(y.`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
        any_value(y.`EV_DAT_Reliability`) AS `EV_DAT_Reliability`,
        any_value(y.`EV_DAT_Assertion`) AS `EV_DAT_Assertion`,
        any_value(y.`EV_DAT_Event_Date`) AS `EV_DAT_Event_Date`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_DAT_Positor`, x.`EV_DAT_EV_ID`
                ORDER BY
                    x.`EV_DAT_PositedAt` DESC,
                    x.`EV_DAT_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_DAT_ID`,
                p.`EV_DAT_EV_ID`,
                p.`EV_DAT_Event_Date`,
                a.`Metadata_EV_DAT`,
                a.`EV_DAT_Positor`,
                a.`EV_DAT_PositedAt`,
                a.`EV_DAT_Reliability`,
                a.`EV_DAT_Assertion`
            FROM
                `public`.`EV_DAT_Event_Date_Posit` p
            JOIN (
                SELECT
                    `EV_DAT_ID`,
                    `EV_DAT_Positor`,
                    max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
                    max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
                    max_by(`EV_DAT_Reliability`, `EV_DAT_PositedAt`) AS `EV_DAT_Reliability`,
                    max_by(`EV_DAT_Assertion`, `EV_DAT_PositedAt`) AS `EV_DAT_Assertion`
                FROM
                    `public`.`EV_DAT_Event_Date_Annex`
                WHERE
                    `EV_DAT_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `EV_DAT_ID`,
                    `EV_DAT_Positor`
            ) a
            ON
                a.`EV_DAT_ID` = p.`EV_DAT_ID`
        ) x
        WHERE
            x.`EV_DAT_Assertion` = COALESCE(@assertion, x.`EV_DAT_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_DAT_EV_ID`,
        y.`EV_DAT_Positor`
) `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
AND
    `DAT`.`EV_DAT_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_AUD_EV_ID`,
        y.`EV_AUD_Positor`,
        any_value(y.`Metadata_EV_AUD`) AS `Metadata_EV_AUD`,
        any_value(y.`EV_AUD_ID`) AS `EV_AUD_ID`,
        any_value(y.`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
        any_value(y.`EV_AUD_Reliability`) AS `EV_AUD_Reliability`,
        any_value(y.`EV_AUD_Assertion`) AS `EV_AUD_Assertion`,
        any_value(y.`EV_AUD_Event_Audience`) AS `EV_AUD_Event_Audience`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_AUD_Positor`, x.`EV_AUD_EV_ID`
                ORDER BY
                    x.`EV_AUD_PositedAt` DESC,
                    x.`EV_AUD_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_AUD_ID`,
                p.`EV_AUD_EV_ID`,
                p.`EV_AUD_Event_Audience`,
                a.`Metadata_EV_AUD`,
                a.`EV_AUD_Positor`,
                a.`EV_AUD_PositedAt`,
                a.`EV_AUD_Reliability`,
                a.`EV_AUD_Assertion`
            FROM
                `public`.`EV_AUD_Event_Audience_Posit` p
            JOIN (
                SELECT
                    `EV_AUD_ID`,
                    `EV_AUD_Positor`,
                    max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
                    max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
                    max_by(`EV_AUD_Reliability`, `EV_AUD_PositedAt`) AS `EV_AUD_Reliability`,
                    max_by(`EV_AUD_Assertion`, `EV_AUD_PositedAt`) AS `EV_AUD_Assertion`
                FROM
                    `public`.`EV_AUD_Event_Audience_Annex`
                WHERE
                    `EV_AUD_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `EV_AUD_ID`,
                    `EV_AUD_Positor`
            ) a
            ON
                a.`EV_AUD_ID` = p.`EV_AUD_ID`
        ) x
        WHERE
            x.`EV_AUD_Assertion` = COALESCE(@assertion, x.`EV_AUD_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_AUD_EV_ID`,
        y.`EV_AUD_Positor`
) `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
AND
    `AUD`.`EV_AUD_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_REV_EV_ID`,
        y.`EV_REV_Positor`,
        any_value(y.`Metadata_EV_REV`) AS `Metadata_EV_REV`,
        any_value(y.`EV_REV_ID`) AS `EV_REV_ID`,
        any_value(y.`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
        any_value(y.`EV_REV_Reliability`) AS `EV_REV_Reliability`,
        any_value(y.`EV_REV_Assertion`) AS `EV_REV_Assertion`,
        any_value(y.`EV_REV_Event_Revenue`) AS `EV_REV_Event_Revenue`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_REV_Positor`, x.`EV_REV_EV_ID`
                ORDER BY
                    x.`EV_REV_PositedAt` DESC,
                    x.`EV_REV_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_REV_ID`,
                p.`EV_REV_EV_ID`,
                p.`EV_REV_Event_Revenue`,
                a.`Metadata_EV_REV`,
                a.`EV_REV_Positor`,
                a.`EV_REV_PositedAt`,
                a.`EV_REV_Reliability`,
                a.`EV_REV_Assertion`
            FROM
                `public`.`EV_REV_Event_Revenue_Posit` p
            JOIN (
                SELECT
                    `EV_REV_ID`,
                    `EV_REV_Positor`,
                    max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
                    max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
                    max_by(`EV_REV_Reliability`, `EV_REV_PositedAt`) AS `EV_REV_Reliability`,
                    max_by(`EV_REV_Assertion`, `EV_REV_PositedAt`) AS `EV_REV_Assertion`
                FROM
                    `public`.`EV_REV_Event_Revenue_Annex`
                WHERE
                    `EV_REV_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `EV_REV_ID`,
                    `EV_REV_Positor`
            ) a
            ON
                a.`EV_REV_ID` = p.`EV_REV_ID`
        ) x
        WHERE
            x.`EV_REV_Assertion` = COALESCE(@assertion, x.`EV_REV_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_REV_EV_ID`,
        y.`EV_REV_Positor`
) `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
AND
    `REV`.`EV_REV_Positor` = positors.`Positor`
WHERE
    positors.`Positor` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `public`.`lEV_Event` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_wasHeldAt`,
    `EV`.`PR_ID_wasPlayed`,
    `kETY_of`.`ETY_EventType` AS `of_ETY_EventType`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_ID`,
    `DAT`.`EV_DAT_PositedAt`,
    `DAT`.`EV_DAT_Positor`,
    `DAT`.`EV_DAT_Reliability`,
    `DAT`.`EV_DAT_Assertion`,
    `DAT`.`EV_DAT_Event_Date`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Positor`,
    `AUD`.`EV_AUD_Reliability`,
    `AUD`.`EV_AUD_Assertion`,
    `AUD`.`EV_AUD_Event_Audience`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Positor`,
    `REV`.`EV_REV_Reliability`,
    `REV`.`EV_REV_Assertion`,
    `REV`.`EV_REV_Event_Revenue`
FROM
    `public`.`EV_Event` `EV`
CROSS JOIN
    `public`.`_Positor` positors
LEFT JOIN
    `public`.`ETY_EventType` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_DAT_EV_ID`,
        y.`EV_DAT_Positor`,
        any_value(y.`Metadata_EV_DAT`) AS `Metadata_EV_DAT`,
        any_value(y.`EV_DAT_ID`) AS `EV_DAT_ID`,
        any_value(y.`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
        any_value(y.`EV_DAT_Reliability`) AS `EV_DAT_Reliability`,
        any_value(y.`EV_DAT_Assertion`) AS `EV_DAT_Assertion`,
        any_value(y.`EV_DAT_Event_Date`) AS `EV_DAT_Event_Date`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_DAT_Positor`, x.`EV_DAT_EV_ID`
                ORDER BY
                    x.`EV_DAT_PositedAt` DESC,
                    x.`EV_DAT_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_DAT_ID`,
                p.`EV_DAT_EV_ID`,
                p.`EV_DAT_Event_Date`,
                a.`Metadata_EV_DAT`,
                a.`EV_DAT_Positor`,
                a.`EV_DAT_PositedAt`,
                a.`EV_DAT_Reliability`,
                a.`EV_DAT_Assertion`
            FROM
                `public`.`EV_DAT_Event_Date_Posit` p
            JOIN (
                SELECT
                    `EV_DAT_ID`,
                    `EV_DAT_Positor`,
                    max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
                    max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
                    max_by(`EV_DAT_Reliability`, `EV_DAT_PositedAt`) AS `EV_DAT_Reliability`,
                    max_by(`EV_DAT_Assertion`, `EV_DAT_PositedAt`) AS `EV_DAT_Assertion`
                FROM
                    `public`.`EV_DAT_Event_Date_Annex`
                GROUP BY
                    `EV_DAT_ID`,
                    `EV_DAT_Positor`
            ) a
            ON
                a.`EV_DAT_ID` = p.`EV_DAT_ID`
        ) x
        WHERE
            x.`EV_DAT_Assertion` = COALESCE('+', x.`EV_DAT_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_DAT_EV_ID`,
        y.`EV_DAT_Positor`
) `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
AND
    `DAT`.`EV_DAT_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_AUD_EV_ID`,
        y.`EV_AUD_Positor`,
        any_value(y.`Metadata_EV_AUD`) AS `Metadata_EV_AUD`,
        any_value(y.`EV_AUD_ID`) AS `EV_AUD_ID`,
        any_value(y.`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
        any_value(y.`EV_AUD_Reliability`) AS `EV_AUD_Reliability`,
        any_value(y.`EV_AUD_Assertion`) AS `EV_AUD_Assertion`,
        any_value(y.`EV_AUD_Event_Audience`) AS `EV_AUD_Event_Audience`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_AUD_Positor`, x.`EV_AUD_EV_ID`
                ORDER BY
                    x.`EV_AUD_PositedAt` DESC,
                    x.`EV_AUD_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_AUD_ID`,
                p.`EV_AUD_EV_ID`,
                p.`EV_AUD_Event_Audience`,
                a.`Metadata_EV_AUD`,
                a.`EV_AUD_Positor`,
                a.`EV_AUD_PositedAt`,
                a.`EV_AUD_Reliability`,
                a.`EV_AUD_Assertion`
            FROM
                `public`.`EV_AUD_Event_Audience_Posit` p
            JOIN (
                SELECT
                    `EV_AUD_ID`,
                    `EV_AUD_Positor`,
                    max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
                    max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
                    max_by(`EV_AUD_Reliability`, `EV_AUD_PositedAt`) AS `EV_AUD_Reliability`,
                    max_by(`EV_AUD_Assertion`, `EV_AUD_PositedAt`) AS `EV_AUD_Assertion`
                FROM
                    `public`.`EV_AUD_Event_Audience_Annex`
                GROUP BY
                    `EV_AUD_ID`,
                    `EV_AUD_Positor`
            ) a
            ON
                a.`EV_AUD_ID` = p.`EV_AUD_ID`
        ) x
        WHERE
            x.`EV_AUD_Assertion` = COALESCE('+', x.`EV_AUD_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_AUD_EV_ID`,
        y.`EV_AUD_Positor`
) `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
AND
    `AUD`.`EV_AUD_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_REV_EV_ID`,
        y.`EV_REV_Positor`,
        any_value(y.`Metadata_EV_REV`) AS `Metadata_EV_REV`,
        any_value(y.`EV_REV_ID`) AS `EV_REV_ID`,
        any_value(y.`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
        any_value(y.`EV_REV_Reliability`) AS `EV_REV_Reliability`,
        any_value(y.`EV_REV_Assertion`) AS `EV_REV_Assertion`,
        any_value(y.`EV_REV_Event_Revenue`) AS `EV_REV_Event_Revenue`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_REV_Positor`, x.`EV_REV_EV_ID`
                ORDER BY
                    x.`EV_REV_PositedAt` DESC,
                    x.`EV_REV_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_REV_ID`,
                p.`EV_REV_EV_ID`,
                p.`EV_REV_Event_Revenue`,
                a.`Metadata_EV_REV`,
                a.`EV_REV_Positor`,
                a.`EV_REV_PositedAt`,
                a.`EV_REV_Reliability`,
                a.`EV_REV_Assertion`
            FROM
                `public`.`EV_REV_Event_Revenue_Posit` p
            JOIN (
                SELECT
                    `EV_REV_ID`,
                    `EV_REV_Positor`,
                    max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
                    max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
                    max_by(`EV_REV_Reliability`, `EV_REV_PositedAt`) AS `EV_REV_Reliability`,
                    max_by(`EV_REV_Assertion`, `EV_REV_PositedAt`) AS `EV_REV_Assertion`
                FROM
                    `public`.`EV_REV_Event_Revenue_Annex`
                GROUP BY
                    `EV_REV_ID`,
                    `EV_REV_Positor`
            ) a
            ON
                a.`EV_REV_ID` = p.`EV_REV_ID`
        ) x
        WHERE
            x.`EV_REV_Assertion` = COALESCE('+', x.`EV_REV_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_REV_EV_ID`,
        y.`EV_REV_Positor`
) `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
AND
    `REV`.`EV_REV_Positor` = positors.`Positor`
;
CREATE OR REPLACE VIEW `public`.`pEV_Event` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_wasHeldAt`,
    `EV`.`PR_ID_wasPlayed`,
    `kETY_of`.`ETY_EventType` AS `of_ETY_EventType`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_ID`,
    `DAT`.`EV_DAT_PositedAt`,
    `DAT`.`EV_DAT_Positor`,
    `DAT`.`EV_DAT_Reliability`,
    `DAT`.`EV_DAT_Assertion`,
    `DAT`.`EV_DAT_Event_Date`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Positor`,
    `AUD`.`EV_AUD_Reliability`,
    `AUD`.`EV_AUD_Assertion`,
    `AUD`.`EV_AUD_Event_Audience`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Positor`,
    `REV`.`EV_REV_Reliability`,
    `REV`.`EV_REV_Assertion`,
    `REV`.`EV_REV_Event_Revenue`
FROM
    `public`.`EV_Event` `EV`
CROSS JOIN
    `public`.`_Positor` positors
LEFT JOIN
    `public`.`ETY_EventType` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_DAT_EV_ID`,
        y.`EV_DAT_Positor`,
        any_value(y.`Metadata_EV_DAT`) AS `Metadata_EV_DAT`,
        any_value(y.`EV_DAT_ID`) AS `EV_DAT_ID`,
        any_value(y.`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
        any_value(y.`EV_DAT_Reliability`) AS `EV_DAT_Reliability`,
        any_value(y.`EV_DAT_Assertion`) AS `EV_DAT_Assertion`,
        any_value(y.`EV_DAT_Event_Date`) AS `EV_DAT_Event_Date`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_DAT_Positor`, x.`EV_DAT_EV_ID`
                ORDER BY
                    x.`EV_DAT_PositedAt` DESC,
                    x.`EV_DAT_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_DAT_ID`,
                p.`EV_DAT_EV_ID`,
                p.`EV_DAT_Event_Date`,
                a.`Metadata_EV_DAT`,
                a.`EV_DAT_Positor`,
                a.`EV_DAT_PositedAt`,
                a.`EV_DAT_Reliability`,
                a.`EV_DAT_Assertion`
            FROM
                `public`.`EV_DAT_Event_Date_Posit` p
            JOIN (
                SELECT
                    `EV_DAT_ID`,
                    `EV_DAT_Positor`,
                    max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
                    max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
                    max_by(`EV_DAT_Reliability`, `EV_DAT_PositedAt`) AS `EV_DAT_Reliability`,
                    max_by(`EV_DAT_Assertion`, `EV_DAT_PositedAt`) AS `EV_DAT_Assertion`
                FROM
                    `public`.`EV_DAT_Event_Date_Annex`
                GROUP BY
                    `EV_DAT_ID`,
                    `EV_DAT_Positor`
            ) a
            ON
                a.`EV_DAT_ID` = p.`EV_DAT_ID`
        ) x
        WHERE
            x.`EV_DAT_Assertion` = COALESCE('+', x.`EV_DAT_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_DAT_EV_ID`,
        y.`EV_DAT_Positor`
) `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
AND
    `DAT`.`EV_DAT_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_AUD_EV_ID`,
        y.`EV_AUD_Positor`,
        any_value(y.`Metadata_EV_AUD`) AS `Metadata_EV_AUD`,
        any_value(y.`EV_AUD_ID`) AS `EV_AUD_ID`,
        any_value(y.`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
        any_value(y.`EV_AUD_Reliability`) AS `EV_AUD_Reliability`,
        any_value(y.`EV_AUD_Assertion`) AS `EV_AUD_Assertion`,
        any_value(y.`EV_AUD_Event_Audience`) AS `EV_AUD_Event_Audience`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_AUD_Positor`, x.`EV_AUD_EV_ID`
                ORDER BY
                    x.`EV_AUD_PositedAt` DESC,
                    x.`EV_AUD_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_AUD_ID`,
                p.`EV_AUD_EV_ID`,
                p.`EV_AUD_Event_Audience`,
                a.`Metadata_EV_AUD`,
                a.`EV_AUD_Positor`,
                a.`EV_AUD_PositedAt`,
                a.`EV_AUD_Reliability`,
                a.`EV_AUD_Assertion`
            FROM
                `public`.`EV_AUD_Event_Audience_Posit` p
            JOIN (
                SELECT
                    `EV_AUD_ID`,
                    `EV_AUD_Positor`,
                    max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
                    max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
                    max_by(`EV_AUD_Reliability`, `EV_AUD_PositedAt`) AS `EV_AUD_Reliability`,
                    max_by(`EV_AUD_Assertion`, `EV_AUD_PositedAt`) AS `EV_AUD_Assertion`
                FROM
                    `public`.`EV_AUD_Event_Audience_Annex`
                GROUP BY
                    `EV_AUD_ID`,
                    `EV_AUD_Positor`
            ) a
            ON
                a.`EV_AUD_ID` = p.`EV_AUD_ID`
        ) x
        WHERE
            x.`EV_AUD_Assertion` = COALESCE('+', x.`EV_AUD_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_AUD_EV_ID`,
        y.`EV_AUD_Positor`
) `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
AND
    `AUD`.`EV_AUD_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_REV_EV_ID`,
        y.`EV_REV_Positor`,
        any_value(y.`Metadata_EV_REV`) AS `Metadata_EV_REV`,
        any_value(y.`EV_REV_ID`) AS `EV_REV_ID`,
        any_value(y.`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
        any_value(y.`EV_REV_Reliability`) AS `EV_REV_Reliability`,
        any_value(y.`EV_REV_Assertion`) AS `EV_REV_Assertion`,
        any_value(y.`EV_REV_Event_Revenue`) AS `EV_REV_Event_Revenue`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_REV_Positor`, x.`EV_REV_EV_ID`
                ORDER BY
                    x.`EV_REV_PositedAt` DESC,
                    x.`EV_REV_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_REV_ID`,
                p.`EV_REV_EV_ID`,
                p.`EV_REV_Event_Revenue`,
                a.`Metadata_EV_REV`,
                a.`EV_REV_Positor`,
                a.`EV_REV_PositedAt`,
                a.`EV_REV_Reliability`,
                a.`EV_REV_Assertion`
            FROM
                `public`.`EV_REV_Event_Revenue_Posit` p
            JOIN (
                SELECT
                    `EV_REV_ID`,
                    `EV_REV_Positor`,
                    max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
                    max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
                    max_by(`EV_REV_Reliability`, `EV_REV_PositedAt`) AS `EV_REV_Reliability`,
                    max_by(`EV_REV_Assertion`, `EV_REV_PositedAt`) AS `EV_REV_Assertion`
                FROM
                    `public`.`EV_REV_Event_Revenue_Annex`
                GROUP BY
                    `EV_REV_ID`,
                    `EV_REV_Positor`
            ) a
            ON
                a.`EV_REV_ID` = p.`EV_REV_ID`
        ) x
        WHERE
            x.`EV_REV_Assertion` = COALESCE('+', x.`EV_REV_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_REV_EV_ID`,
        y.`EV_REV_Positor`
) `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
AND
    `REV`.`EV_REV_Positor` = positors.`Positor`
;
CREATE OR REPLACE VIEW `public`.`nEV_Event` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_wasHeldAt`,
    `EV`.`PR_ID_wasPlayed`,
    `kETY_of`.`ETY_EventType` AS `of_ETY_EventType`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_ID`,
    `DAT`.`EV_DAT_PositedAt`,
    `DAT`.`EV_DAT_Positor`,
    `DAT`.`EV_DAT_Reliability`,
    `DAT`.`EV_DAT_Assertion`,
    `DAT`.`EV_DAT_Event_Date`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Positor`,
    `AUD`.`EV_AUD_Reliability`,
    `AUD`.`EV_AUD_Assertion`,
    `AUD`.`EV_AUD_Event_Audience`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Positor`,
    `REV`.`EV_REV_Reliability`,
    `REV`.`EV_REV_Assertion`,
    `REV`.`EV_REV_Event_Revenue`
FROM
    `public`.`EV_Event` `EV`
CROSS JOIN
    `public`.`_Positor` positors
LEFT JOIN
    `public`.`ETY_EventType` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_DAT_EV_ID`,
        y.`EV_DAT_Positor`,
        any_value(y.`Metadata_EV_DAT`) AS `Metadata_EV_DAT`,
        any_value(y.`EV_DAT_ID`) AS `EV_DAT_ID`,
        any_value(y.`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
        any_value(y.`EV_DAT_Reliability`) AS `EV_DAT_Reliability`,
        any_value(y.`EV_DAT_Assertion`) AS `EV_DAT_Assertion`,
        any_value(y.`EV_DAT_Event_Date`) AS `EV_DAT_Event_Date`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_DAT_Positor`, x.`EV_DAT_EV_ID`
                ORDER BY
                    x.`EV_DAT_PositedAt` DESC,
                    x.`EV_DAT_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_DAT_ID`,
                p.`EV_DAT_EV_ID`,
                p.`EV_DAT_Event_Date`,
                a.`Metadata_EV_DAT`,
                a.`EV_DAT_Positor`,
                a.`EV_DAT_PositedAt`,
                a.`EV_DAT_Reliability`,
                a.`EV_DAT_Assertion`
            FROM
                `public`.`EV_DAT_Event_Date_Posit` p
            JOIN (
                SELECT
                    `EV_DAT_ID`,
                    `EV_DAT_Positor`,
                    max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
                    max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
                    max_by(`EV_DAT_Reliability`, `EV_DAT_PositedAt`) AS `EV_DAT_Reliability`,
                    max_by(`EV_DAT_Assertion`, `EV_DAT_PositedAt`) AS `EV_DAT_Assertion`
                FROM
                    `public`.`EV_DAT_Event_Date_Annex`
                GROUP BY
                    `EV_DAT_ID`,
                    `EV_DAT_Positor`
            ) a
            ON
                a.`EV_DAT_ID` = p.`EV_DAT_ID`
        ) x
        WHERE
            x.`EV_DAT_Assertion` = COALESCE('+', x.`EV_DAT_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_DAT_EV_ID`,
        y.`EV_DAT_Positor`
) `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
AND
    `DAT`.`EV_DAT_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_AUD_EV_ID`,
        y.`EV_AUD_Positor`,
        any_value(y.`Metadata_EV_AUD`) AS `Metadata_EV_AUD`,
        any_value(y.`EV_AUD_ID`) AS `EV_AUD_ID`,
        any_value(y.`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
        any_value(y.`EV_AUD_Reliability`) AS `EV_AUD_Reliability`,
        any_value(y.`EV_AUD_Assertion`) AS `EV_AUD_Assertion`,
        any_value(y.`EV_AUD_Event_Audience`) AS `EV_AUD_Event_Audience`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_AUD_Positor`, x.`EV_AUD_EV_ID`
                ORDER BY
                    x.`EV_AUD_PositedAt` DESC,
                    x.`EV_AUD_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_AUD_ID`,
                p.`EV_AUD_EV_ID`,
                p.`EV_AUD_Event_Audience`,
                a.`Metadata_EV_AUD`,
                a.`EV_AUD_Positor`,
                a.`EV_AUD_PositedAt`,
                a.`EV_AUD_Reliability`,
                a.`EV_AUD_Assertion`
            FROM
                `public`.`EV_AUD_Event_Audience_Posit` p
            JOIN (
                SELECT
                    `EV_AUD_ID`,
                    `EV_AUD_Positor`,
                    max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
                    max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
                    max_by(`EV_AUD_Reliability`, `EV_AUD_PositedAt`) AS `EV_AUD_Reliability`,
                    max_by(`EV_AUD_Assertion`, `EV_AUD_PositedAt`) AS `EV_AUD_Assertion`
                FROM
                    `public`.`EV_AUD_Event_Audience_Annex`
                GROUP BY
                    `EV_AUD_ID`,
                    `EV_AUD_Positor`
            ) a
            ON
                a.`EV_AUD_ID` = p.`EV_AUD_ID`
        ) x
        WHERE
            x.`EV_AUD_Assertion` = COALESCE('+', x.`EV_AUD_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_AUD_EV_ID`,
        y.`EV_AUD_Positor`
) `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
AND
    `AUD`.`EV_AUD_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_REV_EV_ID`,
        y.`EV_REV_Positor`,
        any_value(y.`Metadata_EV_REV`) AS `Metadata_EV_REV`,
        any_value(y.`EV_REV_ID`) AS `EV_REV_ID`,
        any_value(y.`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
        any_value(y.`EV_REV_Reliability`) AS `EV_REV_Reliability`,
        any_value(y.`EV_REV_Assertion`) AS `EV_REV_Assertion`,
        any_value(y.`EV_REV_Event_Revenue`) AS `EV_REV_Event_Revenue`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_REV_Positor`, x.`EV_REV_EV_ID`
                ORDER BY
                    x.`EV_REV_PositedAt` DESC,
                    x.`EV_REV_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_REV_ID`,
                p.`EV_REV_EV_ID`,
                p.`EV_REV_Event_Revenue`,
                a.`Metadata_EV_REV`,
                a.`EV_REV_Positor`,
                a.`EV_REV_PositedAt`,
                a.`EV_REV_Reliability`,
                a.`EV_REV_Assertion`
            FROM
                `public`.`EV_REV_Event_Revenue_Posit` p
            JOIN (
                SELECT
                    `EV_REV_ID`,
                    `EV_REV_Positor`,
                    max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
                    max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
                    max_by(`EV_REV_Reliability`, `EV_REV_PositedAt`) AS `EV_REV_Reliability`,
                    max_by(`EV_REV_Assertion`, `EV_REV_PositedAt`) AS `EV_REV_Assertion`
                FROM
                    `public`.`EV_REV_Event_Revenue_Annex`
                GROUP BY
                    `EV_REV_ID`,
                    `EV_REV_Positor`
            ) a
            ON
                a.`EV_REV_ID` = p.`EV_REV_ID`
        ) x
        WHERE
            x.`EV_REV_Assertion` = COALESCE('+', x.`EV_REV_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_REV_EV_ID`,
        y.`EV_REV_Positor`
) `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
AND
    `REV`.`EV_REV_Positor` = positors.`Positor`
;
