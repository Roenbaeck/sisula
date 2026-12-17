-- ANCHORS ------------------------------------------------------------------------------------------------------------
--
-- Anchors are used to store the identities of entities.
-- Anchors are immutable.
--
-- Anchor table -------------------------------------------------------------------------------------------------------
-- LE_Lecturer table (with 2 attributes)
-----------------------------------------------------------------------------------------------------------------------
CREATE SEQUENCE IF NOT EXISTS public."LE_Lecturer_ID_SEQ" START 1 INCREMENT 1;
CREATE TABLE IF NOT EXISTS public."LE_Lecturer" (
    "LE_ID" int default public."LE_Lecturer_ID_SEQ".nextval not null, 
    "Metadata_LE" int not null,
    constraint "pkLE_Lecturer" primary key (
        "LE_ID"
    ) RELY
) CLUSTER BY ("LE_ID");
-- Anchor table -------------------------------------------------------------------------------------------------------
-- RO_Room table (with 1 attributes)
-----------------------------------------------------------------------------------------------------------------------
CREATE SEQUENCE IF NOT EXISTS public."RO_Room_ID_SEQ" START 1 INCREMENT 1;
CREATE TABLE IF NOT EXISTS public."RO_Room" (
    "RO_ID" int default public."RO_Room_ID_SEQ".nextval not null, 
    "Metadata_RO" int not null,
    constraint "pkRO_Room" primary key (
        "RO_ID"
    ) RELY
) CLUSTER BY ("RO_ID");
-- Anchor table -------------------------------------------------------------------------------------------------------
-- TS_TimeSlot table (with 1 attributes)
-----------------------------------------------------------------------------------------------------------------------
CREATE SEQUENCE IF NOT EXISTS public."TS_TimeSlot_ID_SEQ" START 1 INCREMENT 1;
CREATE TABLE IF NOT EXISTS public."TS_TimeSlot" (
    "TS_ID" int default public."TS_TimeSlot_ID_SEQ".nextval not null, 
    "Metadata_TS" int not null,
    constraint "pkTS_TimeSlot" primary key (
        "TS_ID"
    ) RELY
) CLUSTER BY ("TS_ID");
