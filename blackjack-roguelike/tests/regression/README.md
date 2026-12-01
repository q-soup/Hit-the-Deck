# Hit the Deck regression suite

Copy the regression folder into blackjack-roguelike/tests. Open the project in Godot 4.7.2 once and let the asset import finish. Install Python 3.9+ if needed. From the repository root on Windows, run:

    py blackjack-roguelike/tests/regression/run.py

If Godot is not on PATH, supply the actual executable path:

    py blackjack-roguelike/tests/regression/run.py --godot "C:\Tools\Godot\Godot.exe"

On macOS/Linux use python3 instead of py. The runner starts a fresh headless game per scenario. A failed assertion, missing completion marker, timeout, or engine error produces a nonzero exit code. Read the first ERROR or FAIL line in a failing scenario for the cause. Multiple scenes can report the same startup defect.

The default suite targets the expected game after the pending PRs, including R to exit. To compare an older branch without that feature, append --main-snapshot. This omits only the exit scenario. Fixed decks use draw order and exercise the real betting, hit, stand, and next-round buttons. End-screen cases set one combatant near defeat to avoid grinding through hands.

Scenarios cover deck and ace rules, economy and reset, upgrades and dealer generation, menus and pause, movement and prompts, inventory, shop and bartender purchases, battle settlement, final victory/loss and retry, and retreat. Tests use button signals for most menu actions. They do not establish that artwork, pointer hit areas, or audio sound correct.

Manual checks before a release:
- At 1280×720 and again in a resized window, confirm the betting banner, exit hint, chip counter and buttons are readable and clickable.
- Use keyboard and controller to navigate menus, move, hit, stand and continue. Check focus after closing an overlay.
- Listen for the casino track to resume after shopping, visiting the bar or leaving a fight.
