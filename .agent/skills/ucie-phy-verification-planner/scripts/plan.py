#!/usr/bin/env python3
"""Deterministic scheduler and forecaster for a verification task list.

Usage:
    python plan.py tasks.csv --start 2026-12-04 --hours-per-week 20 \
        --deadline 2027-03-01 --buffer 0.2 --off-days fri,sat \
        --blackout 2026-12-20:2026-12-27 [--out-csv schedule.csv]

Input CSV columns (see assets/tasks_template.csv):
    id, phase, task, priority (must|should|could), depends_on (ids separated by ;),
    estimate_hours, status (todo|in_progress|done|blocked), remaining_hours,
    actual_hours, notes

Model: one engineer, one task at a time. Order comes from dependencies, then
priority (a task inherits the priority of the most important task that needs it),
then critical path length, then CSV row order. Remaining estimates are scaled by
the user's measured estimating ratio (actual / estimate on finished tasks), and a
buffer is added. Standard library only.
"""
import argparse
import csv
import math
import sys
from datetime import date, datetime, timedelta

PRIO = {"must": 0, "should": 1, "could": 2}
STATUSES = {"todo", "in_progress", "done", "blocked"}
DAY_NAMES = {"mon": 0, "tue": 1, "wed": 2, "thu": 3, "fri": 4, "sat": 5, "sun": 6}
PESSIMISM = 1.35          # pessimistic = likely * this
RATIO_MIN, RATIO_MAX = 0.7, 3.0
SHRINK_K = 3              # ratio is pulled toward 1.0 with weight K/(n+K)
MAX_TASK_HOURS = 16
HORIZON_DAYS = 3650


def d(s):
    return datetime.strptime(s.strip(), "%Y-%m-%d").date()


def num(s, default=None):
    s = (s or "").strip()
    if not s:
        return default
    try:
        return float(s)
    except ValueError:
        return default


def load(path, warnings):
    tasks, seen = [], set()
    with open(path, newline="", encoding="utf-8-sig") as f:
        for i, row in enumerate(csv.DictReader(f), start=2):
            row = {(k or "").strip().lower(): (v or "").strip() for k, v in row.items()}
            tid = row.get("id", "")
            if not tid:
                warnings.append(f"Row {i}: missing id, skipped")
                continue
            if tid in seen:
                warnings.append(f"Duplicate id {tid} (row {i}), skipped")
                continue
            seen.add(tid)
            status = row.get("status", "todo").lower() or "todo"
            if status not in STATUSES:
                warnings.append(f"{tid}: unknown status '{status}', treated as todo")
                status = "todo"
            prio = row.get("priority", "should").lower() or "should"
            if prio not in PRIO:
                warnings.append(f"{tid}: unknown priority '{prio}', treated as should")
                prio = "should"
            est = num(row.get("estimate_hours"))
            if est is None or est < 0:
                warnings.append(f"{tid}: missing or invalid estimate_hours, treated as 0")
                est = 0.0
            if est > MAX_TASK_HOURS:
                warnings.append(f"{tid}: estimate {est:g}h exceeds {MAX_TASK_HOURS}h, split it so progress is visible")
            deps = [x.strip() for x in row.get("depends_on", "").replace(",", ";").split(";") if x.strip()]
            tasks.append({
                "id": tid, "phase": row.get("phase", "") or "General", "task": row.get("task", ""),
                "prio": prio, "deps": deps, "est": est, "status": status,
                "rem": num(row.get("remaining_hours")), "act": num(row.get("actual_hours")),
                "notes": row.get("notes", ""), "order": len(tasks),
            })
    return tasks


def validate(tasks, warnings):
    ids = {t["id"] for t in tasks}
    by = {t["id"]: t for t in tasks}
    for t in tasks:
        for dep in t["deps"]:
            if dep not in ids:
                warnings.append(f"{t['id']}: unknown dependency '{dep}', ignored")
        t["deps"] = [x for x in t["deps"] if x in ids]
        if t["status"] == "done" and t["act"] is None:
            warnings.append(f"{t['id']}: done but no actual_hours, so it cannot help calibrate estimates")
        if t["status"] == "in_progress" and t["rem"] is None:
            warnings.append(f"{t['id']}: in_progress without remaining_hours, assuming half of the estimate. Ask the user")
        if t["status"] == "blocked":
            warnings.append(f"{t['id']}: blocked. Scheduled as if unblocked, so the dates are conditional. Ask what unblocks it")
        if t["status"] == "done":
            for dep in t["deps"]:
                if by[dep]["status"] != "done":
                    warnings.append(f"{t['id']} is done but its dependency {dep} is not. Check the data")
    # cycle detection (Kahn)
    indeg = {t["id"]: len(t["deps"]) for t in tasks}
    children = {t["id"]: [] for t in tasks}
    for t in tasks:
        for dep in t["deps"]:
            children[dep].append(t["id"])
    queue = [i for i, n in indeg.items() if n == 0]
    visited = 0
    while queue:
        n = queue.pop()
        visited += 1
        for c in children[n]:
            indeg[c] -= 1
            if indeg[c] == 0:
                queue.append(c)
    if visited != len(tasks):
        cyc = sorted(i for i, n in indeg.items() if n > 0)
        sys.exit("ERROR: dependency cycle involving: " + ", ".join(cyc) + ". Fix depends_on and rerun.")
    return children


def calibration(tasks, warnings):
    pairs = [(t["est"], t["act"]) for t in tasks if t["status"] == "done" and t["act"] is not None and t["est"] > 0]
    n = len(pairs)
    if n == 0:
        warnings.append("No finished tasks with actual_hours: estimating ratio assumed 1.0. The forecast sharpens once actuals exist")
        return 1.0, 0
    raw = sum(a for _, a in pairs) / sum(e for e, _ in pairs)
    w = n / (n + SHRINK_K)
    ratio = w * raw + (1 - w) * 1.0
    return min(max(ratio, RATIO_MIN), RATIO_MAX), n


def adjust_hours(tasks, ratio, buffer):
    """Set t['raw'] (remaining, unscaled) and t['hrs'] (likely: calibrated plus buffer)."""
    for t in tasks:
        if t["status"] == "done":
            t["raw"] = t["hrs"] = 0.0
        elif t["status"] == "in_progress":
            raw = t["rem"] if t["rem"] is not None else t["est"] * 0.5
            t["raw"] = raw
            # the user's own remaining estimate is usually better than a fresh one: apply half the correction
            t["hrs"] = raw * (1 + (ratio - 1) * 0.5) * (1 + buffer)
        else:
            t["raw"] = t["est"]
            t["hrs"] = t["est"] * ratio * (1 + buffer)


def order_tasks(tasks, children):
    by = {t["id"]: t for t in tasks}
    # Effective priority = best priority among the task itself and every not-done task that
    # depends on it, so a `should` task that a `must` task needs is not pushed behind `could` work.
    # With a single engineer the finish date does not depend on the order, so ties are broken by
    # the CSV row order, which is the sequence the user and agent intended.
    eff = {}

    def visit(i):
        if i in eff:
            return
        t = by[i]
        p = PRIO[t["prio"]] if t["status"] != "done" else 9
        for c in children[i]:
            visit(c)
            p = min(p, eff[c])
        eff[i] = p

    for t in tasks:
        visit(t["id"])
    placed, ordered = {t["id"] for t in tasks if t["status"] == "done"}, []
    remaining = [t for t in tasks if t["status"] != "done"]
    while remaining:
        ready = [t for t in remaining if all(dep in placed for dep in t["deps"])]
        ready.sort(key=lambda t: (0 if t["status"] == "in_progress" else 1, eff[t["id"]], t["order"]))
        nxt = ready[0]
        ordered.append(nxt)
        placed.add(nxt["id"])
        remaining.remove(nxt)
    return ordered


class Calendar:
    def __init__(self, start, hpw, off_days, blackouts):
        self.working_per_week = 7 - len(off_days)
        if self.working_per_week <= 0:
            sys.exit("ERROR: every weekday is marked off")
        # A work week starts on the first working day after a run of off days (Sunday for fri,sat off).
        self.week_start = next((w for w in range(7) if w not in off_days and (w - 1) % 7 in off_days), 0)
        if hpw <= 0:
            sys.exit("ERROR: --hours-per-week must be positive")
        self.hpd = hpw / self.working_per_week
        self.days = []
        cur = start
        for _ in range(HORIZON_DAYS):
            if cur.weekday() not in off_days and not any(a <= cur <= b for a, b in blackouts):
                self.days.append(cur)
            cur += timedelta(days=1)
        if not self.days:
            sys.exit("ERROR: no working days in the horizon")

    def day_index(self, hours):
        return int(math.floor(hours / self.hpd + 1e-9))

    def date_at(self, hours):
        """Date on which cumulative `hours` of work are completed."""
        n = max(1, int(math.ceil(hours / self.hpd - 1e-9)))
        if n > len(self.days):
            sys.exit("ERROR: finish date beyond the planning horizon. Check hours per week")
        return self.days[n - 1]

    def start_date(self, hours):
        i = self.day_index(hours)
        return self.days[min(i, len(self.days) - 1)]


def parse_blackouts(items):
    out = []
    for item in items or []:
        a, _, b = item.partition(":")
        out.append((d(a), d(b or a)))
    return out


def parse_off(s):
    out = set()
    for x in (s or "").split(","):
        x = x.strip().lower()[:3]
        if x:
            if x not in DAY_NAMES:
                sys.exit(f"ERROR: unknown day '{x}' in --off-days")
            out.add(DAY_NAMES[x])
    return out


def fmt(dt):
    return dt.strftime("%a %Y-%m-%d")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("csv")
    ap.add_argument("--start", required=True, help="today's date, YYYY-MM-DD (use the real date)")
    ap.add_argument("--hours-per-week", type=float, required=True, help="real focused hours per week")
    ap.add_argument("--deadline", help="YYYY-MM-DD")
    ap.add_argument("--buffer", type=float, default=0.2, help="fraction added for unknowns (default 0.2)")
    ap.add_argument("--off-days", default="sat,sun", help="comma list, e.g. fri,sat")
    ap.add_argument("--blackout", action="append", help="START:END inclusive, repeatable")
    ap.add_argument("--out-csv", help="write the schedule to this CSV file")
    a = ap.parse_args()

    warnings = []
    tasks = load(a.csv, warnings)
    if not tasks:
        sys.exit("ERROR: no tasks found")
    children = validate(tasks, warnings)
    ratio, n_cal = calibration(tasks, warnings)
    adjust_hours(tasks, ratio, a.buffer)
    ordered = order_tasks(tasks, children)

    start = d(a.start)
    cal = Calendar(start, a.hours_per_week, parse_off(a.off_days), parse_blackouts(a.blackout))

    # schedule (likely scenario)
    cum = 0.0
    for t in ordered:
        t["cum0"], t["cum1"] = cum, cum + t["hrs"]
        if t["hrs"] > 0:
            t["s"], t["e"] = cal.start_date(cum), cal.date_at(cum + t["hrs"])
        else:
            t["s"] = t["e"] = cal.date_at(cum) if cum > 0 else cal.days[0]
        cum += t["hrs"]
    total_likely = cum
    total_raw = sum(t["raw"] for t in ordered)
    done_hours = sum((t["act"] if t["act"] is not None else t["est"]) for t in tasks if t["status"] == "done")
    all_hours = done_hours + total_raw
    pct = 100 * done_hours / all_hours if all_hours else 100.0

    if not ordered:
        print("# Forecast\n\nAll tasks are done.")
        return

    opt, lik, pes = cal.date_at(total_raw), cal.date_at(total_likely), cal.date_at(total_likely * PESSIMISM)

    out = []
    p = out.append
    p("# Forecast")
    p("")
    p(f"Start {fmt(start)} · {a.hours_per_week:g} focused h/week ({cal.hpd:.1f} h per working day) · buffer {a.buffer:.0%}")
    p(f"Progress: {done_hours:.0f} of {all_hours:.0f} hours done ({pct:.0f}%) · {total_raw:.0f} h remaining (raw)")
    if n_cal:
        p(f"Estimating ratio from {n_cal} finished task(s): {ratio:.2f} (actual vs estimate; 1.00 = estimates were right)")
    else:
        p("Estimating ratio: 1.00 (assumed, no actuals yet)")
    p("")
    p("| Scenario | Remaining hours | Finish |")
    p("|---|---|---|")
    p(f"| Optimistic (raw estimates, no buffer) | {total_raw:.0f} | {fmt(opt)} |")
    p(f"| **Likely** (calibrated + buffer) | {total_likely:.0f} | **{fmt(lik)}** |")
    p(f"| Pessimistic (likely x {PESSIMISM}) | {total_likely * PESSIMISM:.0f} | {fmt(pes)} |")

    if a.deadline:
        dl = d(a.deadline)
        slack = (dl - lik).days
        p("")
        if lik <= dl and pes <= dl:
            p(f"**Verdict: on track.** Likely finish is {slack} days before the deadline {fmt(dl)}, and even the pessimistic case fits.")
        elif lik <= dl:
            p(f"**Verdict: at risk.** Likely finish is {slack} days before the deadline {fmt(dl)}, but the pessimistic case ({fmt(pes)}) misses it by {(pes - dl).days} days.")
        else:
            p(f"**Verdict: deadline missed.** Likely finish is {-slack} days after the deadline {fmt(dl)}.")
            wd = sum(1 for x in cal.days if x <= dl)
            if wd > 0:
                need_hpw = total_likely / wd * cal.working_per_week
                p(f"- To meet it by capacity alone: about {need_hpw:.0f} focused h/week (now {a.hours_per_week:g}).")
            # cut candidates: never `must`; only tasks whose dependents are all cut already
            pos = {t["id"]: i for i, t in enumerate(ordered)}
            cut, cut_hours = [], 0.0
            cutset = set()
            cands = sorted([t for t in ordered if t["prio"] != "must"], key=lambda t: (-PRIO[t["prio"]], -pos[t["id"]]))
            progress = True
            while progress and cal.date_at(max(total_likely - cut_hours, 0.01)) > dl:
                progress = False
                for t in cands:
                    if t["id"] in cutset:
                        continue
                    if all(c in cutset or by_status_done(tasks, c) for c in children[t["id"]]):
                        cut.append(t)
                        cutset.add(t["id"])
                        cut_hours += t["hrs"]
                        progress = True
                        break
            fits = cal.date_at(max(total_likely - cut_hours, 0.01)) <= dl
            if cut and fits:
                p(f"- To meet it by cutting scope (least important first, `must` untouched): cut {len(cut)} task(s), {cut_hours:.0f} h:")
            elif cut:
                short = total_likely - cut_hours - sum(1 for x in cal.days if x <= dl) * cal.hpd
                p(f"- Cutting every `should`/`could` task ({len(cut)} tasks, {cut_hours:.0f} h) still misses it by about {max(short, 0):.0f} h. "
                  "The `must` scope, capacity and deadline cannot all hold: needs a decision with the supervisor. Cut candidates:")
            if cut:
                for t in cut:
                    p(f"    - {t['id']} ({t['prio']}, {t['hrs']:.0f} h): {t['task']}")
            if not cut:
                p("- There are no `should`/`could` tasks to cut. The `must` scope, capacity and deadline cannot all hold: needs a decision with the supervisor.")

    # milestones
    p("")
    p("# Milestones (by phase, likely)")
    p("")
    p("| Phase | Finishes | Remaining h | Tasks left |")
    p("|---|---|---|---|")
    phases = []
    for t in tasks:
        if t["phase"] not in phases:
            phases.append(t["phase"])
    for ph in phases:
        pts = [t for t in ordered if t["phase"] == ph]
        if not pts:
            p(f"| {ph} | done | 0 | 0 |")
        else:
            p(f"| {ph} | {fmt(max(t['e'] for t in pts))} | {sum(t['hrs'] for t in pts):.0f} | {len(pts)} |")

    # next two weeks
    horizon = start + timedelta(days=13)
    p("")
    p(f"# Next two weeks ({fmt(start)} to {fmt(horizon)})")
    p("")
    p("| Task | Phase | Priority | From | To | Likely h | Status |")
    p("|---|---|---|---|---|---|---|")
    near = [t for t in ordered if t["s"] <= horizon and t["hrs"] > 0]
    for t in near:
        p(f"| {t['id']}: {t['task']} | {t['phase']} | {t['prio']} | {t['s']:%m-%d} | {t['e']:%m-%d} | {t['hrs']:.0f} | {t['status']} |")
    if not near:
        p("| (nothing scheduled) | | | | | | |")

    # weekly load
    p("")
    p("# Week-by-week load (likely)")
    p("")
    p("| Week starting | Hours | Tasks finishing |")
    p("|---|---|---|")
    n_days = max(int(math.ceil(total_likely / cal.hpd - 1e-9)), 1)
    weeks = {}
    remaining_h = total_likely
    for i in range(n_days):
        day = cal.days[i]
        h = min(cal.hpd, remaining_h)
        remaining_h -= h
        wk = day - timedelta(days=(day.weekday() - cal.week_start) % 7)
        weeks.setdefault(wk, [0.0, []])[0] += h
    for t in ordered:
        if t["hrs"] > 0:
            wk = t["e"] - timedelta(days=(t["e"].weekday() - cal.week_start) % 7)
            weeks.setdefault(wk, [0.0, []])[1].append(t["id"])
    for wk in sorted(weeks):
        hrs, ids = weeks[wk]
        p(f"| {wk:%Y-%m-%d} | {hrs:.0f} | {', '.join(ids) if ids else ''} |")

    # full order
    p("")
    p("# Full schedule (likely)")
    p("")
    p("| # | Id | Task | Prio | Status | Raw h | Likely h | Start | End |")
    p("|---|---|---|---|---|---|---|---|---|")
    for i, t in enumerate(ordered, 1):
        p(f"| {i} | {t['id']} | {t['task']} | {t['prio']} | {t['status']} | {t['raw']:.0f} | {t['hrs']:.1f} | {t['s']:%Y-%m-%d} | {t['e']:%Y-%m-%d} |")

    if warnings:
        p("")
        p("# Warnings (fix or confirm before presenting the plan)")
        p("")
        for w in warnings:
            p(f"- {w}")

    print("\n".join(out))

    if a.out_csv:
        with open(a.out_csv, "w", newline="", encoding="utf-8") as f:
            w = csv.writer(f)
            w.writerow(["order", "id", "phase", "task", "priority", "status", "raw_hours", "likely_hours", "start", "end"])
            for i, t in enumerate(ordered, 1):
                w.writerow([i, t["id"], t["phase"], t["task"], t["prio"], t["status"], f"{t['raw']:.1f}", f"{t['hrs']:.1f}", t["s"], t["e"]])


def by_status_done(tasks, tid):
    return any(t["id"] == tid and t["status"] == "done" for t in tasks)


if __name__ == "__main__":
    main()
