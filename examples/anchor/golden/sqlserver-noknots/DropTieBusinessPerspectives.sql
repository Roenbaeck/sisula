-- TIE TEMPORAL BUSINESS PERSPECTIVES ---------------------------------------------------------------------------------
--
-- Drop perspectives --------------------------------------------------------------------------------------------------
IF Object_ID('dbo.Difference_Lecturer_teaches_Room_in_TimeSlot_at', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[Difference_Lecturer_teaches_Room_in_TimeSlot_at];
IF Object_ID('dbo.Current_Lecturer_teaches_Room_in_TimeSlot_at', 'V') IS NOT NULL
DROP VIEW [dbo].[Current_Lecturer_teaches_Room_in_TimeSlot_at];
IF Object_ID('dbo.Point_Lecturer_teaches_Room_in_TimeSlot_at', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[Point_Lecturer_teaches_Room_in_TimeSlot_at];
IF Object_ID('dbo.Latest_Lecturer_teaches_Room_in_TimeSlot_at', 'V') IS NOT NULL
DROP VIEW [dbo].[Latest_Lecturer_teaches_Room_in_TimeSlot_at];
GO
-- Drop perspectives --------------------------------------------------------------------------------------------------
IF Object_ID('dbo.Difference_Lecturer_mentors_Lecturer_mentoredBy', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[Difference_Lecturer_mentors_Lecturer_mentoredBy];
IF Object_ID('dbo.Current_Lecturer_mentors_Lecturer_mentoredBy', 'V') IS NOT NULL
DROP VIEW [dbo].[Current_Lecturer_mentors_Lecturer_mentoredBy];
IF Object_ID('dbo.Point_Lecturer_mentors_Lecturer_mentoredBy', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[Point_Lecturer_mentors_Lecturer_mentoredBy];
IF Object_ID('dbo.Latest_Lecturer_mentors_Lecturer_mentoredBy', 'V') IS NOT NULL
DROP VIEW [dbo].[Latest_Lecturer_mentors_Lecturer_mentoredBy];
GO
-- Drop perspectives --------------------------------------------------------------------------------------------------
IF Object_ID('dbo.Difference_about_Unknown_TimeSlot_at', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[Difference_about_Unknown_TimeSlot_at];
IF Object_ID('dbo.Current_about_Unknown_TimeSlot_at', 'V') IS NOT NULL
DROP VIEW [dbo].[Current_about_Unknown_TimeSlot_at];
IF Object_ID('dbo.Point_about_Unknown_TimeSlot_at', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[Point_about_Unknown_TimeSlot_at];
IF Object_ID('dbo.Latest_about_Unknown_TimeSlot_at', 'V') IS NOT NULL
DROP VIEW [dbo].[Latest_about_Unknown_TimeSlot_at];
GO
