-- NEXUS TEMPORAL PERSPECTIVES ----------------------------------------------------------------------------------------
--
-- Uni-temporal nexus perspectives: latest (l) and now (n). StarRocks has no function that returns a table, so the
-- perspectives that take a time (point-in-time and difference) are not made; the latest and the now perspectives take
-- none, and are views. The latest version of a historized attribute is found as in the anchor perspectives, with one
-- GROUP BY and max_by() and not with a window, so that a query that does not use the attribute does not read it.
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
