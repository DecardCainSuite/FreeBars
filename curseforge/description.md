# Free Bars — CurseForge

## Fields

- **Project name:** Free Bars
- **Summary:** Up to 9 action bars, laid out as a grid or an arc, with mouseover fade, paging and a clean flat look.
- **Main category:** Action Bars
- **Extra categories:** HUDs, Combat
- **Logo:** `images/FreeBars-logo-1024.png` (the 400 px version is there if needed)

## Gallery (title — description)

1. `images/fb_1.png` — **Free Bars** — Up to nine action bars, laid out your way.
2. `images/fb_2.png` — **Grid or arc** — Any number of buttons per row, or an arc around your character.
3. `images/fb_3.png` — **Every bar, its own settings** — Size, spacing, backdrop, opacity, fade, text and visibility per bar.
4. `images/fb_4.png` — **Unlock, drag, done** — Movers with a grid and snapping.
5. `images/fb_5.png` — **Key binding mode** — `/fb kb`: hover a button, press the key.

---

## Description (paste into the Markdown editor)

# Free Bars

Action bars for WoW Forever, laid out exactly the way you want: up to **9 bars**, each as a grid or as an **arc** around your character.

## Features

- **9 bars**, 1 to 12 buttons each. Bars 1 to 6 use the game's usual action pages and key bindings; bars 7 to 9 use the extra action bars 5, 6 and 7.
- **Grid or arc**: buttons per row, or an arc with its radius, how much of the circle (50 = half circle, 100 = full circle), rotation and reverse order.
- **Per bar**: button size and height, spacing, scale, backdrop, opacity, fade out with show on mouseover, show empty buttons, **empty button colour**, key binding / macro / count texts, and a visibility condition (macro syntax, e.g. `[petbattle] hide; show`).
- **Paging** of bar 1 for forms, stances, stealth, vehicle and possession (automatic per class, or your own condition).
- **Flat or Blizzard style**, short key binding texts (`S1`, `C2`, `M4`…), cast on key down.
- **Out of range**: the icon turns grey under a light red tint, so you still see which spell it is.
- **Fonts** with a live preview in the list, and outline choice.
- The game's own bars are hidden safely (no taint): pet and stance bars, micro menu and bags stay where they are.
- **Unlock mode**: drag each bar, snap to other bars or to a grid, show the grid, fine-tune with the mouse wheel.
- **Key binding mode**: `/fb kb`, then hover a button and press a key (Shift, Ctrl, Alt, mouse buttons and the wheel work too). Done saves, Cancel puts everything back.
- **Free UI bars** in one click: four rows at the bottom centre with a 3 x 4 block on each side, spells kept on their keys.
- **Profiles**: every character gets its own profile automatically; copy another character's, export / import.

**Want more fonts?** Install [SharedMedia Additional Fonts](https://www.curseforge.com/wow/addons/shared-media-additional-fonts) (or any LibSharedMedia font pack): its fonts appear automatically in the font lists.

## Commands

- `/fb` — options
- `/fb unlock` — move the bars
- `/fb kb` — key binding mode
- `/fb preset freeui` — the Free UI bars

## Free Hub

Free Bars works on its own. With **Free Hub** installed, its options open inside the hub next to the other Free addons, and a single minimap button replaces theirs.

## Notes

- Built for WoW Forever. Changes made in combat are applied when combat ends; after a /reload in combat your bars are ready as soon as the loading screen ends.
- Pauses itself with a message if Bartender4, Dominos or ElvUI's action bars are active.
- Embeds LibActionButton-1.0 (BSD licence, by Nevcairiel; licence included), renamed LibActionButton-1.0-Free.
- Bug reports and ideas are welcome in the comments.
