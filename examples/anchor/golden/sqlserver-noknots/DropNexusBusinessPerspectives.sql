-- NEXUS TEMPORAL BUSINESS PERSPECTIVES -----------------------------------------------------------------------------
--
-- Drop perspectives -------------------------------------------------------------------------------------------------
IF Object_ID('dbo.Difference_Lecture', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[Difference_Lecture];
IF Object_ID('dbo.Current_Lecture', 'V') IS NOT NULL
DROP VIEW [dbo].[Current_Lecture];
IF Object_ID('dbo.Point_Lecture', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[Point_Lecture];
IF Object_ID('dbo.Latest_Lecture', 'V') IS NOT NULL
DROP VIEW [dbo].[Latest_Lecture];
GO
