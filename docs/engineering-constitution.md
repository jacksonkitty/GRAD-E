# GRAD+E — Engineering Constitution

**Version:** 0.1 · early draft · the newest member of the GRAD+E document set

This is the **craft** standard: what good code looks like, independent of how it was produced. It is distinct from the rest of the set. `sdlc` and `agent-guide` govern *process and conduct* — how work flows, how the agent behaves. This governs the *artifact* — the code any spiral's Act phase produces. It is **orthogonal to the nesting** (`overview`): it doesn't sit at a layer; it applies inside every spiral regardless of layer. Where conduct is concerned (scope control, surfacing uncertainty, never self-authorizing), this document defers to `agent-guide` rather than restating it.

It is written for humans first and agents second — both must be able to read and apply it. Its goal is long-term maintainability, reviewability, and human ownership. It is **not** a formatting style guide, and it is **not** an agent prompt. It is a constitution: it tells you what the project values, how strongly, and who may change what.

---

## The Classification — the spine of this document

Every rule here is tagged as one of four kinds. This is the most important thing in the document, because **the tag tells you how bendable a rule is, who may bend it, and how an agent must treat it.** A standard where most rules are Heuristics cannot become dogma; a standard that marks its few real Constraints clearly cannot be trivialized. The classic style guides this grows out of flattened everything into numbered "always/never" rules of equal weight — so a brace-placement preference read as urgently as a stack-trace-destroying bug. The tags fix that flattening.

| Tag | What it is | Bendable? | Who changes it | How an **agent** treats it |
|---|---|---|---|---|
| **Constraint** | A hard rule whose violation breaks correctness, safety, or review integrity. Rare by design. | No — violation is a defect. | Almost never; a change is a real decision. | **Enforce.** A violation is a stop, like a gate. Never ship it silently. |
| **Principle** | A durable value/direction. You can't "violate" it — you weigh it against other principles. | Only by trade-off against another principle. | Rarely; it's a stated value. | **Surface.** Can't be applied mechanically; when principles conflict, present the trade-off to the human. |
| **Convention** | An arbitrary-but-shared choice. The *content* is incidental; the *agreement* is the value. | Freely, but consistently. | Solo dev: freely. Team: together, once. | **Match.** Follow what the existing code does. Don't introduce a competing style. Don't raise in review. |
| **Heuristic** | Usually true, explicitly context-dependent. Designed to be overridden with a reason. | Yes — overriding is normal. | Anyone, per case, with a stated reason. | **Apply by default, note the exception.** Follow it unless there's cause; when overriding, leave a visible note for the reviewer. |

Two consequences worth internalizing:

- **Constraints are rare on purpose.** If this document grows dozens of Constraints, it has failed — most engineering guidance is genuinely a Heuristic. When in doubt, a rule is a Heuristic, not a Constraint.
- **The tag is the agent interface.** It maps onto `agent-guide`'s "you do the work, the human judges": an agent may *match* Conventions and *apply* Heuristics on its own authority (noting overrides), but it must *surface* Principle trade-offs and *never* cross a Constraint. The classification is how a craft standard becomes machine-actionable without removing human judgment.

A note on "recommendation vs. requirement," which the four tiers subsume: a **Constraint is a requirement**; Principle, Heuristic, and Convention are three different *kinds* of recommendation, distinguished by *why* you'd follow them (value, default-with-exceptions, agreement).

---

# Section 1 — Engineering Principles

These apply regardless of language. Each is tagged, with why it exists, its trade-off, and when to bend it. Most are Principles or Heuristics — almost nothing here is absolute.

### Readability over cleverness · **Principle**
Code is read far more often than written, and maintained by people (and agents) who lack the author's context. Clever code optimizes the moment of writing at the expense of every future read.
**Trade-off:** occasionally the clever form is genuinely better (a well-known idiom, a hot path). **When to bend:** when the clever form is *more* readable to the intended audience, or when a measured performance need justifies it — and then comment the why.
```csharp
// Clever, opaque
var r = d.Where((x, i) => i % 2 == 0).Sum(x => x.V);
// Readable
var evenIndexedTotal = data
    .Where((item, index) => index % 2 == 0)
    .Sum(item => item.Value);
```

### Simplicity over speculative flexibility (YAGNI) · **Principle**
Build for the requirements you have, not the ones you imagine. Speculative abstraction is a liability priced as an asset: it adds cost now (indirection, surface area) against a benefit that usually never arrives, and when the real need *does* arrive it rarely matches the guess.
**Trade-off:** some flexibility is cheap to add now and expensive to retrofit (a stable public API boundary). **When to bend:** when the future need is concrete, near, and costly to add later — not merely plausible. "Premature generalization" is the failure mode; **the antidote is the Rule of Three (see Section 4): wait for the third real use before abstracting.**

### Explicitness over hidden behavior · **Principle**
Behavior that isn't visible at the call site is behavior that gets forgotten and broken. Implicit conversions, hidden side effects, "magic" config, and action-at-a-distance all trade a little typing now for confusion later.
**When to bend:** when the implicit form is an established, expected idiom for the audience (a well-known framework convention) and making it explicit would be noise.

### Minimize side effects · **Principle**
A function whose effect is fully described by its inputs and return value is testable, reorderable, and understandable in isolation. Hidden mutation of shared state is the source of a large fraction of real bugs.
**Trade-off:** I/O, caches, and performance sometimes require effects. **When to bend:** at the system's edges (I/O, persistence) effects are the point — concentrate them there and keep the core pure. Don't sprinkle effects through logic that could be pure.

### Composition over inheritance · **Heuristic**
Prefer building behavior by combining small parts (and depending on interfaces) over deep inheritance hierarchies. Inheritance couples subclasses to base internals and is rigid; composition is flexible and testable.
**When to bend:** frameworks often *require* you to inherit a base class (a controller, a component); genuine is-a relationships with stable, shallow hierarchies are fine. This is a default, not a prohibition — hence Heuristic.

### Preserve existing behavior during change · **Constraint** (for refactors/migrations) / **Principle** (generally)
A refactor or migration that changes observable behavior is no longer a refactor — it's an undeclared feature change, and it breaks the contract a reviewer is relying on. For Refactor/Migration spirals (`sdlc` §4), behavior preservation is the *definition of done* and the existing tests are the guard — so it's a **Constraint** there. Generally, changing behavior should be intentional and visible.
**When to bend:** never silently. If the change *is* the point, that's a different spiral type with its own spec and tests.

### Test doubles assert on the arguments they receive · **Principle** (v0.6.8)
A fake, stub, or mock must **capture and assert the arguments passed to it**, not swallow them. A double that ignores an argument cannot catch a bug in that argument — a fake gate-runner that ignores the project directory it is handed will pass every unit test while the real wiring passes the *wrong* directory, and the defect surfaces only when the real gate fires live (see `sdlc` §7, live-proof for machine gates). The double's job is to stand in for a collaborator's *contract*; a contract includes what it is *called with*. An argument-swallowing double is a low-teeth test — it flips green without discriminating, which the metrics-surface (`sdlc` §5) is meant to flag.
**When to bend:** a double may legitimately ignore an argument that is genuinely irrelevant to the behavior under test — but if the argument is part of the collaborator's contract, assert on it.

### Refactor duplication appropriately (DRY, carefully) · **Heuristic**
Genuine duplication — the same knowledge expressed twice, that must change together — should be unified, because divergence is the bug. But DRY is over-applied: coupling two things that merely *look* alike, or that change for different reasons, is worse than the duplication.
**Trade-off:** the wrong abstraction is more expensive than duplication. **When to bend:** prefer a little duplication over a premature or wrong abstraction; unify when the third real instance appears and the shared *meaning* is clear (Rule of Three again).
```csharp
// Two things that look alike but change for different reasons
// — do NOT unify just because the code matches today.
decimal taxRate   = 0.0825m;  // changes when tax law changes
decimal tipDefault = 0.0825m; // coincidentally equal; unrelated reason to change
```

### Keep it simple (KISS) · **Principle**
Of two solutions that both work, prefer the one that's easier to understand. Complexity is the tax you pay forever.
**When to bend:** when the simple solution is genuinely inadequate (correctness, scale) — but reach for that conclusion *after* the simple one proves insufficient, not before.

### High cohesion, low coupling · **Principle**
A unit (function, class, module) should do one coherent thing (cohesion) and depend on as little else as possible (coupling). High cohesion makes things understandable; low coupling makes them changeable in isolation.
**Trade-off:** extreme decoupling (indirection everywhere) harms readability — see "explicitness." Balance, don't maximize. **When to bend:** small, stable, closely-related code can share a unit even if not perfectly cohesive.

### Design for understanding, not novelty · **Principle**
Choose the boring, conventional solution unless novelty earns its keep. A familiar pattern is understood instantly by the next reader; a novel one must be learned and justified.
**When to bend:** when the conventional approach genuinely doesn't fit and the novel one is *clearer* for it — then document the reasoning so the novelty is a decision, not a surprise.

### Architectural consistency · **Heuristic**
Match the patterns already in the codebase, even if you'd personally have chosen differently. A consistent codebase is navigable; one with five competing styles is five codebases. (This is *why* "match existing" is how agents treat Conventions.)
**When to bend:** when the existing pattern is actively wrong and you're deliberately migrating *off* it — as a declared change, not an ad-hoc divergence that adds a sixth style.

### The reciprocal obligation · **Principle** (v0.6.7)
Every "only the human may X" incurs a paired, tracked obligation: X must have a first-class, low-friction human surface, and its ergonomics are a **deliverable, not deferred polish.** A human-only capability with bad ergonomics does not stay human-only — friction pressures the human to hand the act back to the agent, hollowing out the very constraint. **A friction-heavy human gate is a leaking gate**, filed against the same standard as a broken one. The design may not add a "the human must" without committing to the affordance that makes it doable. (This is why the human-agency surface — Determine/Groom/Gather — ships *early*, in the lite portal, rather than deferring with the rest of the rich UI: the human's *functional* agency surface is load-bearing from the first spine-run spiral; only its *richness* defers.)
**When to bend:** never as to the obligation's *existence*; the affordance's *richness* can defer (baseline legibility owed early, beauty later) as long as the deferral names its expiry — see below.

### An unexpired deferral is a bug · **Principle** (v0.6.7 — the anti-strangler-fig)
A deferral that was *correct for a long time* quietly becomes load-bearing *as deferral* — the scaffold you meant to replace ossifies into structure by adverse possession. The trap: **"not yet, on purpose" and "we lost this" have the identical on-disk signature.** Incremental process is especially prone — every increment is locally justified, "defer one more milestone" is always locally reasonable, and no single step is the mistake. So: **a deferral is safe only if it names the condition that ends it.** "Defer the human surface until a spiral can be determined" has an expiry (it dies on schedule); "defer the human surface (later)" is a strangler-fig seed. Every "later / deferred / not yet / the floor is enough for now" carries its retiring condition, or it fails the sweep — the same discipline as the status-stamp, pointed at deferrals. This unifies with the reciprocal obligation (a human-only act without its affordance is an unexpired deferral) and with descriptive-rots-into-normative (a claim without its expiry ossifies into "the way it's done"): all three are *a claim, constraint, or deferral that doesn't carry its own expiry becomes structural by default.*
**When to bend:** a deferral genuinely open-ended by nature still names *that* ("open until real multi-user demand exists") — the point is a named trigger, not a date.

### Pragmatism over dogma · **Principle** (the meta-principle)
Every rule above can be bent for a good, stated reason — that's why they're tagged by bendability rather than written as commandments. Dogma is applying a rule past the point where it serves its purpose. The discipline is not "follow the rules" but "know *why* each rule exists, and honor the why." When a rule's reason doesn't apply, the rule doesn't either.
**This principle is why the document is mostly Heuristics.** A constitution that can't be reasoned with isn't a constitution; it's a cage.

---

# Section 2 — Language Standards: C#

C# is the primary language. Each rule is tagged and carries its rationale (readability / maintenance / review). The section is structured so a new language (Section "Adding a language") slots in as a parallel block. Modern C# (records, nullable reference types, pattern matching, primary constructors, collection expressions) is assumed; where the classic guidance this grows from is now stale, it's been updated, and where it's still sound, it's been carried forward and re-tagged.

## Naming

Naming carries meaning; consistency in naming is most of what makes a codebase navigable.

- **PascalCase** for types, methods, properties, events, namespaces, constants. **camelCase** for parameters and locals. **`_camelCase`** for private fields. **`I`-prefix** for interfaces. — **Convention.** (The content is arbitrary; the agreement is the value. Note: this *updates* the classic "camelCase fields, no underscore" — the `_field` convention is now near-universal and disambiguates fields from locals at a glance.)
- Names describe **intent, not type or implementation** (`customerCount`, not `intCust`). No Hungarian notation. — **Heuristic** (rationale: the name should survive a type change).
- Prefix booleans with `Is`/`Has`/`Can` (`IsValid`, `HasItems`). — **Heuristic.**
- Don't repeat the containing type in a member name (`Customer.Name`, not `Customer.CustomerName`). — **Heuristic.**
- Err toward clarity over brevity; abbreviate only widely-understood terms. — **Heuristic.**
- Use the C# built-in aliases (`int`, `string`), not CTS names (`Int32`, `String`). — **Convention** (carried forward; still sound).

## File organization & namespaces

- One top-level type per file; the file name matches the type. — **Heuristic** (small closely-related types or a type plus its private helpers can share a file).
- **File-scoped namespaces** (`namespace Foo;`), one per file. — **Convention** (updates the classic "namespace block per file"; file-scoped is the modern default and removes a level of indentation).
- `using` directives at the top; let the editor sort them. — **Convention.**
- Group a type's members in a predictable order (fields, constructors, properties, methods); don't agonize over it. — **Convention.**

## Nullability

- **Nullable reference types are enabled** project-wide (`<Nullable>enable</Nullable>`). — **Constraint** (it's a project-level correctness setting; turning it off forfeits a whole class of compiler-caught bugs).
- Let the type system express nullability: `string?` means "may be null," `string` means "won't be." Honor it — don't `!`-suppress to silence the compiler without cause. — **Heuristic** (a justified `!` with a comment is fine; a reflexive one hides a bug).
- Check with `is null` / `is not null`, not `== null` (the pattern form can't be fooled by an overloaded `==`). — **Heuristic.**

## Exceptions

This is where the classic guide's pragmatism is most worth carrying forward — these are battle-tested.

- **Re-throw with `throw;`, never `throw ex;`** — `throw ex;` resets the stack trace and destroys the diagnostic trail. — **Constraint** (silent loss of debugging information).
```csharp
catch (IOException ex)
{
    Log(ex);
    throw;        // preserves the original stack
}
```
- **Don't use exceptions for control flow.** Exceptions are for the exceptional. — **Principle.**
- **Only catch what you can meaningfully handle**; let the rest bubble up. Never write an empty catch. — **Principle** (an empty catch is a swallowed bug).
- **Prefer validation over catching** where it's cheap (`if (conn.State != Closed)` over try/catch around `Close()`). — **Heuristic.**
- Preserve the chain: set `innerException` when wrapping. — **Heuristic.**
- Prefer existing exception types; define a custom one only for a genuinely distinct, catchable condition. (The classic guide's heavy custom-exception ceremony — serialization constructors, `HResult` — is largely obsolete; a simple derived `Exception` is fine.) — **Heuristic.**

## Async / await

- Async all the way down; don't block on async (`.Result`, `.Wait()`) — it deadlocks and wastes threads. — **Constraint** (in app code; it's a real correctness/deadlock hazard).
- Suffix async methods with `Async`. — **Convention.**
- Pass and honor `CancellationToken` on async APIs. — **Heuristic** (default yes; trivial internal helpers may skip it).
- Use `ConfigureAwait(false)` in library code (no sync-context capture); skip it in app code where it's noise. — **Heuristic.**

## IDisposable / IAsyncDisposable

- Wrap disposables in `using` (or `await using`) so disposal is guaranteed. — **Heuristic** (strong default; long-lived fields owned by the class are the exception, disposed via the class's own Dispose).
- Implement `IDisposable` when a type owns an unmanaged or disposable resource. Prefer the *simple* pattern; the full finalizer dance is only for direct unmanaged handles (rare — use `SafeHandle`). — **Heuristic** (updates the classic guide's heavy finalizer boilerplate, which is now rarely needed).
```csharp
using var connection = new SqlConnection(connectionString);
// disposed at scope exit, even on exception
```

## Dependency injection

- Depend on abstractions (interfaces) injected via the constructor, not on concrete types you `new` up internally — it's what makes code testable and swappable. — **Heuristic** (strong; but don't interface-ify everything — a stable internal value type doesn't need a `IThing`).
- Prefer constructor injection over property/service-locator injection (dependencies are explicit and the object is never half-constructed). — **Heuristic.**

## LINQ

- Use LINQ where it's *clearer* than a loop (declarative transforms, filters). — **Heuristic.**
- Don't use LINQ where it obscures (heavy side effects, or a hot path where the allocation matters). — **Heuristic** (readability and performance both bound it).
- Avoid multiple enumeration of the same `IEnumerable`; materialize with `ToList()` once if you'll iterate twice. — **Heuristic.**

## Pattern matching

- Prefer pattern matching over type-test-then-cast and over long `if/else` type ladders — it's more readable and the compiler checks exhaustiveness on `switch` expressions. — **Heuristic.**
```csharp
// Updates the classic "as + null check"
string describe(object value) => value switch
{
    null            => "nothing",
    int n when n < 0 => "negative",
    int n            => $"number {n}",
    string s        => $"text '{s}'",
    _               => value.GetType().Name
};
```

## Records & record structs

- Use **records** for immutable data / value-semantics types (DTOs, events, results) — you get value equality, `with`-expressions, and concise declaration for free. — **Heuristic** (the right default for data; use a class when you need mutable identity-based behavior).
- Use **record structs** for small, immutable value types where you want stack allocation and value semantics. — **Heuristic** (small and immutable; a large mutable struct is a trap).
```csharp
public record Money(decimal Amount, string Currency);
var net = gross with { Amount = gross.Amount - tax };
```

## Primary constructors

- Use primary constructors to cut boilerplate where the parameters are simple dependencies or data. — **Heuristic** (clean for DI and records; for complex validation a classic constructor body is clearer).

## Collection expressions

- Prefer collection expressions (`[]`, `[a, b, c]`, spreads) over older initializer syntax — concise and target-typed. — **Convention** (updates the classic "init arrays with a for loop," which is now simply wrong).
```csharp
int[] empty = [];
List<int> xs = [1, 2, 3, ..more];
```

## Magic values, types, and small stuff (carried forward)

- No magic numbers/strings inline; name them (`const`, `enum`, config, resources). — **Heuristic** (a self-explanatory `0`/`1` is fine).
- Prefer the simplest adequate numeric type: `int` for counts, `decimal` for money, `double` for general fractional math; avoid `float` unless you understand the precision cost. — **Heuristic** (carried forward; still sound).
- Private fields only; expose via properties. — **Heuristic.**
- Keep public surface small — most types/members should be `internal`/`private` unless they're a deliberate API. — **Heuristic.**

## Functions (carried forward, still excellent)

- A function does **one coherent thing.** If describing it needs "and," split it. — **Heuristic.**
- Long functions (rough threshold ~40–50 lines) are a smell, not a sin — break them up when they stop fitting in your head. — **Heuristic** (a flat data table or switch can legitimately be long).
- Keep `main`/entry points a concise summary; avoid deep call chains where control never returns. — **Heuristic.**

## Testing conventions

- Tests follow the f2p/p2p discipline of `sdlc` §5: a test proves a claim, fails meaningfully before the code satisfies it, and stays as a regression guard. (Process lives in `sdlc`; here is the *craft* of writing them.) — see `sdlc`.
- **Arrange / Act / Assert**, visually separated (blank lines). One logical assertion-subject per test. — **Convention.**
- Name tests for the behavior they prove (`Method_Scenario_ExpectedResult`), not the spiral that produced them. — **Convention** (this is the "refactor the f2p in properly" naming from `sdlc` §5).
- **Don't over-specify** — assert the behavior the spec intends, not the incidental shape of the implementation (the SWE-bench lesson, `sdlc` §11). — **Heuristic.**
- Test behavior through public surface; reach into internals only when the internal is itself the unit under test. — **Heuristic.**

### Test architecture (v0.6.7) — the suite is a maintained artifact, not an append log

Without an *architecture* rule, "green-fastest" takes the path of least resistance: dump every new test into one project, append forever, never reorganize. A clean-room arc did exactly this — one undifferentiated test project sprawling across a whole milestone, and the tests suffered. The convention above ("name for behavior, not spiral") is necessary but not sufficient; organization is its own discipline.

- **Organize tests by the unit (or bounded context) under test, not chronologically by the spiral that produced them.** A test's home is decided by *what it tests*, and it moves there as part of the required Act-refactor movement (`sdlc` §3) — not left where the spiral that birthed it happened to drop it. — **Principle.**
- **Structure scales with the code under test.** Prefer a test project per production project / bounded context over one monolithic test project; split a test class when it grows past the unit it covers. A single test project accreting every unit's tests is a smell, not a default. — **Heuristic.**
- **Factor shared fixtures and setup.** Duplicated arrange-blocks across tests are debt; a shared fixture/builder is the refactor. The suite's own DRY matters as much as production's. — **Heuristic.**
- **The suite is refactored under green like production code** — the Act-refactor movement (`sdlc` §3) covers the *tests* explicitly: reorganize, de-duplicate, re-home, keeping everything green. Act-exit is not satisfied by green-fastest; it is satisfied by green-and-clean, and the test suite is where the cleaning is most often skipped and most needs enforcing. — **Principle.**

## Documentation expectations

- XML doc comments (`///`) on public/protected API surface — `<summary>`, plus `<param>`/`<returns>`/`<exception>` where they add information. — **Heuristic** (genuinely public APIs yes; an obvious one-line internal helper doesn't need ceremony).
- Comments explain **why**, not **what** — the code says what; the comment says the reasoning the code can't. — **Principle.**
- Don't comment obvious code; don't leave commented-out code (that's what git is for); use `// TODO:`/`// HACK:` task tags for filterable markers. — **Heuristic.**
- This ties to continuity (`sdlc` §9): the rare comment worth keeping is the decision a future reader would otherwise re-litigate.

---

# Section 3 — Human–Agent Collaboration (craft layer)

> **Conduct lives in `agent-guide`.** Scope control, change minimization, surfacing uncertainty, escalation, never self-authorizing, the handoff doc — all of that is process and is *not* restated here. This section adds only the *craft-level* collaboration expectations, and defers everything else.

- **Human ownership is the default.** The agent produces; the human judges and owns. Code an agent writes is reviewed and owned by a human exactly as if a junior engineer wrote it — the standard of review does not drop because an agent was fast.
- **Reviewability is a first-class property of the change, not an afterthought.** A change optimized only for "it works" but not "a human can review it" is incomplete. (See Section 4 for what that means concretely.)
- **The classification governs what an agent may decide alone:** match Conventions, apply Heuristics (noting overrides) — agent's authority; surface Principle trade-offs and never cross Constraints — human's call. This is the craft-side expression of `agent-guide`'s role split.

What the agent does automatically / recommends / asks the human to decide:
- **Automatically:** match existing Conventions; apply Heuristics with a noted reason when overriding; preserve behavior in refactors; keep changes small and reviewable.
- **Recommends:** a new abstraction (with the concrete uses justifying it); a Convention change; a deviation from an existing architectural pattern.
- **Asks the human to decide:** anything that trades off Principles against each other; anything that would cross a Constraint; anything ambiguous in the spec (→ `agent-guide`'s surface-don't-assume).

---

# Section 4 — Agent Operational Rules (craft layer)

> Again: the *conduct* rules (cold-start from disk, take the next groomed item, stop-and-name when blocked, the two gates) are in `agent-guide` and are not repeated. These are the *craft* rules — about the shape of the code and the change.

- **Prefer modifying existing code over creating new code.** A new file/class/layer is a maintenance liability; reach for it only when extending in place would be worse. — **Heuristic** (strong default).
- **Prefer extending an existing abstraction over introducing a competing one.** Two abstractions for one job is the architectural-drift smell. — **Heuristic.**
- **Rule of Three before abstracting.** Require *multiple concrete, real* uses (three is the rule of thumb) before extracting an abstraction. One use is YAGNI; two might be coincidence; three is a pattern. — **Heuristic** (the operational form of the YAGNI/DRY principles above).
- **Make the smallest viable change** that satisfies the spec. Resist the urge to "improve while you're in there" — unrelated improvements go to Gather as observations (`agent-guide`), not into this change. — **Heuristic.**
- **Avoid speculative abstractions, files, classes, and layers.** Each one is surface area a human must review and maintain forever. — **Heuristic.**
- **Preserve public contracts** unless changing them is the declared point of the work. A silent signature/behavior change downstream breaks callers a reviewer can't see. — **Constraint** (when it's not the declared point).
- **Generate review-friendly changes:** small, coherent, one concern per change; touch the minimum; keep diffs legible. A reviewer should be able to hold the whole change in their head. — **Heuristic** (strong).
- **Leave decision points visible.** When you overrode a Heuristic, chose between Principle trade-offs, or made a judgment a reviewer should see — say so, in the change or the report. Don't bury decisions. — **Principle** (this is the craft-side of `agent-guide`'s "surface, don't hide").
- **Don't drift the architecture.** Match the patterns that are there; a deliberate migration is a declared spiral, not an ad-hoc divergence. — **Heuristic.**

---

# Adding a language (the extension pattern)

This document is built to grow to SQL, TypeScript, JavaScript, Python, PowerShell, Bash, and IaC languages. The pattern: **Section 1 (Principles) is language-agnostic and applies to all of them unchanged.** Each new language gets a **parallel block under Section 2**, with the same internal structure — naming, organization, the language's idioms, error handling, testing, docs — and **every rule tagged** with the same four tiers. The language-specific block says only what's *specific*; it never restates the principles. A language's Conventions (formatting, naming case) are pure Convention and should match that ecosystem's norms, not C#'s. When you add a language, you are filling in *its* idioms against *the same principles and the same classification* — that's what keeps the constitution coherent across a polyglot codebase.

---

# Closing

This is a constitution, not a rulebook: it tells you what is valued, how strongly, and who may change what. Its center is the classification — the discipline of knowing, for every rule, *why it exists and how far it bends.* A team that internalizes the four tiers can reason about any new situation the document didn't foresee, which is the only way a standard survives contact with real, varied work.

Like the rest of the GRAD+E set, it is **live, not frozen.** When a Heuristic proves wrong in practice, change it. When the language moves (as C# did, past much of the guide this grew from), update the conventions and let the tags absorb the change. A Constitution that can't be amended is just a fossil with authority.
