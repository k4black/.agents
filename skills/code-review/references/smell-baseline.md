# Fowler Code Smell Baseline (Standards Axis)

Two rules bind this baseline:
- **The repo overrides.** A documented repo standard always wins; suppress any smell the repo endorses.
- **Always a judgement call.** Label each smell as a heuristic ("possible Feature Envy"), never a hard violation. Skip anything tooling enforces.

Match against the diff (*what it is* -> *how to fix*):

- **Mysterious Name** — function, variable, or type whose name does not reveal what it does or holds. -> Rename it; if no honest name comes, the design is murky.
- **Duplicated Code** — same logic shape appears in more than one hunk or file. -> Extract the shared shape and call it from both.
- **Feature Envy** — method reaches into another object's data more than its own. -> Move the method onto the data it envies.
- **Data Clumps** — same few fields or params travel together. -> Bundle them into one type.
- **Primitive Obsession** — primitive or string standing in for a domain concept. -> Give it a small type.
- **Repeated Switches** — same `switch`/`if`-cascade on the same type recurs. -> Replace with polymorphism or one shared map.
- **Shotgun Surgery** — one logical change forces scattered edits across many files. -> Gather what changes together into one module.
- **Divergent Change** — one file or module edited for unrelated reasons. -> Split so each module changes for one reason.
- **Speculative Generality** — abstraction, params, or hooks added for needs the spec does not have. -> Delete and inline until needed.
- **Message Chains** — long `a.b().c().d()` navigation the caller should not depend on. -> Hide behind one method on the first object.
- **Middle Man** — class or function that mostly delegates onward. -> Cut it and call the target directly.
- **Refused Bequest** — subclass ignores or overrides most of what it inherits. -> Replace inheritance with composition.
