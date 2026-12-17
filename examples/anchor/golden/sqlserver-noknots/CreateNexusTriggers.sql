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
