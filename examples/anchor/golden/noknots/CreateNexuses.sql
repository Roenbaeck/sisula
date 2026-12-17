-- NEXUSES ------------------------------------------------------------------------------------------------------------
--
-- Nexuses are used to store identities for event-like entities.
-- Nexuses are immutable.
--
-- Nexus table --------------------------------------------------------------------------------------------------------
-- LC_Lecture table (with 1 attributes and 2 roles)
-----------------------------------------------------------------------------------------------------------------------
CREATE SEQUENCE IF NOT EXISTS public."LC_Lecture_ID_SEQ" START 1 INCREMENT 1;
CREATE TABLE IF NOT EXISTS public."LC_Lecture" (
    "LC_ID" int default public."LC_Lecture_ID_SEQ".nextval not null, 
    "LE_ID_givenBy" int not null, 
    "RO_ID_heldIn" int not null, 
    constraint "LC_Lecture_fkLE_givenBy" foreign key (
        "LE_ID_givenBy"
    ) references public."LE_Lecturer"("LE_ID") RELY, 
    constraint "LC_Lecture_fkRO_heldIn" foreign key (
        "RO_ID_heldIn"
    ) references public."RO_Room"("RO_ID") RELY, 
    "Metadata_LC" int not null, 
    constraint "pkLC_Lecture" primary key (
        "LC_ID"
    ) RELY
) CLUSTER BY ("LC_ID");
