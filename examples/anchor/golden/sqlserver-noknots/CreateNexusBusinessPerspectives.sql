-- NEXUS TEMPORAL BUSINESS PERSPECTIVES -----------------------------------------------------------------------------
--
-- These views and functions provide business friendly temporal perspectives over each nexus
-- paralleling the anchor and tie business perspectives. A nexus base row is immutable; only
-- its historized attributes vary over time. Roles (anchor/nexus/knot foreign keys) project
-- as business columns without historization logic.
--
-- Four base perspectives: Latest_, Point_, Difference_, Current_ (l / p / d / n)
-- Under equivalence: EQ_Latest_, EQ_Point_, EQ_Difference_, EQ_Current_ (el / ep / ed / en)
--
-- @changingTimepoint point in changing time for point-in-time functions
-- @intervalStart interval start (difference)
-- @intervalEnd interval end (difference)
-- @selection list of attribute mnemonics to filter differences (null = all)
-- @equivalent equivalence key (equivalence variants)
--
-- Generation is skipped for nexuses without attributes to avoid trivial duplication of the base table.
-- Knot value columns respect schema.KNOT_ALIASES for presentable naming; both alias and knot value
-- are exposed analogous to anchor business perspectives when aliases are disabled.
--
-- Latest perspective ------------------------------------------------------------------------------------------------
-- Latest_Lecture viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[Latest_Lecture] AS
SELECT
    [LC].LC_ID as [Lecture_Id],
    [LC].LE_ID_givenBy as [Lecturer_givenBy_Id],
    [LC].RO_ID_heldIn as [Room_heldIn_Id],
    [LC].LC_NOT_Lecture_Note as [Note]
FROM
    [dbo].[lLC_Lecture] [LC];
GO
-- Point-in-time perspective -----------------------------------------------------------------------------------------
-- Point_Lecture viewed as it was on the given timepoint
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[Point_Lecture] (
    @changingTimepoint datetime2
)
RETURNS TABLE AS RETURN
SELECT
    [LC].LC_ID as [Lecture_Id],
    [LC].LE_ID_givenBy as [Lecturer_givenBy_Id],
    [LC].RO_ID_heldIn as [Room_heldIn_Id],
    [LC].LC_NOT_Lecture_Note as [Note]
FROM
    [dbo].[pLC_Lecture](@changingTimepoint) [LC]
GO
-- Now perspective ---------------------------------------------------------------------------------------------------
-- Current_Lecture viewed as it currently is (cannot include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[Current_Lecture]
AS
SELECT
    *
FROM
    [dbo].[Point_Lecture](sysdatetime());
GO
