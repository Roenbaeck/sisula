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
