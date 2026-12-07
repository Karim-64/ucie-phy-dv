# Estimation and replanning

Read this when estimating tasks, calibrating against actuals, or when the forecast says the deadline is at risk.

## Contents
- Estimation rules
- How the script calibrates
- Triage playbook (when the plan is slipping)
- Risk list for UCIe PHY projects
- Status reporting rules

## Estimation rules

1. **Estimate focused hours, not elapsed time.** A task that takes 6 focused hours is not "one day" if the user has meetings, labs or a day job around it. The script converts hours to dates using the user's real weekly capacity.
2. **Estimate the observable result.** "Sideband agent exchanges parameter messages both ways" can be estimated. "Work on sideband" cannot.
3. **Cap tasks at 16 hours.** Larger tasks hide progress and get stuck at "90%". Split them by observable milestone (build, first smoke pass, fault cases, coverage bins hit).
4. **Add debug explicitly.** See the debug allowance in `ucie-phy-breakdown.md`. Estimates that cover only writing code are optimistic by a factor of two on first-time bring-up.
5. **Prefer the user's own history.** The first time, use the size hints in the breakdown as a starting point and say so. After a few tasks finish, the user's actuals replace the hints.
6. **Ask for remaining hours, not percent complete.** "How many hours are left on this?" is answerable. "How far along is it?" produces 90% for three weeks.
7. **Three-point for risky items.** For a task the user is unsure about, ask for best case, likely and worst case, then use likely and mention the spread in the notes column.

## How the script calibrates

`plan.py` compares `actual_hours` with `estimate_hours` on finished tasks and computes a ratio (actual divided by estimate). With only one or two finished tasks the ratio is pulled toward 1.0 so one outlier does not distort the plan; with three or more it is used nearly as measured, clamped to a sane range. It then scales the remaining estimates by that ratio and adds the buffer.

- If the user cannot supply actuals, the script assumes ratio 1.0 and says so. Tell the user the forecast will sharpen once a few actuals exist.
- Do not hand-edit estimates to make the date fit. Change scope, capacity or the deadline instead, and say which.

## Triage playbook (when the plan is slipping)

If the likely finish misses the deadline, state it first, then offer options in this order, least damage first:

1. **Check capacity.** Are the assumed hours per week real? Sometimes the fix is protecting two more focused blocks per week, and the user can decide whether that is realistic.
2. **Parallelize waiting time.** Move thesis writing, figure capture and documentation into regression and simulation wait time.
3. **Cut `could` tasks.** List them with the hours saved. Nothing important is lost by definition.
4. **Reduce depth on `should` tasks.** For example verify a feature with directed tests only and skip constrained-random for it. State plainly what claim in the thesis is weakened.
5. **Trim scope of a feature.** Drop a rarely-used configuration (a lower data rate, a width option) and document it as out of scope, if the supervisor agrees.
6. **Negotiate the closure criteria.** For example 95% functional coverage with every hole analyzed and waived with a reason, instead of 100%. Only the supervisor can accept this.
7. **Move the deadline.** Last resort, and an early conversation costs far less than a late one.

Never cut a `must` task silently. If only a `must` cut would make the date work, say that the deadline and scope cannot both hold and ask the user to decide with the supervisor.

## Risk list for UCIe PHY projects

Raise the ones that apply to this design, with an owner and a mitigation, in the plan:

- **Partner model risk.** Verifying one die needs a trustworthy other side. If the partner model is the user's own mirrored RTL or a hand-written BFM, a shared misunderstanding of the spec passes in both and is never caught. Mitigation: check key sequences directly against the spec text, and use a VIP or a second implementation for the main flows if available.
- **Spec ambiguity or version drift.** Different revisions change state behavior and features. Pin the spec revision and note any interpretation decisions in the plan.
- **Training and repair debug.** Multi-state training with retries produces long, hard-to-read waveforms. Budget extra debug time and invest early in good logging of state transitions.
- **Simulation speed.** Full link training with random lane faults can be slow. Check simulator capacity and queue times early; plan overnight regressions.
- **Late coverage holes.** Coverage models written late find holes late. Write the covergroups alongside each feature, not at the end.
- **Design changes underneath the testbench.** If the RTL is still changing, every change costs retest time. Ask how stable the design is and add a re-verification allowance.
- **Thesis writing squeezed at the end.** Chapters written in the final two weeks are rushed. Start drafting as features close.
- **Tool or license access.** Commercial simulator or VIP license limits can stall regressions.

## Status reporting rules

When reporting a replan, use plain terms:

- What changed in the finish forecast, in days (for example, "likely finish moved 6 days later").
- Why: a task overran, a new task appeared, capacity dropped, a dependency was blocked.
- The decision needed, if any, with the options above and what each costs.

Keep a short history line in the plan (date, likely finish, change) so slips are visible over time.
