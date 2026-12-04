-- NEXUS TEMPORAL PERSPECTIVES ----------------------------------------------------------------------------------------
--
-- Bitemporal nexus perspectives: time traveling (t), latest (l), point-in-time (p), now (n) and difference (d), all
-- views. They are made as the anchor perspectives are, and read the same variables: @changingTimepoint and
-- @positingTimepoint, and @intervalStart, @intervalEnd and @selection. The posit of an attribute is found with GROUP BYs
-- and max_by() and not with a window, so that a query that does not use the attribute does not read it.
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
    `DAT`.`EV_DAT_Reliability`,
    `DAT`.`EV_DAT_Händelse_Datum`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Reliability`,
    `AUD`.`EV_AUD_Händelse_Publik`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Reliability`,
    `REV`.`EV_REV_Händelse_Intäkt`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ID`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_PositedAt`,
    `STA`.`EV_STA_Reliability`,
    `STA`.`EV_STA_Händelse_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `UTL`.`EV_UTL_ID`,
    `UTL`.`EV_UTL_PositedAt`,
    `UTL`.`EV_UTL_Reliability`,
    `UTL`.`EV_UTL_UTL_Utnyttjande`,
    `UTL`.`EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ID`,
    `LVL`.`EV_LVL_ChangedAt`,
    `LVL`.`EV_LVL_PositedAt`,
    `LVL`.`EV_LVL_Reliability`,
    `LVL`.`EV_LVL_PLV_Checksum`,
    `LVL`.`EV_LVL_PLV_Yrkesnivå`,
    `LVL`.`EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM
    `nexuses`.`EV_Händelse` `EV`
LEFT JOIN
    `knots`.`ETY_Händelsetyp` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_DAT_EV_ID`,
        max_by(a.`Metadata_EV_DAT`, a.`EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
        max_by(p.`EV_DAT_ID`, a.`EV_DAT_PositedAt`) AS `EV_DAT_ID`,
        max(a.`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
        max_by(a.`EV_DAT_Reliability`, a.`EV_DAT_PositedAt`) AS `EV_DAT_Reliability`,
        max_by(p.`EV_DAT_Händelse_Datum`, a.`EV_DAT_PositedAt`) AS `EV_DAT_Händelse_Datum`
    FROM
        `attributes`.`EV_DAT_Händelse_Datum_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_DAT_ID`,
            max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
            max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
            max_by(`EV_DAT_Reliability`, `EV_DAT_PositedAt`) AS `EV_DAT_Reliability`
        FROM
            `attributes`.`EV_DAT_Händelse_Datum_Annex`
        WHERE
            `EV_DAT_PositedAt` <= CAST(@positingTimepoint AS datetime)
        GROUP BY
            `EV_DAT_ID`
    ) a
    ON
        a.`EV_DAT_ID` = p.`EV_DAT_ID`
    WHERE
        a.`EV_DAT_Reliability` = 1
    GROUP BY
        p.`EV_DAT_EV_ID`
) `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_AUD_EV_ID`,
        max_by(a.`Metadata_EV_AUD`, a.`EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
        max_by(p.`EV_AUD_ID`, a.`EV_AUD_PositedAt`) AS `EV_AUD_ID`,
        max(a.`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
        max_by(a.`EV_AUD_Reliability`, a.`EV_AUD_PositedAt`) AS `EV_AUD_Reliability`,
        max_by(p.`EV_AUD_Händelse_Publik`, a.`EV_AUD_PositedAt`) AS `EV_AUD_Händelse_Publik`
    FROM
        `attributes`.`EV_AUD_Händelse_Publik_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_AUD_ID`,
            max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
            max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
            max_by(`EV_AUD_Reliability`, `EV_AUD_PositedAt`) AS `EV_AUD_Reliability`
        FROM
            `attributes`.`EV_AUD_Händelse_Publik_Annex`
        WHERE
            `EV_AUD_PositedAt` <= CAST(@positingTimepoint AS datetime)
        GROUP BY
            `EV_AUD_ID`
    ) a
    ON
        a.`EV_AUD_ID` = p.`EV_AUD_ID`
    WHERE
        a.`EV_AUD_Reliability` = 1
    GROUP BY
        p.`EV_AUD_EV_ID`
) `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_REV_EV_ID`,
        max_by(a.`Metadata_EV_REV`, a.`EV_REV_PositedAt`) AS `Metadata_EV_REV`,
        max_by(p.`EV_REV_ID`, a.`EV_REV_PositedAt`) AS `EV_REV_ID`,
        max(a.`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
        max_by(a.`EV_REV_Reliability`, a.`EV_REV_PositedAt`) AS `EV_REV_Reliability`,
        max_by(p.`EV_REV_Händelse_Intäkt`, a.`EV_REV_PositedAt`) AS `EV_REV_Händelse_Intäkt`
    FROM
        `attributes`.`EV_REV_Händelse_Intäkt_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_REV_ID`,
            max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
            max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
            max_by(`EV_REV_Reliability`, `EV_REV_PositedAt`) AS `EV_REV_Reliability`
        FROM
            `attributes`.`EV_REV_Händelse_Intäkt_Annex`
        WHERE
            `EV_REV_PositedAt` <= CAST(@positingTimepoint AS datetime)
        GROUP BY
            `EV_REV_ID`
    ) a
    ON
        a.`EV_REV_ID` = p.`EV_REV_ID`
    WHERE
        a.`EV_REV_Reliability` = 1
    GROUP BY
        p.`EV_REV_EV_ID`
) `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`EV_STA_EV_ID`,
        max_by(v.`Metadata_EV_STA`, v.`EV_STA_ChangedAt`) AS `Metadata_EV_STA`,
        max_by(v.`EV_STA_ID`, v.`EV_STA_ChangedAt`) AS `EV_STA_ID`,
        max(v.`EV_STA_ChangedAt`) AS `EV_STA_ChangedAt`,
        max_by(v.`EV_STA_PositedAt`, v.`EV_STA_ChangedAt`) AS `EV_STA_PositedAt`,
        max_by(v.`EV_STA_Reliability`, v.`EV_STA_ChangedAt`) AS `EV_STA_Reliability`,
        max_by(v.`EV_STA_Händelse_Status`, v.`EV_STA_ChangedAt`) AS `EV_STA_Händelse_Status`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`EV_STA_EV_ID`,
            p.`EV_STA_ChangedAt`,
            max_by(a.`Metadata_EV_STA`, a.`EV_STA_PositedAt`) AS `Metadata_EV_STA`,
            max_by(p.`EV_STA_ID`, a.`EV_STA_PositedAt`) AS `EV_STA_ID`,
            max(a.`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
            max_by(a.`EV_STA_Reliability`, a.`EV_STA_PositedAt`) AS `EV_STA_Reliability`,
            max_by(p.`EV_STA_Händelse_Status`, a.`EV_STA_PositedAt`) AS `EV_STA_Händelse_Status`
        FROM
            `attributes`.`EV_STA_Händelse_Status_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `EV_STA_ID`,
                max(`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
                max_by(`Metadata_EV_STA`, `EV_STA_PositedAt`) AS `Metadata_EV_STA`,
                max_by(`EV_STA_Reliability`, `EV_STA_PositedAt`) AS `EV_STA_Reliability`
            FROM
                `attributes`.`EV_STA_Händelse_Status_Annex`
            WHERE
                `EV_STA_PositedAt` <= CAST(@positingTimepoint AS datetime)
            GROUP BY
                `EV_STA_ID`
        ) a
        ON
            a.`EV_STA_ID` = p.`EV_STA_ID`
        WHERE
            a.`EV_STA_Reliability` = 1
        AND
            p.`EV_STA_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        GROUP BY
            p.`EV_STA_EV_ID`,
            p.`EV_STA_ChangedAt`
    ) v
    GROUP BY
        v.`EV_STA_EV_ID`
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_UTL_EV_ID`,
        max_by(a.`Metadata_EV_UTL`, a.`EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
        max_by(p.`EV_UTL_ID`, a.`EV_UTL_PositedAt`) AS `EV_UTL_ID`,
        max(a.`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
        max_by(a.`EV_UTL_Reliability`, a.`EV_UTL_PositedAt`) AS `EV_UTL_Reliability`,
        max_by(k.`UTL_Utnyttjande`, a.`EV_UTL_PositedAt`) AS `EV_UTL_UTL_Utnyttjande`,
        max_by(k.`Metadata_UTL`, a.`EV_UTL_PositedAt`) AS `EV_UTL_Metadata_UTL`,
        max_by(p.`EV_UTL_UTL_ID`, a.`EV_UTL_PositedAt`) AS `EV_UTL_UTL_ID`
    FROM
        `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_UTL_ID`,
            max(`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
            max_by(`Metadata_EV_UTL`, `EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
            max_by(`EV_UTL_Reliability`, `EV_UTL_PositedAt`) AS `EV_UTL_Reliability`
        FROM
            `attributes`.`EV_UTL_Händelse_Utnyttjande_Annex`
        WHERE
            `EV_UTL_PositedAt` <= CAST(@positingTimepoint AS datetime)
        GROUP BY
            `EV_UTL_ID`
    ) a
    ON
        a.`EV_UTL_ID` = p.`EV_UTL_ID`
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = p.`EV_UTL_UTL_ID`
    WHERE
        a.`EV_UTL_Reliability` = 1
    GROUP BY
        p.`EV_UTL_EV_ID`
) `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`EV_LVL_EV_ID`,
        max_by(v.`Metadata_EV_LVL`, v.`EV_LVL_ChangedAt`) AS `Metadata_EV_LVL`,
        max_by(v.`EV_LVL_ID`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_ID`,
        max(v.`EV_LVL_ChangedAt`) AS `EV_LVL_ChangedAt`,
        max_by(v.`EV_LVL_PositedAt`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_PositedAt`,
        max_by(v.`EV_LVL_Reliability`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_Reliability`,
        max_by(k.`PLV_Checksum`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_Checksum`,
        max_by(k.`PLV_Yrkesnivå`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_Yrkesnivå`,
        max_by(k.`Metadata_PLV`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_Metadata_PLV`,
        max_by(v.`EV_LVL_PLV_ID`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_ID`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`EV_LVL_EV_ID`,
            p.`EV_LVL_ChangedAt`,
            max_by(a.`Metadata_EV_LVL`, a.`EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
            max_by(p.`EV_LVL_ID`, a.`EV_LVL_PositedAt`) AS `EV_LVL_ID`,
            max(a.`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
            max_by(a.`EV_LVL_Reliability`, a.`EV_LVL_PositedAt`) AS `EV_LVL_Reliability`,
            max_by(p.`EV_LVL_PLV_ID`, a.`EV_LVL_PositedAt`) AS `EV_LVL_PLV_ID`
        FROM
            `attributes`.`EV_LVL_Händelse_Level_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `EV_LVL_ID`,
                max(`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
                max_by(`Metadata_EV_LVL`, `EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
                max_by(`EV_LVL_Reliability`, `EV_LVL_PositedAt`) AS `EV_LVL_Reliability`
            FROM
                `attributes`.`EV_LVL_Händelse_Level_Annex`
            WHERE
                `EV_LVL_PositedAt` <= CAST(@positingTimepoint AS datetime)
            GROUP BY
                `EV_LVL_ID`
        ) a
        ON
            a.`EV_LVL_ID` = p.`EV_LVL_ID`
        WHERE
            a.`EV_LVL_Reliability` = 1
        AND
            p.`EV_LVL_ChangedAt` <= CAST(@changingTimepoint AS date)
        GROUP BY
            p.`EV_LVL_EV_ID`,
            p.`EV_LVL_ChangedAt`
    ) v
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = v.`EV_LVL_PLV_ID`
    GROUP BY
        v.`EV_LVL_EV_ID`
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
;
CREATE OR REPLACE VIEW `nexuses`.`lEV_Händelse` AS
SELECT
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
    `DAT`.`EV_DAT_Reliability`,
    `DAT`.`EV_DAT_Händelse_Datum`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Reliability`,
    `AUD`.`EV_AUD_Händelse_Publik`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Reliability`,
    `REV`.`EV_REV_Händelse_Intäkt`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ID`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_PositedAt`,
    `STA`.`EV_STA_Reliability`,
    `STA`.`EV_STA_Händelse_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `UTL`.`EV_UTL_ID`,
    `UTL`.`EV_UTL_PositedAt`,
    `UTL`.`EV_UTL_Reliability`,
    `UTL`.`EV_UTL_UTL_Utnyttjande`,
    `UTL`.`EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ID`,
    `LVL`.`EV_LVL_ChangedAt`,
    `LVL`.`EV_LVL_PositedAt`,
    `LVL`.`EV_LVL_Reliability`,
    `LVL`.`EV_LVL_PLV_Checksum`,
    `LVL`.`EV_LVL_PLV_Yrkesnivå`,
    `LVL`.`EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM
    `nexuses`.`EV_Händelse` `EV`
LEFT JOIN
    `knots`.`ETY_Händelsetyp` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_DAT_EV_ID`,
        max_by(a.`Metadata_EV_DAT`, a.`EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
        max_by(p.`EV_DAT_ID`, a.`EV_DAT_PositedAt`) AS `EV_DAT_ID`,
        max(a.`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
        max_by(a.`EV_DAT_Reliability`, a.`EV_DAT_PositedAt`) AS `EV_DAT_Reliability`,
        max_by(p.`EV_DAT_Händelse_Datum`, a.`EV_DAT_PositedAt`) AS `EV_DAT_Händelse_Datum`
    FROM
        `attributes`.`EV_DAT_Händelse_Datum_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_DAT_ID`,
            max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
            max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
            max_by(`EV_DAT_Reliability`, `EV_DAT_PositedAt`) AS `EV_DAT_Reliability`
        FROM
            `attributes`.`EV_DAT_Händelse_Datum_Annex`
        GROUP BY
            `EV_DAT_ID`
    ) a
    ON
        a.`EV_DAT_ID` = p.`EV_DAT_ID`
    WHERE
        a.`EV_DAT_Reliability` = 1
    GROUP BY
        p.`EV_DAT_EV_ID`
) `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_AUD_EV_ID`,
        max_by(a.`Metadata_EV_AUD`, a.`EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
        max_by(p.`EV_AUD_ID`, a.`EV_AUD_PositedAt`) AS `EV_AUD_ID`,
        max(a.`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
        max_by(a.`EV_AUD_Reliability`, a.`EV_AUD_PositedAt`) AS `EV_AUD_Reliability`,
        max_by(p.`EV_AUD_Händelse_Publik`, a.`EV_AUD_PositedAt`) AS `EV_AUD_Händelse_Publik`
    FROM
        `attributes`.`EV_AUD_Händelse_Publik_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_AUD_ID`,
            max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
            max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
            max_by(`EV_AUD_Reliability`, `EV_AUD_PositedAt`) AS `EV_AUD_Reliability`
        FROM
            `attributes`.`EV_AUD_Händelse_Publik_Annex`
        GROUP BY
            `EV_AUD_ID`
    ) a
    ON
        a.`EV_AUD_ID` = p.`EV_AUD_ID`
    WHERE
        a.`EV_AUD_Reliability` = 1
    GROUP BY
        p.`EV_AUD_EV_ID`
) `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_REV_EV_ID`,
        max_by(a.`Metadata_EV_REV`, a.`EV_REV_PositedAt`) AS `Metadata_EV_REV`,
        max_by(p.`EV_REV_ID`, a.`EV_REV_PositedAt`) AS `EV_REV_ID`,
        max(a.`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
        max_by(a.`EV_REV_Reliability`, a.`EV_REV_PositedAt`) AS `EV_REV_Reliability`,
        max_by(p.`EV_REV_Händelse_Intäkt`, a.`EV_REV_PositedAt`) AS `EV_REV_Händelse_Intäkt`
    FROM
        `attributes`.`EV_REV_Händelse_Intäkt_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_REV_ID`,
            max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
            max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
            max_by(`EV_REV_Reliability`, `EV_REV_PositedAt`) AS `EV_REV_Reliability`
        FROM
            `attributes`.`EV_REV_Händelse_Intäkt_Annex`
        GROUP BY
            `EV_REV_ID`
    ) a
    ON
        a.`EV_REV_ID` = p.`EV_REV_ID`
    WHERE
        a.`EV_REV_Reliability` = 1
    GROUP BY
        p.`EV_REV_EV_ID`
) `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`EV_STA_EV_ID`,
        max_by(v.`Metadata_EV_STA`, v.`EV_STA_ChangedAt`) AS `Metadata_EV_STA`,
        max_by(v.`EV_STA_ID`, v.`EV_STA_ChangedAt`) AS `EV_STA_ID`,
        max(v.`EV_STA_ChangedAt`) AS `EV_STA_ChangedAt`,
        max_by(v.`EV_STA_PositedAt`, v.`EV_STA_ChangedAt`) AS `EV_STA_PositedAt`,
        max_by(v.`EV_STA_Reliability`, v.`EV_STA_ChangedAt`) AS `EV_STA_Reliability`,
        max_by(v.`EV_STA_Händelse_Status`, v.`EV_STA_ChangedAt`) AS `EV_STA_Händelse_Status`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`EV_STA_EV_ID`,
            p.`EV_STA_ChangedAt`,
            max_by(a.`Metadata_EV_STA`, a.`EV_STA_PositedAt`) AS `Metadata_EV_STA`,
            max_by(p.`EV_STA_ID`, a.`EV_STA_PositedAt`) AS `EV_STA_ID`,
            max(a.`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
            max_by(a.`EV_STA_Reliability`, a.`EV_STA_PositedAt`) AS `EV_STA_Reliability`,
            max_by(p.`EV_STA_Händelse_Status`, a.`EV_STA_PositedAt`) AS `EV_STA_Händelse_Status`
        FROM
            `attributes`.`EV_STA_Händelse_Status_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `EV_STA_ID`,
                max(`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
                max_by(`Metadata_EV_STA`, `EV_STA_PositedAt`) AS `Metadata_EV_STA`,
                max_by(`EV_STA_Reliability`, `EV_STA_PositedAt`) AS `EV_STA_Reliability`
            FROM
                `attributes`.`EV_STA_Händelse_Status_Annex`
            GROUP BY
                `EV_STA_ID`
        ) a
        ON
            a.`EV_STA_ID` = p.`EV_STA_ID`
        WHERE
            a.`EV_STA_Reliability` = 1
        GROUP BY
            p.`EV_STA_EV_ID`,
            p.`EV_STA_ChangedAt`
    ) v
    GROUP BY
        v.`EV_STA_EV_ID`
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_UTL_EV_ID`,
        max_by(a.`Metadata_EV_UTL`, a.`EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
        max_by(p.`EV_UTL_ID`, a.`EV_UTL_PositedAt`) AS `EV_UTL_ID`,
        max(a.`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
        max_by(a.`EV_UTL_Reliability`, a.`EV_UTL_PositedAt`) AS `EV_UTL_Reliability`,
        max_by(k.`UTL_Utnyttjande`, a.`EV_UTL_PositedAt`) AS `EV_UTL_UTL_Utnyttjande`,
        max_by(k.`Metadata_UTL`, a.`EV_UTL_PositedAt`) AS `EV_UTL_Metadata_UTL`,
        max_by(p.`EV_UTL_UTL_ID`, a.`EV_UTL_PositedAt`) AS `EV_UTL_UTL_ID`
    FROM
        `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_UTL_ID`,
            max(`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
            max_by(`Metadata_EV_UTL`, `EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
            max_by(`EV_UTL_Reliability`, `EV_UTL_PositedAt`) AS `EV_UTL_Reliability`
        FROM
            `attributes`.`EV_UTL_Händelse_Utnyttjande_Annex`
        GROUP BY
            `EV_UTL_ID`
    ) a
    ON
        a.`EV_UTL_ID` = p.`EV_UTL_ID`
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = p.`EV_UTL_UTL_ID`
    WHERE
        a.`EV_UTL_Reliability` = 1
    GROUP BY
        p.`EV_UTL_EV_ID`
) `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`EV_LVL_EV_ID`,
        max_by(v.`Metadata_EV_LVL`, v.`EV_LVL_ChangedAt`) AS `Metadata_EV_LVL`,
        max_by(v.`EV_LVL_ID`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_ID`,
        max(v.`EV_LVL_ChangedAt`) AS `EV_LVL_ChangedAt`,
        max_by(v.`EV_LVL_PositedAt`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_PositedAt`,
        max_by(v.`EV_LVL_Reliability`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_Reliability`,
        max_by(k.`PLV_Checksum`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_Checksum`,
        max_by(k.`PLV_Yrkesnivå`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_Yrkesnivå`,
        max_by(k.`Metadata_PLV`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_Metadata_PLV`,
        max_by(v.`EV_LVL_PLV_ID`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_ID`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`EV_LVL_EV_ID`,
            p.`EV_LVL_ChangedAt`,
            max_by(a.`Metadata_EV_LVL`, a.`EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
            max_by(p.`EV_LVL_ID`, a.`EV_LVL_PositedAt`) AS `EV_LVL_ID`,
            max(a.`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
            max_by(a.`EV_LVL_Reliability`, a.`EV_LVL_PositedAt`) AS `EV_LVL_Reliability`,
            max_by(p.`EV_LVL_PLV_ID`, a.`EV_LVL_PositedAt`) AS `EV_LVL_PLV_ID`
        FROM
            `attributes`.`EV_LVL_Händelse_Level_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `EV_LVL_ID`,
                max(`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
                max_by(`Metadata_EV_LVL`, `EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
                max_by(`EV_LVL_Reliability`, `EV_LVL_PositedAt`) AS `EV_LVL_Reliability`
            FROM
                `attributes`.`EV_LVL_Händelse_Level_Annex`
            GROUP BY
                `EV_LVL_ID`
        ) a
        ON
            a.`EV_LVL_ID` = p.`EV_LVL_ID`
        WHERE
            a.`EV_LVL_Reliability` = 1
        GROUP BY
            p.`EV_LVL_EV_ID`,
            p.`EV_LVL_ChangedAt`
    ) v
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = v.`EV_LVL_PLV_ID`
    GROUP BY
        v.`EV_LVL_EV_ID`
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
;
CREATE OR REPLACE VIEW `nexuses`.`pEV_Händelse` AS
SELECT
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
    `DAT`.`EV_DAT_Reliability`,
    `DAT`.`EV_DAT_Händelse_Datum`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Reliability`,
    `AUD`.`EV_AUD_Händelse_Publik`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Reliability`,
    `REV`.`EV_REV_Händelse_Intäkt`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ID`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_PositedAt`,
    `STA`.`EV_STA_Reliability`,
    `STA`.`EV_STA_Händelse_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `UTL`.`EV_UTL_ID`,
    `UTL`.`EV_UTL_PositedAt`,
    `UTL`.`EV_UTL_Reliability`,
    `UTL`.`EV_UTL_UTL_Utnyttjande`,
    `UTL`.`EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ID`,
    `LVL`.`EV_LVL_ChangedAt`,
    `LVL`.`EV_LVL_PositedAt`,
    `LVL`.`EV_LVL_Reliability`,
    `LVL`.`EV_LVL_PLV_Checksum`,
    `LVL`.`EV_LVL_PLV_Yrkesnivå`,
    `LVL`.`EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM
    `nexuses`.`EV_Händelse` `EV`
LEFT JOIN
    `knots`.`ETY_Händelsetyp` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_DAT_EV_ID`,
        max_by(a.`Metadata_EV_DAT`, a.`EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
        max_by(p.`EV_DAT_ID`, a.`EV_DAT_PositedAt`) AS `EV_DAT_ID`,
        max(a.`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
        max_by(a.`EV_DAT_Reliability`, a.`EV_DAT_PositedAt`) AS `EV_DAT_Reliability`,
        max_by(p.`EV_DAT_Händelse_Datum`, a.`EV_DAT_PositedAt`) AS `EV_DAT_Händelse_Datum`
    FROM
        `attributes`.`EV_DAT_Händelse_Datum_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_DAT_ID`,
            max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
            max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
            max_by(`EV_DAT_Reliability`, `EV_DAT_PositedAt`) AS `EV_DAT_Reliability`
        FROM
            `attributes`.`EV_DAT_Händelse_Datum_Annex`
        GROUP BY
            `EV_DAT_ID`
    ) a
    ON
        a.`EV_DAT_ID` = p.`EV_DAT_ID`
    WHERE
        a.`EV_DAT_Reliability` = 1
    GROUP BY
        p.`EV_DAT_EV_ID`
) `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_AUD_EV_ID`,
        max_by(a.`Metadata_EV_AUD`, a.`EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
        max_by(p.`EV_AUD_ID`, a.`EV_AUD_PositedAt`) AS `EV_AUD_ID`,
        max(a.`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
        max_by(a.`EV_AUD_Reliability`, a.`EV_AUD_PositedAt`) AS `EV_AUD_Reliability`,
        max_by(p.`EV_AUD_Händelse_Publik`, a.`EV_AUD_PositedAt`) AS `EV_AUD_Händelse_Publik`
    FROM
        `attributes`.`EV_AUD_Händelse_Publik_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_AUD_ID`,
            max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
            max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
            max_by(`EV_AUD_Reliability`, `EV_AUD_PositedAt`) AS `EV_AUD_Reliability`
        FROM
            `attributes`.`EV_AUD_Händelse_Publik_Annex`
        GROUP BY
            `EV_AUD_ID`
    ) a
    ON
        a.`EV_AUD_ID` = p.`EV_AUD_ID`
    WHERE
        a.`EV_AUD_Reliability` = 1
    GROUP BY
        p.`EV_AUD_EV_ID`
) `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_REV_EV_ID`,
        max_by(a.`Metadata_EV_REV`, a.`EV_REV_PositedAt`) AS `Metadata_EV_REV`,
        max_by(p.`EV_REV_ID`, a.`EV_REV_PositedAt`) AS `EV_REV_ID`,
        max(a.`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
        max_by(a.`EV_REV_Reliability`, a.`EV_REV_PositedAt`) AS `EV_REV_Reliability`,
        max_by(p.`EV_REV_Händelse_Intäkt`, a.`EV_REV_PositedAt`) AS `EV_REV_Händelse_Intäkt`
    FROM
        `attributes`.`EV_REV_Händelse_Intäkt_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_REV_ID`,
            max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
            max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
            max_by(`EV_REV_Reliability`, `EV_REV_PositedAt`) AS `EV_REV_Reliability`
        FROM
            `attributes`.`EV_REV_Händelse_Intäkt_Annex`
        GROUP BY
            `EV_REV_ID`
    ) a
    ON
        a.`EV_REV_ID` = p.`EV_REV_ID`
    WHERE
        a.`EV_REV_Reliability` = 1
    GROUP BY
        p.`EV_REV_EV_ID`
) `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`EV_STA_EV_ID`,
        max_by(v.`Metadata_EV_STA`, v.`EV_STA_ChangedAt`) AS `Metadata_EV_STA`,
        max_by(v.`EV_STA_ID`, v.`EV_STA_ChangedAt`) AS `EV_STA_ID`,
        max(v.`EV_STA_ChangedAt`) AS `EV_STA_ChangedAt`,
        max_by(v.`EV_STA_PositedAt`, v.`EV_STA_ChangedAt`) AS `EV_STA_PositedAt`,
        max_by(v.`EV_STA_Reliability`, v.`EV_STA_ChangedAt`) AS `EV_STA_Reliability`,
        max_by(v.`EV_STA_Händelse_Status`, v.`EV_STA_ChangedAt`) AS `EV_STA_Händelse_Status`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`EV_STA_EV_ID`,
            p.`EV_STA_ChangedAt`,
            max_by(a.`Metadata_EV_STA`, a.`EV_STA_PositedAt`) AS `Metadata_EV_STA`,
            max_by(p.`EV_STA_ID`, a.`EV_STA_PositedAt`) AS `EV_STA_ID`,
            max(a.`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
            max_by(a.`EV_STA_Reliability`, a.`EV_STA_PositedAt`) AS `EV_STA_Reliability`,
            max_by(p.`EV_STA_Händelse_Status`, a.`EV_STA_PositedAt`) AS `EV_STA_Händelse_Status`
        FROM
            `attributes`.`EV_STA_Händelse_Status_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `EV_STA_ID`,
                max(`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
                max_by(`Metadata_EV_STA`, `EV_STA_PositedAt`) AS `Metadata_EV_STA`,
                max_by(`EV_STA_Reliability`, `EV_STA_PositedAt`) AS `EV_STA_Reliability`
            FROM
                `attributes`.`EV_STA_Händelse_Status_Annex`
            GROUP BY
                `EV_STA_ID`
        ) a
        ON
            a.`EV_STA_ID` = p.`EV_STA_ID`
        WHERE
            a.`EV_STA_Reliability` = 1
        AND
            p.`EV_STA_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        GROUP BY
            p.`EV_STA_EV_ID`,
            p.`EV_STA_ChangedAt`
    ) v
    GROUP BY
        v.`EV_STA_EV_ID`
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_UTL_EV_ID`,
        max_by(a.`Metadata_EV_UTL`, a.`EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
        max_by(p.`EV_UTL_ID`, a.`EV_UTL_PositedAt`) AS `EV_UTL_ID`,
        max(a.`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
        max_by(a.`EV_UTL_Reliability`, a.`EV_UTL_PositedAt`) AS `EV_UTL_Reliability`,
        max_by(k.`UTL_Utnyttjande`, a.`EV_UTL_PositedAt`) AS `EV_UTL_UTL_Utnyttjande`,
        max_by(k.`Metadata_UTL`, a.`EV_UTL_PositedAt`) AS `EV_UTL_Metadata_UTL`,
        max_by(p.`EV_UTL_UTL_ID`, a.`EV_UTL_PositedAt`) AS `EV_UTL_UTL_ID`
    FROM
        `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_UTL_ID`,
            max(`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
            max_by(`Metadata_EV_UTL`, `EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
            max_by(`EV_UTL_Reliability`, `EV_UTL_PositedAt`) AS `EV_UTL_Reliability`
        FROM
            `attributes`.`EV_UTL_Händelse_Utnyttjande_Annex`
        GROUP BY
            `EV_UTL_ID`
    ) a
    ON
        a.`EV_UTL_ID` = p.`EV_UTL_ID`
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = p.`EV_UTL_UTL_ID`
    WHERE
        a.`EV_UTL_Reliability` = 1
    GROUP BY
        p.`EV_UTL_EV_ID`
) `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`EV_LVL_EV_ID`,
        max_by(v.`Metadata_EV_LVL`, v.`EV_LVL_ChangedAt`) AS `Metadata_EV_LVL`,
        max_by(v.`EV_LVL_ID`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_ID`,
        max(v.`EV_LVL_ChangedAt`) AS `EV_LVL_ChangedAt`,
        max_by(v.`EV_LVL_PositedAt`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_PositedAt`,
        max_by(v.`EV_LVL_Reliability`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_Reliability`,
        max_by(k.`PLV_Checksum`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_Checksum`,
        max_by(k.`PLV_Yrkesnivå`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_Yrkesnivå`,
        max_by(k.`Metadata_PLV`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_Metadata_PLV`,
        max_by(v.`EV_LVL_PLV_ID`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_ID`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`EV_LVL_EV_ID`,
            p.`EV_LVL_ChangedAt`,
            max_by(a.`Metadata_EV_LVL`, a.`EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
            max_by(p.`EV_LVL_ID`, a.`EV_LVL_PositedAt`) AS `EV_LVL_ID`,
            max(a.`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
            max_by(a.`EV_LVL_Reliability`, a.`EV_LVL_PositedAt`) AS `EV_LVL_Reliability`,
            max_by(p.`EV_LVL_PLV_ID`, a.`EV_LVL_PositedAt`) AS `EV_LVL_PLV_ID`
        FROM
            `attributes`.`EV_LVL_Händelse_Level_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `EV_LVL_ID`,
                max(`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
                max_by(`Metadata_EV_LVL`, `EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
                max_by(`EV_LVL_Reliability`, `EV_LVL_PositedAt`) AS `EV_LVL_Reliability`
            FROM
                `attributes`.`EV_LVL_Händelse_Level_Annex`
            GROUP BY
                `EV_LVL_ID`
        ) a
        ON
            a.`EV_LVL_ID` = p.`EV_LVL_ID`
        WHERE
            a.`EV_LVL_Reliability` = 1
        AND
            p.`EV_LVL_ChangedAt` <= CAST(@changingTimepoint AS date)
        GROUP BY
            p.`EV_LVL_EV_ID`,
            p.`EV_LVL_ChangedAt`
    ) v
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = v.`EV_LVL_PLV_ID`
    GROUP BY
        v.`EV_LVL_EV_ID`
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
;
CREATE OR REPLACE VIEW `nexuses`.`nEV_Händelse` AS
SELECT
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
    `DAT`.`EV_DAT_Reliability`,
    `DAT`.`EV_DAT_Händelse_Datum`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Reliability`,
    `AUD`.`EV_AUD_Händelse_Publik`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Reliability`,
    `REV`.`EV_REV_Händelse_Intäkt`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ID`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_PositedAt`,
    `STA`.`EV_STA_Reliability`,
    `STA`.`EV_STA_Händelse_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `UTL`.`EV_UTL_ID`,
    `UTL`.`EV_UTL_PositedAt`,
    `UTL`.`EV_UTL_Reliability`,
    `UTL`.`EV_UTL_UTL_Utnyttjande`,
    `UTL`.`EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ID`,
    `LVL`.`EV_LVL_ChangedAt`,
    `LVL`.`EV_LVL_PositedAt`,
    `LVL`.`EV_LVL_Reliability`,
    `LVL`.`EV_LVL_PLV_Checksum`,
    `LVL`.`EV_LVL_PLV_Yrkesnivå`,
    `LVL`.`EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM
    `nexuses`.`EV_Händelse` `EV`
LEFT JOIN
    `knots`.`ETY_Händelsetyp` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_DAT_EV_ID`,
        max_by(a.`Metadata_EV_DAT`, a.`EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
        max_by(p.`EV_DAT_ID`, a.`EV_DAT_PositedAt`) AS `EV_DAT_ID`,
        max(a.`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
        max_by(a.`EV_DAT_Reliability`, a.`EV_DAT_PositedAt`) AS `EV_DAT_Reliability`,
        max_by(p.`EV_DAT_Händelse_Datum`, a.`EV_DAT_PositedAt`) AS `EV_DAT_Händelse_Datum`
    FROM
        `attributes`.`EV_DAT_Händelse_Datum_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_DAT_ID`,
            max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
            max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
            max_by(`EV_DAT_Reliability`, `EV_DAT_PositedAt`) AS `EV_DAT_Reliability`
        FROM
            `attributes`.`EV_DAT_Händelse_Datum_Annex`
        GROUP BY
            `EV_DAT_ID`
    ) a
    ON
        a.`EV_DAT_ID` = p.`EV_DAT_ID`
    WHERE
        a.`EV_DAT_Reliability` = 1
    GROUP BY
        p.`EV_DAT_EV_ID`
) `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_AUD_EV_ID`,
        max_by(a.`Metadata_EV_AUD`, a.`EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
        max_by(p.`EV_AUD_ID`, a.`EV_AUD_PositedAt`) AS `EV_AUD_ID`,
        max(a.`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
        max_by(a.`EV_AUD_Reliability`, a.`EV_AUD_PositedAt`) AS `EV_AUD_Reliability`,
        max_by(p.`EV_AUD_Händelse_Publik`, a.`EV_AUD_PositedAt`) AS `EV_AUD_Händelse_Publik`
    FROM
        `attributes`.`EV_AUD_Händelse_Publik_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_AUD_ID`,
            max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
            max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
            max_by(`EV_AUD_Reliability`, `EV_AUD_PositedAt`) AS `EV_AUD_Reliability`
        FROM
            `attributes`.`EV_AUD_Händelse_Publik_Annex`
        GROUP BY
            `EV_AUD_ID`
    ) a
    ON
        a.`EV_AUD_ID` = p.`EV_AUD_ID`
    WHERE
        a.`EV_AUD_Reliability` = 1
    GROUP BY
        p.`EV_AUD_EV_ID`
) `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_REV_EV_ID`,
        max_by(a.`Metadata_EV_REV`, a.`EV_REV_PositedAt`) AS `Metadata_EV_REV`,
        max_by(p.`EV_REV_ID`, a.`EV_REV_PositedAt`) AS `EV_REV_ID`,
        max(a.`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
        max_by(a.`EV_REV_Reliability`, a.`EV_REV_PositedAt`) AS `EV_REV_Reliability`,
        max_by(p.`EV_REV_Händelse_Intäkt`, a.`EV_REV_PositedAt`) AS `EV_REV_Händelse_Intäkt`
    FROM
        `attributes`.`EV_REV_Händelse_Intäkt_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_REV_ID`,
            max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
            max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
            max_by(`EV_REV_Reliability`, `EV_REV_PositedAt`) AS `EV_REV_Reliability`
        FROM
            `attributes`.`EV_REV_Händelse_Intäkt_Annex`
        GROUP BY
            `EV_REV_ID`
    ) a
    ON
        a.`EV_REV_ID` = p.`EV_REV_ID`
    WHERE
        a.`EV_REV_Reliability` = 1
    GROUP BY
        p.`EV_REV_EV_ID`
) `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`EV_STA_EV_ID`,
        max_by(v.`Metadata_EV_STA`, v.`EV_STA_ChangedAt`) AS `Metadata_EV_STA`,
        max_by(v.`EV_STA_ID`, v.`EV_STA_ChangedAt`) AS `EV_STA_ID`,
        max(v.`EV_STA_ChangedAt`) AS `EV_STA_ChangedAt`,
        max_by(v.`EV_STA_PositedAt`, v.`EV_STA_ChangedAt`) AS `EV_STA_PositedAt`,
        max_by(v.`EV_STA_Reliability`, v.`EV_STA_ChangedAt`) AS `EV_STA_Reliability`,
        max_by(v.`EV_STA_Händelse_Status`, v.`EV_STA_ChangedAt`) AS `EV_STA_Händelse_Status`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`EV_STA_EV_ID`,
            p.`EV_STA_ChangedAt`,
            max_by(a.`Metadata_EV_STA`, a.`EV_STA_PositedAt`) AS `Metadata_EV_STA`,
            max_by(p.`EV_STA_ID`, a.`EV_STA_PositedAt`) AS `EV_STA_ID`,
            max(a.`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
            max_by(a.`EV_STA_Reliability`, a.`EV_STA_PositedAt`) AS `EV_STA_Reliability`,
            max_by(p.`EV_STA_Händelse_Status`, a.`EV_STA_PositedAt`) AS `EV_STA_Händelse_Status`
        FROM
            `attributes`.`EV_STA_Händelse_Status_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `EV_STA_ID`,
                max(`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
                max_by(`Metadata_EV_STA`, `EV_STA_PositedAt`) AS `Metadata_EV_STA`,
                max_by(`EV_STA_Reliability`, `EV_STA_PositedAt`) AS `EV_STA_Reliability`
            FROM
                `attributes`.`EV_STA_Händelse_Status_Annex`
            GROUP BY
                `EV_STA_ID`
        ) a
        ON
            a.`EV_STA_ID` = p.`EV_STA_ID`
        WHERE
            a.`EV_STA_Reliability` = 1
        AND
            p.`EV_STA_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        GROUP BY
            p.`EV_STA_EV_ID`,
            p.`EV_STA_ChangedAt`
    ) v
    GROUP BY
        v.`EV_STA_EV_ID`
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_UTL_EV_ID`,
        max_by(a.`Metadata_EV_UTL`, a.`EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
        max_by(p.`EV_UTL_ID`, a.`EV_UTL_PositedAt`) AS `EV_UTL_ID`,
        max(a.`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
        max_by(a.`EV_UTL_Reliability`, a.`EV_UTL_PositedAt`) AS `EV_UTL_Reliability`,
        max_by(k.`UTL_Utnyttjande`, a.`EV_UTL_PositedAt`) AS `EV_UTL_UTL_Utnyttjande`,
        max_by(k.`Metadata_UTL`, a.`EV_UTL_PositedAt`) AS `EV_UTL_Metadata_UTL`,
        max_by(p.`EV_UTL_UTL_ID`, a.`EV_UTL_PositedAt`) AS `EV_UTL_UTL_ID`
    FROM
        `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_UTL_ID`,
            max(`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
            max_by(`Metadata_EV_UTL`, `EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
            max_by(`EV_UTL_Reliability`, `EV_UTL_PositedAt`) AS `EV_UTL_Reliability`
        FROM
            `attributes`.`EV_UTL_Händelse_Utnyttjande_Annex`
        GROUP BY
            `EV_UTL_ID`
    ) a
    ON
        a.`EV_UTL_ID` = p.`EV_UTL_ID`
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = p.`EV_UTL_UTL_ID`
    WHERE
        a.`EV_UTL_Reliability` = 1
    GROUP BY
        p.`EV_UTL_EV_ID`
) `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        v.`EV_LVL_EV_ID`,
        max_by(v.`Metadata_EV_LVL`, v.`EV_LVL_ChangedAt`) AS `Metadata_EV_LVL`,
        max_by(v.`EV_LVL_ID`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_ID`,
        max(v.`EV_LVL_ChangedAt`) AS `EV_LVL_ChangedAt`,
        max_by(v.`EV_LVL_PositedAt`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_PositedAt`,
        max_by(v.`EV_LVL_Reliability`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_Reliability`,
        max_by(k.`PLV_Checksum`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_Checksum`,
        max_by(k.`PLV_Yrkesnivå`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_Yrkesnivå`,
        max_by(k.`Metadata_PLV`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_Metadata_PLV`,
        max_by(v.`EV_LVL_PLV_ID`, v.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_ID`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`EV_LVL_EV_ID`,
            p.`EV_LVL_ChangedAt`,
            max_by(a.`Metadata_EV_LVL`, a.`EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
            max_by(p.`EV_LVL_ID`, a.`EV_LVL_PositedAt`) AS `EV_LVL_ID`,
            max(a.`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
            max_by(a.`EV_LVL_Reliability`, a.`EV_LVL_PositedAt`) AS `EV_LVL_Reliability`,
            max_by(p.`EV_LVL_PLV_ID`, a.`EV_LVL_PositedAt`) AS `EV_LVL_PLV_ID`
        FROM
            `attributes`.`EV_LVL_Händelse_Level_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `EV_LVL_ID`,
                max(`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
                max_by(`Metadata_EV_LVL`, `EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
                max_by(`EV_LVL_Reliability`, `EV_LVL_PositedAt`) AS `EV_LVL_Reliability`
            FROM
                `attributes`.`EV_LVL_Händelse_Level_Annex`
            GROUP BY
                `EV_LVL_ID`
        ) a
        ON
            a.`EV_LVL_ID` = p.`EV_LVL_ID`
        WHERE
            a.`EV_LVL_Reliability` = 1
        AND
            p.`EV_LVL_ChangedAt` <= CAST(utc_timestamp() AS date)
        GROUP BY
            p.`EV_LVL_EV_ID`,
            p.`EV_LVL_ChangedAt`
    ) v
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = v.`EV_LVL_PLV_ID`
    GROUP BY
        v.`EV_LVL_EV_ID`
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
;
-- the difference perspective: each change in the interval, with what is known now to be in effect then, every posit
-- joined with the changing time until which it holds, when the next one does
CREATE OR REPLACE VIEW `nexuses`.`dEV_Händelse` AS
SELECT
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
    `DAT`.`EV_DAT_Reliability`,
    `DAT`.`EV_DAT_Händelse_Datum`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Reliability`,
    `AUD`.`EV_AUD_Händelse_Publik`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Reliability`,
    `REV`.`EV_REV_Händelse_Intäkt`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ID`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_PositedAt`,
    `STA`.`EV_STA_Reliability`,
    `STA`.`EV_STA_Händelse_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `UTL`.`EV_UTL_ID`,
    `UTL`.`EV_UTL_PositedAt`,
    `UTL`.`EV_UTL_Reliability`,
    `kUTL`.`UTL_Utnyttjande` AS `EV_UTL_UTL_Utnyttjande`,
    `kUTL`.`Metadata_UTL` AS `EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ID`,
    `LVL`.`EV_LVL_ChangedAt`,
    `LVL`.`EV_LVL_PositedAt`,
    `LVL`.`EV_LVL_Reliability`,
    `kLVL`.`PLV_Checksum` AS `EV_LVL_PLV_Checksum`,
    `kLVL`.`PLV_Yrkesnivå` AS `EV_LVL_PLV_Yrkesnivå`,
    `kLVL`.`Metadata_PLV` AS `EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM (
    SELECT DISTINCT
        h.`EV_STA_EV_ID` AS `EV_ID`,
        CAST(h.`EV_STA_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'STA' AS `mnemonic`
    FROM
        `attributes`.`EV_STA_Händelse_Status_Posit` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%STA%')
    AND
        h.`EV_STA_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
    UNION
    SELECT DISTINCT
        h.`EV_LVL_EV_ID` AS `EV_ID`,
        CAST(h.`EV_LVL_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'LVL' AS `mnemonic`
    FROM
        `attributes`.`EV_LVL_Händelse_Level_Posit` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%LVL%')
    AND
        h.`EV_LVL_ChangedAt` BETWEEN CAST(@intervalStart AS date) AND CAST(@intervalEnd AS date)
) timepoints
JOIN
    `nexuses`.`EV_Händelse` `EV`
ON
    `EV`.`EV_ID` = timepoints.`EV_ID`
LEFT JOIN
    `knots`.`ETY_Händelsetyp` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN (
    -- the posit asserted for each nexus, the one posited last
    SELECT
        p.`EV_DAT_EV_ID`,
        max_by(a.`Metadata_EV_DAT`, a.`EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
        max_by(p.`EV_DAT_ID`, a.`EV_DAT_PositedAt`) AS `EV_DAT_ID`,
        max(a.`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
        max_by(a.`EV_DAT_Reliability`, a.`EV_DAT_PositedAt`) AS `EV_DAT_Reliability`,
        max_by(p.`EV_DAT_Händelse_Datum`, a.`EV_DAT_PositedAt`) AS `EV_DAT_Händelse_Datum`
    FROM
        `attributes`.`EV_DAT_Händelse_Datum_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_DAT_ID`,
            max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
            max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
            max_by(`EV_DAT_Reliability`, `EV_DAT_PositedAt`) AS `EV_DAT_Reliability`
        FROM
            `attributes`.`EV_DAT_Händelse_Datum_Annex`
        GROUP BY
            `EV_DAT_ID`
    ) a
    ON
        a.`EV_DAT_ID` = p.`EV_DAT_ID`
    WHERE
        a.`EV_DAT_Reliability` = 1
    GROUP BY
        p.`EV_DAT_EV_ID`
) `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit asserted for each nexus, the one posited last
    SELECT
        p.`EV_AUD_EV_ID`,
        max_by(a.`Metadata_EV_AUD`, a.`EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
        max_by(p.`EV_AUD_ID`, a.`EV_AUD_PositedAt`) AS `EV_AUD_ID`,
        max(a.`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
        max_by(a.`EV_AUD_Reliability`, a.`EV_AUD_PositedAt`) AS `EV_AUD_Reliability`,
        max_by(p.`EV_AUD_Händelse_Publik`, a.`EV_AUD_PositedAt`) AS `EV_AUD_Händelse_Publik`
    FROM
        `attributes`.`EV_AUD_Händelse_Publik_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_AUD_ID`,
            max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
            max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
            max_by(`EV_AUD_Reliability`, `EV_AUD_PositedAt`) AS `EV_AUD_Reliability`
        FROM
            `attributes`.`EV_AUD_Händelse_Publik_Annex`
        GROUP BY
            `EV_AUD_ID`
    ) a
    ON
        a.`EV_AUD_ID` = p.`EV_AUD_ID`
    WHERE
        a.`EV_AUD_Reliability` = 1
    GROUP BY
        p.`EV_AUD_EV_ID`
) `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit asserted for each nexus, the one posited last
    SELECT
        p.`EV_REV_EV_ID`,
        max_by(a.`Metadata_EV_REV`, a.`EV_REV_PositedAt`) AS `Metadata_EV_REV`,
        max_by(p.`EV_REV_ID`, a.`EV_REV_PositedAt`) AS `EV_REV_ID`,
        max(a.`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
        max_by(a.`EV_REV_Reliability`, a.`EV_REV_PositedAt`) AS `EV_REV_Reliability`,
        max_by(p.`EV_REV_Händelse_Intäkt`, a.`EV_REV_PositedAt`) AS `EV_REV_Händelse_Intäkt`
    FROM
        `attributes`.`EV_REV_Händelse_Intäkt_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_REV_ID`,
            max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
            max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
            max_by(`EV_REV_Reliability`, `EV_REV_PositedAt`) AS `EV_REV_Reliability`
        FROM
            `attributes`.`EV_REV_Händelse_Intäkt_Annex`
        GROUP BY
            `EV_REV_ID`
    ) a
    ON
        a.`EV_REV_ID` = p.`EV_REV_ID`
    WHERE
        a.`EV_REV_Reliability` = 1
    GROUP BY
        p.`EV_REV_EV_ID`
) `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    SELECT
        v.*,
        lead(v.`EV_STA_ChangedAt`) OVER (
            PARTITION BY v.`EV_STA_EV_ID`
            ORDER BY v.`EV_STA_ChangedAt`
        ) AS `until`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`EV_STA_EV_ID`,
            p.`EV_STA_ChangedAt`,
            max_by(a.`Metadata_EV_STA`, a.`EV_STA_PositedAt`) AS `Metadata_EV_STA`,
            max_by(p.`EV_STA_ID`, a.`EV_STA_PositedAt`) AS `EV_STA_ID`,
            max(a.`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
            max_by(a.`EV_STA_Reliability`, a.`EV_STA_PositedAt`) AS `EV_STA_Reliability`,
            max_by(p.`EV_STA_Händelse_Status`, a.`EV_STA_PositedAt`) AS `EV_STA_Händelse_Status`
        FROM
            `attributes`.`EV_STA_Händelse_Status_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `EV_STA_ID`,
                max(`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
                max_by(`Metadata_EV_STA`, `EV_STA_PositedAt`) AS `Metadata_EV_STA`,
                max_by(`EV_STA_Reliability`, `EV_STA_PositedAt`) AS `EV_STA_Reliability`
            FROM
                `attributes`.`EV_STA_Händelse_Status_Annex`
            GROUP BY
                `EV_STA_ID`
        ) a
        ON
            a.`EV_STA_ID` = p.`EV_STA_ID`
        WHERE
            a.`EV_STA_Reliability` = 1
        GROUP BY
            p.`EV_STA_EV_ID`,
            p.`EV_STA_ChangedAt`
    ) v
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
AND
    `STA`.`EV_STA_ChangedAt` <= CAST(timepoints.`inspectedTimepoint` AS datetime)
AND (
    `STA`.`until` IS NULL
OR
    `STA`.`until` > CAST(timepoints.`inspectedTimepoint` AS datetime)
)
LEFT JOIN (
    -- the posit asserted for each nexus, the one posited last
    SELECT
        p.`EV_UTL_EV_ID`,
        max_by(a.`Metadata_EV_UTL`, a.`EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
        max_by(p.`EV_UTL_ID`, a.`EV_UTL_PositedAt`) AS `EV_UTL_ID`,
        max(a.`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
        max_by(a.`EV_UTL_Reliability`, a.`EV_UTL_PositedAt`) AS `EV_UTL_Reliability`,
        max_by(p.`EV_UTL_UTL_ID`, a.`EV_UTL_PositedAt`) AS `EV_UTL_UTL_ID`
    FROM
        `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_UTL_ID`,
            max(`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
            max_by(`Metadata_EV_UTL`, `EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
            max_by(`EV_UTL_Reliability`, `EV_UTL_PositedAt`) AS `EV_UTL_Reliability`
        FROM
            `attributes`.`EV_UTL_Händelse_Utnyttjande_Annex`
        GROUP BY
            `EV_UTL_ID`
    ) a
    ON
        a.`EV_UTL_ID` = p.`EV_UTL_ID`
    WHERE
        a.`EV_UTL_Reliability` = 1
    GROUP BY
        p.`EV_UTL_EV_ID`
) `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `knots`.`UTL_Utnyttjande` `kUTL`
ON
    `kUTL`.`UTL_ID` = `UTL`.`EV_UTL_UTL_ID`
LEFT JOIN (
    SELECT
        v.*,
        lead(v.`EV_LVL_ChangedAt`) OVER (
            PARTITION BY v.`EV_LVL_EV_ID`
            ORDER BY v.`EV_LVL_ChangedAt`
        ) AS `until`
    FROM (
        -- of the posits that are asserted, the one posited last at each changing time
        SELECT
            p.`EV_LVL_EV_ID`,
            p.`EV_LVL_ChangedAt`,
            max_by(a.`Metadata_EV_LVL`, a.`EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
            max_by(p.`EV_LVL_ID`, a.`EV_LVL_PositedAt`) AS `EV_LVL_ID`,
            max(a.`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
            max_by(a.`EV_LVL_Reliability`, a.`EV_LVL_PositedAt`) AS `EV_LVL_Reliability`,
            max_by(p.`EV_LVL_PLV_ID`, a.`EV_LVL_PositedAt`) AS `EV_LVL_PLV_ID`
        FROM
            `attributes`.`EV_LVL_Händelse_Level_Posit` p
        JOIN (
            -- the latest annex row of each posit
            SELECT
                `EV_LVL_ID`,
                max(`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
                max_by(`Metadata_EV_LVL`, `EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
                max_by(`EV_LVL_Reliability`, `EV_LVL_PositedAt`) AS `EV_LVL_Reliability`
            FROM
                `attributes`.`EV_LVL_Händelse_Level_Annex`
            GROUP BY
                `EV_LVL_ID`
        ) a
        ON
            a.`EV_LVL_ID` = p.`EV_LVL_ID`
        WHERE
            a.`EV_LVL_Reliability` = 1
        GROUP BY
            p.`EV_LVL_EV_ID`,
            p.`EV_LVL_ChangedAt`
    ) v
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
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
