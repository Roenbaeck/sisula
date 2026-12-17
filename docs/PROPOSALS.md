# Proposals for the language

What the templates that use Sisula show is missing from it, measured on 2026-12-10, and what to add. Each proposal says
what it would replace, how it would read, and what it costs. `LANGUAGE.md` describes the language as it is; a proposal
moves there when it is implemented.

| Proposal | Status |
|---|---|
| 1. A line guard, `$/ when` | released in 1.2.0, in both renderers; described in `LANGUAGE.md` |
| 2. `$/ elif` | released in 1.2.0, in both renderers; described in `LANGUAGE.md` |
| 3. Paths as the branches of a conditional token | released in 1.2.0, in both renderers; described in `LANGUAGE.md` |
| 4. Fragments: written once, used where they are needed | step one (in a template) released in 1.2.0, in both renderers; described in `LANGUAGE.md`. Step two (between templates) on hold, see below |

The plan of 2026-12-10 is done: 3 and 4 were implemented in the JavaScript, the C# renderer was brought to the same language
(1.1.0, 1.1.1 and all four), 1.2.0 was released and taken into the Anchor Modeler and dw-framework, and their templates were
rewritten with it (the Anchor Modeler's from 69,483 lines to 59,085, with the same output).

## What was measured

All the templates that use the language:

- the Anchor Modeler's generators (anchor `d62b407`, `SQL/`): 326 templates, 69,483 lines, for seven databases and three
  temporalizations;
- dw-framework's generators (dw-framework `9eb45b5`, `sisulets/`): 20 templates, 1,859 lines.

A script read every template line by line and counted the shapes below. The counts are for the Anchor Modeler; dw-framework
shows the same shapes, in proportion.

| What the templates do | How often | What is missing |
|---|---|---|
| A block `$/ if` around one line, to leave the line out: 3 lines for 1 | 4,287 blocks, about 12,900 lines (18 %) | a way to leave out one line |
| Blocks that occur more than once in the same template | 45 % of the lines are in a five-line block that occurs again in the same file | fragments |
| Blocks that occur in another template of the same database | 57 % to 72 % of the lines, by database, are in an eight-line block found in another template | fragments shared between templates |
| A block `$/ if` / `$/ else` that chooses between two lines that differ in a name | 739 | a choice between paths |
| A `derive.js` entry that only picks one of two names (`uniqueColumnName`, `comparedColumnName`; removed 2026-12-17) | in every database | a choice between paths |
| `$/ else` followed straight by a nested `$/ if` | 90 | `$/ elif` |

The condition `schema.METADATA` alone opens 1,621 block ifs, nearly all around one line: the metadata column of a table, a
view or a function.

## 1. A line guard: `$/ when`

**What it replaces.** An optional line now takes three:

    $/ if schema.METADATA
        "$anchor.metadataColumnName$" $schema.metadata.metadataType$,
    $/ endif

The inline if cannot do it, because a line that holds only an inline if renders as an empty line when its branch is
empty. A conditional token cannot either: it leaves the line, and its branches are literals.

**How it reads.** A guard at the end of a line of content keeps the line when the condition holds and leaves it out,
newline and all, when it does not:

        "$anchor.metadataColumnName$" $schema.metadata.metadataType$,   $/ when schema.METADATA

- The condition is the expression of `$/ if`, with the loop variables in scope.
- The guard and the spaces before it are not part of the line, so guards can be aligned.
- It guards one line of content, never a directive: a guard on `$/ if`, `$/ foreach` or their ends is an error.
- The guard is the last thing on the line, after any inline comment is removed. Inside the literal of a conditional token,
  `$/ when` is text.

**Why at the end.** Lists of columns read as lists, with the condition beside the line it decides on. A guard at the start
would push the columns out of line.

**What it saves.** Tried on a copy of the Anchor Modeler's templates (anchor `d62b407`): a script rewrote all 4,287 block ifs
around one line as guarded lines, which took the templates from 69,483 lines to 60,909 (12 % fewer). The base model of every
database and temporalization (21 models) still rendered byte-identical to its golden files, through both renderers (379
renderings through the C#).

## 2. `$/ elif`

**What it replaces.** A choice between more than two branches nests:

    $/ if role.entity
        'no row in $role.entity.name$ for $role.columnName$',
    $/ else
    $/ if role.knot.isEquivalent
        'no row in $role.knot.identityName$ for $role.columnName$',
    $/ else
        'no row in $role.knot.name$ for $role.columnName$',
    $/ endif
    $/ endif

**How it reads.**

    $/ if role.entity
        'no row in $role.entity.name$ for $role.columnName$',
    $/ elif role.knot.isEquivalent
        'no row in $role.knot.identityName$ for $role.columnName$',
    $/ else
        'no row in $role.knot.name$ for $role.columnName$',
    $/ endif

- The conditions are tested in order, and the first that holds decides; `$/ else` is rendered when none does.
- `$/ elif` after `$/ else` is an error.
- The inline if takes it too: `$/ if a X $/ elif b Y $/ else Z $/ endif`, with the same rules for spaces as `$/ else`.

## 3. Paths as the branches of a conditional token

**What it replaces.** The 739 choices between two lines that differ in one name, and the entries in `derive.js` that only
pick a name:

    knot.uniqueColumnName = knot.hasChecksum() ? knot.checksumColumnName : knot.valueColumnName;

**How it would read.**

    ${knot.hasChecksum ? knot.checksumColumnName : knot.valueColumnName}$

- A branch is a literal, as now, or a path; its value is rendered as a plain token renders it.
- A value is still never read again as template text, so the single pass holds.
- Decided when it was implemented: the escaping forms (`$'...'$`, `$|...|$`) get no conditional variants, and a branch
  cannot be another conditional (`a ? x : b ? y : z`); `$/ if` and `$/ elif` do that. Either can be added if the templates
  show a need.

On 2026-12-17 the Anchor Modeler's `derive.js` entries that only picked a name were removed: `uniqueColumnName` and
`comparedColumnName` in six databases, and SQL Server's `equivalentKnotColumnName`. Their 91 uses in 15 templates are
conditional tokens now, so the choice is read where the name is used. StarRocks's `derive.js` still makes the choice once,
for itself, to name the column of a knot's unique key.

## 4. Fragments

**What it replaces.** The same block written two or three times in a template. In `SQL/Snowflake/uni/CreateAnchorPerspectives.sisula`
the 37-line column list of the latest, point-in-time and now perspectives occurs three times, and an 86-line block twice. The
copies use the same variable names, so a fragment that is rendered with the variables in scope where it is used would serve
all of them:

    $/ define anchorColumns
    ...
    $/ enddefine

    $/ use anchorColumns

**Step one, in a template.** Only the engine changes. A fragment is defined before it is used, in the same template, and is
rendered where `$/ use` is, as if its lines were written there. Up to about 15,000 lines of the Anchor Modeler's templates
are such copies.

As implemented: a fragment is known from its `$/ define` on, in every block of the template; defining a name again replaces it
from there on; a line guard can decide on a `$/ use`; a fragment cannot hold a definition, and one that uses itself is an
error. It takes no arguments. Tried on a copy of `SQL/Snowflake/uni/CreateAnchorPerspectives.sisula`: its 38-line list of
returned columns (six copies) and 37-line list of selected columns (three copies) as two fragments took the template from
834 lines to 583, and it still rendered byte-identical for all 13 unitemporal Snowflake models.

**Step two, between templates.** Most of the repetition between templates is between the bitemporal and the concurrent-
reliance-temporal version of a template (950 lines shared by one pair), and between the perspectives of anchors and of
nexuses. Sharing a fragment between templates needs every host to give the engine another template by name: the modeler, the
portable generators, the generator in Snowflake (its template table) and SQL Server. The perspectives of nexuses would also
need the fragment to take an argument, such as `$/ use columns with entity = nexus`. This is the larger change, and is for
after step one.

**Step two is on hold (2026-12-17),** for what it would cost the reader. The proposal stays, and the fragments of step one
are what it would build on.

- A template could no longer be read from top to bottom. Today a template shows all the SQL it generates, and the definition
  of a fragment is in the same file. With shared fragments part of the SQL is in another file, and following a difference in
  a golden file back to its source means finding which shared file wrote the line.
- A fragment is rendered with the variables in scope where it is used. A shared one depends on every template that uses it
  naming its loop variables alike, and neither file says so: renaming `attribute` in one template changes what a shared
  fragment means there. The golden files would catch it, but the templates would not show it.
- The perspectives of anchors and of nexuses differ in about 40 % of their lines (the nexus ones add about 200 lines and
  drop about 100 of about 470) and name their loop variable differently. Sharing between them needs arguments, and a
  fragment that reads `$entity.capsule$` is a step further from the model than one that reads `$anchor.capsule$`.
- `check-template.ps1 -Since` checks the templates whose files changed. A change to a shared file changes the output of
  templates whose files did not change, so the tool would have to know which templates use which file.

**An alternative for the bitemporal and concurrent-reliance-temporal pairs,** measured on 17 pairs of Snowflake, SQL Server
and PostgreSQL: in 11 of them, 91 to 99 % of the bitemporal template is unchanged in the concurrent-reliance-temporal one,
which adds the parts of the positor (attributes, ties, anchor triggers, integrity checks). One template for both, with a
guard on the temporalization for the lines of the positor and a conditional token where a line differs, keeps everything in
one file and shows the difference where it is; both directives list the same file. The other pairs differ too much for it:
the tie perspectives keep 58 to 67 % of the bitemporal lines, the anchor perspectives 77 to 85 %, and SQL Server's tie
triggers 41 %. Not tried yet.

## Not proposed

The templates give no reason for these:

- **Parentheses in conditions.** Of 8,530 conditions, 2 mix `and` and `or`.
- **Counting and arithmetic.** `index()` and `count()` are not used, and the counts in the bindings (`attributeCount`,
  `roleCount`) are used only in comments.
- **`order by` in a foreach.** Not used.

Conditional tokens, from version 1.1.0, are not used yet. 736 inline ifs that only add a comma between items could be
written as `${not x.last() ? ","}$`.

## What a change costs

Every change to the language is made in two renderers, which must give the same output: `core/sisula.js` (ES5, also run by
Jint and in Snowflake) and the C# renderer in `sisula-mssql`, which runs inside SQL Server in production. Each change needs:

- fixtures in `tests/fixtures/`, run by `tests/run.ps1` against the JavaScript and by `sisula-mssql`'s
  `tests/run-fixtures.ps1` against the C#;
- `LANGUAGE.md`, and the keywords of the playground;
- a release (a tag), after which each consumer takes the engine deliberately: the Anchor Modeler (`tools/sync-sisula.ps1`),
  dw-framework (`code/sisula.js`), and the generators built from the Anchor Modeler.

Rewriting templates to use a new feature is then a refactoring with a safety net: the golden files of the Anchor Modeler's
generators (213 models) must stay byte-identical, through both renderers.

**The C# renderer caught up** (sisula-mssql, branch `language-elif-when`). It had not implemented 1.1.0 and 1.1.1: on
2026-12-10, 11 of the 100 fixtures failed against it (conditional tokens, a path with Unicode letters and digits, and the
playground's SELECT example). Its rendering of scripts and lines was ported from `core/sisula.js` as it is now (the directive
view, `RenderContent`, the line guard, `$/ elif`, fragments), and it takes the characters of a path from there
(`scripts/update-path-characters.ps1`). All 150 fixtures pass against both renderers.

**Found on the way:** a loop over plain values (`"cs": ["a", "b"]`) was not handled alike: the JavaScript rendered `$c$` as
the value, the C# as an empty string. The C# now renders the value too, which two fixtures of 1.1.0 expect. Neither renderer
compares such a value in a condition (`$/ if c != "b"`). The templates loop over objects, so nothing depends on it. To
decide: what a loop variable that is a plain value means in a condition.
