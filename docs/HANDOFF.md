# Dead Frequency · orchestrator handoff

Open this repository as its own project in T3 Code. Select Astra 6.3 in a fresh thread and paste the prompt below.

```text
Orchestrate Dead Frequency in Kodade/dead-frequency. Work only in this checkout.
Read AGENTS.md, README.md, DESIGN.md, docs/PLAN.md and the current GitHub issues.
Verify the branch and run scripts/accept.sh before editing. Use the standard Godot 4.8 editor.
Start with the first unfinished milestone. After First dive it is M2, Silent running.

Replay docs/FIRST-DIVE.md first. Make a hunter investigate the last audible ping. Let the pilot evade it by cutting thrust and changing depth. Keep sound events independent of historical sonar returns.

Open assets/brand/sonar.html locally to compare fresh, stale and expired returns. In the scaffold the wreck is sqrt(27) units from the origin. A 4.5-unit pulse misses. Calculate range in 3D and preserve each sample's position and time. The study's timings are illustrative.

Test the near and far edges of a pulse, stale returns, silent drift and an extraction with the last oxygen reserve.

Own integration and final verification. Keep independent worker changes in separate worktrees if delegating. Extend automated checks and play the result. Document controls, repeatable test steps, evidence and any unverified behavior. Review the full diff and include the test plan in the milestone PR. Follow the owner's merge workflow. Leave releases and deployments for explicit approval.
```

[Open issues](https://github.com/Kodade/dead-frequency/issues) · [Build plan](PLAN.md) · [Design guide](../DESIGN.md) · [Acceptance script](../scripts/accept.sh)
