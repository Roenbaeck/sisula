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
