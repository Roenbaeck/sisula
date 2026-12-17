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
