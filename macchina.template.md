# Device profile for the PM — <owner login> · <device name>

Copy to `~/.claude/pm-macchina.md` on YOUR device and fill it with numbers measured there. The pm-pannelli skill reads
only this file for memory decisions. Re-measure after a RAM change, a new OS, or a day when a panel froze.

## How to measure

1. With no Claude panel open (only the terminal and your usual apps): `bash <skill>/scripts/memoria.sh` → **idle free**.
2. With N panels open, each after its first Serena call (that's when Serena's servers load): `memoria.sh` again →
   **cost of one panel** = (idle free − free with N panels) / N.
3. During one full test suite, and during one local stack: `memoria.sh` again → their cost.
4. Write the date and what you measured in «Calibrations».

## Device

| Field | Value |
|---|---|
| Owner (GitHub login) | <login> |
| OS | <Windows 11 / macOS 15 / Linux …> |
| RAM total | <GB> |
| Idle free (no panels) | <GB> |
| Cost of one panel (Claude + Serena) | <GB> |
| Cost of the biggest heavy run | <GB, the largest of: full suite, local stack, browser walk> |
| Max panels | <N> = (idle free − biggest heavy run − 3 GB reserve) / cost of one panel, rounded down |

## Thresholds

Each row is the free RAM that must be there, read in the same step, right before the run starts.

| Run | Minimum free before it starts |
|---|---|
| Light (one or a few test files) | <GB> |
| Full test suite | <GB> |
| Local stack (container runtime + Supabase services) | <GB before the runtime starts> |
| Browser walk (dedicated Chrome + preview) | <GB> |
| Second heavy run in parallel | <GB that must stay free AFTER subtracting the second run's cost, or «never»> |
| Below this, background shells get killed | <GB, if seen> |

## Ports and tools

| Field | Value |
|---|---|
| Chrome CDP ports for panels | <e.g. 9333–9339>; taken by others: <e.g. 9222> |
| Container runtime | <Docker Desktop / OrbStack / colima>; how to stop it: <command or menu>; VM memory cap: <GB> |
| Never run | <commands that kill shared VMs or terminals on this device> |
| Known OS quirks | <e.g. a pre-push step that fails only on this OS> |

## Calibrations

- <date> — <what was measured, numbers>
