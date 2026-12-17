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
