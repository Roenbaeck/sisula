-- NEXUS TEMPORAL PERSPECTIVES ----------------------------------------------------------------------------------------
--
-- Concurrent-reliance-temporal nexus perspectives: time traveling (t), latest (l), point-in-time (p), now (n) and
-- difference (d), all views. They are made as the anchor perspectives are, and read the same variables: @positor,
-- @changingTimepoint, @positingTimepoint and @assertion, and @intervalStart, @intervalEnd and @selection. The posit of an
-- attribute is found with windows and a GROUP BY, so that a query that does not use the attribute does not read it.
--
CREATE OR REPLACE VIEW `nexuses`.`tEV_Händelse` AS
SELECT
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_hölls`,
    `EV`.`PR_ID_spelades`,
    `kETY_of`.`ETY_Checksum` AS `of_ETY_Checksum`,
    `kETY_of`.`ETY_Händelsetyp` AS `of_ETY_Händelsetyp`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_ID`,
    `DAT`.`EV_DAT_PositedAt`,
    `DAT`.`EV_DAT_Positor`,
    `DAT`.`EV_DAT_Reliability`,
    `DAT`.`EV_DAT_Assertion`,
    `DAT`.`EV_DAT_Händelse_Datum`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Positor`,
    `AUD`.`EV_AUD_Reliability`,
    `AUD`.`EV_AUD_Assertion`,
    `AUD`.`EV_AUD_Händelse_Publik`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Positor`,
    `REV`.`EV_REV_Reliability`,
    `REV`.`EV_REV_Assertion`,
    `REV`.`EV_REV_Händelse_Intäkt`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ID`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_PositedAt`,
    `STA`.`EV_STA_Positor`,
    `STA`.`EV_STA_Reliability`,
    `STA`.`EV_STA_Assertion`,
    `STA`.`EV_STA_Händelse_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `UTL`.`EV_UTL_ID`,
    `UTL`.`EV_UTL_PositedAt`,
    `UTL`.`EV_UTL_Positor`,
    `UTL`.`EV_UTL_Reliability`,
    `UTL`.`EV_UTL_Assertion`,
    `UTL`.`EV_UTL_UTL_Utnyttjande`,
    `UTL`.`EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ID`,
    `LVL`.`EV_LVL_ChangedAt`,
    `LVL`.`EV_LVL_PositedAt`,
    `LVL`.`EV_LVL_Positor`,
    `LVL`.`EV_LVL_Reliability`,
    `LVL`.`EV_LVL_Assertion`,
    `LVL`.`EV_LVL_PLV_Checksum`,
    `LVL`.`EV_LVL_PLV_Yrkesnivå`,
    `LVL`.`EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM
    `nexuses`.`EV_Händelse` `EV`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN
    `knots`.`ETY_Händelsetyp` `kETY_of`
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
        any_value(y.`EV_DAT_Händelse_Datum`) AS `EV_DAT_Händelse_Datum`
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
                p.`EV_DAT_Händelse_Datum`,
                a.`Metadata_EV_DAT`,
                a.`EV_DAT_Positor`,
                a.`EV_DAT_PositedAt`,
                a.`EV_DAT_Reliability`,
                a.`EV_DAT_Assertion`
            FROM
                `attributes`.`EV_DAT_Händelse_Datum_Posit` p
            JOIN (
                SELECT
                    `EV_DAT_ID`,
                    `EV_DAT_Positor`,
                    max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
                    max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
                    max_by(`EV_DAT_Reliability`, `EV_DAT_PositedAt`) AS `EV_DAT_Reliability`,
                    max_by(`EV_DAT_Assertion`, `EV_DAT_PositedAt`) AS `EV_DAT_Assertion`
                FROM
                    `attributes`.`EV_DAT_Händelse_Datum_Annex`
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
        any_value(y.`EV_AUD_Händelse_Publik`) AS `EV_AUD_Händelse_Publik`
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
                p.`EV_AUD_Händelse_Publik`,
                a.`Metadata_EV_AUD`,
                a.`EV_AUD_Positor`,
                a.`EV_AUD_PositedAt`,
                a.`EV_AUD_Reliability`,
                a.`EV_AUD_Assertion`
            FROM
                `attributes`.`EV_AUD_Händelse_Publik_Posit` p
            JOIN (
                SELECT
                    `EV_AUD_ID`,
                    `EV_AUD_Positor`,
                    max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
                    max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
                    max_by(`EV_AUD_Reliability`, `EV_AUD_PositedAt`) AS `EV_AUD_Reliability`,
                    max_by(`EV_AUD_Assertion`, `EV_AUD_PositedAt`) AS `EV_AUD_Assertion`
                FROM
                    `attributes`.`EV_AUD_Händelse_Publik_Annex`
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
        any_value(y.`EV_REV_Händelse_Intäkt`) AS `EV_REV_Händelse_Intäkt`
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
                p.`EV_REV_Händelse_Intäkt`,
                a.`Metadata_EV_REV`,
                a.`EV_REV_Positor`,
                a.`EV_REV_PositedAt`,
                a.`EV_REV_Reliability`,
                a.`EV_REV_Assertion`
            FROM
                `attributes`.`EV_REV_Händelse_Intäkt_Posit` p
            JOIN (
                SELECT
                    `EV_REV_ID`,
                    `EV_REV_Positor`,
                    max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
                    max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
                    max_by(`EV_REV_Reliability`, `EV_REV_PositedAt`) AS `EV_REV_Reliability`,
                    max_by(`EV_REV_Assertion`, `EV_REV_PositedAt`) AS `EV_REV_Assertion`
                FROM
                    `attributes`.`EV_REV_Händelse_Intäkt_Annex`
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
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_STA_EV_ID`,
        y.`EV_STA_Positor`,
        any_value(y.`Metadata_EV_STA`) AS `Metadata_EV_STA`,
        any_value(y.`EV_STA_ID`) AS `EV_STA_ID`,
        any_value(y.`EV_STA_ChangedAt`) AS `EV_STA_ChangedAt`,
        any_value(y.`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
        any_value(y.`EV_STA_Reliability`) AS `EV_STA_Reliability`,
        any_value(y.`EV_STA_Assertion`) AS `EV_STA_Assertion`,
        any_value(y.`EV_STA_Händelse_Status`) AS `EV_STA_Händelse_Status`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_STA_Positor`, x.`EV_STA_EV_ID`
                ORDER BY
                    x.`EV_STA_ChangedAt` DESC,
                    x.`EV_STA_PositedAt` DESC,
                    x.`EV_STA_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_STA_ID`,
                p.`EV_STA_EV_ID`,
                p.`EV_STA_ChangedAt`,
                p.`EV_STA_Händelse_Status`,
                a.`Metadata_EV_STA`,
                a.`EV_STA_Positor`,
                a.`EV_STA_PositedAt`,
                a.`EV_STA_Reliability`,
                a.`EV_STA_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`EV_STA_Assertion` <> '?', p.`EV_STA_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`EV_STA_Positor`, p.`EV_STA_EV_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`EV_STA_Händelse_Status_Posit` p
            JOIN (
                SELECT
                    `EV_STA_ID`,
                    `EV_STA_Positor`,
                    max(`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
                    max_by(`Metadata_EV_STA`, `EV_STA_PositedAt`) AS `Metadata_EV_STA`,
                    max_by(`EV_STA_Reliability`, `EV_STA_PositedAt`) AS `EV_STA_Reliability`,
                    max_by(`EV_STA_Assertion`, `EV_STA_PositedAt`) AS `EV_STA_Assertion`
                FROM
                    `attributes`.`EV_STA_Händelse_Status_Annex`
                WHERE
                    `EV_STA_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `EV_STA_ID`,
                    `EV_STA_Positor`
            ) a
            ON
                a.`EV_STA_ID` = p.`EV_STA_ID`
            WHERE
                p.`EV_STA_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) x
        WHERE
            x.`EV_STA_Assertion` = COALESCE(@assertion, x.`EV_STA_Assertion`)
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
        y.`EV_STA_Positor`
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
AND
    `STA`.`EV_STA_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_UTL_EV_ID`,
        y.`EV_UTL_Positor`,
        any_value(y.`Metadata_EV_UTL`) AS `Metadata_EV_UTL`,
        any_value(y.`EV_UTL_ID`) AS `EV_UTL_ID`,
        any_value(y.`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
        any_value(y.`EV_UTL_Reliability`) AS `EV_UTL_Reliability`,
        any_value(y.`EV_UTL_Assertion`) AS `EV_UTL_Assertion`,
        any_value(k.`UTL_Utnyttjande`) AS `EV_UTL_UTL_Utnyttjande`,
        any_value(k.`Metadata_UTL`) AS `EV_UTL_Metadata_UTL`,
        any_value(y.`EV_UTL_UTL_ID`) AS `EV_UTL_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_UTL_Positor`, x.`EV_UTL_EV_ID`
                ORDER BY
                    x.`EV_UTL_PositedAt` DESC,
                    x.`EV_UTL_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_UTL_ID`,
                p.`EV_UTL_EV_ID`,
                p.`EV_UTL_UTL_ID`,
                a.`Metadata_EV_UTL`,
                a.`EV_UTL_Positor`,
                a.`EV_UTL_PositedAt`,
                a.`EV_UTL_Reliability`,
                a.`EV_UTL_Assertion`
            FROM
                `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit` p
            JOIN (
                SELECT
                    `EV_UTL_ID`,
                    `EV_UTL_Positor`,
                    max(`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
                    max_by(`Metadata_EV_UTL`, `EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
                    max_by(`EV_UTL_Reliability`, `EV_UTL_PositedAt`) AS `EV_UTL_Reliability`,
                    max_by(`EV_UTL_Assertion`, `EV_UTL_PositedAt`) AS `EV_UTL_Assertion`
                FROM
                    `attributes`.`EV_UTL_Händelse_Utnyttjande_Annex`
                WHERE
                    `EV_UTL_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `EV_UTL_ID`,
                    `EV_UTL_Positor`
            ) a
            ON
                a.`EV_UTL_ID` = p.`EV_UTL_ID`
        ) x
        WHERE
            x.`EV_UTL_Assertion` = COALESCE(@assertion, x.`EV_UTL_Assertion`)
    ) y
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = y.`EV_UTL_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_UTL_EV_ID`,
        y.`EV_UTL_Positor`
) `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
AND
    `UTL`.`EV_UTL_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_LVL_EV_ID`,
        y.`EV_LVL_Positor`,
        any_value(y.`Metadata_EV_LVL`) AS `Metadata_EV_LVL`,
        any_value(y.`EV_LVL_ID`) AS `EV_LVL_ID`,
        any_value(y.`EV_LVL_ChangedAt`) AS `EV_LVL_ChangedAt`,
        any_value(y.`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
        any_value(y.`EV_LVL_Reliability`) AS `EV_LVL_Reliability`,
        any_value(y.`EV_LVL_Assertion`) AS `EV_LVL_Assertion`,
        any_value(k.`PLV_Checksum`) AS `EV_LVL_PLV_Checksum`,
        any_value(k.`PLV_Yrkesnivå`) AS `EV_LVL_PLV_Yrkesnivå`,
        any_value(k.`Metadata_PLV`) AS `EV_LVL_Metadata_PLV`,
        any_value(y.`EV_LVL_PLV_ID`) AS `EV_LVL_PLV_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_LVL_Positor`, x.`EV_LVL_EV_ID`
                ORDER BY
                    x.`EV_LVL_ChangedAt` DESC,
                    x.`EV_LVL_PositedAt` DESC,
                    x.`EV_LVL_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_LVL_ID`,
                p.`EV_LVL_EV_ID`,
                p.`EV_LVL_ChangedAt`,
                p.`EV_LVL_PLV_ID`,
                a.`Metadata_EV_LVL`,
                a.`EV_LVL_Positor`,
                a.`EV_LVL_PositedAt`,
                a.`EV_LVL_Reliability`,
                a.`EV_LVL_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`EV_LVL_Assertion` <> '?', p.`EV_LVL_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`EV_LVL_Positor`, p.`EV_LVL_EV_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`EV_LVL_Händelse_Level_Posit` p
            JOIN (
                SELECT
                    `EV_LVL_ID`,
                    `EV_LVL_Positor`,
                    max(`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
                    max_by(`Metadata_EV_LVL`, `EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
                    max_by(`EV_LVL_Reliability`, `EV_LVL_PositedAt`) AS `EV_LVL_Reliability`,
                    max_by(`EV_LVL_Assertion`, `EV_LVL_PositedAt`) AS `EV_LVL_Assertion`
                FROM
                    `attributes`.`EV_LVL_Händelse_Level_Annex`
                WHERE
                    `EV_LVL_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `EV_LVL_ID`,
                    `EV_LVL_Positor`
            ) a
            ON
                a.`EV_LVL_ID` = p.`EV_LVL_ID`
            WHERE
                p.`EV_LVL_ChangedAt` <= CAST(@changingTimepoint AS date)
        ) x
        WHERE
            x.`EV_LVL_Assertion` = COALESCE(@assertion, x.`EV_LVL_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE(@assertion, '?') = '?'
        OR
            x.`EV_LVL_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = y.`EV_LVL_PLV_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_LVL_EV_ID`,
        y.`EV_LVL_Positor`
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
AND
    `LVL`.`EV_LVL_Positor` = positors.`Positor`
WHERE
    positors.`Positor` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `nexuses`.`lEV_Händelse` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_hölls`,
    `EV`.`PR_ID_spelades`,
    `kETY_of`.`ETY_Checksum` AS `of_ETY_Checksum`,
    `kETY_of`.`ETY_Händelsetyp` AS `of_ETY_Händelsetyp`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_ID`,
    `DAT`.`EV_DAT_PositedAt`,
    `DAT`.`EV_DAT_Positor`,
    `DAT`.`EV_DAT_Reliability`,
    `DAT`.`EV_DAT_Assertion`,
    `DAT`.`EV_DAT_Händelse_Datum`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Positor`,
    `AUD`.`EV_AUD_Reliability`,
    `AUD`.`EV_AUD_Assertion`,
    `AUD`.`EV_AUD_Händelse_Publik`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Positor`,
    `REV`.`EV_REV_Reliability`,
    `REV`.`EV_REV_Assertion`,
    `REV`.`EV_REV_Händelse_Intäkt`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ID`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_PositedAt`,
    `STA`.`EV_STA_Positor`,
    `STA`.`EV_STA_Reliability`,
    `STA`.`EV_STA_Assertion`,
    `STA`.`EV_STA_Händelse_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `UTL`.`EV_UTL_ID`,
    `UTL`.`EV_UTL_PositedAt`,
    `UTL`.`EV_UTL_Positor`,
    `UTL`.`EV_UTL_Reliability`,
    `UTL`.`EV_UTL_Assertion`,
    `UTL`.`EV_UTL_UTL_Utnyttjande`,
    `UTL`.`EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ID`,
    `LVL`.`EV_LVL_ChangedAt`,
    `LVL`.`EV_LVL_PositedAt`,
    `LVL`.`EV_LVL_Positor`,
    `LVL`.`EV_LVL_Reliability`,
    `LVL`.`EV_LVL_Assertion`,
    `LVL`.`EV_LVL_PLV_Checksum`,
    `LVL`.`EV_LVL_PLV_Yrkesnivå`,
    `LVL`.`EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM
    `nexuses`.`EV_Händelse` `EV`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN
    `knots`.`ETY_Händelsetyp` `kETY_of`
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
        any_value(y.`EV_DAT_Händelse_Datum`) AS `EV_DAT_Händelse_Datum`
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
                p.`EV_DAT_Händelse_Datum`,
                a.`Metadata_EV_DAT`,
                a.`EV_DAT_Positor`,
                a.`EV_DAT_PositedAt`,
                a.`EV_DAT_Reliability`,
                a.`EV_DAT_Assertion`
            FROM
                `attributes`.`EV_DAT_Händelse_Datum_Posit` p
            JOIN (
                SELECT
                    `EV_DAT_ID`,
                    `EV_DAT_Positor`,
                    max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
                    max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
                    max_by(`EV_DAT_Reliability`, `EV_DAT_PositedAt`) AS `EV_DAT_Reliability`,
                    max_by(`EV_DAT_Assertion`, `EV_DAT_PositedAt`) AS `EV_DAT_Assertion`
                FROM
                    `attributes`.`EV_DAT_Händelse_Datum_Annex`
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
        any_value(y.`EV_AUD_Händelse_Publik`) AS `EV_AUD_Händelse_Publik`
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
                p.`EV_AUD_Händelse_Publik`,
                a.`Metadata_EV_AUD`,
                a.`EV_AUD_Positor`,
                a.`EV_AUD_PositedAt`,
                a.`EV_AUD_Reliability`,
                a.`EV_AUD_Assertion`
            FROM
                `attributes`.`EV_AUD_Händelse_Publik_Posit` p
            JOIN (
                SELECT
                    `EV_AUD_ID`,
                    `EV_AUD_Positor`,
                    max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
                    max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
                    max_by(`EV_AUD_Reliability`, `EV_AUD_PositedAt`) AS `EV_AUD_Reliability`,
                    max_by(`EV_AUD_Assertion`, `EV_AUD_PositedAt`) AS `EV_AUD_Assertion`
                FROM
                    `attributes`.`EV_AUD_Händelse_Publik_Annex`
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
        any_value(y.`EV_REV_Händelse_Intäkt`) AS `EV_REV_Händelse_Intäkt`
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
                p.`EV_REV_Händelse_Intäkt`,
                a.`Metadata_EV_REV`,
                a.`EV_REV_Positor`,
                a.`EV_REV_PositedAt`,
                a.`EV_REV_Reliability`,
                a.`EV_REV_Assertion`
            FROM
                `attributes`.`EV_REV_Händelse_Intäkt_Posit` p
            JOIN (
                SELECT
                    `EV_REV_ID`,
                    `EV_REV_Positor`,
                    max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
                    max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
                    max_by(`EV_REV_Reliability`, `EV_REV_PositedAt`) AS `EV_REV_Reliability`,
                    max_by(`EV_REV_Assertion`, `EV_REV_PositedAt`) AS `EV_REV_Assertion`
                FROM
                    `attributes`.`EV_REV_Händelse_Intäkt_Annex`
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
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_STA_EV_ID`,
        y.`EV_STA_Positor`,
        any_value(y.`Metadata_EV_STA`) AS `Metadata_EV_STA`,
        any_value(y.`EV_STA_ID`) AS `EV_STA_ID`,
        any_value(y.`EV_STA_ChangedAt`) AS `EV_STA_ChangedAt`,
        any_value(y.`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
        any_value(y.`EV_STA_Reliability`) AS `EV_STA_Reliability`,
        any_value(y.`EV_STA_Assertion`) AS `EV_STA_Assertion`,
        any_value(y.`EV_STA_Händelse_Status`) AS `EV_STA_Händelse_Status`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_STA_Positor`, x.`EV_STA_EV_ID`
                ORDER BY
                    x.`EV_STA_ChangedAt` DESC,
                    x.`EV_STA_PositedAt` DESC,
                    x.`EV_STA_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_STA_ID`,
                p.`EV_STA_EV_ID`,
                p.`EV_STA_ChangedAt`,
                p.`EV_STA_Händelse_Status`,
                a.`Metadata_EV_STA`,
                a.`EV_STA_Positor`,
                a.`EV_STA_PositedAt`,
                a.`EV_STA_Reliability`,
                a.`EV_STA_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`EV_STA_Assertion` <> '?', p.`EV_STA_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`EV_STA_Positor`, p.`EV_STA_EV_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`EV_STA_Händelse_Status_Posit` p
            JOIN (
                SELECT
                    `EV_STA_ID`,
                    `EV_STA_Positor`,
                    max(`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
                    max_by(`Metadata_EV_STA`, `EV_STA_PositedAt`) AS `Metadata_EV_STA`,
                    max_by(`EV_STA_Reliability`, `EV_STA_PositedAt`) AS `EV_STA_Reliability`,
                    max_by(`EV_STA_Assertion`, `EV_STA_PositedAt`) AS `EV_STA_Assertion`
                FROM
                    `attributes`.`EV_STA_Händelse_Status_Annex`
                GROUP BY
                    `EV_STA_ID`,
                    `EV_STA_Positor`
            ) a
            ON
                a.`EV_STA_ID` = p.`EV_STA_ID`
        ) x
        WHERE
            x.`EV_STA_Assertion` = COALESCE('+', x.`EV_STA_Assertion`)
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
        y.`EV_STA_Positor`
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
AND
    `STA`.`EV_STA_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_UTL_EV_ID`,
        y.`EV_UTL_Positor`,
        any_value(y.`Metadata_EV_UTL`) AS `Metadata_EV_UTL`,
        any_value(y.`EV_UTL_ID`) AS `EV_UTL_ID`,
        any_value(y.`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
        any_value(y.`EV_UTL_Reliability`) AS `EV_UTL_Reliability`,
        any_value(y.`EV_UTL_Assertion`) AS `EV_UTL_Assertion`,
        any_value(k.`UTL_Utnyttjande`) AS `EV_UTL_UTL_Utnyttjande`,
        any_value(k.`Metadata_UTL`) AS `EV_UTL_Metadata_UTL`,
        any_value(y.`EV_UTL_UTL_ID`) AS `EV_UTL_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_UTL_Positor`, x.`EV_UTL_EV_ID`
                ORDER BY
                    x.`EV_UTL_PositedAt` DESC,
                    x.`EV_UTL_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_UTL_ID`,
                p.`EV_UTL_EV_ID`,
                p.`EV_UTL_UTL_ID`,
                a.`Metadata_EV_UTL`,
                a.`EV_UTL_Positor`,
                a.`EV_UTL_PositedAt`,
                a.`EV_UTL_Reliability`,
                a.`EV_UTL_Assertion`
            FROM
                `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit` p
            JOIN (
                SELECT
                    `EV_UTL_ID`,
                    `EV_UTL_Positor`,
                    max(`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
                    max_by(`Metadata_EV_UTL`, `EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
                    max_by(`EV_UTL_Reliability`, `EV_UTL_PositedAt`) AS `EV_UTL_Reliability`,
                    max_by(`EV_UTL_Assertion`, `EV_UTL_PositedAt`) AS `EV_UTL_Assertion`
                FROM
                    `attributes`.`EV_UTL_Händelse_Utnyttjande_Annex`
                GROUP BY
                    `EV_UTL_ID`,
                    `EV_UTL_Positor`
            ) a
            ON
                a.`EV_UTL_ID` = p.`EV_UTL_ID`
        ) x
        WHERE
            x.`EV_UTL_Assertion` = COALESCE('+', x.`EV_UTL_Assertion`)
    ) y
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = y.`EV_UTL_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_UTL_EV_ID`,
        y.`EV_UTL_Positor`
) `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
AND
    `UTL`.`EV_UTL_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_LVL_EV_ID`,
        y.`EV_LVL_Positor`,
        any_value(y.`Metadata_EV_LVL`) AS `Metadata_EV_LVL`,
        any_value(y.`EV_LVL_ID`) AS `EV_LVL_ID`,
        any_value(y.`EV_LVL_ChangedAt`) AS `EV_LVL_ChangedAt`,
        any_value(y.`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
        any_value(y.`EV_LVL_Reliability`) AS `EV_LVL_Reliability`,
        any_value(y.`EV_LVL_Assertion`) AS `EV_LVL_Assertion`,
        any_value(k.`PLV_Checksum`) AS `EV_LVL_PLV_Checksum`,
        any_value(k.`PLV_Yrkesnivå`) AS `EV_LVL_PLV_Yrkesnivå`,
        any_value(k.`Metadata_PLV`) AS `EV_LVL_Metadata_PLV`,
        any_value(y.`EV_LVL_PLV_ID`) AS `EV_LVL_PLV_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_LVL_Positor`, x.`EV_LVL_EV_ID`
                ORDER BY
                    x.`EV_LVL_ChangedAt` DESC,
                    x.`EV_LVL_PositedAt` DESC,
                    x.`EV_LVL_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_LVL_ID`,
                p.`EV_LVL_EV_ID`,
                p.`EV_LVL_ChangedAt`,
                p.`EV_LVL_PLV_ID`,
                a.`Metadata_EV_LVL`,
                a.`EV_LVL_Positor`,
                a.`EV_LVL_PositedAt`,
                a.`EV_LVL_Reliability`,
                a.`EV_LVL_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`EV_LVL_Assertion` <> '?', p.`EV_LVL_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`EV_LVL_Positor`, p.`EV_LVL_EV_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`EV_LVL_Händelse_Level_Posit` p
            JOIN (
                SELECT
                    `EV_LVL_ID`,
                    `EV_LVL_Positor`,
                    max(`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
                    max_by(`Metadata_EV_LVL`, `EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
                    max_by(`EV_LVL_Reliability`, `EV_LVL_PositedAt`) AS `EV_LVL_Reliability`,
                    max_by(`EV_LVL_Assertion`, `EV_LVL_PositedAt`) AS `EV_LVL_Assertion`
                FROM
                    `attributes`.`EV_LVL_Händelse_Level_Annex`
                GROUP BY
                    `EV_LVL_ID`,
                    `EV_LVL_Positor`
            ) a
            ON
                a.`EV_LVL_ID` = p.`EV_LVL_ID`
        ) x
        WHERE
            x.`EV_LVL_Assertion` = COALESCE('+', x.`EV_LVL_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`EV_LVL_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = y.`EV_LVL_PLV_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_LVL_EV_ID`,
        y.`EV_LVL_Positor`
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
AND
    `LVL`.`EV_LVL_Positor` = positors.`Positor`
;
CREATE OR REPLACE VIEW `nexuses`.`pEV_Händelse` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_hölls`,
    `EV`.`PR_ID_spelades`,
    `kETY_of`.`ETY_Checksum` AS `of_ETY_Checksum`,
    `kETY_of`.`ETY_Händelsetyp` AS `of_ETY_Händelsetyp`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_ID`,
    `DAT`.`EV_DAT_PositedAt`,
    `DAT`.`EV_DAT_Positor`,
    `DAT`.`EV_DAT_Reliability`,
    `DAT`.`EV_DAT_Assertion`,
    `DAT`.`EV_DAT_Händelse_Datum`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Positor`,
    `AUD`.`EV_AUD_Reliability`,
    `AUD`.`EV_AUD_Assertion`,
    `AUD`.`EV_AUD_Händelse_Publik`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Positor`,
    `REV`.`EV_REV_Reliability`,
    `REV`.`EV_REV_Assertion`,
    `REV`.`EV_REV_Händelse_Intäkt`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ID`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_PositedAt`,
    `STA`.`EV_STA_Positor`,
    `STA`.`EV_STA_Reliability`,
    `STA`.`EV_STA_Assertion`,
    `STA`.`EV_STA_Händelse_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `UTL`.`EV_UTL_ID`,
    `UTL`.`EV_UTL_PositedAt`,
    `UTL`.`EV_UTL_Positor`,
    `UTL`.`EV_UTL_Reliability`,
    `UTL`.`EV_UTL_Assertion`,
    `UTL`.`EV_UTL_UTL_Utnyttjande`,
    `UTL`.`EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ID`,
    `LVL`.`EV_LVL_ChangedAt`,
    `LVL`.`EV_LVL_PositedAt`,
    `LVL`.`EV_LVL_Positor`,
    `LVL`.`EV_LVL_Reliability`,
    `LVL`.`EV_LVL_Assertion`,
    `LVL`.`EV_LVL_PLV_Checksum`,
    `LVL`.`EV_LVL_PLV_Yrkesnivå`,
    `LVL`.`EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM
    `nexuses`.`EV_Händelse` `EV`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN
    `knots`.`ETY_Händelsetyp` `kETY_of`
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
        any_value(y.`EV_DAT_Händelse_Datum`) AS `EV_DAT_Händelse_Datum`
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
                p.`EV_DAT_Händelse_Datum`,
                a.`Metadata_EV_DAT`,
                a.`EV_DAT_Positor`,
                a.`EV_DAT_PositedAt`,
                a.`EV_DAT_Reliability`,
                a.`EV_DAT_Assertion`
            FROM
                `attributes`.`EV_DAT_Händelse_Datum_Posit` p
            JOIN (
                SELECT
                    `EV_DAT_ID`,
                    `EV_DAT_Positor`,
                    max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
                    max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
                    max_by(`EV_DAT_Reliability`, `EV_DAT_PositedAt`) AS `EV_DAT_Reliability`,
                    max_by(`EV_DAT_Assertion`, `EV_DAT_PositedAt`) AS `EV_DAT_Assertion`
                FROM
                    `attributes`.`EV_DAT_Händelse_Datum_Annex`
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
        any_value(y.`EV_AUD_Händelse_Publik`) AS `EV_AUD_Händelse_Publik`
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
                p.`EV_AUD_Händelse_Publik`,
                a.`Metadata_EV_AUD`,
                a.`EV_AUD_Positor`,
                a.`EV_AUD_PositedAt`,
                a.`EV_AUD_Reliability`,
                a.`EV_AUD_Assertion`
            FROM
                `attributes`.`EV_AUD_Händelse_Publik_Posit` p
            JOIN (
                SELECT
                    `EV_AUD_ID`,
                    `EV_AUD_Positor`,
                    max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
                    max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
                    max_by(`EV_AUD_Reliability`, `EV_AUD_PositedAt`) AS `EV_AUD_Reliability`,
                    max_by(`EV_AUD_Assertion`, `EV_AUD_PositedAt`) AS `EV_AUD_Assertion`
                FROM
                    `attributes`.`EV_AUD_Händelse_Publik_Annex`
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
        any_value(y.`EV_REV_Händelse_Intäkt`) AS `EV_REV_Händelse_Intäkt`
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
                p.`EV_REV_Händelse_Intäkt`,
                a.`Metadata_EV_REV`,
                a.`EV_REV_Positor`,
                a.`EV_REV_PositedAt`,
                a.`EV_REV_Reliability`,
                a.`EV_REV_Assertion`
            FROM
                `attributes`.`EV_REV_Händelse_Intäkt_Posit` p
            JOIN (
                SELECT
                    `EV_REV_ID`,
                    `EV_REV_Positor`,
                    max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
                    max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
                    max_by(`EV_REV_Reliability`, `EV_REV_PositedAt`) AS `EV_REV_Reliability`,
                    max_by(`EV_REV_Assertion`, `EV_REV_PositedAt`) AS `EV_REV_Assertion`
                FROM
                    `attributes`.`EV_REV_Händelse_Intäkt_Annex`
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
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_STA_EV_ID`,
        y.`EV_STA_Positor`,
        any_value(y.`Metadata_EV_STA`) AS `Metadata_EV_STA`,
        any_value(y.`EV_STA_ID`) AS `EV_STA_ID`,
        any_value(y.`EV_STA_ChangedAt`) AS `EV_STA_ChangedAt`,
        any_value(y.`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
        any_value(y.`EV_STA_Reliability`) AS `EV_STA_Reliability`,
        any_value(y.`EV_STA_Assertion`) AS `EV_STA_Assertion`,
        any_value(y.`EV_STA_Händelse_Status`) AS `EV_STA_Händelse_Status`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_STA_Positor`, x.`EV_STA_EV_ID`
                ORDER BY
                    x.`EV_STA_ChangedAt` DESC,
                    x.`EV_STA_PositedAt` DESC,
                    x.`EV_STA_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_STA_ID`,
                p.`EV_STA_EV_ID`,
                p.`EV_STA_ChangedAt`,
                p.`EV_STA_Händelse_Status`,
                a.`Metadata_EV_STA`,
                a.`EV_STA_Positor`,
                a.`EV_STA_PositedAt`,
                a.`EV_STA_Reliability`,
                a.`EV_STA_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`EV_STA_Assertion` <> '?', p.`EV_STA_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`EV_STA_Positor`, p.`EV_STA_EV_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`EV_STA_Händelse_Status_Posit` p
            JOIN (
                SELECT
                    `EV_STA_ID`,
                    `EV_STA_Positor`,
                    max(`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
                    max_by(`Metadata_EV_STA`, `EV_STA_PositedAt`) AS `Metadata_EV_STA`,
                    max_by(`EV_STA_Reliability`, `EV_STA_PositedAt`) AS `EV_STA_Reliability`,
                    max_by(`EV_STA_Assertion`, `EV_STA_PositedAt`) AS `EV_STA_Assertion`
                FROM
                    `attributes`.`EV_STA_Händelse_Status_Annex`
                GROUP BY
                    `EV_STA_ID`,
                    `EV_STA_Positor`
            ) a
            ON
                a.`EV_STA_ID` = p.`EV_STA_ID`
            WHERE
                p.`EV_STA_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) x
        WHERE
            x.`EV_STA_Assertion` = COALESCE('+', x.`EV_STA_Assertion`)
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
        y.`EV_STA_Positor`
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
AND
    `STA`.`EV_STA_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_UTL_EV_ID`,
        y.`EV_UTL_Positor`,
        any_value(y.`Metadata_EV_UTL`) AS `Metadata_EV_UTL`,
        any_value(y.`EV_UTL_ID`) AS `EV_UTL_ID`,
        any_value(y.`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
        any_value(y.`EV_UTL_Reliability`) AS `EV_UTL_Reliability`,
        any_value(y.`EV_UTL_Assertion`) AS `EV_UTL_Assertion`,
        any_value(k.`UTL_Utnyttjande`) AS `EV_UTL_UTL_Utnyttjande`,
        any_value(k.`Metadata_UTL`) AS `EV_UTL_Metadata_UTL`,
        any_value(y.`EV_UTL_UTL_ID`) AS `EV_UTL_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_UTL_Positor`, x.`EV_UTL_EV_ID`
                ORDER BY
                    x.`EV_UTL_PositedAt` DESC,
                    x.`EV_UTL_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_UTL_ID`,
                p.`EV_UTL_EV_ID`,
                p.`EV_UTL_UTL_ID`,
                a.`Metadata_EV_UTL`,
                a.`EV_UTL_Positor`,
                a.`EV_UTL_PositedAt`,
                a.`EV_UTL_Reliability`,
                a.`EV_UTL_Assertion`
            FROM
                `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit` p
            JOIN (
                SELECT
                    `EV_UTL_ID`,
                    `EV_UTL_Positor`,
                    max(`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
                    max_by(`Metadata_EV_UTL`, `EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
                    max_by(`EV_UTL_Reliability`, `EV_UTL_PositedAt`) AS `EV_UTL_Reliability`,
                    max_by(`EV_UTL_Assertion`, `EV_UTL_PositedAt`) AS `EV_UTL_Assertion`
                FROM
                    `attributes`.`EV_UTL_Händelse_Utnyttjande_Annex`
                GROUP BY
                    `EV_UTL_ID`,
                    `EV_UTL_Positor`
            ) a
            ON
                a.`EV_UTL_ID` = p.`EV_UTL_ID`
        ) x
        WHERE
            x.`EV_UTL_Assertion` = COALESCE('+', x.`EV_UTL_Assertion`)
    ) y
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = y.`EV_UTL_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_UTL_EV_ID`,
        y.`EV_UTL_Positor`
) `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
AND
    `UTL`.`EV_UTL_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_LVL_EV_ID`,
        y.`EV_LVL_Positor`,
        any_value(y.`Metadata_EV_LVL`) AS `Metadata_EV_LVL`,
        any_value(y.`EV_LVL_ID`) AS `EV_LVL_ID`,
        any_value(y.`EV_LVL_ChangedAt`) AS `EV_LVL_ChangedAt`,
        any_value(y.`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
        any_value(y.`EV_LVL_Reliability`) AS `EV_LVL_Reliability`,
        any_value(y.`EV_LVL_Assertion`) AS `EV_LVL_Assertion`,
        any_value(k.`PLV_Checksum`) AS `EV_LVL_PLV_Checksum`,
        any_value(k.`PLV_Yrkesnivå`) AS `EV_LVL_PLV_Yrkesnivå`,
        any_value(k.`Metadata_PLV`) AS `EV_LVL_Metadata_PLV`,
        any_value(y.`EV_LVL_PLV_ID`) AS `EV_LVL_PLV_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_LVL_Positor`, x.`EV_LVL_EV_ID`
                ORDER BY
                    x.`EV_LVL_ChangedAt` DESC,
                    x.`EV_LVL_PositedAt` DESC,
                    x.`EV_LVL_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_LVL_ID`,
                p.`EV_LVL_EV_ID`,
                p.`EV_LVL_ChangedAt`,
                p.`EV_LVL_PLV_ID`,
                a.`Metadata_EV_LVL`,
                a.`EV_LVL_Positor`,
                a.`EV_LVL_PositedAt`,
                a.`EV_LVL_Reliability`,
                a.`EV_LVL_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`EV_LVL_Assertion` <> '?', p.`EV_LVL_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`EV_LVL_Positor`, p.`EV_LVL_EV_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`EV_LVL_Händelse_Level_Posit` p
            JOIN (
                SELECT
                    `EV_LVL_ID`,
                    `EV_LVL_Positor`,
                    max(`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
                    max_by(`Metadata_EV_LVL`, `EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
                    max_by(`EV_LVL_Reliability`, `EV_LVL_PositedAt`) AS `EV_LVL_Reliability`,
                    max_by(`EV_LVL_Assertion`, `EV_LVL_PositedAt`) AS `EV_LVL_Assertion`
                FROM
                    `attributes`.`EV_LVL_Händelse_Level_Annex`
                GROUP BY
                    `EV_LVL_ID`,
                    `EV_LVL_Positor`
            ) a
            ON
                a.`EV_LVL_ID` = p.`EV_LVL_ID`
            WHERE
                p.`EV_LVL_ChangedAt` <= CAST(@changingTimepoint AS date)
        ) x
        WHERE
            x.`EV_LVL_Assertion` = COALESCE('+', x.`EV_LVL_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`EV_LVL_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = y.`EV_LVL_PLV_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_LVL_EV_ID`,
        y.`EV_LVL_Positor`
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
AND
    `LVL`.`EV_LVL_Positor` = positors.`Positor`
;
CREATE OR REPLACE VIEW `nexuses`.`nEV_Händelse` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_hölls`,
    `EV`.`PR_ID_spelades`,
    `kETY_of`.`ETY_Checksum` AS `of_ETY_Checksum`,
    `kETY_of`.`ETY_Händelsetyp` AS `of_ETY_Händelsetyp`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_ID`,
    `DAT`.`EV_DAT_PositedAt`,
    `DAT`.`EV_DAT_Positor`,
    `DAT`.`EV_DAT_Reliability`,
    `DAT`.`EV_DAT_Assertion`,
    `DAT`.`EV_DAT_Händelse_Datum`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Positor`,
    `AUD`.`EV_AUD_Reliability`,
    `AUD`.`EV_AUD_Assertion`,
    `AUD`.`EV_AUD_Händelse_Publik`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Positor`,
    `REV`.`EV_REV_Reliability`,
    `REV`.`EV_REV_Assertion`,
    `REV`.`EV_REV_Händelse_Intäkt`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ID`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_PositedAt`,
    `STA`.`EV_STA_Positor`,
    `STA`.`EV_STA_Reliability`,
    `STA`.`EV_STA_Assertion`,
    `STA`.`EV_STA_Händelse_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `UTL`.`EV_UTL_ID`,
    `UTL`.`EV_UTL_PositedAt`,
    `UTL`.`EV_UTL_Positor`,
    `UTL`.`EV_UTL_Reliability`,
    `UTL`.`EV_UTL_Assertion`,
    `UTL`.`EV_UTL_UTL_Utnyttjande`,
    `UTL`.`EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ID`,
    `LVL`.`EV_LVL_ChangedAt`,
    `LVL`.`EV_LVL_PositedAt`,
    `LVL`.`EV_LVL_Positor`,
    `LVL`.`EV_LVL_Reliability`,
    `LVL`.`EV_LVL_Assertion`,
    `LVL`.`EV_LVL_PLV_Checksum`,
    `LVL`.`EV_LVL_PLV_Yrkesnivå`,
    `LVL`.`EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM
    `nexuses`.`EV_Händelse` `EV`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN
    `knots`.`ETY_Händelsetyp` `kETY_of`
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
        any_value(y.`EV_DAT_Händelse_Datum`) AS `EV_DAT_Händelse_Datum`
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
                p.`EV_DAT_Händelse_Datum`,
                a.`Metadata_EV_DAT`,
                a.`EV_DAT_Positor`,
                a.`EV_DAT_PositedAt`,
                a.`EV_DAT_Reliability`,
                a.`EV_DAT_Assertion`
            FROM
                `attributes`.`EV_DAT_Händelse_Datum_Posit` p
            JOIN (
                SELECT
                    `EV_DAT_ID`,
                    `EV_DAT_Positor`,
                    max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
                    max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
                    max_by(`EV_DAT_Reliability`, `EV_DAT_PositedAt`) AS `EV_DAT_Reliability`,
                    max_by(`EV_DAT_Assertion`, `EV_DAT_PositedAt`) AS `EV_DAT_Assertion`
                FROM
                    `attributes`.`EV_DAT_Händelse_Datum_Annex`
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
        any_value(y.`EV_AUD_Händelse_Publik`) AS `EV_AUD_Händelse_Publik`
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
                p.`EV_AUD_Händelse_Publik`,
                a.`Metadata_EV_AUD`,
                a.`EV_AUD_Positor`,
                a.`EV_AUD_PositedAt`,
                a.`EV_AUD_Reliability`,
                a.`EV_AUD_Assertion`
            FROM
                `attributes`.`EV_AUD_Händelse_Publik_Posit` p
            JOIN (
                SELECT
                    `EV_AUD_ID`,
                    `EV_AUD_Positor`,
                    max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
                    max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
                    max_by(`EV_AUD_Reliability`, `EV_AUD_PositedAt`) AS `EV_AUD_Reliability`,
                    max_by(`EV_AUD_Assertion`, `EV_AUD_PositedAt`) AS `EV_AUD_Assertion`
                FROM
                    `attributes`.`EV_AUD_Händelse_Publik_Annex`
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
        any_value(y.`EV_REV_Händelse_Intäkt`) AS `EV_REV_Händelse_Intäkt`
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
                p.`EV_REV_Händelse_Intäkt`,
                a.`Metadata_EV_REV`,
                a.`EV_REV_Positor`,
                a.`EV_REV_PositedAt`,
                a.`EV_REV_Reliability`,
                a.`EV_REV_Assertion`
            FROM
                `attributes`.`EV_REV_Händelse_Intäkt_Posit` p
            JOIN (
                SELECT
                    `EV_REV_ID`,
                    `EV_REV_Positor`,
                    max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
                    max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
                    max_by(`EV_REV_Reliability`, `EV_REV_PositedAt`) AS `EV_REV_Reliability`,
                    max_by(`EV_REV_Assertion`, `EV_REV_PositedAt`) AS `EV_REV_Assertion`
                FROM
                    `attributes`.`EV_REV_Händelse_Intäkt_Annex`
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
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_STA_EV_ID`,
        y.`EV_STA_Positor`,
        any_value(y.`Metadata_EV_STA`) AS `Metadata_EV_STA`,
        any_value(y.`EV_STA_ID`) AS `EV_STA_ID`,
        any_value(y.`EV_STA_ChangedAt`) AS `EV_STA_ChangedAt`,
        any_value(y.`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
        any_value(y.`EV_STA_Reliability`) AS `EV_STA_Reliability`,
        any_value(y.`EV_STA_Assertion`) AS `EV_STA_Assertion`,
        any_value(y.`EV_STA_Händelse_Status`) AS `EV_STA_Händelse_Status`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_STA_Positor`, x.`EV_STA_EV_ID`
                ORDER BY
                    x.`EV_STA_ChangedAt` DESC,
                    x.`EV_STA_PositedAt` DESC,
                    x.`EV_STA_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_STA_ID`,
                p.`EV_STA_EV_ID`,
                p.`EV_STA_ChangedAt`,
                p.`EV_STA_Händelse_Status`,
                a.`Metadata_EV_STA`,
                a.`EV_STA_Positor`,
                a.`EV_STA_PositedAt`,
                a.`EV_STA_Reliability`,
                a.`EV_STA_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`EV_STA_Assertion` <> '?', p.`EV_STA_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`EV_STA_Positor`, p.`EV_STA_EV_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`EV_STA_Händelse_Status_Posit` p
            JOIN (
                SELECT
                    `EV_STA_ID`,
                    `EV_STA_Positor`,
                    max(`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
                    max_by(`Metadata_EV_STA`, `EV_STA_PositedAt`) AS `Metadata_EV_STA`,
                    max_by(`EV_STA_Reliability`, `EV_STA_PositedAt`) AS `EV_STA_Reliability`,
                    max_by(`EV_STA_Assertion`, `EV_STA_PositedAt`) AS `EV_STA_Assertion`
                FROM
                    `attributes`.`EV_STA_Händelse_Status_Annex`
                GROUP BY
                    `EV_STA_ID`,
                    `EV_STA_Positor`
            ) a
            ON
                a.`EV_STA_ID` = p.`EV_STA_ID`
            WHERE
                p.`EV_STA_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        ) x
        WHERE
            x.`EV_STA_Assertion` = COALESCE('+', x.`EV_STA_Assertion`)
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
        y.`EV_STA_Positor`
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
AND
    `STA`.`EV_STA_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_UTL_EV_ID`,
        y.`EV_UTL_Positor`,
        any_value(y.`Metadata_EV_UTL`) AS `Metadata_EV_UTL`,
        any_value(y.`EV_UTL_ID`) AS `EV_UTL_ID`,
        any_value(y.`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
        any_value(y.`EV_UTL_Reliability`) AS `EV_UTL_Reliability`,
        any_value(y.`EV_UTL_Assertion`) AS `EV_UTL_Assertion`,
        any_value(k.`UTL_Utnyttjande`) AS `EV_UTL_UTL_Utnyttjande`,
        any_value(k.`Metadata_UTL`) AS `EV_UTL_Metadata_UTL`,
        any_value(y.`EV_UTL_UTL_ID`) AS `EV_UTL_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_UTL_Positor`, x.`EV_UTL_EV_ID`
                ORDER BY
                    x.`EV_UTL_PositedAt` DESC,
                    x.`EV_UTL_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_UTL_ID`,
                p.`EV_UTL_EV_ID`,
                p.`EV_UTL_UTL_ID`,
                a.`Metadata_EV_UTL`,
                a.`EV_UTL_Positor`,
                a.`EV_UTL_PositedAt`,
                a.`EV_UTL_Reliability`,
                a.`EV_UTL_Assertion`
            FROM
                `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit` p
            JOIN (
                SELECT
                    `EV_UTL_ID`,
                    `EV_UTL_Positor`,
                    max(`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
                    max_by(`Metadata_EV_UTL`, `EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
                    max_by(`EV_UTL_Reliability`, `EV_UTL_PositedAt`) AS `EV_UTL_Reliability`,
                    max_by(`EV_UTL_Assertion`, `EV_UTL_PositedAt`) AS `EV_UTL_Assertion`
                FROM
                    `attributes`.`EV_UTL_Händelse_Utnyttjande_Annex`
                GROUP BY
                    `EV_UTL_ID`,
                    `EV_UTL_Positor`
            ) a
            ON
                a.`EV_UTL_ID` = p.`EV_UTL_ID`
        ) x
        WHERE
            x.`EV_UTL_Assertion` = COALESCE('+', x.`EV_UTL_Assertion`)
    ) y
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = y.`EV_UTL_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_UTL_EV_ID`,
        y.`EV_UTL_Positor`
) `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
AND
    `UTL`.`EV_UTL_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_LVL_EV_ID`,
        y.`EV_LVL_Positor`,
        any_value(y.`Metadata_EV_LVL`) AS `Metadata_EV_LVL`,
        any_value(y.`EV_LVL_ID`) AS `EV_LVL_ID`,
        any_value(y.`EV_LVL_ChangedAt`) AS `EV_LVL_ChangedAt`,
        any_value(y.`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
        any_value(y.`EV_LVL_Reliability`) AS `EV_LVL_Reliability`,
        any_value(y.`EV_LVL_Assertion`) AS `EV_LVL_Assertion`,
        any_value(k.`PLV_Checksum`) AS `EV_LVL_PLV_Checksum`,
        any_value(k.`PLV_Yrkesnivå`) AS `EV_LVL_PLV_Yrkesnivå`,
        any_value(k.`Metadata_PLV`) AS `EV_LVL_Metadata_PLV`,
        any_value(y.`EV_LVL_PLV_ID`) AS `EV_LVL_PLV_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_LVL_Positor`, x.`EV_LVL_EV_ID`
                ORDER BY
                    x.`EV_LVL_ChangedAt` DESC,
                    x.`EV_LVL_PositedAt` DESC,
                    x.`EV_LVL_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_LVL_ID`,
                p.`EV_LVL_EV_ID`,
                p.`EV_LVL_ChangedAt`,
                p.`EV_LVL_PLV_ID`,
                a.`Metadata_EV_LVL`,
                a.`EV_LVL_Positor`,
                a.`EV_LVL_PositedAt`,
                a.`EV_LVL_Reliability`,
                a.`EV_LVL_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`EV_LVL_Assertion` <> '?', p.`EV_LVL_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`EV_LVL_Positor`, p.`EV_LVL_EV_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`EV_LVL_Händelse_Level_Posit` p
            JOIN (
                SELECT
                    `EV_LVL_ID`,
                    `EV_LVL_Positor`,
                    max(`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
                    max_by(`Metadata_EV_LVL`, `EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
                    max_by(`EV_LVL_Reliability`, `EV_LVL_PositedAt`) AS `EV_LVL_Reliability`,
                    max_by(`EV_LVL_Assertion`, `EV_LVL_PositedAt`) AS `EV_LVL_Assertion`
                FROM
                    `attributes`.`EV_LVL_Händelse_Level_Annex`
                GROUP BY
                    `EV_LVL_ID`,
                    `EV_LVL_Positor`
            ) a
            ON
                a.`EV_LVL_ID` = p.`EV_LVL_ID`
            WHERE
                p.`EV_LVL_ChangedAt` <= CAST(utc_timestamp() AS date)
        ) x
        WHERE
            x.`EV_LVL_Assertion` = COALESCE('+', x.`EV_LVL_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`EV_LVL_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = y.`EV_LVL_PLV_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_LVL_EV_ID`,
        y.`EV_LVL_Positor`
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
AND
    `LVL`.`EV_LVL_Positor` = positors.`Positor`
;
-- the difference perspective: each change in the interval, with what is known now to be in effect then, for each positor:
-- the posit shown at each changing time is joined with the changing time until which it holds, when the next changing
-- time with an assertion that is not a retraction is
CREATE OR REPLACE VIEW `nexuses`.`dEV_Händelse` AS
SELECT
    positors.`Positor`,
    timepoints.`inspectedTimepoint`,
    timepoints.`mnemonic`,
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_hölls`,
    `EV`.`PR_ID_spelades`,
    `kETY_of`.`ETY_Checksum` AS `of_ETY_Checksum`,
    `kETY_of`.`ETY_Händelsetyp` AS `of_ETY_Händelsetyp`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_ID`,
    `DAT`.`EV_DAT_PositedAt`,
    `DAT`.`EV_DAT_Positor`,
    `DAT`.`EV_DAT_Reliability`,
    `DAT`.`EV_DAT_Assertion`,
    `DAT`.`EV_DAT_Händelse_Datum`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Positor`,
    `AUD`.`EV_AUD_Reliability`,
    `AUD`.`EV_AUD_Assertion`,
    `AUD`.`EV_AUD_Händelse_Publik`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Positor`,
    `REV`.`EV_REV_Reliability`,
    `REV`.`EV_REV_Assertion`,
    `REV`.`EV_REV_Händelse_Intäkt`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ID`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_PositedAt`,
    `STA`.`EV_STA_Positor`,
    `STA`.`EV_STA_Reliability`,
    `STA`.`EV_STA_Assertion`,
    `STA`.`EV_STA_Händelse_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `UTL`.`EV_UTL_ID`,
    `UTL`.`EV_UTL_PositedAt`,
    `UTL`.`EV_UTL_Positor`,
    `UTL`.`EV_UTL_Reliability`,
    `UTL`.`EV_UTL_Assertion`,
    `kUTL`.`UTL_Utnyttjande` AS `EV_UTL_UTL_Utnyttjande`,
    `kUTL`.`Metadata_UTL` AS `EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ID`,
    `LVL`.`EV_LVL_ChangedAt`,
    `LVL`.`EV_LVL_PositedAt`,
    `LVL`.`EV_LVL_Positor`,
    `LVL`.`EV_LVL_Reliability`,
    `LVL`.`EV_LVL_Assertion`,
    `kLVL`.`PLV_Checksum` AS `EV_LVL_PLV_Checksum`,
    `kLVL`.`PLV_Yrkesnivå` AS `EV_LVL_PLV_Yrkesnivå`,
    `kLVL`.`Metadata_PLV` AS `EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM
    `dw`.`_Positor` positors
JOIN (
    SELECT DISTINCT
        h.`EV_STA_Positor` AS `positor`,
        h.`EV_STA_EV_ID` AS `EV_ID`,
        CAST(h.`EV_STA_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'STA' AS `mnemonic`
    FROM
        `attributes`.`EV_STA_Händelse_Status` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%STA%')
    AND
        h.`EV_STA_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
    UNION
    SELECT DISTINCT
        h.`EV_LVL_Positor` AS `positor`,
        h.`EV_LVL_EV_ID` AS `EV_ID`,
        CAST(h.`EV_LVL_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'LVL' AS `mnemonic`
    FROM
        `attributes`.`EV_LVL_Händelse_Level` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%LVL%')
    AND
        h.`EV_LVL_ChangedAt` BETWEEN CAST(@intervalStart AS date) AND CAST(@intervalEnd AS date)
) timepoints
ON
    timepoints.`positor` = positors.`Positor`
JOIN
    `nexuses`.`EV_Händelse` `EV`
ON
    `EV`.`EV_ID` = timepoints.`EV_ID`
LEFT JOIN
    `knots`.`ETY_Händelsetyp` `kETY_of`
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
                PARTITION BY r.`EV_DAT_Positor`, r.`EV_DAT_EV_ID`
                ORDER BY
                    r.`EV_DAT_PositedAt` DESC,
                    r.`EV_DAT_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_DAT_ID`,
                p.`EV_DAT_EV_ID`,
                p.`EV_DAT_Händelse_Datum`,
                a.`Metadata_EV_DAT`,
                a.`EV_DAT_Positor`,
                a.`EV_DAT_PositedAt`,
                a.`EV_DAT_Reliability`,
                a.`EV_DAT_Assertion`
            FROM
                `attributes`.`EV_DAT_Händelse_Datum_Posit` p
            JOIN (
                SELECT
                    `EV_DAT_ID`,
                    `EV_DAT_Positor`,
                    max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
                    max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
                    max_by(`EV_DAT_Reliability`, `EV_DAT_PositedAt`) AS `EV_DAT_Reliability`,
                    max_by(`EV_DAT_Assertion`, `EV_DAT_PositedAt`) AS `EV_DAT_Assertion`
                FROM
                    `attributes`.`EV_DAT_Händelse_Datum_Annex`
                GROUP BY
                    `EV_DAT_ID`,
                    `EV_DAT_Positor`
            ) a
            ON
                a.`EV_DAT_ID` = p.`EV_DAT_ID`
        ) r
        WHERE
            r.`EV_DAT_Assertion` = '+'
    ) x
    WHERE
        x.`shown` = 1
) `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
AND
    `DAT`.`EV_DAT_Positor` = timepoints.`positor`
LEFT JOIN (
    -- the positive posit shown for each nexus and positor
    SELECT
        x.*
    FROM (
        SELECT
            r.*,
            row_number() OVER (
                PARTITION BY r.`EV_AUD_Positor`, r.`EV_AUD_EV_ID`
                ORDER BY
                    r.`EV_AUD_PositedAt` DESC,
                    r.`EV_AUD_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_AUD_ID`,
                p.`EV_AUD_EV_ID`,
                p.`EV_AUD_Händelse_Publik`,
                a.`Metadata_EV_AUD`,
                a.`EV_AUD_Positor`,
                a.`EV_AUD_PositedAt`,
                a.`EV_AUD_Reliability`,
                a.`EV_AUD_Assertion`
            FROM
                `attributes`.`EV_AUD_Händelse_Publik_Posit` p
            JOIN (
                SELECT
                    `EV_AUD_ID`,
                    `EV_AUD_Positor`,
                    max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
                    max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
                    max_by(`EV_AUD_Reliability`, `EV_AUD_PositedAt`) AS `EV_AUD_Reliability`,
                    max_by(`EV_AUD_Assertion`, `EV_AUD_PositedAt`) AS `EV_AUD_Assertion`
                FROM
                    `attributes`.`EV_AUD_Händelse_Publik_Annex`
                GROUP BY
                    `EV_AUD_ID`,
                    `EV_AUD_Positor`
            ) a
            ON
                a.`EV_AUD_ID` = p.`EV_AUD_ID`
        ) r
        WHERE
            r.`EV_AUD_Assertion` = '+'
    ) x
    WHERE
        x.`shown` = 1
) `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
AND
    `AUD`.`EV_AUD_Positor` = timepoints.`positor`
LEFT JOIN (
    -- the positive posit shown for each nexus and positor
    SELECT
        x.*
    FROM (
        SELECT
            r.*,
            row_number() OVER (
                PARTITION BY r.`EV_REV_Positor`, r.`EV_REV_EV_ID`
                ORDER BY
                    r.`EV_REV_PositedAt` DESC,
                    r.`EV_REV_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_REV_ID`,
                p.`EV_REV_EV_ID`,
                p.`EV_REV_Händelse_Intäkt`,
                a.`Metadata_EV_REV`,
                a.`EV_REV_Positor`,
                a.`EV_REV_PositedAt`,
                a.`EV_REV_Reliability`,
                a.`EV_REV_Assertion`
            FROM
                `attributes`.`EV_REV_Händelse_Intäkt_Posit` p
            JOIN (
                SELECT
                    `EV_REV_ID`,
                    `EV_REV_Positor`,
                    max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
                    max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
                    max_by(`EV_REV_Reliability`, `EV_REV_PositedAt`) AS `EV_REV_Reliability`,
                    max_by(`EV_REV_Assertion`, `EV_REV_PositedAt`) AS `EV_REV_Assertion`
                FROM
                    `attributes`.`EV_REV_Händelse_Intäkt_Annex`
                GROUP BY
                    `EV_REV_ID`,
                    `EV_REV_Positor`
            ) a
            ON
                a.`EV_REV_ID` = p.`EV_REV_ID`
        ) r
        WHERE
            r.`EV_REV_Assertion` = '+'
    ) x
    WHERE
        x.`shown` = 1
) `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
AND
    `REV`.`EV_REV_Positor` = timepoints.`positor`
LEFT JOIN (
    SELECT
        y.*,
        lead(y.`EV_STA_ChangedAt`) OVER (
            PARTITION BY y.`EV_STA_Positor`, y.`EV_STA_EV_ID`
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
                    PARTITION BY r.`EV_STA_Positor`, r.`EV_STA_EV_ID`, r.`EV_STA_ChangedAt`
                    ORDER BY
                        IF(r.`EV_STA_Assertion` = '+', 0, 1),
                        r.`EV_STA_PositedAt` DESC,
                        r.`EV_STA_Reliability` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.`EV_STA_ID`,
                    p.`EV_STA_EV_ID`,
                    p.`EV_STA_ChangedAt`,
                    p.`EV_STA_Händelse_Status`,
                    a.`Metadata_EV_STA`,
                    a.`EV_STA_Positor`,
                    a.`EV_STA_PositedAt`,
                    a.`EV_STA_Reliability`,
                    a.`EV_STA_Assertion`
                FROM
                    `attributes`.`EV_STA_Händelse_Status_Posit` p
                JOIN (
                    SELECT
                        `EV_STA_ID`,
                        `EV_STA_Positor`,
                        max(`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
                        max_by(`Metadata_EV_STA`, `EV_STA_PositedAt`) AS `Metadata_EV_STA`,
                        max_by(`EV_STA_Reliability`, `EV_STA_PositedAt`) AS `EV_STA_Reliability`,
                        max_by(`EV_STA_Assertion`, `EV_STA_PositedAt`) AS `EV_STA_Assertion`
                    FROM
                        `attributes`.`EV_STA_Händelse_Status_Annex`
                    GROUP BY
                        `EV_STA_ID`,
                        `EV_STA_Positor`
                ) a
                ON
                    a.`EV_STA_ID` = p.`EV_STA_ID`
            ) r
            WHERE
                r.`EV_STA_Assertion` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
AND
    `STA`.`EV_STA_Positor` = timepoints.`positor`
AND
    `STA`.`EV_STA_Assertion` = '+'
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
                PARTITION BY r.`EV_UTL_Positor`, r.`EV_UTL_EV_ID`
                ORDER BY
                    r.`EV_UTL_PositedAt` DESC,
                    r.`EV_UTL_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_UTL_ID`,
                p.`EV_UTL_EV_ID`,
                p.`EV_UTL_UTL_ID`,
                a.`Metadata_EV_UTL`,
                a.`EV_UTL_Positor`,
                a.`EV_UTL_PositedAt`,
                a.`EV_UTL_Reliability`,
                a.`EV_UTL_Assertion`
            FROM
                `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit` p
            JOIN (
                SELECT
                    `EV_UTL_ID`,
                    `EV_UTL_Positor`,
                    max(`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
                    max_by(`Metadata_EV_UTL`, `EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
                    max_by(`EV_UTL_Reliability`, `EV_UTL_PositedAt`) AS `EV_UTL_Reliability`,
                    max_by(`EV_UTL_Assertion`, `EV_UTL_PositedAt`) AS `EV_UTL_Assertion`
                FROM
                    `attributes`.`EV_UTL_Händelse_Utnyttjande_Annex`
                GROUP BY
                    `EV_UTL_ID`,
                    `EV_UTL_Positor`
            ) a
            ON
                a.`EV_UTL_ID` = p.`EV_UTL_ID`
        ) r
        WHERE
            r.`EV_UTL_Assertion` = '+'
    ) x
    WHERE
        x.`shown` = 1
) `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
AND
    `UTL`.`EV_UTL_Positor` = timepoints.`positor`
LEFT JOIN
    `knots`.`UTL_Utnyttjande` `kUTL`
ON
    `kUTL`.`UTL_ID` = `UTL`.`EV_UTL_UTL_ID`
LEFT JOIN (
    SELECT
        y.*,
        lead(y.`EV_LVL_ChangedAt`) OVER (
            PARTITION BY y.`EV_LVL_Positor`, y.`EV_LVL_EV_ID`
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
                    PARTITION BY r.`EV_LVL_Positor`, r.`EV_LVL_EV_ID`, r.`EV_LVL_ChangedAt`
                    ORDER BY
                        IF(r.`EV_LVL_Assertion` = '+', 0, 1),
                        r.`EV_LVL_PositedAt` DESC,
                        r.`EV_LVL_Reliability` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.`EV_LVL_ID`,
                    p.`EV_LVL_EV_ID`,
                    p.`EV_LVL_ChangedAt`,
                    p.`EV_LVL_PLV_ID`,
                    a.`Metadata_EV_LVL`,
                    a.`EV_LVL_Positor`,
                    a.`EV_LVL_PositedAt`,
                    a.`EV_LVL_Reliability`,
                    a.`EV_LVL_Assertion`
                FROM
                    `attributes`.`EV_LVL_Händelse_Level_Posit` p
                JOIN (
                    SELECT
                        `EV_LVL_ID`,
                        `EV_LVL_Positor`,
                        max(`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
                        max_by(`Metadata_EV_LVL`, `EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
                        max_by(`EV_LVL_Reliability`, `EV_LVL_PositedAt`) AS `EV_LVL_Reliability`,
                        max_by(`EV_LVL_Assertion`, `EV_LVL_PositedAt`) AS `EV_LVL_Assertion`
                    FROM
                        `attributes`.`EV_LVL_Händelse_Level_Annex`
                    GROUP BY
                        `EV_LVL_ID`,
                        `EV_LVL_Positor`
                ) a
                ON
                    a.`EV_LVL_ID` = p.`EV_LVL_ID`
            ) r
            WHERE
                r.`EV_LVL_Assertion` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
AND
    `LVL`.`EV_LVL_Positor` = timepoints.`positor`
AND
    `LVL`.`EV_LVL_Assertion` = '+'
AND
    `LVL`.`EV_LVL_ChangedAt` <= CAST(timepoints.`inspectedTimepoint` AS date)
AND (
    `LVL`.`until` IS NULL
OR
    `LVL`.`until` > CAST(timepoints.`inspectedTimepoint` AS date)
)
LEFT JOIN
    `knots`.`PLV_Yrkesnivå` `kLVL`
ON
    `kLVL`.`PLV_ID` = `LVL`.`EV_LVL_PLV_ID`
;
