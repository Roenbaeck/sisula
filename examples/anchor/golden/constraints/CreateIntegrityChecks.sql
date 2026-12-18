-- INTEGRITY CHECKS ---------------------------------------------------------------------------------------------------
--
-- Snowflake does not enforce primary, unique or foreign keys, and every key here is declared RELY, which tells the
-- optimizer to trust it. A violation is therefore not an error, but wrong results. Every table has a view,
-- ic_<table>, that returns the rows that break what the table declares:
--
--   duplicate primary key, duplicate unique key   the same key more than once
--   no row in <table> for <column>                a reference to a row that does not exist
--   restatement                                   in an attribute or a tie that may not store them, a value
--                                                 that is the same as the one before it in changing time
--
-- A view that returns nothing has nothing wrong. IntegrityViolations is all of them together; it reads every table.
-- It also has the checks of the natural keys, ic_key_<anchor or nexus>_<route>, which are made with the keys: a key
-- that more than one identity has (duplicate natural key), and an identity with more than one key (more than one
-- natural key).
--
--   Construct     the table
--   Violation     what is wrong
--   ViolationKey  the key of the rows, as an object of column and value
--   Occurrences   how many rows
--
-- The orphan checks join to the table that is referred to and look for the rows without a match. They use a
-- column of the referred table in the WHERE clause, so a RELY foreign key cannot make the optimizer drop the join.
--
-- LE_Lecturer integrity ------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public."ic_LE_Lecturer" (
    Construct,
    Violation,
    ViolationKey,
    Occurrences
)
COPY GRANTS
AS
SELECT
    'LE_Lecturer',
    'duplicate primary key',
    OBJECT_CONSTRUCT('LE_ID', "LE_ID"),
    COUNT(*)
FROM
    public."LE_Lecturer"
GROUP BY
    "LE_ID"
HAVING
    COUNT(*) > 1;
-- RO_Room integrity ------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public."ic_RO_Room" (
    Construct,
    Violation,
    ViolationKey,
    Occurrences
)
COPY GRANTS
AS
SELECT
    'RO_Room',
    'duplicate primary key',
    OBJECT_CONSTRUCT('RO_ID', "RO_ID"),
    COUNT(*)
FROM
    public."RO_Room"
GROUP BY
    "RO_ID"
HAVING
    COUNT(*) > 1;
-- TS_TimeSlot integrity ------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public."ic_TS_TimeSlot" (
    Construct,
    Violation,
    ViolationKey,
    Occurrences
)
COPY GRANTS
AS
SELECT
    'TS_TimeSlot',
    'duplicate primary key',
    OBJECT_CONSTRUCT('TS_ID', "TS_ID"),
    COUNT(*)
FROM
    public."TS_TimeSlot"
GROUP BY
    "TS_ID"
HAVING
    COUNT(*) > 1;
-- LC_Lecture integrity -------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public."ic_LC_Lecture" (
    Construct,
    Violation,
    ViolationKey,
    Occurrences
)
COPY GRANTS
AS
SELECT
    'LC_Lecture',
    'duplicate primary key',
    OBJECT_CONSTRUCT('LC_ID', "LC_ID"),
    COUNT(*)
FROM
    public."LC_Lecture"
GROUP BY
    "LC_ID"
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'LC_Lecture',
    'no row in LE_Lecturer for LE_ID_givenBy',
    OBJECT_CONSTRUCT('LE_ID_givenBy', c."LE_ID_givenBy"),
    COUNT(*)
FROM
    public."LC_Lecture" c
LEFT JOIN
    public."LE_Lecturer" p
ON
    p."LE_ID" = c."LE_ID_givenBy"
WHERE
    p."LE_ID" IS NULL
GROUP BY
    c."LE_ID_givenBy"
UNION ALL
SELECT
    'LC_Lecture',
    'no row in RO_Room for RO_ID_heldIn',
    OBJECT_CONSTRUCT('RO_ID_heldIn', c."RO_ID_heldIn"),
    COUNT(*)
FROM
    public."LC_Lecture" c
LEFT JOIN
    public."RO_Room" p
ON
    p."RO_ID" = c."RO_ID_heldIn"
WHERE
    p."RO_ID" IS NULL
GROUP BY
    c."RO_ID_heldIn"
;
-- LC_NOT_Lecture_Note integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public."ic_LC_NOT_Lecture_Note" (
    Construct,
    Violation,
    ViolationKey,
    Occurrences
)
COPY GRANTS
AS
SELECT
    'LC_NOT_Lecture_Note',
    'duplicate primary key',
    OBJECT_CONSTRUCT(
        'LC_NOT_LC_ID', "LC_NOT_LC_ID"
    ),
    COUNT(*)
FROM
    public."LC_NOT_Lecture_Note"
GROUP BY
    "LC_NOT_LC_ID"
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'LC_NOT_Lecture_Note',
    'no row in LC_Lecture for LC_NOT_LC_ID',
    OBJECT_CONSTRUCT('LC_NOT_LC_ID', c."LC_NOT_LC_ID"),
    COUNT(*)
FROM
    public."LC_NOT_Lecture_Note" c
LEFT JOIN
    public."LC_Lecture" p
ON
    p."LC_ID" = c."LC_NOT_LC_ID"
WHERE
    p."LC_ID" IS NULL
GROUP BY
    c."LC_NOT_LC_ID"
;
-- LE_NAM_Lecturer_Name integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public."ic_LE_NAM_Lecturer_Name" (
    Construct,
    Violation,
    ViolationKey,
    Occurrences
)
COPY GRANTS
AS
SELECT
    'LE_NAM_Lecturer_Name',
    'duplicate primary key',
    OBJECT_CONSTRUCT(
        'LE_NAM_LE_ID', "LE_NAM_LE_ID"
    ),
    COUNT(*)
FROM
    public."LE_NAM_Lecturer_Name"
GROUP BY
    "LE_NAM_LE_ID"
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'LE_NAM_Lecturer_Name',
    'no row in LE_Lecturer for LE_NAM_LE_ID',
    OBJECT_CONSTRUCT('LE_NAM_LE_ID', c."LE_NAM_LE_ID"),
    COUNT(*)
FROM
    public."LE_NAM_Lecturer_Name" c
LEFT JOIN
    public."LE_Lecturer" p
ON
    p."LE_ID" = c."LE_NAM_LE_ID"
WHERE
    p."LE_ID" IS NULL
GROUP BY
    c."LE_NAM_LE_ID"
;
-- LE_TIT_Lecturer_Title integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public."ic_LE_TIT_Lecturer_Title" (
    Construct,
    Violation,
    ViolationKey,
    Occurrences
)
COPY GRANTS
AS
SELECT
    'LE_TIT_Lecturer_Title',
    'duplicate primary key',
    OBJECT_CONSTRUCT(
        'LE_TIT_LE_ID', "LE_TIT_LE_ID",
        'LE_TIT_ChangedAt', "LE_TIT_ChangedAt"
    ),
    COUNT(*)
FROM
    public."LE_TIT_Lecturer_Title"
GROUP BY
    "LE_TIT_LE_ID",
    "LE_TIT_ChangedAt"
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'LE_TIT_Lecturer_Title',
    'no row in LE_Lecturer for LE_TIT_LE_ID',
    OBJECT_CONSTRUCT('LE_TIT_LE_ID', c."LE_TIT_LE_ID"),
    COUNT(*)
FROM
    public."LE_TIT_Lecturer_Title" c
LEFT JOIN
    public."LE_Lecturer" p
ON
    p."LE_ID" = c."LE_TIT_LE_ID"
WHERE
    p."LE_ID" IS NULL
GROUP BY
    c."LE_TIT_LE_ID"
;
-- RO_NAM_Room_Name integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public."ic_RO_NAM_Room_Name" (
    Construct,
    Violation,
    ViolationKey,
    Occurrences
)
COPY GRANTS
AS
SELECT
    'RO_NAM_Room_Name',
    'duplicate primary key',
    OBJECT_CONSTRUCT(
        'RO_NAM_RO_ID', "RO_NAM_RO_ID"
    ),
    COUNT(*)
FROM
    public."RO_NAM_Room_Name"
GROUP BY
    "RO_NAM_RO_ID"
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'RO_NAM_Room_Name',
    'no row in RO_Room for RO_NAM_RO_ID',
    OBJECT_CONSTRUCT('RO_NAM_RO_ID', c."RO_NAM_RO_ID"),
    COUNT(*)
FROM
    public."RO_NAM_Room_Name" c
LEFT JOIN
    public."RO_Room" p
ON
    p."RO_ID" = c."RO_NAM_RO_ID"
WHERE
    p."RO_ID" IS NULL
GROUP BY
    c."RO_NAM_RO_ID"
;
-- TS_NAM_TimeSlot_Name integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public."ic_TS_NAM_TimeSlot_Name" (
    Construct,
    Violation,
    ViolationKey,
    Occurrences
)
COPY GRANTS
AS
SELECT
    'TS_NAM_TimeSlot_Name',
    'duplicate primary key',
    OBJECT_CONSTRUCT(
        'TS_NAM_TS_ID', "TS_NAM_TS_ID"
    ),
    COUNT(*)
FROM
    public."TS_NAM_TimeSlot_Name"
GROUP BY
    "TS_NAM_TS_ID"
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'TS_NAM_TimeSlot_Name',
    'no row in TS_TimeSlot for TS_NAM_TS_ID',
    OBJECT_CONSTRUCT('TS_NAM_TS_ID', c."TS_NAM_TS_ID"),
    COUNT(*)
FROM
    public."TS_NAM_TimeSlot_Name" c
LEFT JOIN
    public."TS_TimeSlot" p
ON
    p."TS_ID" = c."TS_NAM_TS_ID"
WHERE
    p."TS_ID" IS NULL
GROUP BY
    c."TS_NAM_TS_ID"
;
-- LE_teaches_RO_in_TS_at integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public."ic_LE_teaches_RO_in_TS_at" (
    Construct,
    Violation,
    ViolationKey,
    Occurrences
)
COPY GRANTS
AS
SELECT
    'LE_teaches_RO_in_TS_at',
    'duplicate primary key',
    OBJECT_CONSTRUCT(
        'RO_ID_in', "RO_ID_in",
        'TS_ID_at', "TS_ID_at",
        'LE_teaches_RO_in_TS_at_ChangedAt', "LE_teaches_RO_in_TS_at_ChangedAt"
    ),
    COUNT(*)
FROM
    public."LE_teaches_RO_in_TS_at"
GROUP BY
    "RO_ID_in",
    "TS_ID_at",
    "LE_teaches_RO_in_TS_at_ChangedAt"
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'LE_teaches_RO_in_TS_at',
    'no row in LE_Lecturer for LE_ID_teaches',
    OBJECT_CONSTRUCT('LE_ID_teaches', c."LE_ID_teaches"),
    COUNT(*)
FROM
    public."LE_teaches_RO_in_TS_at" c
LEFT JOIN
    public."LE_Lecturer" p
ON
    p."LE_ID" = c."LE_ID_teaches"
WHERE
    p."LE_ID" IS NULL
GROUP BY
    c."LE_ID_teaches"
UNION ALL
SELECT
    'LE_teaches_RO_in_TS_at',
    'no row in RO_Room for RO_ID_in',
    OBJECT_CONSTRUCT('RO_ID_in', c."RO_ID_in"),
    COUNT(*)
FROM
    public."LE_teaches_RO_in_TS_at" c
LEFT JOIN
    public."RO_Room" p
ON
    p."RO_ID" = c."RO_ID_in"
WHERE
    p."RO_ID" IS NULL
GROUP BY
    c."RO_ID_in"
UNION ALL
SELECT
    'LE_teaches_RO_in_TS_at',
    'no row in TS_TimeSlot for TS_ID_at',
    OBJECT_CONSTRUCT('TS_ID_at', c."TS_ID_at"),
    COUNT(*)
FROM
    public."LE_teaches_RO_in_TS_at" c
LEFT JOIN
    public."TS_TimeSlot" p
ON
    p."TS_ID" = c."TS_ID_at"
WHERE
    p."TS_ID" IS NULL
GROUP BY
    c."TS_ID_at"
;
-- LE_mentors_LE_mentoredBy integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public."ic_LE_mentors_LE_mentoredBy" (
    Construct,
    Violation,
    ViolationKey,
    Occurrences
)
COPY GRANTS
AS
SELECT
    'LE_mentors_LE_mentoredBy',
    'duplicate primary key',
    OBJECT_CONSTRUCT(
        'LE_ID_mentors', "LE_ID_mentors",
        'LE_ID_mentoredBy', "LE_ID_mentoredBy"
    ),
    COUNT(*)
FROM
    public."LE_mentors_LE_mentoredBy"
GROUP BY
    "LE_ID_mentors",
    "LE_ID_mentoredBy"
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'LE_mentors_LE_mentoredBy',
    'duplicate unique key (LE_mentors)',
    OBJECT_CONSTRUCT(
        'LE_ID_mentors', "LE_ID_mentors"
    ),
    COUNT(*)
FROM
    public."LE_mentors_LE_mentoredBy"
GROUP BY
    "LE_ID_mentors"
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'LE_mentors_LE_mentoredBy',
    'duplicate unique key (LE_mentoredBy)',
    OBJECT_CONSTRUCT(
        'LE_ID_mentoredBy', "LE_ID_mentoredBy"
    ),
    COUNT(*)
FROM
    public."LE_mentors_LE_mentoredBy"
GROUP BY
    "LE_ID_mentoredBy"
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'LE_mentors_LE_mentoredBy',
    'no row in LE_Lecturer for LE_ID_mentors',
    OBJECT_CONSTRUCT('LE_ID_mentors', c."LE_ID_mentors"),
    COUNT(*)
FROM
    public."LE_mentors_LE_mentoredBy" c
LEFT JOIN
    public."LE_Lecturer" p
ON
    p."LE_ID" = c."LE_ID_mentors"
WHERE
    p."LE_ID" IS NULL
GROUP BY
    c."LE_ID_mentors"
UNION ALL
SELECT
    'LE_mentors_LE_mentoredBy',
    'no row in LE_Lecturer for LE_ID_mentoredBy',
    OBJECT_CONSTRUCT('LE_ID_mentoredBy', c."LE_ID_mentoredBy"),
    COUNT(*)
FROM
    public."LE_mentors_LE_mentoredBy" c
LEFT JOIN
    public."LE_Lecturer" p
ON
    p."LE_ID" = c."LE_ID_mentoredBy"
WHERE
    p."LE_ID" IS NULL
GROUP BY
    c."LE_ID_mentoredBy"
;
-- LC_about_TS_at integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public."ic_LC_about_TS_at" (
    Construct,
    Violation,
    ViolationKey,
    Occurrences
)
COPY GRANTS
AS
SELECT
    'LC_about_TS_at',
    'duplicate primary key',
    OBJECT_CONSTRUCT(
        'LC_ID_about', "LC_ID_about"
    ),
    COUNT(*)
FROM
    public."LC_about_TS_at"
GROUP BY
    "LC_ID_about"
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'LC_about_TS_at',
    'no row in LC_Lecture for LC_ID_about',
    OBJECT_CONSTRUCT('LC_ID_about', c."LC_ID_about"),
    COUNT(*)
FROM
    public."LC_about_TS_at" c
LEFT JOIN
    public."LC_Lecture" p
ON
    p."LC_ID" = c."LC_ID_about"
WHERE
    p."LC_ID" IS NULL
GROUP BY
    c."LC_ID_about"
UNION ALL
SELECT
    'LC_about_TS_at',
    'no row in TS_TimeSlot for TS_ID_at',
    OBJECT_CONSTRUCT('TS_ID_at', c."TS_ID_at"),
    COUNT(*)
FROM
    public."LC_about_TS_at" c
LEFT JOIN
    public."TS_TimeSlot" p
ON
    p."TS_ID" = c."TS_ID_at"
WHERE
    p."TS_ID" IS NULL
GROUP BY
    c."TS_ID_at"
;
-- IntegrityViolations ------------------------------------------------------------------------------------------------
-- Every integrity check of the model, in one view.
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public.IntegrityViolations (
    Construct,
    Violation,
    ViolationKey,
    Occurrences
)
COPY GRANTS
AS
SELECT
    CAST(NULL AS VARCHAR),
    CAST(NULL AS VARCHAR),
    CAST(NULL AS OBJECT),
    CAST(NULL AS NUMBER)
WHERE
    FALSE
UNION ALL SELECT * FROM public."ic_LE_Lecturer"
UNION ALL SELECT * FROM public."ic_RO_Room"
UNION ALL SELECT * FROM public."ic_TS_TimeSlot"
UNION ALL SELECT * FROM public."ic_LC_Lecture"
UNION ALL SELECT * FROM public."ic_LC_NOT_Lecture_Note"
UNION ALL SELECT * FROM public."ic_LE_NAM_Lecturer_Name"
UNION ALL SELECT * FROM public."ic_LE_TIT_Lecturer_Title"
UNION ALL SELECT * FROM public."ic_RO_NAM_Room_Name"
UNION ALL SELECT * FROM public."ic_TS_NAM_TimeSlot_Name"
UNION ALL SELECT * FROM public."ic_LE_teaches_RO_in_TS_at"
UNION ALL SELECT * FROM public."ic_LE_mentors_LE_mentoredBy"
UNION ALL SELECT * FROM public."ic_LC_about_TS_at"
;
