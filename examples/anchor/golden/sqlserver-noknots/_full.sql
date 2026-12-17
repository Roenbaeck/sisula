-- KNOTS --------------------------------------------------------------------------------------------------------------
--
-- Knots are used to store finite sets of values, normally used to describe states
-- of entities (through knotted attributes) or relationships (through knotted ties).
-- Knots have their own surrogate identities and are therefore immutable.
-- Values can be added to the set over time though.
-- Knots should have values that are mutually exclusive and exhaustive.
-- Knots are unfolded when using equivalence.
--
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
-- KNOT EQUIVALENCE VIEWS ---------------------------------------------------------------------------------------------
--
-- Equivalence views combine the identity and equivalent parts of a knot into a single view, making
-- it look and behave like a regular knot. They also make it possible to retrieve data for only the
-- given equivalent.
--
-- @equivalent the equivalent that you want to retrieve data for
--
-- ATTRIBUTE EQUIVALENCE VIEWS ----------------------------------------------------------------------------------------
--
-- Equivalence views of attributes make it possible to retrieve data for only the given equivalent.
--
-- @equivalent the equivalent that you want to retrieve data for
--
-- KEY GENERATORS -----------------------------------------------------------------------------------------------------
--
-- These stored procedures can be used to generate identities of entities.
-- Corresponding anchors must have an incrementing identity column.
--
-- Key Generation Stored Procedure ------------------------------------------------------------------------------------
-- kLE_Lecturer identity by surrogate key generation stored procedure
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo.kLE_Lecturer', 'P') IS NULL
BEGIN
    EXEC('
    CREATE PROCEDURE [dbo].[kLE_Lecturer] (
        @requestedNumberOfIdentities bigint,
        @metadata int
    ) AS
    BEGIN
        SET NOCOUNT ON;
        IF @requestedNumberOfIdentities > 0
        BEGIN
            WITH idGenerator (idNumber) AS (
                SELECT
                    1
                UNION ALL
                SELECT
                    idNumber + 1
                FROM
                    idGenerator
                WHERE
                    idNumber < @requestedNumberOfIdentities
            )
            INSERT INTO [dbo].[LE_Lecturer] (
                Metadata_LE
            )
            OUTPUT
                inserted.LE_ID
            SELECT
                @metadata
            FROM
                idGenerator
            OPTION (maxrecursion 0);
        END
    END
    ');
END
GO
-- Key Generation Stored Procedure ------------------------------------------------------------------------------------
-- kRO_Room identity by surrogate key generation stored procedure
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo.kRO_Room', 'P') IS NULL
BEGIN
    EXEC('
    CREATE PROCEDURE [dbo].[kRO_Room] (
        @requestedNumberOfIdentities bigint,
        @metadata int
    ) AS
    BEGIN
        SET NOCOUNT ON;
        IF @requestedNumberOfIdentities > 0
        BEGIN
            WITH idGenerator (idNumber) AS (
                SELECT
                    1
                UNION ALL
                SELECT
                    idNumber + 1
                FROM
                    idGenerator
                WHERE
                    idNumber < @requestedNumberOfIdentities
            )
            INSERT INTO [dbo].[RO_Room] (
                Metadata_RO
            )
            OUTPUT
                inserted.RO_ID
            SELECT
                @metadata
            FROM
                idGenerator
            OPTION (maxrecursion 0);
        END
    END
    ');
END
GO
-- Key Generation Stored Procedure ------------------------------------------------------------------------------------
-- kTS_TimeSlot identity by surrogate key generation stored procedure
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo.kTS_TimeSlot', 'P') IS NULL
BEGIN
    EXEC('
    CREATE PROCEDURE [dbo].[kTS_TimeSlot] (
        @requestedNumberOfIdentities bigint,
        @metadata int
    ) AS
    BEGIN
        SET NOCOUNT ON;
        IF @requestedNumberOfIdentities > 0
        BEGIN
            WITH idGenerator (idNumber) AS (
                SELECT
                    1
                UNION ALL
                SELECT
                    idNumber + 1
                FROM
                    idGenerator
                WHERE
                    idNumber < @requestedNumberOfIdentities
            )
            INSERT INTO [dbo].[TS_TimeSlot] (
                Metadata_TS
            )
            OUTPUT
                inserted.TS_ID
            SELECT
                @metadata
            FROM
                idGenerator
            OPTION (maxrecursion 0);
        END
    END
    ');
END
GO
-- Key Generation Stored Procedure ------------------------------------------------------------------------------------
-- kLC_Lecture identity by surrogate key generation stored procedure (nexus)
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo.kLC_Lecture', 'P') IS NULL
BEGIN
    EXEC('
    CREATE PROCEDURE [dbo].[kLC_Lecture] (
        @requestedNumberOfIdentities bigint,
        @metadata int
    ) AS
    BEGIN
        SET NOCOUNT ON;
        IF @requestedNumberOfIdentities > 0
        BEGIN
            WITH idGenerator (idNumber) AS (
                SELECT 1
                UNION ALL SELECT idNumber + 1 FROM idGenerator WHERE idNumber < @requestedNumberOfIdentities
            )
            INSERT INTO [dbo].[LC_Lecture] (
                Metadata_LC
            )
            OUTPUT inserted.LC_ID
            SELECT @metadata FROM idGenerator OPTION (maxrecursion 0);
        END
    END
    ');
END
GO
-- ATTRIBUTE REWINDERS ------------------------------------------------------------------------------------------------
--
-- These table valued functions rewind an attribute table to the given
-- point in changing time. It does not pick a temporal perspective and
-- instead shows all rows that have been in effect before that point
-- in time.
--
-- @changingTimepoint the point in changing time to rewind to
--
-- Attribute rewinder -------------------------------------------------------------------------------------------------
-- rLE_TIT_Lecturer_Title rewinding over changing time function
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo.rLE_TIT_Lecturer_Title','IF') IS NULL
BEGIN
    EXEC('
    CREATE FUNCTION [dbo].[rLE_TIT_Lecturer_Title] (
        @changingTimepoint datetime2
    )
    RETURNS TABLE WITH SCHEMABINDING AS RETURN
    SELECT
        Metadata_LE_TIT,
        LE_TIT_LE_ID,
        LE_TIT_Lecturer_Title,
        LE_TIT_ChangedAt
    FROM
        [dbo].[LE_TIT_Lecturer_Title]
    WHERE
        LE_TIT_ChangedAt <= @changingTimepoint;
    ');
END
GO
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
-- ANCHOR TEMPORAL PERSPECTIVES ---------------------------------------------------------------------------------------
--
-- These table valued functions simplify temporal querying by providing a temporal
-- perspective of each anchor. There are four types of perspectives: latest,
-- point-in-time, difference, and now. They also denormalize the anchor, its attributes,
-- and referenced knots from sixth to third normal form.
--
-- The latest perspective shows the latest available information for each anchor.
-- The now perspective shows the information as it is right now.
-- The point-in-time perspective lets you travel through the information to the given timepoint.
--
-- @changingTimepoint the point in changing time to travel to
--
-- The difference perspective shows changes between the two given timepoints, and for
-- changes in all or a selection of attributes.
--
-- @intervalStart the start of the interval for finding changes
-- @intervalEnd the end of the interval for finding changes
-- @selection a list of mnemonics for tracked attributes, ie 'MNE MON ICS', or null for all
--
-- Under equivalence all these views default to equivalent = 0, however, corresponding
-- prepended-e perspectives are provided in order to select a specific equivalent.
--
-- @equivalent the equivalent for which to retrieve data
--
-- Drop perspectives --------------------------------------------------------------------------------------------------
IF Object_ID('dbo.dLE_Lecturer', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[dLE_Lecturer];
IF Object_ID('dbo.nLE_Lecturer', 'V') IS NOT NULL
DROP VIEW [dbo].[nLE_Lecturer];
IF Object_ID('dbo.pLE_Lecturer', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[pLE_Lecturer];
IF Object_ID('dbo.lLE_Lecturer', 'V') IS NOT NULL
DROP VIEW [dbo].[lLE_Lecturer];
GO
-- Latest perspective -------------------------------------------------------------------------------------------------
-- lLE_Lecturer viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[lLE_Lecturer] WITH SCHEMABINDING AS
SELECT
    [LE].LE_ID,
    [LE].Metadata_LE,
    [NAM].LE_NAM_LE_ID,
    [NAM].Metadata_LE_NAM,
    [NAM].LE_NAM_Lecturer_Name,
    [TIT].LE_TIT_LE_ID,
    [TIT].Metadata_LE_TIT,
    [TIT].LE_TIT_ChangedAt,
    [TIT].LE_TIT_Lecturer_Title
FROM
    [dbo].[LE_Lecturer] [LE]
LEFT JOIN
    [dbo].[LE_NAM_Lecturer_Name] [NAM]
ON
    [NAM].LE_NAM_LE_ID = [LE].LE_ID
LEFT JOIN
    [dbo].[LE_TIT_Lecturer_Title] [TIT]
ON
    [TIT].LE_TIT_LE_ID = [LE].LE_ID
AND
    [TIT].LE_TIT_ChangedAt = (
        SELECT
            max(sub.LE_TIT_ChangedAt)
        FROM
            [dbo].[LE_TIT_Lecturer_Title] sub
        WHERE
            sub.LE_TIT_LE_ID = [LE].LE_ID
   );
GO
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-- pLE_Lecturer viewed as it was on the given timepoint
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[pLE_Lecturer] (
    @changingTimepoint datetime2
)
RETURNS TABLE WITH SCHEMABINDING AS RETURN
SELECT
    [LE].LE_ID,
    [LE].Metadata_LE,
    [NAM].LE_NAM_LE_ID,
    [NAM].Metadata_LE_NAM,
    [NAM].LE_NAM_Lecturer_Name,
    [TIT].LE_TIT_LE_ID,
    [TIT].Metadata_LE_TIT,
    [TIT].LE_TIT_ChangedAt,
    [TIT].LE_TIT_Lecturer_Title
FROM
    [dbo].[LE_Lecturer] [LE]
LEFT JOIN
    [dbo].[LE_NAM_Lecturer_Name] [NAM]
ON
    [NAM].LE_NAM_LE_ID = [LE].LE_ID
LEFT JOIN
    [dbo].[rLE_TIT_Lecturer_Title](@changingTimepoint) [TIT]
ON
    [TIT].LE_TIT_LE_ID = [LE].LE_ID
AND
    [TIT].LE_TIT_ChangedAt = (
        SELECT
            max(sub.LE_TIT_ChangedAt)
        FROM
            [dbo].[rLE_TIT_Lecturer_Title](@changingTimepoint) sub
        WHERE
            sub.LE_TIT_LE_ID = [LE].LE_ID
   );
GO
-- Now perspective ----------------------------------------------------------------------------------------------------
-- nLE_Lecturer viewed as it currently is (cannot include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[nLE_Lecturer]
AS
SELECT
    *
FROM
    [dbo].[pLE_Lecturer](sysdatetime());
GO
-- Difference perspective ---------------------------------------------------------------------------------------------
-- dLE_Lecturer showing all differences between the given timepoints and optionally for a subset of attributes
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[dLE_Lecturer] (
    @intervalStart datetime2,
    @intervalEnd datetime2,
    @selection varchar(max) = null
)
RETURNS TABLE AS RETURN
SELECT
    timepoints.inspectedTimepoint,
    timepoints.mnemonic,
    [pLE].*
FROM (
    SELECT DISTINCT
        LE_TIT_LE_ID AS LE_ID,
        LE_TIT_ChangedAt AS inspectedTimepoint,
        'TIT' AS mnemonic
    FROM
        [dbo].[LE_TIT_Lecturer_Title]
    WHERE
        (@selection is null OR @selection like '%TIT%')
    AND
        LE_TIT_ChangedAt BETWEEN @intervalStart AND @intervalEnd
) timepoints
CROSS APPLY
    [dbo].[pLE_Lecturer](timepoints.inspectedTimepoint) [pLE]
WHERE
    [pLE].LE_ID = timepoints.LE_ID;
GO
-- Drop perspectives --------------------------------------------------------------------------------------------------
IF Object_ID('dbo.dRO_Room', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[dRO_Room];
IF Object_ID('dbo.nRO_Room', 'V') IS NOT NULL
DROP VIEW [dbo].[nRO_Room];
IF Object_ID('dbo.pRO_Room', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[pRO_Room];
IF Object_ID('dbo.lRO_Room', 'V') IS NOT NULL
DROP VIEW [dbo].[lRO_Room];
GO
-- Latest perspective -------------------------------------------------------------------------------------------------
-- lRO_Room viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[lRO_Room] WITH SCHEMABINDING AS
SELECT
    [RO].RO_ID,
    [RO].Metadata_RO,
    [NAM].RO_NAM_RO_ID,
    [NAM].Metadata_RO_NAM,
    [NAM].RO_NAM_Room_Name
FROM
    [dbo].[RO_Room] [RO]
LEFT JOIN
    [dbo].[RO_NAM_Room_Name] [NAM]
ON
    [NAM].RO_NAM_RO_ID = [RO].RO_ID;
GO
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-- pRO_Room viewed as it was on the given timepoint
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[pRO_Room] (
    @changingTimepoint datetime2
)
RETURNS TABLE WITH SCHEMABINDING AS RETURN
SELECT
    [RO].RO_ID,
    [RO].Metadata_RO,
    [NAM].RO_NAM_RO_ID,
    [NAM].Metadata_RO_NAM,
    [NAM].RO_NAM_Room_Name
FROM
    [dbo].[RO_Room] [RO]
LEFT JOIN
    [dbo].[RO_NAM_Room_Name] [NAM]
ON
    [NAM].RO_NAM_RO_ID = [RO].RO_ID;
GO
-- Now perspective ----------------------------------------------------------------------------------------------------
-- nRO_Room viewed as it currently is (cannot include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[nRO_Room]
AS
SELECT
    *
FROM
    [dbo].[pRO_Room](sysdatetime());
GO
-- Drop perspectives --------------------------------------------------------------------------------------------------
IF Object_ID('dbo.dTS_TimeSlot', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[dTS_TimeSlot];
IF Object_ID('dbo.nTS_TimeSlot', 'V') IS NOT NULL
DROP VIEW [dbo].[nTS_TimeSlot];
IF Object_ID('dbo.pTS_TimeSlot', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[pTS_TimeSlot];
IF Object_ID('dbo.lTS_TimeSlot', 'V') IS NOT NULL
DROP VIEW [dbo].[lTS_TimeSlot];
GO
-- Latest perspective -------------------------------------------------------------------------------------------------
-- lTS_TimeSlot viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[lTS_TimeSlot] WITH SCHEMABINDING AS
SELECT
    [TS].TS_ID,
    [TS].Metadata_TS,
    [NAM].TS_NAM_TS_ID,
    [NAM].Metadata_TS_NAM,
    [NAM].TS_NAM_TimeSlot_Name
FROM
    [dbo].[TS_TimeSlot] [TS]
LEFT JOIN
    [dbo].[TS_NAM_TimeSlot_Name] [NAM]
ON
    [NAM].TS_NAM_TS_ID = [TS].TS_ID;
GO
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-- pTS_TimeSlot viewed as it was on the given timepoint
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[pTS_TimeSlot] (
    @changingTimepoint datetime2
)
RETURNS TABLE WITH SCHEMABINDING AS RETURN
SELECT
    [TS].TS_ID,
    [TS].Metadata_TS,
    [NAM].TS_NAM_TS_ID,
    [NAM].Metadata_TS_NAM,
    [NAM].TS_NAM_TimeSlot_Name
FROM
    [dbo].[TS_TimeSlot] [TS]
LEFT JOIN
    [dbo].[TS_NAM_TimeSlot_Name] [NAM]
ON
    [NAM].TS_NAM_TS_ID = [TS].TS_ID;
GO
-- Now perspective ----------------------------------------------------------------------------------------------------
-- nTS_TimeSlot viewed as it currently is (cannot include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[nTS_TimeSlot]
AS
SELECT
    *
FROM
    [dbo].[pTS_TimeSlot](sysdatetime());
GO
-- ANCHOR TEMPORAL BUSINESS PERSPECTIVES ------------------------------------------------------------------------------
--
-- These table valued functions simplify temporal querying by providing a temporal
-- perspective of each anchor. There are four types of perspectives: latest,
-- point-in-time, difference, and now. They also denormalize the anchor, its attributes,
-- and referenced knots from sixth to third normal form.
--
-- The latest perspective shows the latest available information for each anchor.
-- The now perspective shows the information as it is right now.
-- The point-in-time perspective lets you travel through the information to the given timepoint.
--
-- @changingTimepoint the point in changing time to travel to
--
-- The difference perspective shows changes between the two given timepoints, and for
-- changes in all or a selection of attributes.
--
-- @intervalStart the start of the interval for finding changes
-- @intervalEnd the end of the interval for finding changes
-- @selection a list of mnemonics for tracked attributes, ie 'MNE MON ICS', or null for all
--
-- Under equivalence all these views default to equivalent = 0, however, corresponding
-- prepended-EQ perspectives are provided in order to select a specific equivalent.
--
-- @equivalent the equivalent for which to retrieve data
--
-- Latest perspective -------------------------------------------------------------------------------------------------
-- Latest_Lecturer viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[Latest_Lecturer] AS
SELECT
    [LE].LE_ID as [Lecturer_Id],
    [LE].LE_NAM_Lecturer_Name as [Name],
    [LE].LE_TIT_Lecturer_Title as [Title]
FROM
    [dbo].[lLE_Lecturer] [LE];
GO
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-- Point_Lecturer viewed as it was on the given timepoint
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[Point_Lecturer] (
    @changingTimepoint datetime2
)
RETURNS TABLE AS RETURN
SELECT
    [LE].LE_ID as [Lecturer_Id],
    [LE].LE_NAM_Lecturer_Name as [Name],
    [LE].LE_TIT_Lecturer_Title as [Title]
FROM
    [dbo].[pLE_Lecturer](@changingTimepoint) [LE]
GO
-- Now perspective ----------------------------------------------------------------------------------------------------
-- Current_Lecturer viewed as it currently is (cannot include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[Current_Lecturer]
AS
SELECT
    *
FROM
    [dbo].[Point_Lecturer](sysdatetime());
GO
-- Difference perspective ---------------------------------------------------------------------------------------------
-- Difference_Lecturer showing all differences between the given timepoints and optionally for a subset of attributes
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[Difference_Lecturer] (
    @intervalStart datetime2,
    @intervalEnd datetime2,
    @selection varchar(max) = null
)
RETURNS TABLE AS RETURN
SELECT
    timepoints.[Time_of_Change],
    timepoints.[Subject_of_Change],
    [pLE].*
FROM (
    SELECT DISTINCT
        LE_TIT_LE_ID AS LE_ID,
        LE_TIT_ChangedAt AS [Time_of_Change],
        'Title' AS [Subject_of_Change]
    FROM
        [dbo].[LE_TIT_Lecturer_Title]
    WHERE
        (@selection is null OR @selection like '%TIT%')
    AND
        LE_TIT_ChangedAt BETWEEN @intervalStart AND @intervalEnd
) timepoints
CROSS APPLY
    [dbo].[Point_Lecturer](timepoints.[Time_of_Change]) [pLE]
WHERE
    [pLE].Lecturer_Id = timepoints.LE_ID;
GO
-- Latest perspective -------------------------------------------------------------------------------------------------
-- Latest_Room viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[Latest_Room] AS
SELECT
    [RO].RO_ID as [Room_Id],
    [RO].RO_NAM_Room_Name as [Name]
FROM
    [dbo].[lRO_Room] [RO];
GO
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-- Point_Room viewed as it was on the given timepoint
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[Point_Room] (
    @changingTimepoint datetime2
)
RETURNS TABLE AS RETURN
SELECT
    [RO].RO_ID as [Room_Id],
    [RO].RO_NAM_Room_Name as [Name]
FROM
    [dbo].[pRO_Room](@changingTimepoint) [RO]
GO
-- Now perspective ----------------------------------------------------------------------------------------------------
-- Current_Room viewed as it currently is (cannot include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[Current_Room]
AS
SELECT
    *
FROM
    [dbo].[Point_Room](sysdatetime());
GO
-- Latest perspective -------------------------------------------------------------------------------------------------
-- Latest_TimeSlot viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[Latest_TimeSlot] AS
SELECT
    [TS].TS_ID as [TimeSlot_Id],
    [TS].TS_NAM_TimeSlot_Name as [Name]
FROM
    [dbo].[lTS_TimeSlot] [TS];
GO
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-- Point_TimeSlot viewed as it was on the given timepoint
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[Point_TimeSlot] (
    @changingTimepoint datetime2
)
RETURNS TABLE AS RETURN
SELECT
    [TS].TS_ID as [TimeSlot_Id],
    [TS].TS_NAM_TimeSlot_Name as [Name]
FROM
    [dbo].[pTS_TimeSlot](@changingTimepoint) [TS]
GO
-- Now perspective ----------------------------------------------------------------------------------------------------
-- Current_TimeSlot viewed as it currently is (cannot include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[Current_TimeSlot]
AS
SELECT
    *
FROM
    [dbo].[Point_TimeSlot](sysdatetime());
GO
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
-- ATTRIBUTE TRIGGERS ------------------------------------------------------------------------------------------------
--
-- The following triggers on the attributes make them behave like tables.
-- There is one 'instead of' trigger for: insert.
-- They will ensure that such operations are propagated to the underlying tables
-- in a consistent way. Default values are used for some columns if not provided
-- by the corresponding SQL statements.
--
-- For idempotent attributes, only changes that represent a value different from
-- the previous or following value are stored. Others are silently ignored in
-- order to avoid unnecessary temporal duplicates.
--
-- Insert trigger -----------------------------------------------------------------------------------------------------
-- it_LC_NOT_Lecture_Note instead of INSERT trigger on LC_NOT_Lecture_Note
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo.it_LC_NOT_Lecture_Note', 'TR') IS NOT NULL
DROP TRIGGER [dbo].[it_LC_NOT_Lecture_Note];
GO
CREATE TRIGGER [dbo].[it_LC_NOT_Lecture_Note] ON [dbo].[LC_NOT_Lecture_Note]
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @now datetime2;
    SET @now = sysdatetime();
    -- another value for an entity that already has a value is a contradiction
    DECLARE @message varchar(max);
    SET @message = (
        SELECT TOP 1
            i.LC_NOT_LC_ID
        FROM
            inserted i
        JOIN
            [dbo].[LC_NOT_Lecture_Note] x
        ON
            x.LC_NOT_LC_ID = i.LC_NOT_LC_ID
        WHERE NOT (
            x.LC_NOT_Lecture_Note = i.LC_NOT_Lecture_Note
        )
        FOR XML PATH('')
    );
    IF @message is not null
    BEGIN
        SET @message = 'Contradiction in LC_NOT_Lecture_Note for: ' + @message;
        RAISERROR(@message, 16, 1);
        ROLLBACK;
        RETURN;
    END
    INSERT INTO [dbo].[LC_NOT_Lecture_Note] (
        Metadata_LC_NOT,
        LC_NOT_LC_ID,
        LC_NOT_Lecture_Note
    )
    SELECT
        Metadata_LC_NOT,
        LC_NOT_LC_ID,
        LC_NOT_Lecture_Note
    FROM
        inserted i
    WHERE NOT EXISTS (
        SELECT TOP 1
            x.LC_NOT_LC_ID
        FROM
            [dbo].[LC_NOT_Lecture_Note] x
        WHERE
            x.LC_NOT_LC_ID = i.LC_NOT_LC_ID
        AND
            x.LC_NOT_Lecture_Note = i.LC_NOT_Lecture_Note
    );
END
GO
-- Insert trigger -----------------------------------------------------------------------------------------------------
-- it_LE_NAM_Lecturer_Name instead of INSERT trigger on LE_NAM_Lecturer_Name
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo.it_LE_NAM_Lecturer_Name', 'TR') IS NOT NULL
DROP TRIGGER [dbo].[it_LE_NAM_Lecturer_Name];
GO
CREATE TRIGGER [dbo].[it_LE_NAM_Lecturer_Name] ON [dbo].[LE_NAM_Lecturer_Name]
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @now datetime2;
    SET @now = sysdatetime();
    -- another value for an entity that already has a value is a contradiction
    DECLARE @message varchar(max);
    SET @message = (
        SELECT TOP 1
            i.LE_NAM_LE_ID
        FROM
            inserted i
        JOIN
            [dbo].[LE_NAM_Lecturer_Name] x
        ON
            x.LE_NAM_LE_ID = i.LE_NAM_LE_ID
        WHERE NOT (
            x.LE_NAM_Lecturer_Name = i.LE_NAM_Lecturer_Name
        )
        FOR XML PATH('')
    );
    IF @message is not null
    BEGIN
        SET @message = 'Contradiction in LE_NAM_Lecturer_Name for: ' + @message;
        RAISERROR(@message, 16, 1);
        ROLLBACK;
        RETURN;
    END
    INSERT INTO [dbo].[LE_NAM_Lecturer_Name] (
        Metadata_LE_NAM,
        LE_NAM_LE_ID,
        LE_NAM_Lecturer_Name
    )
    SELECT
        Metadata_LE_NAM,
        LE_NAM_LE_ID,
        LE_NAM_Lecturer_Name
    FROM
        inserted i
    WHERE NOT EXISTS (
        SELECT TOP 1
            x.LE_NAM_LE_ID
        FROM
            [dbo].[LE_NAM_Lecturer_Name] x
        WHERE
            x.LE_NAM_LE_ID = i.LE_NAM_LE_ID
        AND
            x.LE_NAM_Lecturer_Name = i.LE_NAM_Lecturer_Name
    );
END
GO
-- Insert trigger -----------------------------------------------------------------------------------------------------
-- it_LE_TIT_Lecturer_Title instead of INSERT trigger on LE_TIT_Lecturer_Title
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo.it_LE_TIT_Lecturer_Title', 'TR') IS NOT NULL
DROP TRIGGER [dbo].[it_LE_TIT_Lecturer_Title];
GO
CREATE TRIGGER [dbo].[it_LE_TIT_Lecturer_Title] ON [dbo].[LE_TIT_Lecturer_Title]
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @now datetime2;
    SET @now = sysdatetime();
    DECLARE @LE_TIT_Lecturer_Title TABLE (
    LE_TIT_LE_ID int not null,
        Metadata_LE_TIT int not null,
        LE_TIT_ChangedAt datetime2 not null,
        LE_TIT_Lecturer_Title nvarchar(42) not null,
        LE_TIT_StatementType char(1) not null,
        primary key (
            LE_TIT_LE_ID asc,
            LE_TIT_ChangedAt desc
        )
    );
    INSERT INTO @LE_TIT_Lecturer_Title
    SELECT
        i.LE_TIT_LE_ID,
        i.Metadata_LE_TIT,
        i.LE_TIT_ChangedAt,
        i.LE_TIT_Lecturer_Title,
        'P' -- new posit
    FROM
        inserted i
    WHERE NOT EXISTS (
        SELECT TOP 1
            x.LE_TIT_LE_ID
        FROM
            [dbo].[LE_TIT_Lecturer_Title] x
        WHERE
            x.LE_TIT_LE_ID = i.LE_TIT_LE_ID
        AND
            x.LE_TIT_ChangedAt = i.LE_TIT_ChangedAt
        AND
            x.LE_TIT_Lecturer_Title = i.LE_TIT_Lecturer_Title
    ); -- the posit must be different (exclude the identical)
    -- another value at a time that already has a value is a contradiction
    DECLARE @message varchar(max);
    SET @message = (
        SELECT TOP 1
            i.LE_TIT_LE_ID,
            i.LE_TIT_ChangedAt
        FROM
            @LE_TIT_Lecturer_Title i
        JOIN
            [dbo].[LE_TIT_Lecturer_Title] x
        ON
            x.LE_TIT_LE_ID = i.LE_TIT_LE_ID
        AND
            x.LE_TIT_ChangedAt = i.LE_TIT_ChangedAt
        FOR XML PATH('')
    );
    IF @message is not null
    BEGIN
        SET @message = 'Contradiction in LE_TIT_Lecturer_Title for: ' + @message;
        RAISERROR(@message, 16, 1);
        ROLLBACK;
        RETURN;
    END
    INSERT INTO [dbo].[LE_TIT_Lecturer_Title] (
        Metadata_LE_TIT,
        LE_TIT_LE_ID,
        LE_TIT_ChangedAt,
        LE_TIT_Lecturer_Title
    )
    SELECT
        Metadata_LE_TIT,
        LE_TIT_LE_ID,
        LE_TIT_ChangedAt,
        LE_TIT_Lecturer_Title
    FROM
        @LE_TIT_Lecturer_Title
    WHERE
        LE_TIT_StatementType = 'P';
END
GO
-- Insert trigger -----------------------------------------------------------------------------------------------------
-- it_RO_NAM_Room_Name instead of INSERT trigger on RO_NAM_Room_Name
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo.it_RO_NAM_Room_Name', 'TR') IS NOT NULL
DROP TRIGGER [dbo].[it_RO_NAM_Room_Name];
GO
CREATE TRIGGER [dbo].[it_RO_NAM_Room_Name] ON [dbo].[RO_NAM_Room_Name]
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @now datetime2;
    SET @now = sysdatetime();
    -- another value for an entity that already has a value is a contradiction
    DECLARE @message varchar(max);
    SET @message = (
        SELECT TOP 1
            i.RO_NAM_RO_ID
        FROM
            inserted i
        JOIN
            [dbo].[RO_NAM_Room_Name] x
        ON
            x.RO_NAM_RO_ID = i.RO_NAM_RO_ID
        WHERE NOT (
            x.RO_NAM_Room_Name = i.RO_NAM_Room_Name
        )
        FOR XML PATH('')
    );
    IF @message is not null
    BEGIN
        SET @message = 'Contradiction in RO_NAM_Room_Name for: ' + @message;
        RAISERROR(@message, 16, 1);
        ROLLBACK;
        RETURN;
    END
    INSERT INTO [dbo].[RO_NAM_Room_Name] (
        Metadata_RO_NAM,
        RO_NAM_RO_ID,
        RO_NAM_Room_Name
    )
    SELECT
        Metadata_RO_NAM,
        RO_NAM_RO_ID,
        RO_NAM_Room_Name
    FROM
        inserted i
    WHERE NOT EXISTS (
        SELECT TOP 1
            x.RO_NAM_RO_ID
        FROM
            [dbo].[RO_NAM_Room_Name] x
        WHERE
            x.RO_NAM_RO_ID = i.RO_NAM_RO_ID
        AND
            x.RO_NAM_Room_Name = i.RO_NAM_Room_Name
    );
END
GO
-- Insert trigger -----------------------------------------------------------------------------------------------------
-- it_TS_NAM_TimeSlot_Name instead of INSERT trigger on TS_NAM_TimeSlot_Name
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo.it_TS_NAM_TimeSlot_Name', 'TR') IS NOT NULL
DROP TRIGGER [dbo].[it_TS_NAM_TimeSlot_Name];
GO
CREATE TRIGGER [dbo].[it_TS_NAM_TimeSlot_Name] ON [dbo].[TS_NAM_TimeSlot_Name]
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @now datetime2;
    SET @now = sysdatetime();
    -- another value for an entity that already has a value is a contradiction
    DECLARE @message varchar(max);
    SET @message = (
        SELECT TOP 1
            i.TS_NAM_TS_ID
        FROM
            inserted i
        JOIN
            [dbo].[TS_NAM_TimeSlot_Name] x
        ON
            x.TS_NAM_TS_ID = i.TS_NAM_TS_ID
        WHERE NOT (
            x.TS_NAM_TimeSlot_Name = i.TS_NAM_TimeSlot_Name
        )
        FOR XML PATH('')
    );
    IF @message is not null
    BEGIN
        SET @message = 'Contradiction in TS_NAM_TimeSlot_Name for: ' + @message;
        RAISERROR(@message, 16, 1);
        ROLLBACK;
        RETURN;
    END
    INSERT INTO [dbo].[TS_NAM_TimeSlot_Name] (
        Metadata_TS_NAM,
        TS_NAM_TS_ID,
        TS_NAM_TimeSlot_Name
    )
    SELECT
        Metadata_TS_NAM,
        TS_NAM_TS_ID,
        TS_NAM_TimeSlot_Name
    FROM
        inserted i
    WHERE NOT EXISTS (
        SELECT TOP 1
            x.TS_NAM_TS_ID
        FROM
            [dbo].[TS_NAM_TimeSlot_Name] x
        WHERE
            x.TS_NAM_TS_ID = i.TS_NAM_TS_ID
        AND
            x.TS_NAM_TimeSlot_Name = i.TS_NAM_TimeSlot_Name
    );
END
GO
-- ANCHOR TRIGGERS ---------------------------------------------------------------------------------------------------
--
-- The following triggers on the latest view make it behave like a table.
-- There are three different 'instead of' triggers: insert, update, and delete.
-- They will ensure that such operations are propagated to the underlying tables
-- in a consistent way. Default values are used for some columns if not provided
-- by the corresponding SQL statements.
--
-- For idempotent attributes, only changes that represent a value different from
-- the previous or following value are stored. Others are silently ignored in
-- order to avoid unnecessary temporal duplicates.
--
-- Insert trigger -----------------------------------------------------------------------------------------------------
-- it_lLE_Lecturer instead of INSERT trigger on lLE_Lecturer
-----------------------------------------------------------------------------------------------------------------------
CREATE TRIGGER [dbo].[it_lLE_Lecturer] ON [dbo].[lLE_Lecturer]
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @now datetime2;
    SET @now = sysdatetime();
    DECLARE @LE TABLE (
        Row bigint IDENTITY(1,1) not null primary key,
        LE_ID int not null
    );
    INSERT INTO [dbo].[LE_Lecturer] (
        Metadata_LE
    )
    OUTPUT
        inserted.LE_ID
    INTO
        @LE
    SELECT
        Metadata_LE
    FROM
        inserted
    WHERE
        inserted.LE_ID is null;
    DECLARE @inserted TABLE (
        LE_ID int not null,
        Metadata_LE int not null,
        LE_NAM_LE_ID int null,
        Metadata_LE_NAM int null,
        LE_NAM_Lecturer_Name nvarchar(42) null,
        LE_TIT_LE_ID int null,
        Metadata_LE_TIT int null,
        LE_TIT_ChangedAt datetime2 null,
        LE_TIT_Lecturer_Title nvarchar(42) null
    );
    INSERT INTO @inserted
    SELECT
        ISNULL(i.LE_ID, a.LE_ID),
        i.Metadata_LE,
        ISNULL(ISNULL(i.LE_NAM_LE_ID, i.LE_ID), a.LE_ID),
        ISNULL(i.Metadata_LE_NAM, i.Metadata_LE),
        i.LE_NAM_Lecturer_Name,
        ISNULL(ISNULL(i.LE_TIT_LE_ID, i.LE_ID), a.LE_ID),
        ISNULL(i.Metadata_LE_TIT, i.Metadata_LE),
        ISNULL(i.LE_TIT_ChangedAt, @now),
        i.LE_TIT_Lecturer_Title
    FROM (
        SELECT
            LE_ID,
            Metadata_LE,
            LE_NAM_LE_ID,
            Metadata_LE_NAM,
            LE_NAM_Lecturer_Name,
            LE_TIT_LE_ID,
            Metadata_LE_TIT,
            LE_TIT_ChangedAt,
            LE_TIT_Lecturer_Title,
            ROW_NUMBER() OVER (PARTITION BY LE_ID ORDER BY LE_ID) AS Row
        FROM
            inserted
    ) i
    LEFT JOIN
        @LE a
    ON
        a.Row = i.Row;
    INSERT INTO [dbo].[LE_NAM_Lecturer_Name] (
        Metadata_LE_NAM,
        LE_NAM_LE_ID,
        LE_NAM_Lecturer_Name
    )
    SELECT DISTINCT
        i.Metadata_LE_NAM,
        i.LE_NAM_LE_ID,
        i.LE_NAM_Lecturer_Name
    FROM
        @inserted i
    WHERE
        i.LE_NAM_Lecturer_Name is not null;
    INSERT INTO [dbo].[LE_TIT_Lecturer_Title] (
        Metadata_LE_TIT,
        LE_TIT_LE_ID,
        LE_TIT_ChangedAt,
        LE_TIT_Lecturer_Title
    )
    SELECT DISTINCT
        i.Metadata_LE_TIT,
        i.LE_TIT_LE_ID,
        i.LE_TIT_ChangedAt,
        i.LE_TIT_Lecturer_Title
    FROM
        @inserted i
    WHERE
        i.LE_TIT_Lecturer_Title is not null;
END
GO
-- UPDATE trigger -----------------------------------------------------------------------------------------------------
-- ut_lLE_Lecturer instead of UPDATE trigger on lLE_Lecturer
-----------------------------------------------------------------------------------------------------------------------
CREATE TRIGGER [dbo].[ut_lLE_Lecturer] ON [dbo].[lLE_Lecturer]
INSTEAD OF UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @now datetime2;
    SET @now = sysdatetime();
    -- whether a column is set is asked once, here: with UPDATE() in the statements below, which read inserted and
    -- deleted, SQL Server 2014 used gigabytes of memory to create a trigger like this one, and could run out
    DECLARE @updated_Metadata_LE bit = CASE WHEN UPDATE(Metadata_LE) THEN 1 ELSE 0 END;
    IF(UPDATE(LE_ID))
        RAISERROR('The identity column LE_ID is not updatable.', 16, 1);
    DECLARE @updated_LE_NAM_Lecturer_Name bit = CASE WHEN UPDATE(LE_NAM_Lecturer_Name) THEN 1 ELSE 0 END;
    DECLARE @updated_Metadata_LE_NAM bit = CASE WHEN UPDATE(Metadata_LE_NAM) THEN 1 ELSE 0 END;
    IF(UPDATE(LE_NAM_LE_ID))
        RAISERROR('The foreign key column LE_NAM_LE_ID is not updatable.', 16, 1);
    IF(@updated_LE_NAM_Lecturer_Name = 1)
    BEGIN
        INSERT INTO [dbo].[LE_NAM_Lecturer_Name] (
            Metadata_LE_NAM,
            LE_NAM_LE_ID,
            LE_NAM_Lecturer_Name
        )
        SELECT DISTINCT
            ISNULL(CASE
                WHEN @updated_Metadata_LE = 1 AND @updated_Metadata_LE_NAM = 0
                THEN i.Metadata_LE
                ELSE i.Metadata_LE_NAM
            END, i.Metadata_LE),
            ISNULL(i.LE_NAM_LE_ID, i.LE_ID),
            i.LE_NAM_Lecturer_Name
        FROM
            inserted i
        LEFT JOIN
            deleted d
        ON
            d.LE_ID = i.LE_ID
        WHERE
            i.LE_NAM_Lecturer_Name is not null
        AND ( -- a value that is left as it is states nothing
            d.LE_NAM_Lecturer_Name is null OR
            d.LE_NAM_Lecturer_Name <> i.LE_NAM_Lecturer_Name
        );
    END
    DECLARE @updated_LE_TIT_Lecturer_Title bit = CASE WHEN UPDATE(LE_TIT_Lecturer_Title) THEN 1 ELSE 0 END;
    DECLARE @updated_Metadata_LE_TIT bit = CASE WHEN UPDATE(Metadata_LE_TIT) THEN 1 ELSE 0 END;
    DECLARE @updated_LE_TIT_ChangedAt bit = CASE WHEN UPDATE(LE_TIT_ChangedAt) THEN 1 ELSE 0 END;
    IF(UPDATE(LE_TIT_LE_ID))
        RAISERROR('The foreign key column LE_TIT_LE_ID is not updatable.', 16, 1);
    IF(@updated_LE_TIT_Lecturer_Title = 1)
    BEGIN
        INSERT INTO [dbo].[LE_TIT_Lecturer_Title] (
            Metadata_LE_TIT,
            LE_TIT_LE_ID,
            LE_TIT_ChangedAt,
            LE_TIT_Lecturer_Title
        )
        SELECT DISTINCT
            ISNULL(CASE
                WHEN @updated_Metadata_LE = 1 AND @updated_Metadata_LE_TIT = 0
                THEN i.Metadata_LE
                ELSE i.Metadata_LE_TIT
            END, i.Metadata_LE),
            ISNULL(i.LE_TIT_LE_ID, i.LE_ID),
            cast(ISNULL(CASE
                WHEN i.LE_TIT_Lecturer_Title is null THEN i.LE_TIT_ChangedAt
                WHEN @updated_LE_TIT_ChangedAt = 1 THEN i.LE_TIT_ChangedAt
            END, @now) as datetime2),
            i.LE_TIT_Lecturer_Title
        FROM
            inserted i
        LEFT JOIN
            deleted d
        ON
            d.LE_ID = i.LE_ID
        WHERE
            i.LE_TIT_Lecturer_Title is not null
        AND ( -- a value that is left as it is states nothing
            @updated_LE_TIT_ChangedAt = 1 OR
            d.LE_TIT_Lecturer_Title is null OR
            d.LE_TIT_Lecturer_Title <> i.LE_TIT_Lecturer_Title
        );
    END
END
GO
-- DELETE trigger -----------------------------------------------------------------------------------------------------
-- dt_lLE_Lecturer instead of DELETE trigger on lLE_Lecturer
-----------------------------------------------------------------------------------------------------------------------
CREATE TRIGGER [dbo].[dt_lLE_Lecturer] ON [dbo].[lLE_Lecturer]
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DELETE [NAM]
    FROM
        [dbo].[LE_NAM_Lecturer_Name] [NAM]
    JOIN
        deleted d
    ON
        d.LE_NAM_LE_ID = [NAM].LE_NAM_LE_ID;
    DELETE [TIT]
    FROM
        [dbo].[LE_TIT_Lecturer_Title] [TIT]
    JOIN
        deleted d
    ON
        d.LE_TIT_ChangedAt = [TIT].LE_TIT_ChangedAt
    AND
        d.LE_TIT_LE_ID = [TIT].LE_TIT_LE_ID;
    DECLARE @deleted TABLE (
        LE_ID int NOT NULL PRIMARY KEY
    );
    INSERT INTO @deleted (LE_ID)
    SELECT a.LE_ID
    FROM (
        SELECT [LE].LE_ID
        FROM [dbo].[LE_Lecturer] [LE] WITH(NOLOCK)
        WHERE
        NOT EXISTS (
            SELECT TOP 1 LE_NAM_LE_ID
            FROM [dbo].[LE_NAM_Lecturer_Name] WITH(NOLOCK)
            WHERE LE_NAM_LE_ID = [LE].LE_ID
        )
        AND
        NOT EXISTS (
            SELECT TOP 1 LE_TIT_LE_ID
            FROM [dbo].[LE_TIT_Lecturer_Title] WITH(NOLOCK)
            WHERE LE_TIT_LE_ID = [LE].LE_ID
        )
    ) a
    JOIN deleted d
    ON d.LE_ID = a.LE_ID;
    DELETE [LE]
    FROM [dbo].[LE_Lecturer] [LE]
    JOIN @deleted d
    ON d.LE_ID = [LE].LE_ID;
END
GO
-- Insert trigger -----------------------------------------------------------------------------------------------------
-- it_lRO_Room instead of INSERT trigger on lRO_Room
-----------------------------------------------------------------------------------------------------------------------
CREATE TRIGGER [dbo].[it_lRO_Room] ON [dbo].[lRO_Room]
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @now datetime2;
    SET @now = sysdatetime();
    DECLARE @RO TABLE (
        Row bigint IDENTITY(1,1) not null primary key,
        RO_ID int not null
    );
    INSERT INTO [dbo].[RO_Room] (
        Metadata_RO
    )
    OUTPUT
        inserted.RO_ID
    INTO
        @RO
    SELECT
        Metadata_RO
    FROM
        inserted
    WHERE
        inserted.RO_ID is null;
    DECLARE @inserted TABLE (
        RO_ID int not null,
        Metadata_RO int not null,
        RO_NAM_RO_ID int null,
        Metadata_RO_NAM int null,
        RO_NAM_Room_Name nvarchar(42) null
    );
    INSERT INTO @inserted
    SELECT
        ISNULL(i.RO_ID, a.RO_ID),
        i.Metadata_RO,
        ISNULL(ISNULL(i.RO_NAM_RO_ID, i.RO_ID), a.RO_ID),
        ISNULL(i.Metadata_RO_NAM, i.Metadata_RO),
        i.RO_NAM_Room_Name
    FROM (
        SELECT
            RO_ID,
            Metadata_RO,
            RO_NAM_RO_ID,
            Metadata_RO_NAM,
            RO_NAM_Room_Name,
            ROW_NUMBER() OVER (PARTITION BY RO_ID ORDER BY RO_ID) AS Row
        FROM
            inserted
    ) i
    LEFT JOIN
        @RO a
    ON
        a.Row = i.Row;
    INSERT INTO [dbo].[RO_NAM_Room_Name] (
        Metadata_RO_NAM,
        RO_NAM_RO_ID,
        RO_NAM_Room_Name
    )
    SELECT DISTINCT
        i.Metadata_RO_NAM,
        i.RO_NAM_RO_ID,
        i.RO_NAM_Room_Name
    FROM
        @inserted i
    WHERE
        i.RO_NAM_Room_Name is not null;
END
GO
-- UPDATE trigger -----------------------------------------------------------------------------------------------------
-- ut_lRO_Room instead of UPDATE trigger on lRO_Room
-----------------------------------------------------------------------------------------------------------------------
CREATE TRIGGER [dbo].[ut_lRO_Room] ON [dbo].[lRO_Room]
INSTEAD OF UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @now datetime2;
    SET @now = sysdatetime();
    -- whether a column is set is asked once, here: with UPDATE() in the statements below, which read inserted and
    -- deleted, SQL Server 2014 used gigabytes of memory to create a trigger like this one, and could run out
    DECLARE @updated_Metadata_RO bit = CASE WHEN UPDATE(Metadata_RO) THEN 1 ELSE 0 END;
    IF(UPDATE(RO_ID))
        RAISERROR('The identity column RO_ID is not updatable.', 16, 1);
    DECLARE @updated_RO_NAM_Room_Name bit = CASE WHEN UPDATE(RO_NAM_Room_Name) THEN 1 ELSE 0 END;
    DECLARE @updated_Metadata_RO_NAM bit = CASE WHEN UPDATE(Metadata_RO_NAM) THEN 1 ELSE 0 END;
    IF(UPDATE(RO_NAM_RO_ID))
        RAISERROR('The foreign key column RO_NAM_RO_ID is not updatable.', 16, 1);
    IF(@updated_RO_NAM_Room_Name = 1)
    BEGIN
        INSERT INTO [dbo].[RO_NAM_Room_Name] (
            Metadata_RO_NAM,
            RO_NAM_RO_ID,
            RO_NAM_Room_Name
        )
        SELECT DISTINCT
            ISNULL(CASE
                WHEN @updated_Metadata_RO = 1 AND @updated_Metadata_RO_NAM = 0
                THEN i.Metadata_RO
                ELSE i.Metadata_RO_NAM
            END, i.Metadata_RO),
            ISNULL(i.RO_NAM_RO_ID, i.RO_ID),
            i.RO_NAM_Room_Name
        FROM
            inserted i
        LEFT JOIN
            deleted d
        ON
            d.RO_ID = i.RO_ID
        WHERE
            i.RO_NAM_Room_Name is not null
        AND ( -- a value that is left as it is states nothing
            d.RO_NAM_Room_Name is null OR
            d.RO_NAM_Room_Name <> i.RO_NAM_Room_Name
        );
    END
END
GO
-- DELETE trigger -----------------------------------------------------------------------------------------------------
-- dt_lRO_Room instead of DELETE trigger on lRO_Room
-----------------------------------------------------------------------------------------------------------------------
CREATE TRIGGER [dbo].[dt_lRO_Room] ON [dbo].[lRO_Room]
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DELETE [NAM]
    FROM
        [dbo].[RO_NAM_Room_Name] [NAM]
    JOIN
        deleted d
    ON
        d.RO_NAM_RO_ID = [NAM].RO_NAM_RO_ID;
    DECLARE @deleted TABLE (
        RO_ID int NOT NULL PRIMARY KEY
    );
    INSERT INTO @deleted (RO_ID)
    SELECT a.RO_ID
    FROM (
        SELECT [RO].RO_ID
        FROM [dbo].[RO_Room] [RO] WITH(NOLOCK)
        WHERE
        NOT EXISTS (
            SELECT TOP 1 RO_NAM_RO_ID
            FROM [dbo].[RO_NAM_Room_Name] WITH(NOLOCK)
            WHERE RO_NAM_RO_ID = [RO].RO_ID
        )
    ) a
    JOIN deleted d
    ON d.RO_ID = a.RO_ID;
    DELETE [RO]
    FROM [dbo].[RO_Room] [RO]
    JOIN @deleted d
    ON d.RO_ID = [RO].RO_ID;
END
GO
-- Insert trigger -----------------------------------------------------------------------------------------------------
-- it_lTS_TimeSlot instead of INSERT trigger on lTS_TimeSlot
-----------------------------------------------------------------------------------------------------------------------
CREATE TRIGGER [dbo].[it_lTS_TimeSlot] ON [dbo].[lTS_TimeSlot]
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @now datetime2;
    SET @now = sysdatetime();
    DECLARE @TS TABLE (
        Row bigint IDENTITY(1,1) not null primary key,
        TS_ID int not null
    );
    INSERT INTO [dbo].[TS_TimeSlot] (
        Metadata_TS
    )
    OUTPUT
        inserted.TS_ID
    INTO
        @TS
    SELECT
        Metadata_TS
    FROM
        inserted
    WHERE
        inserted.TS_ID is null;
    DECLARE @inserted TABLE (
        TS_ID int not null,
        Metadata_TS int not null,
        TS_NAM_TS_ID int null,
        Metadata_TS_NAM int null,
        TS_NAM_TimeSlot_Name nvarchar(42) null
    );
    INSERT INTO @inserted
    SELECT
        ISNULL(i.TS_ID, a.TS_ID),
        i.Metadata_TS,
        ISNULL(ISNULL(i.TS_NAM_TS_ID, i.TS_ID), a.TS_ID),
        ISNULL(i.Metadata_TS_NAM, i.Metadata_TS),
        i.TS_NAM_TimeSlot_Name
    FROM (
        SELECT
            TS_ID,
            Metadata_TS,
            TS_NAM_TS_ID,
            Metadata_TS_NAM,
            TS_NAM_TimeSlot_Name,
            ROW_NUMBER() OVER (PARTITION BY TS_ID ORDER BY TS_ID) AS Row
        FROM
            inserted
    ) i
    LEFT JOIN
        @TS a
    ON
        a.Row = i.Row;
    INSERT INTO [dbo].[TS_NAM_TimeSlot_Name] (
        Metadata_TS_NAM,
        TS_NAM_TS_ID,
        TS_NAM_TimeSlot_Name
    )
    SELECT DISTINCT
        i.Metadata_TS_NAM,
        i.TS_NAM_TS_ID,
        i.TS_NAM_TimeSlot_Name
    FROM
        @inserted i
    WHERE
        i.TS_NAM_TimeSlot_Name is not null;
END
GO
-- UPDATE trigger -----------------------------------------------------------------------------------------------------
-- ut_lTS_TimeSlot instead of UPDATE trigger on lTS_TimeSlot
-----------------------------------------------------------------------------------------------------------------------
CREATE TRIGGER [dbo].[ut_lTS_TimeSlot] ON [dbo].[lTS_TimeSlot]
INSTEAD OF UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @now datetime2;
    SET @now = sysdatetime();
    -- whether a column is set is asked once, here: with UPDATE() in the statements below, which read inserted and
    -- deleted, SQL Server 2014 used gigabytes of memory to create a trigger like this one, and could run out
    DECLARE @updated_Metadata_TS bit = CASE WHEN UPDATE(Metadata_TS) THEN 1 ELSE 0 END;
    IF(UPDATE(TS_ID))
        RAISERROR('The identity column TS_ID is not updatable.', 16, 1);
    DECLARE @updated_TS_NAM_TimeSlot_Name bit = CASE WHEN UPDATE(TS_NAM_TimeSlot_Name) THEN 1 ELSE 0 END;
    DECLARE @updated_Metadata_TS_NAM bit = CASE WHEN UPDATE(Metadata_TS_NAM) THEN 1 ELSE 0 END;
    IF(UPDATE(TS_NAM_TS_ID))
        RAISERROR('The foreign key column TS_NAM_TS_ID is not updatable.', 16, 1);
    IF(@updated_TS_NAM_TimeSlot_Name = 1)
    BEGIN
        INSERT INTO [dbo].[TS_NAM_TimeSlot_Name] (
            Metadata_TS_NAM,
            TS_NAM_TS_ID,
            TS_NAM_TimeSlot_Name
        )
        SELECT DISTINCT
            ISNULL(CASE
                WHEN @updated_Metadata_TS = 1 AND @updated_Metadata_TS_NAM = 0
                THEN i.Metadata_TS
                ELSE i.Metadata_TS_NAM
            END, i.Metadata_TS),
            ISNULL(i.TS_NAM_TS_ID, i.TS_ID),
            i.TS_NAM_TimeSlot_Name
        FROM
            inserted i
        LEFT JOIN
            deleted d
        ON
            d.TS_ID = i.TS_ID
        WHERE
            i.TS_NAM_TimeSlot_Name is not null
        AND ( -- a value that is left as it is states nothing
            d.TS_NAM_TimeSlot_Name is null OR
            d.TS_NAM_TimeSlot_Name <> i.TS_NAM_TimeSlot_Name
        );
    END
END
GO
-- DELETE trigger -----------------------------------------------------------------------------------------------------
-- dt_lTS_TimeSlot instead of DELETE trigger on lTS_TimeSlot
-----------------------------------------------------------------------------------------------------------------------
CREATE TRIGGER [dbo].[dt_lTS_TimeSlot] ON [dbo].[lTS_TimeSlot]
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DELETE [NAM]
    FROM
        [dbo].[TS_NAM_TimeSlot_Name] [NAM]
    JOIN
        deleted d
    ON
        d.TS_NAM_TS_ID = [NAM].TS_NAM_TS_ID;
    DECLARE @deleted TABLE (
        TS_ID int NOT NULL PRIMARY KEY
    );
    INSERT INTO @deleted (TS_ID)
    SELECT a.TS_ID
    FROM (
        SELECT [TS].TS_ID
        FROM [dbo].[TS_TimeSlot] [TS] WITH(NOLOCK)
        WHERE
        NOT EXISTS (
            SELECT TOP 1 TS_NAM_TS_ID
            FROM [dbo].[TS_NAM_TimeSlot_Name] WITH(NOLOCK)
            WHERE TS_NAM_TS_ID = [TS].TS_ID
        )
    ) a
    JOIN deleted d
    ON d.TS_ID = a.TS_ID;
    DELETE [TS]
    FROM [dbo].[TS_TimeSlot] [TS]
    JOIN @deleted d
    ON d.TS_ID = [TS].TS_ID;
END
GO
-- NEXUS TRIGGERS ---------------------------------------------------------------------------------------------------
--
-- The following triggers on the latest nexus perspective make it behave like a table for CRUD
-- operations over the nexus and its attributes. A nexus base row is immutable apart from its metadata dummy column;
-- historization only applies to its historized attributes (the base row has no changing column). Roles (anchor/nexus
-- /knot foreign keys) are part of the immutable nexus identity row and therefore are not updatable once set.
--
-- Three INSTEAD OF triggers are created when a nexus has attributes: insert, update, delete.
-- Insert: creates base nexus rows for NULL identity inputs and inserts attribute rows (knotted or not) with defaults.
-- Update: only allows changing attribute values (including knotted values); role foreign keys and identity are not
-- updatable. Historized attributes get a new version row; non-historized ones behave idempotently.
-- Delete: deletes attribute rows and conditionally deletes the base nexus row if it becomes orphaned (no attributes).
--
-- Deletable attributes (soft delete semantics) follow the same pattern as anchors: if attribute value set to NULL and
-- deletable flag = 1, a deletion record is stored in a parallel deletion table capturing deletion time.
--
-- Insert trigger -----------------------------------------------------------------------------------------------------
-- it_lLC_Lecture instead of INSERT trigger on lLC_Lecture
-----------------------------------------------------------------------------------------------------------------------
CREATE TRIGGER [dbo].[it_lLC_Lecture] ON [dbo].[lLC_Lecture]
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @now datetime2;
    SET @now = sysdatetime();
    DECLARE @inserted TABLE (
        LC_ID int not null,
        Metadata_LC int not null,
        LC_NOT_LC_ID int null,
        Metadata_LC_NOT int null,
        LC_NOT_Lecture_Note nvarchar(42) null
    );
    -- a nexus row for each row without an identity; the merge outputs every new identity together with the values of
    -- the row it was made for, so each new row keeps its own attributes, also when several are inserted at once
    MERGE INTO [dbo].[LC_Lecture]
    USING inserted AS i
    ON 1 = 0
    WHEN NOT MATCHED AND i.LC_ID is null THEN INSERT (
        LE_ID_givenBy,
        RO_ID_heldIn,
        Metadata_LC 
    )
    VALUES (
        i.LE_ID_givenBy,
        i.RO_ID_heldIn,
        i.Metadata_LC 
    )
    OUTPUT
        inserted.LC_ID,
        i.Metadata_LC,
        ISNULL(i.LC_NOT_LC_ID, inserted.LC_ID),
        ISNULL(i.Metadata_LC_NOT, i.Metadata_LC),
        i.LC_NOT_Lecture_Note
    INTO
        @inserted;
    -- the rows that come with the identity of a nexus row
    INSERT INTO @inserted
    SELECT
        i.LC_ID,
        i.Metadata_LC,
        ISNULL(i.LC_NOT_LC_ID, i.LC_ID),
        ISNULL(i.Metadata_LC_NOT, i.Metadata_LC),
        i.LC_NOT_Lecture_Note
    FROM
        inserted i
    WHERE
        i.LC_ID is not null;
    INSERT INTO [dbo].[LC_NOT_Lecture_Note] (
        Metadata_LC_NOT,
        LC_NOT_LC_ID,
        LC_NOT_Lecture_Note
    )
    SELECT DISTINCT
        i.Metadata_LC_NOT,
        i.LC_NOT_LC_ID,
        i.LC_NOT_Lecture_Note
    FROM
        @inserted i
    WHERE
        i.LC_NOT_Lecture_Note is not null;
END
GO
-- UPDATE trigger -----------------------------------------------------------------------------------------------------
-- ut_lLC_Lecture instead of UPDATE trigger on lLC_Lecture
-----------------------------------------------------------------------------------------------------------------------
CREATE TRIGGER [dbo].[ut_lLC_Lecture] ON [dbo].[lLC_Lecture]
INSTEAD OF UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @now datetime2;
    SET @now = sysdatetime();
    -- whether a column is set is asked once, here: with UPDATE() in the statements below, which read inserted and
    -- deleted, SQL Server 2014 used gigabytes of memory to create a trigger like this one, and could run out
    DECLARE @updated_Metadata_LC bit = CASE WHEN UPDATE(Metadata_LC) THEN 1 ELSE 0 END;
    IF(UPDATE(LC_ID))
        RAISERROR('The identity column LC_ID is not updatable.', 16, 1);
    IF(UPDATE(LE_ID_givenBy))
        RAISERROR('The role column LE_ID_givenBy is not updatable.', 16, 1);
    IF(UPDATE(RO_ID_heldIn))
        RAISERROR('The role column RO_ID_heldIn is not updatable.', 16, 1);
    DECLARE @updated_LC_NOT_Lecture_Note bit = CASE WHEN UPDATE(LC_NOT_Lecture_Note) THEN 1 ELSE 0 END;
    DECLARE @updated_Metadata_LC_NOT bit = CASE WHEN UPDATE(Metadata_LC_NOT) THEN 1 ELSE 0 END;
    IF(UPDATE(LC_NOT_LC_ID))
        RAISERROR('The foreign key column LC_NOT_LC_ID is not updatable.', 16, 1);
    IF(@updated_LC_NOT_Lecture_Note = 1)
    BEGIN
        INSERT INTO [dbo].[LC_NOT_Lecture_Note] (
            Metadata_LC_NOT,
            LC_NOT_LC_ID,
            LC_NOT_Lecture_Note
        )
        SELECT DISTINCT
            ISNULL(CASE
                WHEN @updated_Metadata_LC = 1 AND @updated_Metadata_LC_NOT = 0
                THEN i.Metadata_LC
                ELSE i.Metadata_LC_NOT
            END, i.Metadata_LC),
            ISNULL(i.LC_NOT_LC_ID, i.LC_ID),
            i.LC_NOT_Lecture_Note
        FROM
            inserted i
        LEFT JOIN
            deleted d
        ON
            d.LC_ID = i.LC_ID
        WHERE
            i.LC_NOT_Lecture_Note is not null
        AND ( -- a value that is left as it is states nothing
            d.LC_NOT_Lecture_Note is null OR
            d.LC_NOT_Lecture_Note <> i.LC_NOT_Lecture_Note
        );
    END
END
GO
-- DELETE trigger -----------------------------------------------------------------------------------------------------
-- dt_lLC_Lecture instead of DELETE trigger on lLC_Lecture
-----------------------------------------------------------------------------------------------------------------------
CREATE TRIGGER [dbo].[dt_lLC_Lecture] ON [dbo].[lLC_Lecture]
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DELETE [NOT]
    FROM
        [dbo].[LC_NOT_Lecture_Note] [NOT]
    JOIN
        deleted d
    ON
        d.LC_NOT_LC_ID = [NOT].LC_NOT_LC_ID;
    DECLARE @deleted TABLE (
        LC_ID int NOT NULL PRIMARY KEY
    );
    INSERT INTO @deleted (LC_ID)
    SELECT a.LC_ID
    FROM (
        SELECT [LC].LC_ID
        FROM [dbo].[LC_Lecture] [LC] WITH(NOLOCK)
        WHERE
        NOT EXISTS (
            SELECT TOP 1 LC_NOT_LC_ID
            FROM [dbo].[LC_NOT_Lecture_Note] WITH(NOLOCK)
            WHERE LC_NOT_LC_ID = [LC].LC_ID
        )
    ) a
    JOIN deleted d
    ON d.LC_ID = a.LC_ID;
    DELETE [LC]
    FROM [dbo].[LC_Lecture] [LC]
    JOIN @deleted d
    ON d.LC_ID = [LC].LC_ID;
END
GO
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
-- TIE TEMPORAL PERSPECTIVES ------------------------------------------------------------------------------------------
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
-- Drop perspectives --------------------------------------------------------------------------------------------------
IF Object_ID('dbo.dLE_teaches_RO_in_TS_at', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[dLE_teaches_RO_in_TS_at];
IF Object_ID('dbo.nLE_teaches_RO_in_TS_at', 'V') IS NOT NULL
DROP VIEW [dbo].[nLE_teaches_RO_in_TS_at];
IF Object_ID('dbo.pLE_teaches_RO_in_TS_at', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[pLE_teaches_RO_in_TS_at];
IF Object_ID('dbo.lLE_teaches_RO_in_TS_at', 'V') IS NOT NULL
DROP VIEW [dbo].[lLE_teaches_RO_in_TS_at];
GO
-- Latest perspective -------------------------------------------------------------------------------------------------
-- lLE_teaches_RO_in_TS_at viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[lLE_teaches_RO_in_TS_at] WITH SCHEMABINDING AS
SELECT
    tie.Metadata_LE_teaches_RO_in_TS_at,
    tie.LE_teaches_RO_in_TS_at_ChangedAt,
    tie.LE_ID_teaches,
    tie.RO_ID_in,
    tie.TS_ID_at
FROM
    [dbo].[LE_teaches_RO_in_TS_at] tie
WHERE
    tie.LE_teaches_RO_in_TS_at_ChangedAt = (
        SELECT
            max(sub.LE_teaches_RO_in_TS_at_ChangedAt)
        FROM
            [dbo].[LE_teaches_RO_in_TS_at] sub
        WHERE
            sub.RO_ID_in = tie.RO_ID_in
        AND
            sub.TS_ID_at = tie.TS_ID_at
   );
GO
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-- pLE_teaches_RO_in_TS_at viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[pLE_teaches_RO_in_TS_at] (
    @changingTimepoint datetime2
)
RETURNS TABLE WITH SCHEMABINDING AS RETURN
SELECT
    tie.Metadata_LE_teaches_RO_in_TS_at,
    tie.LE_teaches_RO_in_TS_at_ChangedAt,
    tie.LE_ID_teaches,
    tie.RO_ID_in,
    tie.TS_ID_at
FROM
    [dbo].[LE_teaches_RO_in_TS_at] tie
WHERE
    tie.LE_teaches_RO_in_TS_at_ChangedAt = (
        SELECT
            max(sub.LE_teaches_RO_in_TS_at_ChangedAt)
        FROM
            [dbo].[LE_teaches_RO_in_TS_at] sub
        WHERE
            sub.RO_ID_in = tie.RO_ID_in
        AND
            sub.TS_ID_at = tie.TS_ID_at
        AND
            sub.LE_teaches_RO_in_TS_at_ChangedAt <= @changingTimepoint
   );
GO
-- Now perspective ----------------------------------------------------------------------------------------------------
-- nLE_teaches_RO_in_TS_at viewed as it currently is (cannot include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[nLE_teaches_RO_in_TS_at]
AS
SELECT
    *
FROM
    [dbo].[pLE_teaches_RO_in_TS_at](sysdatetime());
GO
-- Difference perspective ---------------------------------------------------------------------------------------------
-- dLE_teaches_RO_in_TS_at showing all differences between the given timepoints
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[dLE_teaches_RO_in_TS_at] (
    @intervalStart datetime2,
    @intervalEnd datetime2
)
RETURNS TABLE AS RETURN
SELECT
    tie.Metadata_LE_teaches_RO_in_TS_at,
    tie.LE_teaches_RO_in_TS_at_ChangedAt,
    tie.LE_ID_teaches,
    tie.RO_ID_in,
    tie.TS_ID_at
FROM
    [dbo].[LE_teaches_RO_in_TS_at] tie
WHERE
    tie.LE_teaches_RO_in_TS_at_ChangedAt BETWEEN @intervalStart AND @intervalEnd;
GO
-- Drop perspectives --------------------------------------------------------------------------------------------------
IF Object_ID('dbo.dLE_mentors_LE_mentoredBy', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[dLE_mentors_LE_mentoredBy];
IF Object_ID('dbo.nLE_mentors_LE_mentoredBy', 'V') IS NOT NULL
DROP VIEW [dbo].[nLE_mentors_LE_mentoredBy];
IF Object_ID('dbo.pLE_mentors_LE_mentoredBy', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[pLE_mentors_LE_mentoredBy];
IF Object_ID('dbo.lLE_mentors_LE_mentoredBy', 'V') IS NOT NULL
DROP VIEW [dbo].[lLE_mentors_LE_mentoredBy];
GO
-- Latest perspective -------------------------------------------------------------------------------------------------
-- lLE_mentors_LE_mentoredBy viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[lLE_mentors_LE_mentoredBy] WITH SCHEMABINDING AS
SELECT
    tie.Metadata_LE_mentors_LE_mentoredBy,
    tie.LE_ID_mentors,
    tie.LE_ID_mentoredBy
FROM
    [dbo].[LE_mentors_LE_mentoredBy] tie;
GO
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-- pLE_mentors_LE_mentoredBy viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[pLE_mentors_LE_mentoredBy] (
    @changingTimepoint datetime2
)
RETURNS TABLE WITH SCHEMABINDING AS RETURN
SELECT
    tie.Metadata_LE_mentors_LE_mentoredBy,
    tie.LE_ID_mentors,
    tie.LE_ID_mentoredBy
FROM
    [dbo].[LE_mentors_LE_mentoredBy] tie;
GO
-- Now perspective ----------------------------------------------------------------------------------------------------
-- nLE_mentors_LE_mentoredBy viewed as it currently is (cannot include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[nLE_mentors_LE_mentoredBy]
AS
SELECT
    *
FROM
    [dbo].[pLE_mentors_LE_mentoredBy](sysdatetime());
GO
-- Drop perspectives --------------------------------------------------------------------------------------------------
IF Object_ID('dbo.dLC_about_TS_at', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[dLC_about_TS_at];
IF Object_ID('dbo.nLC_about_TS_at', 'V') IS NOT NULL
DROP VIEW [dbo].[nLC_about_TS_at];
IF Object_ID('dbo.pLC_about_TS_at', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[pLC_about_TS_at];
IF Object_ID('dbo.lLC_about_TS_at', 'V') IS NOT NULL
DROP VIEW [dbo].[lLC_about_TS_at];
GO
-- Latest perspective -------------------------------------------------------------------------------------------------
-- lLC_about_TS_at viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[lLC_about_TS_at] WITH SCHEMABINDING AS
SELECT
    tie.Metadata_LC_about_TS_at,
    tie.LC_ID_about,
    tie.TS_ID_at
FROM
    [dbo].[LC_about_TS_at] tie;
GO
-- Point-in-time perspective ------------------------------------------------------------------------------------------
-- pLC_about_TS_at viewed by the latest available information (may include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION [dbo].[pLC_about_TS_at] (
    @changingTimepoint datetime2
)
RETURNS TABLE WITH SCHEMABINDING AS RETURN
SELECT
    tie.Metadata_LC_about_TS_at,
    tie.LC_ID_about,
    tie.TS_ID_at
FROM
    [dbo].[LC_about_TS_at] tie;
GO
-- Now perspective ----------------------------------------------------------------------------------------------------
-- nLC_about_TS_at viewed as it currently is (cannot include future versions)
-----------------------------------------------------------------------------------------------------------------------
CREATE VIEW [dbo].[nLC_about_TS_at]
AS
SELECT
    *
FROM
    [dbo].[pLC_about_TS_at](sysdatetime());
GO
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
-- TIE TRIGGERS -------------------------------------------------------------------------------------------------------
--
-- The following triggers on the latest view make it behave like a table.
-- There are three different 'instead of' triggers: insert, update, and delete.
-- They will ensure that such operations are propagated to the underlying tables
-- in a consistent way. Default values are used for some columns if not provided
-- by the corresponding SQL statements.
--
-- For idempotent ties, only changes that represent values different from
-- the previous or following value are stored. Others are silently ignored in
-- order to avoid unnecessary temporal duplicates.
--
-- Insert trigger -----------------------------------------------------------------------------------------------------
-- itLE_teaches_RO_in_TS_at instead of INSERT trigger on LE_teaches_RO_in_TS_at
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo.it_LE_teaches_RO_in_TS_at', 'TR') IS NOT NULL
DROP TRIGGER [dbo].[it_LE_teaches_RO_in_TS_at];
GO
CREATE TRIGGER [dbo].[it_LE_teaches_RO_in_TS_at] ON [dbo].[LE_teaches_RO_in_TS_at]
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @now datetime2;
    SET @now = sysdatetime();
    DECLARE @inserted TABLE (
        Metadata_LE_teaches_RO_in_TS_at int not null,
        LE_teaches_RO_in_TS_at_StatementType char(1) not null,
        LE_teaches_RO_in_TS_at_ChangedAt datetime2 not null,
        LE_ID_teaches int not null,
        RO_ID_in int not null,
        TS_ID_at int not null,
        primary key (
            RO_ID_in asc,
            TS_ID_at asc,
            LE_teaches_RO_in_TS_at_ChangedAt desc
        )
    );
    INSERT INTO @inserted
    SELECT
        ISNULL(i.Metadata_LE_teaches_RO_in_TS_at, 0),
        'P', -- new posit
        ISNULL(i.LE_teaches_RO_in_TS_at_ChangedAt, @now),
        i.LE_ID_teaches,
        i.RO_ID_in,
        i.TS_ID_at
    FROM
        inserted i
    WHERE NOT EXISTS (
        SELECT TOP 1
            42
        FROM
            [dbo].[LE_teaches_RO_in_TS_at] x
        WHERE
            x.LE_ID_teaches = i.LE_ID_teaches
        AND
            x.RO_ID_in = i.RO_ID_in
        AND
            x.TS_ID_at = i.TS_ID_at
        AND
            x.LE_teaches_RO_in_TS_at_ChangedAt = i.LE_teaches_RO_in_TS_at_ChangedAt
    );
    -- other values for identifiers that already have values at that time are a contradiction
    DECLARE @message varchar(max);
    SET @message = (
        SELECT TOP 1
            i.RO_ID_in,
            i.TS_ID_at,
            i.LE_teaches_RO_in_TS_at_ChangedAt
        FROM
            @inserted i
        JOIN
            [dbo].[LE_teaches_RO_in_TS_at] x
        ON
            x.RO_ID_in = i.RO_ID_in
        AND
            x.TS_ID_at = i.TS_ID_at
        AND
            x.LE_teaches_RO_in_TS_at_ChangedAt = i.LE_teaches_RO_in_TS_at_ChangedAt
        FOR XML PATH('')
    );
    IF @message is not null
    BEGIN
        SET @message = 'Contradiction in LE_teaches_RO_in_TS_at for: ' + @message;
        RAISERROR(@message, 16, 1);
        ROLLBACK;
        RETURN;
    END
    INSERT INTO [dbo].[LE_teaches_RO_in_TS_at] (
        Metadata_LE_teaches_RO_in_TS_at,
        LE_teaches_RO_in_TS_at_ChangedAt,
        LE_ID_teaches,
        RO_ID_in,
        TS_ID_at
    )
    SELECT
        Metadata_LE_teaches_RO_in_TS_at,
        LE_teaches_RO_in_TS_at_ChangedAt,
        LE_ID_teaches,
        RO_ID_in,
        TS_ID_at
    FROM
        @inserted
    WHERE
        LE_teaches_RO_in_TS_at_StatementType = 'P';
END
GO
-- Insert trigger -----------------------------------------------------------------------------------------------------
-- it_lLE_teaches_RO_in_TS_at instead of INSERT trigger on lLE_teaches_RO_in_TS_at
-----------------------------------------------------------------------------------------------------------------------
CREATE TRIGGER [dbo].[it_lLE_teaches_RO_in_TS_at] ON [dbo].[lLE_teaches_RO_in_TS_at]
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @now datetime2;
    SET @now = sysdatetime();
    INSERT INTO [dbo].[LE_teaches_RO_in_TS_at] (
        Metadata_LE_teaches_RO_in_TS_at,
        LE_teaches_RO_in_TS_at_ChangedAt,
        LE_ID_teaches,
        RO_ID_in,
        TS_ID_at
    )
    SELECT
        i.Metadata_LE_teaches_RO_in_TS_at,
        i.LE_teaches_RO_in_TS_at_ChangedAt,
        i.LE_ID_teaches,
        i.RO_ID_in,
        i.TS_ID_at
    FROM
        inserted i;
END
GO
-- UPDATE trigger -----------------------------------------------------------------------------------------------------
-- ut_lLE_teaches_RO_in_TS_at instead of UPDATE trigger on lLE_teaches_RO_in_TS_at
-----------------------------------------------------------------------------------------------------------------------
CREATE TRIGGER [dbo].[ut_lLE_teaches_RO_in_TS_at] ON [dbo].[lLE_teaches_RO_in_TS_at]
INSTEAD OF UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @now datetime2;
    SET @now = sysdatetime();
    -- whether a column is set is asked once, here: with UPDATE() in the statements below, which read inserted and
    -- deleted, SQL Server 2014 used gigabytes of memory to create a trigger like this one, and could run out
    DECLARE @updated_LE_teaches_RO_in_TS_at_ChangedAt bit = CASE WHEN UPDATE(LE_teaches_RO_in_TS_at_ChangedAt) THEN 1 ELSE 0 END;
    IF(UPDATE(RO_ID_in))
        RAISERROR('The identity column RO_ID_in is not updatable.', 16, 1);
    IF(UPDATE(TS_ID_at))
        RAISERROR('The identity column TS_ID_at is not updatable.', 16, 1);
    INSERT INTO [dbo].[LE_teaches_RO_in_TS_at] (
        Metadata_LE_teaches_RO_in_TS_at,
        LE_teaches_RO_in_TS_at_ChangedAt,
        LE_ID_teaches,
        RO_ID_in,
        TS_ID_at
    )
    SELECT
        i.Metadata_LE_teaches_RO_in_TS_at,
        cast(CASE WHEN @updated_LE_teaches_RO_in_TS_at_ChangedAt = 1 THEN i.LE_teaches_RO_in_TS_at_ChangedAt ELSE @now END as datetime2),
        i.LE_ID_teaches,
        i.RO_ID_in,
        i.TS_ID_at
    FROM
        inserted i
    WHERE
        i.LE_ID_teaches is not null
    AND
        ( -- values that are left as they are state nothing
            @updated_LE_teaches_RO_in_TS_at_ChangedAt = 1 OR
            NOT EXISTS (
                SELECT TOP 1
                    42
                FROM
                    deleted d
                WHERE
                    d.LE_ID_teaches = i.LE_ID_teaches
                AND
                    d.RO_ID_in = i.RO_ID_in
                AND
                    d.TS_ID_at = i.TS_ID_at
            )
        );
END
GO
-- DELETE trigger -----------------------------------------------------------------------------------------------------
-- dt_lLE_teaches_RO_in_TS_at instead of DELETE trigger on lLE_teaches_RO_in_TS_at
-----------------------------------------------------------------------------------------------------------------------
CREATE TRIGGER [dbo].[dt_lLE_teaches_RO_in_TS_at] ON [dbo].[lLE_teaches_RO_in_TS_at]
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DELETE tie
    FROM
        [dbo].[LE_teaches_RO_in_TS_at] tie
    JOIN
        deleted d
    ON
        d.LE_teaches_RO_in_TS_at_ChangedAt = tie.LE_teaches_RO_in_TS_at_ChangedAt
    AND
        d.RO_ID_in = tie.RO_ID_in
    AND
        d.TS_ID_at = tie.TS_ID_at;
END
GO
-- Insert trigger -----------------------------------------------------------------------------------------------------
-- itLE_mentors_LE_mentoredBy instead of INSERT trigger on LE_mentors_LE_mentoredBy
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo.it_LE_mentors_LE_mentoredBy', 'TR') IS NOT NULL
DROP TRIGGER [dbo].[it_LE_mentors_LE_mentoredBy];
GO
CREATE TRIGGER [dbo].[it_LE_mentors_LE_mentoredBy] ON [dbo].[LE_mentors_LE_mentoredBy]
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO [dbo].[LE_mentors_LE_mentoredBy] (
        Metadata_LE_mentors_LE_mentoredBy,
        LE_ID_mentors,
        LE_ID_mentoredBy
    )
    SELECT
        Metadata_LE_mentors_LE_mentoredBy,
        LE_ID_mentors,
        LE_ID_mentoredBy
    FROM
        inserted i
    WHERE NOT EXISTS (
        SELECT TOP 1
            42
        FROM
            [dbo].[LE_mentors_LE_mentoredBy] x
        WHERE
            x.LE_ID_mentors = i.LE_ID_mentors
        AND
            x.LE_ID_mentoredBy = i.LE_ID_mentoredBy
    );
END
GO
-- Insert trigger -----------------------------------------------------------------------------------------------------
-- it_lLE_mentors_LE_mentoredBy instead of INSERT trigger on lLE_mentors_LE_mentoredBy
-----------------------------------------------------------------------------------------------------------------------
CREATE TRIGGER [dbo].[it_lLE_mentors_LE_mentoredBy] ON [dbo].[lLE_mentors_LE_mentoredBy]
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @now datetime2;
    SET @now = sysdatetime();
    INSERT INTO [dbo].[LE_mentors_LE_mentoredBy] (
        Metadata_LE_mentors_LE_mentoredBy,
        LE_ID_mentors,
        LE_ID_mentoredBy
    )
    SELECT
        i.Metadata_LE_mentors_LE_mentoredBy,
        i.LE_ID_mentors,
        i.LE_ID_mentoredBy
    FROM
        inserted i;
END
GO
-- UPDATE trigger -----------------------------------------------------------------------------------------------------
-- ut_lLE_mentors_LE_mentoredBy instead of UPDATE trigger on lLE_mentors_LE_mentoredBy
-----------------------------------------------------------------------------------------------------------------------
CREATE TRIGGER [dbo].[ut_lLE_mentors_LE_mentoredBy] ON [dbo].[lLE_mentors_LE_mentoredBy]
INSTEAD OF UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @now datetime2;
    SET @now = sysdatetime();
    -- whether a column is set is asked once, here: with UPDATE() in the statements below, which read inserted and
    -- deleted, SQL Server 2014 used gigabytes of memory to create a trigger like this one, and could run out
    INSERT INTO [dbo].[LE_mentors_LE_mentoredBy] (
        Metadata_LE_mentors_LE_mentoredBy,
        LE_ID_mentors,
        LE_ID_mentoredBy
    )
    SELECT
        i.Metadata_LE_mentors_LE_mentoredBy,
        i.LE_ID_mentors,
        i.LE_ID_mentoredBy
    FROM
        inserted i
    WHERE
        i.LE_ID_mentors is not null
    AND
        i.LE_ID_mentoredBy is not null
    AND
        ( -- values that are left as they are state nothing
            NOT EXISTS (
                SELECT TOP 1
                    42
                FROM
                    deleted d
                WHERE
                    d.LE_ID_mentors = i.LE_ID_mentors
                AND
                    d.LE_ID_mentoredBy = i.LE_ID_mentoredBy
            )
        );
END
GO
-- DELETE trigger -----------------------------------------------------------------------------------------------------
-- dt_lLE_mentors_LE_mentoredBy instead of DELETE trigger on lLE_mentors_LE_mentoredBy
-----------------------------------------------------------------------------------------------------------------------
CREATE TRIGGER [dbo].[dt_lLE_mentors_LE_mentoredBy] ON [dbo].[lLE_mentors_LE_mentoredBy]
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DELETE tie
    FROM
        [dbo].[LE_mentors_LE_mentoredBy] tie
    JOIN
        deleted d
    ON
       (
            d.LE_ID_mentors = tie.LE_ID_mentors
        AND
            d.LE_ID_mentoredBy = tie.LE_ID_mentoredBy
       );
END
GO
-- Insert trigger -----------------------------------------------------------------------------------------------------
-- itLC_about_TS_at instead of INSERT trigger on LC_about_TS_at
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo.it_LC_about_TS_at', 'TR') IS NOT NULL
DROP TRIGGER [dbo].[it_LC_about_TS_at];
GO
CREATE TRIGGER [dbo].[it_LC_about_TS_at] ON [dbo].[LC_about_TS_at]
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;
    -- other values for identifiers that already have values are a contradiction
    DECLARE @message varchar(max);
    SET @message = (
        SELECT TOP 1
            i.LC_ID_about
        FROM
            inserted i
        JOIN
            [dbo].[LC_about_TS_at] x
        ON
            x.LC_ID_about = i.LC_ID_about
        WHERE NOT (
            x.TS_ID_at = i.TS_ID_at
        )
        FOR XML PATH('')
    );
    IF @message is not null
    BEGIN
        SET @message = 'Contradiction in LC_about_TS_at for: ' + @message;
        RAISERROR(@message, 16, 1);
        ROLLBACK;
        RETURN;
    END
    INSERT INTO [dbo].[LC_about_TS_at] (
        Metadata_LC_about_TS_at,
        LC_ID_about,
        TS_ID_at
    )
    SELECT
        Metadata_LC_about_TS_at,
        LC_ID_about,
        TS_ID_at
    FROM
        inserted i
    WHERE NOT EXISTS (
        SELECT TOP 1
            42
        FROM
            [dbo].[LC_about_TS_at] x
        WHERE
            x.LC_ID_about = i.LC_ID_about
        AND
            x.TS_ID_at = i.TS_ID_at
    );
END
GO
-- Insert trigger -----------------------------------------------------------------------------------------------------
-- it_lLC_about_TS_at instead of INSERT trigger on lLC_about_TS_at
-----------------------------------------------------------------------------------------------------------------------
CREATE TRIGGER [dbo].[it_lLC_about_TS_at] ON [dbo].[lLC_about_TS_at]
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @now datetime2;
    SET @now = sysdatetime();
    INSERT INTO [dbo].[LC_about_TS_at] (
        Metadata_LC_about_TS_at,
        LC_ID_about,
        TS_ID_at
    )
    SELECT
        i.Metadata_LC_about_TS_at,
        i.LC_ID_about,
        i.TS_ID_at
    FROM
        inserted i;
END
GO
-- UPDATE trigger -----------------------------------------------------------------------------------------------------
-- ut_lLC_about_TS_at instead of UPDATE trigger on lLC_about_TS_at
-----------------------------------------------------------------------------------------------------------------------
CREATE TRIGGER [dbo].[ut_lLC_about_TS_at] ON [dbo].[lLC_about_TS_at]
INSTEAD OF UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @now datetime2;
    SET @now = sysdatetime();
    -- whether a column is set is asked once, here: with UPDATE() in the statements below, which read inserted and
    -- deleted, SQL Server 2014 used gigabytes of memory to create a trigger like this one, and could run out
    IF(UPDATE(LC_ID_about))
        RAISERROR('The identity column LC_ID_about is not updatable.', 16, 1);
    INSERT INTO [dbo].[LC_about_TS_at] (
        Metadata_LC_about_TS_at,
        LC_ID_about,
        TS_ID_at
    )
    SELECT
        i.Metadata_LC_about_TS_at,
        i.LC_ID_about,
        i.TS_ID_at
    FROM
        inserted i
    WHERE
        i.TS_ID_at is not null
    AND
        ( -- values that are left as they are state nothing
            NOT EXISTS (
                SELECT TOP 1
                    42
                FROM
                    deleted d
                WHERE
                    d.LC_ID_about = i.LC_ID_about
                AND
                    d.TS_ID_at = i.TS_ID_at
            )
        );
END
GO
-- DELETE trigger -----------------------------------------------------------------------------------------------------
-- dt_lLC_about_TS_at instead of DELETE trigger on lLC_about_TS_at
-----------------------------------------------------------------------------------------------------------------------
CREATE TRIGGER [dbo].[dt_lLC_about_TS_at] ON [dbo].[lLC_about_TS_at]
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DELETE tie
    FROM
        [dbo].[LC_about_TS_at] tie
    JOIN
        deleted d
    ON
        d.LC_ID_about = tie.LC_ID_about;
END
GO
-- SCHEMA EVOLUTION ---------------------------------------------------------------------------------------------------
--
-- The following tables, views, and functions are used to track schema changes
-- over time, as well as providing every XML that has been 'executed' against
-- the database.
--
-- Schema table -------------------------------------------------------------------------------------------------------
-- The schema table holds every xml that has been executed against the database
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo._Schema', 'U') IS NULL
   CREATE TABLE [dbo].[_Schema] (
      [version] int identity(1, 1) not null,
      [activation] datetime2 not null,
      [schema] xml not null,
      constraint pk_Schema primary key (
         [version]
      )
   );
GO
-- Insert the XML schema (as of now)
INSERT INTO [dbo].[_Schema] (
   [activation],
   [schema]
)
SELECT
   current_timestamp,
   N'<schema format="1.0.11" date="2026-09-25" time="12:50:25">
<metadata changingRange="datetime2" encapsulation="dbo" identity="int" metadataPrefix="Metadata" metadataType="int" metadataUsage="true" changingSuffix="ChangedAt" identitySuffix="ID" positIdentity="int" positGenerator="true" positingRange="datetime2" positingSuffix="PositedAt" positorRange="tinyint" positorSuffix="Positor" reliabilityRange="decimal(5,2)" reliabilitySuffix="Reliability" defaultReliability="1" deleteReliability="0" assertionSuffix="Assertion" partitioning="false" entityIntegrity="true" restatability="true" idempotency="false" assertiveness="true" naming="improved" positSuffix="Posit" annexSuffix="Annex" chronon="datetime2" now="sysdatetime()" dummySuffix="Dummy" versionSuffix="Version" statementTypeSuffix="StatementType" checksumSuffix="Checksum" businessViews="true" decisiveness="true" equivalence="false" equivalentSuffix="EQ" equivalentRange="tinyint" databaseTarget="SQLServer" temporalization="uni" deletability="false" deletablePrefix="Deletable" deletionSuffix="Deleted" privacy="Ignore" checksum="false" triggers="true" knotAliases="false" naturalKeyAttributes="true" />
<description>
A model without knots: anchors, a nexus with anchor roles, a historized tie with identifiers, a static tie without
identifiers and a static tie with a nexus role, none of them knotted. Until 2026-12-17 such a model could not be
generated: the bindings asked the knots of the model whether a role was a knot role, and a model without knots has none
to ask (SQL/Helpers.js, "knot is undefined").
</description>
<anchor mnemonic="LE" descriptor="Lecturer" identity="int">
<metadata capsule="dbo" generator="true" />
<attribute mnemonic="NAM" descriptor="Name" dataRange="nvarchar(42)">
<metadata privacy="Ignore" capsule="dbo" idempotent="false" deletable="false" />
<layout x="747.98" y="268.65" fixed="false" />
</attribute>
<attribute mnemonic="TIT" descriptor="Title" timeRange="datetime2" dataRange="nvarchar(42)">
<metadata privacy="Ignore" capsule="dbo" restatable="true" idempotent="false" deletable="false" />
<layout x="590.02" y="182.35" fixed="false" />
</attribute>
<layout x="669.00" y="225.50" fixed="false" />
</anchor>
<anchor mnemonic="RO" descriptor="Room" identity="int">
<metadata capsule="dbo" generator="true" />
<attribute mnemonic="NAM" descriptor="Name" dataRange="nvarchar(42)">
<metadata privacy="Ignore" capsule="dbo" idempotent="false" deletable="false" />
<layout x="453.98" y="562.65" fixed="false" />
</attribute>
<layout x="375.00" y="519.50" fixed="false" />
</anchor>
<anchor mnemonic="TS" descriptor="TimeSlot" identity="int">
<metadata capsule="dbo" generator="true" />
<attribute mnemonic="NAM" descriptor="Name" dataRange="nvarchar(42)">
<metadata privacy="Ignore" capsule="dbo" idempotent="false" deletable="false" />
<layout x="159.98" y="268.65" fixed="false" />
</attribute>
<layout x="81.00" y="225.50" fixed="false" />
</anchor>
<nexus mnemonic="LC" descriptor="Lecture" identity="int">
<metadata capsule="dbo" generator="true" />
<attribute mnemonic="NOT" descriptor="Note" dataRange="nvarchar(42)">
<metadata privacy="Ignore" capsule="dbo" idempotent="false" deletable="false" />
<layout x="453.98" y="-25.35" fixed="false" />
</attribute>
<role role="givenBy" type="LE" identifier="false" />
<role role="heldIn" type="RO" identifier="false" />
<layout x="375.00" y="-68.50" fixed="false" />
</nexus>
<tie timeRange="datetime2">
<role role="teaches" type="LE" identifier="false" />
<role role="in" type="RO" identifier="true" />
<role role="at" type="TS" identifier="true" />
<metadata capsule="dbo" restatable="true" deletable="false" idempotent="false" />
<layout x="435.00" y="323.50" fixed="false" />
</tie>
<tie>
<role role="mentors" type="LE" identifier="false" />
<role role="mentoredBy" type="LE" identifier="false" />
<metadata capsule="dbo" deletable="false" idempotent="false" />
<layout x="624.80" y="266.07" fixed="false" />
</tie>
<tie>
<role role="about" type="LC" identifier="true" />
<role role="at" type="TS" identifier="false" />
<metadata capsule="dbo" deletable="false" idempotent="false" />
<layout x="233.13" y="18.72" fixed="false" />
</tie>
</schema>';
GO
-- Schema expanded view -----------------------------------------------------------------------------------------------
-- A view of the schema table that expands the XML attributes into columns
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo._Schema_Expanded', 'V') IS NOT NULL
DROP VIEW [dbo].[_Schema_Expanded]
GO
CREATE VIEW [dbo].[_Schema_Expanded]
AS
SELECT
	[version],
	[activation],
	[schema],
	[schema].value('schema[1]/@format', 'nvarchar(max)') as [format],
	[schema].value('schema[1]/@date', 'datetime') + [schema].value('schema[1]/@time', 'datetime') as [date],
	[schema].value('schema[1]/metadata[1]/@temporalization', 'nvarchar(max)') as [temporalization],
	[schema].value('schema[1]/metadata[1]/@databaseTarget', 'nvarchar(max)') as [databaseTarget],
	[schema].value('schema[1]/metadata[1]/@changingRange', 'nvarchar(max)') as [changingRange],
	[schema].value('schema[1]/metadata[1]/@encapsulation', 'nvarchar(max)') as [encapsulation],
	[schema].value('schema[1]/metadata[1]/@identity', 'nvarchar(max)') as [identity],
	[schema].value('schema[1]/metadata[1]/@metadataPrefix', 'nvarchar(max)') as [metadataPrefix],
	[schema].value('schema[1]/metadata[1]/@metadataType', 'nvarchar(max)') as [metadataType],
	[schema].value('schema[1]/metadata[1]/@metadataUsage', 'nvarchar(max)') as [metadataUsage],
	[schema].value('schema[1]/metadata[1]/@changingSuffix', 'nvarchar(max)') as [changingSuffix],
	[schema].value('schema[1]/metadata[1]/@identitySuffix', 'nvarchar(max)') as [identitySuffix],
	[schema].value('schema[1]/metadata[1]/@positIdentity', 'nvarchar(max)') as [positIdentity],
	[schema].value('schema[1]/metadata[1]/@positGenerator', 'nvarchar(max)') as [positGenerator],
	[schema].value('schema[1]/metadata[1]/@positingRange', 'nvarchar(max)') as [positingRange],
	[schema].value('schema[1]/metadata[1]/@positingSuffix', 'nvarchar(max)') as [positingSuffix],
	[schema].value('schema[1]/metadata[1]/@positorRange', 'nvarchar(max)') as [positorRange],
	[schema].value('schema[1]/metadata[1]/@positorSuffix', 'nvarchar(max)') as [positorSuffix],
	[schema].value('schema[1]/metadata[1]/@reliabilityRange', 'nvarchar(max)') as [reliabilityRange],
	[schema].value('schema[1]/metadata[1]/@reliabilitySuffix', 'nvarchar(max)') as [reliabilitySuffix],
	[schema].value('schema[1]/metadata[1]/@deleteReliability', 'nvarchar(max)') as [deleteReliability],
	[schema].value('schema[1]/metadata[1]/@assertionSuffix', 'nvarchar(max)') as [assertionSuffix],
	[schema].value('schema[1]/metadata[1]/@partitioning', 'nvarchar(max)') as [partitioning],
	[schema].value('schema[1]/metadata[1]/@entityIntegrity', 'nvarchar(max)') as [entityIntegrity],
	[schema].value('schema[1]/metadata[1]/@restatability', 'nvarchar(max)') as [restatability],
	[schema].value('schema[1]/metadata[1]/@idempotency', 'nvarchar(max)') as [idempotency],
	[schema].value('schema[1]/metadata[1]/@assertiveness', 'nvarchar(max)') as [assertiveness],
	[schema].value('schema[1]/metadata[1]/@naming', 'nvarchar(max)') as [naming],
	[schema].value('schema[1]/metadata[1]/@positSuffix', 'nvarchar(max)') as [positSuffix],
	[schema].value('schema[1]/metadata[1]/@annexSuffix', 'nvarchar(max)') as [annexSuffix],
	[schema].value('schema[1]/metadata[1]/@chronon', 'nvarchar(max)') as [chronon],
	[schema].value('schema[1]/metadata[1]/@now', 'nvarchar(max)') as [now],
	[schema].value('schema[1]/metadata[1]/@dummySuffix', 'nvarchar(max)') as [dummySuffix],
	[schema].value('schema[1]/metadata[1]/@statementTypeSuffix', 'nvarchar(max)') as [statementTypeSuffix],
	[schema].value('schema[1]/metadata[1]/@checksumSuffix', 'nvarchar(max)') as [checksumSuffix],
	[schema].value('schema[1]/metadata[1]/@businessViews', 'nvarchar(max)') as [businessViews],
	[schema].value('schema[1]/metadata[1]/@equivalence', 'nvarchar(max)') as [equivalence],
	[schema].value('schema[1]/metadata[1]/@equivalentSuffix', 'nvarchar(max)') as [equivalentSuffix],
	[schema].value('schema[1]/metadata[1]/@equivalentRange', 'nvarchar(max)') as [equivalentRange]
FROM
	_Schema;
GO
-- Anchor view --------------------------------------------------------------------------------------------------------
-- The anchor view shows information about all the anchors in a schema
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo._Anchor', 'V') IS NOT NULL
DROP VIEW [dbo].[_Anchor]
GO
CREATE VIEW [dbo].[_Anchor]
AS
SELECT
   S.version,
   S.activation,
   Nodeset.anchor.value('concat(@mnemonic, "_", @descriptor)', 'nvarchar(max)') as [name],
   Nodeset.anchor.value('metadata[1]/@capsule', 'nvarchar(max)') as [capsule],
   Nodeset.anchor.value('@mnemonic', 'nvarchar(max)') as [mnemonic],
   Nodeset.anchor.value('@descriptor', 'nvarchar(max)') as [descriptor],
   Nodeset.anchor.value('@identity', 'nvarchar(max)') as [identity],
   Nodeset.anchor.value('metadata[1]/@generator', 'nvarchar(max)') as [generator],
   Nodeset.anchor.value('count(attribute)', 'int') as [numberOfAttributes],
   Nodeset.anchor.value('description[1]/.', 'nvarchar(max)') as [description]
FROM
   [dbo].[_Schema] S
CROSS APPLY
   S.[schema].nodes('/schema/anchor') as Nodeset(anchor);
GO
-- Nexus view ---------------------------------------------------------------------------------------------------------
-- The nexus view shows information about all the nexuses in a schema
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo._Nexus', 'V') IS NOT NULL
DROP VIEW [dbo].[_Nexus]
GO
CREATE VIEW [dbo].[_Nexus]
AS
SELECT
   S.version,
   S.activation,
   Nodeset.nexus.value('concat(@mnemonic, "_", @descriptor)', 'nvarchar(max)') as [name],
   Nodeset.nexus.value('metadata[1]/@capsule', 'nvarchar(max)') as [capsule],
   Nodeset.nexus.value('@mnemonic', 'nvarchar(max)') as [mnemonic],
   Nodeset.nexus.value('@descriptor', 'nvarchar(max)') as [descriptor],
   Nodeset.nexus.value('@identity', 'nvarchar(max)') as [identity],
   Nodeset.nexus.value('metadata[1]/@generator', 'nvarchar(max)') as [generator],
   Nodeset.nexus.value('count(attribute)', 'int') as [numberOfAttributes],
   Nodeset.nexus.value('count(role)', 'int') as [numberOfRoles],
   Nodeset.nexus.query('
      for $role in role
      return string($role/@role)
   ').value('.', 'nvarchar(max)') as [roles],
   Nodeset.nexus.query('
      for $role in role
      return string($role/@type)
   ').value('.', 'nvarchar(max)') as [types],
   Nodeset.nexus.value('description[1]/.', 'nvarchar(max)') as [description]
FROM
   [dbo].[_Schema] S
CROSS APPLY
   S.[schema].nodes('/schema/nexus') as Nodeset(nexus);
GO
-- Knot view ----------------------------------------------------------------------------------------------------------
-- The knot view shows information about all the knots in a schema
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo._Knot', 'V') IS NOT NULL
DROP VIEW [dbo].[_Knot]
GO
CREATE VIEW [dbo].[_Knot]
AS
SELECT
   S.version,
   S.activation,
   Nodeset.knot.value('concat(@mnemonic, "_", @descriptor)', 'nvarchar(max)') as [name],
   Nodeset.knot.value('metadata[1]/@capsule', 'nvarchar(max)') as [capsule],
   Nodeset.knot.value('@mnemonic', 'nvarchar(max)') as [mnemonic],
   Nodeset.knot.value('@descriptor', 'nvarchar(max)') as [descriptor],
   Nodeset.knot.value('@identity', 'nvarchar(max)') as [identity],
   Nodeset.knot.value('metadata[1]/@generator', 'nvarchar(max)') as [generator],
   Nodeset.knot.value('@dataRange', 'nvarchar(max)') as [dataRange],
   isnull(Nodeset.knot.value('metadata[1]/@checksum', 'nvarchar(max)'), 'false') as [checksum],
   isnull(Nodeset.knot.value('metadata[1]/@equivalent', 'nvarchar(max)'), 'false') as [equivalent],
   Nodeset.knot.value('description[1]/.', 'nvarchar(max)') as [description]
FROM
   [dbo].[_Schema] S
CROSS APPLY
   S.[schema].nodes('/schema/knot') as Nodeset(knot);
GO
-- Attribute view -----------------------------------------------------------------------------------------------------
-- The attribute view shows information about all the attributes in a schema, those of anchors and those of nexuses,
-- where the anchor columns show the nexus and parent says which of the two it is
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo._Attribute', 'V') IS NOT NULL
DROP VIEW [dbo].[_Attribute]
GO
CREATE VIEW [dbo].[_Attribute]
AS
SELECT
   S.version,
   S.activation,
   ParentNodeset.anchor.value('concat(@mnemonic, "_")', 'nvarchar(max)') +
   Nodeset.attribute.value('concat(@mnemonic, "_")', 'nvarchar(max)') +
   ParentNodeset.anchor.value('concat(@descriptor, "_")', 'nvarchar(max)') +
   Nodeset.attribute.value('@descriptor', 'nvarchar(max)') as [name],
   Nodeset.attribute.value('metadata[1]/@capsule', 'nvarchar(max)') as [capsule],
   Nodeset.attribute.value('@mnemonic', 'nvarchar(max)') as [mnemonic],
   Nodeset.attribute.value('@descriptor', 'nvarchar(max)') as [descriptor],
   Nodeset.attribute.value('@identity', 'nvarchar(max)') as [identity],
   isnull(Nodeset.attribute.value('metadata[1]/@equivalent', 'nvarchar(max)'), 'false') as [equivalent],
   Nodeset.attribute.value('metadata[1]/@generator', 'nvarchar(max)') as [generator],
   Nodeset.attribute.value('metadata[1]/@assertive', 'nvarchar(max)') as [assertive],
   Nodeset.attribute.value('metadata[1]/@privacy', 'nvarchar(max)') as [privacy],
   isnull(Nodeset.attribute.value('metadata[1]/@checksum', 'nvarchar(max)'), 'false') as [checksum],
   Nodeset.attribute.value('metadata[1]/@restatable', 'nvarchar(max)') as [restatable],
   Nodeset.attribute.value('metadata[1]/@idempotent', 'nvarchar(max)') as [idempotent],
   ParentNodeset.anchor.value('@mnemonic', 'nvarchar(max)') as [anchorMnemonic],
   ParentNodeset.anchor.value('@descriptor', 'nvarchar(max)') as [anchorDescriptor],
   ParentNodeset.anchor.value('@identity', 'nvarchar(max)') as [anchorIdentity],
   Nodeset.attribute.value('@dataRange', 'nvarchar(max)') as [dataRange],
   Nodeset.attribute.value('@knotRange', 'nvarchar(max)') as [knotRange],
   Nodeset.attribute.value('@timeRange', 'nvarchar(max)') as [timeRange],
   Nodeset.attribute.value('metadata[1]/@deletable', 'nvarchar(max)') as [deletable],
   Nodeset.attribute.value('metadata[1]/@encryptionGroup', 'nvarchar(max)') as [encryptionGroup],
   Nodeset.attribute.value('description[1]/.', 'nvarchar(max)') as [description],
   ParentNodeset.anchor.value('local-name(.)', 'nvarchar(max)') as [parent]
FROM
   [dbo].[_Schema] S
CROSS APPLY
   S.[schema].nodes('/schema/*[local-name() = "anchor" or local-name() = "nexus"]') as ParentNodeset(anchor)
OUTER APPLY
   ParentNodeset.anchor.nodes('attribute') as Nodeset(attribute);
GO
-- Tie view -----------------------------------------------------------------------------------------------------------
-- The tie view shows information about all the ties in a schema. The roles of a tie are role elements, whose type is
-- an anchor, a nexus or a knot, or in schemas from before nexuses anchorRole and knotRole elements.
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo._Tie', 'V') IS NOT NULL
DROP VIEW [dbo].[_Tie]
GO
CREATE VIEW [dbo].[_Tie]
AS
SELECT
   S.version,
   S.activation,
   REPLACE(Nodeset.tie.query('
      for $role in *[local-name() = "role" or local-name() = "anchorRole" or local-name() = "knotRole"]
      return concat($role/@type, "_", $role/@role)
   ').value('.', 'nvarchar(max)'), ' ', '_') as [name],
   Nodeset.tie.value('metadata[1]/@capsule', 'nvarchar(max)') as [capsule],
   Nodeset.tie.value('count(*[local-name() = "role" or local-name() = "anchorRole" or local-name() = "knotRole"])', 'int') as [numberOfRoles],
   Nodeset.tie.query('
      for $role in *[local-name() = "role" or local-name() = "anchorRole" or local-name() = "knotRole"]
      return string($role/@role)
   ').value('.', 'nvarchar(max)') as [roles],
   Nodeset.tie.value('count(anchorRole) + count(role[@type = /schema/anchor/@mnemonic])', 'int') as [numberOfAnchors],
   Nodeset.tie.query('
      for $role in *[local-name() = "anchorRole" or (local-name() = "role" and @type = /schema/anchor/@mnemonic)]
      return string($role/@type)
   ').value('.', 'nvarchar(max)') as [anchors],
   Nodeset.tie.value('count(knotRole) + count(role[@type = /schema/knot/@mnemonic])', 'int') as [numberOfKnots],
   Nodeset.tie.query('
      for $role in *[local-name() = "knotRole" or (local-name() = "role" and @type = /schema/knot/@mnemonic)]
      return string($role/@type)
   ').value('.', 'nvarchar(max)') as [knots],
   Nodeset.tie.value('count(*[local-name() = "role" or local-name() = "anchorRole" or local-name() = "knotRole"][@identifier = "true"])', 'int') as [numberOfIdentifiers],
   Nodeset.tie.query('
      for $role in *[local-name() = "role" or local-name() = "anchorRole" or local-name() = "knotRole"][@identifier = "true"]
      return string($role/@type)
   ').value('.', 'nvarchar(max)') as [identifiers],
   Nodeset.tie.value('@timeRange', 'nvarchar(max)') as [timeRange],
   Nodeset.tie.value('metadata[1]/@generator', 'nvarchar(max)') as [generator],
   Nodeset.tie.value('metadata[1]/@assertive', 'nvarchar(max)') as [assertive],
   Nodeset.tie.value('metadata[1]/@restatable', 'nvarchar(max)') as [restatable],
   Nodeset.tie.value('metadata[1]/@idempotent', 'nvarchar(max)') as [idempotent],
   Nodeset.tie.value('description[1]/.', 'nvarchar(max)') as [description],
   Nodeset.tie.value('count(role[@type = /schema/nexus/@mnemonic])', 'int') as [numberOfNexuses],
   Nodeset.tie.query('
      for $role in role[@type = /schema/nexus/@mnemonic]
      return string($role/@type)
   ').value('.', 'nvarchar(max)') as [nexuses]
FROM
   [dbo].[_Schema] S
CROSS APPLY
   S.[schema].nodes('/schema/tie') as Nodeset(tie);
GO
-- Key view -----------------------------------------------------------------------------------------------------------
-- The key view shows information about all the keys in a schema
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo._Key', 'V') IS NOT NULL
DROP VIEW [dbo].[_Key]
GO
CREATE VIEW [dbo].[_Key]
AS
SELECT
   S.version,
   S.activation,
   Nodeset.keys.value('@of', 'nvarchar(max)') as [of],
   Nodeset.keys.value('@route', 'nvarchar(max)') as [route],
   Nodeset.keys.value('@stop', 'nvarchar(max)') as [stop],
   case
      when [parent] in ('tie', 'nexus')
      then Nodeset.keys.value('../@role', 'nvarchar(max)')
   end as [role],
   case [parent]
      when 'knot'
      then Nodeset.keys.value('concat(../@mnemonic, "_")', 'nvarchar(max)') +
          Nodeset.keys.value('../@descriptor', 'nvarchar(max)')
      when 'attribute'
      then Nodeset.keys.value('concat(../../@mnemonic, "_")', 'nvarchar(max)') +
          Nodeset.keys.value('concat(../@mnemonic, "_")', 'nvarchar(max)') +
          Nodeset.keys.value('concat(../../@descriptor, "_")', 'nvarchar(max)') +
          Nodeset.keys.value('../@descriptor', 'nvarchar(max)')
      when 'tie'
      then REPLACE(Nodeset.keys.query('
            for $role in ../../*[local-name() = "role" or local-name() = "anchorRole" or local-name() = "knotRole"]
            return concat($role/@type, "_", $role/@role)
          ').value('.', 'nvarchar(max)'), ' ', '_')
      when 'nexus'
      then Nodeset.keys.value('concat(../../@mnemonic, "_")', 'nvarchar(max)') +
          Nodeset.keys.value('../../@descriptor', 'nvarchar(max)')
   end as [in],
   [parent]
FROM
   [dbo].[_Schema] S
CROSS APPLY
   S.[schema].nodes('/schema//key') as Nodeset(keys)
CROSS APPLY (
   VALUES (
      case
         when Nodeset.keys.value('local-name(..)', 'nvarchar(max)') in ('anchorRole', 'knotRole')
         then 'tie'
         when Nodeset.keys.value('local-name(..)', 'nvarchar(max)') = 'role' -- of a tie or of a nexus
         then Nodeset.keys.value('local-name(../..)', 'nvarchar(max)')
         else Nodeset.keys.value('local-name(..)', 'nvarchar(max)')
      end
   )
) p ([parent]);
GO
-- Evolution function -------------------------------------------------------------------------------------------------
-- The evolution function shows what the schema looked like at the given
-- point in time with additional information about missing or added
-- modeling components since that time.
--
-- @timepoint The point in time to which you would like to travel.
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo._Evolution', 'IF') IS NOT NULL
DROP FUNCTION [dbo].[_Evolution];
GO
CREATE FUNCTION [dbo].[_Evolution] (
    @timepoint AS datetime2
)
RETURNS TABLE AS
RETURN
WITH constructs AS (
   SELECT
      temporalization,
      [capsule] + '.' + [name] + s.suffix AS [qualifiedName],
      [version],
      [activation]
   FROM
      [dbo].[_Anchor] a
   CROSS APPLY (
      VALUES ('uni', ''), ('bi', ''), ('crt', '')
   ) s (temporalization, suffix)
   UNION ALL
   SELECT
      temporalization,
      [capsule] + '.' + [name] + s.suffix AS [qualifiedName],
      [version],
      [activation]
   FROM
      [dbo].[_Nexus] n
   CROSS APPLY (
      VALUES ('uni', ''), ('bi', ''), ('crt', '')
   ) s (temporalization, suffix)
   UNION ALL
   SELECT
      temporalization,
      [capsule] + '.' + [name] + s.suffix AS [qualifiedName],
      [version],
      [activation]
   FROM
      [dbo].[_Knot] k
   CROSS APPLY (
      VALUES ('uni', ''), ('bi', ''), ('crt', '')
   ) s (temporalization, suffix)
   UNION ALL
   SELECT
      temporalization,
      [capsule] + '.' + [name] + s.suffix AS [qualifiedName],
      [version],
      [activation]
   FROM
      [dbo].[_Attribute] b
   CROSS APPLY (
      VALUES ('uni', ''), ('bi', '_Annex'), ('bi', '_Posit'), ('crt', '_Annex'), ('crt', '_Posit')
   ) s (temporalization, suffix)
   UNION ALL
   SELECT
      temporalization,
      [capsule] + '.' + [name] + s.suffix AS [qualifiedName],
      [version],
      [activation]
   FROM
      [dbo].[_Tie] t
   CROSS APPLY (
      VALUES ('uni', ''), ('bi', '_Annex'), ('bi', '_Posit'), ('crt', '_Annex'), ('crt', '_Posit')
   ) s (temporalization, suffix)
),
selectedSchema AS (
   SELECT TOP 1
      *
   FROM
      [dbo].[_Schema_Expanded]
   WHERE
      [activation] <= @timepoint
   ORDER BY
      [activation] DESC
),
presentConstructs AS (
   SELECT
      C.*
   FROM
      selectedSchema S
   JOIN
      constructs C
   ON
      S.[version] = C.[version]
   AND
      S.temporalization = C.temporalization
),
allConstructs AS (
   SELECT
      C.*
   FROM
      selectedSchema S
   JOIN
      constructs C
   ON
      S.temporalization = C.temporalization
)
SELECT
   COALESCE(P.[version], X.[version]) as [version],
   COALESCE(P.[qualifiedName], T.[qualifiedName]) AS [name],
   COALESCE(P.[activation], X.[activation], T.[create_date]) AS [activation],
   CASE
      WHEN P.[activation] = S.[activation] THEN 'Present'
      WHEN X.[activation] > S.[activation] THEN 'Future'
      WHEN X.[activation] < S.[activation] THEN 'Past'
      ELSE 'Missing'
   END AS Existence
FROM
   presentConstructs P
FULL OUTER JOIN (
   SELECT
      s.[name] + '.' + t.[name] AS [qualifiedName],
      t.[create_date]
   FROM
      sys.tables t
   JOIN
      sys.schemas s
   ON
      s.schema_id = t.schema_id
   WHERE
      t.[type] = 'U'
   AND
      LEFT(t.[name], 1) <> '_'
) T
ON
   T.[qualifiedName] = P.[qualifiedName]
LEFT JOIN
   allConstructs X
ON
   X.[qualifiedName] = T.[qualifiedName]
AND
   X.[activation] = (
      SELECT
         MIN(sub.[activation])
      FROM
         constructs sub
      WHERE
         sub.[qualifiedName] = T.[qualifiedName]
      AND
         sub.[activation] >= T.[create_date]
   )
CROSS APPLY (
   SELECT
      *
   FROM
      selectedSchema
) S;
GO
-- Drop Script Generator ----------------------------------------------------------------------------------------------
-- generates a drop script, that must be run separately, dropping everything in an Anchor Modeled database
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo._GenerateDropScript', 'P') IS NOT NULL
DROP PROCEDURE [dbo].[_GenerateDropScript];
GO
CREATE PROCEDURE [dbo].[_GenerateDropScript] (
   @exclusionPattern varchar(42) = '%.[[][_]%', -- exclude Metadata by default
   @inclusionPattern varchar(42) = '%', -- include everything by default
   @directions varchar(42) = 'Upwards, Downwards', -- do both up and down by default
   @qualifiedName varchar(555) = null -- can specify a single object
)
AS
BEGIN
	set nocount on;
	create table #entities (
		[object_id] int not null unique,
		[schema] varchar(42) not null,
		[entity] varchar(555) not null,
		[type] varchar(10) not null,
		qualifiedName varchar(597) not null,
		primary key (
			[schema],
			[entity]
		)
	);
	insert into #entities (
		[object_id],
		[schema],
		[entity],
		[type],
		qualifiedName
	)
	select
		o.[object_id],
		s.[name],
		o.[name],
		o.[type],
		n.qualifiedName
	from sys.objects o
	join sys.schemas s
	on s.schema_id = o.schema_id
	cross apply (
		values (
			'[' + s.[name] + '].[' + o.[name] + ']'
		)
	) n (qualifiedName)
	where o.[type] not in ('S', 'IT');
	create table #exclusions (
		[object_id] int not null unique,
		[schema] varchar(42) not null,
		[entity] varchar(555) not null,
		qualifiedName varchar(597) not null,
		primary key (
			[schema],
			[entity]
		)
	);
	insert into #exclusions (
		[object_id],
		[schema],
		[entity],
		qualifiedName
	)
	select
		[object_id],
		[schema],
		[entity],
		qualifiedName
	from #entities
	where qualifiedName like @exclusionPattern;
	-- select * from #exclusions;
	create table #inclusions (
		[object_id] int not null unique,
		[schema] varchar(42) not null,
		[entity] varchar(555) not null,
		qualifiedName varchar(597) not null,
		primary key (
			[schema],
			[entity]
		)
	);
	insert into #inclusions (
		[object_id],
		[schema],
		[entity],
		qualifiedName
	)
	select
		[object_id],
		[schema],
		[entity],
		qualifiedName
	from #entities e
	where coalesce(@qualifiedName, qualifiedName) in (qualifiedName, [schema] + '.' + [entity])
	and not exists (
		select top 1 [entity] from #exclusions where [schema] = e.[schema] and [entity] = e.[entity]
	);
	-- select * from #inclusions;
	create table #downward (
		referenced_id int not null unique,
		referenced_schema_name varchar(42) not null,
		referenced_entity_name varchar(555) not null,
		[level] smallint not null,
		[direction] char(1) not null,
		primary key (
			referenced_schema_name,
			referenced_entity_name
		)
	);
	with downward as (
		select
			r.referenced_schema_name,
			r.referenced_entity_name,
			-2 as [level],
			'D' as direction,
			r.referenced_id
		from #inclusions
		cross apply sys.dm_sql_referenced_entities(qualifiedName, 'OBJECT') r
		where r.referenced_minor_id = 0 and r.is_incomplete = 0 and r.referenced_id is not null and r.referenced_schema_name is not null
		union all
		select
			r.referenced_schema_name,
			r.referenced_entity_name,
			d.[level] - 2,
			d.direction,
			r.referenced_id
		from downward d
		cross apply sys.dm_sql_referenced_entities(d.referenced_schema_name + '.' + d.referenced_entity_name, 'OBJECT') r
		where r.referenced_minor_id = 0 and r.is_incomplete = 0 and r.referenced_id is not null and r.referenced_schema_name is not null
	)
	insert into #downward (
		referenced_id,
		referenced_schema_name,
		referenced_entity_name,
		[level],
		[direction]
	)
	select
		referenced_id,
		referenced_schema_name,
		referenced_entity_name,
		max([level]) as [level],
		min([direction]) as [direction]
	from (
		select referenced_id, referenced_schema_name, referenced_entity_name, [level], [direction] from downward
		union all
		select [object_id], [schema], [entity], 0, 'D' from #inclusions
	) d
	where not exists (
		select top 1 [entity] from #exclusions where [schema] = referenced_schema_name and [entity] = referenced_entity_name
	)
	group by
		referenced_id,
		referenced_schema_name,
		referenced_entity_name;
	-- select * from #downward order by level desc;
	create table #entities_at_level (
		[schema] varchar(42) not null,
		[entity] varchar(555) not null,
		qualifiedName varchar(597) not null,
		[level] int null,
		primary key (
			[schema],
			[entity]
		)
	);
	insert into #entities_at_level (
		[schema],
		[entity],
		qualifiedName,
		[level]
	)
	select
		e.[schema],
		e.[entity],
		e.qualifiedName,
		d.[level]
	from #entities e
	left join #downward d
	on d.referenced_schema_name = e.[schema]
	and d.referenced_entity_name = e.[entity]
	where not exists (
		select top 1 [entity] from #exclusions where [schema] = e.[schema] and [entity] = e.[entity]
	);
	create table #upward (
		referenced_id int not null unique,
		referenced_schema_name varchar(42) not null,
		referenced_entity_name varchar(555) not null,
		[level] smallint not null,
		[direction] char(1) not null,
		primary key (
			referenced_schema_name,
			referenced_entity_name
		)
	);
	with upward as (
		select
			referenced_schema_name,
			referenced_entity_name,
			[level],
			direction,
			referenced_id
		from #downward
		union all
		select
			cast(r.referencing_schema_name as varchar(42)),
			cast(r.referencing_entity_name as varchar(555)),
			cast(u.[level] + 2 as smallint), -- series becomes 0, 2, 4, 6, ...
			cast('U' as char(1)),
			r.referencing_id
		from upward u
		cross apply sys.dm_sql_referencing_entities(u.referenced_schema_name + '.' + u.referenced_entity_name, 'OBJECT') r
		join #entities_at_level e
		on e.[schema] = r.referencing_schema_name and e.[entity] = r.referencing_entity_name
		and (e.[level] is null or u.[level] + 2 > e.[level])
		where r.referencing_id <> OBJECT_ID(u.referenced_schema_name + '.' + u.referenced_entity_name)
	)
	insert into #upward (
		referenced_id,
		referenced_schema_name,
		referenced_entity_name,
		[level],
		[direction]
	)
	select
		referenced_id,
		referenced_schema_name,
		referenced_entity_name,
		max([level]) as [level],
		min([direction]) as [direction]
	from upward
	where referenced_schema_name + '.' + referenced_entity_name like @inclusionPattern
	group by
		referenced_id,
		referenced_schema_name,
		referenced_entity_name;
	with adjustment as (
		select
			u.referenced_id,
			fk.referenced_object_id,
			1 as adjustment
		from #upward u
		join sys.foreign_keys fk
		on fk.parent_object_id = u.referenced_id
		union all
		select
			a.referenced_object_id,
			fk.referenced_object_id,
			a.adjustment + 2 -- series becomes 1, 3, 5, 7, ... so ends up between already defined order
		from adjustment a
		join sys.foreign_keys fk
		on fk.parent_object_id = a.referenced_object_id
	)
	update u
		set u.[level] = u.[level] + a.adjustment
	from #upward u
	join adjustment a
	on a.referenced_id = u.referenced_id;
	select
		case
			when t.objectType = 'CHECK'
			then 'ALTER TABLE ' + n.parentName + ' DROP CONSTRAINT ' + u.referenced_entity_name
			else 'DROP ' + t.objectType + ' ' + n.qualifiedName
		end + ';' + CHAR(13) as [text()]
	from #upward u
	join sys.objects o
	on o.object_id = u.referenced_id
	cross apply (
		values (
			'[' + u.referenced_schema_name + '].[' + u.referenced_entity_name + ']',
			'[' + u.referenced_schema_name + '].[' + OBJECT_NAME(o.parent_object_id) + ']'
		)
	) n (qualifiedName, parentName)
	cross apply (
		select
		case o.[type]
			when 'C' then 'CHECK'
			when 'TR' then 'TRIGGER'
			when 'V' then 'VIEW'
			when 'IF' then 'FUNCTION'
			when 'FN' then 'FUNCTION'
			when 'P' then 'PROCEDURE'
			when 'PK' then 'CONSTRAINT'
			when 'UQ' then 'CONSTRAINT'
			when 'F' then 'CONSTRAINT'
			when 'U' then 'TABLE'
		end
		) t (objectType)
	where @directions like '%' + u.direction + '%'
	and t.objectType in (
			'CHECK',
			'VIEW',
			'FUNCTION',
			'PROCEDURE',
			'TABLE'
		)
	order by
		[referenced_schema_name],
		[level] desc,
		[direction] asc,
		case [type]
			when 'C' then 0 -- CHECK CONSTRAINT
			when 'TR' then 1 -- SQL_TRIGGER
			when 'P' then 2 -- SQL_STORED_PROCEDURE
			when 'V' then 3 -- VIEW
			when 'IF' then 4 -- SQL_INLINE_TABLE_VALUED_FUNCTION
			when 'FN' then 5 -- SQL_SCALAR_FUNCTION
			when 'PK' then 6 -- PRIMARY_KEY_CONSTRAINT
			when 'UQ' then 7 -- UNIQUE_CONSTRAINT
			when 'F' then 8 -- FOREIGN_KEY_CONSTRAINT
			when 'U' then 9 -- USER_TABLE
		end asc,
		[referenced_entity_name]
	for xml path('');
END
GO
-- Database Copy Script Generator -------------------------------------------------------------------------------------
-- generates a copy script, that must be run separately, copying all data between two identically modeled databases
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo._GenerateCopyScript', 'P') IS NOT NULL
DROP PROCEDURE [dbo].[_GenerateCopyScript];
GO
CREATE PROCEDURE [dbo]._GenerateCopyScript (
	@source varchar(123),
	@target varchar(123)
)
as
begin
	declare @R char(1);
    set @R = CHAR(13);
	-- stores the built SQL code
	declare @sql varchar(max);
    set @sql = 'USE ' + @target + ';' + @R;
	declare @xml xml;
	-- find which version of the schema that is in effect
	declare @version int;
	select
		@version = max([version])
	from
		[dbo]._Schema;
	-- declare and set other variables we need
	declare @equivalentSuffix varchar(42);
	declare @identitySuffix varchar(42);
	declare @annexSuffix varchar(42);
	declare @positSuffix varchar(42);
	declare @temporalization varchar(42);
	select
		@equivalentSuffix = equivalentSuffix,
		@identitySuffix = identitySuffix,
		@annexSuffix = annexSuffix,
		@positSuffix = positSuffix,
		@temporalization = temporalization
	from
		[dbo]._Schema_Expanded
	where
		[version] = @version;
	-- build non-equivalent knot copy
	set @xml = (
		select
			case
				when [generator] = 'true' then 'SET IDENTITY_INSERT ' + [capsule] + '.' + [name] + ' ON;' + @R
			end,
			'INSERT INTO ' + [capsule] + '.' + [name] + '(' + [columns] + ')' + @R +
			'SELECT ' + [columns] + ' FROM ' + @source + '.' + [capsule] + '.' + [name] + ';' + @R,
			case
				when [generator] = 'true' then 'SET IDENTITY_INSERT ' + [capsule] + '.' + [name] + ' OFF;' + @R
			end
		from
			[dbo]._Knot x
		cross apply (
			select stuff((
				select
					', ' + [name]
				from
					sys.columns
				where
					[object_Id] = object_Id(x.[capsule] + '.' + x.[name])
				and
					is_computed = 0
				for xml path('')
			), 1, 2, '')
		) c ([columns])
		where
			[version] = @version
		and
			isnull(equivalent, 'false') = 'false'
		for xml path('')
	);
	set @sql = @sql + isnull(@xml.value('.', 'varchar(max)'), '');
	-- build equivalent knot copy
	set @xml = (
		select
			case
				when [generator] = 'true' then 'SET IDENTITY_INSERT ' + [capsule] + '.' + [name] + '_' + @identitySuffix + ' ON;' + @R
			end,
			'INSERT INTO ' + [capsule] + '.' + [name] + '_' + @identitySuffix + '(' + [columns] + ')' + @R +
			'SELECT ' + [columns] + ' FROM ' + @source + '.' + [capsule] + '.' + [name] + '_' + @identitySuffix + ';' + @R,
			case
				when [generator] = 'true' then 'SET IDENTITY_INSERT ' + [capsule] + '.' + [name] + '_' + @identitySuffix + ' OFF;' + @R
			end,
			'INSERT INTO ' + [capsule] + '.' + [name] + '_' + @equivalentSuffix + '(' + [columns] + ')' + @R +
			'SELECT ' + [columns] + ' FROM ' + @source + '.' + [capsule] + '.' + [name] + '_' + @equivalentSuffix + ';' + @R
		from
			[dbo]._Knot x
		cross apply (
			select stuff((
				select
					', ' + [name]
				from
					sys.columns
				where
					[object_Id] = object_Id(x.[capsule] + '.' + x.[name])
				and
					is_computed = 0
				for xml path('')
			), 1, 2, '')
		) c ([columns])
		where
			[version] = @version
		and
			isnull(equivalent, 'false') = 'true'
		for xml path('')
	);
	set @sql = @sql + isnull(@xml.value('.', 'varchar(max)'), '');
	-- build anchor copy
	set @xml = (
		select
			case
				when [generator] = 'true' then 'SET IDENTITY_INSERT ' + [capsule] + '.' + [name] + ' ON;' + @R
			end,
			'INSERT INTO ' + [capsule] + '.' + [name] + '(' + [columns] + ')' + @R +
			'SELECT ' + [columns] + ' FROM ' + @source + '.' + [capsule] + '.' + [name] + ';' + @R,
			case
				when [generator] = 'true' then 'SET IDENTITY_INSERT ' + [capsule] + '.' + [name] + ' OFF;' + @R
			end
		from
			[dbo]._Anchor x
		cross apply (
			select stuff((
				select
					', ' + [name]
				from
					sys.columns
				where
					[object_Id] = object_Id(x.[capsule] + '.' + x.[name])
				and
					is_computed = 0
				for xml path('')
			), 1, 2, '')
		) c ([columns])
		where
			[version] = @version
		for xml path('')
	);
	set @sql = @sql + isnull(@xml.value('.', 'varchar(max)'), '');
	-- build nexus copy, after the anchors and knots that its roles reference
	set @xml = (
		select
			case
				when [generator] = 'true' then 'SET IDENTITY_INSERT ' + [capsule] + '.' + [name] + ' ON;' + @R
			end,
			'INSERT INTO ' + [capsule] + '.' + [name] + '(' + [columns] + ')' + @R +
			'SELECT ' + [columns] + ' FROM ' + @source + '.' + [capsule] + '.' + [name] + ';' + @R,
			case
				when [generator] = 'true' then 'SET IDENTITY_INSERT ' + [capsule] + '.' + [name] + ' OFF;' + @R
			end
		from
			[dbo]._Nexus x
		cross apply (
			select stuff((
				select
					', ' + [name]
				from
					sys.columns
				where
					[object_Id] = object_Id(x.[capsule] + '.' + x.[name])
				and
					is_computed = 0
				for xml path('')
			), 1, 2, '')
		) c ([columns])
		where
			[version] = @version
		for xml path('')
	);
	set @sql = @sql + isnull(@xml.value('.', 'varchar(max)'), '');
	-- build attribute copy, of anchors and nexuses
	if (@temporalization in ('bi', 'crt'))
	begin
		set @xml = (
			select
				case
					when [generator] = 'true' then 'SET IDENTITY_INSERT ' + [capsule] + '.' + [name] + '_' + @positSuffix + ' ON;' + @R
				end,
				'INSERT INTO ' + [capsule] + '.' + [name] + '_' + @positSuffix + '(' + [positColumns] + ')' + @R +
				'SELECT ' + [positColumns] + ' FROM ' + @source + '.' + [capsule] + '.' + [name] + '_' + @positSuffix + ';' + @R,
				case
					when [generator] = 'true' then 'SET IDENTITY_INSERT ' + [capsule] + '.' + [name] + '_' + @positSuffix + ' OFF;' + @R
				end,
				'INSERT INTO ' + [capsule] + '.' + [name] + '_' + @annexSuffix + '(' + [annexColumns] + ')' + @R +
				'SELECT ' + [annexColumns] + ' FROM ' + @source + '.' + [capsule] + '.' + [name] + '_' + @annexSuffix + ';' + @R
			from
				[dbo]._Attribute x
			cross apply (
				select stuff((
					select
						', ' + [name]
					from
						sys.columns
					where
						[object_Id] = object_Id(x.[capsule] + '.' + x.[name] + '_' + @positSuffix)
					and
						is_computed = 0
					for xml path('')
				), 1, 2, '')
			) pc ([positColumns])
			cross apply (
				select stuff((
					select
						', ' + [name]
					from
						sys.columns
					where
						[object_Id] = object_Id(x.[capsule] + '.' + x.[name] + '_' + @annexSuffix)
					and
						is_computed = 0
					for xml path('')
				), 1, 2, '')
			) ac ([annexColumns])
			where
				[version] = @version
			for xml path('')
		);
	end
	else -- uni
	begin
		set @xml = (
			select
				'INSERT INTO ' + [capsule] + '.' + [name] + '(' + [columns] + ')' + @R +
				'SELECT ' + [columns] + ' FROM ' + @source + '.' + [capsule] + '.' + [name] + ';' + @R
			from
				[dbo]._Attribute x
			cross apply (
				select stuff((
					select
						', ' + [name]
					from
						sys.columns
					where
						[object_Id] = object_Id(x.[capsule] + '.' + x.[name])
					and
						is_computed = 0
					for xml path('')
				), 1, 2, '')
			) c ([columns])
			where
				[version] = @version
			for xml path('')
		);
	end
	set @sql = @sql + isnull(@xml.value('.', 'varchar(max)'), '');
	-- build tie copy
	if (@temporalization in ('bi', 'crt'))
	begin
		set @xml = (
			select
				case
					when [generator] = 'true' then 'SET IDENTITY_INSERT ' + [capsule] + '.' + [name] + '_' + @positSuffix + ' ON;' + @R
				end,
				'INSERT INTO ' + [capsule] + '.' + [name] + '_' + @positSuffix + '(' + [positColumns] + ')' + @R +
				'SELECT ' + [positColumns] + ' FROM ' + @source + '.' + [capsule] + '.' + [name] + '_' + @positSuffix + ';' + @R,
				case
					when [generator] = 'true' then 'SET IDENTITY_INSERT ' + [capsule] + '.' + [name] + '_' + @positSuffix + ' OFF;' + @R
				end,
				'INSERT INTO ' + [capsule] + '.' + [name] + '_' + @annexSuffix + '(' + [annexColumns] + ')' + @R +
				'SELECT ' + [annexColumns] + ' FROM ' + @source + '.' + [capsule] + '.' + [name] + '_' + @annexSuffix + ';' + @R
			from
				[dbo]._Tie x
			cross apply (
				select stuff((
					select
						', ' + [name]
					from
						sys.columns
					where
						[object_Id] = object_Id(x.[capsule] + '.' + x.[name] + '_' + @positSuffix)
					and
						is_computed = 0
					for xml path('')
				), 1, 2, '')
			) pc ([positColumns])
			cross apply (
				select stuff((
					select
						', ' + [name]
					from
						sys.columns
					where
						[object_Id] = object_Id(x.[capsule] + '.' + x.[name] + '_' + @annexSuffix)
					and
						is_computed = 0
					for xml path('')
				), 1, 2, '')
			) ac ([annexColumns])
			where
				[version] = @version
			for xml path('')
		);
	end
	else -- uni
	begin
		set @xml = (
			select
				'INSERT INTO ' + [capsule] + '.' + [name] + '(' + [columns] + ')' + @R +
				'SELECT ' + [columns] + ' FROM ' + @source + '.' + [capsule] + '.' + [name] + ';' + @R
			from
				[dbo]._Tie x
			cross apply (
				select stuff((
					select
						', ' + [name]
					from
						sys.columns
					where
						[object_Id] = object_Id(x.[capsule] + '.' + x.[name])
					and
						is_computed = 0
					for xml path('')
				), 1, 2, '')
			) c ([columns])
			where
				[version] = @version
			for xml path('')
		);
	end
	set @sql = @sql + isnull(@xml.value('.', 'varchar(max)'), '');
	select @sql for xml path('');
end
go
-- Delete Everything with a Certain Metadata Id -----------------------------------------------------------------------
-- deletes all rows from all tables that have the specified metadata id
-----------------------------------------------------------------------------------------------------------------------
IF Object_ID('dbo._DeleteWhereMetadataEquals', 'P') IS NOT NULL
DROP PROCEDURE [dbo].[_DeleteWhereMetadataEquals];
GO
CREATE PROCEDURE [dbo]._DeleteWhereMetadataEquals (
	@metadataID int,
	@schemaVersion int = null,
	@includeKnots bit = 0
)
as
begin
	declare @sql varchar(max);
	set @sql = 'print ''Null is not a valid value for @metadataId''';
	if(@metadataId is not null)
	begin
		if(@schemaVersion is null)
		begin
			select
				@schemaVersion = max(Version)
			from
				[dbo]._Schema;
		end;
		with constructs as (
			select
				'l' + name as name,
				2 as prio,
				'Metadata' + name as metadataColumn
			from
				[dbo]._Tie
			where
				[version] = @schemaVersion
			union all
			select
				'l' + name as name,
				3 as prio, -- after the ties that may reference a nexus, before what its roles reference
				'Metadata' + mnemonic as metadataColumn
			from
				[dbo]._Nexus
			where
				[version] = @schemaVersion
			union all
			select
				'l' + name as name,
				4 as prio,
				'Metadata' + mnemonic as metadataColumn
			from
				[dbo]._Anchor
			where
				[version] = @schemaVersion
			union all
			select
				name,
				5 as prio,
				'Metadata' + mnemonic as metadataColumn
			from
				[dbo]._Knot
			where
				[version] = @schemaVersion
			and
				@includeKnots = 1
		)
		select
			@sql = (
				select
					'DELETE FROM ' + name + ' WHERE ' + metadataColumn + ' = ' + cast(@metadataId as varchar(max)) + '; '
				from
					constructs
        order by
					prio, name
				for xml
					path('')
			);
	end
	exec(@sql);
end
go
if OBJECT_ID('dbo._FindWhatToRemove', 'P') is not null
drop proc [dbo].[_FindWhatToRemove];
go
-- _FindWhatToRemove finds what else to remove given
-- some input data containing data about to be removed.
--
--	Note that the table #removed must be created and
--	have at least one row before calling this SP. This
--	table will be populated with additional rows during
--	the walking of the ties.
--
--	Parameters:
--
--	@current	The mnemonic of the anchor in which to
--	start the tie walking.
--	@forbid	Comma separated list of anchor mnemonics
--	that never should be walked over.
--	(optional)
--	@visited	Keeps track of which anchors have been
--	visited. Should never be passed to the
--	procedure.
--
--	----------------------------------------------------
--	-- EXAMPLE USAGE
--	----------------------------------------------------
--	if object_id('tempdb..#visited') is not null
--	drop table #visited;
--
--	create table #visited (
--	Visited varchar(max),
--	CurrentRole varchar(42),
--	CurrentMnemonic char(2),
--	Occurrences int,
--	Tie varchar(555),
--	AnchorRole varchar(42),
--	AnchorMnemonic char(2),
--	VisitingOrder int
--	);
--
--	if object_id('tempdb..#removed') is not null
--	drop table #removed;
--	create table #removed (
--	AnchorMnemonic char(2),
--	AnchorID int,
--	primary key (
--	AnchorMnemonic,
--	AnchorID
--	)
--	);
--
--	insert into #removed
--	values ('CO', 3);
--
--	insert into #visited
--	EXEC _FindWhatToRemove 'CO', 'AA';
--
--	select * from #visited;
--	select * from #removed;
create proc [dbo].[_FindWhatToRemove] (
	@current char(2),
	@forbid varchar(max) = null,
	@visited varchar(max) = null
)
as
begin
	-- dummy creation to make intellisense work
	if object_id('tempdb..#removed') is null
	create table #removed (
		AnchorMnemonic char(2),
		AnchorID int,
		primary key (
			AnchorMnemonic,
			AnchorID
		)
	);
	set @visited = isnull(@visited, '');
	if @visited not like '%-' + @current + '%'
	begin
		set @visited = @visited + '-' + @current;
		declare @version int = (select max(version) from [dbo]._Schema);
		declare @ties xml = (
			select
				*
			from (
				select [schema].query('//tie[*[local-name() = "role" or local-name() = "anchorRole"][@type = sql:variable("@current")]]')
				from [dbo]._Schema
				where version = @version
			) t (ties)
		);
		select
			@visited as Visited,
			Tie.value('(../*[local-name() = "role" or local-name() = "anchorRole"][@type = sql:variable("@current")]/@role)[1]', 'varchar(42)') as CurrentRole,
			@current as CurrentMnemonic,
			cast(null as int) as Occurrences,
			replace(Tie.query('
				for $tie in ..
				return <name> {
					for $role in $tie/*[local-name() = "role" or local-name() = "anchorRole" or local-name() = "knotRole"]
					return concat($role/@type, "_", $role/@role)
				} </name>
			').value('name[1]', 'varchar(555)'), ' ', '_') as Tie,
			Tie.value('@role', 'varchar(42)') as AnchorRole,
			Tie.value('@type', 'char(2)') as AnchorMnemonic,
			row_number() over (order by (select 1)) as VisitingOrder
		into #walk
		from @ties.nodes('tie/*[local-name() = "role" or local-name() = "anchorRole"][@type != sql:variable("@current")]') AS t (Tie)
		-- the walk goes over anchors, not over the knots or nexuses that the roles of a tie may also have
		delete #walk where AnchorMnemonic not in (
			select mnemonic from [dbo]._Anchor where [version] = @version
		);
		delete #walk where @forbid + ',' like '%' + AnchorMnemonic + ',%';
		declare @update varchar(max) = (
			select '
				update #walk
				set Occurrences = (
					select count(*)
					from ' + Tie + ' t
					join #removed x
					on x.AnchorMnemonic = ''' + CurrentMnemonic + '''
					and x.AnchorId = t.' + CurrentMnemonic + '_ID_' + CurrentRole + '
				)
				where Tie = ''' + Tie + '''
			' as [text()]
			from #walk
			for xml path(''), type
		).value('.', 'varchar(max)');
		exec(@update);
		select
			substring(Visited, 2, len(Visited)-1) as Visited,
			CurrentRole,
			CurrentMnemonic,
			Occurrences,
			Tie,
			AnchorRole,
			AnchorMnemonic,
			VisitingOrder
		from #walk;
		declare @i int = 0;
		declare @max int = (select max(VisitingOrder) from #walk);
		declare @next char(2);
		declare @occurrences int = 0;
		declare @insert varchar(max);
		declare @tie varchar(555);
		declare @anchor_column varchar(555);
		declare @current_column varchar(555);
		while @i < @max
		begin
			set @i = @i + 1;
			select
				@occurrences = Occurrences,
				@tie = Tie,
				@next = AnchorMnemonic,
				@anchor_column = AnchorMnemonic + '_ID_' + AnchorRole,
				@current_column = CurrentMnemonic + '_ID_' + CurrentRole
			from #walk
			where VisitingOrder = @i;
			if @occurrences > 0
			begin
				set @insert = '
					insert into #removed (AnchorMnemonic, AnchorID)
					select distinct ''' + @next + ''', t.' + @anchor_column + '
					from ' + @tie + ' t
					join #removed x
					on x.AnchorMnemonic = ''' + @current + '''
					and x.AnchorId = t.' + @current_column + '
					left join #removed seen
					on seen.AnchorMnemonic = ''' + @next + '''
					and seen.AnchorId = t.' + @anchor_column + '
					where seen.AnchorId is null;
				';
				exec(@insert);
				exec _FindWhatToRemove @next, @forbid, @visited;
			end
		end
	end
end
go
if OBJECT_ID('dbo._GenerateDeleteScript') is not null
drop proc [dbo]._GenerateDeleteScript;
go
-- _GenerateDeleteScript creates delete statements
-- that can be used to empty a database or parts of
-- a database.
--
--	Parameters:
--
--	@anchorList	An optional parameter specified as a
-- list of anchors to be deleted. If not
-- specified, delete statements will be
-- generated for all anchors.
--
-- EXAMPLE:
-- _GenerateDeleteScript @anchorList = 'AC PE'
--
create proc [dbo]._GenerateDeleteScript (
	@anchorList varchar(max) = null
)
as
begin
	declare @batchSize int = 100000;
	declare @currentVersion int = (
		select max([version]) from _Schema
	);
	select a.[capsule] + '.' + a.[name] as qualifiedName, a.[mnemonic], a.[generator]
	into #anchor
	from [dbo]._Anchor a
	where a.[version] = @currentVersion
	and (@anchorList is null or @anchorList like '%' + a.[mnemonic] + '%');
	select b.[capsule] + '.' + b.[name] as qualifiedName, b.[generator], b.[knotRange]
	into #attribute
	from [dbo]._Attribute b
	join #anchor a
	on a.[mnemonic] = b.[anchorMnemonic]
	where b.[version] = @currentVersion;
	select distinct t.[capsule] + '.' + t.[name] as qualifiedName, t.[generator], t.[knots]
	into #tie
	from [dbo]._Tie t
	join #anchor a
	on t.[anchors] like '%' + a.[mnemonic] + '%'
	where t.[version] = @currentVersion;
	select distinct k.[capsule] + '.' + k.[name] as qualifiedName, k.[generator]
	into #knot
	from [dbo]._Knot k
	outer apply (
		select qualifiedName
		from #tie t
		where t.[knots] like '%' + k.[mnemonic] + '%'
	) kt
	left join #attribute a
	on a.[knotRange] = k.[mnemonic]
	where k.[version] = @currentVersion
	and (kt.qualifiedName is not null or a.qualifiedName is not null)
	and not exists (
		select top 1 t.[knots]
		from [dbo]._Tie t
		where t.[version] = @currentVersion
		and t.[knots] like '%' + k.[mnemonic] + '%'
		and t.[capsule] + '.' + t.[name] not in (
			select qualifiedName from #tie
		)
	)
	and not exists (
		select top 1 a.[mnemonic]
		from [dbo]._Attribute a
		where a.[version] = @currentVersion
		and a.[knotRange] = k.[mnemonic]
		and a.[capsule] + '.' + a.[name] not in (
			select qualifiedName from #attribute
		)
	);
	select
		case
			when ROW_NUMBER() over (order by ordering, qualifiedName) = 1
			then 'DECLARE @deletedRows INT; ' + CHAR(13)
			else ''
		end +
		'SET @deletedRows = 1; ' + CHAR(13) +
		'WHILE @deletedRows != 0 ' + CHAR(13) +
		'BEGIN' + CHAR(13) +
		CHAR(9) + 'DELETE TOP (' + cast(@batchSize as varchar(10)) + ') ' + qualifiedName + '; ' + CHAR(13) +
		CHAR(9) + 'SET @deletedRows = @@ROWCOUNT; ' + CHAR(13) +
		'END' + CHAR(13) +
		case
			when [generator] = 'true'
			then 'DBCC CHECKIDENT (''' + qualifiedName + ''', RESEED, 0); ' + CHAR(13)
			else ''
		end as [text()]
	from (
		select 1 as ordering, qualifiedName, [generator] from #attribute
		union all
		select 2 as ordering, qualifiedName, [generator] from #tie
		union all
		select 3 as ordering, qualifiedName, [generator] from #anchor
		union all
		select 4 as ordering, qualifiedName, [generator] from #knot
	) x
	order by ordering, qualifiedName asc
	for xml path('');
end
go
-- DESCRIPTIONS -------------------------------------------------------------------------------------------------------
