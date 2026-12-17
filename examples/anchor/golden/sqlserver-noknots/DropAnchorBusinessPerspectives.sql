-- ANCHOR TEMPORAL BUSINESS PERSPECTIVES ------------------------------------------------------------------------------
--
-- Drop perspectives --------------------------------------------------------------------------------------------------
IF Object_ID('dbo.Difference_Lecturer', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[Difference_Lecturer];
IF Object_ID('dbo.Current_Lecturer', 'V') IS NOT NULL
DROP VIEW [dbo].[Current_Lecturer];
IF Object_ID('dbo.Point_Lecturer', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[Point_Lecturer];
IF Object_ID('dbo.Latest_Lecturer', 'V') IS NOT NULL
DROP VIEW [dbo].[Latest_Lecturer];
GO
-- Drop perspectives --------------------------------------------------------------------------------------------------
IF Object_ID('dbo.Difference_Room', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[Difference_Room];
IF Object_ID('dbo.Current_Room', 'V') IS NOT NULL
DROP VIEW [dbo].[Current_Room];
IF Object_ID('dbo.Point_Room', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[Point_Room];
IF Object_ID('dbo.Latest_Room', 'V') IS NOT NULL
DROP VIEW [dbo].[Latest_Room];
GO
-- Drop perspectives --------------------------------------------------------------------------------------------------
IF Object_ID('dbo.Difference_TimeSlot', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[Difference_TimeSlot];
IF Object_ID('dbo.Current_TimeSlot', 'V') IS NOT NULL
DROP VIEW [dbo].[Current_TimeSlot];
IF Object_ID('dbo.Point_TimeSlot', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[Point_TimeSlot];
IF Object_ID('dbo.Latest_TimeSlot', 'V') IS NOT NULL
DROP VIEW [dbo].[Latest_TimeSlot];
GO
