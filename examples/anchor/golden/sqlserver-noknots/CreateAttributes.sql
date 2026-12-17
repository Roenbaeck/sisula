-- ATTRIBUTES (UNIFIED FOR ANCHORS AND NEXUSES) ---------------------------------------------------------------------
--
-- Attributes are mutable properties attached to either anchors or nexuses.
-- Flavors: static, historized, knotted static, knotted historized.
-- This unified script creates all attribute tables using the global attribute iterator.
--
-- Static attribute table --------------------------------------------------------------------------------------------
-- LC_NOT_Lecture_Note table (on LC_Lecture)
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo.LC_NOT_Lecture_Note', 'U') IS NULL
CREATE TABLE [dbo].[LC_NOT_Lecture_Note] (
    LC_NOT_LC_ID int not null,
    LC_NOT_Lecture_Note nvarchar(42) not null,
    Metadata_LC_NOT int not null,
    constraint fkLC_NOT_Lecture_Note foreign key (
        LC_NOT_LC_ID
    ) references [dbo].[LC_Lecture](LC_ID),
    constraint pkLC_NOT_Lecture_Note primary key (
        LC_NOT_LC_ID asc
    )
);
GO
-- Static attribute table --------------------------------------------------------------------------------------------
-- LE_NAM_Lecturer_Name table (on LE_Lecturer)
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo.LE_NAM_Lecturer_Name', 'U') IS NULL
CREATE TABLE [dbo].[LE_NAM_Lecturer_Name] (
    LE_NAM_LE_ID int not null,
    LE_NAM_Lecturer_Name nvarchar(42) not null,
    Metadata_LE_NAM int not null,
    constraint fkLE_NAM_Lecturer_Name foreign key (
        LE_NAM_LE_ID
    ) references [dbo].[LE_Lecturer](LE_ID),
    constraint pkLE_NAM_Lecturer_Name primary key (
        LE_NAM_LE_ID asc
    )
);
GO
-- Historized attribute table ----------------------------------------------------------------------------------------
-- LE_TIT_Lecturer_Title table (on LE_Lecturer)
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo.LE_TIT_Lecturer_Title', 'U') IS NULL
CREATE TABLE [dbo].[LE_TIT_Lecturer_Title] (
    LE_TIT_LE_ID int not null,
    LE_TIT_Lecturer_Title nvarchar(42) not null,
    LE_TIT_ChangedAt datetime2 not null,
    Metadata_LE_TIT int not null,
    constraint fkLE_TIT_Lecturer_Title foreign key (
        LE_TIT_LE_ID
    ) references [dbo].[LE_Lecturer](LE_ID),
    constraint pkLE_TIT_Lecturer_Title primary key (
        LE_TIT_LE_ID asc,
        LE_TIT_ChangedAt desc
    )
);
GO
-- Static attribute table --------------------------------------------------------------------------------------------
-- RO_NAM_Room_Name table (on RO_Room)
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo.RO_NAM_Room_Name', 'U') IS NULL
CREATE TABLE [dbo].[RO_NAM_Room_Name] (
    RO_NAM_RO_ID int not null,
    RO_NAM_Room_Name nvarchar(42) not null,
    Metadata_RO_NAM int not null,
    constraint fkRO_NAM_Room_Name foreign key (
        RO_NAM_RO_ID
    ) references [dbo].[RO_Room](RO_ID),
    constraint pkRO_NAM_Room_Name primary key (
        RO_NAM_RO_ID asc
    )
);
GO
-- Static attribute table --------------------------------------------------------------------------------------------
-- TS_NAM_TimeSlot_Name table (on TS_TimeSlot)
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo.TS_NAM_TimeSlot_Name', 'U') IS NULL
CREATE TABLE [dbo].[TS_NAM_TimeSlot_Name] (
    TS_NAM_TS_ID int not null,
    TS_NAM_TimeSlot_Name nvarchar(42) not null,
    Metadata_TS_NAM int not null,
    constraint fkTS_NAM_TimeSlot_Name foreign key (
        TS_NAM_TS_ID
    ) references [dbo].[TS_TimeSlot](TS_ID),
    constraint pkTS_NAM_TimeSlot_Name primary key (
        TS_NAM_TS_ID asc
    )
);
GO
