-- ANCHOR TEMPORAL BUSINESS PERSPECTIVES ------------------------------------------------------------------------------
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
-- prepended-EQ perspectives are provided in order to select a specific equivalent.
--
-- @equivalent the equivalent for which to retrieve data
--
-- Latest perspective -------------------------------------------------------------------------------------------------
-- Latest_Lecturer viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[Latest_Lecturer] AS
SELECT
    [LE].LE_ID as [Lecturer_Id],
    [LE].LE_NAM_Lecturer_Name as [Name],
    [LE].LE_TIT_Lecturer_Title as [Title]
FROM
    [dbo].[lLE_Lecturer] [LE];
GO
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-- Point_Lecturer viewed as it was on the given timepoint
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[Point_Lecturer] (
    @changingTimepoint datetime2
)
RETURNS TABLE AS RETURN
SELECT
    [LE].LE_ID as [Lecturer_Id],
    [LE].LE_NAM_Lecturer_Name as [Name],
    [LE].LE_TIT_Lecturer_Title as [Title]
FROM
    [dbo].[pLE_Lecturer](@changingTimepoint) [LE]
GO
-- Now perspective ----------------------------------------------------------------------------------------------------
-- Current_Lecturer viewed as it currently is (cannot include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[Current_Lecturer]
AS
SELECT
    *
FROM
    [dbo].[Point_Lecturer](sysdatetime());
GO
-- Difference perspective ---------------------------------------------------------------------------------------------
-- Difference_Lecturer showing all differences between the given timepoints and optionally for a subset of attributes
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[Difference_Lecturer] (
    @intervalStart datetime2,
    @intervalEnd datetime2,
    @selection varchar(max) = null
)
RETURNS TABLE AS RETURN
SELECT
    timepoints.[Time_of_Change],
    timepoints.[Subject_of_Change],
    [pLE].*
FROM (
    SELECT DISTINCT
        LE_TIT_LE_ID AS LE_ID,
        LE_TIT_ChangedAt AS [Time_of_Change],
        'Title' AS [Subject_of_Change]
    FROM
        [dbo].[LE_TIT_Lecturer_Title]
    WHERE
        (@selection is null OR @selection like '%TIT%')
    AND
        LE_TIT_ChangedAt BETWEEN @intervalStart AND @intervalEnd
) timepoints
CROSS APPLY
    [dbo].[Point_Lecturer](timepoints.[Time_of_Change]) [pLE]
WHERE
    [pLE].Lecturer_Id = timepoints.LE_ID;
GO
-- Latest perspective -------------------------------------------------------------------------------------------------
-- Latest_Room viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[Latest_Room] AS
SELECT
    [RO].RO_ID as [Room_Id],
    [RO].RO_NAM_Room_Name as [Name]
FROM
    [dbo].[lRO_Room] [RO];
GO
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-- Point_Room viewed as it was on the given timepoint
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[Point_Room] (
    @changingTimepoint datetime2
)
RETURNS TABLE AS RETURN
SELECT
    [RO].RO_ID as [Room_Id],
    [RO].RO_NAM_Room_Name as [Name]
FROM
    [dbo].[pRO_Room](@changingTimepoint) [RO]
GO
-- Now perspective ----------------------------------------------------------------------------------------------------
-- Current_Room viewed as it currently is (cannot include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[Current_Room]
AS
SELECT
    *
FROM
    [dbo].[Point_Room](sysdatetime());
GO
-- Latest perspective -------------------------------------------------------------------------------------------------
-- Latest_TimeSlot viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[Latest_TimeSlot] AS
SELECT
    [TS].TS_ID as [TimeSlot_Id],
    [TS].TS_NAM_TimeSlot_Name as [Name]
FROM
    [dbo].[lTS_TimeSlot] [TS];
GO
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-- Point_TimeSlot viewed as it was on the given timepoint
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[Point_TimeSlot] (
    @changingTimepoint datetime2
)
RETURNS TABLE AS RETURN
SELECT
    [TS].TS_ID as [TimeSlot_Id],
    [TS].TS_NAM_TimeSlot_Name as [Name]
FROM
    [dbo].[pTS_TimeSlot](@changingTimepoint) [TS]
GO
-- Now perspective ----------------------------------------------------------------------------------------------------
-- Current_TimeSlot viewed as it currently is (cannot include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[Current_TimeSlot]
AS
SELECT
    *
FROM
    [dbo].[Point_TimeSlot](sysdatetime());
GO
