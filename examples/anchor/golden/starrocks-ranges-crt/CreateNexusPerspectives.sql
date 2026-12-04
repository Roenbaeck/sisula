-- NEXUS TEMPORAL PERSPECTIVES ----------------------------------------------------------------------------------------
--
-- Concurrent-reliance-temporal nexus perspectives: time traveling (t), latest (l), point-in-time (p), now (n) and
-- difference (d), all views. They are made as the anchor perspectives are, and read the same variables: @positor,
-- @changingTimepoint, @positingTimepoint and @assertion, and @intervalStart, @intervalEnd and @selection. The posit of an
-- attribute is found with windows and a GROUP BY, so that a query that does not use the attribute does not read it.
--
CREATE OR REPLACE VIEW `nexuses`.`tEV_Event` AS
SELECT
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_wasHeldAt`,
    `EV`.`PR_ID_wasPlayed`,
    `kETY_of`.`ETY_Checksum` AS `of_ETY_Checksum`,
    `kETY_of`.`ETY_EventType` AS `of_ETY_EventType`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_ID`,
    `DAT`.`EV_DAT_PositedAt`,
    `DAT`.`EV_DAT_Who`,
    `DAT`.`EV_DAT_Confidence`,
    `DAT`.`EV_DAT_Stance`,
    `DAT`.`EV_DAT_Event_Date`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Who`,
    `AUD`.`EV_AUD_Confidence`,
    `AUD`.`EV_AUD_Stance`,
    `AUD`.`EV_AUD_Event_Audience`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Who`,
    `REV`.`EV_REV_Confidence`,
    `REV`.`EV_REV_Stance`,
    `REV`.`EV_REV_Event_Revenue`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ID`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_PositedAt`,
    `STA`.`EV_STA_Who`,
    `STA`.`EV_STA_Confidence`,
    `STA`.`EV_STA_Stance`,
    `STA`.`EV_STA_Event_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `UTL`.`EV_UTL_ID`,
    `UTL`.`EV_UTL_PositedAt`,
    `UTL`.`EV_UTL_Who`,
    `UTL`.`EV_UTL_Confidence`,
    `UTL`.`EV_UTL_Stance`,
    `UTL`.`EV_UTL_UTL_Utilization`,
    `UTL`.`EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ID`,
    `LVL`.`EV_LVL_ChangedAt`,
    `LVL`.`EV_LVL_PositedAt`,
    `LVL`.`EV_LVL_Who`,
    `LVL`.`EV_LVL_Confidence`,
    `LVL`.`EV_LVL_Stance`,
    `LVL`.`EV_LVL_PLV_Checksum`,
    `LVL`.`EV_LVL_PLV_ProfessionalLevel`,
    `LVL`.`EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM
    `nexuses`.`EV_Event` `EV`
CROSS JOIN
    `dw`.`_Who` positors
LEFT JOIN
    `knots`.`ETY_EventType` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_DAT_EV_ID`,
        y.`EV_DAT_Who`,
        any_value(y.`Metadata_EV_DAT`) AS `Metadata_EV_DAT`,
        any_value(y.`EV_DAT_ID`) AS `EV_DAT_ID`,
        any_value(y.`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
        any_value(y.`EV_DAT_Confidence`) AS `EV_DAT_Confidence`,
        any_value(y.`EV_DAT_Stance`) AS `EV_DAT_Stance`,
        any_value(y.`EV_DAT_Event_Date`) AS `EV_DAT_Event_Date`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_DAT_Who`, x.`EV_DAT_EV_ID`
                ORDER BY
                    x.`EV_DAT_PositedAt` DESC,
                    x.`EV_DAT_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_DAT_ID`,
                p.`EV_DAT_EV_ID`,
                p.`EV_DAT_Event_Date`,
                a.`Metadata_EV_DAT`,
                a.`EV_DAT_Who`,
                a.`EV_DAT_PositedAt`,
                a.`EV_DAT_Confidence`,
                a.`EV_DAT_Stance`
            FROM
                `attributes`.`EV_DAT_Event_Date_Fact` p
            JOIN (
                SELECT
                    `EV_DAT_ID`,
                    `EV_DAT_Who`,
                    max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
                    max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
                    max_by(`EV_DAT_Confidence`, `EV_DAT_PositedAt`) AS `EV_DAT_Confidence`,
                    max_by(`EV_DAT_Stance`, `EV_DAT_PositedAt`) AS `EV_DAT_Stance`
                FROM
                    `attributes`.`EV_DAT_Event_Date_Meta`
                WHERE
                    `EV_DAT_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `EV_DAT_ID`,
                    `EV_DAT_Who`
            ) a
            ON
                a.`EV_DAT_ID` = p.`EV_DAT_ID`
        ) x
        WHERE
            x.`EV_DAT_Stance` = COALESCE(@assertion, x.`EV_DAT_Stance`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_DAT_EV_ID`,
        y.`EV_DAT_Who`
) `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
AND
    `DAT`.`EV_DAT_Who` = positors.`Who`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_AUD_EV_ID`,
        y.`EV_AUD_Who`,
        any_value(y.`Metadata_EV_AUD`) AS `Metadata_EV_AUD`,
        any_value(y.`EV_AUD_ID`) AS `EV_AUD_ID`,
        any_value(y.`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
        any_value(y.`EV_AUD_Confidence`) AS `EV_AUD_Confidence`,
        any_value(y.`EV_AUD_Stance`) AS `EV_AUD_Stance`,
        any_value(y.`EV_AUD_Event_Audience`) AS `EV_AUD_Event_Audience`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_AUD_Who`, x.`EV_AUD_EV_ID`
                ORDER BY
                    x.`EV_AUD_PositedAt` DESC,
                    x.`EV_AUD_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_AUD_ID`,
                p.`EV_AUD_EV_ID`,
                p.`EV_AUD_Event_Audience`,
                a.`Metadata_EV_AUD`,
                a.`EV_AUD_Who`,
                a.`EV_AUD_PositedAt`,
                a.`EV_AUD_Confidence`,
                a.`EV_AUD_Stance`
            FROM
                `attributes`.`EV_AUD_Event_Audience_Fact` p
            JOIN (
                SELECT
                    `EV_AUD_ID`,
                    `EV_AUD_Who`,
                    max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
                    max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
                    max_by(`EV_AUD_Confidence`, `EV_AUD_PositedAt`) AS `EV_AUD_Confidence`,
                    max_by(`EV_AUD_Stance`, `EV_AUD_PositedAt`) AS `EV_AUD_Stance`
                FROM
                    `attributes`.`EV_AUD_Event_Audience_Meta`
                WHERE
                    `EV_AUD_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `EV_AUD_ID`,
                    `EV_AUD_Who`
            ) a
            ON
                a.`EV_AUD_ID` = p.`EV_AUD_ID`
        ) x
        WHERE
            x.`EV_AUD_Stance` = COALESCE(@assertion, x.`EV_AUD_Stance`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_AUD_EV_ID`,
        y.`EV_AUD_Who`
) `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
AND
    `AUD`.`EV_AUD_Who` = positors.`Who`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_REV_EV_ID`,
        y.`EV_REV_Who`,
        any_value(y.`Metadata_EV_REV`) AS `Metadata_EV_REV`,
        any_value(y.`EV_REV_ID`) AS `EV_REV_ID`,
        any_value(y.`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
        any_value(y.`EV_REV_Confidence`) AS `EV_REV_Confidence`,
        any_value(y.`EV_REV_Stance`) AS `EV_REV_Stance`,
        any_value(y.`EV_REV_Event_Revenue`) AS `EV_REV_Event_Revenue`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_REV_Who`, x.`EV_REV_EV_ID`
                ORDER BY
                    x.`EV_REV_PositedAt` DESC,
                    x.`EV_REV_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_REV_ID`,
                p.`EV_REV_EV_ID`,
                p.`EV_REV_Event_Revenue`,
                a.`Metadata_EV_REV`,
                a.`EV_REV_Who`,
                a.`EV_REV_PositedAt`,
                a.`EV_REV_Confidence`,
                a.`EV_REV_Stance`
            FROM
                `attributes`.`EV_REV_Event_Revenue_Fact` p
            JOIN (
                SELECT
                    `EV_REV_ID`,
                    `EV_REV_Who`,
                    max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
                    max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
                    max_by(`EV_REV_Confidence`, `EV_REV_PositedAt`) AS `EV_REV_Confidence`,
                    max_by(`EV_REV_Stance`, `EV_REV_PositedAt`) AS `EV_REV_Stance`
                FROM
                    `attributes`.`EV_REV_Event_Revenue_Meta`
                WHERE
                    `EV_REV_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `EV_REV_ID`,
                    `EV_REV_Who`
            ) a
            ON
                a.`EV_REV_ID` = p.`EV_REV_ID`
        ) x
        WHERE
            x.`EV_REV_Stance` = COALESCE(@assertion, x.`EV_REV_Stance`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_REV_EV_ID`,
        y.`EV_REV_Who`
) `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
AND
    `REV`.`EV_REV_Who` = positors.`Who`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_STA_EV_ID`,
        y.`EV_STA_Who`,
        any_value(y.`Metadata_EV_STA`) AS `Metadata_EV_STA`,
        any_value(y.`EV_STA_ID`) AS `EV_STA_ID`,
        any_value(y.`EV_STA_ChangedAt`) AS `EV_STA_ChangedAt`,
        any_value(y.`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
        any_value(y.`EV_STA_Confidence`) AS `EV_STA_Confidence`,
        any_value(y.`EV_STA_Stance`) AS `EV_STA_Stance`,
        any_value(y.`EV_STA_Event_Status`) AS `EV_STA_Event_Status`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_STA_Who`, x.`EV_STA_EV_ID`
                ORDER BY
                    x.`EV_STA_ChangedAt` DESC,
                    x.`EV_STA_PositedAt` DESC,
                    x.`EV_STA_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_STA_ID`,
                p.`EV_STA_EV_ID`,
                p.`EV_STA_ChangedAt`,
                p.`EV_STA_Event_Status`,
                a.`Metadata_EV_STA`,
                a.`EV_STA_Who`,
                a.`EV_STA_PositedAt`,
                a.`EV_STA_Confidence`,
                a.`EV_STA_Stance`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`EV_STA_Stance` <> '?', p.`EV_STA_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`EV_STA_Who`, p.`EV_STA_EV_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`EV_STA_Event_Status_Fact` p
            JOIN (
                SELECT
                    `EV_STA_ID`,
                    `EV_STA_Who`,
                    max(`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
                    max_by(`Metadata_EV_STA`, `EV_STA_PositedAt`) AS `Metadata_EV_STA`,
                    max_by(`EV_STA_Confidence`, `EV_STA_PositedAt`) AS `EV_STA_Confidence`,
                    max_by(`EV_STA_Stance`, `EV_STA_PositedAt`) AS `EV_STA_Stance`
                FROM
                    `attributes`.`EV_STA_Event_Status_Meta`
                WHERE
                    `EV_STA_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `EV_STA_ID`,
                    `EV_STA_Who`
            ) a
            ON
                a.`EV_STA_ID` = p.`EV_STA_ID`
            WHERE
                p.`EV_STA_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) x
        WHERE
            x.`EV_STA_Stance` = COALESCE(@assertion, x.`EV_STA_Stance`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE(@assertion, '?') = '?'
        OR
            x.`EV_STA_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_STA_EV_ID`,
        y.`EV_STA_Who`
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
AND
    `STA`.`EV_STA_Who` = positors.`Who`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_UTL_EV_ID`,
        y.`EV_UTL_Who`,
        any_value(y.`Metadata_EV_UTL`) AS `Metadata_EV_UTL`,
        any_value(y.`EV_UTL_ID`) AS `EV_UTL_ID`,
        any_value(y.`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
        any_value(y.`EV_UTL_Confidence`) AS `EV_UTL_Confidence`,
        any_value(y.`EV_UTL_Stance`) AS `EV_UTL_Stance`,
        any_value(k.`UTL_Utilization`) AS `EV_UTL_UTL_Utilization`,
        any_value(k.`Metadata_UTL`) AS `EV_UTL_Metadata_UTL`,
        any_value(y.`EV_UTL_UTL_ID`) AS `EV_UTL_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_UTL_Who`, x.`EV_UTL_EV_ID`
                ORDER BY
                    x.`EV_UTL_PositedAt` DESC,
                    x.`EV_UTL_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_UTL_ID`,
                p.`EV_UTL_EV_ID`,
                p.`EV_UTL_UTL_ID`,
                a.`Metadata_EV_UTL`,
                a.`EV_UTL_Who`,
                a.`EV_UTL_PositedAt`,
                a.`EV_UTL_Confidence`,
                a.`EV_UTL_Stance`
            FROM
                `attributes`.`EV_UTL_Event_Utilization_Fact` p
            JOIN (
                SELECT
                    `EV_UTL_ID`,
                    `EV_UTL_Who`,
                    max(`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
                    max_by(`Metadata_EV_UTL`, `EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
                    max_by(`EV_UTL_Confidence`, `EV_UTL_PositedAt`) AS `EV_UTL_Confidence`,
                    max_by(`EV_UTL_Stance`, `EV_UTL_PositedAt`) AS `EV_UTL_Stance`
                FROM
                    `attributes`.`EV_UTL_Event_Utilization_Meta`
                WHERE
                    `EV_UTL_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `EV_UTL_ID`,
                    `EV_UTL_Who`
            ) a
            ON
                a.`EV_UTL_ID` = p.`EV_UTL_ID`
        ) x
        WHERE
            x.`EV_UTL_Stance` = COALESCE(@assertion, x.`EV_UTL_Stance`)
    ) y
    LEFT JOIN
        `knots`.`UTL_Utilization` k
    ON
        k.`UTL_ID` = y.`EV_UTL_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_UTL_EV_ID`,
        y.`EV_UTL_Who`
) `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
AND
    `UTL`.`EV_UTL_Who` = positors.`Who`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_LVL_EV_ID`,
        y.`EV_LVL_Who`,
        any_value(y.`Metadata_EV_LVL`) AS `Metadata_EV_LVL`,
        any_value(y.`EV_LVL_ID`) AS `EV_LVL_ID`,
        any_value(y.`EV_LVL_ChangedAt`) AS `EV_LVL_ChangedAt`,
        any_value(y.`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
        any_value(y.`EV_LVL_Confidence`) AS `EV_LVL_Confidence`,
        any_value(y.`EV_LVL_Stance`) AS `EV_LVL_Stance`,
        any_value(k.`PLV_Checksum`) AS `EV_LVL_PLV_Checksum`,
        any_value(k.`PLV_ProfessionalLevel`) AS `EV_LVL_PLV_ProfessionalLevel`,
        any_value(k.`Metadata_PLV`) AS `EV_LVL_Metadata_PLV`,
        any_value(y.`EV_LVL_PLV_ID`) AS `EV_LVL_PLV_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_LVL_Who`, x.`EV_LVL_EV_ID`
                ORDER BY
                    x.`EV_LVL_ChangedAt` DESC,
                    x.`EV_LVL_PositedAt` DESC,
                    x.`EV_LVL_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_LVL_ID`,
                p.`EV_LVL_EV_ID`,
                p.`EV_LVL_ChangedAt`,
                p.`EV_LVL_PLV_ID`,
                a.`Metadata_EV_LVL`,
                a.`EV_LVL_Who`,
                a.`EV_LVL_PositedAt`,
                a.`EV_LVL_Confidence`,
                a.`EV_LVL_Stance`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`EV_LVL_Stance` <> '?', p.`EV_LVL_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`EV_LVL_Who`, p.`EV_LVL_EV_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`EV_LVL_Event_Level_Fact` p
            JOIN (
                SELECT
                    `EV_LVL_ID`,
                    `EV_LVL_Who`,
                    max(`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
                    max_by(`Metadata_EV_LVL`, `EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
                    max_by(`EV_LVL_Confidence`, `EV_LVL_PositedAt`) AS `EV_LVL_Confidence`,
                    max_by(`EV_LVL_Stance`, `EV_LVL_PositedAt`) AS `EV_LVL_Stance`
                FROM
                    `attributes`.`EV_LVL_Event_Level_Meta`
                WHERE
                    `EV_LVL_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `EV_LVL_ID`,
                    `EV_LVL_Who`
            ) a
            ON
                a.`EV_LVL_ID` = p.`EV_LVL_ID`
            WHERE
                p.`EV_LVL_ChangedAt` <= CAST(@changingTimepoint AS date)
        ) x
        WHERE
            x.`EV_LVL_Stance` = COALESCE(@assertion, x.`EV_LVL_Stance`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE(@assertion, '?') = '?'
        OR
            x.`EV_LVL_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`PLV_ProfessionalLevel` k
    ON
        k.`PLV_ID` = y.`EV_LVL_PLV_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_LVL_EV_ID`,
        y.`EV_LVL_Who`
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
AND
    `LVL`.`EV_LVL_Who` = positors.`Who`
WHERE
    positors.`Who` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `nexuses`.`lEV_Event` AS
SELECT
    positors.`Who`,
    CAST(NULL AS decimal(7,3)) AS `Confidence`,
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_wasHeldAt`,
    `EV`.`PR_ID_wasPlayed`,
    `kETY_of`.`ETY_Checksum` AS `of_ETY_Checksum`,
    `kETY_of`.`ETY_EventType` AS `of_ETY_EventType`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_ID`,
    `DAT`.`EV_DAT_PositedAt`,
    `DAT`.`EV_DAT_Who`,
    `DAT`.`EV_DAT_Confidence`,
    `DAT`.`EV_DAT_Stance`,
    `DAT`.`EV_DAT_Event_Date`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Who`,
    `AUD`.`EV_AUD_Confidence`,
    `AUD`.`EV_AUD_Stance`,
    `AUD`.`EV_AUD_Event_Audience`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Who`,
    `REV`.`EV_REV_Confidence`,
    `REV`.`EV_REV_Stance`,
    `REV`.`EV_REV_Event_Revenue`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ID`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_PositedAt`,
    `STA`.`EV_STA_Who`,
    `STA`.`EV_STA_Confidence`,
    `STA`.`EV_STA_Stance`,
    `STA`.`EV_STA_Event_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `UTL`.`EV_UTL_ID`,
    `UTL`.`EV_UTL_PositedAt`,
    `UTL`.`EV_UTL_Who`,
    `UTL`.`EV_UTL_Confidence`,
    `UTL`.`EV_UTL_Stance`,
    `UTL`.`EV_UTL_UTL_Utilization`,
    `UTL`.`EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ID`,
    `LVL`.`EV_LVL_ChangedAt`,
    `LVL`.`EV_LVL_PositedAt`,
    `LVL`.`EV_LVL_Who`,
    `LVL`.`EV_LVL_Confidence`,
    `LVL`.`EV_LVL_Stance`,
    `LVL`.`EV_LVL_PLV_Checksum`,
    `LVL`.`EV_LVL_PLV_ProfessionalLevel`,
    `LVL`.`EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM
    `nexuses`.`EV_Event` `EV`
CROSS JOIN
    `dw`.`_Who` positors
LEFT JOIN
    `knots`.`ETY_EventType` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_DAT_EV_ID`,
        y.`EV_DAT_Who`,
        any_value(y.`Metadata_EV_DAT`) AS `Metadata_EV_DAT`,
        any_value(y.`EV_DAT_ID`) AS `EV_DAT_ID`,
        any_value(y.`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
        any_value(y.`EV_DAT_Confidence`) AS `EV_DAT_Confidence`,
        any_value(y.`EV_DAT_Stance`) AS `EV_DAT_Stance`,
        any_value(y.`EV_DAT_Event_Date`) AS `EV_DAT_Event_Date`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_DAT_Who`, x.`EV_DAT_EV_ID`
                ORDER BY
                    x.`EV_DAT_PositedAt` DESC,
                    x.`EV_DAT_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_DAT_ID`,
                p.`EV_DAT_EV_ID`,
                p.`EV_DAT_Event_Date`,
                a.`Metadata_EV_DAT`,
                a.`EV_DAT_Who`,
                a.`EV_DAT_PositedAt`,
                a.`EV_DAT_Confidence`,
                a.`EV_DAT_Stance`
            FROM
                `attributes`.`EV_DAT_Event_Date_Fact` p
            JOIN (
                SELECT
                    `EV_DAT_ID`,
                    `EV_DAT_Who`,
                    max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
                    max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
                    max_by(`EV_DAT_Confidence`, `EV_DAT_PositedAt`) AS `EV_DAT_Confidence`,
                    max_by(`EV_DAT_Stance`, `EV_DAT_PositedAt`) AS `EV_DAT_Stance`
                FROM
                    `attributes`.`EV_DAT_Event_Date_Meta`
                GROUP BY
                    `EV_DAT_ID`,
                    `EV_DAT_Who`
            ) a
            ON
                a.`EV_DAT_ID` = p.`EV_DAT_ID`
        ) x
        WHERE
            x.`EV_DAT_Stance` = COALESCE('+', x.`EV_DAT_Stance`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_DAT_EV_ID`,
        y.`EV_DAT_Who`
) `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
AND
    `DAT`.`EV_DAT_Who` = positors.`Who`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_AUD_EV_ID`,
        y.`EV_AUD_Who`,
        any_value(y.`Metadata_EV_AUD`) AS `Metadata_EV_AUD`,
        any_value(y.`EV_AUD_ID`) AS `EV_AUD_ID`,
        any_value(y.`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
        any_value(y.`EV_AUD_Confidence`) AS `EV_AUD_Confidence`,
        any_value(y.`EV_AUD_Stance`) AS `EV_AUD_Stance`,
        any_value(y.`EV_AUD_Event_Audience`) AS `EV_AUD_Event_Audience`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_AUD_Who`, x.`EV_AUD_EV_ID`
                ORDER BY
                    x.`EV_AUD_PositedAt` DESC,
                    x.`EV_AUD_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_AUD_ID`,
                p.`EV_AUD_EV_ID`,
                p.`EV_AUD_Event_Audience`,
                a.`Metadata_EV_AUD`,
                a.`EV_AUD_Who`,
                a.`EV_AUD_PositedAt`,
                a.`EV_AUD_Confidence`,
                a.`EV_AUD_Stance`
            FROM
                `attributes`.`EV_AUD_Event_Audience_Fact` p
            JOIN (
                SELECT
                    `EV_AUD_ID`,
                    `EV_AUD_Who`,
                    max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
                    max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
                    max_by(`EV_AUD_Confidence`, `EV_AUD_PositedAt`) AS `EV_AUD_Confidence`,
                    max_by(`EV_AUD_Stance`, `EV_AUD_PositedAt`) AS `EV_AUD_Stance`
                FROM
                    `attributes`.`EV_AUD_Event_Audience_Meta`
                GROUP BY
                    `EV_AUD_ID`,
                    `EV_AUD_Who`
            ) a
            ON
                a.`EV_AUD_ID` = p.`EV_AUD_ID`
        ) x
        WHERE
            x.`EV_AUD_Stance` = COALESCE('+', x.`EV_AUD_Stance`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_AUD_EV_ID`,
        y.`EV_AUD_Who`
) `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
AND
    `AUD`.`EV_AUD_Who` = positors.`Who`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_REV_EV_ID`,
        y.`EV_REV_Who`,
        any_value(y.`Metadata_EV_REV`) AS `Metadata_EV_REV`,
        any_value(y.`EV_REV_ID`) AS `EV_REV_ID`,
        any_value(y.`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
        any_value(y.`EV_REV_Confidence`) AS `EV_REV_Confidence`,
        any_value(y.`EV_REV_Stance`) AS `EV_REV_Stance`,
        any_value(y.`EV_REV_Event_Revenue`) AS `EV_REV_Event_Revenue`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_REV_Who`, x.`EV_REV_EV_ID`
                ORDER BY
                    x.`EV_REV_PositedAt` DESC,
                    x.`EV_REV_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_REV_ID`,
                p.`EV_REV_EV_ID`,
                p.`EV_REV_Event_Revenue`,
                a.`Metadata_EV_REV`,
                a.`EV_REV_Who`,
                a.`EV_REV_PositedAt`,
                a.`EV_REV_Confidence`,
                a.`EV_REV_Stance`
            FROM
                `attributes`.`EV_REV_Event_Revenue_Fact` p
            JOIN (
                SELECT
                    `EV_REV_ID`,
                    `EV_REV_Who`,
                    max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
                    max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
                    max_by(`EV_REV_Confidence`, `EV_REV_PositedAt`) AS `EV_REV_Confidence`,
                    max_by(`EV_REV_Stance`, `EV_REV_PositedAt`) AS `EV_REV_Stance`
                FROM
                    `attributes`.`EV_REV_Event_Revenue_Meta`
                GROUP BY
                    `EV_REV_ID`,
                    `EV_REV_Who`
            ) a
            ON
                a.`EV_REV_ID` = p.`EV_REV_ID`
        ) x
        WHERE
            x.`EV_REV_Stance` = COALESCE('+', x.`EV_REV_Stance`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_REV_EV_ID`,
        y.`EV_REV_Who`
) `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
AND
    `REV`.`EV_REV_Who` = positors.`Who`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_STA_EV_ID`,
        y.`EV_STA_Who`,
        any_value(y.`Metadata_EV_STA`) AS `Metadata_EV_STA`,
        any_value(y.`EV_STA_ID`) AS `EV_STA_ID`,
        any_value(y.`EV_STA_ChangedAt`) AS `EV_STA_ChangedAt`,
        any_value(y.`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
        any_value(y.`EV_STA_Confidence`) AS `EV_STA_Confidence`,
        any_value(y.`EV_STA_Stance`) AS `EV_STA_Stance`,
        any_value(y.`EV_STA_Event_Status`) AS `EV_STA_Event_Status`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_STA_Who`, x.`EV_STA_EV_ID`
                ORDER BY
                    x.`EV_STA_ChangedAt` DESC,
                    x.`EV_STA_PositedAt` DESC,
                    x.`EV_STA_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_STA_ID`,
                p.`EV_STA_EV_ID`,
                p.`EV_STA_ChangedAt`,
                p.`EV_STA_Event_Status`,
                a.`Metadata_EV_STA`,
                a.`EV_STA_Who`,
                a.`EV_STA_PositedAt`,
                a.`EV_STA_Confidence`,
                a.`EV_STA_Stance`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`EV_STA_Stance` <> '?', p.`EV_STA_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`EV_STA_Who`, p.`EV_STA_EV_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`EV_STA_Event_Status_Fact` p
            JOIN (
                SELECT
                    `EV_STA_ID`,
                    `EV_STA_Who`,
                    max(`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
                    max_by(`Metadata_EV_STA`, `EV_STA_PositedAt`) AS `Metadata_EV_STA`,
                    max_by(`EV_STA_Confidence`, `EV_STA_PositedAt`) AS `EV_STA_Confidence`,
                    max_by(`EV_STA_Stance`, `EV_STA_PositedAt`) AS `EV_STA_Stance`
                FROM
                    `attributes`.`EV_STA_Event_Status_Meta`
                GROUP BY
                    `EV_STA_ID`,
                    `EV_STA_Who`
            ) a
            ON
                a.`EV_STA_ID` = p.`EV_STA_ID`
        ) x
        WHERE
            x.`EV_STA_Stance` = COALESCE('+', x.`EV_STA_Stance`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`EV_STA_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_STA_EV_ID`,
        y.`EV_STA_Who`
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
AND
    `STA`.`EV_STA_Who` = positors.`Who`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_UTL_EV_ID`,
        y.`EV_UTL_Who`,
        any_value(y.`Metadata_EV_UTL`) AS `Metadata_EV_UTL`,
        any_value(y.`EV_UTL_ID`) AS `EV_UTL_ID`,
        any_value(y.`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
        any_value(y.`EV_UTL_Confidence`) AS `EV_UTL_Confidence`,
        any_value(y.`EV_UTL_Stance`) AS `EV_UTL_Stance`,
        any_value(k.`UTL_Utilization`) AS `EV_UTL_UTL_Utilization`,
        any_value(k.`Metadata_UTL`) AS `EV_UTL_Metadata_UTL`,
        any_value(y.`EV_UTL_UTL_ID`) AS `EV_UTL_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_UTL_Who`, x.`EV_UTL_EV_ID`
                ORDER BY
                    x.`EV_UTL_PositedAt` DESC,
                    x.`EV_UTL_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_UTL_ID`,
                p.`EV_UTL_EV_ID`,
                p.`EV_UTL_UTL_ID`,
                a.`Metadata_EV_UTL`,
                a.`EV_UTL_Who`,
                a.`EV_UTL_PositedAt`,
                a.`EV_UTL_Confidence`,
                a.`EV_UTL_Stance`
            FROM
                `attributes`.`EV_UTL_Event_Utilization_Fact` p
            JOIN (
                SELECT
                    `EV_UTL_ID`,
                    `EV_UTL_Who`,
                    max(`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
                    max_by(`Metadata_EV_UTL`, `EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
                    max_by(`EV_UTL_Confidence`, `EV_UTL_PositedAt`) AS `EV_UTL_Confidence`,
                    max_by(`EV_UTL_Stance`, `EV_UTL_PositedAt`) AS `EV_UTL_Stance`
                FROM
                    `attributes`.`EV_UTL_Event_Utilization_Meta`
                GROUP BY
                    `EV_UTL_ID`,
                    `EV_UTL_Who`
            ) a
            ON
                a.`EV_UTL_ID` = p.`EV_UTL_ID`
        ) x
        WHERE
            x.`EV_UTL_Stance` = COALESCE('+', x.`EV_UTL_Stance`)
    ) y
    LEFT JOIN
        `knots`.`UTL_Utilization` k
    ON
        k.`UTL_ID` = y.`EV_UTL_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_UTL_EV_ID`,
        y.`EV_UTL_Who`
) `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
AND
    `UTL`.`EV_UTL_Who` = positors.`Who`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_LVL_EV_ID`,
        y.`EV_LVL_Who`,
        any_value(y.`Metadata_EV_LVL`) AS `Metadata_EV_LVL`,
        any_value(y.`EV_LVL_ID`) AS `EV_LVL_ID`,
        any_value(y.`EV_LVL_ChangedAt`) AS `EV_LVL_ChangedAt`,
        any_value(y.`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
        any_value(y.`EV_LVL_Confidence`) AS `EV_LVL_Confidence`,
        any_value(y.`EV_LVL_Stance`) AS `EV_LVL_Stance`,
        any_value(k.`PLV_Checksum`) AS `EV_LVL_PLV_Checksum`,
        any_value(k.`PLV_ProfessionalLevel`) AS `EV_LVL_PLV_ProfessionalLevel`,
        any_value(k.`Metadata_PLV`) AS `EV_LVL_Metadata_PLV`,
        any_value(y.`EV_LVL_PLV_ID`) AS `EV_LVL_PLV_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_LVL_Who`, x.`EV_LVL_EV_ID`
                ORDER BY
                    x.`EV_LVL_ChangedAt` DESC,
                    x.`EV_LVL_PositedAt` DESC,
                    x.`EV_LVL_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_LVL_ID`,
                p.`EV_LVL_EV_ID`,
                p.`EV_LVL_ChangedAt`,
                p.`EV_LVL_PLV_ID`,
                a.`Metadata_EV_LVL`,
                a.`EV_LVL_Who`,
                a.`EV_LVL_PositedAt`,
                a.`EV_LVL_Confidence`,
                a.`EV_LVL_Stance`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`EV_LVL_Stance` <> '?', p.`EV_LVL_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`EV_LVL_Who`, p.`EV_LVL_EV_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`EV_LVL_Event_Level_Fact` p
            JOIN (
                SELECT
                    `EV_LVL_ID`,
                    `EV_LVL_Who`,
                    max(`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
                    max_by(`Metadata_EV_LVL`, `EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
                    max_by(`EV_LVL_Confidence`, `EV_LVL_PositedAt`) AS `EV_LVL_Confidence`,
                    max_by(`EV_LVL_Stance`, `EV_LVL_PositedAt`) AS `EV_LVL_Stance`
                FROM
                    `attributes`.`EV_LVL_Event_Level_Meta`
                GROUP BY
                    `EV_LVL_ID`,
                    `EV_LVL_Who`
            ) a
            ON
                a.`EV_LVL_ID` = p.`EV_LVL_ID`
        ) x
        WHERE
            x.`EV_LVL_Stance` = COALESCE('+', x.`EV_LVL_Stance`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`EV_LVL_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`PLV_ProfessionalLevel` k
    ON
        k.`PLV_ID` = y.`EV_LVL_PLV_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_LVL_EV_ID`,
        y.`EV_LVL_Who`
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
AND
    `LVL`.`EV_LVL_Who` = positors.`Who`
;
CREATE OR REPLACE VIEW `nexuses`.`pEV_Event` AS
SELECT
    positors.`Who`,
    CAST(NULL AS decimal(7,3)) AS `Confidence`,
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_wasHeldAt`,
    `EV`.`PR_ID_wasPlayed`,
    `kETY_of`.`ETY_Checksum` AS `of_ETY_Checksum`,
    `kETY_of`.`ETY_EventType` AS `of_ETY_EventType`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_ID`,
    `DAT`.`EV_DAT_PositedAt`,
    `DAT`.`EV_DAT_Who`,
    `DAT`.`EV_DAT_Confidence`,
    `DAT`.`EV_DAT_Stance`,
    `DAT`.`EV_DAT_Event_Date`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Who`,
    `AUD`.`EV_AUD_Confidence`,
    `AUD`.`EV_AUD_Stance`,
    `AUD`.`EV_AUD_Event_Audience`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Who`,
    `REV`.`EV_REV_Confidence`,
    `REV`.`EV_REV_Stance`,
    `REV`.`EV_REV_Event_Revenue`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ID`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_PositedAt`,
    `STA`.`EV_STA_Who`,
    `STA`.`EV_STA_Confidence`,
    `STA`.`EV_STA_Stance`,
    `STA`.`EV_STA_Event_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `UTL`.`EV_UTL_ID`,
    `UTL`.`EV_UTL_PositedAt`,
    `UTL`.`EV_UTL_Who`,
    `UTL`.`EV_UTL_Confidence`,
    `UTL`.`EV_UTL_Stance`,
    `UTL`.`EV_UTL_UTL_Utilization`,
    `UTL`.`EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ID`,
    `LVL`.`EV_LVL_ChangedAt`,
    `LVL`.`EV_LVL_PositedAt`,
    `LVL`.`EV_LVL_Who`,
    `LVL`.`EV_LVL_Confidence`,
    `LVL`.`EV_LVL_Stance`,
    `LVL`.`EV_LVL_PLV_Checksum`,
    `LVL`.`EV_LVL_PLV_ProfessionalLevel`,
    `LVL`.`EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM
    `nexuses`.`EV_Event` `EV`
CROSS JOIN
    `dw`.`_Who` positors
LEFT JOIN
    `knots`.`ETY_EventType` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_DAT_EV_ID`,
        y.`EV_DAT_Who`,
        any_value(y.`Metadata_EV_DAT`) AS `Metadata_EV_DAT`,
        any_value(y.`EV_DAT_ID`) AS `EV_DAT_ID`,
        any_value(y.`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
        any_value(y.`EV_DAT_Confidence`) AS `EV_DAT_Confidence`,
        any_value(y.`EV_DAT_Stance`) AS `EV_DAT_Stance`,
        any_value(y.`EV_DAT_Event_Date`) AS `EV_DAT_Event_Date`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_DAT_Who`, x.`EV_DAT_EV_ID`
                ORDER BY
                    x.`EV_DAT_PositedAt` DESC,
                    x.`EV_DAT_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_DAT_ID`,
                p.`EV_DAT_EV_ID`,
                p.`EV_DAT_Event_Date`,
                a.`Metadata_EV_DAT`,
                a.`EV_DAT_Who`,
                a.`EV_DAT_PositedAt`,
                a.`EV_DAT_Confidence`,
                a.`EV_DAT_Stance`
            FROM
                `attributes`.`EV_DAT_Event_Date_Fact` p
            JOIN (
                SELECT
                    `EV_DAT_ID`,
                    `EV_DAT_Who`,
                    max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
                    max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
                    max_by(`EV_DAT_Confidence`, `EV_DAT_PositedAt`) AS `EV_DAT_Confidence`,
                    max_by(`EV_DAT_Stance`, `EV_DAT_PositedAt`) AS `EV_DAT_Stance`
                FROM
                    `attributes`.`EV_DAT_Event_Date_Meta`
                GROUP BY
                    `EV_DAT_ID`,
                    `EV_DAT_Who`
            ) a
            ON
                a.`EV_DAT_ID` = p.`EV_DAT_ID`
        ) x
        WHERE
            x.`EV_DAT_Stance` = COALESCE('+', x.`EV_DAT_Stance`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_DAT_EV_ID`,
        y.`EV_DAT_Who`
) `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
AND
    `DAT`.`EV_DAT_Who` = positors.`Who`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_AUD_EV_ID`,
        y.`EV_AUD_Who`,
        any_value(y.`Metadata_EV_AUD`) AS `Metadata_EV_AUD`,
        any_value(y.`EV_AUD_ID`) AS `EV_AUD_ID`,
        any_value(y.`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
        any_value(y.`EV_AUD_Confidence`) AS `EV_AUD_Confidence`,
        any_value(y.`EV_AUD_Stance`) AS `EV_AUD_Stance`,
        any_value(y.`EV_AUD_Event_Audience`) AS `EV_AUD_Event_Audience`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_AUD_Who`, x.`EV_AUD_EV_ID`
                ORDER BY
                    x.`EV_AUD_PositedAt` DESC,
                    x.`EV_AUD_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_AUD_ID`,
                p.`EV_AUD_EV_ID`,
                p.`EV_AUD_Event_Audience`,
                a.`Metadata_EV_AUD`,
                a.`EV_AUD_Who`,
                a.`EV_AUD_PositedAt`,
                a.`EV_AUD_Confidence`,
                a.`EV_AUD_Stance`
            FROM
                `attributes`.`EV_AUD_Event_Audience_Fact` p
            JOIN (
                SELECT
                    `EV_AUD_ID`,
                    `EV_AUD_Who`,
                    max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
                    max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
                    max_by(`EV_AUD_Confidence`, `EV_AUD_PositedAt`) AS `EV_AUD_Confidence`,
                    max_by(`EV_AUD_Stance`, `EV_AUD_PositedAt`) AS `EV_AUD_Stance`
                FROM
                    `attributes`.`EV_AUD_Event_Audience_Meta`
                GROUP BY
                    `EV_AUD_ID`,
                    `EV_AUD_Who`
            ) a
            ON
                a.`EV_AUD_ID` = p.`EV_AUD_ID`
        ) x
        WHERE
            x.`EV_AUD_Stance` = COALESCE('+', x.`EV_AUD_Stance`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_AUD_EV_ID`,
        y.`EV_AUD_Who`
) `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
AND
    `AUD`.`EV_AUD_Who` = positors.`Who`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_REV_EV_ID`,
        y.`EV_REV_Who`,
        any_value(y.`Metadata_EV_REV`) AS `Metadata_EV_REV`,
        any_value(y.`EV_REV_ID`) AS `EV_REV_ID`,
        any_value(y.`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
        any_value(y.`EV_REV_Confidence`) AS `EV_REV_Confidence`,
        any_value(y.`EV_REV_Stance`) AS `EV_REV_Stance`,
        any_value(y.`EV_REV_Event_Revenue`) AS `EV_REV_Event_Revenue`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_REV_Who`, x.`EV_REV_EV_ID`
                ORDER BY
                    x.`EV_REV_PositedAt` DESC,
                    x.`EV_REV_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_REV_ID`,
                p.`EV_REV_EV_ID`,
                p.`EV_REV_Event_Revenue`,
                a.`Metadata_EV_REV`,
                a.`EV_REV_Who`,
                a.`EV_REV_PositedAt`,
                a.`EV_REV_Confidence`,
                a.`EV_REV_Stance`
            FROM
                `attributes`.`EV_REV_Event_Revenue_Fact` p
            JOIN (
                SELECT
                    `EV_REV_ID`,
                    `EV_REV_Who`,
                    max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
                    max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
                    max_by(`EV_REV_Confidence`, `EV_REV_PositedAt`) AS `EV_REV_Confidence`,
                    max_by(`EV_REV_Stance`, `EV_REV_PositedAt`) AS `EV_REV_Stance`
                FROM
                    `attributes`.`EV_REV_Event_Revenue_Meta`
                GROUP BY
                    `EV_REV_ID`,
                    `EV_REV_Who`
            ) a
            ON
                a.`EV_REV_ID` = p.`EV_REV_ID`
        ) x
        WHERE
            x.`EV_REV_Stance` = COALESCE('+', x.`EV_REV_Stance`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_REV_EV_ID`,
        y.`EV_REV_Who`
) `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
AND
    `REV`.`EV_REV_Who` = positors.`Who`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_STA_EV_ID`,
        y.`EV_STA_Who`,
        any_value(y.`Metadata_EV_STA`) AS `Metadata_EV_STA`,
        any_value(y.`EV_STA_ID`) AS `EV_STA_ID`,
        any_value(y.`EV_STA_ChangedAt`) AS `EV_STA_ChangedAt`,
        any_value(y.`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
        any_value(y.`EV_STA_Confidence`) AS `EV_STA_Confidence`,
        any_value(y.`EV_STA_Stance`) AS `EV_STA_Stance`,
        any_value(y.`EV_STA_Event_Status`) AS `EV_STA_Event_Status`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_STA_Who`, x.`EV_STA_EV_ID`
                ORDER BY
                    x.`EV_STA_ChangedAt` DESC,
                    x.`EV_STA_PositedAt` DESC,
                    x.`EV_STA_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_STA_ID`,
                p.`EV_STA_EV_ID`,
                p.`EV_STA_ChangedAt`,
                p.`EV_STA_Event_Status`,
                a.`Metadata_EV_STA`,
                a.`EV_STA_Who`,
                a.`EV_STA_PositedAt`,
                a.`EV_STA_Confidence`,
                a.`EV_STA_Stance`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`EV_STA_Stance` <> '?', p.`EV_STA_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`EV_STA_Who`, p.`EV_STA_EV_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`EV_STA_Event_Status_Fact` p
            JOIN (
                SELECT
                    `EV_STA_ID`,
                    `EV_STA_Who`,
                    max(`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
                    max_by(`Metadata_EV_STA`, `EV_STA_PositedAt`) AS `Metadata_EV_STA`,
                    max_by(`EV_STA_Confidence`, `EV_STA_PositedAt`) AS `EV_STA_Confidence`,
                    max_by(`EV_STA_Stance`, `EV_STA_PositedAt`) AS `EV_STA_Stance`
                FROM
                    `attributes`.`EV_STA_Event_Status_Meta`
                GROUP BY
                    `EV_STA_ID`,
                    `EV_STA_Who`
            ) a
            ON
                a.`EV_STA_ID` = p.`EV_STA_ID`
            WHERE
                p.`EV_STA_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) x
        WHERE
            x.`EV_STA_Stance` = COALESCE('+', x.`EV_STA_Stance`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`EV_STA_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_STA_EV_ID`,
        y.`EV_STA_Who`
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
AND
    `STA`.`EV_STA_Who` = positors.`Who`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_UTL_EV_ID`,
        y.`EV_UTL_Who`,
        any_value(y.`Metadata_EV_UTL`) AS `Metadata_EV_UTL`,
        any_value(y.`EV_UTL_ID`) AS `EV_UTL_ID`,
        any_value(y.`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
        any_value(y.`EV_UTL_Confidence`) AS `EV_UTL_Confidence`,
        any_value(y.`EV_UTL_Stance`) AS `EV_UTL_Stance`,
        any_value(k.`UTL_Utilization`) AS `EV_UTL_UTL_Utilization`,
        any_value(k.`Metadata_UTL`) AS `EV_UTL_Metadata_UTL`,
        any_value(y.`EV_UTL_UTL_ID`) AS `EV_UTL_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_UTL_Who`, x.`EV_UTL_EV_ID`
                ORDER BY
                    x.`EV_UTL_PositedAt` DESC,
                    x.`EV_UTL_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_UTL_ID`,
                p.`EV_UTL_EV_ID`,
                p.`EV_UTL_UTL_ID`,
                a.`Metadata_EV_UTL`,
                a.`EV_UTL_Who`,
                a.`EV_UTL_PositedAt`,
                a.`EV_UTL_Confidence`,
                a.`EV_UTL_Stance`
            FROM
                `attributes`.`EV_UTL_Event_Utilization_Fact` p
            JOIN (
                SELECT
                    `EV_UTL_ID`,
                    `EV_UTL_Who`,
                    max(`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
                    max_by(`Metadata_EV_UTL`, `EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
                    max_by(`EV_UTL_Confidence`, `EV_UTL_PositedAt`) AS `EV_UTL_Confidence`,
                    max_by(`EV_UTL_Stance`, `EV_UTL_PositedAt`) AS `EV_UTL_Stance`
                FROM
                    `attributes`.`EV_UTL_Event_Utilization_Meta`
                GROUP BY
                    `EV_UTL_ID`,
                    `EV_UTL_Who`
            ) a
            ON
                a.`EV_UTL_ID` = p.`EV_UTL_ID`
        ) x
        WHERE
            x.`EV_UTL_Stance` = COALESCE('+', x.`EV_UTL_Stance`)
    ) y
    LEFT JOIN
        `knots`.`UTL_Utilization` k
    ON
        k.`UTL_ID` = y.`EV_UTL_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_UTL_EV_ID`,
        y.`EV_UTL_Who`
) `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
AND
    `UTL`.`EV_UTL_Who` = positors.`Who`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_LVL_EV_ID`,
        y.`EV_LVL_Who`,
        any_value(y.`Metadata_EV_LVL`) AS `Metadata_EV_LVL`,
        any_value(y.`EV_LVL_ID`) AS `EV_LVL_ID`,
        any_value(y.`EV_LVL_ChangedAt`) AS `EV_LVL_ChangedAt`,
        any_value(y.`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
        any_value(y.`EV_LVL_Confidence`) AS `EV_LVL_Confidence`,
        any_value(y.`EV_LVL_Stance`) AS `EV_LVL_Stance`,
        any_value(k.`PLV_Checksum`) AS `EV_LVL_PLV_Checksum`,
        any_value(k.`PLV_ProfessionalLevel`) AS `EV_LVL_PLV_ProfessionalLevel`,
        any_value(k.`Metadata_PLV`) AS `EV_LVL_Metadata_PLV`,
        any_value(y.`EV_LVL_PLV_ID`) AS `EV_LVL_PLV_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_LVL_Who`, x.`EV_LVL_EV_ID`
                ORDER BY
                    x.`EV_LVL_ChangedAt` DESC,
                    x.`EV_LVL_PositedAt` DESC,
                    x.`EV_LVL_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_LVL_ID`,
                p.`EV_LVL_EV_ID`,
                p.`EV_LVL_ChangedAt`,
                p.`EV_LVL_PLV_ID`,
                a.`Metadata_EV_LVL`,
                a.`EV_LVL_Who`,
                a.`EV_LVL_PositedAt`,
                a.`EV_LVL_Confidence`,
                a.`EV_LVL_Stance`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`EV_LVL_Stance` <> '?', p.`EV_LVL_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`EV_LVL_Who`, p.`EV_LVL_EV_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`EV_LVL_Event_Level_Fact` p
            JOIN (
                SELECT
                    `EV_LVL_ID`,
                    `EV_LVL_Who`,
                    max(`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
                    max_by(`Metadata_EV_LVL`, `EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
                    max_by(`EV_LVL_Confidence`, `EV_LVL_PositedAt`) AS `EV_LVL_Confidence`,
                    max_by(`EV_LVL_Stance`, `EV_LVL_PositedAt`) AS `EV_LVL_Stance`
                FROM
                    `attributes`.`EV_LVL_Event_Level_Meta`
                GROUP BY
                    `EV_LVL_ID`,
                    `EV_LVL_Who`
            ) a
            ON
                a.`EV_LVL_ID` = p.`EV_LVL_ID`
            WHERE
                p.`EV_LVL_ChangedAt` <= CAST(@changingTimepoint AS date)
        ) x
        WHERE
            x.`EV_LVL_Stance` = COALESCE('+', x.`EV_LVL_Stance`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`EV_LVL_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`PLV_ProfessionalLevel` k
    ON
        k.`PLV_ID` = y.`EV_LVL_PLV_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_LVL_EV_ID`,
        y.`EV_LVL_Who`
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
AND
    `LVL`.`EV_LVL_Who` = positors.`Who`
;
CREATE OR REPLACE VIEW `nexuses`.`nEV_Event` AS
SELECT
    positors.`Who`,
    CAST(NULL AS decimal(7,3)) AS `Confidence`,
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_wasHeldAt`,
    `EV`.`PR_ID_wasPlayed`,
    `kETY_of`.`ETY_Checksum` AS `of_ETY_Checksum`,
    `kETY_of`.`ETY_EventType` AS `of_ETY_EventType`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_ID`,
    `DAT`.`EV_DAT_PositedAt`,
    `DAT`.`EV_DAT_Who`,
    `DAT`.`EV_DAT_Confidence`,
    `DAT`.`EV_DAT_Stance`,
    `DAT`.`EV_DAT_Event_Date`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Who`,
    `AUD`.`EV_AUD_Confidence`,
    `AUD`.`EV_AUD_Stance`,
    `AUD`.`EV_AUD_Event_Audience`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Who`,
    `REV`.`EV_REV_Confidence`,
    `REV`.`EV_REV_Stance`,
    `REV`.`EV_REV_Event_Revenue`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ID`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_PositedAt`,
    `STA`.`EV_STA_Who`,
    `STA`.`EV_STA_Confidence`,
    `STA`.`EV_STA_Stance`,
    `STA`.`EV_STA_Event_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `UTL`.`EV_UTL_ID`,
    `UTL`.`EV_UTL_PositedAt`,
    `UTL`.`EV_UTL_Who`,
    `UTL`.`EV_UTL_Confidence`,
    `UTL`.`EV_UTL_Stance`,
    `UTL`.`EV_UTL_UTL_Utilization`,
    `UTL`.`EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ID`,
    `LVL`.`EV_LVL_ChangedAt`,
    `LVL`.`EV_LVL_PositedAt`,
    `LVL`.`EV_LVL_Who`,
    `LVL`.`EV_LVL_Confidence`,
    `LVL`.`EV_LVL_Stance`,
    `LVL`.`EV_LVL_PLV_Checksum`,
    `LVL`.`EV_LVL_PLV_ProfessionalLevel`,
    `LVL`.`EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM
    `nexuses`.`EV_Event` `EV`
CROSS JOIN
    `dw`.`_Who` positors
LEFT JOIN
    `knots`.`ETY_EventType` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_DAT_EV_ID`,
        y.`EV_DAT_Who`,
        any_value(y.`Metadata_EV_DAT`) AS `Metadata_EV_DAT`,
        any_value(y.`EV_DAT_ID`) AS `EV_DAT_ID`,
        any_value(y.`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
        any_value(y.`EV_DAT_Confidence`) AS `EV_DAT_Confidence`,
        any_value(y.`EV_DAT_Stance`) AS `EV_DAT_Stance`,
        any_value(y.`EV_DAT_Event_Date`) AS `EV_DAT_Event_Date`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_DAT_Who`, x.`EV_DAT_EV_ID`
                ORDER BY
                    x.`EV_DAT_PositedAt` DESC,
                    x.`EV_DAT_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_DAT_ID`,
                p.`EV_DAT_EV_ID`,
                p.`EV_DAT_Event_Date`,
                a.`Metadata_EV_DAT`,
                a.`EV_DAT_Who`,
                a.`EV_DAT_PositedAt`,
                a.`EV_DAT_Confidence`,
                a.`EV_DAT_Stance`
            FROM
                `attributes`.`EV_DAT_Event_Date_Fact` p
            JOIN (
                SELECT
                    `EV_DAT_ID`,
                    `EV_DAT_Who`,
                    max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
                    max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
                    max_by(`EV_DAT_Confidence`, `EV_DAT_PositedAt`) AS `EV_DAT_Confidence`,
                    max_by(`EV_DAT_Stance`, `EV_DAT_PositedAt`) AS `EV_DAT_Stance`
                FROM
                    `attributes`.`EV_DAT_Event_Date_Meta`
                GROUP BY
                    `EV_DAT_ID`,
                    `EV_DAT_Who`
            ) a
            ON
                a.`EV_DAT_ID` = p.`EV_DAT_ID`
        ) x
        WHERE
            x.`EV_DAT_Stance` = COALESCE('+', x.`EV_DAT_Stance`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_DAT_EV_ID`,
        y.`EV_DAT_Who`
) `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
AND
    `DAT`.`EV_DAT_Who` = positors.`Who`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_AUD_EV_ID`,
        y.`EV_AUD_Who`,
        any_value(y.`Metadata_EV_AUD`) AS `Metadata_EV_AUD`,
        any_value(y.`EV_AUD_ID`) AS `EV_AUD_ID`,
        any_value(y.`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
        any_value(y.`EV_AUD_Confidence`) AS `EV_AUD_Confidence`,
        any_value(y.`EV_AUD_Stance`) AS `EV_AUD_Stance`,
        any_value(y.`EV_AUD_Event_Audience`) AS `EV_AUD_Event_Audience`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_AUD_Who`, x.`EV_AUD_EV_ID`
                ORDER BY
                    x.`EV_AUD_PositedAt` DESC,
                    x.`EV_AUD_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_AUD_ID`,
                p.`EV_AUD_EV_ID`,
                p.`EV_AUD_Event_Audience`,
                a.`Metadata_EV_AUD`,
                a.`EV_AUD_Who`,
                a.`EV_AUD_PositedAt`,
                a.`EV_AUD_Confidence`,
                a.`EV_AUD_Stance`
            FROM
                `attributes`.`EV_AUD_Event_Audience_Fact` p
            JOIN (
                SELECT
                    `EV_AUD_ID`,
                    `EV_AUD_Who`,
                    max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
                    max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
                    max_by(`EV_AUD_Confidence`, `EV_AUD_PositedAt`) AS `EV_AUD_Confidence`,
                    max_by(`EV_AUD_Stance`, `EV_AUD_PositedAt`) AS `EV_AUD_Stance`
                FROM
                    `attributes`.`EV_AUD_Event_Audience_Meta`
                GROUP BY
                    `EV_AUD_ID`,
                    `EV_AUD_Who`
            ) a
            ON
                a.`EV_AUD_ID` = p.`EV_AUD_ID`
        ) x
        WHERE
            x.`EV_AUD_Stance` = COALESCE('+', x.`EV_AUD_Stance`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_AUD_EV_ID`,
        y.`EV_AUD_Who`
) `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
AND
    `AUD`.`EV_AUD_Who` = positors.`Who`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_REV_EV_ID`,
        y.`EV_REV_Who`,
        any_value(y.`Metadata_EV_REV`) AS `Metadata_EV_REV`,
        any_value(y.`EV_REV_ID`) AS `EV_REV_ID`,
        any_value(y.`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
        any_value(y.`EV_REV_Confidence`) AS `EV_REV_Confidence`,
        any_value(y.`EV_REV_Stance`) AS `EV_REV_Stance`,
        any_value(y.`EV_REV_Event_Revenue`) AS `EV_REV_Event_Revenue`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_REV_Who`, x.`EV_REV_EV_ID`
                ORDER BY
                    x.`EV_REV_PositedAt` DESC,
                    x.`EV_REV_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_REV_ID`,
                p.`EV_REV_EV_ID`,
                p.`EV_REV_Event_Revenue`,
                a.`Metadata_EV_REV`,
                a.`EV_REV_Who`,
                a.`EV_REV_PositedAt`,
                a.`EV_REV_Confidence`,
                a.`EV_REV_Stance`
            FROM
                `attributes`.`EV_REV_Event_Revenue_Fact` p
            JOIN (
                SELECT
                    `EV_REV_ID`,
                    `EV_REV_Who`,
                    max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
                    max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
                    max_by(`EV_REV_Confidence`, `EV_REV_PositedAt`) AS `EV_REV_Confidence`,
                    max_by(`EV_REV_Stance`, `EV_REV_PositedAt`) AS `EV_REV_Stance`
                FROM
                    `attributes`.`EV_REV_Event_Revenue_Meta`
                GROUP BY
                    `EV_REV_ID`,
                    `EV_REV_Who`
            ) a
            ON
                a.`EV_REV_ID` = p.`EV_REV_ID`
        ) x
        WHERE
            x.`EV_REV_Stance` = COALESCE('+', x.`EV_REV_Stance`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_REV_EV_ID`,
        y.`EV_REV_Who`
) `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
AND
    `REV`.`EV_REV_Who` = positors.`Who`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_STA_EV_ID`,
        y.`EV_STA_Who`,
        any_value(y.`Metadata_EV_STA`) AS `Metadata_EV_STA`,
        any_value(y.`EV_STA_ID`) AS `EV_STA_ID`,
        any_value(y.`EV_STA_ChangedAt`) AS `EV_STA_ChangedAt`,
        any_value(y.`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
        any_value(y.`EV_STA_Confidence`) AS `EV_STA_Confidence`,
        any_value(y.`EV_STA_Stance`) AS `EV_STA_Stance`,
        any_value(y.`EV_STA_Event_Status`) AS `EV_STA_Event_Status`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_STA_Who`, x.`EV_STA_EV_ID`
                ORDER BY
                    x.`EV_STA_ChangedAt` DESC,
                    x.`EV_STA_PositedAt` DESC,
                    x.`EV_STA_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_STA_ID`,
                p.`EV_STA_EV_ID`,
                p.`EV_STA_ChangedAt`,
                p.`EV_STA_Event_Status`,
                a.`Metadata_EV_STA`,
                a.`EV_STA_Who`,
                a.`EV_STA_PositedAt`,
                a.`EV_STA_Confidence`,
                a.`EV_STA_Stance`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`EV_STA_Stance` <> '?', p.`EV_STA_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`EV_STA_Who`, p.`EV_STA_EV_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`EV_STA_Event_Status_Fact` p
            JOIN (
                SELECT
                    `EV_STA_ID`,
                    `EV_STA_Who`,
                    max(`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
                    max_by(`Metadata_EV_STA`, `EV_STA_PositedAt`) AS `Metadata_EV_STA`,
                    max_by(`EV_STA_Confidence`, `EV_STA_PositedAt`) AS `EV_STA_Confidence`,
                    max_by(`EV_STA_Stance`, `EV_STA_PositedAt`) AS `EV_STA_Stance`
                FROM
                    `attributes`.`EV_STA_Event_Status_Meta`
                GROUP BY
                    `EV_STA_ID`,
                    `EV_STA_Who`
            ) a
            ON
                a.`EV_STA_ID` = p.`EV_STA_ID`
            WHERE
                p.`EV_STA_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        ) x
        WHERE
            x.`EV_STA_Stance` = COALESCE('+', x.`EV_STA_Stance`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`EV_STA_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_STA_EV_ID`,
        y.`EV_STA_Who`
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
AND
    `STA`.`EV_STA_Who` = positors.`Who`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_UTL_EV_ID`,
        y.`EV_UTL_Who`,
        any_value(y.`Metadata_EV_UTL`) AS `Metadata_EV_UTL`,
        any_value(y.`EV_UTL_ID`) AS `EV_UTL_ID`,
        any_value(y.`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
        any_value(y.`EV_UTL_Confidence`) AS `EV_UTL_Confidence`,
        any_value(y.`EV_UTL_Stance`) AS `EV_UTL_Stance`,
        any_value(k.`UTL_Utilization`) AS `EV_UTL_UTL_Utilization`,
        any_value(k.`Metadata_UTL`) AS `EV_UTL_Metadata_UTL`,
        any_value(y.`EV_UTL_UTL_ID`) AS `EV_UTL_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_UTL_Who`, x.`EV_UTL_EV_ID`
                ORDER BY
                    x.`EV_UTL_PositedAt` DESC,
                    x.`EV_UTL_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_UTL_ID`,
                p.`EV_UTL_EV_ID`,
                p.`EV_UTL_UTL_ID`,
                a.`Metadata_EV_UTL`,
                a.`EV_UTL_Who`,
                a.`EV_UTL_PositedAt`,
                a.`EV_UTL_Confidence`,
                a.`EV_UTL_Stance`
            FROM
                `attributes`.`EV_UTL_Event_Utilization_Fact` p
            JOIN (
                SELECT
                    `EV_UTL_ID`,
                    `EV_UTL_Who`,
                    max(`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
                    max_by(`Metadata_EV_UTL`, `EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
                    max_by(`EV_UTL_Confidence`, `EV_UTL_PositedAt`) AS `EV_UTL_Confidence`,
                    max_by(`EV_UTL_Stance`, `EV_UTL_PositedAt`) AS `EV_UTL_Stance`
                FROM
                    `attributes`.`EV_UTL_Event_Utilization_Meta`
                GROUP BY
                    `EV_UTL_ID`,
                    `EV_UTL_Who`
            ) a
            ON
                a.`EV_UTL_ID` = p.`EV_UTL_ID`
        ) x
        WHERE
            x.`EV_UTL_Stance` = COALESCE('+', x.`EV_UTL_Stance`)
    ) y
    LEFT JOIN
        `knots`.`UTL_Utilization` k
    ON
        k.`UTL_ID` = y.`EV_UTL_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_UTL_EV_ID`,
        y.`EV_UTL_Who`
) `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
AND
    `UTL`.`EV_UTL_Who` = positors.`Who`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_LVL_EV_ID`,
        y.`EV_LVL_Who`,
        any_value(y.`Metadata_EV_LVL`) AS `Metadata_EV_LVL`,
        any_value(y.`EV_LVL_ID`) AS `EV_LVL_ID`,
        any_value(y.`EV_LVL_ChangedAt`) AS `EV_LVL_ChangedAt`,
        any_value(y.`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
        any_value(y.`EV_LVL_Confidence`) AS `EV_LVL_Confidence`,
        any_value(y.`EV_LVL_Stance`) AS `EV_LVL_Stance`,
        any_value(k.`PLV_Checksum`) AS `EV_LVL_PLV_Checksum`,
        any_value(k.`PLV_ProfessionalLevel`) AS `EV_LVL_PLV_ProfessionalLevel`,
        any_value(k.`Metadata_PLV`) AS `EV_LVL_Metadata_PLV`,
        any_value(y.`EV_LVL_PLV_ID`) AS `EV_LVL_PLV_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_LVL_Who`, x.`EV_LVL_EV_ID`
                ORDER BY
                    x.`EV_LVL_ChangedAt` DESC,
                    x.`EV_LVL_PositedAt` DESC,
                    x.`EV_LVL_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_LVL_ID`,
                p.`EV_LVL_EV_ID`,
                p.`EV_LVL_ChangedAt`,
                p.`EV_LVL_PLV_ID`,
                a.`Metadata_EV_LVL`,
                a.`EV_LVL_Who`,
                a.`EV_LVL_PositedAt`,
                a.`EV_LVL_Confidence`,
                a.`EV_LVL_Stance`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`EV_LVL_Stance` <> '?', p.`EV_LVL_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`EV_LVL_Who`, p.`EV_LVL_EV_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`EV_LVL_Event_Level_Fact` p
            JOIN (
                SELECT
                    `EV_LVL_ID`,
                    `EV_LVL_Who`,
                    max(`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
                    max_by(`Metadata_EV_LVL`, `EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
                    max_by(`EV_LVL_Confidence`, `EV_LVL_PositedAt`) AS `EV_LVL_Confidence`,
                    max_by(`EV_LVL_Stance`, `EV_LVL_PositedAt`) AS `EV_LVL_Stance`
                FROM
                    `attributes`.`EV_LVL_Event_Level_Meta`
                GROUP BY
                    `EV_LVL_ID`,
                    `EV_LVL_Who`
            ) a
            ON
                a.`EV_LVL_ID` = p.`EV_LVL_ID`
            WHERE
                p.`EV_LVL_ChangedAt` <= CAST(utc_timestamp() AS date)
        ) x
        WHERE
            x.`EV_LVL_Stance` = COALESCE('+', x.`EV_LVL_Stance`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`EV_LVL_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`PLV_ProfessionalLevel` k
    ON
        k.`PLV_ID` = y.`EV_LVL_PLV_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_LVL_EV_ID`,
        y.`EV_LVL_Who`
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
AND
    `LVL`.`EV_LVL_Who` = positors.`Who`
;
-- the difference perspective: each change in the interval, with what is known now to be in effect then, for each positor:
-- the posit shown at each changing time is joined with the changing time until which it holds, when the next changing
-- time with an assertion that is not a retraction is
CREATE OR REPLACE VIEW `nexuses`.`dEV_Event` AS
SELECT
    positors.`Who`,
    timepoints.`inspectedTimepoint`,
    timepoints.`mnemonic`,
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_wasHeldAt`,
    `EV`.`PR_ID_wasPlayed`,
    `kETY_of`.`ETY_Checksum` AS `of_ETY_Checksum`,
    `kETY_of`.`ETY_EventType` AS `of_ETY_EventType`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_ID`,
    `DAT`.`EV_DAT_PositedAt`,
    `DAT`.`EV_DAT_Who`,
    `DAT`.`EV_DAT_Confidence`,
    `DAT`.`EV_DAT_Stance`,
    `DAT`.`EV_DAT_Event_Date`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Who`,
    `AUD`.`EV_AUD_Confidence`,
    `AUD`.`EV_AUD_Stance`,
    `AUD`.`EV_AUD_Event_Audience`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Who`,
    `REV`.`EV_REV_Confidence`,
    `REV`.`EV_REV_Stance`,
    `REV`.`EV_REV_Event_Revenue`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ID`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_PositedAt`,
    `STA`.`EV_STA_Who`,
    `STA`.`EV_STA_Confidence`,
    `STA`.`EV_STA_Stance`,
    `STA`.`EV_STA_Event_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `UTL`.`EV_UTL_ID`,
    `UTL`.`EV_UTL_PositedAt`,
    `UTL`.`EV_UTL_Who`,
    `UTL`.`EV_UTL_Confidence`,
    `UTL`.`EV_UTL_Stance`,
    `kUTL`.`UTL_Utilization` AS `EV_UTL_UTL_Utilization`,
    `kUTL`.`Metadata_UTL` AS `EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ID`,
    `LVL`.`EV_LVL_ChangedAt`,
    `LVL`.`EV_LVL_PositedAt`,
    `LVL`.`EV_LVL_Who`,
    `LVL`.`EV_LVL_Confidence`,
    `LVL`.`EV_LVL_Stance`,
    `kLVL`.`PLV_Checksum` AS `EV_LVL_PLV_Checksum`,
    `kLVL`.`PLV_ProfessionalLevel` AS `EV_LVL_PLV_ProfessionalLevel`,
    `kLVL`.`Metadata_PLV` AS `EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM
    `dw`.`_Who` positors
JOIN (
    SELECT DISTINCT
        h.`EV_STA_Who` AS `positor`,
        h.`EV_STA_EV_ID` AS `EV_ID`,
        CAST(h.`EV_STA_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'STA' AS `mnemonic`
    FROM
        `attributes`.`EV_STA_Event_Status` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%STA%')
    AND
        h.`EV_STA_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
    UNION
    SELECT DISTINCT
        h.`EV_LVL_Who` AS `positor`,
        h.`EV_LVL_EV_ID` AS `EV_ID`,
        CAST(h.`EV_LVL_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'LVL' AS `mnemonic`
    FROM
        `attributes`.`EV_LVL_Event_Level` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%LVL%')
    AND
        h.`EV_LVL_ChangedAt` BETWEEN CAST(@intervalStart AS date) AND CAST(@intervalEnd AS date)
) timepoints
ON
    timepoints.`positor` = positors.`Who`
JOIN
    `nexuses`.`EV_Event` `EV`
ON
    `EV`.`EV_ID` = timepoints.`EV_ID`
LEFT JOIN
    `knots`.`ETY_EventType` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN (
    -- the positive posit shown for each nexus and positor
    SELECT
        x.*
    FROM (
        SELECT
            r.*,
            row_number() OVER (
                PARTITION BY r.`EV_DAT_Who`, r.`EV_DAT_EV_ID`
                ORDER BY
                    r.`EV_DAT_PositedAt` DESC,
                    r.`EV_DAT_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_DAT_ID`,
                p.`EV_DAT_EV_ID`,
                p.`EV_DAT_Event_Date`,
                a.`Metadata_EV_DAT`,
                a.`EV_DAT_Who`,
                a.`EV_DAT_PositedAt`,
                a.`EV_DAT_Confidence`,
                a.`EV_DAT_Stance`
            FROM
                `attributes`.`EV_DAT_Event_Date_Fact` p
            JOIN (
                SELECT
                    `EV_DAT_ID`,
                    `EV_DAT_Who`,
                    max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
                    max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
                    max_by(`EV_DAT_Confidence`, `EV_DAT_PositedAt`) AS `EV_DAT_Confidence`,
                    max_by(`EV_DAT_Stance`, `EV_DAT_PositedAt`) AS `EV_DAT_Stance`
                FROM
                    `attributes`.`EV_DAT_Event_Date_Meta`
                GROUP BY
                    `EV_DAT_ID`,
                    `EV_DAT_Who`
            ) a
            ON
                a.`EV_DAT_ID` = p.`EV_DAT_ID`
        ) r
        WHERE
            r.`EV_DAT_Stance` = '+'
    ) x
    WHERE
        x.`shown` = 1
) `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
AND
    `DAT`.`EV_DAT_Who` = timepoints.`positor`
LEFT JOIN (
    -- the positive posit shown for each nexus and positor
    SELECT
        x.*
    FROM (
        SELECT
            r.*,
            row_number() OVER (
                PARTITION BY r.`EV_AUD_Who`, r.`EV_AUD_EV_ID`
                ORDER BY
                    r.`EV_AUD_PositedAt` DESC,
                    r.`EV_AUD_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_AUD_ID`,
                p.`EV_AUD_EV_ID`,
                p.`EV_AUD_Event_Audience`,
                a.`Metadata_EV_AUD`,
                a.`EV_AUD_Who`,
                a.`EV_AUD_PositedAt`,
                a.`EV_AUD_Confidence`,
                a.`EV_AUD_Stance`
            FROM
                `attributes`.`EV_AUD_Event_Audience_Fact` p
            JOIN (
                SELECT
                    `EV_AUD_ID`,
                    `EV_AUD_Who`,
                    max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
                    max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
                    max_by(`EV_AUD_Confidence`, `EV_AUD_PositedAt`) AS `EV_AUD_Confidence`,
                    max_by(`EV_AUD_Stance`, `EV_AUD_PositedAt`) AS `EV_AUD_Stance`
                FROM
                    `attributes`.`EV_AUD_Event_Audience_Meta`
                GROUP BY
                    `EV_AUD_ID`,
                    `EV_AUD_Who`
            ) a
            ON
                a.`EV_AUD_ID` = p.`EV_AUD_ID`
        ) r
        WHERE
            r.`EV_AUD_Stance` = '+'
    ) x
    WHERE
        x.`shown` = 1
) `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
AND
    `AUD`.`EV_AUD_Who` = timepoints.`positor`
LEFT JOIN (
    -- the positive posit shown for each nexus and positor
    SELECT
        x.*
    FROM (
        SELECT
            r.*,
            row_number() OVER (
                PARTITION BY r.`EV_REV_Who`, r.`EV_REV_EV_ID`
                ORDER BY
                    r.`EV_REV_PositedAt` DESC,
                    r.`EV_REV_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_REV_ID`,
                p.`EV_REV_EV_ID`,
                p.`EV_REV_Event_Revenue`,
                a.`Metadata_EV_REV`,
                a.`EV_REV_Who`,
                a.`EV_REV_PositedAt`,
                a.`EV_REV_Confidence`,
                a.`EV_REV_Stance`
            FROM
                `attributes`.`EV_REV_Event_Revenue_Fact` p
            JOIN (
                SELECT
                    `EV_REV_ID`,
                    `EV_REV_Who`,
                    max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
                    max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
                    max_by(`EV_REV_Confidence`, `EV_REV_PositedAt`) AS `EV_REV_Confidence`,
                    max_by(`EV_REV_Stance`, `EV_REV_PositedAt`) AS `EV_REV_Stance`
                FROM
                    `attributes`.`EV_REV_Event_Revenue_Meta`
                GROUP BY
                    `EV_REV_ID`,
                    `EV_REV_Who`
            ) a
            ON
                a.`EV_REV_ID` = p.`EV_REV_ID`
        ) r
        WHERE
            r.`EV_REV_Stance` = '+'
    ) x
    WHERE
        x.`shown` = 1
) `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
AND
    `REV`.`EV_REV_Who` = timepoints.`positor`
LEFT JOIN (
    SELECT
        y.*,
        lead(y.`EV_STA_ChangedAt`) OVER (
            PARTITION BY y.`EV_STA_Who`, y.`EV_STA_EV_ID`
            ORDER BY y.`EV_STA_ChangedAt`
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
                    PARTITION BY r.`EV_STA_Who`, r.`EV_STA_EV_ID`, r.`EV_STA_ChangedAt`
                    ORDER BY
                        IF(r.`EV_STA_Stance` = '+', 0, 1),
                        r.`EV_STA_PositedAt` DESC,
                        r.`EV_STA_Confidence` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.`EV_STA_ID`,
                    p.`EV_STA_EV_ID`,
                    p.`EV_STA_ChangedAt`,
                    p.`EV_STA_Event_Status`,
                    a.`Metadata_EV_STA`,
                    a.`EV_STA_Who`,
                    a.`EV_STA_PositedAt`,
                    a.`EV_STA_Confidence`,
                    a.`EV_STA_Stance`
                FROM
                    `attributes`.`EV_STA_Event_Status_Fact` p
                JOIN (
                    SELECT
                        `EV_STA_ID`,
                        `EV_STA_Who`,
                        max(`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
                        max_by(`Metadata_EV_STA`, `EV_STA_PositedAt`) AS `Metadata_EV_STA`,
                        max_by(`EV_STA_Confidence`, `EV_STA_PositedAt`) AS `EV_STA_Confidence`,
                        max_by(`EV_STA_Stance`, `EV_STA_PositedAt`) AS `EV_STA_Stance`
                    FROM
                        `attributes`.`EV_STA_Event_Status_Meta`
                    GROUP BY
                        `EV_STA_ID`,
                        `EV_STA_Who`
                ) a
                ON
                    a.`EV_STA_ID` = p.`EV_STA_ID`
            ) r
            WHERE
                r.`EV_STA_Stance` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
AND
    `STA`.`EV_STA_Who` = timepoints.`positor`
AND
    `STA`.`EV_STA_Stance` = '+'
AND
    `STA`.`EV_STA_ChangedAt` <= CAST(timepoints.`inspectedTimepoint` AS datetime)
AND (
    `STA`.`until` IS NULL
OR
    `STA`.`until` > CAST(timepoints.`inspectedTimepoint` AS datetime)
)
LEFT JOIN (
    -- the positive posit shown for each nexus and positor
    SELECT
        x.*
    FROM (
        SELECT
            r.*,
            row_number() OVER (
                PARTITION BY r.`EV_UTL_Who`, r.`EV_UTL_EV_ID`
                ORDER BY
                    r.`EV_UTL_PositedAt` DESC,
                    r.`EV_UTL_Confidence` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_UTL_ID`,
                p.`EV_UTL_EV_ID`,
                p.`EV_UTL_UTL_ID`,
                a.`Metadata_EV_UTL`,
                a.`EV_UTL_Who`,
                a.`EV_UTL_PositedAt`,
                a.`EV_UTL_Confidence`,
                a.`EV_UTL_Stance`
            FROM
                `attributes`.`EV_UTL_Event_Utilization_Fact` p
            JOIN (
                SELECT
                    `EV_UTL_ID`,
                    `EV_UTL_Who`,
                    max(`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
                    max_by(`Metadata_EV_UTL`, `EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
                    max_by(`EV_UTL_Confidence`, `EV_UTL_PositedAt`) AS `EV_UTL_Confidence`,
                    max_by(`EV_UTL_Stance`, `EV_UTL_PositedAt`) AS `EV_UTL_Stance`
                FROM
                    `attributes`.`EV_UTL_Event_Utilization_Meta`
                GROUP BY
                    `EV_UTL_ID`,
                    `EV_UTL_Who`
            ) a
            ON
                a.`EV_UTL_ID` = p.`EV_UTL_ID`
        ) r
        WHERE
            r.`EV_UTL_Stance` = '+'
    ) x
    WHERE
        x.`shown` = 1
) `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
AND
    `UTL`.`EV_UTL_Who` = timepoints.`positor`
LEFT JOIN
    `knots`.`UTL_Utilization` `kUTL`
ON
    `kUTL`.`UTL_ID` = `UTL`.`EV_UTL_UTL_ID`
LEFT JOIN (
    SELECT
        y.*,
        lead(y.`EV_LVL_ChangedAt`) OVER (
            PARTITION BY y.`EV_LVL_Who`, y.`EV_LVL_EV_ID`
            ORDER BY y.`EV_LVL_ChangedAt`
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
                    PARTITION BY r.`EV_LVL_Who`, r.`EV_LVL_EV_ID`, r.`EV_LVL_ChangedAt`
                    ORDER BY
                        IF(r.`EV_LVL_Stance` = '+', 0, 1),
                        r.`EV_LVL_PositedAt` DESC,
                        r.`EV_LVL_Confidence` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.`EV_LVL_ID`,
                    p.`EV_LVL_EV_ID`,
                    p.`EV_LVL_ChangedAt`,
                    p.`EV_LVL_PLV_ID`,
                    a.`Metadata_EV_LVL`,
                    a.`EV_LVL_Who`,
                    a.`EV_LVL_PositedAt`,
                    a.`EV_LVL_Confidence`,
                    a.`EV_LVL_Stance`
                FROM
                    `attributes`.`EV_LVL_Event_Level_Fact` p
                JOIN (
                    SELECT
                        `EV_LVL_ID`,
                        `EV_LVL_Who`,
                        max(`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
                        max_by(`Metadata_EV_LVL`, `EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
                        max_by(`EV_LVL_Confidence`, `EV_LVL_PositedAt`) AS `EV_LVL_Confidence`,
                        max_by(`EV_LVL_Stance`, `EV_LVL_PositedAt`) AS `EV_LVL_Stance`
                    FROM
                        `attributes`.`EV_LVL_Event_Level_Meta`
                    GROUP BY
                        `EV_LVL_ID`,
                        `EV_LVL_Who`
                ) a
                ON
                    a.`EV_LVL_ID` = p.`EV_LVL_ID`
            ) r
            WHERE
                r.`EV_LVL_Stance` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
AND
    `LVL`.`EV_LVL_Who` = timepoints.`positor`
AND
    `LVL`.`EV_LVL_Stance` = '+'
AND
    `LVL`.`EV_LVL_ChangedAt` <= CAST(timepoints.`inspectedTimepoint` AS date)
AND (
    `LVL`.`until` IS NULL
OR
    `LVL`.`until` > CAST(timepoints.`inspectedTimepoint` AS date)
)
LEFT JOIN
    `knots`.`PLV_ProfessionalLevel` `kLVL`
ON
    `kLVL`.`PLV_ID` = `LVL`.`EV_LVL_PLV_ID`
;
