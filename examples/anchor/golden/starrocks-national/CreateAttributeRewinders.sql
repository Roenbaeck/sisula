-- ATTRIBUTE REWINDERS ------------------------------------------------------------------------------------------------
--
-- A rewinder, r<attribute>, shows a historized attribute as it was at @changingTimepoint: every row that had come into
-- effect by then, without picking a version (the point-in-time perspective picks the latest of them). It is a view that
-- reads the time from the session that queries it, since StarRocks has no function that returns a table:
--
--   SET @changingTimepoint = '2024-06-01 00:00:00';
--   SELECT * FROM rAC_NAM_Actor_Name;
--
CREATE OR REPLACE VIEW `attributes`.`rEV_STA_Händelse_Status` AS
SELECT
    `Metadata_EV_STA`,
    `EV_STA_EV_ID`,
    `EV_STA_Händelse_Status`,
    `EV_STA_ChangedAt`
FROM
    `attributes`.`EV_STA_Händelse_Status`
WHERE
    `EV_STA_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_LVL_Händelse_Level` AS
SELECT
    `Metadata_EV_LVL`,
    `EV_LVL_EV_ID`,
    `EV_LVL_PLV_ID`,
    `EV_LVL_ChangedAt`
FROM
    `attributes`.`EV_LVL_Händelse_Level`
WHERE
    `EV_LVL_ChangedAt` <= CAST(@changingTimepoint AS date)
;
CREATE OR REPLACE VIEW `attributes`.`rST_NAM_Scen_Namn` AS
SELECT
    `Metadata_ST_NAM`,
    `ST_NAM_ST_ID`,
    `ST_NAM_Scen_Namn`,
    `ST_NAM_ChangedAt`
FROM
    `attributes`.`ST_NAM_Scen_Namn`
WHERE
    `ST_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_AVG_Scen_Medel` AS
SELECT
    `Metadata_ST_AVG`,
    `ST_AVG_ST_ID`,
    `ST_AVG_UTL_ID`,
    `ST_AVG_ChangedAt`
FROM
    `attributes`.`ST_AVG_Scen_Medel`
WHERE
    `ST_AVG_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rAC_NAM_Skådespelare_Namn` AS
SELECT
    `Metadata_AC_NAM`,
    `AC_NAM_AC_ID`,
    `AC_NAM_Skådespelare_Namn`,
    `AC_NAM_ChangedAt`
FROM
    `attributes`.`AC_NAM_Skådespelare_Namn`
WHERE
    `AC_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rAC_PLV_Skådespelare_Yrkesnivå` AS
SELECT
    `Metadata_AC_PLV`,
    `AC_PLV_AC_ID`,
    `AC_PLV_PLV_ID`,
    `AC_PLV_ChangedAt`
FROM
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå`
WHERE
    `AC_PLV_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rPR_LEN_Föreställning_Längd` AS
SELECT
    `Metadata_PR_LEN`,
    `PR_LEN_PR_ID`,
    `PR_LEN_Föreställning_Längd`,
    `PR_LEN_ChangedAt`
FROM
    `attributes`.`PR_LEN_Föreställning_Längd`
WHERE
    `PR_LEN_ChangedAt` <= CAST(@changingTimepoint AS date)
;
