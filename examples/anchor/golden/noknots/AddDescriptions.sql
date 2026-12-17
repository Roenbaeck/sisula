-- DESCRIPTIONS -------------------------------------------------------------------------------------------------------
--
-- Descriptions in the model are added as comments on the schema, tables, and the columns holding values and
-- references, making them available to catalogs and semantic layers. Views get their comments when they are
-- created, since Snowflake does not allow comments on view columns to be added afterwards.
--
COMMENT ON SCHEMA public IS 'A model without knots: anchors, a nexus with anchor roles, a historized tie with identifiers, a static tie without identifiers and a static tie with a nexus role, none of them knotted. Until 2026-12-17 such a model could not be generated: the bindings asked the knots of the model whether a role was a knot role, and a model without knots has none to ask (SQL/Helpers.js, "knot is undefined").';
