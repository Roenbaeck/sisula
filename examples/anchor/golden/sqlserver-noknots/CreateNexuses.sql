-- NEXUSES -----------------------------------------------------------------------------------------------------------
--
-- Nexuses (event-like constructs) store identities of composite event instances and are immutable.
-- (Attribute tables moved to CreateAttributes.js.)
--
-- Nexus table -------------------------------------------------------------------------------------------------------
-- LC_Lecture table (with 1 attributes and 2 roles)
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo.LC_Lecture', 'U') IS NULL
CREATE TABLE [dbo].[LC_Lecture] (
    LC_ID int IDENTITY(1,1) not null,
    LE_ID_givenBy int not null,
    RO_ID_heldIn int not null,
    constraint LC_Lecture_fkLE_givenBy foreign key (
        LE_ID_givenBy
    ) references [dbo].[LE_Lecturer](LE_ID),
    constraint LC_Lecture_fkRO_heldIn foreign key (
        RO_ID_heldIn
    ) references [dbo].[RO_Room](RO_ID),
    Metadata_LC int not null,
    constraint pkLC_Lecture primary key (
        LC_ID asc
    )
);
GO
