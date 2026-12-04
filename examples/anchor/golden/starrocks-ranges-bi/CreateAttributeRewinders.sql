-- ATTRIBUTE REWINDERS AND FORWARDERS ---------------------------------------------------------------------------------
--
-- A rewinder rewinds an attribute to a changing and a positing time: r<posit table> has the posits up to
-- @changingTimepoint, r<annex table> the annex rows up to @positingTimepoint, and r<attribute> each posit up to
-- @changingTimepoint with the latest of its annex rows up to @positingTimepoint, which says whether it was asserted or
-- retracted then. A forwarder (f) has the posits after @changingTimepoint instead. They are views that read the times
-- from the session that queries them, since StarRocks has no function that returns a table:
--
--   SET @changingTimepoint = '2024-06-01', @positingTimepoint = '2024-07-01';
--   SELECT * FROM rAC_NAM_Actor_Name;
--
-- A static attribute has no changing time, so its r<attribute> reads only @positingTimepoint, and it has no forwarder.
-- The latest annex row of a posit is found with a GROUP BY of the posit and max_by() of the positing time.
--
CREATE OR REPLACE VIEW `attributes`.`rEV_DAT_Event_Date_Meta` AS
SELECT
    `Metadata_EV_DAT`,
    `EV_DAT_ID`,
    `EV_DAT_PositedAt`,
    `EV_DAT_Confidence`
FROM
    `attributes`.`EV_DAT_Event_Date_Meta`
WHERE
    `EV_DAT_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_DAT_Event_Date` AS
SELECT
    a.`Metadata_EV_DAT`,
    p.`EV_DAT_ID`,
    a.`EV_DAT_PositedAt`,
    a.`EV_DAT_Confidence`,
    p.`EV_DAT_EV_ID`,
    p.`EV_DAT_Event_Date`
FROM
    `attributes`.`EV_DAT_Event_Date_Fact` p
JOIN (
    -- the latest annex row of each posit up to the positing time
    SELECT
        `EV_DAT_ID`,
        max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
        max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
        max_by(`EV_DAT_Confidence`, `EV_DAT_PositedAt`) AS `EV_DAT_Confidence`
    FROM
        `attributes`.`EV_DAT_Event_Date_Meta`
    WHERE
        `EV_DAT_PositedAt` <= CAST(@positingTimepoint AS datetime)
    GROUP BY
        `EV_DAT_ID`
) a
ON
    a.`EV_DAT_ID` = p.`EV_DAT_ID`
;
CREATE OR REPLACE VIEW `attributes`.`rEV_AUD_Event_Audience_Meta` AS
SELECT
    `Metadata_EV_AUD`,
    `EV_AUD_ID`,
    `EV_AUD_PositedAt`,
    `EV_AUD_Confidence`
FROM
    `attributes`.`EV_AUD_Event_Audience_Meta`
WHERE
    `EV_AUD_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_AUD_Event_Audience` AS
SELECT
    a.`Metadata_EV_AUD`,
    p.`EV_AUD_ID`,
    a.`EV_AUD_PositedAt`,
    a.`EV_AUD_Confidence`,
    p.`EV_AUD_EV_ID`,
    p.`EV_AUD_Event_Audience`
FROM
    `attributes`.`EV_AUD_Event_Audience_Fact` p
JOIN (
    -- the latest annex row of each posit up to the positing time
    SELECT
        `EV_AUD_ID`,
        max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
        max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
        max_by(`EV_AUD_Confidence`, `EV_AUD_PositedAt`) AS `EV_AUD_Confidence`
    FROM
        `attributes`.`EV_AUD_Event_Audience_Meta`
    WHERE
        `EV_AUD_PositedAt` <= CAST(@positingTimepoint AS datetime)
    GROUP BY
        `EV_AUD_ID`
) a
ON
    a.`EV_AUD_ID` = p.`EV_AUD_ID`
;
CREATE OR REPLACE VIEW `attributes`.`rEV_REV_Event_Revenue_Meta` AS
SELECT
    `Metadata_EV_REV`,
    `EV_REV_ID`,
    `EV_REV_PositedAt`,
    `EV_REV_Confidence`
FROM
    `attributes`.`EV_REV_Event_Revenue_Meta`
WHERE
    `EV_REV_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_REV_Event_Revenue` AS
SELECT
    a.`Metadata_EV_REV`,
    p.`EV_REV_ID`,
    a.`EV_REV_PositedAt`,
    a.`EV_REV_Confidence`,
    p.`EV_REV_EV_ID`,
    p.`EV_REV_Event_Revenue`
FROM
    `attributes`.`EV_REV_Event_Revenue_Fact` p
JOIN (
    -- the latest annex row of each posit up to the positing time
    SELECT
        `EV_REV_ID`,
        max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
        max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
        max_by(`EV_REV_Confidence`, `EV_REV_PositedAt`) AS `EV_REV_Confidence`
    FROM
        `attributes`.`EV_REV_Event_Revenue_Meta`
    WHERE
        `EV_REV_PositedAt` <= CAST(@positingTimepoint AS datetime)
    GROUP BY
        `EV_REV_ID`
) a
ON
    a.`EV_REV_ID` = p.`EV_REV_ID`
;
CREATE OR REPLACE VIEW `attributes`.`rEV_STA_Event_Status_Fact` AS
SELECT
    `EV_STA_ID`,
    `EV_STA_EV_ID`,
    `EV_STA_Event_Status`,
    `EV_STA_ChangedAt`
FROM
    `attributes`.`EV_STA_Event_Status_Fact`
WHERE
    `EV_STA_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fEV_STA_Event_Status_Fact` AS
SELECT
    `EV_STA_ID`,
    `EV_STA_EV_ID`,
    `EV_STA_Event_Status`,
    `EV_STA_ChangedAt`
FROM
    `attributes`.`EV_STA_Event_Status_Fact`
WHERE
    `EV_STA_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_STA_Event_Status_Meta` AS
SELECT
    `Metadata_EV_STA`,
    `EV_STA_ID`,
    `EV_STA_PositedAt`,
    `EV_STA_Confidence`
FROM
    `attributes`.`EV_STA_Event_Status_Meta`
WHERE
    `EV_STA_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_STA_Event_Status` AS
SELECT
    a.`Metadata_EV_STA`,
    p.`EV_STA_ID`,
    a.`EV_STA_PositedAt`,
    a.`EV_STA_Confidence`,
    p.`EV_STA_EV_ID`,
    p.`EV_STA_Event_Status`,
    p.`EV_STA_ChangedAt`
FROM
    `attributes`.`EV_STA_Event_Status_Fact` p
JOIN (
    -- the latest annex row of each posit up to the positing time
    SELECT
        `EV_STA_ID`,
        max(`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
        max_by(`Metadata_EV_STA`, `EV_STA_PositedAt`) AS `Metadata_EV_STA`,
        max_by(`EV_STA_Confidence`, `EV_STA_PositedAt`) AS `EV_STA_Confidence`
    FROM
        `attributes`.`EV_STA_Event_Status_Meta`
    WHERE
        `EV_STA_PositedAt` <= CAST(@positingTimepoint AS datetime)
    GROUP BY
        `EV_STA_ID`
) a
ON
    a.`EV_STA_ID` = p.`EV_STA_ID`
WHERE
    p.`EV_STA_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fEV_STA_Event_Status` AS
SELECT
    a.`Metadata_EV_STA`,
    p.`EV_STA_ID`,
    a.`EV_STA_PositedAt`,
    a.`EV_STA_Confidence`,
    p.`EV_STA_EV_ID`,
    p.`EV_STA_Event_Status`,
    p.`EV_STA_ChangedAt`
FROM
    `attributes`.`EV_STA_Event_Status_Fact` p
JOIN (
    -- the latest annex row of each posit up to the positing time
    SELECT
        `EV_STA_ID`,
        max(`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
        max_by(`Metadata_EV_STA`, `EV_STA_PositedAt`) AS `Metadata_EV_STA`,
        max_by(`EV_STA_Confidence`, `EV_STA_PositedAt`) AS `EV_STA_Confidence`
    FROM
        `attributes`.`EV_STA_Event_Status_Meta`
    WHERE
        `EV_STA_PositedAt` <= CAST(@positingTimepoint AS datetime)
    GROUP BY
        `EV_STA_ID`
) a
ON
    a.`EV_STA_ID` = p.`EV_STA_ID`
WHERE
    p.`EV_STA_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_UTL_Event_Utilization_Meta` AS
SELECT
    `Metadata_EV_UTL`,
    `EV_UTL_ID`,
    `EV_UTL_PositedAt`,
    `EV_UTL_Confidence`
FROM
    `attributes`.`EV_UTL_Event_Utilization_Meta`
WHERE
    `EV_UTL_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_UTL_Event_Utilization` AS
SELECT
    a.`Metadata_EV_UTL`,
    p.`EV_UTL_ID`,
    a.`EV_UTL_PositedAt`,
    a.`EV_UTL_Confidence`,
    p.`EV_UTL_EV_ID`,
    p.`EV_UTL_UTL_ID`
FROM
    `attributes`.`EV_UTL_Event_Utilization_Fact` p
JOIN (
    -- the latest annex row of each posit up to the positing time
    SELECT
        `EV_UTL_ID`,
        max(`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
        max_by(`Metadata_EV_UTL`, `EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
        max_by(`EV_UTL_Confidence`, `EV_UTL_PositedAt`) AS `EV_UTL_Confidence`
    FROM
        `attributes`.`EV_UTL_Event_Utilization_Meta`
    WHERE
        `EV_UTL_PositedAt` <= CAST(@positingTimepoint AS datetime)
    GROUP BY
        `EV_UTL_ID`
) a
ON
    a.`EV_UTL_ID` = p.`EV_UTL_ID`
;
CREATE OR REPLACE VIEW `attributes`.`rEV_LVL_Event_Level_Fact` AS
SELECT
    `EV_LVL_ID`,
    `EV_LVL_EV_ID`,
    `EV_LVL_PLV_ID`,
    `EV_LVL_ChangedAt`
FROM
    `attributes`.`EV_LVL_Event_Level_Fact`
WHERE
    `EV_LVL_ChangedAt` <= CAST(@changingTimepoint AS date)
;
CREATE OR REPLACE VIEW `attributes`.`fEV_LVL_Event_Level_Fact` AS
SELECT
    `EV_LVL_ID`,
    `EV_LVL_EV_ID`,
    `EV_LVL_PLV_ID`,
    `EV_LVL_ChangedAt`
FROM
    `attributes`.`EV_LVL_Event_Level_Fact`
WHERE
    `EV_LVL_ChangedAt` > CAST(@changingTimepoint AS date)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_LVL_Event_Level_Meta` AS
SELECT
    `Metadata_EV_LVL`,
    `EV_LVL_ID`,
    `EV_LVL_PositedAt`,
    `EV_LVL_Confidence`
FROM
    `attributes`.`EV_LVL_Event_Level_Meta`
WHERE
    `EV_LVL_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_LVL_Event_Level` AS
SELECT
    a.`Metadata_EV_LVL`,
    p.`EV_LVL_ID`,
    a.`EV_LVL_PositedAt`,
    a.`EV_LVL_Confidence`,
    p.`EV_LVL_EV_ID`,
    p.`EV_LVL_PLV_ID`,
    p.`EV_LVL_ChangedAt`
FROM
    `attributes`.`EV_LVL_Event_Level_Fact` p
JOIN (
    -- the latest annex row of each posit up to the positing time
    SELECT
        `EV_LVL_ID`,
        max(`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
        max_by(`Metadata_EV_LVL`, `EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
        max_by(`EV_LVL_Confidence`, `EV_LVL_PositedAt`) AS `EV_LVL_Confidence`
    FROM
        `attributes`.`EV_LVL_Event_Level_Meta`
    WHERE
        `EV_LVL_PositedAt` <= CAST(@positingTimepoint AS datetime)
    GROUP BY
        `EV_LVL_ID`
) a
ON
    a.`EV_LVL_ID` = p.`EV_LVL_ID`
WHERE
    p.`EV_LVL_ChangedAt` <= CAST(@changingTimepoint AS date)
;
CREATE OR REPLACE VIEW `attributes`.`fEV_LVL_Event_Level` AS
SELECT
    a.`Metadata_EV_LVL`,
    p.`EV_LVL_ID`,
    a.`EV_LVL_PositedAt`,
    a.`EV_LVL_Confidence`,
    p.`EV_LVL_EV_ID`,
    p.`EV_LVL_PLV_ID`,
    p.`EV_LVL_ChangedAt`
FROM
    `attributes`.`EV_LVL_Event_Level_Fact` p
JOIN (
    -- the latest annex row of each posit up to the positing time
    SELECT
        `EV_LVL_ID`,
        max(`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
        max_by(`Metadata_EV_LVL`, `EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
        max_by(`EV_LVL_Confidence`, `EV_LVL_PositedAt`) AS `EV_LVL_Confidence`
    FROM
        `attributes`.`EV_LVL_Event_Level_Meta`
    WHERE
        `EV_LVL_PositedAt` <= CAST(@positingTimepoint AS datetime)
    GROUP BY
        `EV_LVL_ID`
) a
ON
    a.`EV_LVL_ID` = p.`EV_LVL_ID`
WHERE
    p.`EV_LVL_ChangedAt` > CAST(@changingTimepoint AS date)
;
CREATE OR REPLACE VIEW `attributes`.`rST_NAM_Stage_Name_Fact` AS
SELECT
    `ST_NAM_ID`,
    `ST_NAM_ST_ID`,
    `ST_NAM_Stage_Name`,
    `ST_NAM_ChangedAt`
FROM
    `attributes`.`ST_NAM_Stage_Name_Fact`
WHERE
    `ST_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fST_NAM_Stage_Name_Fact` AS
SELECT
    `ST_NAM_ID`,
    `ST_NAM_ST_ID`,
    `ST_NAM_Stage_Name`,
    `ST_NAM_ChangedAt`
FROM
    `attributes`.`ST_NAM_Stage_Name_Fact`
WHERE
    `ST_NAM_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_NAM_Stage_Name_Meta` AS
SELECT
    `Metadata_ST_NAM`,
    `ST_NAM_ID`,
    `ST_NAM_PositedAt`,
    `ST_NAM_Confidence`
FROM
    `attributes`.`ST_NAM_Stage_Name_Meta`
WHERE
    `ST_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_NAM_Stage_Name` AS
SELECT
    a.`Metadata_ST_NAM`,
    p.`ST_NAM_ID`,
    a.`ST_NAM_PositedAt`,
    a.`ST_NAM_Confidence`,
    p.`ST_NAM_ST_ID`,
    p.`ST_NAM_Stage_Name`,
    p.`ST_NAM_ChangedAt`
FROM
    `attributes`.`ST_NAM_Stage_Name_Fact` p
JOIN (
    -- the latest annex row of each posit up to the positing time
    SELECT
        `ST_NAM_ID`,
        max(`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
        max_by(`Metadata_ST_NAM`, `ST_NAM_PositedAt`) AS `Metadata_ST_NAM`,
        max_by(`ST_NAM_Confidence`, `ST_NAM_PositedAt`) AS `ST_NAM_Confidence`
    FROM
        `attributes`.`ST_NAM_Stage_Name_Meta`
    WHERE
        `ST_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
    GROUP BY
        `ST_NAM_ID`
) a
ON
    a.`ST_NAM_ID` = p.`ST_NAM_ID`
WHERE
    p.`ST_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fST_NAM_Stage_Name` AS
SELECT
    a.`Metadata_ST_NAM`,
    p.`ST_NAM_ID`,
    a.`ST_NAM_PositedAt`,
    a.`ST_NAM_Confidence`,
    p.`ST_NAM_ST_ID`,
    p.`ST_NAM_Stage_Name`,
    p.`ST_NAM_ChangedAt`
FROM
    `attributes`.`ST_NAM_Stage_Name_Fact` p
JOIN (
    -- the latest annex row of each posit up to the positing time
    SELECT
        `ST_NAM_ID`,
        max(`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
        max_by(`Metadata_ST_NAM`, `ST_NAM_PositedAt`) AS `Metadata_ST_NAM`,
        max_by(`ST_NAM_Confidence`, `ST_NAM_PositedAt`) AS `ST_NAM_Confidence`
    FROM
        `attributes`.`ST_NAM_Stage_Name_Meta`
    WHERE
        `ST_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
    GROUP BY
        `ST_NAM_ID`
) a
ON
    a.`ST_NAM_ID` = p.`ST_NAM_ID`
WHERE
    p.`ST_NAM_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_LOC_Stage_Location_Meta` AS
SELECT
    `Metadata_ST_LOC`,
    `ST_LOC_ID`,
    `ST_LOC_PositedAt`,
    `ST_LOC_Confidence`
FROM
    `attributes`.`ST_LOC_Stage_Location_Meta`
WHERE
    `ST_LOC_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_LOC_Stage_Location` AS
SELECT
    a.`Metadata_ST_LOC`,
    p.`ST_LOC_ID`,
    a.`ST_LOC_PositedAt`,
    a.`ST_LOC_Confidence`,
    p.`ST_LOC_ST_ID`,
    p.`ST_LOC_Checksum`,
    p.`ST_LOC_Stage_Location`
FROM
    `attributes`.`ST_LOC_Stage_Location_Fact` p
JOIN (
    -- the latest annex row of each posit up to the positing time
    SELECT
        `ST_LOC_ID`,
        max(`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
        max_by(`Metadata_ST_LOC`, `ST_LOC_PositedAt`) AS `Metadata_ST_LOC`,
        max_by(`ST_LOC_Confidence`, `ST_LOC_PositedAt`) AS `ST_LOC_Confidence`
    FROM
        `attributes`.`ST_LOC_Stage_Location_Meta`
    WHERE
        `ST_LOC_PositedAt` <= CAST(@positingTimepoint AS datetime)
    GROUP BY
        `ST_LOC_ID`
) a
ON
    a.`ST_LOC_ID` = p.`ST_LOC_ID`
;
CREATE OR REPLACE VIEW `attributes`.`rST_AVG_Stage_Average_Fact` AS
SELECT
    `ST_AVG_ID`,
    `ST_AVG_ST_ID`,
    `ST_AVG_UTL_ID`,
    `ST_AVG_ChangedAt`
FROM
    `attributes`.`ST_AVG_Stage_Average_Fact`
WHERE
    `ST_AVG_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fST_AVG_Stage_Average_Fact` AS
SELECT
    `ST_AVG_ID`,
    `ST_AVG_ST_ID`,
    `ST_AVG_UTL_ID`,
    `ST_AVG_ChangedAt`
FROM
    `attributes`.`ST_AVG_Stage_Average_Fact`
WHERE
    `ST_AVG_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_AVG_Stage_Average_Meta` AS
SELECT
    `Metadata_ST_AVG`,
    `ST_AVG_ID`,
    `ST_AVG_PositedAt`,
    `ST_AVG_Confidence`
FROM
    `attributes`.`ST_AVG_Stage_Average_Meta`
WHERE
    `ST_AVG_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_AVG_Stage_Average` AS
SELECT
    a.`Metadata_ST_AVG`,
    p.`ST_AVG_ID`,
    a.`ST_AVG_PositedAt`,
    a.`ST_AVG_Confidence`,
    p.`ST_AVG_ST_ID`,
    p.`ST_AVG_UTL_ID`,
    p.`ST_AVG_ChangedAt`
FROM
    `attributes`.`ST_AVG_Stage_Average_Fact` p
JOIN (
    -- the latest annex row of each posit up to the positing time
    SELECT
        `ST_AVG_ID`,
        max(`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
        max_by(`Metadata_ST_AVG`, `ST_AVG_PositedAt`) AS `Metadata_ST_AVG`,
        max_by(`ST_AVG_Confidence`, `ST_AVG_PositedAt`) AS `ST_AVG_Confidence`
    FROM
        `attributes`.`ST_AVG_Stage_Average_Meta`
    WHERE
        `ST_AVG_PositedAt` <= CAST(@positingTimepoint AS datetime)
    GROUP BY
        `ST_AVG_ID`
) a
ON
    a.`ST_AVG_ID` = p.`ST_AVG_ID`
WHERE
    p.`ST_AVG_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fST_AVG_Stage_Average` AS
SELECT
    a.`Metadata_ST_AVG`,
    p.`ST_AVG_ID`,
    a.`ST_AVG_PositedAt`,
    a.`ST_AVG_Confidence`,
    p.`ST_AVG_ST_ID`,
    p.`ST_AVG_UTL_ID`,
    p.`ST_AVG_ChangedAt`
FROM
    `attributes`.`ST_AVG_Stage_Average_Fact` p
JOIN (
    -- the latest annex row of each posit up to the positing time
    SELECT
        `ST_AVG_ID`,
        max(`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
        max_by(`Metadata_ST_AVG`, `ST_AVG_PositedAt`) AS `Metadata_ST_AVG`,
        max_by(`ST_AVG_Confidence`, `ST_AVG_PositedAt`) AS `ST_AVG_Confidence`
    FROM
        `attributes`.`ST_AVG_Stage_Average_Meta`
    WHERE
        `ST_AVG_PositedAt` <= CAST(@positingTimepoint AS datetime)
    GROUP BY
        `ST_AVG_ID`
) a
ON
    a.`ST_AVG_ID` = p.`ST_AVG_ID`
WHERE
    p.`ST_AVG_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_MIN_Stage_Minimum_Meta` AS
SELECT
    `Metadata_ST_MIN`,
    `ST_MIN_ID`,
    `ST_MIN_PositedAt`,
    `ST_MIN_Confidence`
FROM
    `attributes`.`ST_MIN_Stage_Minimum_Meta`
WHERE
    `ST_MIN_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_MIN_Stage_Minimum` AS
SELECT
    a.`Metadata_ST_MIN`,
    p.`ST_MIN_ID`,
    a.`ST_MIN_PositedAt`,
    a.`ST_MIN_Confidence`,
    p.`ST_MIN_ST_ID`,
    p.`ST_MIN_UTL_ID`
FROM
    `attributes`.`ST_MIN_Stage_Minimum_Fact` p
JOIN (
    -- the latest annex row of each posit up to the positing time
    SELECT
        `ST_MIN_ID`,
        max(`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
        max_by(`Metadata_ST_MIN`, `ST_MIN_PositedAt`) AS `Metadata_ST_MIN`,
        max_by(`ST_MIN_Confidence`, `ST_MIN_PositedAt`) AS `ST_MIN_Confidence`
    FROM
        `attributes`.`ST_MIN_Stage_Minimum_Meta`
    WHERE
        `ST_MIN_PositedAt` <= CAST(@positingTimepoint AS datetime)
    GROUP BY
        `ST_MIN_ID`
) a
ON
    a.`ST_MIN_ID` = p.`ST_MIN_ID`
;
CREATE OR REPLACE VIEW `attributes`.`rAC_NAM_Actor_Name_Fact` AS
SELECT
    `AC_NAM_ID`,
    `AC_NAM_AC_ID`,
    `AC_NAM_Actor_Name`,
    `AC_NAM_ChangedAt`
FROM
    `attributes`.`AC_NAM_Actor_Name_Fact`
WHERE
    `AC_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fAC_NAM_Actor_Name_Fact` AS
SELECT
    `AC_NAM_ID`,
    `AC_NAM_AC_ID`,
    `AC_NAM_Actor_Name`,
    `AC_NAM_ChangedAt`
FROM
    `attributes`.`AC_NAM_Actor_Name_Fact`
WHERE
    `AC_NAM_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rAC_NAM_Actor_Name_Meta` AS
SELECT
    `Metadata_AC_NAM`,
    `AC_NAM_ID`,
    `AC_NAM_PositedAt`,
    `AC_NAM_Confidence`
FROM
    `attributes`.`AC_NAM_Actor_Name_Meta`
WHERE
    `AC_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rAC_NAM_Actor_Name` AS
SELECT
    a.`Metadata_AC_NAM`,
    p.`AC_NAM_ID`,
    a.`AC_NAM_PositedAt`,
    a.`AC_NAM_Confidence`,
    p.`AC_NAM_AC_ID`,
    p.`AC_NAM_Actor_Name`,
    p.`AC_NAM_ChangedAt`
FROM
    `attributes`.`AC_NAM_Actor_Name_Fact` p
JOIN (
    -- the latest annex row of each posit up to the positing time
    SELECT
        `AC_NAM_ID`,
        max(`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
        max_by(`Metadata_AC_NAM`, `AC_NAM_PositedAt`) AS `Metadata_AC_NAM`,
        max_by(`AC_NAM_Confidence`, `AC_NAM_PositedAt`) AS `AC_NAM_Confidence`
    FROM
        `attributes`.`AC_NAM_Actor_Name_Meta`
    WHERE
        `AC_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
    GROUP BY
        `AC_NAM_ID`
) a
ON
    a.`AC_NAM_ID` = p.`AC_NAM_ID`
WHERE
    p.`AC_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fAC_NAM_Actor_Name` AS
SELECT
    a.`Metadata_AC_NAM`,
    p.`AC_NAM_ID`,
    a.`AC_NAM_PositedAt`,
    a.`AC_NAM_Confidence`,
    p.`AC_NAM_AC_ID`,
    p.`AC_NAM_Actor_Name`,
    p.`AC_NAM_ChangedAt`
FROM
    `attributes`.`AC_NAM_Actor_Name_Fact` p
JOIN (
    -- the latest annex row of each posit up to the positing time
    SELECT
        `AC_NAM_ID`,
        max(`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
        max_by(`Metadata_AC_NAM`, `AC_NAM_PositedAt`) AS `Metadata_AC_NAM`,
        max_by(`AC_NAM_Confidence`, `AC_NAM_PositedAt`) AS `AC_NAM_Confidence`
    FROM
        `attributes`.`AC_NAM_Actor_Name_Meta`
    WHERE
        `AC_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
    GROUP BY
        `AC_NAM_ID`
) a
ON
    a.`AC_NAM_ID` = p.`AC_NAM_ID`
WHERE
    p.`AC_NAM_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rAC_GEN_Actor_Gender_Meta` AS
SELECT
    `Metadata_AC_GEN`,
    `AC_GEN_ID`,
    `AC_GEN_PositedAt`,
    `AC_GEN_Confidence`
FROM
    `attributes`.`AC_GEN_Actor_Gender_Meta`
WHERE
    `AC_GEN_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rAC_GEN_Actor_Gender` AS
SELECT
    a.`Metadata_AC_GEN`,
    p.`AC_GEN_ID`,
    a.`AC_GEN_PositedAt`,
    a.`AC_GEN_Confidence`,
    p.`AC_GEN_AC_ID`,
    p.`AC_GEN_GEN_ID`
FROM
    `attributes`.`AC_GEN_Actor_Gender_Fact` p
JOIN (
    -- the latest annex row of each posit up to the positing time
    SELECT
        `AC_GEN_ID`,
        max(`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
        max_by(`Metadata_AC_GEN`, `AC_GEN_PositedAt`) AS `Metadata_AC_GEN`,
        max_by(`AC_GEN_Confidence`, `AC_GEN_PositedAt`) AS `AC_GEN_Confidence`
    FROM
        `attributes`.`AC_GEN_Actor_Gender_Meta`
    WHERE
        `AC_GEN_PositedAt` <= CAST(@positingTimepoint AS datetime)
    GROUP BY
        `AC_GEN_ID`
) a
ON
    a.`AC_GEN_ID` = p.`AC_GEN_ID`
;
CREATE OR REPLACE VIEW `attributes`.`rAC_PLV_Actor_ProfessionalLevel_Fact` AS
SELECT
    `AC_PLV_ID`,
    `AC_PLV_AC_ID`,
    `AC_PLV_PLV_ID`,
    `AC_PLV_ChangedAt`
FROM
    `attributes`.`AC_PLV_Actor_ProfessionalLevel_Fact`
WHERE
    `AC_PLV_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fAC_PLV_Actor_ProfessionalLevel_Fact` AS
SELECT
    `AC_PLV_ID`,
    `AC_PLV_AC_ID`,
    `AC_PLV_PLV_ID`,
    `AC_PLV_ChangedAt`
FROM
    `attributes`.`AC_PLV_Actor_ProfessionalLevel_Fact`
WHERE
    `AC_PLV_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rAC_PLV_Actor_ProfessionalLevel_Meta` AS
SELECT
    `Metadata_AC_PLV`,
    `AC_PLV_ID`,
    `AC_PLV_PositedAt`,
    `AC_PLV_Confidence`
FROM
    `attributes`.`AC_PLV_Actor_ProfessionalLevel_Meta`
WHERE
    `AC_PLV_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rAC_PLV_Actor_ProfessionalLevel` AS
SELECT
    a.`Metadata_AC_PLV`,
    p.`AC_PLV_ID`,
    a.`AC_PLV_PositedAt`,
    a.`AC_PLV_Confidence`,
    p.`AC_PLV_AC_ID`,
    p.`AC_PLV_PLV_ID`,
    p.`AC_PLV_ChangedAt`
FROM
    `attributes`.`AC_PLV_Actor_ProfessionalLevel_Fact` p
JOIN (
    -- the latest annex row of each posit up to the positing time
    SELECT
        `AC_PLV_ID`,
        max(`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
        max_by(`Metadata_AC_PLV`, `AC_PLV_PositedAt`) AS `Metadata_AC_PLV`,
        max_by(`AC_PLV_Confidence`, `AC_PLV_PositedAt`) AS `AC_PLV_Confidence`
    FROM
        `attributes`.`AC_PLV_Actor_ProfessionalLevel_Meta`
    WHERE
        `AC_PLV_PositedAt` <= CAST(@positingTimepoint AS datetime)
    GROUP BY
        `AC_PLV_ID`
) a
ON
    a.`AC_PLV_ID` = p.`AC_PLV_ID`
WHERE
    p.`AC_PLV_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fAC_PLV_Actor_ProfessionalLevel` AS
SELECT
    a.`Metadata_AC_PLV`,
    p.`AC_PLV_ID`,
    a.`AC_PLV_PositedAt`,
    a.`AC_PLV_Confidence`,
    p.`AC_PLV_AC_ID`,
    p.`AC_PLV_PLV_ID`,
    p.`AC_PLV_ChangedAt`
FROM
    `attributes`.`AC_PLV_Actor_ProfessionalLevel_Fact` p
JOIN (
    -- the latest annex row of each posit up to the positing time
    SELECT
        `AC_PLV_ID`,
        max(`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
        max_by(`Metadata_AC_PLV`, `AC_PLV_PositedAt`) AS `Metadata_AC_PLV`,
        max_by(`AC_PLV_Confidence`, `AC_PLV_PositedAt`) AS `AC_PLV_Confidence`
    FROM
        `attributes`.`AC_PLV_Actor_ProfessionalLevel_Meta`
    WHERE
        `AC_PLV_PositedAt` <= CAST(@positingTimepoint AS datetime)
    GROUP BY
        `AC_PLV_ID`
) a
ON
    a.`AC_PLV_ID` = p.`AC_PLV_ID`
WHERE
    p.`AC_PLV_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rPR_NAM_Program_Name_Meta` AS
SELECT
    `Metadata_PR_NAM`,
    `PR_NAM_ID`,
    `PR_NAM_PositedAt`,
    `PR_NAM_Confidence`
FROM
    `attributes`.`PR_NAM_Program_Name_Meta`
WHERE
    `PR_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rPR_NAM_Program_Name` AS
SELECT
    a.`Metadata_PR_NAM`,
    p.`PR_NAM_ID`,
    a.`PR_NAM_PositedAt`,
    a.`PR_NAM_Confidence`,
    p.`PR_NAM_PR_ID`,
    p.`PR_NAM_Program_Name`
FROM
    `attributes`.`PR_NAM_Program_Name_Fact` p
JOIN (
    -- the latest annex row of each posit up to the positing time
    SELECT
        `PR_NAM_ID`,
        max(`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
        max_by(`Metadata_PR_NAM`, `PR_NAM_PositedAt`) AS `Metadata_PR_NAM`,
        max_by(`PR_NAM_Confidence`, `PR_NAM_PositedAt`) AS `PR_NAM_Confidence`
    FROM
        `attributes`.`PR_NAM_Program_Name_Meta`
    WHERE
        `PR_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
    GROUP BY
        `PR_NAM_ID`
) a
ON
    a.`PR_NAM_ID` = p.`PR_NAM_ID`
;
CREATE OR REPLACE VIEW `attributes`.`rPR_LEN_Program_Length_Fact` AS
SELECT
    `PR_LEN_ID`,
    `PR_LEN_PR_ID`,
    `PR_LEN_Program_Length`,
    `PR_LEN_ChangedAt`
FROM
    `attributes`.`PR_LEN_Program_Length_Fact`
WHERE
    `PR_LEN_ChangedAt` <= CAST(@changingTimepoint AS date)
;
CREATE OR REPLACE VIEW `attributes`.`fPR_LEN_Program_Length_Fact` AS
SELECT
    `PR_LEN_ID`,
    `PR_LEN_PR_ID`,
    `PR_LEN_Program_Length`,
    `PR_LEN_ChangedAt`
FROM
    `attributes`.`PR_LEN_Program_Length_Fact`
WHERE
    `PR_LEN_ChangedAt` > CAST(@changingTimepoint AS date)
;
CREATE OR REPLACE VIEW `attributes`.`rPR_LEN_Program_Length_Meta` AS
SELECT
    `Metadata_PR_LEN`,
    `PR_LEN_ID`,
    `PR_LEN_PositedAt`,
    `PR_LEN_Confidence`
FROM
    `attributes`.`PR_LEN_Program_Length_Meta`
WHERE
    `PR_LEN_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rPR_LEN_Program_Length` AS
SELECT
    a.`Metadata_PR_LEN`,
    p.`PR_LEN_ID`,
    a.`PR_LEN_PositedAt`,
    a.`PR_LEN_Confidence`,
    p.`PR_LEN_PR_ID`,
    p.`PR_LEN_Program_Length`,
    p.`PR_LEN_ChangedAt`
FROM
    `attributes`.`PR_LEN_Program_Length_Fact` p
JOIN (
    -- the latest annex row of each posit up to the positing time
    SELECT
        `PR_LEN_ID`,
        max(`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
        max_by(`Metadata_PR_LEN`, `PR_LEN_PositedAt`) AS `Metadata_PR_LEN`,
        max_by(`PR_LEN_Confidence`, `PR_LEN_PositedAt`) AS `PR_LEN_Confidence`
    FROM
        `attributes`.`PR_LEN_Program_Length_Meta`
    WHERE
        `PR_LEN_PositedAt` <= CAST(@positingTimepoint AS datetime)
    GROUP BY
        `PR_LEN_ID`
) a
ON
    a.`PR_LEN_ID` = p.`PR_LEN_ID`
WHERE
    p.`PR_LEN_ChangedAt` <= CAST(@changingTimepoint AS date)
;
CREATE OR REPLACE VIEW `attributes`.`fPR_LEN_Program_Length` AS
SELECT
    a.`Metadata_PR_LEN`,
    p.`PR_LEN_ID`,
    a.`PR_LEN_PositedAt`,
    a.`PR_LEN_Confidence`,
    p.`PR_LEN_PR_ID`,
    p.`PR_LEN_Program_Length`,
    p.`PR_LEN_ChangedAt`
FROM
    `attributes`.`PR_LEN_Program_Length_Fact` p
JOIN (
    -- the latest annex row of each posit up to the positing time
    SELECT
        `PR_LEN_ID`,
        max(`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
        max_by(`Metadata_PR_LEN`, `PR_LEN_PositedAt`) AS `Metadata_PR_LEN`,
        max_by(`PR_LEN_Confidence`, `PR_LEN_PositedAt`) AS `PR_LEN_Confidence`
    FROM
        `attributes`.`PR_LEN_Program_Length_Meta`
    WHERE
        `PR_LEN_PositedAt` <= CAST(@positingTimepoint AS datetime)
    GROUP BY
        `PR_LEN_ID`
) a
ON
    a.`PR_LEN_ID` = p.`PR_LEN_ID`
WHERE
    p.`PR_LEN_ChangedAt` > CAST(@changingTimepoint AS date)
;
