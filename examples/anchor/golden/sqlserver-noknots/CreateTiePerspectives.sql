-- TIE TEMPORAL PERSPECTIVES ------------------------------------------------------------------------------------------
--
-- These table valued functions simplify temporal querying by providing a temporal
-- perspective of each tie. There are four types of perspectives: latest,
-- point-in-time, difference, and now.
--
-- The latest perspective shows the latest available information for each tie.
-- The now perspective shows the information as it is right now.
-- The point-in-time perspective lets you travel through the information to the given timepoint.
--
-- @changingTimepoint the point in changing time to travel to
--
-- The difference perspective shows changes between the two given timepoints.
--
-- @intervalStart the start of the interval for finding changes
-- @intervalEnd the end of the interval for finding changes
--
-- Under equivalence all these views default to equivalent = 0, however, corresponding
-- prepended-e perspectives are provided in order to select a specific equivalent.
--
-- @equivalent the equivalent for which to retrieve data
--
-- Drop perspectives --------------------------------------------------------------------------------------------------
IF Object_ID('dbo.dLE_teaches_RO_in_TS_at', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[dLE_teaches_RO_in_TS_at];
IF Object_ID('dbo.nLE_teaches_RO_in_TS_at', 'V') IS NOT NULL
DROP VIEW [dbo].[nLE_teaches_RO_in_TS_at];
IF Object_ID('dbo.pLE_teaches_RO_in_TS_at', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[pLE_teaches_RO_in_TS_at];
IF Object_ID('dbo.lLE_teaches_RO_in_TS_at', 'V') IS NOT NULL
DROP VIEW [dbo].[lLE_teaches_RO_in_TS_at];
GO
-- Latest perspective -------------------------------------------------------------------------------------------------
-- lLE_teaches_RO_in_TS_at viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[lLE_teaches_RO_in_TS_at] WITH SCHEMABINDING AS
SELECT
    tie.Metadata_LE_teaches_RO_in_TS_at,
    tie.LE_teaches_RO_in_TS_at_ChangedAt,
    tie.LE_ID_teaches,
    tie.RO_ID_in,
    tie.TS_ID_at
FROM
    [dbo].[LE_teaches_RO_in_TS_at] tie
WHERE
    tie.LE_teaches_RO_in_TS_at_ChangedAt = (
        SELECT
            max(sub.LE_teaches_RO_in_TS_at_ChangedAt)
        FROM
            [dbo].[LE_teaches_RO_in_TS_at] sub
        WHERE
            sub.RO_ID_in = tie.RO_ID_in
        AND
            sub.TS_ID_at = tie.TS_ID_at
   );
GO
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-- pLE_teaches_RO_in_TS_at viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[pLE_teaches_RO_in_TS_at] (
    @changingTimepoint datetime2
)
RETURNS TABLE WITH SCHEMABINDING AS RETURN
SELECT
    tie.Metadata_LE_teaches_RO_in_TS_at,
    tie.LE_teaches_RO_in_TS_at_ChangedAt,
    tie.LE_ID_teaches,
    tie.RO_ID_in,
    tie.TS_ID_at
FROM
    [dbo].[LE_teaches_RO_in_TS_at] tie
WHERE
    tie.LE_teaches_RO_in_TS_at_ChangedAt = (
        SELECT
            max(sub.LE_teaches_RO_in_TS_at_ChangedAt)
        FROM
            [dbo].[LE_teaches_RO_in_TS_at] sub
        WHERE
            sub.RO_ID_in = tie.RO_ID_in
        AND
            sub.TS_ID_at = tie.TS_ID_at
        AND
            sub.LE_teaches_RO_in_TS_at_ChangedAt <= @changingTimepoint
   );
GO
-- Now perspective ----------------------------------------------------------------------------------------------------
-- nLE_teaches_RO_in_TS_at viewed as it currently is (cannot include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[nLE_teaches_RO_in_TS_at]
AS
SELECT
    *
FROM
    [dbo].[pLE_teaches_RO_in_TS_at](sysdatetime());
GO
-- Difference perspective ---------------------------------------------------------------------------------------------
-- dLE_teaches_RO_in_TS_at showing all differences between the given timepoints
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[dLE_teaches_RO_in_TS_at] (
    @intervalStart datetime2,
    @intervalEnd datetime2
)
RETURNS TABLE AS RETURN
SELECT
    tie.Metadata_LE_teaches_RO_in_TS_at,
    tie.LE_teaches_RO_in_TS_at_ChangedAt,
    tie.LE_ID_teaches,
    tie.RO_ID_in,
    tie.TS_ID_at
FROM
    [dbo].[LE_teaches_RO_in_TS_at] tie
WHERE
    tie.LE_teaches_RO_in_TS_at_ChangedAt BETWEEN @intervalStart AND @intervalEnd;
GO
-- Drop perspectives --------------------------------------------------------------------------------------------------
IF Object_ID('dbo.dLE_mentors_LE_mentoredBy', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[dLE_mentors_LE_mentoredBy];
IF Object_ID('dbo.nLE_mentors_LE_mentoredBy', 'V') IS NOT NULL
DROP VIEW [dbo].[nLE_mentors_LE_mentoredBy];
IF Object_ID('dbo.pLE_mentors_LE_mentoredBy', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[pLE_mentors_LE_mentoredBy];
IF Object_ID('dbo.lLE_mentors_LE_mentoredBy', 'V') IS NOT NULL
DROP VIEW [dbo].[lLE_mentors_LE_mentoredBy];
GO
-- Latest perspective -------------------------------------------------------------------------------------------------
-- lLE_mentors_LE_mentoredBy viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[lLE_mentors_LE_mentoredBy] WITH SCHEMABINDING AS
SELECT
    tie.Metadata_LE_mentors_LE_mentoredBy,
    tie.LE_ID_mentors,
    tie.LE_ID_mentoredBy
FROM
    [dbo].[LE_mentors_LE_mentoredBy] tie;
GO
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-- pLE_mentors_LE_mentoredBy viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[pLE_mentors_LE_mentoredBy] (
    @changingTimepoint datetime2
)
RETURNS TABLE WITH SCHEMABINDING AS RETURN
SELECT
    tie.Metadata_LE_mentors_LE_mentoredBy,
    tie.LE_ID_mentors,
    tie.LE_ID_mentoredBy
FROM
    [dbo].[LE_mentors_LE_mentoredBy] tie;
GO
-- Now perspective ----------------------------------------------------------------------------------------------------
-- nLE_mentors_LE_mentoredBy viewed as it currently is (cannot include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[nLE_mentors_LE_mentoredBy]
AS
SELECT
    *
FROM
    [dbo].[pLE_mentors_LE_mentoredBy](sysdatetime());
GO
-- Drop perspectives --------------------------------------------------------------------------------------------------
IF Object_ID('dbo.dLC_about_TS_at', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[dLC_about_TS_at];
IF Object_ID('dbo.nLC_about_TS_at', 'V') IS NOT NULL
DROP VIEW [dbo].[nLC_about_TS_at];
IF Object_ID('dbo.pLC_about_TS_at', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[pLC_about_TS_at];
IF Object_ID('dbo.lLC_about_TS_at', 'V') IS NOT NULL
DROP VIEW [dbo].[lLC_about_TS_at];
GO
-- Latest perspective -------------------------------------------------------------------------------------------------
-- lLC_about_TS_at viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[lLC_about_TS_at] WITH SCHEMABINDING AS
SELECT
    tie.Metadata_LC_about_TS_at,
    tie.LC_ID_about,
    tie.TS_ID_at
FROM
    [dbo].[LC_about_TS_at] tie;
GO
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-- pLC_about_TS_at viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[pLC_about_TS_at] (
    @changingTimepoint datetime2
)
RETURNS TABLE WITH SCHEMABINDING AS RETURN
SELECT
    tie.Metadata_LC_about_TS_at,
    tie.LC_ID_about,
    tie.TS_ID_at
FROM
    [dbo].[LC_about_TS_at] tie;
GO
-- Now perspective ----------------------------------------------------------------------------------------------------
-- nLC_about_TS_at viewed as it currently is (cannot include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[nLC_about_TS_at]
AS
SELECT
    *
FROM
    [dbo].[pLC_about_TS_at](sysdatetime());
GO
