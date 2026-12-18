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
