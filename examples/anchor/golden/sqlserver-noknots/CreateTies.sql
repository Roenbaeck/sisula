-- TIES ---------------------------------------------------------------------------------------------------------------
--
-- Ties are used to represent relationships between entities.
-- They come in four flavors: static, historized, knotted static, and knotted historized.
-- Ties have cardinality, constraining how members may participate in the relationship.
-- Every entity that is a member in a tie has a specified role in the relationship.
-- Ties must have at least two anchor roles and zero or more knot roles.
--
-- Historized tie table -----------------------------------------------------------------------------------------------
-- LE_teaches_RO_in_TS_at table (having 3 roles)
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo.LE_teaches_RO_in_TS_at', 'U') IS NULL
CREATE TABLE [dbo].[LE_teaches_RO_in_TS_at] (
    LE_ID_teaches int not null,
    RO_ID_in int not null,
    TS_ID_at int not null,
    LE_teaches_RO_in_TS_at_ChangedAt datetime2 not null,
    Metadata_LE_teaches_RO_in_TS_at int not null,
    constraint LE_teaches_RO_in_TS_at_fkLE_teaches foreign key (
        LE_ID_teaches
    ) references [dbo].[LE_Lecturer](LE_ID),
    constraint LE_teaches_RO_in_TS_at_fkRO_in foreign key (
        RO_ID_in
    ) references [dbo].[RO_Room](RO_ID),
    constraint LE_teaches_RO_in_TS_at_fkTS_at foreign key (
        TS_ID_at
    ) references [dbo].[TS_TimeSlot](TS_ID),
    constraint pkLE_teaches_RO_in_TS_at primary key (
        RO_ID_in asc,
        TS_ID_at asc,
        LE_teaches_RO_in_TS_at_ChangedAt desc
    )
);
GO
-- Static tie table ---------------------------------------------------------------------------------------------------
-- LE_mentors_LE_mentoredBy table (having 2 roles)
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo.LE_mentors_LE_mentoredBy', 'U') IS NULL
CREATE TABLE [dbo].[LE_mentors_LE_mentoredBy] (
    LE_ID_mentors int not null,
    LE_ID_mentoredBy int not null,
    Metadata_LE_mentors_LE_mentoredBy int not null,
    constraint LE_mentors_LE_mentoredBy_fkLE_mentors foreign key (
        LE_ID_mentors
    ) references [dbo].[LE_Lecturer](LE_ID),
    constraint LE_mentors_LE_mentoredBy_fkLE_mentoredBy foreign key (
        LE_ID_mentoredBy
    ) references [dbo].[LE_Lecturer](LE_ID),
    constraint LE_mentors_LE_mentoredBy_uqLE_mentors unique (
        LE_ID_mentors
    ),
    constraint LE_mentors_LE_mentoredBy_uqLE_mentoredBy unique (
        LE_ID_mentoredBy
    ),
    constraint pkLE_mentors_LE_mentoredBy primary key (
        LE_ID_mentors asc,
        LE_ID_mentoredBy asc
    )
);
GO
-- Static tie table ---------------------------------------------------------------------------------------------------
-- LC_about_TS_at table (having 2 roles)
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo.LC_about_TS_at', 'U') IS NULL
CREATE TABLE [dbo].[LC_about_TS_at] (
    LC_ID_about int not null,
    TS_ID_at int not null,
    Metadata_LC_about_TS_at int not null,
    constraint LC_about_TS_at_fkLC_about foreign key (
        LC_ID_about
    ) references [dbo].[LC_Lecture](LC_ID),
    constraint LC_about_TS_at_fkTS_at foreign key (
        TS_ID_at
    ) references [dbo].[TS_TimeSlot](TS_ID),
    constraint pkLC_about_TS_at primary key (
        LC_ID_about asc
    )
);
GO
