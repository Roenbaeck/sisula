-- ATTRIBUTE REWINDERS AND FORWARDERS ---------------------------------------------------------------------------------
--
-- A rewinder rewinds an attribute to a changing and a positing time: r<posit table> has the posits up to
-- @changingTimepoint, r<annex table> the annex rows up to @positingTimepoint, and r<attribute> each posit up to
-- @changingTimepoint with the latest of its annex rows up to @positingTimepoint, of each positor, or of @positor alone
-- when it is set. A forwarder (f) has the posits after @changingTimepoint instead. They are views that read the times
-- from the session that queries them, since StarRocks has no function that returns a table:
--
--   SET @positor = NULL, @changingTimepoint = '2024-06-01', @positingTimepoint = '2024-07-01';
--   SELECT * FROM rAC_NAM_Actor_Name;
--
-- A static attribute has no changing time, so its r<attribute> does not read @changingTimepoint, and it has no forwarder.
-- The latest annex row of a posit is found with a GROUP BY of the posit and the positor, and max_by() of the positing time.
--
CREATE OR REPLACE VIEW `attributes`.`rEV_DAT_Händelse_Datum_Annex` AS
SELECT
    `Metadata_EV_DAT`,
    `EV_DAT_ID`,
    `EV_DAT_PositedAt`,
    `EV_DAT_Positor`,
    `EV_DAT_Reliability`,
    `EV_DAT_Assertion`
FROM
    `attributes`.`EV_DAT_Händelse_Datum_Annex`
WHERE
    `EV_DAT_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_DAT_Händelse_Datum` AS
SELECT
    a.`Metadata_EV_DAT`,
    p.`EV_DAT_ID`,
    a.`EV_DAT_PositedAt`,
    a.`EV_DAT_Positor`,
    a.`EV_DAT_Reliability`,
    a.`EV_DAT_Assertion`,
    p.`EV_DAT_EV_ID`,
    p.`EV_DAT_Händelse_Datum`
FROM
    `attributes`.`EV_DAT_Händelse_Datum_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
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
    AND
        `EV_DAT_Positor` = COALESCE(CAST(@positor AS smallint), `EV_DAT_Positor`)
    GROUP BY
        `EV_DAT_ID`,
        `EV_DAT_Positor`
) a
ON
    a.`EV_DAT_ID` = p.`EV_DAT_ID`
;
CREATE OR REPLACE VIEW `attributes`.`rEV_AUD_Händelse_Publik_Annex` AS
SELECT
    `Metadata_EV_AUD`,
    `EV_AUD_ID`,
    `EV_AUD_PositedAt`,
    `EV_AUD_Positor`,
    `EV_AUD_Reliability`,
    `EV_AUD_Assertion`
FROM
    `attributes`.`EV_AUD_Händelse_Publik_Annex`
WHERE
    `EV_AUD_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_AUD_Händelse_Publik` AS
SELECT
    a.`Metadata_EV_AUD`,
    p.`EV_AUD_ID`,
    a.`EV_AUD_PositedAt`,
    a.`EV_AUD_Positor`,
    a.`EV_AUD_Reliability`,
    a.`EV_AUD_Assertion`,
    p.`EV_AUD_EV_ID`,
    p.`EV_AUD_Händelse_Publik`
FROM
    `attributes`.`EV_AUD_Händelse_Publik_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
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
    AND
        `EV_AUD_Positor` = COALESCE(CAST(@positor AS smallint), `EV_AUD_Positor`)
    GROUP BY
        `EV_AUD_ID`,
        `EV_AUD_Positor`
) a
ON
    a.`EV_AUD_ID` = p.`EV_AUD_ID`
;
CREATE OR REPLACE VIEW `attributes`.`rEV_REV_Händelse_Intäkt_Annex` AS
SELECT
    `Metadata_EV_REV`,
    `EV_REV_ID`,
    `EV_REV_PositedAt`,
    `EV_REV_Positor`,
    `EV_REV_Reliability`,
    `EV_REV_Assertion`
FROM
    `attributes`.`EV_REV_Händelse_Intäkt_Annex`
WHERE
    `EV_REV_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_REV_Händelse_Intäkt` AS
SELECT
    a.`Metadata_EV_REV`,
    p.`EV_REV_ID`,
    a.`EV_REV_PositedAt`,
    a.`EV_REV_Positor`,
    a.`EV_REV_Reliability`,
    a.`EV_REV_Assertion`,
    p.`EV_REV_EV_ID`,
    p.`EV_REV_Händelse_Intäkt`
FROM
    `attributes`.`EV_REV_Händelse_Intäkt_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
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
    AND
        `EV_REV_Positor` = COALESCE(CAST(@positor AS smallint), `EV_REV_Positor`)
    GROUP BY
        `EV_REV_ID`,
        `EV_REV_Positor`
) a
ON
    a.`EV_REV_ID` = p.`EV_REV_ID`
;
CREATE OR REPLACE VIEW `attributes`.`rEV_STA_Händelse_Status_Posit` AS
SELECT
    `EV_STA_ID`,
    `EV_STA_EV_ID`,
    `EV_STA_Händelse_Status`,
    `EV_STA_ChangedAt`
FROM
    `attributes`.`EV_STA_Händelse_Status_Posit`
WHERE
    `EV_STA_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fEV_STA_Händelse_Status_Posit` AS
SELECT
    `EV_STA_ID`,
    `EV_STA_EV_ID`,
    `EV_STA_Händelse_Status`,
    `EV_STA_ChangedAt`
FROM
    `attributes`.`EV_STA_Händelse_Status_Posit`
WHERE
    `EV_STA_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_STA_Händelse_Status_Annex` AS
SELECT
    `Metadata_EV_STA`,
    `EV_STA_ID`,
    `EV_STA_PositedAt`,
    `EV_STA_Positor`,
    `EV_STA_Reliability`,
    `EV_STA_Assertion`
FROM
    `attributes`.`EV_STA_Händelse_Status_Annex`
WHERE
    `EV_STA_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_STA_Händelse_Status` AS
SELECT
    a.`Metadata_EV_STA`,
    p.`EV_STA_ID`,
    a.`EV_STA_PositedAt`,
    a.`EV_STA_Positor`,
    a.`EV_STA_Reliability`,
    a.`EV_STA_Assertion`,
    p.`EV_STA_EV_ID`,
    p.`EV_STA_Händelse_Status`,
    p.`EV_STA_ChangedAt`
FROM
    `attributes`.`EV_STA_Händelse_Status_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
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
    AND
        `EV_STA_Positor` = COALESCE(CAST(@positor AS smallint), `EV_STA_Positor`)
    GROUP BY
        `EV_STA_ID`,
        `EV_STA_Positor`
) a
ON
    a.`EV_STA_ID` = p.`EV_STA_ID`
WHERE
    p.`EV_STA_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fEV_STA_Händelse_Status` AS
SELECT
    a.`Metadata_EV_STA`,
    p.`EV_STA_ID`,
    a.`EV_STA_PositedAt`,
    a.`EV_STA_Positor`,
    a.`EV_STA_Reliability`,
    a.`EV_STA_Assertion`,
    p.`EV_STA_EV_ID`,
    p.`EV_STA_Händelse_Status`,
    p.`EV_STA_ChangedAt`
FROM
    `attributes`.`EV_STA_Händelse_Status_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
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
    AND
        `EV_STA_Positor` = COALESCE(CAST(@positor AS smallint), `EV_STA_Positor`)
    GROUP BY
        `EV_STA_ID`,
        `EV_STA_Positor`
) a
ON
    a.`EV_STA_ID` = p.`EV_STA_ID`
WHERE
    p.`EV_STA_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_UTL_Händelse_Utnyttjande_Annex` AS
SELECT
    `Metadata_EV_UTL`,
    `EV_UTL_ID`,
    `EV_UTL_PositedAt`,
    `EV_UTL_Positor`,
    `EV_UTL_Reliability`,
    `EV_UTL_Assertion`
FROM
    `attributes`.`EV_UTL_Händelse_Utnyttjande_Annex`
WHERE
    `EV_UTL_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_UTL_Händelse_Utnyttjande` AS
SELECT
    a.`Metadata_EV_UTL`,
    p.`EV_UTL_ID`,
    a.`EV_UTL_PositedAt`,
    a.`EV_UTL_Positor`,
    a.`EV_UTL_Reliability`,
    a.`EV_UTL_Assertion`,
    p.`EV_UTL_EV_ID`,
    p.`EV_UTL_UTL_ID`
FROM
    `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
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
    AND
        `EV_UTL_Positor` = COALESCE(CAST(@positor AS smallint), `EV_UTL_Positor`)
    GROUP BY
        `EV_UTL_ID`,
        `EV_UTL_Positor`
) a
ON
    a.`EV_UTL_ID` = p.`EV_UTL_ID`
;
CREATE OR REPLACE VIEW `attributes`.`rEV_LVL_Händelse_Level_Posit` AS
SELECT
    `EV_LVL_ID`,
    `EV_LVL_EV_ID`,
    `EV_LVL_PLV_ID`,
    `EV_LVL_ChangedAt`
FROM
    `attributes`.`EV_LVL_Händelse_Level_Posit`
WHERE
    `EV_LVL_ChangedAt` <= CAST(@changingTimepoint AS date)
;
CREATE OR REPLACE VIEW `attributes`.`fEV_LVL_Händelse_Level_Posit` AS
SELECT
    `EV_LVL_ID`,
    `EV_LVL_EV_ID`,
    `EV_LVL_PLV_ID`,
    `EV_LVL_ChangedAt`
FROM
    `attributes`.`EV_LVL_Händelse_Level_Posit`
WHERE
    `EV_LVL_ChangedAt` > CAST(@changingTimepoint AS date)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_LVL_Händelse_Level_Annex` AS
SELECT
    `Metadata_EV_LVL`,
    `EV_LVL_ID`,
    `EV_LVL_PositedAt`,
    `EV_LVL_Positor`,
    `EV_LVL_Reliability`,
    `EV_LVL_Assertion`
FROM
    `attributes`.`EV_LVL_Händelse_Level_Annex`
WHERE
    `EV_LVL_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_LVL_Händelse_Level` AS
SELECT
    a.`Metadata_EV_LVL`,
    p.`EV_LVL_ID`,
    a.`EV_LVL_PositedAt`,
    a.`EV_LVL_Positor`,
    a.`EV_LVL_Reliability`,
    a.`EV_LVL_Assertion`,
    p.`EV_LVL_EV_ID`,
    p.`EV_LVL_PLV_ID`,
    p.`EV_LVL_ChangedAt`
FROM
    `attributes`.`EV_LVL_Händelse_Level_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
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
    AND
        `EV_LVL_Positor` = COALESCE(CAST(@positor AS smallint), `EV_LVL_Positor`)
    GROUP BY
        `EV_LVL_ID`,
        `EV_LVL_Positor`
) a
ON
    a.`EV_LVL_ID` = p.`EV_LVL_ID`
WHERE
    p.`EV_LVL_ChangedAt` <= CAST(@changingTimepoint AS date)
;
CREATE OR REPLACE VIEW `attributes`.`fEV_LVL_Händelse_Level` AS
SELECT
    a.`Metadata_EV_LVL`,
    p.`EV_LVL_ID`,
    a.`EV_LVL_PositedAt`,
    a.`EV_LVL_Positor`,
    a.`EV_LVL_Reliability`,
    a.`EV_LVL_Assertion`,
    p.`EV_LVL_EV_ID`,
    p.`EV_LVL_PLV_ID`,
    p.`EV_LVL_ChangedAt`
FROM
    `attributes`.`EV_LVL_Händelse_Level_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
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
    AND
        `EV_LVL_Positor` = COALESCE(CAST(@positor AS smallint), `EV_LVL_Positor`)
    GROUP BY
        `EV_LVL_ID`,
        `EV_LVL_Positor`
) a
ON
    a.`EV_LVL_ID` = p.`EV_LVL_ID`
WHERE
    p.`EV_LVL_ChangedAt` > CAST(@changingTimepoint AS date)
;
CREATE OR REPLACE VIEW `attributes`.`rST_NAM_Scen_Namn_Posit` AS
SELECT
    `ST_NAM_ID`,
    `ST_NAM_ST_ID`,
    `ST_NAM_Scen_Namn`,
    `ST_NAM_ChangedAt`
FROM
    `attributes`.`ST_NAM_Scen_Namn_Posit`
WHERE
    `ST_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fST_NAM_Scen_Namn_Posit` AS
SELECT
    `ST_NAM_ID`,
    `ST_NAM_ST_ID`,
    `ST_NAM_Scen_Namn`,
    `ST_NAM_ChangedAt`
FROM
    `attributes`.`ST_NAM_Scen_Namn_Posit`
WHERE
    `ST_NAM_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_NAM_Scen_Namn_Annex` AS
SELECT
    `Metadata_ST_NAM`,
    `ST_NAM_ID`,
    `ST_NAM_PositedAt`,
    `ST_NAM_Positor`,
    `ST_NAM_Reliability`,
    `ST_NAM_Assertion`
FROM
    `attributes`.`ST_NAM_Scen_Namn_Annex`
WHERE
    `ST_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_NAM_Scen_Namn` AS
SELECT
    a.`Metadata_ST_NAM`,
    p.`ST_NAM_ID`,
    a.`ST_NAM_PositedAt`,
    a.`ST_NAM_Positor`,
    a.`ST_NAM_Reliability`,
    a.`ST_NAM_Assertion`,
    p.`ST_NAM_ST_ID`,
    p.`ST_NAM_Scen_Namn`,
    p.`ST_NAM_ChangedAt`
FROM
    `attributes`.`ST_NAM_Scen_Namn_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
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
    AND
        `ST_NAM_Positor` = COALESCE(CAST(@positor AS smallint), `ST_NAM_Positor`)
    GROUP BY
        `ST_NAM_ID`,
        `ST_NAM_Positor`
) a
ON
    a.`ST_NAM_ID` = p.`ST_NAM_ID`
WHERE
    p.`ST_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fST_NAM_Scen_Namn` AS
SELECT
    a.`Metadata_ST_NAM`,
    p.`ST_NAM_ID`,
    a.`ST_NAM_PositedAt`,
    a.`ST_NAM_Positor`,
    a.`ST_NAM_Reliability`,
    a.`ST_NAM_Assertion`,
    p.`ST_NAM_ST_ID`,
    p.`ST_NAM_Scen_Namn`,
    p.`ST_NAM_ChangedAt`
FROM
    `attributes`.`ST_NAM_Scen_Namn_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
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
    AND
        `ST_NAM_Positor` = COALESCE(CAST(@positor AS smallint), `ST_NAM_Positor`)
    GROUP BY
        `ST_NAM_ID`,
        `ST_NAM_Positor`
) a
ON
    a.`ST_NAM_ID` = p.`ST_NAM_ID`
WHERE
    p.`ST_NAM_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_LOC_Scen_Plats_Annex` AS
SELECT
    `Metadata_ST_LOC`,
    `ST_LOC_ID`,
    `ST_LOC_PositedAt`,
    `ST_LOC_Positor`,
    `ST_LOC_Reliability`,
    `ST_LOC_Assertion`
FROM
    `attributes`.`ST_LOC_Scen_Plats_Annex`
WHERE
    `ST_LOC_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_LOC_Scen_Plats` AS
SELECT
    a.`Metadata_ST_LOC`,
    p.`ST_LOC_ID`,
    a.`ST_LOC_PositedAt`,
    a.`ST_LOC_Positor`,
    a.`ST_LOC_Reliability`,
    a.`ST_LOC_Assertion`,
    p.`ST_LOC_ST_ID`,
    p.`ST_LOC_Checksum`,
    p.`ST_LOC_Scen_Plats`
FROM
    `attributes`.`ST_LOC_Scen_Plats_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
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
    AND
        `ST_LOC_Positor` = COALESCE(CAST(@positor AS smallint), `ST_LOC_Positor`)
    GROUP BY
        `ST_LOC_ID`,
        `ST_LOC_Positor`
) a
ON
    a.`ST_LOC_ID` = p.`ST_LOC_ID`
;
CREATE OR REPLACE VIEW `attributes`.`rST_AVG_Scen_Medel_Posit` AS
SELECT
    `ST_AVG_ID`,
    `ST_AVG_ST_ID`,
    `ST_AVG_UTL_ID`,
    `ST_AVG_ChangedAt`
FROM
    `attributes`.`ST_AVG_Scen_Medel_Posit`
WHERE
    `ST_AVG_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fST_AVG_Scen_Medel_Posit` AS
SELECT
    `ST_AVG_ID`,
    `ST_AVG_ST_ID`,
    `ST_AVG_UTL_ID`,
    `ST_AVG_ChangedAt`
FROM
    `attributes`.`ST_AVG_Scen_Medel_Posit`
WHERE
    `ST_AVG_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_AVG_Scen_Medel_Annex` AS
SELECT
    `Metadata_ST_AVG`,
    `ST_AVG_ID`,
    `ST_AVG_PositedAt`,
    `ST_AVG_Positor`,
    `ST_AVG_Reliability`,
    `ST_AVG_Assertion`
FROM
    `attributes`.`ST_AVG_Scen_Medel_Annex`
WHERE
    `ST_AVG_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_AVG_Scen_Medel` AS
SELECT
    a.`Metadata_ST_AVG`,
    p.`ST_AVG_ID`,
    a.`ST_AVG_PositedAt`,
    a.`ST_AVG_Positor`,
    a.`ST_AVG_Reliability`,
    a.`ST_AVG_Assertion`,
    p.`ST_AVG_ST_ID`,
    p.`ST_AVG_UTL_ID`,
    p.`ST_AVG_ChangedAt`
FROM
    `attributes`.`ST_AVG_Scen_Medel_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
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
    AND
        `ST_AVG_Positor` = COALESCE(CAST(@positor AS smallint), `ST_AVG_Positor`)
    GROUP BY
        `ST_AVG_ID`,
        `ST_AVG_Positor`
) a
ON
    a.`ST_AVG_ID` = p.`ST_AVG_ID`
WHERE
    p.`ST_AVG_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fST_AVG_Scen_Medel` AS
SELECT
    a.`Metadata_ST_AVG`,
    p.`ST_AVG_ID`,
    a.`ST_AVG_PositedAt`,
    a.`ST_AVG_Positor`,
    a.`ST_AVG_Reliability`,
    a.`ST_AVG_Assertion`,
    p.`ST_AVG_ST_ID`,
    p.`ST_AVG_UTL_ID`,
    p.`ST_AVG_ChangedAt`
FROM
    `attributes`.`ST_AVG_Scen_Medel_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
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
    AND
        `ST_AVG_Positor` = COALESCE(CAST(@positor AS smallint), `ST_AVG_Positor`)
    GROUP BY
        `ST_AVG_ID`,
        `ST_AVG_Positor`
) a
ON
    a.`ST_AVG_ID` = p.`ST_AVG_ID`
WHERE
    p.`ST_AVG_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_MIN_Scen_Minimum_Annex` AS
SELECT
    `Metadata_ST_MIN`,
    `ST_MIN_ID`,
    `ST_MIN_PositedAt`,
    `ST_MIN_Positor`,
    `ST_MIN_Reliability`,
    `ST_MIN_Assertion`
FROM
    `attributes`.`ST_MIN_Scen_Minimum_Annex`
WHERE
    `ST_MIN_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_MIN_Scen_Minimum` AS
SELECT
    a.`Metadata_ST_MIN`,
    p.`ST_MIN_ID`,
    a.`ST_MIN_PositedAt`,
    a.`ST_MIN_Positor`,
    a.`ST_MIN_Reliability`,
    a.`ST_MIN_Assertion`,
    p.`ST_MIN_ST_ID`,
    p.`ST_MIN_UTL_ID`
FROM
    `attributes`.`ST_MIN_Scen_Minimum_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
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
    AND
        `ST_MIN_Positor` = COALESCE(CAST(@positor AS smallint), `ST_MIN_Positor`)
    GROUP BY
        `ST_MIN_ID`,
        `ST_MIN_Positor`
) a
ON
    a.`ST_MIN_ID` = p.`ST_MIN_ID`
;
CREATE OR REPLACE VIEW `attributes`.`rAC_NAM_Skådespelare_Namn_Posit` AS
SELECT
    `AC_NAM_ID`,
    `AC_NAM_AC_ID`,
    `AC_NAM_Skådespelare_Namn`,
    `AC_NAM_ChangedAt`
FROM
    `attributes`.`AC_NAM_Skådespelare_Namn_Posit`
WHERE
    `AC_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fAC_NAM_Skådespelare_Namn_Posit` AS
SELECT
    `AC_NAM_ID`,
    `AC_NAM_AC_ID`,
    `AC_NAM_Skådespelare_Namn`,
    `AC_NAM_ChangedAt`
FROM
    `attributes`.`AC_NAM_Skådespelare_Namn_Posit`
WHERE
    `AC_NAM_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rAC_NAM_Skådespelare_Namn_Annex` AS
SELECT
    `Metadata_AC_NAM`,
    `AC_NAM_ID`,
    `AC_NAM_PositedAt`,
    `AC_NAM_Positor`,
    `AC_NAM_Reliability`,
    `AC_NAM_Assertion`
FROM
    `attributes`.`AC_NAM_Skådespelare_Namn_Annex`
WHERE
    `AC_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rAC_NAM_Skådespelare_Namn` AS
SELECT
    a.`Metadata_AC_NAM`,
    p.`AC_NAM_ID`,
    a.`AC_NAM_PositedAt`,
    a.`AC_NAM_Positor`,
    a.`AC_NAM_Reliability`,
    a.`AC_NAM_Assertion`,
    p.`AC_NAM_AC_ID`,
    p.`AC_NAM_Skådespelare_Namn`,
    p.`AC_NAM_ChangedAt`
FROM
    `attributes`.`AC_NAM_Skådespelare_Namn_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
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
    AND
        `AC_NAM_Positor` = COALESCE(CAST(@positor AS smallint), `AC_NAM_Positor`)
    GROUP BY
        `AC_NAM_ID`,
        `AC_NAM_Positor`
) a
ON
    a.`AC_NAM_ID` = p.`AC_NAM_ID`
WHERE
    p.`AC_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fAC_NAM_Skådespelare_Namn` AS
SELECT
    a.`Metadata_AC_NAM`,
    p.`AC_NAM_ID`,
    a.`AC_NAM_PositedAt`,
    a.`AC_NAM_Positor`,
    a.`AC_NAM_Reliability`,
    a.`AC_NAM_Assertion`,
    p.`AC_NAM_AC_ID`,
    p.`AC_NAM_Skådespelare_Namn`,
    p.`AC_NAM_ChangedAt`
FROM
    `attributes`.`AC_NAM_Skådespelare_Namn_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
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
    AND
        `AC_NAM_Positor` = COALESCE(CAST(@positor AS smallint), `AC_NAM_Positor`)
    GROUP BY
        `AC_NAM_ID`,
        `AC_NAM_Positor`
) a
ON
    a.`AC_NAM_ID` = p.`AC_NAM_ID`
WHERE
    p.`AC_NAM_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rAC_GEN_Skådespelare_Kön_Annex` AS
SELECT
    `Metadata_AC_GEN`,
    `AC_GEN_ID`,
    `AC_GEN_PositedAt`,
    `AC_GEN_Positor`,
    `AC_GEN_Reliability`,
    `AC_GEN_Assertion`
FROM
    `attributes`.`AC_GEN_Skådespelare_Kön_Annex`
WHERE
    `AC_GEN_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rAC_GEN_Skådespelare_Kön` AS
SELECT
    a.`Metadata_AC_GEN`,
    p.`AC_GEN_ID`,
    a.`AC_GEN_PositedAt`,
    a.`AC_GEN_Positor`,
    a.`AC_GEN_Reliability`,
    a.`AC_GEN_Assertion`,
    p.`AC_GEN_AC_ID`,
    p.`AC_GEN_GEN_ID`
FROM
    `attributes`.`AC_GEN_Skådespelare_Kön_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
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
    AND
        `AC_GEN_Positor` = COALESCE(CAST(@positor AS smallint), `AC_GEN_Positor`)
    GROUP BY
        `AC_GEN_ID`,
        `AC_GEN_Positor`
) a
ON
    a.`AC_GEN_ID` = p.`AC_GEN_ID`
;
CREATE OR REPLACE VIEW `attributes`.`rAC_PLV_Skådespelare_Yrkesnivå_Posit` AS
SELECT
    `AC_PLV_ID`,
    `AC_PLV_AC_ID`,
    `AC_PLV_PLV_ID`,
    `AC_PLV_ChangedAt`
FROM
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit`
WHERE
    `AC_PLV_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fAC_PLV_Skådespelare_Yrkesnivå_Posit` AS
SELECT
    `AC_PLV_ID`,
    `AC_PLV_AC_ID`,
    `AC_PLV_PLV_ID`,
    `AC_PLV_ChangedAt`
FROM
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit`
WHERE
    `AC_PLV_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rAC_PLV_Skådespelare_Yrkesnivå_Annex` AS
SELECT
    `Metadata_AC_PLV`,
    `AC_PLV_ID`,
    `AC_PLV_PositedAt`,
    `AC_PLV_Positor`,
    `AC_PLV_Reliability`,
    `AC_PLV_Assertion`
FROM
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Annex`
WHERE
    `AC_PLV_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rAC_PLV_Skådespelare_Yrkesnivå` AS
SELECT
    a.`Metadata_AC_PLV`,
    p.`AC_PLV_ID`,
    a.`AC_PLV_PositedAt`,
    a.`AC_PLV_Positor`,
    a.`AC_PLV_Reliability`,
    a.`AC_PLV_Assertion`,
    p.`AC_PLV_AC_ID`,
    p.`AC_PLV_PLV_ID`,
    p.`AC_PLV_ChangedAt`
FROM
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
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
    AND
        `AC_PLV_Positor` = COALESCE(CAST(@positor AS smallint), `AC_PLV_Positor`)
    GROUP BY
        `AC_PLV_ID`,
        `AC_PLV_Positor`
) a
ON
    a.`AC_PLV_ID` = p.`AC_PLV_ID`
WHERE
    p.`AC_PLV_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fAC_PLV_Skådespelare_Yrkesnivå` AS
SELECT
    a.`Metadata_AC_PLV`,
    p.`AC_PLV_ID`,
    a.`AC_PLV_PositedAt`,
    a.`AC_PLV_Positor`,
    a.`AC_PLV_Reliability`,
    a.`AC_PLV_Assertion`,
    p.`AC_PLV_AC_ID`,
    p.`AC_PLV_PLV_ID`,
    p.`AC_PLV_ChangedAt`
FROM
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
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
    AND
        `AC_PLV_Positor` = COALESCE(CAST(@positor AS smallint), `AC_PLV_Positor`)
    GROUP BY
        `AC_PLV_ID`,
        `AC_PLV_Positor`
) a
ON
    a.`AC_PLV_ID` = p.`AC_PLV_ID`
WHERE
    p.`AC_PLV_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rPR_NAM_Föreställning_Namn_Annex` AS
SELECT
    `Metadata_PR_NAM`,
    `PR_NAM_ID`,
    `PR_NAM_PositedAt`,
    `PR_NAM_Positor`,
    `PR_NAM_Reliability`,
    `PR_NAM_Assertion`
FROM
    `attributes`.`PR_NAM_Föreställning_Namn_Annex`
WHERE
    `PR_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rPR_NAM_Föreställning_Namn` AS
SELECT
    a.`Metadata_PR_NAM`,
    p.`PR_NAM_ID`,
    a.`PR_NAM_PositedAt`,
    a.`PR_NAM_Positor`,
    a.`PR_NAM_Reliability`,
    a.`PR_NAM_Assertion`,
    p.`PR_NAM_PR_ID`,
    p.`PR_NAM_Föreställning_Namn`
FROM
    `attributes`.`PR_NAM_Föreställning_Namn_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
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
    AND
        `PR_NAM_Positor` = COALESCE(CAST(@positor AS smallint), `PR_NAM_Positor`)
    GROUP BY
        `PR_NAM_ID`,
        `PR_NAM_Positor`
) a
ON
    a.`PR_NAM_ID` = p.`PR_NAM_ID`
;
CREATE OR REPLACE VIEW `attributes`.`rPR_LEN_Föreställning_Längd_Posit` AS
SELECT
    `PR_LEN_ID`,
    `PR_LEN_PR_ID`,
    `PR_LEN_Föreställning_Längd`,
    `PR_LEN_ChangedAt`
FROM
    `attributes`.`PR_LEN_Föreställning_Längd_Posit`
WHERE
    `PR_LEN_ChangedAt` <= CAST(@changingTimepoint AS date)
;
CREATE OR REPLACE VIEW `attributes`.`fPR_LEN_Föreställning_Längd_Posit` AS
SELECT
    `PR_LEN_ID`,
    `PR_LEN_PR_ID`,
    `PR_LEN_Föreställning_Längd`,
    `PR_LEN_ChangedAt`
FROM
    `attributes`.`PR_LEN_Föreställning_Längd_Posit`
WHERE
    `PR_LEN_ChangedAt` > CAST(@changingTimepoint AS date)
;
CREATE OR REPLACE VIEW `attributes`.`rPR_LEN_Föreställning_Längd_Annex` AS
SELECT
    `Metadata_PR_LEN`,
    `PR_LEN_ID`,
    `PR_LEN_PositedAt`,
    `PR_LEN_Positor`,
    `PR_LEN_Reliability`,
    `PR_LEN_Assertion`
FROM
    `attributes`.`PR_LEN_Föreställning_Längd_Annex`
WHERE
    `PR_LEN_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rPR_LEN_Föreställning_Längd` AS
SELECT
    a.`Metadata_PR_LEN`,
    p.`PR_LEN_ID`,
    a.`PR_LEN_PositedAt`,
    a.`PR_LEN_Positor`,
    a.`PR_LEN_Reliability`,
    a.`PR_LEN_Assertion`,
    p.`PR_LEN_PR_ID`,
    p.`PR_LEN_Föreställning_Längd`,
    p.`PR_LEN_ChangedAt`
FROM
    `attributes`.`PR_LEN_Föreställning_Längd_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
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
    AND
        `PR_LEN_Positor` = COALESCE(CAST(@positor AS smallint), `PR_LEN_Positor`)
    GROUP BY
        `PR_LEN_ID`,
        `PR_LEN_Positor`
) a
ON
    a.`PR_LEN_ID` = p.`PR_LEN_ID`
WHERE
    p.`PR_LEN_ChangedAt` <= CAST(@changingTimepoint AS date)
;
CREATE OR REPLACE VIEW `attributes`.`fPR_LEN_Föreställning_Längd` AS
SELECT
    a.`Metadata_PR_LEN`,
    p.`PR_LEN_ID`,
    a.`PR_LEN_PositedAt`,
    a.`PR_LEN_Positor`,
    a.`PR_LEN_Reliability`,
    a.`PR_LEN_Assertion`,
    p.`PR_LEN_PR_ID`,
    p.`PR_LEN_Föreställning_Längd`,
    p.`PR_LEN_ChangedAt`
FROM
    `attributes`.`PR_LEN_Föreställning_Längd_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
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
    AND
        `PR_LEN_Positor` = COALESCE(CAST(@positor AS smallint), `PR_LEN_Positor`)
    GROUP BY
        `PR_LEN_ID`,
        `PR_LEN_Positor`
) a
ON
    a.`PR_LEN_ID` = p.`PR_LEN_ID`
WHERE
    p.`PR_LEN_ChangedAt` > CAST(@changingTimepoint AS date)
;
