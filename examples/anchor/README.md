# Checking Anchor's generators: the models, the golden files and the tools

The Anchor Modeler generates SQL for SQL Server, Snowflake, PostgreSQL, Vertica, BigQuery, Oracle and StarRocks (uni-, bi- and
concurrent-reliance-temporal) from declarative Sisula templates over JSON bindings. This folder was called
`anchor-snowflake` until it held SQL Server too, so older commits name it that way.

**The templates live in the Anchor repository**, as `SQL/<Database>/{uni,bi,crt}/*.sisula`, listed by Anchor's
`<Database>_{uni,bi,crt}.directive`, and the modeler renders them with the vendored engine (`modules/sisula.js`). This folder is
what checks them: the models, the golden files, and the tools that compare. The golden files of Snowflake and SQL Server were
first made by the original JScript sisulets, which were the independent check while the templates were written; once the output
had been run on a server those sisulets, and the legacy directives that listed them, were removed from Anchor, and the original
evaluator (the Sisulator) was retired on 2026-11-16. They are in the git history of both repositories (`tools/golden.ps1` here, at
commit `2115504`, shows how they were run). The golden files are approved output now: a change to a template changes them, and the
change is read in `git diff` before it is committed. What checks them independently is below.

Every model in `models/` is checked these ways:

| Check | Compares | Needs |
|---|---|---|
| `tools\run-all.ps1` | Anchor's templates' output, per template and as a whole, with the golden files | PowerShell, an Anchor checkout |
| `tools\check-template.ps1` | some templates rather than all: each one named (`-Template`), or each one changed since a commit (`-Since master`), for the models whose directive lists it, with its golden files, and with `-CSharp` through the C# renderer too. One template takes a minute or two, where `run-all.ps1` takes half an hour; a change to `Helpers.js`, a naming convention or a `derive.js` still needs `run-all.ps1` | PowerShell, an Anchor checkout |
| `tools\csharp-check.ps1` | the same templates and bindings through the C# renderer that runs inside SQL Server | an Anchor checkout, `sisula-mssql`'s `FixtureRunner.exe` |
| `tools\lint-sql.ps1` | the golden SQL, for defects that made generated Snowflake SQL invalid: nameless columns, a stray colon, missing or dangling commas, a table or function that is used but never created, a replaced function or view without `COPY GRANTS`, and constructs that Snowflake was found to reject. It cannot say that SQL is valid, only that these are absent | PowerShell |
| `tools\regenerate-golden.ps1` | writes the golden files from the templates (`check.ps1 -Update`); they are approved output, so a change to a template shows in `git diff` and is read before it is committed | an Anchor checkout |
| `tools\browser-check.ps1` | the golden files with the modeler itself: its `index.html` in headless Edge, opening the model and pressing Generate SQL; with `-Targets` it generates Anchor's example model for every database and temporalization, which catches a template that no longer runs where there are no golden files (BigQuery, Oracle, PostgreSQL, Vertica); with `-Features` it switches the database and the temporalization and checks that the modeler hides what the table of features in Anchor's `SQL/Helpers.js` says they do not implement | an Anchor checkout, Edge |
| `tools\ui-check.ps1` | the modeler's user interface, as a user works with it, in headless Edge (`ui-tests.js` runs in its page): loading and saving, the operations of the context menu, the keyboard, undo and redo, the dialogs, search, view, theme, settings, SQL and documentation, shared links. What the tests record is compared with `ui-golden.json`, so that a refactoring can be checked against the behaviour before it (`-Update` approves a change on purpose) |
| `tools\hosted-check.ps1` | the generator that runs in Snowflake (built by Anchor's `tools\build-snowflake-generator.ps1`), as far as it can run without Snowflake: the JavaScript of `ANCHOR_BINDINGS` and `SISULATE` under Jint, over the model XML as a user would paste it, against the golden files; also the temporalization argument and the error messages. The SQL around the JavaScript (the `CREATE`s, the table, the `LISTAGG`) is only run by Snowflake | an Anchor checkout |
| `tools\portable-check.ps1` | the portable generators (Anchor's `tools\build-portable-generator.ps1`: `anchor-generator-<database>.js`, one self-contained ES5 file for SQL Server, Snowflake, PostgreSQL and Vertica bi/crt) under Jint, as any ES5 engine would run them: every model of the database, as the XML a user would hand over, has to give its golden file; also that `defaults()` is what the modeler saved in the `base` models, the temporalization argument, `check()` and the error messages, and that a model made of `metadataElement()` alone is generated | an Anchor checkout |
| `tools\compare-sql.ps1` | the SQL that the modeler generated before and after a change, per target (`browser-check.ps1 -Targets -KeepOutput <directory>` writes `<Database>_<temporalization>.sql` for Anchor's example model), ignoring only white space: for a change that is meant to give the same SQL in another form, such as the port of the original Oracle sisulets to Sisula templates | two directories made by `browser-check.ps1 -Targets -KeepOutput` |
| `tools\converter-check.ps1` | the modeler's data type converter (`modules\DataTypeConverter.js`, with `-Anchor` for a checkout that has the change): the Snowflake, BigQuery and StarRocks mappings against a table of what each type becomes, both ways; every one of the 49 pairs of the six databases and Generic on every model here and on Anchor's `example.xml`, which must stay well-formed and change nothing but the values of the data type attributes; and a model of names that look like types, which must not change | an Anchor checkout |
| `tools\oracle-syntax.ps1` | parses the SQL for Oracle with the PL/SQL grammar of ANTLR (patched for `SQL_MACRO`; the first run downloads a JDK, ANTLR and the grammar into `%LOCALAPPDATA%\anchor-oracle-syntax` and builds the parser): `-File <script.sql>` prints `ok`, or each syntax error with its line and column. It cannot see a semantic error (an unknown column, a wrong type); the Oracle models are parsed with it, since there is no Oracle server here | a network, the first time |
| `tools\oracle-tests\*.sql` | for a real Oracle server, when there is one: `deploy.sql` (nothing invalid, every view queried, every table macro called) and `triggers-uni.sql` (the triggers and perspectives of `oracle-triggers`), run with SQL*Plus after `golden\oracle-triggers\_full.sql`; not run yet | an Oracle server |
| `tools\postgres-tests.ps1` | what PostgreSQL does with the output: every `postgresql-*` model is deployed in a new database, the perspectives of `postgresql-distinct` (uni, bi and crt) are tested over rows put into the tables, the triggers of `postgresql-triggers` (and `postgresql-indecisive-crt`) over inserts, updates and deletes through the latest views, and the natural keys of `postgresql-keys` (`postgres-tests/`); every view and function is then queried or called once. The models have text where Snowflake's have geography, since PostGIS is not in a plain server | a PostgreSQL server (psql, a user that may make databases) |
| `tools\make-target-models.ps1` | makes the models of another database (`postgresql-<name>[-bi\|-crt]`, `vertica-...`, `starrocks-...`) from the Snowflake models, with the modeler's own type converter; the models must then be saved through the modeler. `lint-sql.ps1` knows the SQL of PostgreSQL, Vertica, BigQuery, Oracle and StarRocks too | Jint |
| `tools\starrocks-tests.ps1` | what StarRocks does with the output: the suites of the PostgreSQL and Snowflake tests, with the same rows and expectations, in `starrocks-tests/` (perspectives, keys, integrity and decisiveness, uni, bi and crt), each over its model on an emptied server, then a query of every view, and every `starrocks-*` model deployed. It copies the golden SQL and the tests into a codespace and runs `starrocks-tests/run.sh` there, which prints PASS or FAIL for each check; `-Server` first makes the server with `starrocks-tests/server.sh` (StarRocks 4.1.8, one frontend and two backends, in the codespace's `/tmp`, which a stop empties). `starrocks-tests/spike.sql` is the first look at the plans: which tables the perspectives read, colocation, a user variable in a view | a codespace on this repository (4 cores), the gh CLI |
| `tools\make-sqlserver-models.ps1` | makes the SQL Server models from the Snowflake uni models and adds the SQL Server variants (see above); the models must then be saved through the modeler | an Anchor checkout |
| `tools\make-sqlserver-bi-crt-models.ps1` | copies each uni SQL Server model to a `-bi` and a `-crt` model (only `metadata/@temporalization` differs); they must then be saved through the modeler | PowerShell |
| `tools\make-sqlserver-tieflags-models.ps1` | makes `sqlserver-tieflags-bi` and `-crt` from the flags models: every tie idempotent and assertive, the only models that reach the code that handles an idempotent tie; they must be saved through the modeler | PowerShell |
| `tools\make-keys-models.ps1` | makes `keys`, `keys-bi` and `keys-crt` from `base`, and `sqlserver-keys`, `-bi` and `-crt` from `sqlserver-base`, with a natural key for every rule a route follows and for every way to break one (see the models below); they must then be saved through the modeler | PowerShell |
| `tools\snowflake-tests.ps1` | what the Snowflake perspectives show: the golden output of `distinct`, `-bi`, `-crt` and `distinct-equivalence` run in a new database, the scripts in `snowflake-tests/`, which put rows into the tables and check what the perspectives show, and a query of every view and a call of every function (see below) | a Snowflake account and a programmatic access token |
| `tools\sqlserver-tests.ps1` | what the SQL Server triggers store and what the natural keys give, with what the rules say: the golden output of the `sqlserver-triggers`, `sqlserver-keys` and `sqlserver-indecisive-crt` models run in an empty database, then the scripts in `sqlserver-tests/`, which load through the latest views and print PASS or FAIL for each rule (see "SQL Server too") | SQL Server 2014 or later; sqlcmd, or the .NET Framework's SqlClient without it |
| `tools\xmltree-check.ps1` | Anchor's XML reader (`modules\XmlTree.js`, used by the hosted generator because a JavaScript function in Snowflake has no `DOMParser`) against `xml-to-tree.ps1` on every model, plus entities, CDATA, line ends and malformed input | an Anchor checkout |

The golden files are committed, so the everyday check, `run-all.ps1`, needs only PowerShell and
the Anchor checkout next to this repository.

## SQL Server too

The same tools check the SQL Server uni, bi and crt templates (`SQL/SQLServer/**/*.sisula`, `SQLServer_<t>.directive`): the model says
which database it is for (`metadata/@databaseTarget`), and the tools take the directive, the prelude and the templates from that.
The SQL Server models are `models/sqlserver-*.xml`; `tools/make-sqlserver-models.ps1` makes them from the uni models of Snowflake with
the modeler's data type converter and adds variants for what only SQL Server has (business views and knot aliases, no triggers, partitioning,
natural keys, deletability, encryption, and the knot roles of two ties moved from last), and each is then saved through the modeler like the
others. For bitemporal and concurrent reliance temporal there is a copy of each (`sqlserver-<name>-bi.xml`, `-crt.xml`, made by
`tools/make-sqlserver-bi-crt-models.ps1`) and `sqlserver-tieflags-bi/-crt` with every tie idempotent and assertive. `sqlserver-triggers.xml`,
`-bi.xml` and `-crt.xml` are written for the trigger tests below, and `sqlserver-keys.xml`, `-bi.xml` and `-crt.xml` (the routes of `keys`
on `sqlserver-base`) for the natural key tests. `lint-sql.ps1` leaves the SQL Server models out (it knows the SQL of the other databases), and
`hosted-check.ps1` takes only the models whose metadata says Snowflake: the generator it runs is the one for Snowflake.

Their golden files were the output of the **original sisulets**, run unmodified (apart from the defects the port corrected, listed in Anchor's
handover) by `tools/golden.ps1`: the original engine under Jint, with `prompt()` answering its default. So the SQL Server templates were checked
against an independent implementation until the output had been run on a SQL Server; since then the golden files are approved output, as for
Snowflake, and the originals and `golden.ps1` are in the git history. `tools/xml-to-tree.ps1 -WithSerialization` gives the tools what the modeler adds when it generates SQL, the model's own XML as
`schema.serialization`, which the schema tracking embeds; `browser-check.ps1` compares that part as a placeholder, because the modeler writes the
time of the moment into it.
The engines run under the Jint in `../../lib`; there is no Node on the development machine.

The golden files say what SQL is generated, not what it does. What the SQL Server triggers do, loading through the
latest views (Anchor's `docs/ANCHOR.md`, "Loading through the latest views"), is tested by `tools/sqlserver-tests.ps1`:
for each temporalization it makes an empty database, runs the golden output of `sqlserver-triggers` (or `-bi`, `-crt`)
in it and then `sqlserver-tests/triggers-<t>.sql`, which inserts, updates and deletes through the views and prints
PASS or FAIL for each rule, and drops the database again; it exits 1 if a check failed. `sqlserver-triggers.xml` is a
model made for these tests: an attribute for each combination of the settings that the triggers read (restatable,
idempotent, assertive, deletable, checksum, knotted, static or historized), ties with and without identifiers, and a
nexus with an attribute. The natural keys are tested the same way (`-Suite keys`, which runs with the trigger tests by
default): `sqlserver-tests/keys-<t>.sql` loads stages, programs, events, actors and ties into the output of
`sqlserver-keys`, then looks them up through every kind of route, reads a key that has changed at a time, and checks
that a duplicate key and a route that is not functional are reported, that the refresh procedure fills the key table
and fails on a duplicate, that the routes that break a rule are left out, and in crt that a key is per positor. The
third suite, `-Suite indecisive`, is crt only: `sqlserver-indecisive-crt.xml` is the crt trigger model with
decisiveness off, and `sqlserver-tests/indecisive-crt.sql` checks that an inserted value is then an alternative while
an update is a correction that retracts the shown value. Where there is a `sqlserver-tests/<suite>-<t>-upgrade.sql`,
as for the bitemporal triggers, the tests are followed by an upgrade: that script makes the database look like one
that older generated SQL made, the generated SQL runs on it again, and `<suite>-<t>-upgraded.sql` checks the result.
The tests need a SQL Server 2014 or later (they are run on 2014), so they are not among the checks that need nothing
but this repository; run them after the golden files of the test models have been regenerated. They use sqlcmd when
there is one, and otherwise the SqlClient of the .NET Framework, which Windows PowerShell has, so nothing has to be
installed; a server with an expired certificate needs `-TrustServerCertificate`.

What the Snowflake perspectives show is tested by `tools/snowflake-tests.ps1`, through Snowflake's SQL API with a
programmatic access token. For each temporalization it makes a database, runs the golden output of `distinct` (or
`-bi`, `-crt`) in it, then `snowflake-tests/perspectives-<t>.sql`, and drops the database again; `-Suite equivalence`
does the same with `distinct-equivalence` and `snowflake-tests/equivalence-uni.sql`, and `-Suite integrity,decisive` runs what
the integrity checks of bi and crt say about deliberate violations (`flags-bi`, `flags-crt` and `distinct-crt`, with
`integrity-bi.sql`, `integrity-crt.sql` and `decisive-crt.sql`): temporal duplicates, assertions that overlap or contradict,
restatements, and the corrections that must not be flagged. Snowflake has no triggers, so the
scripts put rows straight into the tables, and each check writes what a perspective shows next to what was expected.
Last, `snowflake-tests/compile.sql` queries every view and calls every function once: Snowflake compiles the body of
a view or a function only when it is used, so SQL that it cannot evaluate shows only then, and some of it only over
rows. The distinct models are the ones used because they have a historized and knotted attribute on the nexus, a tie
with a nexus role and no identifiers, an encrypted attribute and capsules of their own.

## How it works

```
model.xml --xml-to-tree--> neutral tree --DomFacade--> DOM
   DOM --Objectifier.objectify, then the scripts the directive starts with--> schema
   schema --Resolver.resolve--> bindings JSON --sisulate(template), in directive order--> SQL
```

All of it is Anchor's own code, read from the checkout; the tools here only supply a DOM (Jint has
none) and compare.

- `Resolver.resolve` (Anchor's `modules/Resolver.js`) builds the `schema` object the modeler
  builds by running the scripts that the directive starts with: `Helpers.js`,
  `NamingConvention.js`, `Snowflake/NamingConvention.js` and `Snowflake/derive.js`. Then it
  flattens it: keyed maps and id lists become arrays, `isX()`/`hasX()` predicates become booleans,
  back-references (`parent`, `knot`, `entity`, ...) become shallow summaries. Templates never see
  a function or a cycle. `tools/resolve-model.js` is the few lines that call it.
- `SQL/Snowflake/derive.js` runs in the same scope, after the naming conventions. It computes what
  the sisulets compute with helper functions and small expressions at generation time. For Snowflake
  uni that is the description as the body of a string literal, `comment`, which is what
  `describe()` returns (the templates write the `COMMENT` clauses themselves), and the number of
  attributes and roles of the constructs that print one in a header comment.
- `SQL/Snowflake/uni/*.sisula` are the ports, one per sisulet, rendered in the order of Anchor's
  `Snowflake_uni.directive`.

Helper functions become data, never language features: a helper's result is a fact about the
model, so the resolver computes it once and passes it along in the JSON. That keeps the language
small, which matters because the C# implementation must follow every feature.

## Models

`models/base.xml` is the Anchor Modeler's Snowflake example. `tools/make-variants.ps1` derives
the others from it by text edits and then saves each one through the modeler itself
(`browser-check.ps1 -Canonicalize`). The last step matters: when the modeler loads a file it
fills every flag the file leaves out from its defaults (a knot without `equivalent` becomes
equivalent when the model's equivalence setting is on), applies its own rules (a knotted
attribute is never equivalent, a tie role without a description gets its anchor's), and writes
all of it when it saves. (One of those rules, that a knotted attribute is never equivalent, was not applied to the flags read from a file until the modeler was fixed, so some models here still say equivalent="true" on a knotted attribute; the generators ignore it, which is what keeps that case tested.) A hand-edited file can therefore mean something else to the modeler
than to the engine reading it directly. Saving it once through the modeler removes that
difference; saving it again changes nothing, and `base.xml` itself comes back byte-identical.

**A model says which temporalization it is for** (`metadata/@temporalization`), and the tools take
the directive, the scripts that prepare the schema and the templates from that (`tools/directive.ps1`).
There are 13 Snowflake models for each of uni, bi and crt: the models below, named `<name>-bi` and
`<name>-crt` for the other two, which differ from the uni ones only in that setting. The original sisulets of bi and crt failed with a syntax
error in four of them when this was begun, so the golden files for those two exist because eight
places were corrected first; the defects that remain were listed in Anchor's handover (`git show df55962:HANDOVER-sisula-port.md` there); what is still open is in Anchor's `docs/GENERATORS.md`.

| Model | Reaches |
|---|---|
| `base` | all four attribute flavours, knotted and historized ties, identifiers and one-to-one ties, a nexus with anchor and knot roles, a tie with a nexus role, checksums, descriptions |
| `equivalence` | equivalence on: equivalent and non-equivalent knots (one equivalent knot is a generator), equivalent historized and static attributes with checksums |
| `equivalence-plain` | the same without metadata columns, which reaches the dummy columns |
| `plain` | no metadata columns, the original naming convention, partitioning |
| `undescribed` | no descriptions: no comments and no `COMMENT` clauses |
| `distinct` | a different capsule for every kind of construct and a different identity type for every anchor and nexus, so a template taking a name or type from the wrong construct shows; non-generator anchors and nexus, checksummed knots, historized and knotted nexus attributes (the nexus difference perspective), a historized tie with a nexus role and no identifiers, an encrypted attribute, some constructs without descriptions |
| `distinct-equivalence` | distinct with equivalence on and equivalent knots and attributes of every kind, nexus attributes included |
| `equivalence-original` | distinct-equivalence with the original naming convention, where knotted columns have no equivalent or checksum names |
| `handwritten` | not saved through the modeler, on purpose: equivalent flags with equivalence off, roles without descriptions. Only run through the templates, not the modeler: it shows the generators on files that the modeler did not write |
| `flags` | `distinct-equivalence` with restatement, idempotency, assertiveness and decisiveness turned over, so the code that tests them is reached both ways |
| `ranges` | `distinct` with a type and a suffix of its own for everything that belongs to the posit, positor and reliability columns, so a template that takes one from the wrong place shows |
| `national` | descriptors with national characters (å, ä, ö), which Snowflake keeps only in quoted names |
| `keys` | `base` with a natural key for every rule a route follows (a functional tie, a historized one-to-one tie, two ties in a row, a knotted attribute, the knot of a nexus role and of a tie role, an anchor without attributes, a nexus entered by its role) and one for each way a route breaks one, which is reported instead of generated. Made by `tools/make-keys-models.ps1` |

To see that these models can tell a correct template from a wrong one, five plausible bugs were
planted in the templates one at a time. Each was caught by at least one model, and none by
`base`, `equivalence`, `equivalence-plain` or `plain` alone:

| Planted bug | Caught by |
|---|---|
| the capsule of the attribute instead of its anchor in a foreign key | `distinct` and the models derived from it |
| the schema's default identity type instead of the anchor's | `distinct` and the models derived from it |
| a template that reads the equivalent flag of a knot or attribute from the file instead of `isEquivalent()`, so that it is not ignored when equivalence is off | `handwritten` |
| a view `COMMENT` written whether or not there is a description | `undescribed`, `distinct` and the models derived from it |
| no `UNION` between the selects of a nexus difference perspective | `distinct` and the models derived from it |

## Checking

```
powershell -File tools\run-all.ps1                      # the templates against the golden files
powershell -File tools\check-template.ps1 -Since master -CSharp   # only the templates changed in the Anchor checkout
powershell -File tools\check.ps1 -Variant base -Loose   # one model, ignoring blank lines and trailing spaces
powershell -File tools\regenerate-golden.ps1            # after a change to a template: then read git diff
powershell -File tools\browser-check.ps1                # the golden files against the modeler
powershell -File tools\browser-check.ps1 -Bindings      # the modeler's Generate > JSON bindings against the resolver's
powershell -File tools\browser-check.ps1 -Features      # the modeler shows only what the selected database implements
powershell -File tools\browser-check.ps1 -Targets       # every database and temporalization generates the example model
powershell -File tools\ui-check.ps1                     # the modeler's user interface against what it did before
powershell -File tools\make-variants.ps1                # after a change to base.xml
```

The golden files are approved output, not an independent check, so what each check can and cannot say matters:
the templates against the golden files catch an unintended change; `csharp-check.ps1` and `browser-check.ps1`
are other implementations (the C# renderer, and the modeler's own path from a file to SQL); `lint-sql.ps1`
looks for the known kinds of invalid SQL; and only running the SQL on Snowflake says that it works. Every
defect found so far was found that way, and the lint learnt a rule from each.

`browser-check.ps1` leaves the Anchor checkout alone. It copies `index.html` to a temporary
folder with a `<base>` pointing at the checkout, drops the two Google Fonts links so no network
is needed, answers the modeler's dialogs (accepting the model's settings, as a user would),
serves `fetch()` through `XMLHttpRequest` because Chromium's `fetch` cannot read `file://`, and
captures what `Actions.generateSQL` would display.

## Porting the sisulets

The original engine translates templates to JScript with regular expressions, then removes
blank lines and runs of spaces after the text is generated. The templates here produce that
final text directly, trailing spaces included. The patterns:

| Original | Dialect B |
|---|---|
| `while (x = schema.nextX())` | `$/ foreach x in schema.xs` |
| `x.hasMoreY()` as "not the last one" | `not y.last()` inside `$/ foreach y in x.ys` |
| `x.hasMoreY()` before the loop, "has any" | `$/ if x.ys` (an empty array is false) |
| `$(c)? A : B` | `$/ if c A $/ else B$/ endif`, which keeps the space before the colon as the original does |
| `$(c)? A` on a line of its own | a block `$/ if c` ... `$/ endif`, so the line is dropped when false |
| `X$(c)?,` | `X$/ if c ,$/ endif` |
| `/*~;~*/` after the last loop item | `$/ if y.last() ;$/ endif` on each line that can be the last one |
| `$x.y`, `${x.y}$`, `${a + b}$` | `$x.y$` always; adjacent tokens `$a$$b$` |
| `!c`, `a && b`, `a \|\| b` | `not c`, `a and b`, `a or b` |
| `var t = c ? x : y` used later | the condition at the point of use |
| `$$$$` (an escaped `$$`) | `$$` |
| `x.attributes ? x.attributes.length : 0` | `$x.attributeCount$`, from `derive.js`: a path reaches only what the JSON holds, and JSON arrays have no `length` |
| `columnCommentClause(x)` | `$/ if x.hasComment $x.name$ COMMENT '$x.comment$'$/ else $x.name$$/ endif` |

Whitespace rules to know:

- A space after `$/ endif` is swallowed, and so is the whitespace between the condition and a
  branch. Put spaces inside a branch: `$/ if x $x$ $/ else 0 $/ endif units`.
- A line that holds only an inline `if` becomes an empty line when the branch is empty. Use a
  block `if` to drop a whole line.
- A trailing space the output needs, where no `$/ else` carries it, is written `x $--$`: the
  empty inline comment keeps editors from trimming the space. The original emits a few.
- An inline `if` cannot contain another inline `if`. Use block `if`s for nested choices.

## Engine changes the port needed

All in `core/sisula.js`, each with fixtures in `tests/fixtures/`, and each to be brought to the
C# implementation:

- `not` and `!` in conditions (they silently evaluated false before), and an error for a
  condition that cannot be parsed.
- An empty array is false.
- A line holding a complete inline `if` or `foreach` no longer counts as opening a block. Before,
  `$/ if c A $/ else B$/ endif` alone on a line inside a block `if` hid that block's `$/ else`.

## Observations about the original

Reproduced as they are, since the output must match. They are worth fixing in Anchor, after
which the golden files and templates change together. (Defects that made the generated SQL
invalid have been fixed, in the original sisulets and the templates together; they are listed in
Anchor's handover, `git show df55962:HANDOVER-sisula-port.md` there. These remain.)

- `tie.isKnotted()` in `Helpers.js` returns `!!this['knotRole']`, but `knotRole` is set to `{}`
  for every tie, so every tie is knotted. Ties without a knot role get the header comment
  "Knotted static tie table". Only the comment is affected.
- Fixed: several sisulets tested `knot.isEquivalent()` without `schema.EQUIVALENCE`, so a knot marked
  equivalent in a model with equivalence off was referenced through tables and functions that were
  never created (the modeler never saves such a model; a hand-written file or an agent can write one).
  `isEquivalent` of knots and attributes in `Helpers.js` now includes `schema.EQUIVALENCE`, which is the
  model's setting and what the target implements, so a flag in a model with equivalence off is ignored
  everywhere, as the modeler does when it loads the file. The golden files of `handwritten` and
  `sqlserver-handwritten` changed accordingly (their output is smaller and consistent).
- In the key-naming pass of `NamingConvention.js`, `role` leaked from the last stop of one route to the first of
  the next, which gave a column a role prefix that does not belong to it. Fixed in Anchor (no model here changed);
  within a route it is meant, since a role prefixes the stop after it.

## Other notes

- The bindings hold both `schema.metadata` and `schema.METADATA`. JSON readers that ignore case,
  such as PowerShell's `ConvertFrom-Json`, reject that; the real parsers do not.
- An object that appears in several lists is serialised in full each time, so the bindings are
  about half a megabyte for a 14 KB model. References by id would scale better.
- The resolver reads Anchor's `Map.js`, `Helpers.js` and naming conventions from a checkout next
  to this repository. Where the port ends up living decides whether they are vendored.

## Not done

- The planted-bug check above was done for uni only. For bi and crt the agreement with the original
  engine on 11 models each is the evidence; no bugs were planted.
- Snowflake's triggers, key generators, restatement constraints, business perspectives and schema tracking: the originals
  were deleted from Anchor on 2026-11-16 (the last Anchor commit that has them is `cec2a7b`). The modeler does not generate them
  for Snowflake, which has integrity checks, keys as metadata and assembled views instead.
