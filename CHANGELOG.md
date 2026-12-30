# Changelog

What changes for players, newest first. The format is [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the
versions follow [semantic versioning](https://semver.org).

## [1.0.3] - beta 4

Needs beta 4 of the plugin manager, which the game offers first.

### Added

- **History** has one card for each map, with all of its runs. The best run and the last one are open, a click opens the others.
  Each run has a box of its own with its files.
  Each Daily challenge has a card of its own, with your place on its leaderboard.
- A map's card shows your place on its leaderboard, and **Play again** starts the map, or the Daily while it is on. When it can't be opened the button
  turns red until you go elsewhere, and the log says why. From a Daily, the game goes to its main menu first.
- **Find map**, in its place on a run from before maps were kept: looks for the map on the workshop by its name and your times. **History**
  does so by itself the first time you open it.
- A search for your maps in **History**, which goes to the map's card.
- Page buttons and a page number to type at the top of **History**, which stay in the same place on every page.
- **Cancel active re-encodes upon new PB**, in the plugin's settings (on by default).
- **Also discard source when re-encode is cancelled**, in the plugin's settings (off by default): deletes the source of a re-encode
  that a new PB or you cancel.
- A lock beside every source and re-encode: a locked one can't be deleted or cancelled, and a new PB doesn't cancel it.
- **Clip keybinding**, on the **Recorder** tab: a key or controller button that saves the run you are on, PB or not. Nothing discards
  that run any more, and its source recording is always kept. Clips have an icon of their own, a pair of scissors,
  and **Rename** in **History** gives them a name.
- **History**: a button beside each file plays it in a window over the game. Drag it anywhere, it snaps to edges and corners, and
  resize it from any side, always in the video's shape. It can stay open while you play: on the same map it starts over with every
  run and is at 00:00.000 when your timer is, so you see how you are doing against that run.
- **Show playback window in recording**, in the plugin's settings (off by default).
- **History** suggests a re-encode at a lower resolution when that window could not keep up or slowed the game down.
- **Playback sound during runs**, in the plugin's settings (off by default).
- The title card has the date of the run in its upper right corner, as 2026-12-28.
- The title card of a run in the Daily challenge has a calendar icon before the map's name.
- The title card says "Former WR" when you re-encode a world record that has been beaten since, also one recorded by an earlier version.

### Changed

- A new PB cancels the re-encodes of your slower runs on that map, so only the best one is made. Those you started yourself, clips
  and locked ones go on.
- **History** lists a run's re-encodes in the order they were finished, then those to come in the order they will be made. One that is moved
  ahead in the queue moves up.
- Dates in **History** are shorter: 2026-12-28 @ 07:03 AM.
- The title card says "TOP 2" to "TOP 10" beside the icon of a top 10 run.
- **Start recorder at game launch** off now means the recorder is off at every start. It came up as it was last left before.
- New map folders open in File Explorer's **Details** view, sorted by name. Existing folders keep their view.

### Fixed

- In a Daily challenge, WR, Top 10 and PB go by the Daily's own leaderboard, for the **Output criteria**, **The timer
  passes** and the sizes of kept sources. A run that was good only in the Daily could be discarded before.

## [1.0.2] - beta 3

Needs beta 3 of the plugin manager, which the game offers first.

### Added

- **Show recorder status during gameplay**, at the top of the plugin's settings (on by default). Off: the recorder's
  menu's **x** closes it completely, and no status is shown.
- **Allow moving the PB recorder menu**, in the plugin's settings (off by default). Off: the menu and its bar are always above the
  timer. On: drag them anywhere. At the bottom of the screen the menu opens upwards, and its strip is always at the
  screen's edge when the menu lies against one.
- **History** shows how many frames a recording is missing, in yellow above 2%, and all 15 decimals of a run's time when the
  mouse is over it.
- A warning under **The timer passes** when that time would discard runs the **Output criteria** asks for.
- **Input overlay behavior**, in the plugin's settings: the game's input overlay can show only during gameplay or only in
  recordings, whatever the game's own setting says. The game's setting is never changed, and is what counts by default.
- **Debug** shows the **Last warning** and **Last error** with the time each was logged. A click on one goes to that line in the
  log.
- **History**: a re-encode can be paused. The play button resumes it where it was, and the trash can cancels it.

### Changed

- The recorder's status and the menu are now one: the status is in the strip along the menu's top, and the collapsed menu is a
  small bar with only the status and the arrow, just above the game's timer. The menu collapses by itself when you
  click beside it, and in a map when you use a controller. The bar never shows in recordings. A place you dragged the menu or the status to before is not kept.
- The menu's **x** is a yellow **-** that minimizes it to the bar while the status is shown during gameplay.
- Closing the game no longer asks about re-encodes. They stop, and go on at the next start: **(CPU) AV1** after the frames it
  had finished, the others from the start of their file.
- A re-encode you add while others are paused starts at once, and so does a new run's.
- **History**: a folder in front of each file shows it in File Explorer, instead of one **Show in folder** button for the run.
- File names and the log have a run's time with all its 15 decimals. The title card and the **History** tab cut it off after
  the thousandths, as the game does; they were rounded before, and could be a thousandth more than the game's.
- With **Show only during gameplay** and the recorder off, the input overlay is the game's own.
- When too little memory is free for PyroWave, the log says so as a warning, with how much is free and needed.
- **History**: **New re-encode** is a plus button, and **Switch to this** and **Cancel** are a play button and a trash can.
- The log under **Debug** can show the recorder or the re-encoder by itself. Warnings are yellow and errors red, and **Last
  error** is now called **Current error**.
- The log says much more: what each attempt is recorded with and is discarded for, how each recording and re-encode ended, and
  when a finished run was not recorded, why not.
- **Auto** never records at more than 120 fps. A higher **Frame rate** can still be set by hand.

### Fixed

- Choosing a **Resolution** on the **Re-encoder** tab could move the **Frame rate** slider under the open list, and turn its **Auto** off.
- Switching to another re-encode started the one under way over. It is now paused, and goes on where it was afterwards.
- A source recording you saved with **Save source to disk** was still deleted when its re-encode finished, or the re-encode was
  marked failed because it couldn't be. It is now kept.
- After the recorder lowered its frame rate or resolution it prepared twice, and could miss the next run.
- A video encoder that makes the recorder freeze twice in one game session is replaced by the one **Auto** would choose
  without it, and the log says so. With **Auto** on, that lasts until the game restarts; an encoder chosen by hand is changed
  for good.

## [1.0.1] - beta 2

Needs beta 2 of the plugin manager, which the game offers first.

### Added

- **Single folder mode**, under **Output folder** in the plugin's settings: every file goes directly into the output folder
  instead of a folder for each map. Switching it asks whether to move the existing files too.
- A logo.
- File names that say what each video is: `Src00` for the source recording, `Enc01` and up for its re-encodes, then the
  encoder. Every one is different, so nothing is written over. Older videos keep their names.
- The log says when Auto switches the video encoder, and why.

### Changed

- The button that makes a **New re-encode** says **Add to queue** while another re-encode is under way.

### Fixed

- **Slow down re-encoder** paused the re-encodes that were already waiting or running. It now reaches them at once.
- A PyroWave recording that can't keep up lowers the frame rate for the next run, then the resolution, as the other
  encoders did.
- Changed settings weren't used while you kept restarting. The next run now takes them.

## [1.0.0] - 2026-12-24, beta 1

The first public version.

### Added

- Records your runs in the background and saves a video of personal bests, or only of medals, Top 10 or world records.
- Recording with H.264, H.265 or AV1 on the graphics card, or PyroWave, into memory first.
- Automatic resolution, frame rate, bitrate, encoder and memory buffer, which take the map's length into account.
- Re-encoding to MP4 within a file size, with a prediction of the number of files and their quality.
- A History tab with every recording and its re-encodes: make another, switch, cancel, try again, delete. Each run shows its
  title card, and a slideshow of the run while the mouse is over it.
- Which source recordings to discard, when to discard a recording early, and the audio codec (MP3, Opus or AAC).
- A Debug tab with the recorder's state, the last error and the log; its button turns yellow or red when something is wrong.
- A map intro in front of re-encodes.
- A menu that is dragged by the strip along its top, stays where you leave it and shrinks to that strip. The recorder's status
  can be dragged too while the cursor is shown.
- A choice when the game is closed during a re-encode: finish it first, close now or go back.
