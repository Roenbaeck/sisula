-- DESCRIPTIONS -------------------------------------------------------------------------------------------------------
--
-- Descriptions in the model are added as comments on the schema, tables, and the columns holding values and
-- references, making them available to catalogs and semantic layers. Views get their comments when they are
-- created, since Snowflake does not allow comments on view columns to be added afterwards.
--
COMMENT ON SCHEMA public IS 'The model without knots, with constraints on its ties (docs/CONSTRAINTS.md): the timetable has a second key, and the mentoring tie a constraint of a form that a later version may know. The generated code does not check them, and says so in a comment at its end (SQL/Constraints.sisula).';
