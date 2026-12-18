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
