-- ATTRIBUTES ---------------------------------------------------------------------------------------------------------
--
-- Attributes are mutable properties on anchors or nexuses.
-- Attributes have four flavors: static, historized, knotted static, and knotted historized.
--
-- Static attribute table ---------------------------------------------------------------------------------------------
-- LC_NOT_Lecture_Note table (on LC_Lecture)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public."LC_NOT_Lecture_Note" (
    "LC_NOT_LC_ID" int not null,
    "LC_NOT_Lecture_Note" varchar(42) not null,
    "Metadata_LC_NOT" int not null,
    constraint "fkLC_NOT_Lecture_Note" foreign key (
        "LC_NOT_LC_ID"
    ) references public."LC_Lecture"("LC_ID") RELY,
    constraint "pkLC_NOT_Lecture_Note" primary key (
        "LC_NOT_LC_ID"
    ) RELY
) CLUSTER BY ("LC_NOT_LC_ID");
-- Static attribute table ---------------------------------------------------------------------------------------------
-- LE_NAM_Lecturer_Name table (on LE_Lecturer)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public."LE_NAM_Lecturer_Name" (
    "LE_NAM_LE_ID" int not null,
    "LE_NAM_Lecturer_Name" varchar(42) not null,
    "Metadata_LE_NAM" int not null,
    constraint "fkLE_NAM_Lecturer_Name" foreign key (
        "LE_NAM_LE_ID"
    ) references public."LE_Lecturer"("LE_ID") RELY,
    constraint "pkLE_NAM_Lecturer_Name" primary key (
        "LE_NAM_LE_ID"
    ) RELY
) CLUSTER BY ("LE_NAM_LE_ID");
-- Historized attribute table -----------------------------------------------------------------------------------------
-- LE_TIT_Lecturer_Title table (on LE_Lecturer)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public."LE_TIT_Lecturer_Title" (
    "LE_TIT_LE_ID" int not null,
    "LE_TIT_Lecturer_Title" varchar(42) not null,
    "LE_TIT_ChangedAt" datetime not null,
    "Metadata_LE_TIT" int not null,
    constraint "fkLE_TIT_Lecturer_Title" foreign key (
        "LE_TIT_LE_ID"
    ) references public."LE_Lecturer"("LE_ID") RELY,
    constraint "pkLE_TIT_Lecturer_Title" primary key (
        "LE_TIT_LE_ID",
        "LE_TIT_ChangedAt"
    ) RELY
) CLUSTER BY ("LE_TIT_LE_ID");
-- Static attribute table ---------------------------------------------------------------------------------------------
-- RO_NAM_Room_Name table (on RO_Room)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public."RO_NAM_Room_Name" (
    "RO_NAM_RO_ID" int not null,
    "RO_NAM_Room_Name" varchar(42) not null,
    "Metadata_RO_NAM" int not null,
    constraint "fkRO_NAM_Room_Name" foreign key (
        "RO_NAM_RO_ID"
    ) references public."RO_Room"("RO_ID") RELY,
    constraint "pkRO_NAM_Room_Name" primary key (
        "RO_NAM_RO_ID"
    ) RELY
) CLUSTER BY ("RO_NAM_RO_ID");
-- Static attribute table ---------------------------------------------------------------------------------------------
-- TS_NAM_TimeSlot_Name table (on TS_TimeSlot)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public."TS_NAM_TimeSlot_Name" (
    "TS_NAM_TS_ID" int not null,
    "TS_NAM_TimeSlot_Name" varchar(42) not null,
    "Metadata_TS_NAM" int not null,
    constraint "fkTS_NAM_TimeSlot_Name" foreign key (
        "TS_NAM_TS_ID"
    ) references public."TS_TimeSlot"("TS_ID") RELY,
    constraint "pkTS_NAM_TimeSlot_Name" primary key (
        "TS_NAM_TS_ID"
    ) RELY
) CLUSTER BY ("TS_NAM_TS_ID");
