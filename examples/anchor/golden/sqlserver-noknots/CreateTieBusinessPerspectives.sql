-- TIE TEMPORAL BUSINESS PERSPECTIVES ---------------------------------------------------------------------------------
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
-- Latest perspective -------------------------------------------------------------------------------------------------
-- Latest_Lecturer_teaches_Room_in_TimeSlot_at viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[Latest_Lecturer_teaches_Room_in_TimeSlot_at] AS
SELECT
    tie.LE_ID_teaches as [Lecturer_teaches_Id],
    tie.RO_ID_in as [Room_in_Id],
    tie.TS_ID_at as [TimeSlot_at_Id]
FROM
    [dbo].[lLE_teaches_RO_in_TS_at] tie;
GO
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-- Point_Lecturer_teaches_Room_in_TimeSlot_at viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[Point_Lecturer_teaches_Room_in_TimeSlot_at] (
    @changingTimepoint datetime2
)
RETURNS TABLE AS RETURN
SELECT
    tie.LE_ID_teaches as [Lecturer_teaches_Id],
    tie.RO_ID_in as [Room_in_Id],
    tie.TS_ID_at as [TimeSlot_at_Id]
FROM
    [dbo].[pLE_teaches_RO_in_TS_at](@changingTimepoint) tie
GO
-- Now perspective ----------------------------------------------------------------------------------------------------
-- Current_Lecturer_teaches_Room_in_TimeSlot_at viewed as it currently is (cannot include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[Current_Lecturer_teaches_Room_in_TimeSlot_at]
AS
SELECT
    *
FROM
    [dbo].[Point_Lecturer_teaches_Room_in_TimeSlot_at](sysdatetime());
GO
-- Difference perspective ---------------------------------------------------------------------------------------------
-- Difference_Lecturer_teaches_Room_in_TimeSlot_at showing all differences between the given timepoints
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[Difference_Lecturer_teaches_Room_in_TimeSlot_at] (
    @intervalStart datetime2,
    @intervalEnd datetime2
)
RETURNS TABLE AS RETURN
SELECT
    tie.LE_teaches_RO_in_TS_at_ChangedAt as [Time_of_Change],
    tie.LE_ID_teaches as [Lecturer_teaches_Id],
    tie.RO_ID_in as [Room_in_Id],
    tie.TS_ID_at as [TimeSlot_at_Id]
FROM
    [dbo].[dLE_teaches_RO_in_TS_at](@intervalStart, @intervalEnd) tie;
GO
-- Latest perspective -------------------------------------------------------------------------------------------------
-- Latest_Lecturer_mentors_Lecturer_mentoredBy viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[Latest_Lecturer_mentors_Lecturer_mentoredBy] AS
SELECT
    tie.LE_ID_mentors as [Lecturer_mentors_Id],
    tie.LE_ID_mentoredBy as [Lecturer_mentoredBy_Id]
FROM
    [dbo].[lLE_mentors_LE_mentoredBy] tie;
GO
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-- Point_Lecturer_mentors_Lecturer_mentoredBy viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[Point_Lecturer_mentors_Lecturer_mentoredBy] (
    @changingTimepoint datetime2
)
RETURNS TABLE AS RETURN
SELECT
    tie.LE_ID_mentors as [Lecturer_mentors_Id],
    tie.LE_ID_mentoredBy as [Lecturer_mentoredBy_Id]
FROM
    [dbo].[pLE_mentors_LE_mentoredBy](@changingTimepoint) tie
GO
-- Now perspective ----------------------------------------------------------------------------------------------------
-- Current_Lecturer_mentors_Lecturer_mentoredBy viewed as it currently is (cannot include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[Current_Lecturer_mentors_Lecturer_mentoredBy]
AS
SELECT
    *
FROM
    [dbo].[Point_Lecturer_mentors_Lecturer_mentoredBy](sysdatetime());
GO
-- Latest perspective -------------------------------------------------------------------------------------------------
-- Latest_about_Unknown_TimeSlot_at viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[Latest_about_Unknown_TimeSlot_at] AS
SELECT
    tie.LC_ID_about as [about_Unknown_Id],
    tie.TS_ID_at as [TimeSlot_at_Id]
FROM
    [dbo].[lLC_about_TS_at] tie;
GO
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-- Point_about_Unknown_TimeSlot_at viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[Point_about_Unknown_TimeSlot_at] (
    @changingTimepoint datetime2
)
RETURNS TABLE AS RETURN
SELECT
    tie.LC_ID_about as [about_Unknown_Id],
    tie.TS_ID_at as [TimeSlot_at_Id]
FROM
    [dbo].[pLC_about_TS_at](@changingTimepoint) tie
GO
-- Now perspective ----------------------------------------------------------------------------------------------------
-- Current_about_Unknown_TimeSlot_at viewed as it currently is (cannot include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[Current_about_Unknown_TimeSlot_at]
AS
SELECT
    *
FROM
    [dbo].[Point_about_Unknown_TimeSlot_at](sysdatetime());
GO
