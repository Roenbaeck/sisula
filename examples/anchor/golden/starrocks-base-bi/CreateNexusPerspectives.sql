-- NEXUS TEMPORAL PERSPECTIVES ----------------------------------------------------------------------------------------
--
-- Bitemporal nexus perspectives: time traveling (t), latest (l), point-in-time (p), now (n) and difference (d), all
-- views. They are made as the anchor perspectives are, and read the same variables: @changingTimepoint and
-- @positingTimepoint, and @intervalStart, @intervalEnd and @selection. The posit of an attribute is found with GROUP BYs
-- and max_by() and not with a window, so that a query that does not use the attribute does not read it.
--
CREATE OR REPLACE VIEW `public`.`tEV_Event` AS
SELECT
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_wasHeldAt`,
    `EV`.`PR_ID_wasPlayed`,
    `kETY_of`.`ETY_EventType` AS `of_ETY_EventType`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_ID`,
    `DAT`.`EV_DAT_PositedAt`,
    `DAT`.`EV_DAT_Reliability`,
    `DAT`.`EV_DAT_Event_Date`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Reliability`,
    `AUD`.`EV_AUD_Event_Audience`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Reliability`,
    `REV`.`EV_REV_Event_Revenue`
FROM
    `public`.`EV_Event` `EV`
LEFT JOIN
    `public`.`ETY_EventType` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_DAT_EV_ID`,
        max_by(a.`Metadata_EV_DAT`, a.`EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
        max_by(p.`EV_DAT_ID`, a.`EV_DAT_PositedAt`) AS `EV_DAT_ID`,
        max(a.`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
        max_by(a.`EV_DAT_Reliability`, a.`EV_DAT_PositedAt`) AS `EV_DAT_Reliability`,
        max_by(p.`EV_DAT_Event_Date`, a.`EV_DAT_PositedAt`) AS `EV_DAT_Event_Date`
    FROM
        `public`.`EV_DAT_Event_Date_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_DAT_ID`,
            max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
            max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
            max_by(`EV_DAT_Reliability`, `EV_DAT_PositedAt`) AS `EV_DAT_Reliability`
        FROM
            `public`.`EV_DAT_Event_Date_Annex`
        WHERE
            `EV_DAT_PositedAt` <= CAST(@positingTimepoint AS datetime)
        GROUP BY
            `EV_DAT_ID`
    ) a
    ON
        a.`EV_DAT_ID` = p.`EV_DAT_ID`
    WHERE
        a.`EV_DAT_Reliability` = 1
    GROUP BY
        p.`EV_DAT_EV_ID`
) `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_AUD_EV_ID`,
        max_by(a.`Metadata_EV_AUD`, a.`EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
        max_by(p.`EV_AUD_ID`, a.`EV_AUD_PositedAt`) AS `EV_AUD_ID`,
        max(a.`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
        max_by(a.`EV_AUD_Reliability`, a.`EV_AUD_PositedAt`) AS `EV_AUD_Reliability`,
        max_by(p.`EV_AUD_Event_Audience`, a.`EV_AUD_PositedAt`) AS `EV_AUD_Event_Audience`
    FROM
        `public`.`EV_AUD_Event_Audience_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_AUD_ID`,
            max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
            max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
            max_by(`EV_AUD_Reliability`, `EV_AUD_PositedAt`) AS `EV_AUD_Reliability`
        FROM
            `public`.`EV_AUD_Event_Audience_Annex`
        WHERE
            `EV_AUD_PositedAt` <= CAST(@positingTimepoint AS datetime)
        GROUP BY
            `EV_AUD_ID`
    ) a
    ON
        a.`EV_AUD_ID` = p.`EV_AUD_ID`
    WHERE
        a.`EV_AUD_Reliability` = 1
    GROUP BY
        p.`EV_AUD_EV_ID`
) `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_REV_EV_ID`,
        max_by(a.`Metadata_EV_REV`, a.`EV_REV_PositedAt`) AS `Metadata_EV_REV`,
        max_by(p.`EV_REV_ID`, a.`EV_REV_PositedAt`) AS `EV_REV_ID`,
        max(a.`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
        max_by(a.`EV_REV_Reliability`, a.`EV_REV_PositedAt`) AS `EV_REV_Reliability`,
        max_by(p.`EV_REV_Event_Revenue`, a.`EV_REV_PositedAt`) AS `EV_REV_Event_Revenue`
    FROM
        `public`.`EV_REV_Event_Revenue_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_REV_ID`,
            max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
            max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
            max_by(`EV_REV_Reliability`, `EV_REV_PositedAt`) AS `EV_REV_Reliability`
        FROM
            `public`.`EV_REV_Event_Revenue_Annex`
        WHERE
            `EV_REV_PositedAt` <= CAST(@positingTimepoint AS datetime)
        GROUP BY
            `EV_REV_ID`
    ) a
    ON
        a.`EV_REV_ID` = p.`EV_REV_ID`
    WHERE
        a.`EV_REV_Reliability` = 1
    GROUP BY
        p.`EV_REV_EV_ID`
) `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
;
CREATE OR REPLACE VIEW `public`.`lEV_Event` AS
SELECT
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_wasHeldAt`,
    `EV`.`PR_ID_wasPlayed`,
    `kETY_of`.`ETY_EventType` AS `of_ETY_EventType`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_ID`,
    `DAT`.`EV_DAT_PositedAt`,
    `DAT`.`EV_DAT_Reliability`,
    `DAT`.`EV_DAT_Event_Date`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Reliability`,
    `AUD`.`EV_AUD_Event_Audience`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Reliability`,
    `REV`.`EV_REV_Event_Revenue`
FROM
    `public`.`EV_Event` `EV`
LEFT JOIN
    `public`.`ETY_EventType` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_DAT_EV_ID`,
        max_by(a.`Metadata_EV_DAT`, a.`EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
        max_by(p.`EV_DAT_ID`, a.`EV_DAT_PositedAt`) AS `EV_DAT_ID`,
        max(a.`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
        max_by(a.`EV_DAT_Reliability`, a.`EV_DAT_PositedAt`) AS `EV_DAT_Reliability`,
        max_by(p.`EV_DAT_Event_Date`, a.`EV_DAT_PositedAt`) AS `EV_DAT_Event_Date`
    FROM
        `public`.`EV_DAT_Event_Date_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_DAT_ID`,
            max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
            max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
            max_by(`EV_DAT_Reliability`, `EV_DAT_PositedAt`) AS `EV_DAT_Reliability`
        FROM
            `public`.`EV_DAT_Event_Date_Annex`
        GROUP BY
            `EV_DAT_ID`
    ) a
    ON
        a.`EV_DAT_ID` = p.`EV_DAT_ID`
    WHERE
        a.`EV_DAT_Reliability` = 1
    GROUP BY
        p.`EV_DAT_EV_ID`
) `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_AUD_EV_ID`,
        max_by(a.`Metadata_EV_AUD`, a.`EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
        max_by(p.`EV_AUD_ID`, a.`EV_AUD_PositedAt`) AS `EV_AUD_ID`,
        max(a.`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
        max_by(a.`EV_AUD_Reliability`, a.`EV_AUD_PositedAt`) AS `EV_AUD_Reliability`,
        max_by(p.`EV_AUD_Event_Audience`, a.`EV_AUD_PositedAt`) AS `EV_AUD_Event_Audience`
    FROM
        `public`.`EV_AUD_Event_Audience_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_AUD_ID`,
            max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
            max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
            max_by(`EV_AUD_Reliability`, `EV_AUD_PositedAt`) AS `EV_AUD_Reliability`
        FROM
            `public`.`EV_AUD_Event_Audience_Annex`
        GROUP BY
            `EV_AUD_ID`
    ) a
    ON
        a.`EV_AUD_ID` = p.`EV_AUD_ID`
    WHERE
        a.`EV_AUD_Reliability` = 1
    GROUP BY
        p.`EV_AUD_EV_ID`
) `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_REV_EV_ID`,
        max_by(a.`Metadata_EV_REV`, a.`EV_REV_PositedAt`) AS `Metadata_EV_REV`,
        max_by(p.`EV_REV_ID`, a.`EV_REV_PositedAt`) AS `EV_REV_ID`,
        max(a.`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
        max_by(a.`EV_REV_Reliability`, a.`EV_REV_PositedAt`) AS `EV_REV_Reliability`,
        max_by(p.`EV_REV_Event_Revenue`, a.`EV_REV_PositedAt`) AS `EV_REV_Event_Revenue`
    FROM
        `public`.`EV_REV_Event_Revenue_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_REV_ID`,
            max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
            max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
            max_by(`EV_REV_Reliability`, `EV_REV_PositedAt`) AS `EV_REV_Reliability`
        FROM
            `public`.`EV_REV_Event_Revenue_Annex`
        GROUP BY
            `EV_REV_ID`
    ) a
    ON
        a.`EV_REV_ID` = p.`EV_REV_ID`
    WHERE
        a.`EV_REV_Reliability` = 1
    GROUP BY
        p.`EV_REV_EV_ID`
) `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
;
CREATE OR REPLACE VIEW `public`.`pEV_Event` AS
SELECT
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_wasHeldAt`,
    `EV`.`PR_ID_wasPlayed`,
    `kETY_of`.`ETY_EventType` AS `of_ETY_EventType`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_ID`,
    `DAT`.`EV_DAT_PositedAt`,
    `DAT`.`EV_DAT_Reliability`,
    `DAT`.`EV_DAT_Event_Date`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Reliability`,
    `AUD`.`EV_AUD_Event_Audience`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Reliability`,
    `REV`.`EV_REV_Event_Revenue`
FROM
    `public`.`EV_Event` `EV`
LEFT JOIN
    `public`.`ETY_EventType` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_DAT_EV_ID`,
        max_by(a.`Metadata_EV_DAT`, a.`EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
        max_by(p.`EV_DAT_ID`, a.`EV_DAT_PositedAt`) AS `EV_DAT_ID`,
        max(a.`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
        max_by(a.`EV_DAT_Reliability`, a.`EV_DAT_PositedAt`) AS `EV_DAT_Reliability`,
        max_by(p.`EV_DAT_Event_Date`, a.`EV_DAT_PositedAt`) AS `EV_DAT_Event_Date`
    FROM
        `public`.`EV_DAT_Event_Date_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_DAT_ID`,
            max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
            max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
            max_by(`EV_DAT_Reliability`, `EV_DAT_PositedAt`) AS `EV_DAT_Reliability`
        FROM
            `public`.`EV_DAT_Event_Date_Annex`
        GROUP BY
            `EV_DAT_ID`
    ) a
    ON
        a.`EV_DAT_ID` = p.`EV_DAT_ID`
    WHERE
        a.`EV_DAT_Reliability` = 1
    GROUP BY
        p.`EV_DAT_EV_ID`
) `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_AUD_EV_ID`,
        max_by(a.`Metadata_EV_AUD`, a.`EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
        max_by(p.`EV_AUD_ID`, a.`EV_AUD_PositedAt`) AS `EV_AUD_ID`,
        max(a.`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
        max_by(a.`EV_AUD_Reliability`, a.`EV_AUD_PositedAt`) AS `EV_AUD_Reliability`,
        max_by(p.`EV_AUD_Event_Audience`, a.`EV_AUD_PositedAt`) AS `EV_AUD_Event_Audience`
    FROM
        `public`.`EV_AUD_Event_Audience_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_AUD_ID`,
            max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
            max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
            max_by(`EV_AUD_Reliability`, `EV_AUD_PositedAt`) AS `EV_AUD_Reliability`
        FROM
            `public`.`EV_AUD_Event_Audience_Annex`
        GROUP BY
            `EV_AUD_ID`
    ) a
    ON
        a.`EV_AUD_ID` = p.`EV_AUD_ID`
    WHERE
        a.`EV_AUD_Reliability` = 1
    GROUP BY
        p.`EV_AUD_EV_ID`
) `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_REV_EV_ID`,
        max_by(a.`Metadata_EV_REV`, a.`EV_REV_PositedAt`) AS `Metadata_EV_REV`,
        max_by(p.`EV_REV_ID`, a.`EV_REV_PositedAt`) AS `EV_REV_ID`,
        max(a.`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
        max_by(a.`EV_REV_Reliability`, a.`EV_REV_PositedAt`) AS `EV_REV_Reliability`,
        max_by(p.`EV_REV_Event_Revenue`, a.`EV_REV_PositedAt`) AS `EV_REV_Event_Revenue`
    FROM
        `public`.`EV_REV_Event_Revenue_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_REV_ID`,
            max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
            max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
            max_by(`EV_REV_Reliability`, `EV_REV_PositedAt`) AS `EV_REV_Reliability`
        FROM
            `public`.`EV_REV_Event_Revenue_Annex`
        GROUP BY
            `EV_REV_ID`
    ) a
    ON
        a.`EV_REV_ID` = p.`EV_REV_ID`
    WHERE
        a.`EV_REV_Reliability` = 1
    GROUP BY
        p.`EV_REV_EV_ID`
) `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
;
CREATE OR REPLACE VIEW `public`.`nEV_Event` AS
SELECT
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_wasHeldAt`,
    `EV`.`PR_ID_wasPlayed`,
    `kETY_of`.`ETY_EventType` AS `of_ETY_EventType`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_ID`,
    `DAT`.`EV_DAT_PositedAt`,
    `DAT`.`EV_DAT_Reliability`,
    `DAT`.`EV_DAT_Event_Date`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Reliability`,
    `AUD`.`EV_AUD_Event_Audience`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Reliability`,
    `REV`.`EV_REV_Event_Revenue`
FROM
    `public`.`EV_Event` `EV`
LEFT JOIN
    `public`.`ETY_EventType` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_DAT_EV_ID`,
        max_by(a.`Metadata_EV_DAT`, a.`EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
        max_by(p.`EV_DAT_ID`, a.`EV_DAT_PositedAt`) AS `EV_DAT_ID`,
        max(a.`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
        max_by(a.`EV_DAT_Reliability`, a.`EV_DAT_PositedAt`) AS `EV_DAT_Reliability`,
        max_by(p.`EV_DAT_Event_Date`, a.`EV_DAT_PositedAt`) AS `EV_DAT_Event_Date`
    FROM
        `public`.`EV_DAT_Event_Date_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_DAT_ID`,
            max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
            max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
            max_by(`EV_DAT_Reliability`, `EV_DAT_PositedAt`) AS `EV_DAT_Reliability`
        FROM
            `public`.`EV_DAT_Event_Date_Annex`
        GROUP BY
            `EV_DAT_ID`
    ) a
    ON
        a.`EV_DAT_ID` = p.`EV_DAT_ID`
    WHERE
        a.`EV_DAT_Reliability` = 1
    GROUP BY
        p.`EV_DAT_EV_ID`
) `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_AUD_EV_ID`,
        max_by(a.`Metadata_EV_AUD`, a.`EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
        max_by(p.`EV_AUD_ID`, a.`EV_AUD_PositedAt`) AS `EV_AUD_ID`,
        max(a.`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
        max_by(a.`EV_AUD_Reliability`, a.`EV_AUD_PositedAt`) AS `EV_AUD_Reliability`,
        max_by(p.`EV_AUD_Event_Audience`, a.`EV_AUD_PositedAt`) AS `EV_AUD_Event_Audience`
    FROM
        `public`.`EV_AUD_Event_Audience_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_AUD_ID`,
            max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
            max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
            max_by(`EV_AUD_Reliability`, `EV_AUD_PositedAt`) AS `EV_AUD_Reliability`
        FROM
            `public`.`EV_AUD_Event_Audience_Annex`
        GROUP BY
            `EV_AUD_ID`
    ) a
    ON
        a.`EV_AUD_ID` = p.`EV_AUD_ID`
    WHERE
        a.`EV_AUD_Reliability` = 1
    GROUP BY
        p.`EV_AUD_EV_ID`
) `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the posit for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        p.`EV_REV_EV_ID`,
        max_by(a.`Metadata_EV_REV`, a.`EV_REV_PositedAt`) AS `Metadata_EV_REV`,
        max_by(p.`EV_REV_ID`, a.`EV_REV_PositedAt`) AS `EV_REV_ID`,
        max(a.`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
        max_by(a.`EV_REV_Reliability`, a.`EV_REV_PositedAt`) AS `EV_REV_Reliability`,
        max_by(p.`EV_REV_Event_Revenue`, a.`EV_REV_PositedAt`) AS `EV_REV_Event_Revenue`
    FROM
        `public`.`EV_REV_Event_Revenue_Posit` p
    JOIN (
        -- the latest annex row of each posit
        SELECT
            `EV_REV_ID`,
            max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
            max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
            max_by(`EV_REV_Reliability`, `EV_REV_PositedAt`) AS `EV_REV_Reliability`
        FROM
            `public`.`EV_REV_Event_Revenue_Annex`
        GROUP BY
            `EV_REV_ID`
    ) a
    ON
        a.`EV_REV_ID` = p.`EV_REV_ID`
    WHERE
        a.`EV_REV_Reliability` = 1
    GROUP BY
        p.`EV_REV_EV_ID`
) `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
;
