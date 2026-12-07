# Hit the Deck milestone 5 testing

Follow the setup under [Running the Tests](../../../README.md#running-the-tests). From the repository root, run:

```powershell
py blackjack-roguelike/tests/regression/run.py
```

Use `python3` on macOS or Linux. Pass `--godot PATH` to select the engine executable. Add `--group unit`, `--group integration`, or `--group e2e` to run a subset. The default includes the R-to-retreat scenarios. Use `--main-snapshot` only for historical versions that predate retreat.

## Testing strategy

The Python runner launches a fresh Godot 4.7.2 headless process per scenario. The GDScript suite checks outcomes and exits with a failure code when a check fails. The runner also fails on an engine error, missing success marker, or a 30-second timeout.

Unit tests isolate blackjack rules, run state, dealer data generation, and upgrade calculations. Integration tests load production scenes and inspect state changes from button signals and input events. The two end-to-end runs start at the title, use the casino's physics detection and interact action, settle a series of hands against the actual final boss at full starting health, and reach victory or defeat before retrying.

Fixed card sequences and fixed bartender stock are test fixtures. A seed stabilizes other random choices, and music playback is disabled for headless testing. The tests use the game's blackjack engine, battle controller, and scenes directly. The two shorter ending integration tests put a combatant near defeat to isolate the screen transition. The full runs use ordinary combat damage to reach their endings and reposition the player beside the boss to keep traversal independent of the map layout. Most GUI actions emit production button signals, so physical clicks and controller focus are covered by manual playtesting.

The expanded cases were written against existing game behavior as regression tests. Any claim about test-driven development earlier in the semester needs the team's confirmation.

## Requirements and coverage

This table uses the shipped README and game as its requirements baseline. Match these rows to the IDs and wording in the team's previous milestone before using the table in the final report.

| Major requirement | Automated scenarios | What is verified |
| --- | --- | --- |
| Start a fresh run and open menus | `navigation`, `run_victory`, `run_defeat` | Start loads the casino and resets chips. Controls and credits open and close. |
| Move, interact, pause, and resume | `floor`, `navigation`, `run_victory`, `run_defeat` | Movement changes position. Approaching the boss reveals the prompt. Interact launches combat. Pause and resume update the tree. |
| Deal and play blackjack | `rules`, `round_edges`, `combat` | Deck uniqueness and refill, ace handling, dealer soft and hard 17, dealer and player busts, ties, automatic stand at the target, and one settlement per hand. |
| Wager chips and maintain the HUD | `state`, `inventory_stats`, `combat`, `wager_limits`, `combat_upgrades` | Valid transactions update balances and emit signals. All-in, empty-wallet, win, push, and loss paths are exercised. The HUD receives combat payout updates. |
| Buy upgrades and drinks | `shop`, `bar`, `inventory_stats` | Purchases charge the displayed price, grant inventory, enforce affordability or capacity, and update sold state. The slot reroll refreshes stock for a fee. |
| View items and apply combat modifiers | `floor`, `inventory_stats`, `combat`, `combat_upgrades`, `state` | Inventory displays acquired gear. Item stats stack and affect armor, damage, drink capacity, max HP, the player target, and the dealer stand threshold. Dealer loadouts respect their generated budget. |
| Defeat regular enemies or retreat | `combat`, `exit_match` | Defeated enemies stay defeated. R works before betting and after nonterminal settlement, preserves earned chips, and is blocked during active and terminal hands. |
| Reach victory or defeat and retry | `win`, `loss`, `run_victory`, `run_defeat` | Real combat can reach either ending. Retry returns to the title with reset health, chips, and inventory. |

## Manual playtest checklist

Run in the regular Godot window and record date, tester, input device, result, and any defects for each completed check.

- Start at the title and navigate the casino without debug shortcuts. Check walls, movement in each direction, and whether interaction prompts are easy to read.
- Use the mouse and keyboard or controller to bet, hit, stand, continue, and close overlays. Check button click areas and focus when menus reopen.
- Read the hand totals, chip counter, inventory, prices, and retreat hint at the default window size and in a resized window.
- Play several hands with shuffled cards. Check perceived difficulty, shop pricing, and how clearly the game explains wins, ties, losses, and drink effects.
- Listen for music transitions when entering and leaving the shop, bar, and fights. Check pause and resume during regular play.

The project-board and contributor screenshots and the dated meeting log are separate final-report evidence.
