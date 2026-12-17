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
