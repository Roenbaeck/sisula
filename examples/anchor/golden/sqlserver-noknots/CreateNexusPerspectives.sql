-- NEXUS TEMPORAL PERSPECTIVES --------------------------------------------------------------------------------------
--
-- These views and table valued functions provide temporal perspectives over each nexus,
-- denormalizing the nexus, its adjoined attributes, and any referenced knots (both from
-- roles and from knotted attributes) from sixth to third normal form.
--
-- Four types of perspectives are provided (mirroring anchors):
-- latest (l), point-in-time (p), difference (d), and now (n).
-- Under equivalence, corresponding e-prefixed variants (el, ep, ed, en) are generated.
--
-- The nexus base row is immutable; only its historized attributes change over time. Roles
-- (anchor/nexus/knot foreign keys stored in the base nexus table) are therefore treated as
-- static within temporal selection logic. Historization logic only applies to historized
-- attributes.
--
-- @changingTimepoint the point in changing time to travel to (for point-in-time functions)
-- @intervalStart the start of the interval for finding changes (difference)
-- @intervalEnd the end of the interval for finding changes (difference)
-- @selection list of mnemonics for tracked attributes, e.g. 'ABC DEF', or null for all (difference)
-- @equivalent the equivalent for which to retrieve data (equivalence variants)
--
-- Perspective generation is skipped for nexuses without attributes (to avoid redundant
-- projections identical to the base nexus table).
--
-- Drop perspectives ------------------------------------------------------------------------------------------------
IF Object_ID('dbo.dLC_Lecture', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[dLC_Lecture];
IF Object_ID('dbo.nLC_Lecture', 'V') IS NOT NULL
DROP VIEW [dbo].[nLC_Lecture];
IF Object_ID('dbo.pLC_Lecture', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[pLC_Lecture];
IF Object_ID('dbo.lLC_Lecture', 'V') IS NOT NULL
DROP VIEW [dbo].[lLC_Lecture];
GO
-- Latest perspective -----------------------------------------------------------------------------------------------
-- lLC_Lecture viewed by the latest available information (may include future versions)
----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[lLC_Lecture] WITH SCHEMABINDING AS
SELECT
    [LC].LC_ID,
    [LC].Metadata_LC,
    [LC].LE_ID_givenBy,
    [LC].RO_ID_heldIn,
    [NOT].LC_NOT_LC_ID,
    [NOT].Metadata_LC_NOT,
    [NOT].LC_NOT_Lecture_Note
FROM
    [dbo].[LC_Lecture] [LC]
LEFT JOIN
    [dbo].[LC_NOT_Lecture_Note] [NOT]
ON
    [NOT].LC_NOT_LC_ID = [LC].LC_ID;
GO
-- Point-in-time perspective -----------------------------------------------------------------------------------------
-- pLC_Lecture viewed as it was on the given timepoint
----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[pLC_Lecture] (
    @changingTimepoint datetime2
)
RETURNS TABLE WITH SCHEMABINDING AS RETURN
SELECT
    [LC].LC_ID,
    [LC].Metadata_LC,
    [LC].LE_ID_givenBy,
    [LC].RO_ID_heldIn,
    [NOT].LC_NOT_LC_ID,
    [NOT].Metadata_LC_NOT,
    [NOT].LC_NOT_Lecture_Note
FROM
    [dbo].[LC_Lecture] [LC]
LEFT JOIN
    [dbo].[LC_NOT_Lecture_Note] [NOT]
ON
    [NOT].LC_NOT_LC_ID = [LC].LC_ID;
GO
-- Now perspective --------------------------------------------------------------------------------------------------
-- nLC_Lecture viewed as it currently is (cannot include future versions)
----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[nLC_Lecture]
AS
SELECT
    *
FROM
    [dbo].[pLC_Lecture](sysdatetime());
GO
