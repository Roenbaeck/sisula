-- KNOTS --------------------------------------------------------------------------------------------------------------
--
-- Knots are used to store finite sets of values, normally used to describe states
-- of entities (through knotted attributes) or relationships (through knotted ties).
-- Knots have their own surrogate identities and are therefore immutable.
-- Values can be added to the set over time though.
-- Knots should have values that are mutually exclusive and exhaustive.
-- Knots are unfolded when using equivalence.
--
-- ANCHORS ------------------------------------------------------------------------------------------------------------
--
-- Anchors are used to store the identities of entities.
-- Anchors are immutable.
--
-- Anchor table -------------------------------------------------------------------------------------------------------
-- LE_Lecturer table (with 2 attributes)
-----------------------------------------------------------------------------------------------------------------------
CREATE SEQUENCE IF NOT EXISTS public."LE_Lecturer_ID_SEQ" START 1 INCREMENT 1;
CREATE TABLE IF NOT EXISTS public."LE_Lecturer" (
    "LE_ID" int default public."LE_Lecturer_ID_SEQ".nextval not null, 
    "Metadata_LE" int not null,
    constraint "pkLE_Lecturer" primary key (
        "LE_ID"
    ) RELY
) CLUSTER BY ("LE_ID");
-- Anchor table -------------------------------------------------------------------------------------------------------
-- RO_Room table (with 1 attributes)
-----------------------------------------------------------------------------------------------------------------------
CREATE SEQUENCE IF NOT EXISTS public."RO_Room_ID_SEQ" START 1 INCREMENT 1;
CREATE TABLE IF NOT EXISTS public."RO_Room" (
    "RO_ID" int default public."RO_Room_ID_SEQ".nextval not null, 
    "Metadata_RO" int not null,
    constraint "pkRO_Room" primary key (
        "RO_ID"
    ) RELY
) CLUSTER BY ("RO_ID");
-- Anchor table -------------------------------------------------------------------------------------------------------
-- TS_TimeSlot table (with 1 attributes)
-----------------------------------------------------------------------------------------------------------------------
CREATE SEQUENCE IF NOT EXISTS public."TS_TimeSlot_ID_SEQ" START 1 INCREMENT 1;
CREATE TABLE IF NOT EXISTS public."TS_TimeSlot" (
    "TS_ID" int default public."TS_TimeSlot_ID_SEQ".nextval not null, 
    "Metadata_TS" int not null,
    constraint "pkTS_TimeSlot" primary key (
        "TS_ID"
    ) RELY
) CLUSTER BY ("TS_ID");
-- NEXUSES ------------------------------------------------------------------------------------------------------------
--
-- Nexuses are used to store identities for event-like entities.
-- Nexuses are immutable.
--
-- Nexus table --------------------------------------------------------------------------------------------------------
-- LC_Lecture table (with 1 attributes and 2 roles)
-----------------------------------------------------------------------------------------------------------------------
CREATE SEQUENCE IF NOT EXISTS public."LC_Lecture_ID_SEQ" START 1 INCREMENT 1;
CREATE TABLE IF NOT EXISTS public."LC_Lecture" (
    "LC_ID" int default public."LC_Lecture_ID_SEQ".nextval not null, 
    "LE_ID_givenBy" int not null, 
    "RO_ID_heldIn" int not null, 
    constraint "LC_Lecture_fkLE_givenBy" foreign key (
        "LE_ID_givenBy"
    ) references public."LE_Lecturer"("LE_ID") RELY, 
    constraint "LC_Lecture_fkRO_heldIn" foreign key (
        "RO_ID_heldIn"
    ) references public."RO_Room"("RO_ID") RELY, 
    "Metadata_LC" int not null, 
    constraint "pkLC_Lecture" primary key (
        "LC_ID"
    ) RELY
) CLUSTER BY ("LC_ID");
-- ATTRIBUTES ---------------------------------------------------------------------------------------------------------
--
-- Attributes are mutable properties on anchors or nexuses.
-- Attributes have four flavors: static, historized, knotted static, and knotted historized.
--
-- Static attribute table ---------------------------------------------------------------------------------------------
-- LC_NOT_Lecture_Note table (on LC_Lecture)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public."LC_NOT_Lecture_Note" (
    "LC_NOT_LC_ID" int not null,
    "LC_NOT_Lecture_Note" varchar(42) not null,
    "Metadata_LC_NOT" int not null,
    constraint "fkLC_NOT_Lecture_Note" foreign key (
        "LC_NOT_LC_ID"
    ) references public."LC_Lecture"("LC_ID") RELY,
    constraint "pkLC_NOT_Lecture_Note" primary key (
        "LC_NOT_LC_ID"
    ) RELY
) CLUSTER BY ("LC_NOT_LC_ID");
-- Static attribute table ---------------------------------------------------------------------------------------------
-- LE_NAM_Lecturer_Name table (on LE_Lecturer)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public."LE_NAM_Lecturer_Name" (
    "LE_NAM_LE_ID" int not null,
    "LE_NAM_Lecturer_Name" varchar(42) not null,
    "Metadata_LE_NAM" int not null,
    constraint "fkLE_NAM_Lecturer_Name" foreign key (
        "LE_NAM_LE_ID"
    ) references public."LE_Lecturer"("LE_ID") RELY,
    constraint "pkLE_NAM_Lecturer_Name" primary key (
        "LE_NAM_LE_ID"
    ) RELY
) CLUSTER BY ("LE_NAM_LE_ID");
-- Historized attribute table -----------------------------------------------------------------------------------------
-- LE_TIT_Lecturer_Title table (on LE_Lecturer)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public."LE_TIT_Lecturer_Title" (
    "LE_TIT_LE_ID" int not null,
    "LE_TIT_Lecturer_Title" varchar(42) not null,
    "LE_TIT_ChangedAt" datetime not null,
    "Metadata_LE_TIT" int not null,
    constraint "fkLE_TIT_Lecturer_Title" foreign key (
        "LE_TIT_LE_ID"
    ) references public."LE_Lecturer"("LE_ID") RELY,
    constraint "pkLE_TIT_Lecturer_Title" primary key (
        "LE_TIT_LE_ID",
        "LE_TIT_ChangedAt"
    ) RELY
) CLUSTER BY ("LE_TIT_LE_ID");
-- Static attribute table ---------------------------------------------------------------------------------------------
-- RO_NAM_Room_Name table (on RO_Room)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public."RO_NAM_Room_Name" (
    "RO_NAM_RO_ID" int not null,
    "RO_NAM_Room_Name" varchar(42) not null,
    "Metadata_RO_NAM" int not null,
    constraint "fkRO_NAM_Room_Name" foreign key (
        "RO_NAM_RO_ID"
    ) references public."RO_Room"("RO_ID") RELY,
    constraint "pkRO_NAM_Room_Name" primary key (
        "RO_NAM_RO_ID"
    ) RELY
) CLUSTER BY ("RO_NAM_RO_ID");
-- Static attribute table ---------------------------------------------------------------------------------------------
-- TS_NAM_TimeSlot_Name table (on TS_TimeSlot)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public."TS_NAM_TimeSlot_Name" (
    "TS_NAM_TS_ID" int not null,
    "TS_NAM_TimeSlot_Name" varchar(42) not null,
    "Metadata_TS_NAM" int not null,
    constraint "fkTS_NAM_TimeSlot_Name" foreign key (
        "TS_NAM_TS_ID"
    ) references public."TS_TimeSlot"("TS_ID") RELY,
    constraint "pkTS_NAM_TimeSlot_Name" primary key (
        "TS_NAM_TS_ID"
    ) RELY
) CLUSTER BY ("TS_NAM_TS_ID");
-- TIES ---------------------------------------------------------------------------------------------------------------
--
-- Ties are used to represent relationships between entities.
-- They come in four flavors: static, historized, knotted static, and knotted historized.
-- Ties have cardinality, constraining how members may participate in the relationship.
-- Every entity that is a member in a tie has a specified role in the relationship.
-- Ties must have at least two anchor roles and zero or more knot roles.
--
-- Historized tie table -----------------------------------------------------------------------------------------------
-- LE_teaches_RO_in_TS_at table (having 3 roles)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public."LE_teaches_RO_in_TS_at" (
    "LE_ID_teaches" int not null, 
    "RO_ID_in" int not null, 
    "TS_ID_at" int not null, 
    "LE_teaches_RO_in_TS_at_ChangedAt" datetime not null,
    "Metadata_LE_teaches_RO_in_TS_at" int not null,
    constraint "LE_teaches_RO_in_TS_at_fkLE_teaches" foreign key (
        "LE_ID_teaches"
    ) references public."LE_Lecturer"("LE_ID") RELY, 
    constraint "LE_teaches_RO_in_TS_at_fkRO_in" foreign key (
        "RO_ID_in"
    ) references public."RO_Room"("RO_ID") RELY, 
    constraint "LE_teaches_RO_in_TS_at_fkTS_at" foreign key (
        "TS_ID_at"
    ) references public."TS_TimeSlot"("TS_ID") RELY, 
    constraint "pkLE_teaches_RO_in_TS_at" primary key (
        "RO_ID_in",
        "TS_ID_at",
        "LE_teaches_RO_in_TS_at_ChangedAt"
    ) RELY
) CLUSTER BY (
    "LE_ID_teaches",
    "RO_ID_in",
    "TS_ID_at"
);
-- Static tie table ---------------------------------------------------------------------------------------------------
-- LE_mentors_LE_mentoredBy table (having 2 roles)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public."LE_mentors_LE_mentoredBy" (
    "LE_ID_mentors" int not null, 
    "LE_ID_mentoredBy" int not null, 
    "Metadata_LE_mentors_LE_mentoredBy" int not null,
    constraint "LE_mentors_LE_mentoredBy_fkLE_mentors" foreign key (
        "LE_ID_mentors"
    ) references public."LE_Lecturer"("LE_ID") RELY, 
    constraint "LE_mentors_LE_mentoredBy_fkLE_mentoredBy" foreign key (
        "LE_ID_mentoredBy"
    ) references public."LE_Lecturer"("LE_ID") RELY, 
    constraint "LE_mentors_LE_mentoredBy_uqLE_mentors" unique (
        "LE_ID_mentors"
    ) RELY,
    constraint "LE_mentors_LE_mentoredBy_uqLE_mentoredBy" unique (
        "LE_ID_mentoredBy"
    ) RELY,
    constraint "pkLE_mentors_LE_mentoredBy" primary key (
        "LE_ID_mentors",
        "LE_ID_mentoredBy"
    ) RELY
) CLUSTER BY (
    "LE_ID_mentors",
    "LE_ID_mentoredBy"
);
-- Static tie table ---------------------------------------------------------------------------------------------------
-- LC_about_TS_at table (having 2 roles)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public."LC_about_TS_at" (
    "LC_ID_about" int not null, 
    "TS_ID_at" int not null, 
    "Metadata_LC_about_TS_at" int not null,
    constraint "LC_about_TS_at_fkLC_about" foreign key (
        "LC_ID_about"
    ) references public."LC_Lecture"("LC_ID") RELY, 
    constraint "LC_about_TS_at_fkTS_at" foreign key (
        "TS_ID_at"
    ) references public."TS_TimeSlot"("TS_ID") RELY, 
    constraint "pkLC_about_TS_at" primary key (
        "LC_ID_about"
    ) RELY
) CLUSTER BY (
    "TS_ID_at"
);
-- KNOT EQUIVALENCE VIEWS ---------------------------------------------------------------------------------------------
--
-- Equivalence views combine the identity and equivalent parts of a knot into a single view, making
-- it look and behave like a regular knot. They also make it possible to retrieve data for only the
-- given equivalent.
--
-- @equivalent the equivalent that you want to retrieve data for
--
-- ATTRIBUTE EQUIVALENCE VIEWS ----------------------------------------------------------------------------------------
--
-- Equivalence views of attributes make it possible to retrieve data for only the given equivalent.
--
-- @equivalent the equivalent that you want to retrieve data for
--
-- ATTRIBUTE REWINDERS ------------------------------------------------------------------------------------------------
--
-- These table valued functions rewind an attribute table to the given
-- point in changing time. It does not pick a temporal perspective and
-- instead shows all rows that have been in effect before that point
-- in time.
--
-- @changingTimepoint the point in changing time to rewind to
--
-- Attribute rewinder -------------------------------------------------------------------------------------------------
-- rLE_TIT_Lecturer_Title rewinding over changing time function
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public."rLE_TIT_Lecturer_Title" (
    changingTimepoint datetime
)
COPY GRANTS
RETURNS TABLE (
    "Metadata_LE_TIT" int,
    "LE_TIT_LE_ID" int,
    "LE_TIT_Lecturer_Title" varchar(42),
    "LE_TIT_ChangedAt" datetime
)
AS
$$
    SELECT
        "Metadata_LE_TIT",
        "LE_TIT_LE_ID",
        "LE_TIT_Lecturer_Title",
        "LE_TIT_ChangedAt"
    FROM
        public."LE_TIT_Lecturer_Title"
    WHERE
        "LE_TIT_ChangedAt" <= changingTimepoint
$$
;
-- ANCHOR TEMPORAL PERSPECTIVES ---------------------------------------------------------------------------------------
--
-- Snowflake-native anchor perspectives: latest (l), point-in-time (p), now (n), difference (d),
-- and their equivalence variants (el, ep, en, ed).
--
-- Latest perspective -------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public."lLE_Lecturer" (
    "LE_ID",
    "Metadata_LE",
    "LE_NAM_LE_ID",
    "Metadata_LE_NAM",
    "LE_NAM_Lecturer_Name",
    "LE_TIT_LE_ID",
    "Metadata_LE_TIT",
    "LE_TIT_ChangedAt",
    "LE_TIT_Lecturer_Title"
) COPY GRANTS 
AS
SELECT
    "LE"."LE_ID",
    "LE"."Metadata_LE",
    "NAM"."LE_NAM_LE_ID",
    "NAM"."Metadata_LE_NAM",
    "NAM"."LE_NAM_Lecturer_Name",
    "TIT"."LE_TIT_LE_ID",
    "TIT"."Metadata_LE_TIT",
    "TIT"."LE_TIT_ChangedAt",
    "TIT"."LE_TIT_Lecturer_Title"
FROM
    public."LE_Lecturer" "LE"
LEFT JOIN
    public."LE_NAM_Lecturer_Name" "NAM"
ON
    "NAM"."LE_NAM_LE_ID" = "LE"."LE_ID"
LEFT JOIN
    public."LE_TIT_Lecturer_Title" "TIT"
ON
    "TIT"."LE_TIT_LE_ID" = "LE"."LE_ID"
AND
    "TIT"."LE_TIT_ChangedAt" = (
        SELECT
            max(sub."LE_TIT_ChangedAt")
        FROM
            public."LE_TIT_Lecturer_Title" sub
        WHERE
            sub."LE_TIT_LE_ID" = "LE"."LE_ID"
   );
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public."pLE_Lecturer" (
    changingTimepoint timestamp_ntz(9)
)
COPY GRANTS
RETURNS TABLE (
    "LE_ID" int,
    "Metadata_LE" int,
    "LE_NAM_LE_ID" int,
    "Metadata_LE_NAM" int,
    "LE_NAM_Lecturer_Name" varchar(42),
    "LE_TIT_LE_ID" int,
    "Metadata_LE_TIT" int,
    "LE_TIT_ChangedAt" datetime,
    "LE_TIT_Lecturer_Title" varchar(42)
)
AS
$$
SELECT
    "LE"."LE_ID",
    "LE"."Metadata_LE",
    "NAM"."LE_NAM_LE_ID",
    "NAM"."Metadata_LE_NAM",
    "NAM"."LE_NAM_Lecturer_Name",
    "TIT"."LE_TIT_LE_ID",
    "TIT"."Metadata_LE_TIT",
    "TIT"."LE_TIT_ChangedAt",
    "TIT"."LE_TIT_Lecturer_Title"
FROM
    public."LE_Lecturer" "LE"
LEFT JOIN
    public."LE_NAM_Lecturer_Name" "NAM"
ON
    "NAM"."LE_NAM_LE_ID" = "LE"."LE_ID"
LEFT JOIN
    TABLE(public."rLE_TIT_Lecturer_Title"(changingTimepoint::datetime)) "TIT"
ON
    "TIT"."LE_TIT_LE_ID" = "LE"."LE_ID"
AND
    "TIT"."LE_TIT_ChangedAt" = (
        SELECT
            max(sub."LE_TIT_ChangedAt")
        FROM
            TABLE(public."rLE_TIT_Lecturer_Title"(changingTimepoint::datetime)) sub
        WHERE
            sub."LE_TIT_LE_ID" = "LE"."LE_ID"
   )
$$
;
-- Now perspective ----------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public."nLE_Lecturer" COPY GRANTS
AS
SELECT
    *
FROM
    TABLE(public."pLE_Lecturer"(sysdate()::timestamp_ntz(9)))
;
-- Difference perspective ---------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public."dLE_Lecturer" (
    intervalStart timestamp_ntz(9),
    intervalEnd timestamp_ntz(9),
    selection string
)
COPY GRANTS
RETURNS TABLE (
    inspectedTimepoint timestamp_ntz(9),
    mnemonic string,
    "LE_ID" int,
    "Metadata_LE" int,
    "LE_NAM_LE_ID" int,
    "Metadata_LE_NAM" int,
    "LE_NAM_Lecturer_Name" varchar(42),
    "LE_TIT_LE_ID" int,
    "Metadata_LE_TIT" int,
    "LE_TIT_ChangedAt" datetime,
    "LE_TIT_Lecturer_Title" varchar(42)
)
AS
$$
-- each change in the interval, with the values in effect then: every value is joined with the time until which it
-- holds, when the next one does. Snowflake cannot call the point-in-time perspective for each change, since it cannot
-- evaluate a function with an outer join on its argument for each row of another table.
SELECT
    timepoints.inspectedTimepoint,
    timepoints.mnemonic,
    "LE"."LE_ID",
    "LE"."Metadata_LE",
    "NAM"."LE_NAM_LE_ID",
    "NAM"."Metadata_LE_NAM",
    "NAM"."LE_NAM_Lecturer_Name",
    "TIT"."LE_TIT_LE_ID",
    "TIT"."Metadata_LE_TIT",
    "TIT"."LE_TIT_ChangedAt",
    "TIT"."LE_TIT_Lecturer_Title"
FROM (
    SELECT DISTINCT
        h."LE_TIT_LE_ID" AS "LE_ID",
        h."LE_TIT_ChangedAt"::timestamp_ntz(9) AS inspectedTimepoint,
        'TIT' AS mnemonic
    FROM
        public."LE_TIT_Lecturer_Title" h
    WHERE
        (selection IS NULL OR selection LIKE '%TIT%')
    AND
        h."LE_TIT_ChangedAt" BETWEEN intervalStart AND intervalEnd
) timepoints
JOIN
    public."LE_Lecturer" "LE"
ON
    "LE"."LE_ID" = timepoints."LE_ID"
LEFT JOIN
    public."LE_NAM_Lecturer_Name" "NAM"
ON
    "NAM"."LE_NAM_LE_ID" = "LE"."LE_ID"
LEFT JOIN (
    SELECT
        h.*,
        lead(h."LE_TIT_ChangedAt") OVER (
            PARTITION BY h."LE_TIT_LE_ID"
            ORDER BY h."LE_TIT_ChangedAt"
        ) AS "until"
    FROM
        public."LE_TIT_Lecturer_Title" h
) "TIT"
ON
    "TIT"."LE_TIT_LE_ID" = "LE"."LE_ID"
AND
    "TIT"."LE_TIT_ChangedAt" <= timepoints.inspectedTimepoint::datetime
AND (
    "TIT"."until" IS NULL
OR
    "TIT"."until" > timepoints.inspectedTimepoint::datetime
)
$$
;
-- Latest perspective -------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public."lRO_Room" (
    "RO_ID",
    "Metadata_RO",
    "RO_NAM_RO_ID",
    "Metadata_RO_NAM",
    "RO_NAM_Room_Name"
) COPY GRANTS 
AS
SELECT
    "RO"."RO_ID",
    "RO"."Metadata_RO",
    "NAM"."RO_NAM_RO_ID",
    "NAM"."Metadata_RO_NAM",
    "NAM"."RO_NAM_Room_Name"
FROM
    public."RO_Room" "RO"
LEFT JOIN
    public."RO_NAM_Room_Name" "NAM"
ON
    "NAM"."RO_NAM_RO_ID" = "RO"."RO_ID";
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public."pRO_Room" (
    changingTimepoint timestamp_ntz(9)
)
COPY GRANTS
RETURNS TABLE (
    "RO_ID" int,
    "Metadata_RO" int,
    "RO_NAM_RO_ID" int,
    "Metadata_RO_NAM" int,
    "RO_NAM_Room_Name" varchar(42)
)
AS
$$
SELECT
    "RO"."RO_ID",
    "RO"."Metadata_RO",
    "NAM"."RO_NAM_RO_ID",
    "NAM"."Metadata_RO_NAM",
    "NAM"."RO_NAM_Room_Name"
FROM
    public."RO_Room" "RO"
LEFT JOIN
    public."RO_NAM_Room_Name" "NAM"
ON
    "NAM"."RO_NAM_RO_ID" = "RO"."RO_ID"
$$
;
-- Now perspective ----------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public."nRO_Room" COPY GRANTS
AS
SELECT
    *
FROM
    TABLE(public."pRO_Room"(sysdate()::timestamp_ntz(9)))
;
-- Latest perspective -------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public."lTS_TimeSlot" (
    "TS_ID",
    "Metadata_TS",
    "TS_NAM_TS_ID",
    "Metadata_TS_NAM",
    "TS_NAM_TimeSlot_Name"
) COPY GRANTS 
AS
SELECT
    "TS"."TS_ID",
    "TS"."Metadata_TS",
    "NAM"."TS_NAM_TS_ID",
    "NAM"."Metadata_TS_NAM",
    "NAM"."TS_NAM_TimeSlot_Name"
FROM
    public."TS_TimeSlot" "TS"
LEFT JOIN
    public."TS_NAM_TimeSlot_Name" "NAM"
ON
    "NAM"."TS_NAM_TS_ID" = "TS"."TS_ID";
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public."pTS_TimeSlot" (
    changingTimepoint timestamp_ntz(9)
)
COPY GRANTS
RETURNS TABLE (
    "TS_ID" int,
    "Metadata_TS" int,
    "TS_NAM_TS_ID" int,
    "Metadata_TS_NAM" int,
    "TS_NAM_TimeSlot_Name" varchar(42)
)
AS
$$
SELECT
    "TS"."TS_ID",
    "TS"."Metadata_TS",
    "NAM"."TS_NAM_TS_ID",
    "NAM"."Metadata_TS_NAM",
    "NAM"."TS_NAM_TimeSlot_Name"
FROM
    public."TS_TimeSlot" "TS"
LEFT JOIN
    public."TS_NAM_TimeSlot_Name" "NAM"
ON
    "NAM"."TS_NAM_TS_ID" = "TS"."TS_ID"
$$
;
-- Now perspective ----------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public."nTS_TimeSlot" COPY GRANTS
AS
SELECT
    *
FROM
    TABLE(public."pTS_TimeSlot"(sysdate()::timestamp_ntz(9)))
;
-- NEXUS TEMPORAL PERSPECTIVES ----------------------------------------------------------------------------------------
--
-- Snowflake-native nexus perspectives: latest (l), point-in-time (p), now (n), difference (d),
-- and equivalence variants (el, ep, en, ed).
--
-- Latest perspective -------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public."lLC_Lecture" (
    "LC_ID",
    "Metadata_LC",
    "LE_ID_givenBy",
    "RO_ID_heldIn",
    "LC_NOT_LC_ID",
    "Metadata_LC_NOT",
    "LC_NOT_Lecture_Note"
) COPY GRANTS 
AS
SELECT
    "LC"."LC_ID",
    "LC"."Metadata_LC",
    "LC"."LE_ID_givenBy",
    "LC"."RO_ID_heldIn",
    "NOT"."LC_NOT_LC_ID",
    "NOT"."Metadata_LC_NOT",
    "NOT"."LC_NOT_Lecture_Note"
FROM
    public."LC_Lecture" "LC"
LEFT JOIN
    public."LC_NOT_Lecture_Note" "NOT"
ON
    "NOT"."LC_NOT_LC_ID" = "LC"."LC_ID";
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public."pLC_Lecture" (
    changingTimepoint timestamp_ntz(9)
)
COPY GRANTS
RETURNS TABLE (
    "LC_ID" int,
    "Metadata_LC" int,
    "LE_ID_givenBy" int,
    "RO_ID_heldIn" int,
    "LC_NOT_LC_ID" int,
    "Metadata_LC_NOT" int,
    "LC_NOT_Lecture_Note" varchar(42)
)
AS
$$
SELECT
    "LC"."LC_ID",
    "LC"."Metadata_LC",
    "LC"."LE_ID_givenBy",
    "LC"."RO_ID_heldIn",
    "NOT"."LC_NOT_LC_ID",
    "NOT"."Metadata_LC_NOT",
    "NOT"."LC_NOT_Lecture_Note"
FROM
    public."LC_Lecture" "LC"
LEFT JOIN
    public."LC_NOT_Lecture_Note" "NOT"
ON
    "NOT"."LC_NOT_LC_ID" = "LC"."LC_ID"
$$
;
-- Now perspective ----------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public."nLC_Lecture" COPY GRANTS AS
SELECT
    *
FROM
    TABLE(public."pLC_Lecture"(sysdate()::timestamp_ntz(9)))
;
-- TIE TEMPORAL PERSPECTIVES ------------------------------------------------------------------------------------------
--
-- Snowflake-native tie perspectives: latest (l), point-in-time (p), now (n), difference (d),
-- and equivalence variants (el, ep, en, ed).
--
-- Latest perspective -------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public."lLE_teaches_RO_in_TS_at" (
    "Metadata_LE_teaches_RO_in_TS_at",
    "LE_teaches_RO_in_TS_at_ChangedAt",
    "LE_ID_teaches",
    "RO_ID_in",
    "TS_ID_at"
) COPY GRANTS 
AS
SELECT
    tie."Metadata_LE_teaches_RO_in_TS_at",
    tie."LE_teaches_RO_in_TS_at_ChangedAt",
    tie."LE_ID_teaches",
    tie."RO_ID_in",
    tie."TS_ID_at"
FROM
    public."LE_teaches_RO_in_TS_at" tie
QUALIFY -- picked by a window rather than by a subquery that refers to the outer row: for a tie without identifiers that
        -- subquery compares with OR, and then Snowflake keeps rows that it should not
    -- the latest value for the identifiers
    tie."LE_teaches_RO_in_TS_at_ChangedAt" = max(tie."LE_teaches_RO_in_TS_at_ChangedAt") OVER (
        PARTITION BY
            tie."RO_ID_in",
            tie."TS_ID_at"
    )
;
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public."pLE_teaches_RO_in_TS_at" (
    changingTimepoint timestamp_ntz(9)
)
COPY GRANTS
RETURNS TABLE (
    "Metadata_LE_teaches_RO_in_TS_at" int,
    "LE_teaches_RO_in_TS_at_ChangedAt" datetime,
    "LE_ID_teaches" int,
    "RO_ID_in" int,
    "TS_ID_at" int
)
AS
$$
SELECT
    tie."Metadata_LE_teaches_RO_in_TS_at",
    tie."LE_teaches_RO_in_TS_at_ChangedAt",
    tie."LE_ID_teaches",
    tie."RO_ID_in",
    tie."TS_ID_at"
FROM
    public."LE_teaches_RO_in_TS_at" tie
WHERE
    tie."LE_teaches_RO_in_TS_at_ChangedAt" <= changingTimepoint
QUALIFY -- picked by a window rather than by a subquery that refers to the outer row: for a tie without identifiers that
        -- subquery compares with OR, and then Snowflake keeps rows that it should not
    -- the latest value for the identifiers
    tie."LE_teaches_RO_in_TS_at_ChangedAt" = max(tie."LE_teaches_RO_in_TS_at_ChangedAt") OVER (
        PARTITION BY
            tie."RO_ID_in",
            tie."TS_ID_at"
    )
$$
;
-- Now perspective ----------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public."nLE_teaches_RO_in_TS_at" COPY GRANTS AS
SELECT
    *
FROM
    TABLE(public."pLE_teaches_RO_in_TS_at"(sysdate()::timestamp_ntz(9)))
;
-- Difference perspective ---------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public."dLE_teaches_RO_in_TS_at" (
    intervalStart timestamp_ntz(9),
    intervalEnd timestamp_ntz(9)
)
COPY GRANTS
RETURNS TABLE (
    "Metadata_LE_teaches_RO_in_TS_at" int,
    "LE_teaches_RO_in_TS_at_ChangedAt" datetime,
    "LE_ID_teaches" int,
    "RO_ID_in" int,
    "TS_ID_at" int
)
AS
$$
SELECT
    tie."Metadata_LE_teaches_RO_in_TS_at",
    tie."LE_teaches_RO_in_TS_at_ChangedAt",
    tie."LE_ID_teaches",
    tie."RO_ID_in",
    tie."TS_ID_at"
FROM
    public."LE_teaches_RO_in_TS_at" tie
WHERE
    tie."LE_teaches_RO_in_TS_at_ChangedAt" BETWEEN intervalStart AND intervalEnd
$$
;
-- Latest perspective -------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public."lLE_mentors_LE_mentoredBy" (
    "Metadata_LE_mentors_LE_mentoredBy",
    "LE_ID_mentors",
    "LE_ID_mentoredBy"
) COPY GRANTS 
AS
SELECT
    tie."Metadata_LE_mentors_LE_mentoredBy",
    tie."LE_ID_mentors",
    tie."LE_ID_mentoredBy"
FROM
    public."LE_mentors_LE_mentoredBy" tie
;
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public."pLE_mentors_LE_mentoredBy" (
    changingTimepoint timestamp_ntz(9)
)
COPY GRANTS
RETURNS TABLE (
    "Metadata_LE_mentors_LE_mentoredBy" int,
    "LE_ID_mentors" int,
    "LE_ID_mentoredBy" int
)
AS
$$
SELECT
    tie."Metadata_LE_mentors_LE_mentoredBy",
    tie."LE_ID_mentors",
    tie."LE_ID_mentoredBy"
FROM
    public."LE_mentors_LE_mentoredBy" tie
$$
;
-- Now perspective ----------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public."nLE_mentors_LE_mentoredBy" COPY GRANTS AS
SELECT
    *
FROM
    TABLE(public."pLE_mentors_LE_mentoredBy"(sysdate()::timestamp_ntz(9)))
;
-- Latest perspective -------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public."lLC_about_TS_at" (
    "Metadata_LC_about_TS_at",
    "LC_ID_about",
    "TS_ID_at"
) COPY GRANTS 
AS
SELECT
    tie."Metadata_LC_about_TS_at",
    tie."LC_ID_about",
    tie."TS_ID_at"
FROM
    public."LC_about_TS_at" tie
;
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public."pLC_about_TS_at" (
    changingTimepoint timestamp_ntz(9)
)
COPY GRANTS
RETURNS TABLE (
    "Metadata_LC_about_TS_at" int,
    "LC_ID_about" int,
    "TS_ID_at" int
)
AS
$$
SELECT
    tie."Metadata_LC_about_TS_at",
    tie."LC_ID_about",
    tie."TS_ID_at"
FROM
    public."LC_about_TS_at" tie
$$
;
-- Now perspective ----------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW public."nLC_about_TS_at" COPY GRANTS AS
SELECT
    *
FROM
    TABLE(public."pLC_about_TS_at"(sysdate()::timestamp_ntz(9)))
;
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
-- DESCRIPTIONS -------------------------------------------------------------------------------------------------------
--
-- Descriptions in the model are added as comments on the schema, tables, and the columns holding values and
-- references, making them available to catalogs and semantic layers. Views get their comments when they are
-- created, since Snowflake does not allow comments on view columns to be added afterwards.
--
COMMENT ON SCHEMA public IS 'The model without knots, with constraints on its ties (docs/CONSTRAINTS.md): the timetable has a second key, and the mentoring tie a constraint of a form that a later version may know. The generated code does not check them, and says so in a comment at its end (SQL/Constraints.sisula).';
-- CONSTRAINTS THAT ARE NOT CHECKED -----------------------------------------------------------------------------------
--
-- These constraints of ties (docs/CONSTRAINTS.md) are not checked by this code.
--
-- LE_teaches_RO_in_TS_at
--     {({teaches, at}, 1, *), (in, 1, 1)}
--
-- LE_mentors_LE_mentoredBy
--     irreflexive (mentors, mentoredBy)
--
