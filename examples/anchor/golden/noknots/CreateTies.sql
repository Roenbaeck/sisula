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
CREATE TABLE IF NOT EXISTS public."LE_teaches_RO_in_TS_at" (
    "LE_ID_teaches" int not null, 
    "RO_ID_in" int not null, 
    "TS_ID_at" int not null, 
    "LE_teaches_RO_in_TS_at_ChangedAt" datetime not null,
    "Metadata_LE_teaches_RO_in_TS_at" int not null,
    constraint "LE_teaches_RO_in_TS_at_fkLE_teaches" foreign key (
        "LE_ID_teaches"
    ) references public."LE_Lecturer"("LE_ID") RELY, 
    constraint "LE_teaches_RO_in_TS_at_fkRO_in" foreign key (
        "RO_ID_in"
    ) references public."RO_Room"("RO_ID") RELY, 
    constraint "LE_teaches_RO_in_TS_at_fkTS_at" foreign key (
        "TS_ID_at"
    ) references public."TS_TimeSlot"("TS_ID") RELY, 
    constraint "pkLE_teaches_RO_in_TS_at" primary key (
        "RO_ID_in",
        "TS_ID_at",
        "LE_teaches_RO_in_TS_at_ChangedAt"
    ) RELY
) CLUSTER BY (
    "LE_ID_teaches",
    "RO_ID_in",
    "TS_ID_at"
);
-- Static tie table ---------------------------------------------------------------------------------------------------
-- LE_mentors_LE_mentoredBy table (having 2 roles)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public."LE_mentors_LE_mentoredBy" (
    "LE_ID_mentors" int not null, 
    "LE_ID_mentoredBy" int not null, 
    "Metadata_LE_mentors_LE_mentoredBy" int not null,
    constraint "LE_mentors_LE_mentoredBy_fkLE_mentors" foreign key (
        "LE_ID_mentors"
    ) references public."LE_Lecturer"("LE_ID") RELY, 
    constraint "LE_mentors_LE_mentoredBy_fkLE_mentoredBy" foreign key (
        "LE_ID_mentoredBy"
    ) references public."LE_Lecturer"("LE_ID") RELY, 
    constraint "LE_mentors_LE_mentoredBy_uqLE_mentors" unique (
        "LE_ID_mentors"
    ) RELY,
    constraint "LE_mentors_LE_mentoredBy_uqLE_mentoredBy" unique (
        "LE_ID_mentoredBy"
    ) RELY,
    constraint "pkLE_mentors_LE_mentoredBy" primary key (
        "LE_ID_mentors",
        "LE_ID_mentoredBy"
    ) RELY
) CLUSTER BY (
    "LE_ID_mentors",
    "LE_ID_mentoredBy"
);
-- Static tie table ---------------------------------------------------------------------------------------------------
-- LC_about_TS_at table (having 2 roles)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public."LC_about_TS_at" (
    "LC_ID_about" int not null, 
    "TS_ID_at" int not null, 
    "Metadata_LC_about_TS_at" int not null,
    constraint "LC_about_TS_at_fkLC_about" foreign key (
        "LC_ID_about"
    ) references public."LC_Lecture"("LC_ID") RELY, 
    constraint "LC_about_TS_at_fkTS_at" foreign key (
        "TS_ID_at"
    ) references public."TS_TimeSlot"("TS_ID") RELY, 
    constraint "pkLC_about_TS_at" primary key (
        "LC_ID_about"
    ) RELY
) CLUSTER BY (
    "TS_ID_at"
);
