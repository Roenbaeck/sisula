-- The spike of Anchor's PLAN.md (2.4, step 1): what the StarRocks generator depends on, seen on a server.
--
-- Run golden/starrocks-base/_full.sql first, then this, with the MySQL client, and read what comes back:
--
--   mysql -h 127.0.0.1 -P 9030 -u root --table < golden/starrocks-base/_full.sql
--   mysql -h 127.0.0.1 -P 9030 -u root --table -vvv < starrocks-tests/spike.sql
--
-- Each check says what to look for. A plan shows a table that it reads as an OlapScanNode with the table's name, and a
-- join as "join op: ... (COLOCATE)", "(BROADCAST)", "(BUCKET_SHUFFLE)" or "(PARTITIONED)". Colocation and a bucket shuffle
-- need at least two backends; pruning shows on one.
--
-- Then deploy the other models as well, each on an empty server: golden/starrocks-national/_full.sql has names with
-- national letters (in tables, columns and colocation groups), golden/starrocks-distinct/_full.sql capsules that are
-- different databases, whose tables are colocated across them by a group of the same name. Every view has to run.
--
-- First run on 2026-12-04, StarRocks 4.1.8, one frontend and two backends on one host: every check as said below, after
-- the perspectives were changed to max_by() (the max() form joined back kept a knotted historized attribute in every
-- plan) and the checks of unique keys to windows (the optimizer removed a GROUP BY of a declared unique key).

USE `public`;
SET enable_rbo_table_prune = true;
SET enable_cbo_table_prune = true;

-- ---- rows -----------------------------------------------------------------------------------------------------------
-- 5000 actors, each with three versions of a name, a gender, and two versions of a professional level; 500 programs, and
-- a part for each actor in two programs
INSERT INTO `GEN_Gender` (`GEN_ID`, `Metadata_GEN`, `GEN_Gender`) VALUES (1, 0, 'Female'), (2, 0, 'Male');
INSERT INTO `PLV_ProfessionalLevel` (`PLV_ID`, `Metadata_PLV`, `PLV_ProfessionalLevel`) VALUES (1, 0, 'Amateur'), (2, 0, 'Professional');
INSERT INTO `RAT_Rating` (`RAT_ID`, `Metadata_RAT`, `RAT_Rating`) VALUES (1, 0, 'Good'), (2, 0, 'Bad');
INSERT INTO `AC_Actor` (`AC_ID`, `Metadata_AC`)
SELECT generate_series, 0 FROM TABLE(generate_series(1, 5000));
INSERT INTO `AC_NAM_Actor_Name` (`AC_NAM_AC_ID`, `AC_NAM_ChangedAt`, `Metadata_AC_NAM`, `AC_NAM_Actor_Name`)
SELECT a.generate_series, years_add('2020-01-01 00:00:00', v.generate_series), 0, concat('Actor ', a.generate_series, ', version ', v.generate_series)
FROM TABLE(generate_series(1, 5000)) a CROSS JOIN TABLE(generate_series(0, 2)) v;
INSERT INTO `AC_GEN_Actor_Gender` (`AC_GEN_AC_ID`, `Metadata_AC_GEN`, `AC_GEN_GEN_ID`)
SELECT generate_series, 0, 1 + generate_series % 2 FROM TABLE(generate_series(1, 5000));
INSERT INTO `AC_PLV_Actor_ProfessionalLevel` (`AC_PLV_AC_ID`, `AC_PLV_ChangedAt`, `Metadata_AC_PLV`, `AC_PLV_PLV_ID`)
SELECT a.generate_series, years_add('2021-01-01 00:00:00', v.generate_series), 0, 1 + v.generate_series
FROM TABLE(generate_series(1, 5000)) a CROSS JOIN TABLE(generate_series(0, 1)) v;
INSERT INTO `PR_Program` (`PR_ID`, `Metadata_PR`)
SELECT generate_series, 0 FROM TABLE(generate_series(1, 500));
INSERT INTO `PR_NAM_Program_Name` (`PR_NAM_PR_ID`, `Metadata_PR_NAM`, `PR_NAM_Program_Name`)
SELECT generate_series, 0, concat('Program ', generate_series) FROM TABLE(generate_series(1, 500));
INSERT INTO `AC_part_PR_in_RAT_got` (`AC_ID_part`, `PR_ID_in`, `AC_part_PR_in_RAT_got_ChangedAt`, `RAT_ID_got`, `Metadata_AC_part_PR_in_RAT_got`)
SELECT a.generate_series, 1 + (a.generate_series + p.generate_series) % 500, '2022-01-01 00:00:00', 1 + a.generate_series % 2, 0
FROM TABLE(generate_series(1, 5000)) a CROSS JOIN TABLE(generate_series(0, 1)) p;
-- (with two backends on one host, ANALYZE says that column_statistics is not found: StarRocks makes its statistics
-- tables with a replica on each backend, up to three, and two replicas cannot be on one host. Pruning and colocation do
-- not depend on statistics; the choice between a broadcast and a shuffle does.)
ANALYZE FULL TABLE `AC_Actor`;
ANALYZE FULL TABLE `AC_NAM_Actor_Name`;
ANALYZE FULL TABLE `AC_part_PR_in_RAT_got`;

-- ---- 1. table pruning -----------------------------------------------------------------------------------------------
-- 1a. A historized attribute: the plan reads AC_Actor and AC_NAM_Actor_Name (once), and none of AC_GEN_Actor_Gender,
--     GEN_Gender, AC_PLV_Actor_ProfessionalLevel and PLV_ProfessionalLevel.
EXPLAIN SELECT `AC_ID`, `AC_NAM_Actor_Name` FROM `lAC_Actor`;
-- 1b. A static and knotted attribute: AC_Actor, AC_GEN_Actor_Gender and GEN_Gender only (needs enable_cbo_table_prune).
EXPLAIN SELECT `AC_ID`, `AC_GEN_GEN_Gender` FROM `lAC_Actor`;
-- 1c. The anchor alone: AC_Actor only.
EXPLAIN SELECT count(*) FROM `lAC_Actor`;
-- 1d. The now perspective, as 1a.
EXPLAIN SELECT `AC_ID`, `AC_NAM_Actor_Name` FROM `nAC_Actor`;
-- 1e. A historized and knotted attribute: AC_Actor, AC_PLV_Actor_ProfessionalLevel and PLV_ProfessionalLevel only.
EXPLAIN SELECT `AC_ID`, `AC_PLV_PLV_ProfessionalLevel` FROM `lAC_Actor`;
-- 1f. Its identity alone: AC_Actor and AC_PLV_Actor_ProfessionalLevel; the knot is left out inside the GROUP BY.
EXPLAIN SELECT `AC_ID`, `AC_PLV_PLV_ID` FROM `lAC_Actor`;
-- 1g. For comparison, the latest version picked by a window, as Vertica's templates pick it: the join of the
--     professional level is not left out, although no column of it is asked for.
CREATE OR REPLACE VIEW `spike_window` AS
SELECT AC.`AC_ID`, NAM.`AC_NAM_Actor_Name`, PLV.`AC_PLV_PLV_ID`
FROM `AC_Actor` AC
LEFT JOIN (
    SELECT * FROM (
        SELECT h.*, row_number() OVER (PARTITION BY h.`AC_NAM_AC_ID` ORDER BY h.`AC_NAM_ChangedAt` DESC) AS `rn`
        FROM `AC_NAM_Actor_Name` h
    ) w WHERE w.`rn` = 1
) NAM ON NAM.`AC_NAM_AC_ID` = AC.`AC_ID`
LEFT JOIN (
    SELECT * FROM (
        SELECT h.*, row_number() OVER (PARTITION BY h.`AC_PLV_AC_ID` ORDER BY h.`AC_PLV_ChangedAt` DESC) AS `rn`
        FROM `AC_PLV_Actor_ProfessionalLevel` h
    ) w WHERE w.`rn` = 1
) PLV ON PLV.`AC_PLV_AC_ID` = AC.`AC_ID`;
EXPLAIN SELECT `AC_ID`, `AC_NAM_Actor_Name` FROM `spike_window`;
-- 1h. Both give the same rows (the latest name and level of each actor): the counts are 5000.
SELECT count(*) FROM `lAC_Actor` l JOIN `spike_window` w ON w.`AC_ID` = l.`AC_ID` AND w.`AC_NAM_Actor_Name` = l.`AC_NAM_Actor_Name` AND w.`AC_PLV_PLV_ID` = l.`AC_PLV_PLV_ID`;
SELECT count(*) FROM `lAC_Actor` WHERE `AC_NAM_Actor_Name` LIKE '%version 2' AND `AC_PLV_PLV_ProfessionalLevel` = 'Professional';

-- ---- 2. distribution ------------------------------------------------------------------------------------------------
-- (each query uses a column of the anchor: the join of a table that only its foreign key refers to is left out)
-- 2a. The groups: one for each anchor and the nexus, each Stable, with its tables.
SHOW PROC '/colocation_group';
-- 2b. An attribute is joined where it is: "(COLOCATE)".
EXPLAIN SELECT a.`Metadata_AC`, n.`AC_NAM_Actor_Name` FROM `AC_Actor` a JOIN `AC_NAM_Actor_Name` n ON n.`AC_NAM_AC_ID` = a.`AC_ID`;
-- 2c. A knot is sent whole: "(BROADCAST)".
EXPLAIN SELECT g.`AC_GEN_AC_ID`, k.`GEN_Gender` FROM `AC_GEN_Actor_Gender` g JOIN `GEN_Gender` k ON k.`GEN_ID` = g.`AC_GEN_GEN_ID`;
-- 2d. A tie on its first role (the actor), which places it: "(COLOCATE)".
EXPLAIN SELECT a.`Metadata_AC`, t.`PR_ID_in` FROM `AC_Actor` a JOIN `AC_part_PR_in_RAT_got` t ON t.`AC_ID_part` = a.`AC_ID`;
-- 2e. The same tie on its second role (the program): not colocated; "(BROADCAST)" of the 500 programs, as the optimizer
--     chose, or "(BUCKET_SHUFFLE)", where only the tie's rows move.
EXPLAIN SELECT p.`Metadata_PR`, t.`AC_ID_part` FROM `PR_Program` p JOIN `AC_part_PR_in_RAT_got` t ON t.`PR_ID_in` = p.`PR_ID`;

-- ---- 3. a Primary Key table replaces a row with the same key --------------------------------------------------------
-- 3a. One row, with the new name, not two and no error.
INSERT INTO `PR_NAM_Program_Name` (`PR_NAM_PR_ID`, `Metadata_PR_NAM`, `PR_NAM_Program_Name`) VALUES (1, 1, 'Program 1, renamed');
SELECT * FROM `PR_NAM_Program_Name` WHERE `PR_NAM_PR_ID` = 1;

-- ---- 4. what the templates assume ------------------------------------------------------------------------------------
-- 4a. now: utc_timestamp() is UTC, now() is the session's time zone.
SELECT utc_timestamp(), now(), @@time_zone;
-- 4b. The integrity checks run, and find nothing (one row of each kind is added in 4c).
SELECT * FROM `IntegrityViolations`;
-- 4c. An orphan and a value stored twice in a knot are found, since neither key is enforced: two rows.
INSERT INTO `AC_NAM_Actor_Name` (`AC_NAM_AC_ID`, `AC_NAM_ChangedAt`, `Metadata_AC_NAM`, `AC_NAM_Actor_Name`) VALUES (99999, '2020-01-01 00:00:00', 0, 'Nobody');
INSERT INTO `GEN_Gender` (`GEN_ID`, `Metadata_GEN`, `GEN_Gender`) VALUES (3, 0, 'Female');
SELECT * FROM `IntegrityViolations`;
-- 4d. Why the check of the knot counts with a window: a GROUP BY of the declared unique key is EMPTYSET in the plan.
EXPLAIN SELECT `GEN_Gender`, count(*) FROM `GEN_Gender` GROUP BY `GEN_Gender` HAVING count(*) > 1;
-- 4e. A view reads a user variable when it is queried, from the session that queries it: 2. So a point-in-time
--     perspective could be a view that reads @changingTimepoint.
SET @spike = 1;
CREATE OR REPLACE VIEW `spike_variable` AS SELECT @spike AS `seen`;
SET @spike = 2;
SELECT * FROM `spike_variable`;

-- ---- clean up -------------------------------------------------------------------------------------------------------
DROP VIEW IF EXISTS `spike_window`;
DROP VIEW IF EXISTS `spike_variable`;
