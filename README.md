# Hit the Deck

A top-down roguelike set on a cruise ship where every fight is a hand of blackjack. Walk around the casino, bet on hands against dealers, buy power-ups and drinks, and destroy the final boss.

Made for CSE2410 at Florida Tech by Jude-Anne Forsythe, James Wells, Jules Siegelwax, Ethan Smith and Justyn Sinanan.

### Running the Game
1. Install Godot 4.7 from https://godotengine.org/download
2. Clone our repo.
3. Open Godot, click import, and pick project.godot in the repo folder.
4. Press F5 or the play button in the top right of the project editor to start the game.

### How to Play
- Walk around the casino floor and interact with enemies to fight them
- Each round, place a bet, then hit or stand. If you win the hand, you damage the enemy and win chips. If you lose, you take damage.
- Spend your chips at the shop (power-ups) and at the bar (drinks).
- Now you're strong enough to challenge the final boss. Beat him to win. If you hit O HP at any point, the run is over.

### Running the Tests

The regression suite runs 67 checks across 10 scenarios, including blackjack rules, combat, shops, inventory, menus, victory and defeat, and leaving a fight. It runs Godot headless, so no game window opens.

1. Install Python 3.9 or newer and Godot 4.7.2.
2. Open `blackjack-roguelike/project.godot` in Godot once and let the project assets finish importing.
3. Open a terminal in the repository root, the `Hit-the-Deck` folder containing `blackjack-roguelike`.
4. Run the command for your operating system.

**Windows (PowerShell)**

```powershell
py blackjack-roguelike/tests/regression/run.py
```

**macOS or Linux**

```bash
python3 blackjack-roguelike/tests/regression/run.py
```

If the runner reports `Cannot launch Godot`, pass the full path to your Godot executable with `--godot`. For example, on Windows, replace the path below with the location of your own `.exe`:

```powershell
py blackjack-roguelike/tests/regression/run.py --godot "C:\Tools\Godot\Godot.exe"
```

A successful run ends with `Failed scenarios: none`. If a scenario fails, check its output for the failed expectation or Godot error.

### Credits
#### Art:
- Jephed, Game Between The Lines: https://gamebetweenthelines.com/
- LimeZu, Modern UI: https://limezu.itch.io/
- Chierit, Demon Slime: https://chierit.itch.io/boss-demon-slime
- Cecilia, Barista: https://cecixp.itch.io/bartenderbarista-icon-pack
- Helm3t, Cocktail Assets: https://helm3t.itch.io/cocktail-pixel-icon-pack
- Ivory Red, (Pixel) Poker Cards: https://ivoryred.itch.io/pixel-poker-cards
- Mulato, Slot Machine Kit 32: https://mulato.itch.io/slot-machine-kit-32
- YukiPixels, BoldPixels font (CC BY-SA 4.0): https://yukipixels.itch.io/boldpixels
- Other pixel art created by us.
#### Music:
- "Niji o Mitai no" - Sonomi Tameoka
- "Color Your Night" - Atsushi Kitajoh, Persona 3 Reload (Atlus)
- "Time to Make History" - Shoji Meguro, Persona 4 Golden (Atlus)
- "Stardust Speedway Zone Act 1" - Tee Lopes, Sonic Mania (Sega)
- "Hotel" - Toby Fox, Undertale
- "K.K. House" - Kazumi Totaka, Animal Crossing (Nintendo)
- "Beneath the Mask" - Shoji Meguro, Persona 5 (Atlus)
- "Heartbeat, Heartbreak" - Shoji Meguro, Persona 4 (Atlus)
- "Jump Up, Super Star!" - Naoto Kubo, Super Mario Odyssey (Nintendo)
