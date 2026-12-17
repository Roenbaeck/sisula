-- ANCHORS -----------------------------------------------------------------------------------------------------------
--
-- Anchors store the identities of entities and are immutable.
-- (Attribute tables moved to CreateAttributes.js.)
--
-- Anchor table -------------------------------------------------------------------------------------------------------
-- LE_Lecturer table (with 2 attributes)
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo.LE_Lecturer', 'U') IS NULL
CREATE TABLE [dbo].[LE_Lecturer] (
    LE_ID int IDENTITY(1,1) not null,
    Metadata_LE int not null,
    constraint pkLE_Lecturer primary key (
        LE_ID asc
    )
);
GO
-- Anchor table -------------------------------------------------------------------------------------------------------
-- RO_Room table (with 1 attributes)
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo.RO_Room', 'U') IS NULL
CREATE TABLE [dbo].[RO_Room] (
    RO_ID int IDENTITY(1,1) not null,
    Metadata_RO int not null,
    constraint pkRO_Room primary key (
        RO_ID asc
    )
);
GO
-- Anchor table -------------------------------------------------------------------------------------------------------
-- TS_TimeSlot table (with 1 attributes)
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo.TS_TimeSlot', 'U') IS NULL
CREATE TABLE [dbo].[TS_TimeSlot] (
    TS_ID int IDENTITY(1,1) not null,
    Metadata_TS int not null,
    constraint pkTS_TimeSlot primary key (
        TS_ID asc
    )
);
GO
