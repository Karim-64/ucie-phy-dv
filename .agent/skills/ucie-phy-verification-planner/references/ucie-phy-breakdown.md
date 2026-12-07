# UCIe PHY verification work menu

Use as a menu to build the task list. Include only what the user's design implements and the thesis claims. Names follow the UCIe specification's PHY terminology (logical PHY, link training state machine or LTSM, sideband, mainband, RDI); confirm exact state names, timeouts and features against the spec revision the user is working to (1.0, 1.1, 2.0 and 3.0 differ, for example in runtime recalibration, manageability and higher data rates).

Size hints are starting points only: S about 4-8h, M about 8-16h, L means split it. Replace them with the user's own numbers once actuals exist.

## Contents
- Phase 0: Understanding and strategy
- Phase 1: Environment build
- Phase 2: Bring-up and smoke
- Phase 3: Feature verification
- Phase 4: Closure
- Phase 5: Thesis deliverables
- Debug allowance

## Phase 0: Understanding and strategy

| Item | Observable result | Size |
|---|---|---|
| Read the PHY chapters of the spec for in-scope features | Notes or feature list mapped to spec sections | M |
| Identify DUT boundaries and interfaces (RDI toward the adapter, sideband and mainband toward the other die or AFE model) | Interface diagram plus signal list | S |
| Choose environment approach (commercial VIP, custom UVM, cocotb, or mix) | One-page decision with reason | S |
| Write the verification plan (feature list, how each is checked, what coverage proves it) | Test plan document with feature IDs | M-L |
| Define closure criteria with the supervisor | Written targets (coverage, pass rate, open bugs) | S |

## Phase 1: Environment build

| Item | Observable result | Size |
|---|---|---|
| Clock, reset and top-level testbench | DUT instantiated, resets cleanly | S |
| RDI agent or BFM (driver and monitor) | Can drive and observe RDI state requests and data | M |
| Sideband agent (packet encode/decode, handshakes) | Sideband messages exchanged both ways | M-L |
| Partner die model (VIP, mirrored DUT back-to-back, or behavioral model) | Remote side responds correctly to init | M-L |
| Mainband and lane model with fault injection hooks | Per-lane stuck, swapped, noisy faults can be injected | M |
| Scoreboard and reference model (data integrity across the link) | Data compared end to end | M |
| Protocol assertions (SVA) for LTSM, sideband and RDI rules | Assertions compiled and firing on injected violations | M |
| Functional coverage model | Covergroups reporting, mapped to feature IDs | M |
| Register and configuration access | Link capability and status registers readable and writable | S-M |
| Regression infrastructure (seeds, logs, pass/fail summary, coverage merge) | One command runs the suite and gives a summary | M |

## Phase 2: Bring-up and smoke

| Item | Observable result | Size |
|---|---|---|
| Reset and sideband initialization handshake | Passes with both dies reaching sideband-ready | M |
| Parameter exchange | Both sides agree capabilities | S-M |
| Link training through to active (happy path) | LTSM reaches ACTIVE; test passes in regression | M-L |
| Basic data transfer smoke test | Data crosses the link and compares clean | S |

Bring-up is where the first big debug cost lands. See the debug allowance below.

## Phase 3: Feature verification

Directed tests first, then constrained random. Each row is a task or a small group of tasks.

| Area | Typical checks | Size |
|---|---|---|
| LTSM states and transitions | Every legal transition hit; illegal transitions rejected; reset, init, training, link init, active, low power, retrain, error states | L (split by state group) |
| State timeouts and retries | Timeout expiry paths, retry counts, recovery into the error or retrain state | M |
| Sideband messaging | Message encodings, request/response pairing, malformed or missing responses, ordering | M-L |
| Lane mapping and reversal | Reversed lanes detected and corrected | M |
| Lane and clock/valid repair | Single and multiple faults injected, width degradation, repair outcome visible in status | L (split) |
| Data patterns and scrambling | Training pattern generation and comparison, scrambler sync, per-lane error detection | M |
| Training and calibration sequences (clock, valid, data training, deskew, reference voltage as implemented) | Sequence completes; failure and re-attempt paths | L (split) |
| Speed and width negotiation | Supported rate and width combinations; fallback to lower speed on failure | M-L |
| RDI state machine and power management | Request/ack handshakes, entry and exit of low-power states, link reset and link error handling | M-L |
| Retrain and runtime recalibration (where in scope) | Retrain triggered by errors or request; return to active with data intact | M |
| Error injection and recovery | Stuck lanes, corrupted sideband, lost handshakes, mid-training resets; system recovers or reports | L (split) |
| Registers and status reporting | Status fields reflect link state and errors | S-M |
| Compliance or interoperability style tests (if the spec's test approach applies) | Defined scenarios pass | M |
| Constrained-random full-link tests | Random configs and faults, run across many seeds | M-L |

## Phase 4: Closure

| Item | Observable result | Size |
|---|---|---|
| Regression stabilization (flaky tests, seed sweeps) | Suite passes repeatedly across seeds | M |
| Coverage analysis and hole closing | Gap list, each hole either closed or waived with reason | L (plan several rounds) |
| Bug triage and fix verification | Bug log; each fix re-verified | M, recurring |
| Assertion and checker review | Nothing disabled without reason | S |
| Verification summary | Report of what was verified, coverage achieved, known gaps | M |

## Phase 5: Thesis deliverables

| Item | Observable result | Size |
|---|---|---|
| Capture results as features close (coverage tables, waveform figures, bug log entries) | Results folder grows with each closed feature | S, recurring |
| Draft chapters (background, spec analysis, methodology, environment, results, conclusion) | Draft per chapter | M-L each |
| Supervisor review and revision cycles | Feedback incorporated | M each cycle |
| Final formatting, references, figures | Submission-ready document | M |
| Defense slides and rehearsal | Slides plus at least one timed run-through | M |

## Debug allowance

Debug is the biggest unplanned cost in verification. Plan it explicitly:

- First bring-up of a new feature area (sideband, training, repair, power states): add 30-50% of the build effort as debug time on top.
- Fault-injection and recovery tests: add about 50%, because failures here often expose real design or testbench bugs that need a fix and a retest.
- After the first full-regression runs, plan a dedicated stabilization block rather than assuming it will be absorbed.

Put debug allowance either inside each task estimate or as separate "debug" tasks with a dependency on the build task. Do not leave it out: a plan with zero debug time is guaranteed to slip.
