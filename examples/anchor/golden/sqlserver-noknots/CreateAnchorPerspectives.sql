-- ANCHOR TEMPORAL PERSPECTIVES ---------------------------------------------------------------------------------------
--
-- These table valued functions simplify temporal querying by providing a temporal
-- perspective of each anchor. There are four types of perspectives: latest,
-- point-in-time, difference, and now. They also denormalize the anchor, its attributes,
-- and referenced knots from sixth to third normal form.
--
-- The latest perspective shows the latest available information for each anchor.
-- The now perspective shows the information as it is right now.
-- The point-in-time perspective lets you travel through the information to the given timepoint.
--
-- @changingTimepoint the point in changing time to travel to
--
-- The difference perspective shows changes between the two given timepoints, and for
-- changes in all or a selection of attributes.
--
-- @intervalStart the start of the interval for finding changes
-- @intervalEnd the end of the interval for finding changes
-- @selection a list of mnemonics for tracked attributes, ie 'MNE MON ICS', or null for all
--
-- Under equivalence all these views default to equivalent = 0, however, corresponding
-- prepended-e perspectives are provided in order to select a specific equivalent.
--
-- @equivalent the equivalent for which to retrieve data
--
-- Drop perspectives --------------------------------------------------------------------------------------------------
IF Object_ID('dbo.dLE_Lecturer', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[dLE_Lecturer];
IF Object_ID('dbo.nLE_Lecturer', 'V') IS NOT NULL
DROP VIEW [dbo].[nLE_Lecturer];
IF Object_ID('dbo.pLE_Lecturer', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[pLE_Lecturer];
IF Object_ID('dbo.lLE_Lecturer', 'V') IS NOT NULL
DROP VIEW [dbo].[lLE_Lecturer];
GO
-- Latest perspective -------------------------------------------------------------------------------------------------
-- lLE_Lecturer viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[lLE_Lecturer] WITH SCHEMABINDING AS
SELECT
    [LE].LE_ID,
    [LE].Metadata_LE,
    [NAM].LE_NAM_LE_ID,
    [NAM].Metadata_LE_NAM,
    [NAM].LE_NAM_Lecturer_Name,
    [TIT].LE_TIT_LE_ID,
    [TIT].Metadata_LE_TIT,
    [TIT].LE_TIT_ChangedAt,
    [TIT].LE_TIT_Lecturer_Title
FROM
    [dbo].[LE_Lecturer] [LE]
LEFT JOIN
    [dbo].[LE_NAM_Lecturer_Name] [NAM]
ON
    [NAM].LE_NAM_LE_ID = [LE].LE_ID
LEFT JOIN
    [dbo].[LE_TIT_Lecturer_Title] [TIT]
ON
    [TIT].LE_TIT_LE_ID = [LE].LE_ID
AND
    [TIT].LE_TIT_ChangedAt = (
        SELECT
            max(sub.LE_TIT_ChangedAt)
        FROM
            [dbo].[LE_TIT_Lecturer_Title] sub
        WHERE
            sub.LE_TIT_LE_ID = [LE].LE_ID
   );
GO
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-- pLE_Lecturer viewed as it was on the given timepoint
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[pLE_Lecturer] (
    @changingTimepoint datetime2
)
RETURNS TABLE WITH SCHEMABINDING AS RETURN
SELECT
    [LE].LE_ID,
    [LE].Metadata_LE,
    [NAM].LE_NAM_LE_ID,
    [NAM].Metadata_LE_NAM,
    [NAM].LE_NAM_Lecturer_Name,
    [TIT].LE_TIT_LE_ID,
    [TIT].Metadata_LE_TIT,
    [TIT].LE_TIT_ChangedAt,
    [TIT].LE_TIT_Lecturer_Title
FROM
    [dbo].[LE_Lecturer] [LE]
LEFT JOIN
    [dbo].[LE_NAM_Lecturer_Name] [NAM]
ON
    [NAM].LE_NAM_LE_ID = [LE].LE_ID
LEFT JOIN
    [dbo].[rLE_TIT_Lecturer_Title](@changingTimepoint) [TIT]
ON
    [TIT].LE_TIT_LE_ID = [LE].LE_ID
AND
    [TIT].LE_TIT_ChangedAt = (
        SELECT
            max(sub.LE_TIT_ChangedAt)
        FROM
            [dbo].[rLE_TIT_Lecturer_Title](@changingTimepoint) sub
        WHERE
            sub.LE_TIT_LE_ID = [LE].LE_ID
   );
GO
-- Now perspective ----------------------------------------------------------------------------------------------------
-- nLE_Lecturer viewed as it currently is (cannot include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[nLE_Lecturer]
AS
SELECT
    *
FROM
    [dbo].[pLE_Lecturer](sysdatetime());
GO
-- Difference perspective ---------------------------------------------------------------------------------------------
-- dLE_Lecturer showing all differences between the given timepoints and optionally for a subset of attributes
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[dLE_Lecturer] (
    @intervalStart datetime2,
    @intervalEnd datetime2,
    @selection varchar(max) = null
)
RETURNS TABLE AS RETURN
SELECT
    timepoints.inspectedTimepoint,
    timepoints.mnemonic,
    [pLE].*
FROM (
    SELECT DISTINCT
        LE_TIT_LE_ID AS LE_ID,
        LE_TIT_ChangedAt AS inspectedTimepoint,
        'TIT' AS mnemonic
    FROM
        [dbo].[LE_TIT_Lecturer_Title]
    WHERE
        (@selection is null OR @selection like '%TIT%')
    AND
        LE_TIT_ChangedAt BETWEEN @intervalStart AND @intervalEnd
) timepoints
CROSS APPLY
    [dbo].[pLE_Lecturer](timepoints.inspectedTimepoint) [pLE]
WHERE
    [pLE].LE_ID = timepoints.LE_ID;
GO
-- Drop perspectives --------------------------------------------------------------------------------------------------
IF Object_ID('dbo.dRO_Room', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[dRO_Room];
IF Object_ID('dbo.nRO_Room', 'V') IS NOT NULL
DROP VIEW [dbo].[nRO_Room];
IF Object_ID('dbo.pRO_Room', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[pRO_Room];
IF Object_ID('dbo.lRO_Room', 'V') IS NOT NULL
DROP VIEW [dbo].[lRO_Room];
GO
-- Latest perspective -------------------------------------------------------------------------------------------------
-- lRO_Room viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[lRO_Room] WITH SCHEMABINDING AS
SELECT
    [RO].RO_ID,
    [RO].Metadata_RO,
    [NAM].RO_NAM_RO_ID,
    [NAM].Metadata_RO_NAM,
    [NAM].RO_NAM_Room_Name
FROM
    [dbo].[RO_Room] [RO]
LEFT JOIN
    [dbo].[RO_NAM_Room_Name] [NAM]
ON
    [NAM].RO_NAM_RO_ID = [RO].RO_ID;
GO
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-- pRO_Room viewed as it was on the given timepoint
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[pRO_Room] (
    @changingTimepoint datetime2
)
RETURNS TABLE WITH SCHEMABINDING AS RETURN
SELECT
    [RO].RO_ID,
    [RO].Metadata_RO,
    [NAM].RO_NAM_RO_ID,
    [NAM].Metadata_RO_NAM,
    [NAM].RO_NAM_Room_Name
FROM
    [dbo].[RO_Room] [RO]
LEFT JOIN
    [dbo].[RO_NAM_Room_Name] [NAM]
ON
    [NAM].RO_NAM_RO_ID = [RO].RO_ID;
GO
-- Now perspective ----------------------------------------------------------------------------------------------------
-- nRO_Room viewed as it currently is (cannot include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[nRO_Room]
AS
SELECT
    *
FROM
    [dbo].[pRO_Room](sysdatetime());
GO
-- Drop perspectives --------------------------------------------------------------------------------------------------
IF Object_ID('dbo.dTS_TimeSlot', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[dTS_TimeSlot];
IF Object_ID('dbo.nTS_TimeSlot', 'V') IS NOT NULL
DROP VIEW [dbo].[nTS_TimeSlot];
IF Object_ID('dbo.pTS_TimeSlot', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[pTS_TimeSlot];
IF Object_ID('dbo.lTS_TimeSlot', 'V') IS NOT NULL
DROP VIEW [dbo].[lTS_TimeSlot];
GO
-- Latest perspective -------------------------------------------------------------------------------------------------
-- lTS_TimeSlot viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[lTS_TimeSlot] WITH SCHEMABINDING AS
SELECT
    [TS].TS_ID,
    [TS].Metadata_TS,
    [NAM].TS_NAM_TS_ID,
    [NAM].Metadata_TS_NAM,
    [NAM].TS_NAM_TimeSlot_Name
FROM
    [dbo].[TS_TimeSlot] [TS]
LEFT JOIN
    [dbo].[TS_NAM_TimeSlot_Name] [NAM]
ON
    [NAM].TS_NAM_TS_ID = [TS].TS_ID;
GO
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-- pTS_TimeSlot viewed as it was on the given timepoint
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[pTS_TimeSlot] (
    @changingTimepoint datetime2
)
RETURNS TABLE WITH SCHEMABINDING AS RETURN
SELECT
    [TS].TS_ID,
    [TS].Metadata_TS,
    [NAM].TS_NAM_TS_ID,
    [NAM].Metadata_TS_NAM,
    [NAM].TS_NAM_TimeSlot_Name
FROM
    [dbo].[TS_TimeSlot] [TS]
LEFT JOIN
    [dbo].[TS_NAM_TimeSlot_Name] [NAM]
ON
    [NAM].TS_NAM_TS_ID = [TS].TS_ID;
GO
-- Now perspective ----------------------------------------------------------------------------------------------------
-- nTS_TimeSlot viewed as it currently is (cannot include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[nTS_TimeSlot]
AS
SELECT
    *
FROM
    [dbo].[pTS_TimeSlot](sysdatetime());
GO
