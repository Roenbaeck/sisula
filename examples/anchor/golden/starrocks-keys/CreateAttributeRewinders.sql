-- ATTRIBUTE REWINDERS ------------------------------------------------------------------------------------------------
--
-- A rewinder, r<attribute>, shows a historized attribute as it was at @changingTimepoint: every row that had come into
-- effect by then, without picking a version (the point-in-time perspective picks the latest of them). It is a view that
-- reads the time from the session that queries it, since StarRocks has no function that returns a table:
--
--   SET @changingTimepoint = '2024-06-01 00:00:00';
--   SELECT * FROM rAC_NAM_Actor_Name;
--
CREATE OR REPLACE VIEW `public`.`rST_NAM_Stage_Name` AS
SELECT
    `Metadata_ST_NAM`,
    `ST_NAM_ST_ID`,
    `ST_NAM_Stage_Name`,
    `ST_NAM_ChangedAt`
FROM
    `public`.`ST_NAM_Stage_Name`
WHERE
    `ST_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `public`.`rST_AVG_Stage_Average` AS
SELECT
    `Metadata_ST_AVG`,
    `ST_AVG_ST_ID`,
    `ST_AVG_UTL_ID`,
    `ST_AVG_ChangedAt`
FROM
    `public`.`ST_AVG_Stage_Average`
WHERE
    `ST_AVG_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `public`.`rAC_NAM_Actor_Name` AS
SELECT
    `Metadata_AC_NAM`,
    `AC_NAM_AC_ID`,
    `AC_NAM_Actor_Name`,
    `AC_NAM_ChangedAt`
FROM
    `public`.`AC_NAM_Actor_Name`
WHERE
    `AC_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `public`.`rAC_PLV_Actor_ProfessionalLevel` AS
SELECT
    `Metadata_AC_PLV`,
    `AC_PLV_AC_ID`,
    `AC_PLV_PLV_ID`,
    `AC_PLV_ChangedAt`
FROM
    `public`.`AC_PLV_Actor_ProfessionalLevel`
WHERE
    `AC_PLV_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `public`.`rPR_LEN_Program_Length` AS
SELECT
    `Metadata_PR_LEN`,
    `PR_LEN_PR_ID`,
    `PR_LEN_Program_Length`,
    `PR_LEN_ChangedAt`
FROM
    `public`.`PR_LEN_Program_Length`
WHERE
    `PR_LEN_ChangedAt` <= CAST(@changingTimepoint AS date)
;
