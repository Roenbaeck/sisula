-- NEXUS TEMPORAL PERSPECTIVES ----------------------------------------------------------------------------------------
--
-- Uni-temporal nexus perspectives: latest (l), point-in-time (p), now (n) and difference (d), all views. They are made
-- as the anchor perspectives are: the point-in-time perspective reads @changingTimepoint and the difference perspective
-- @intervalStart, @intervalEnd and @selection, from the session that queries them, and the latest version of a
-- historized attribute is found with one GROUP BY and max_by() and not with a window, so that a query that does not use
-- the attribute does not read it.
--
CREATE OR REPLACE VIEW `nexuses`.`lEV_Händelse` AS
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
    `DAT`.`EV_DAT_Händelse_Datum`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_Händelse_Publik`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_Händelse_Intäkt`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_Händelse_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `kUTL`.`UTL_Utnyttjande` AS `EV_UTL_UTL_Utnyttjande`,
    `kUTL`.`Metadata_UTL` AS `EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ChangedAt`,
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
LEFT JOIN
    `attributes`.`EV_DAT_Händelse_Datum` `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_AUD_Händelse_Publik` `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_REV_Händelse_Intäkt` `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the latest version for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`EV_STA_EV_ID`,
        max(h.`EV_STA_ChangedAt`) AS `EV_STA_ChangedAt`,
        max_by(h.`Metadata_EV_STA`, h.`EV_STA_ChangedAt`) AS `Metadata_EV_STA`,
        max_by(h.`EV_STA_Händelse_Status`, h.`EV_STA_ChangedAt`) AS `EV_STA_Händelse_Status`
    FROM
        `attributes`.`EV_STA_Händelse_Status` h
    GROUP BY
        h.`EV_STA_EV_ID`
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_UTL_Händelse_Utnyttjande` `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `knots`.`UTL_Utnyttjande` `kUTL`
ON
    `kUTL`.`UTL_ID` = `UTL`.`EV_UTL_UTL_ID`
LEFT JOIN (
    -- the latest version for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`EV_LVL_EV_ID`,
        max(h.`EV_LVL_ChangedAt`) AS `EV_LVL_ChangedAt`,
        max_by(h.`Metadata_EV_LVL`, h.`EV_LVL_ChangedAt`) AS `Metadata_EV_LVL`,
        max_by(k.`PLV_Checksum`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_Checksum`,
        max_by(k.`PLV_Yrkesnivå`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_Yrkesnivå`,
        max_by(k.`Metadata_PLV`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_Metadata_PLV`,
        max_by(h.`EV_LVL_PLV_ID`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_ID`
    FROM
        `attributes`.`EV_LVL_Händelse_Level` h
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = h.`EV_LVL_PLV_ID`
    GROUP BY
        h.`EV_LVL_EV_ID`
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
;
CREATE OR REPLACE VIEW `nexuses`.`pEV_Händelse` AS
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
    `DAT`.`EV_DAT_Händelse_Datum`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_Händelse_Publik`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_Händelse_Intäkt`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_Händelse_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `kUTL`.`UTL_Utnyttjande` AS `EV_UTL_UTL_Utnyttjande`,
    `kUTL`.`Metadata_UTL` AS `EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ChangedAt`,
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
LEFT JOIN
    `attributes`.`EV_DAT_Händelse_Datum` `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_AUD_Händelse_Publik` `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_REV_Händelse_Intäkt` `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the latest version for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`EV_STA_EV_ID`,
        max(h.`EV_STA_ChangedAt`) AS `EV_STA_ChangedAt`,
        max_by(h.`Metadata_EV_STA`, h.`EV_STA_ChangedAt`) AS `Metadata_EV_STA`,
        max_by(h.`EV_STA_Händelse_Status`, h.`EV_STA_ChangedAt`) AS `EV_STA_Händelse_Status`
    FROM
        `attributes`.`EV_STA_Händelse_Status` h
    WHERE
        h.`EV_STA_ChangedAt` <= CAST(@changingTimepoint AS datetime)
    GROUP BY
        h.`EV_STA_EV_ID`
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_UTL_Händelse_Utnyttjande` `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `knots`.`UTL_Utnyttjande` `kUTL`
ON
    `kUTL`.`UTL_ID` = `UTL`.`EV_UTL_UTL_ID`
LEFT JOIN (
    -- the latest version for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`EV_LVL_EV_ID`,
        max(h.`EV_LVL_ChangedAt`) AS `EV_LVL_ChangedAt`,
        max_by(h.`Metadata_EV_LVL`, h.`EV_LVL_ChangedAt`) AS `Metadata_EV_LVL`,
        max_by(k.`PLV_Checksum`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_Checksum`,
        max_by(k.`PLV_Yrkesnivå`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_Yrkesnivå`,
        max_by(k.`Metadata_PLV`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_Metadata_PLV`,
        max_by(h.`EV_LVL_PLV_ID`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_ID`
    FROM
        `attributes`.`EV_LVL_Händelse_Level` h
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = h.`EV_LVL_PLV_ID`
    WHERE
        h.`EV_LVL_ChangedAt` <= CAST(@changingTimepoint AS date)
    GROUP BY
        h.`EV_LVL_EV_ID`
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
;
CREATE OR REPLACE VIEW `nexuses`.`nEV_Händelse` AS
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
    `DAT`.`EV_DAT_Händelse_Datum`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_Händelse_Publik`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_Händelse_Intäkt`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_Händelse_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `kUTL`.`UTL_Utnyttjande` AS `EV_UTL_UTL_Utnyttjande`,
    `kUTL`.`Metadata_UTL` AS `EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ChangedAt`,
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
LEFT JOIN
    `attributes`.`EV_DAT_Händelse_Datum` `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_AUD_Händelse_Publik` `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_REV_Händelse_Intäkt` `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the latest version for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`EV_STA_EV_ID`,
        max(h.`EV_STA_ChangedAt`) AS `EV_STA_ChangedAt`,
        max_by(h.`Metadata_EV_STA`, h.`EV_STA_ChangedAt`) AS `Metadata_EV_STA`,
        max_by(h.`EV_STA_Händelse_Status`, h.`EV_STA_ChangedAt`) AS `EV_STA_Händelse_Status`
    FROM
        `attributes`.`EV_STA_Händelse_Status` h
    WHERE
        h.`EV_STA_ChangedAt` <= CAST(utc_timestamp() AS datetime)
    GROUP BY
        h.`EV_STA_EV_ID`
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_UTL_Händelse_Utnyttjande` `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `knots`.`UTL_Utnyttjande` `kUTL`
ON
    `kUTL`.`UTL_ID` = `UTL`.`EV_UTL_UTL_ID`
LEFT JOIN (
    -- the latest version for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`EV_LVL_EV_ID`,
        max(h.`EV_LVL_ChangedAt`) AS `EV_LVL_ChangedAt`,
        max_by(h.`Metadata_EV_LVL`, h.`EV_LVL_ChangedAt`) AS `Metadata_EV_LVL`,
        max_by(k.`PLV_Checksum`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_Checksum`,
        max_by(k.`PLV_Yrkesnivå`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_Yrkesnivå`,
        max_by(k.`Metadata_PLV`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_Metadata_PLV`,
        max_by(h.`EV_LVL_PLV_ID`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_ID`
    FROM
        `attributes`.`EV_LVL_Händelse_Level` h
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = h.`EV_LVL_PLV_ID`
    WHERE
        h.`EV_LVL_ChangedAt` <= CAST(utc_timestamp() AS date)
    GROUP BY
        h.`EV_LVL_EV_ID`
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
;
-- the difference perspective: each change in the interval, with the values in effect then, every version joined with the
-- time until which it holds, when the next one does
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
    `DAT`.`EV_DAT_Händelse_Datum`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_Händelse_Publik`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_Händelse_Intäkt`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_Händelse_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `kUTL`.`UTL_Utnyttjande` AS `EV_UTL_UTL_Utnyttjande`,
    `kUTL`.`Metadata_UTL` AS `EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ChangedAt`,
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
        `attributes`.`EV_STA_Händelse_Status` h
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
        `attributes`.`EV_LVL_Händelse_Level` h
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
LEFT JOIN
    `attributes`.`EV_DAT_Händelse_Datum` `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_AUD_Händelse_Publik` `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_REV_Händelse_Intäkt` `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    SELECT
        h.*,
        lead(h.`EV_STA_ChangedAt`) OVER (
            PARTITION BY h.`EV_STA_EV_ID`
            ORDER BY h.`EV_STA_ChangedAt`
        ) AS `until`
    FROM
        `attributes`.`EV_STA_Händelse_Status` h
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
LEFT JOIN
    `attributes`.`EV_UTL_Händelse_Utnyttjande` `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `knots`.`UTL_Utnyttjande` `kUTL`
ON
    `kUTL`.`UTL_ID` = `UTL`.`EV_UTL_UTL_ID`
LEFT JOIN (
    SELECT
        h.*,
        lead(h.`EV_LVL_ChangedAt`) OVER (
            PARTITION BY h.`EV_LVL_EV_ID`
            ORDER BY h.`EV_LVL_ChangedAt`
        ) AS `until`
    FROM
        `attributes`.`EV_LVL_Händelse_Level` h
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
