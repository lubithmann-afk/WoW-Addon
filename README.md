# AHWatch
Auction house add-on for Wow forever.

A watch list of up to 20 items checked in one search, two buy keys (Buy instantly grabs whatever is at your price; the big button works item by item), margin mode where your max follows where real supply starts, a Deals list, selling tools (Sell, Quick Sell, Mine), a profit ledger, price history with graphs and tooltips, and price-trend arrows on crafting materials.

New to it? Open **Settings** (bottom right of the AH Watch window) and press **Show me around** for a quick tour, or type `/ahw tour`.

## Install
1. Click **Code → Download ZIP** on this page.
2. Open the zip and copy the **AHWatch** folder into your game's `Interface\AddOns` folder.
3. **Windows, once:** open `Interface\AddOns\AHWatch` and double-click **Turn on auto-update**.

That's it. From then on, every time Windows starts, AHWatch checks this page, installs any newer version, and fixes the game's interface number so it isn't marked "out of date", then closes by itself.

To check right away, double-click **Check for updates now** in the same folder. To stop it, double-click **Turn off auto-update**.

## Releasing a new version
Bump `## Version:` in `AHWatch/AHWatch.toc` and push to `main`. Everyone's copy updates the next time their PC starts (or when they check now).

## Pending 1.36 changes (test build)

- Restrict planned buys to 2–20 units per action; singleton item listings are skipped.
- Item hover tooltips show only the last observed non-owned, non-singleton listing price, if available, and no historical average.
- Theme picker now offers only Classic and Backpack. Backpack uses the game's dialog textures with a gold-trimmed, brown bag-inspired palette; old theme selections migrate to Backpack. Spending limits and manual purchase confirmation remain in place.
- Existing main content layout is preserved in this first visual test; the full two-column re-layout is not yet implemented.
- Caveat: commodity price-level aggregation does not identify individual sellers, so this does not guarantee avoiding an owned 1-unit listing at the same price.
- Test on a character with limited gold and confirm the server's purchase semantics before merging.

## AHWatch 1.39 — integrated Ledger layout

Selecting **Ledger** now uses a 720×716 parent window: existing search, watch list, spend limits, and the manual Buy buttons stay in the left column, with the live Price History panel docked inside the right column. The interface uses a dark, opaque parchment-and-wood palette with gold dividers and inset watch/search areas. Selecting **Classic** or **Backpack** restores the original narrow window and detachable graph. No changes were made to order sizing, pricing checks, saved data, or buying automation.

**Testing note:** This is the first wide-layout build and still needs in-game validation on different UI scales. If your screen is small, try reducing UI scale in AHWatch settings, or switch to Classic/Backpack. Existing saved window positions may need dragging after widening.

## AHWatch 1.40 — reference design implementation

The **Ledger** look is now implemented as an interactive, dark Auction House-style interface instead of a new concept image. This release uses a 1030×716 WoW UI frame with dark charcoal/leather colors, brushed bronze/gold borders, outlined search/watch/spend sections, wider watch-item rows, a live **Pricing Summary** reading saved observations, and the existing interactive Price History graph integrated on the right. Its Buy Instantly and Search buttons are aligned side-by-side along the bottom-left. **Classic and Backpack** retain the narrow layout. This is purely a presentation change and does not add purchases or alter buying protections.

This layout is larger than 1.39; use the existing AHWatch window scale grip if needed. Not yet tested inside WoW. Capture a screenshot after installing and report any clipped text, hidden buttons, or theme-switching problems.

## AHWatch 1.42 — Ledger Art Pack integration

The Ledger theme now references real TGA textures in `AHWatch/art/` (aged parchment, ruled ledger paper, torn edges, gold trim, and a leather chart backing). They are applied as subtle overlays on top of opaque backgrounds, so the functional purchase controls and text remain on top. Classic and Backpack themes are unaffected.

**One-time asset install:** The binary art files are distributed separately as `AHWatch_Ledger_Art_Pack.zip` because the connected GitHub text-content uploader cannot upload binary TGA files. Close WoW, then extract the archive's `AHWatch/art/*.tga` into your existing `Interface/AddOns/AHWatch/art/` folder. After that run **Check for updates now** to install 1.42. The 1.42 updater preserves an installed `art` folder across future auto-updates. If the files are absent, WoW may not render the decoration; the Lua-created opaque backgrounds remain in place.

No changes to buying or server-query logic. The texture pass has not yet been validated inside WoW.

## AHWatch 1.43 — bundled Ledger artwork (no separate installer)

The main-branch updater now downloads the parchment textures **inside the GitHub AHWatch/art folder**. This replaces the earlier separate art-install requirement. Eight valid uncompressed 32-bit TGA textures are bundled (parchment, ruled ledger page, dark chart, torn edges, strip, gold divider and corner). The Ledger theme loads extensionless WoW paths and puts the decoration above opaque panel backing layers while leaving inputs and controls clickable. Existing files not shipped by GitHub are preserved, but older textures can no longer overwrite the new packaged textures. Close and relaunch WoW after updating to 1.43. Classic and Backpack, buying and scan logic are unchanged. Artwork differs from the first illustrated art ZIP; it is a lightweight, procedurally generated set meant to load reliably through the auto-updater. Needs in-game visual validation.
