# User guide

Everything PB Recorder does, tab by tab. For installing it and a first recording, see the [README](../README.md).

- [Turning the recorder on](#turning-the-recorder-on)
- [Recorder tab](#recorder-tab): [criteria](#output-criteria), [clip keybinding](#clip-keybinding), [long maps](#long-maps-and-full-drives), [PyroWave](#pyrowave), [memory](#memory), [discarding sources](#discard-source-recording-when), [discarding a run early](#discard-the-recording-early-when)
- [Re-encoder tab](#re-encoder-tab): [during a run](#re-encoding-during-a-run), [how the size is met](#how-the-file-size-is-met), [map intro](#map-intro)
- [Input overlay](#input-overlay)
- [History tab](#history-tab)
- [Playback window](#playback-window)
- [Debug](#debug)
- [Files](#files)
- [When something goes wrong](#when-something-goes-wrong)

## Turning the recorder on

Open **PB recorder** in the footer (or put it away with the button at the window's top right). The switch at the bottom right of every
tab turns the recorder on (green, **Active**) and off (red, **Inactive**). Active, the
recorder starts when you enter a map, stops the moment you return to the main menu and goes on again on the next map. Stopping,
whether with the switch or by leaving the map, discards an unfinished attempt. A re-encode already queued or running carries on.
Turn it on, wait until **Recorder** under **Debug** says it is waiting for the next attempt, then restart the attempt. A run already
underway is not partially recorded.

The recorder is off each time the game starts, also when you left it on. To have it on at every start, turn on
**Start recorder at game launch** on this plugin's page in the plugin manager's settings (footer, **plugins**, then the cog).
What you do with the switch lasts until the next launch.

**The menu and its bar**: the strip along the menu's top shows the recorder's status (its icon and "ready", "recording" and so
on). The arrow beside it collapses the menu to a small bar with just the status, which sits above the game's timer while you
play. A click on the bar opens the menu again. The menu also collapses by itself when you click beside it, and in a map when
you use a controller. The bar is never in your recordings. It shows while the
recorder runs; after collapsing the menu it also shows with the recorder off, while the cursor is on screen.

Two settings on this plugin's page in the plugin manager change that:

- **Show recorder status during gameplay** (on). Then the yellow **-** at the menu's top right minimizes it to the bar. Off, there
  is a red **x** instead, which closes the menu without leaving a bar. The strip has no status, and the arrow still collapses
  the menu to a bar, shown only while the cursor is on screen.
- **Allow moving the PB recorder menu** (off). Off, the menu and its bar are always above the timer. On, drag the menu by the
  strip, or the bar itself while the cursor is on screen: they share one place and stay where you leave them. At the bottom of
  the screen the menu opens upwards, with the strip along its bottom. Where it fits neither above nor below the bar, it opens
  against the nearer edge of the screen, with the strip at that edge. **reset** beside **window position** puts them back.

## Recorder tab

The **Recorder** tab sets how a run is recorded: **Resolution** (every standard size at or under the game's own resolution, in its own
aspect ratio), **Frame rate** (30-600, capped to the game's own Frame Rate Limit or, failing that, the monitor's
refresh rate; **Auto** takes that too, but never more than 120), **Video bitrate**, **Audio options**, **Video Encoder** and **Memory buffer**, each with its own
**Auto** checkbox and an **(i)**, and **Output criteria**. Recording is always Matroska (`.mkv`); re-encoding is
always `.mp4`. The **Video Encoder** dropdown picks what records the attempt: **PyroWave**, or **H.264/H.265/AV1**
on the graphics card; recording has no software fallback, so Enable fails clearly if the chosen codec has no
hardware encoder; Auto picks PyroWave when 16 GB of memory is free for the buffer (it then keeps it down to 12 GB),
Vulkan and the PyroWave library work, **Re-encode after run** is on and the map is not too long for it (see [Long maps](#long-maps-and-full-drives)); otherwise the first of AV1, H.265, H.264
whose hardware encoder actually works at the chosen picture and rate. Setting changes apply between
attempts, never during the current one. Auto bitrate uses an encoder factor of
0.75 for H.264, 0.46 for H.265 and 0.444 for AV1 (the recorder is hardware-only; software AV1 remains available for
the re-encoder, where it can be CPU-intensive).

### Output criteria

Save criteria are WR, Top 10, Author, Gold, Silver, Bronze or PB. Every saved run
must also be a game-accepted PB. Attempts are skipped if the recorder is not ready. WR keeps a run at or under first place
and Top 10 one at or under tenth place (any run while fewer than ten are listed), as the leaderboard stood when the
attempt started; a medal criterion also keeps a run faster than any better medal's time. The icon beside the dropdown is
the chosen one's.

If the leaderboard can't be read, the recorder keeps asking during the run. When there is still no answer at the finish, WR
and Top 10 keep a PB faster than the Author time instead (any PB on a map without one), and the **Map intro** shows the
run's time without an achievement.

A Daily challenge has a leaderboard of its own, although its map is also in the hub or the workshop. In a Daily, WR, Top 10 and
PB all mean that leaderboard: for the output criteria, for **The timer passes** and for how large a source is kept. Your PB is
your best time in that Daily, so a run can be saved there that is slower than your best on the map. When your time in the
Daily can't be read, a run counts as a PB. The medals are the map's.

### Clip keybinding

A key or controller button that keeps the run you are on, for a moment worth showing. Click the button beside **Clip keybinding** and
press the one you want (Escape or a click leaves it as it was). The **x** takes it away. None is set at first. The game sees the
key too, so pick one it doesn't use.

Press it during a run, or its countdown, and the status says "saving clip" until the run ends. Then:

- Nothing discards the run any more: not the **Output criteria**, a pause, free-cam, another program in front, a death or the
  timer. A recorder that can't keep up goes on too.
- When you cross the goal, reset or leave the map, the whole run is saved from its start and re-encoded, PB or not. Its source
  is always kept, whatever **Discard source recording when** says, until you delete it in the **History** tab.
- Its re-encodes open with a pair of scissors on the title card, and the **History** tab shows them too. One that is a PB as
  well shows both there.
- In the **History** tab it is called "Clip", with its time if you crossed the goal. **Rename**, in the open run, gives it a name
  of yours: type it and press Enter. An empty name and **Save** make it "Clip" again. Its files keep their names.
- If the game's resolution changes during the run, or its window can't be captured any more, the clip is saved up to there.

A run that is not being recorded can't become a clip: one already discarded early, or one that finished without being
saved. Press the key before the goal. A clip is only lost when the game crashes, or when the drive fails or is too slow while
memory is full.

### Long maps and full drives

**Long maps**: on entering a map the recorder works out how long a saved run can be: the slowest time the **Output
criteria** still keep (tenth place for Top 10, the medal's time for a medal), or your best time there if that is faster.
Without either it takes one and a half times the slowest medal time, and with no times at all nothing changes. When a
PyroWave recording of that length would not fit in memory, an Auto **Video Encoder** takes AV1, H.265 or H.264 instead.
With PyroWave picked by hand (and an Auto bitrate), an Auto **Frame rate** goes down to 60 first, then an Auto
**Resolution** to 900p or 720p. Both go back up on a shorter map, and a setting that is not on Auto is never touched.

**Drive space**: the recorder's status turns to "warning" when twice the recording's expected size would fill the
drive of the output folder; the log says how much is free and how much the recording may take.

### PyroWave

**PyroWave** ([upstream](https://github.com/Themaister/pyrowave)) is a capture encoder for high-throughput recording. It requires
`libpyrowave-shared-1.dll` (in the release), Vulkan and a supported GPU, and writes a private PyroWave video track in MKV. The configured video bitrate is mapped to a maximum byte budget per frame. PyroWave allows 1-2000 Mbps;
the standard encoders retain their 150 Mbps limit. Auto scales with resolution and frame rate: about 150 Mbps at
1080p60, 498 Mbps at 1080p200 and 598 Mbps at 1080p240. Higher budgets improve capture quality, not throughput, and
increase memory/disk use.
Files can be very large and ordinary
players will not decode the video without PyroWave support. **Re-encode after run** decodes that track through the
optional PyroWave library and writes a standard H.264, H.265 or AV1 MP4. It can't be picked as a
re-encode's output codec. If the library or Vulkan decoder is unavailable, the re-encode fails and the
original is kept. PyroWave input uses the same predicted-quality target, file-size search, smart splitting and length preview
as other inputs. VMAF values are model predictions, not measurements; PyroWave results do not update software-AV1
rate calibration.

### Memory

Attempts buffer up to the configured GB limit (binary GiB), spilling to disk at the limit,
at 85% system memory use, or with under 2 GB of memory free. When memory is short, the video held
so far is written out at full speed. Low memory does not discard an attempt; one is
stopped only when memory is critically short and the disk cannot empty what the
recording holds. The memory slider turns yellow when the selected buffer plus current usage reaches the **Memory
usage ceiling** (a plugin setting, 50-95%, default 90%); the (i) tooltip estimates footage duration at that ceiling.
Auto sets the buffer so usage stays under the ceiling.
The **Prefer re-encoding from memory buffer** setting (on by default) reads the source directly from RAM when there is
room. A source that **Discard source recording when** says to delete is normally never saved to a
file; only re-encoded output is written. A full memory buffer or low physical memory during capture falls back to spilling to disk and
re-encoding from there instead, same as with the setting off; the attempt itself is only stopped if the disk then
cannot keep up either. A re-encode that fails (also from low memory during the re-encode stage itself) writes a
memory-only original to disk instead of losing it, closing the game does too, and the History tab can save one that is still
waiting. A crash or a power cut loses a source that is only in memory. Windows may still page memory to disk. A source to be kept is saved right after the attempt.
Fit attempts also stay in memory; only the selected re-encoded file is written, or the best attempt so far when the game closes. The re-encoder waits for available
physical memory when needed and logs every attempt and whether it fits. If the source and fit cannot fit together while
leaving a safety reserve, re-encoding fails rather than waiting indefinitely.

### Audio options

The bitrate, and the codec that makes the sound of recordings and of every re-encode. **Auto**, the default, is MP3 at 192 kb/s:
[FLAME](https://github.com/marcoarment/flame) is an MP3 encoder made for low bitrates. Picking a bitrate, or **Opus** or **AAC**
(Windows' own), by hand turns Auto off for both. With AAC the lists offer only the 96 to 192 kb/s it makes. Some players and editors
can't read Opus in an `.mp4`.

### Discard source recording when

A click on this heading, or on the next one, shows and hides its settings.

There is a size for the best thing a run achieved: PB (without a medal time), Bronze, Silver, Gold,
Author, Top 10 and WR. After the first successful re-encode the source is deleted if it is bigger than that and kept if not.
Each size is **Always** (every source is deleted), 10 MB to 1 TB, or **Never**. The defaults are 1 GB for PB to Author, 10 GB for
Top 10 and 100 GB for WR.

- A more impressive run never has a smaller size than a less impressive one: raising one raises those after it, and lowering
  one stops at the size before it.
- Nothing is deleted without a successful re-encode, and a new re-encode (**+**) in the History tab keeps the source.
- A source is deleted only if both the sizes when the run was saved and those when its re-encode ends allow it.
- A run whose place on the leaderboard could not be read counts as WR.

### Discard the recording early when

Says when the run being recorded is dropped before it ends: its recording is thrown away, the status says "not
recording", and the next run is recorded as usual. A finished run is never dropped. The host log says which of
these stopped it, at what time and on which map.

- **Paused for**: the pause menu has been open this long in one go (Instantly to a day, or Never; default 10s). The timer of
  a run that counts goes on behind the menu.
- **In free-cam for**: you have been in the free camera (inspect mode) this long in one go (default 10m).
- **Not focused for**: another program has been in front of the game this long in one go (default 1m).
- **The ball dies**: a fall, also after a checkpoint, where the run goes on and could still be a PB. Off by default.
- **The timer passes**: the in-game timer is a second past a time: WR, Top 10, a medal's time, your PB or a Custom one. The
  extra second keeps a close finish from being lost. **Auto**, the default, follows the **Output criteria**:
  recording stops once the run can't be saved any more, so with Top 10 past the tenth place's time, or past your PB if that
  is faster (only personal bests are saved). A changed criterion counts from the next run. The box beside it shows the time
  in use on the map you are in. Type another there, in seconds (`83.5`) or minutes:seconds (`1:23.5`), to make it **Custom**.
  `--:--.---` means there is no limit: at the main menu, and on a map without that time, such as PB before your first finish. A WR or
  Top 10 time that can't be read from the leaderboard doesn't end a run either. A yellow line under it warns when the time is
  below what the **Output criteria** asks for on this map: a run in between is thrown away although you wanted it saved.

## Re-encoder tab

The **Re-encoder** tab sets what a re-encode writes, independent of the recording
settings, never larger or faster than the recording. Each row has an **Auto**
checkbox and an **(i)**; with Auto checked the row follows the Recorder tab, and
changing it by hand unchecks Auto.

- **Resolution**: the Recorder tab's list, cut to the recording's own size (scaled
  on the graphics card). Auto: the recording's resolution, or less for a long run (below).
- **Frame rate**: a slider over the recording's frame rate divided by a whole
  number, 24 or more (a 120 fps recording offers 24, 30, 40, 60 and 120). Auto:
  the highest option up to 120 fps. In (GPU) H.265 a re-encode is held to 300 fps (a
  recording above that is limited to it; a lower one is never raised).
  Auto too goes lower for a long run: once the run is over and its length known, the frame rate goes down to 60 and then
  the resolution to 900p and 720p, only as far as it takes to fit one file of **Max file size** at the quality range's
  minimum. A run too long for 720p60 is cut into files at that. A new re-encode (**+**) in the History tab uses exactly what you pick.
- **Audio bitrate**: the options up to the recording's. Auto: the recording's.
- **Output codec**: (GPU) H.264, (CPU) H.264, (GPU) H.265, (GPU) AV1 or (CPU) AV1.
  Auto: (CPU) AV1, which needs about half the bits of (GPU) AV1 for the same quality but takes longer, often more than
  the length of the run. Above 480 fps, which it can't do, Auto takes the first of (GPU) AV1, (GPU) H.265 and (GPU) H.264
  that the graphics card can encode at the re-encode's picture and rate.
- **Quality Range**: the lowest VMAF (60-95) a re-encode may drop to, shown as
  `Range: [minimum] - 95` (the top is fixed); the slider is
  red at 60-69, yellow at 70-89 and green at 90-95. Auto: 90.
- **Max file size**: the largest a re-encoded file may be. A ceiling, not a target.
- Between two lines, the prediction: `Prediction: A PB of 01:00 outputs: 1 file | 12.34MB each | 1080p60.` and a slider under it that
  sets the run length, 1 second to 3 hours (a minute to begin with). Its (i) says the VMAF the prediction reaches. The
  prediction covers 5 seconds more than the run length: the countdown (1 second) and the results (at least 4).

### Re-encoding during a run

**Pause re-encoder** queues a re-encode until the run ends, one re-encode at a
time. **Slow down re-encoder** lets it carry on during the run: a software AV1
re-encode moves onto a few whole cores of its own (a quarter of the processor's
cores) at the lowest priority and gets every core back when the run is over;
other encoders run at about half speed. A software AV1 re-encode otherwise uses
half of the cores, so the game and the recorder keep the rest. A change takes
effect at once, also for re-encodes that are already queued or paused.

### How the file size is met

With a maximum file size set, the re-encoder aims at VMAF 95 and decides in this order:

1. If the run does not fit one file at VMAF 95, the quality is lowered toward the
   minimum before it is split.
2. If it still does not fit at the minimum, it is cut into the fewest equal parts,
   N, that fit under the cap (with 2% headroom).
3. With N fixed, the quality is raised to the highest VMAF (up to 95) that still
   fits in N files.

Sizes come from a model, not a table: bitrate at VMAF 95 is a per-codec
bits-per-pixel figure (hardware AV1 < H.265 < H.264; hardware AV1 is an estimate, and
software AV1, measured on game recordings, refines its own from the re-encodes it finishes) scaled by picture size (exponent 0.9) and frame rate, and
bitrate at other VMAF values scales with `(Q / (100 - Q))^0.2`, steepest near 95. Software AV1 falls much faster, with an exponent of 1.1,
and is never planned below a fifth of its rate at 95 (about VMAF 82). Audio and about 2%
container overhead are added, and the result is divided evenly by N. It is an
estimate; the real encode fills the cap when the cap decides, so its quality is
at least the predicted VMAF.

The prediction only does arithmetic, so it follows the slider with no encoding. It turns red when the size limit is
too small for even the lowest quality in the Quality Range.

### Map intro

**Map intro** (this plugin's page in the plugin manager, on by default): every re-encode opens with a card that shows the
map's preview picture, blurred, with its name (top left), the date of the run (top right, as 2026-12-28), your Steam avatar and name (bottom left), the run's
achievement with its icon and time (beside you, or above you when it would meet the maker) and the map's maker (bottom right),
all in the game's own font. It fades into the recording from the first moment, picture and sound, and is gone exactly when
the timer starts, so it adds no time. Long names go on in further lines at the same size. A re-encode cut into parts has the
card in front of the first. It is gathered as a map loads, so a run recorded while the setting was off, or by an earlier
version, has no intro. A top 10 run says its place, from "TOP 2" to "TOP 10".
A run in a Daily challenge has a calendar icon before the map's name.

A world record says "World Record", or "Former WR" when it has been beaten by the time the re-encode starts, also by yourself. The
recorder asks the leaderboard for that each time; without an answer within ten seconds the card keeps "World Record". A card is made
with its recording, so one by an earlier version has no date. When such a world record has been beaten, its re-encode gets a new card
with "Former WR" and the date.

A map without a preview picture gets a plain dark background, and the game's own tracks show no maker.

## Input overlay

**Input overlay behavior**, on this plugin's page in the plugin manager, says where the game's own input overlay shows, the dots
for steering and jumping:

- **Use game setting** (the default): as without PB Recorder. With the overlay on in the game's settings it is on your screen
  and in recordings, with it off in neither.
- **Show only during gameplay**: on your screen, not in recordings.
- **Show only in recordings**: in recordings, not on your screen.

The last two work whether the game's own overlay is on or off, and hide it while you play if it is on. The game's setting itself
is never changed: it counts again with **Use game setting**, or when PB Recorder is turned off or removed.

The overlay is where the game would show it, and can't be moved. In a recording it is part of the picture, so it can't be
taken out of a video afterwards or put into an older one.

With the recorder off, **Show only during gameplay** shows the game's own overlay, since there is no recording to keep it out of.
With it on, the overlay is a small window over the game, like the recorder's status. Such a window can add a few milliseconds
until a picture is on screen, so choose another option if the game feels slower to react.

## History tab

**History**, at the bottom left of every tab, has a card for every map with a recorded run that still has a file, the map you raced last first.
It is kept across game starts, for the last 200 recordings.

- Your best run on the map is open, with its source recording and the re-encodes made from it. So is the last one, when it isn't the best:
  a clip, for example. Each run has a box of its own with its files. The others are one line each: the chevron at the right of a run opens or closes it. Opening another run closes it too. With more than three other runs, the chevrons above them show older and newer ones.
- At the top right of a card is your place on the map's leaderboard, such as **Current ranking: #37 of 1,204**. It is looked up again every few
  minutes and after a new PB. Maps without a leaderboard show nothing there.
- Each Daily challenge has a card of its own, with the calendar icon and its date (UTC). Its best run and your place are those of that
  Daily (**Final ranking** once it is over), and the map's own card leaves its runs out.
- **Play again** starts the map. One you don't have any more is downloaded first. From a Daily, the
  game goes to its main menu first, so that your time on the new map can't count for the Daily. When a map can't be opened the button
  turns red until you go elsewhere, and the **Debug** tab's log says why. On today's Daily it starts the Daily itself, as the game's own button does; from a map, the game goes to its main menu first. Once the
  Daily is over it starts the map as usual.
- **Find map** is there instead for runs of an earlier version while it isn't known which map they are on. **History** looks for those by
  itself, once each time the game runs: by your best times and leaderboard entries, and by name on the workshop. When several maps have the name
  and your times don't tell which, or none has, enter the map once. The button looks again, and its tooltip says how it went.
- At the right of the search bar are the pages: the chevrons go to the previous and next one, or type a page number and press Enter.
- The bar at the top searches your maps by name: click it and type. Click a map, or press Enter for the first, to go to its card.
- When you set a new PB, the unfinished re-encodes of your slower runs on that map are cancelled, so only the best one is made.
  Re-encodes you started yourself (**+** or **Try again**) go on, and so do those of runs on another leaderboard, such as a daily
  challenge's. **Cancel active re-encodes upon new PB**, on this plugin's page in the plugin manager, turns this off.
- The source of a cancelled re-encode is kept, also when you cancelled it yourself. With **Also discard source when re-encode is
  cancelled**, on the same page, it is deleted instead, whatever its size. A locked source, one you saved from memory and one that another
  re-encode still needs always stay.
- The **lock** beside a source or re-encode keeps it: it can't be deleted, its re-encode can't be cancelled, and a new PB doesn't cancel it. A locked source is
  not deleted after its re-encode either. A closed yellow padlock is locked, an open grey one isn't; click it to switch.
- Each run shows the icon of the best thing it achieved, as in **Discard source recording when**, its time and the date. The picture is the best run's title card (the [map intro](#map-intro), also when that is off). A run in the top 10 has its place, **#2** to **#10**. A run without a card shows its first frame.
- Hold the mouse over the picture to play about 30 frames from the whole run. They are made in the background the first time the
  run is listed, never during a race, so they can take a moment.
- Runs recorded before the recorder kept track of what they achieved have no icon, and older top 10 runs a plain **10**.
- **Re-enc** is a re-encode. A file that was deleted, or never saved, is struck through. Sizes are green under 1 GB,
  orange under 10 GB and red from there on.
- The run's time is cut off after the thousandths, as in the game. Hold the mouse over it for all 15 decimals (runs recorded
  before these were kept have none).
- Next to the source's size is how many frames are missing from it, such as "443 frames dropped (34%)": yellow above 2%. Runs
  recorded before this was counted, and those without any, say nothing. A frame that repeats because the game itself drew no new
  one isn't counted.
- The **folder** in front of a source or re-encode shows its file in File Explorer.
- The **watch** button beside it, a screen with a play sign, plays the file in a [window of its own](#playback-window), also a source that is only in memory.
- The **trash can** beside a source or re-encode deletes its file for good, after asking once. A source's is off while a
  re-encode still needs it. When the last file of a run is gone, the run leaves the list.
- Re-encodes are made one at a time. The pause button on the one under way stops it where it is, and the ones queued at that
  moment wait with it. A new re-encode, or a new run's, doesn't: it starts at once.
- Re-encodes are listed in the order they were finished, then in the order they will be made.
- The play button resumes a paused re-encode, or starts a queued one now. The one it takes the turn from is paused, and goes on
  by itself afterwards; one you paused yourself waits until you press play, also after you restart the game.
- A paused re-encode keeps what it needs in memory. If you close the game, or memory runs short, a **(CPU) AV1** one goes on
  after the frames it had finished; with the other encoders the file it was making is started over. Finished parts and tries are
  always kept.
- The trash can on a queued or paused re-encode cancels it. It asks first when progress or the source would be lost.
- The plus button (**+**), on the last file of a run, makes another re-encode with other settings, while the source is on disk or in memory. Its button says
  **Add to queue** instead of **Start re-encode** while another one is under way: the new one waits its turn. The source is
  kept, unless an earlier re-encode still waiting was set to delete it: it is deleted after the last one.
- **Save to disk** is there for a source that is only in memory (**Prefer re-encoding from memory buffer**).
  Once it is saved the game can be closed, and the re-encode is done at the next start. The saved source is kept, whatever
  **Discard source recording when** says, until you delete it here.
- Each **re-encode** is queued, in progress (with how far it is), paused (with how far it was), paused until the run ends, finished or failed (with the
  reason, and **Try again** while the source is there).

Re-encodes that were waiting or under way when the game closed go on at the next start. The parts of a split re-encode
that were finished are kept, and so are the finished fit attempts at the file being made. The attempt under way goes on after
the frames it had finished with **(CPU) AV1**, less about a second of video that was still in the encoder, and is started over
with the other encoders.

Closing the game never asks about re-encodes: they are stopped, and go on at the next start (one you had paused stays paused).
A source that is only in memory, or still being written, is put on disk before the game closes, whether or not a re-encode is
running. If **Discard source recording when** says not to keep it, it is deleted once its re-encode is finished. When that takes a while, a small window says so. Only if a recording can't be saved does the game ask before closing.

## Playback window

The **watch** button in **History** plays a source or re-encode in a window over the game, which can stay open while you play.

- Drag it by its picture. It snaps to the edges and corners of the screen and of the game. Drag any edge or corner to resize it: it
  always keeps the video's shape, so it never has bars.
- Click it to pause or go on. With the mouse over it, it has a bar to scrub, the time on the run's timer, a button for the sound
  and one to close it. It opens again where you left it.
- On the map the video is of, it waits on the first moment of the run during the countdown, starts over with every run, and is at
  00:00.000 exactly when your timer is. So what you see is where that run was at your time. If you pause the game in the countdown,
  the video plays meanwhile, and is back at the start when you go on.
- Pausing or scrubbing it during a run stops it from following, until the next run. Opened in the middle of a run, it follows from
  the next one.
- When you beat the run it shows, it changes to the new one once that has a re-encode.
- It doesn't show in recordings, unless you turn on **Show playback window in recording** on this plugin's page in the plugin manager:
  then they have it where you have it, without its controls. Other programs that capture the screen, such as for a stream, never see it.
- It is silent during runs. **Playback sound during runs**, on this plugin's page in the plugin manager, changes that; recordings
  don't have its sound.
- It draws only as many frames as your screen shows, without any sharpening or smoothing. If it could not keep up during a run, or the
  game ran slower with it, **History** says so under that run: a re-encode at a lower resolution plays more easily.
- A window over the game can add a frame of display delay. On a second screen it doesn't.

## Debug

**Debug**, at the bottom left of every tab, shows what the recorder is doing, the current error, the versions and the log, and opens
the full log file. **Last warning** and **Last error** say what last went wrong and when; click one to go to that line in the log.
The dropdown shows the recorder's lines, the re-encoder's, both, all problems (also other plugins') or everything. Warnings are
yellow and errors red.

The **Debug** button is red while the recorder can't record or has lost the run under way, yellow when a run is recorded
but not cleanly or something else went wrong since the last run began (a save that failed, for example), and grey otherwise. A run
dropped by **Discard the recording early when** is neither.

## Files

Recordings default to your Windows Videos folder under `Ballest`, in a folder for each map, with their re-encodes beside them:

- Source: `Ballest_[map]_[time]_[player]_Src00_SW_PYW.mkv`. A clip has `_Clip` after the player's name; if you reset, its time is
  how far the run got.
- Re-encodes: `Ballest_[map]_[time]_[player]_Enc01_HW_AV1.mp4`, then `Enc02`, `Enc03` and so on, one number for each re-encode of
  that run. A deleted one's number isn't used again. One cut into parts ends in `_Part1`, `_Part2`...

The last two parts say what made the file: `HW` is the graphics card's video encoder and `SW` is the processor or PyroWave, followed
by `H264`, `H265`, `AV1` or `PYW` (PyroWave). If you get the same time on a map twice, the later run has ` (2)` after the player's
name, in all its files. The time has all 15
decimals the game counts, such as `0-00-52.612345678901234`. Nothing is ever overwritten, and videos from before these names keep the ones they have.

With **Single folder mode** on, in the plugin's settings under **Output folder**, there are no map folders: every file goes
directly into the output folder. When you switch it on or off, a question asks whether to move the files that are already
there. **Move files** takes them out of their map folders, or back into them, and removes map folders that end up empty;
**Leave them** only changes where new files go. Files of a run that is still being re-encoded follow when that is done, and a
file that another program has open moves when the game next starts. Recordings in an output folder you used earlier stay there.

A new map folder opens in File Explorer's **Details** view, sorted by name. Folders you already have keep their view, and so
does one you change yourself.

An empty or relative output path (the **Output folder** setting) is resolved beneath that default folder.

## When something goes wrong

The recorder's status, in the menu's top strip and on the bar above the timer, turns **blocked** (red) when the attempt in progress is not being recorded (for
example when the recorder cannot keep up and drops to a lower resolution, or is still preparing), until the next
attempt begins. It turns **degraded** (yellow) when an attempt is recorded but not cleanly: a quarter or more of
its frames were dropped or late, so the video is less smooth and the audio glitches. When that goes on for about
4 seconds, the run is still recorded to its end, and the next one gets a lower **Frame rate** that the computer managed (or,
at 60 fps, a lower **Resolution**), which turns its **Auto** off. The **Video Encoder** is never changed for this. Both, and failed
saves or re-encodes, are shown under **Debug** and written to the host log.
A crash may leave an `.attempt-*` file.

The chosen frame rate is not guaranteed: it depends on how fast the game draws, on the graphics card and processor having
room left, and on the disk when memory runs short. If frames are missing, try a lower frame rate or resolution first.
