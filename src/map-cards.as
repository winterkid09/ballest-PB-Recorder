// The History tab's cards: one for each map with recordings, and for each Daily challenge, the one raced last first. The run with the
// best time and the newest one are open, with their source and re-encodes; the others are one row each, which a click opens. history-tab.as makes the rows of an open run.
const uint kMapRuns = 3;                // the other runs shown at a time under the best one
const uint kSearchResults = 12;
const uint kCardTitle = 24, kDailyCardTitle = 14;       // characters of a map's name on its card, so the row fits in the page's width
const float kRunPadX = 8, kRunPadY = 4; // inside the box round a run
const float kRunDark = 0.1f, kRunDarker = 0.2f;     // black over the card: this much darker
const uint kClipTitle = 24;             // characters of a clip's name on its row
const float kClipNameBox = 230;
const float kNavWidth = 52;             // a page number, and what follows it
const int kDoToggleRun = 20, kDoOlderRuns = 21, kDoNewerRuns = 22, kDoImprove = 24, kDoLock = 25, kDoToggleBest = 26;
const int kDoRename = 27, kDoSaveName = 28, kDoKeepName = 29, kDoFindMap = 30;

// Where the player is in a map's other runs, until the game closes. `run` is any run on the map.
class MapView
{
    uint run = 0;
    uint first = 1;
}
class MapSpot
{
    UI::Text@ text;
    uint run;
    string label;
}
array<MapView@> mapViews;
uint runOpened = 0;                     // the one opened beside the best and newest runs. Opening another closes it, so the page stays on the screen
array<uint> runsClosed;                 // best and newest runs the player closed
array<uint> pageStarts;                 // where each page starts in the list of maps
uint pagesVersion = 0;                  // the history's version they are for
uint historyPage = 0;                   // the page shown, from 0
UI::TextInput@ pageBox;
bool pageTyping = false;
array<MapSpot@> mapSpots;               // the places on the leaderboard on the page
uint mapFound = 0;                      // a run on the map the search jumped to: its card has a frame
bool mapStarting = false;               // the last "Play again" isn't in its map yet
uint mapAsked = 0, mapFailed = 0;       // the run it was for, and the one whose map could not be opened (its button is red)
string mapProblem;                      // why
string mapFailedAt;                     // where the player was then: the button is as before once they are elsewhere
uint clipRenaming = 0;                  // the clip whose name is being typed
string clipTyped;                       // what the box has, for when the page is built again
UI::TextInput@ clipBox;                 // null when it isn't on the page

class SearchResult
{
    UI::Button@ button;
    int fold;
}
UI::TextInput@ searchBox;
UI::Text@ searchNote;
int searchNoteFold = -1, cardsFold = -1;        // the rows under the results, and everything else on the page
array<SearchResult@> searchResults;
array<uint> searchFound;                // the map (one of its runs) behind each result
string searchShown;                     // what was last looked for

// A run on a map's card.
class CardRun
{
    Source source;
    array<uint>@ reencodes;
    bool starts = false;                // open until the player closes it
    bool open = false;
}

// Whether the first of the other runs is newer than the best one, so the newest on the map: it starts open too, as a clip or a run
// kept for another reason would be missed otherwise.
bool NewestIsOther(const array<uint>@ runs)
{
    return runs.length() > 1 && runs[1] > runs[0];
}

// A map's card as it is to be shown.
class MapCard
{
    array<uint>@ runs;                  // all on the map, the best first and then newest first
    array<CardRun@> shown;
    uint first = 1;                     // the first of the other runs shown

    void Add(uint run, bool starts)
    {
        CardRun entry;
        if (!entry.source.Read(run)) return;
        entry.starts = starts;
        entry.open = starts ? runsClosed.find(run) < 0 : runOpened == run;
        if (entry.open) @entry.reencodes = Recording::HistoryReencodes(run);
        shown.insertLast(entry);
    }

    void Read(uint map)
    {
        @runs = Recording::HistoryRuns(map);
        if (runs.length() == 0) return;
        Add(runs[0], true);
        MapView@ view = ViewOf(runs);
        if (view !is null) first = view.first;
        while (first > kMapRuns && first >= runs.length()) first -= kMapRuns;
        for (uint i = first; i < first + kMapRuns && i < runs.length(); i++) Add(runs[i], i == 1 && NewestIsOther(runs));
    }
}

// The rows of a card as it is before the player opens or closes a run, so that this never moves a map to another page.
uint CardRows(uint map)
{
    const array<uint>@ runs = Recording::HistoryRuns(map);
    Source best;
    if (runs.length() == 0 || !best.Read(runs[0])) return 0;
    const uint others = runs.length() - 1;
    uint rows = 2 + HistoryRows(best, Recording::HistoryReencodes(best.id)) + (others > kMapRuns ? kMapRuns + 1 : others);
    Source newest;
    if (NewestIsOther(runs) && newest.Read(runs[1])) rows += HistoryRows(newest, Recording::HistoryReencodes(newest.id));
    // (the boxes round the runs: about half a row for each)
    rows += (2 + (others > kMapRuns ? kMapRuns : others)) / 2;
    return rows < 3 ? 3 : rows;         // its picture
}

// Where each page starts, for cards of these heights: as many on a page as fit, and one at least.
array<uint> PageStarts(const array<uint> &in rows)
{
    array<uint> starts = {0};
    uint used = 0;
    for (uint i = 0; i < rows.length(); i++)
    {
        if (used > 0 && used + rows[i] > kHistoryRows)
        {
            starts.insertLast(i);
            used = 0;
        }
        used += rows[i];
    }
    return starts;
}

void FindPages(const array<uint>@ maps, uint version)
{
    if (pagesVersion == version && version != 0) return;
    array<uint> rows;
    for (uint i = 0; i < maps.length(); i++) rows.insertLast(CardRows(maps[i]));
    pageStarts = PageStarts(rows);
    pagesVersion = version;
}

uint PageOf(uint map)
{
    uint page = 0;
    while (page + 1 < pageStarts.length() && pageStarts[page + 1] <= map) page++;
    return page;
}

MapView@ ViewOf(const array<uint>@ runs)
{
    for (uint i = 0; i < mapViews.length(); i++)
        if (runs.find(mapViews[i].run) >= 0) return mapViews[i];
    return null;
}

// "1204" as "1,204".
string Thousands(int number)
{
    string text = "" + number;
    for (int at = int(text.length()) - 3; at > 0; at -= 3) text = text.substr(0, at) + "," + text.substr(at);
    return text;
}

// The player's place on a map's leaderboard. Nothing where there is none.
string SpotText(int rank, int players)
{
    if (rank < 0) return "...";
    if (rank == 0) return "";
    return "#" + Thousands(rank) + (players >= rank ? " of " + Thousands(players) : "");
}

void ShowSpot(MapSpot@ spot)
{
    int players = 0;
    const int rank = Recording::MapRank(spot.run, players);
    const string place = SpotText(rank, players), now = place == "" ? "" : spot.label + place;
    if (now != spot.text.text) spot.text.text = now;
}

// What a run is called: its time. A clip has a name, "Clip" until the player gives it one, and a time only when it finished.
string RunTitle(bool clip, const string &in name, double seconds)
{
    if (!clip) return RunTime(seconds);
    const string title = name == "" ? "Clip" : name;
    return seconds > 0 ? title + ", " + RunTime(seconds) : title;
}

// A clip's name, and in an open run "Rename" or the box to type one in: a closed one's row has no room for more.
void AddClipName(uint run, bool open)
{
    if (open && clipRenaming == run)
    {
        @clipBox = controls.AddTextInput(kClipNameBox, "Clip", 15);
        clipBox.clearOnSubmit = false;
        clipBox.value = clipTyped;
        AddHistoryButton("Save", kDoSaveName, run);
        AddHistoryButton("Cancel", kDoKeepName, run);
        return;
    }
    const string name = Recording::ClipName(run), title = Shortened(name == "" ? "Clip" : name, kClipTitle);
    UI::Text@ text = controls.AddText(title, 15);
    if (name != "" && title != name) text.SetTooltip(name);
    if (open) AddHistoryButton("Rename", kDoRename, run);
}

void AskClipName(uint run)
{
    clipRenaming = run;
    clipTyped = Recording::ClipName(run);
}

// Enter in the box, or "Save": an empty one makes it "Clip" again.
void SaveClipName()
{
    Recording::RenameClip(clipRenaming, clipBox.typed);
    clipRenaming = 0;
}

void AddRunIcon(Source@ source)
{
    const bool clip = Recording::HistoryClip(source.id);
    if (clip) AddAchievementIcon("clip", kHistoryIcon);
    const string achievement = Recording::HistoryAchievement(source.id);
    if (kKeepKeys.find(achievement) >= 0) AddAchievementIcon(WithPlace(achievement, Recording::HistoryRank(source.id)), kHistoryIcon);
    else if (!clip) controls.AddSpace(kHistoryIcon);
}

// What a closed run's re-encodes are at: the first that isn't done, and how many wait behind it.
void AddRunState(uint run)
{
    array<uint>@ reencodes = Recording::HistoryReencodes(run);
    for (uint i = 0; i < reencodes.length(); i++)
    {
        string status, path, problem;
        int files = 0;
        double megabytes = 0;
        if (!Recording::HistoryReencode(reencodes[i], status, path, files, megabytes, problem) || status == "finished" || status == "failed")
            continue;
        UI::Text@ text = controls.AddText(ReencodeStateText(reencodes[i], status), 13);
        ColorHistory(text, status);
        HistoryProgress entry;
        @entry.text = text;
        entry.id = reencodes[i];
        historyProgress.insertLast(entry);
        return;
    }
}

// A run, in a box of its own: its time, the icon of what it achieved, when it was, and at the right edge the chevron that opens or
// closes it. Its files follow when open. The boxes are darker than the card, in two shades by turns.
void AddCardRun(CardRun@ run, bool darker)
{
    const int box = controls.StartBox();
    controls.SetCardStyle(box, 0, 0, 0, darker ? kRunDarker : kRunDark, kRunPadX, kRunPadY);
    controls.SetCardFrame(box, 0, 0, 1, 1, 1, 0.3f);
    const bool clip = Recording::HistoryClip(run.source.id);
    if (clip) AddClipName(run.source.id, run.open);
    if (!clip || run.source.seconds > 0)
    {
        UI::Text@ time = controls.AddText(RunTime(run.source.seconds), 15);
        if (HasMoreDigits(run.source.seconds)) time.SetTooltip(Recording::TimeText(run.source.seconds, true));
    }
    AddRunIcon(run.source);
    controls.AddText(DateText(run.source.recorded), 13).SetColor(0.6f, 0.6f, 0.6f, 1.0f);
    controls.AddSpace(0);
    if (!run.open) AddRunState(run.source.id);
    AddHistoryIcon(run.open ? "host:pm-chev.png" : "host:pm-chev-right.png", run.open ? "Hide this run's files" : "Show this run's files",
                   run.starts ? kDoToggleBest : kDoToggleRun, run.source.id);
    historyButtons[historyButtons.length() - 1].button.SetBackground(0, 0, 0, 0);     // (no box: those are the arrows that turn pages)
    controls.NewRow();
    if (run.open) AddRunRows(run.source, run.reencodes);
    controls.EndBox();
}

string DailyText(const string &in day)
{
    return "Daily " + day;
}

// About "Find map", which stands in place of "Play again" on a run from before maps were kept, until its map is found.
string FindHint(const string &in search)
{
    if (search == "searching") return "Looking for this map on the workshop...";
    if (search == "none") return "No map with this name was found on the workshop. Click to look again, or enter the map once.";
    if (search == "several") return "Several maps have this name. Enter the right one once.";
    if (search == "failed") return "Steam didn't answer. Click to look again.";
    return "This run is from before its map was kept with it. Click to look for the map on the workshop.";
}

string ImproveHint(const string &in daily, bool running)
{
    if (running) return "Start today's Daily";
    return daily != "" ? "This Daily is over. Starts its map as usual." : "Start this map";
}

void AddMapCard(MapCard@ map)
{
    Source@ best = map.shown[0].source;
    HistoryPicture picture;
    picture.card = controls.StartCard();
    picture.id = best.id;
    historyPictures.insertLast(picture);
    controls.SetCardPicture(picture.card, Recording::HistoryPreview(best.id), kHistoryPreviewWidth, kHistoryPreviewHeight);
    if (mapFound != 0 && map.runs.find(mapFound) >= 0) controls.SetCardFrame(picture.card, 0, 0, 0.434f, 0.839f, 0.0f, 1.0f);
    const string daily = Recording::HistoryDaily(best.id);
    if (daily != "") controls.AddImage("host:achievement-daily.png", kHistoryIcon, kHistoryIcon);
    const string title = Shortened(best.map, daily == "" ? kCardTitle : kDailyCardTitle);
    UI::Text@ name = controls.AddText(title, 17);
    if (title != best.map) name.SetTooltip(best.map);
    if (daily != "") controls.AddText(DailyText(daily), 13).SetColor(0.6f, 0.6f, 0.6f, 1.0f);
    controls.AddSpace(0);
    MapSpot spot;
    @spot.text = controls.AddText("", 15);
    spot.text.SetTooltip(daily == "" ? "Your place on the leaderboard" : "Your place on this Daily's leaderboard");
    spot.run = best.id;
    const bool known = Recording::CanPlayMap(best.id), running = daily != "" && Recording::DailyOn(best.id);
    spot.label = daily != "" && !running ? "Final ranking: " : "Current ranking: ";
    ShowSpot(spot);
    mapSpots.insertLast(spot);
    const string search = known ? "" : Recording::FindMap(best.id);
    AddHistoryButton(known ? "Play again" : search == "searching" ? "Finding..." : "Find map", known ? kDoImprove : kDoFindMap, best.id);
    UI::Button@ improve = historyButtons[historyButtons.length() - 1].button;
    improve.enabled = search != "searching";
    improve.SetTooltip(known ? ImproveHint(daily, running) : FindHint(search));
    if (mapFailed != 0 && map.runs.find(mapFailed) >= 0)
    {
        improve.SetTextColor(kErrorR, kErrorG, kErrorB, 1);
        improve.SetBackground(0.0644f, 0.0222f, 0.0291f, 1);
        improve.SetTooltip(mapProblem);
    }
    controls.NewRow();
    AddCardRun(map.shown[0], false);
    const uint others = map.runs.length() - 1;
    if (others > kMapRuns)
    {
        // (above the runs, so that it stays where it is when they change)
        const uint last = map.first + kMapRuns - 1 < others ? map.first + kMapRuns - 1 : others;
        controls.AddText("Other runs", 13).SetColor(0.6f, 0.6f, 0.6f, 1.0f);
        controls.AddSpace(0);
        AddHistoryIcon("host:pm-chev-left.png", "Newer runs", kDoNewerRuns, best.id, map.first > 1);
        UI::Text@ which = controls.AddText("" + map.first + " to " + last + " of " + others, 13);
        which.SetWidth(110);
        which.SetAlign(1);
        AddHistoryIcon("host:pm-chev-right.png", "Older runs", kDoOlderRuns, best.id, last < others);
        controls.NewRow();
    }
    for (uint i = 1; i < map.shown.length(); i++) AddCardRun(map.shown[i], i % 2 == 1);
    controls.EndCard();
}

void ToggleRun(uint run)
{
    runOpened = runOpened == run ? 0 : run;
}

void ToggleBest(uint run)
{
    const int at = runsClosed.find(run);
    if (at >= 0) runsClosed.removeAt(at);
    else runsClosed.insertLast(run);
}

// The chevrons over a card's other runs.
void TurnRuns(uint run, bool older)
{
    MapCard map;
    map.Read(run);
    MapView@ view = ViewOf(map.runs);
    if (view is null)
    {
        MapView made;
        made.run = run;
        mapViews.insertLast(made);
        @view = made;
    }
    if (older && map.first + kMapRuns < map.runs.length()) view.first = map.first + kMapRuns;
    else if (!older && map.first > kMapRuns) view.first = map.first - kMapRuns;
}

void BuildHistory()
{
    const uint version = Recording::HistoryVersion();
    historyVersion = 0;             // until it is all there: a build cut short by the time limit is done again
    sinceProgress = 0;
    historyButtons.resize(0);
    historyProgress.resize(0);
    historyPictures.resize(0);
    mapSpots.resize(0);
    @clipBox = null;
    controls.ClearView(historyView);
    array<uint>@ maps = Recording::HistoryMaps();
    FindPages(maps, version);
    if (historyPage >= pageStarts.length()) historyPage = pageStarts.length() - 1;
    const uint end = historyPage + 1 < pageStarts.length() ? pageStarts[historyPage + 1] : maps.length();
    AddSearch();
    cardsFold = controls.StartFold();
    if (historyError.length() > 0) AddProblem(historyError);
    for (uint i = pageStarts[historyPage]; i < end; i++)
    {
        MapCard map;
        map.Read(maps[i]);
        if (map.shown.length() > 0) AddMapCard(map);
    }
    if (maps.length() == 0)
    {
        controls.AddText("Nothing recorded yet. Every map with a saved run is listed here.", 15);
        controls.NewRow();
    }
    controls.EndFold();
    if (historyBottom >= 0) bottomRows.removeAt(historyBottom);      // (cleared with the rest of the view)
    historyBottom = int(bottomRows.length());
    bottomRows.insertLast(BottomRow());
    ColorTab(bottomRows[historyBottom].history, true);
    AddSlideshows();
    historyVersion = version;
}

// "Play again": into the map, and the menu out of the way as soon as the game opens it. One that has to be downloaded first takes a
// while. When it can't be opened the button turns red, and the log says why.
void Improve(uint run)
{
    string problem;
    mapAsked = run;
    mapFailed = 0;
    mapStarting = Recording::PlayMap(run, problem);
    if (!mapStarting) FailImprove(problem);
    // (the player is on it already: what is said there is about an earlier one)
    else if (Tracks::OpenState().findFirst("error") == 0) EndImprove();
}

void FailImprove(const string &in problem)
{
    mapStarting = false;
    mapFailed = mapAsked;
    mapProblem = problem;
    mapFailedAt = PlaceNow();
    Source source;
    Log::Error("Play again: " + (source.Read(mapAsked) ? source.map + ": " : "") + problem);
}

void EndImprove()
{
    mapStarting = false;
    CollapseMenu();
}

// The map the player is on, nothing in the game's menus.
string PlaceNow()
{
    return Race::OnTrack() ? Race::TrackKey() : "";
}

// Every frame, whatever the menu shows: a download can take a while.
void FollowImprove()
{
    if (mapFailed != 0 && PlaceNow() != mapFailedAt)
    {
        mapFailed = 0;
        if (shownView == historyView) BuildHistory();
    }
    if (!mapStarting) return;
    const string now = Tracks::OpenState();
    if (now == "downloading") return;
    if (now.findFirst("error: ") != 0)
    {
        EndImprove();
        return;
    }
    FailImprove("Could not be opened: " + now.substr(7));
    if (shownView == historyView) BuildHistory();
}

// The bar at the top of the page: the search and the pages. Everything in it has a width of its own that together make the page's
// (kHistoryWidth), so nothing moves from page to page. Under it the maps found, which are there instead of the cards while something
// is typed.
void AddSearch()
{
    controls.AddImage("host:pm-search.png", 20, 20);
    @searchBox = controls.AddTextInput(kHistoryWidth - 20 - 2 * kHistoryTrash - 2 * kNavWidth - 2 * kRowGap - 3 * kGap, "Search by map name", 15);
    searchBox.clearButton = true;
    AddHistoryIcon("host:pm-chev-left.png", "Previous page (newer)", kDoNewer, 0, historyPage > 0);
    @pageBox = controls.AddTextInput(kNavWidth, "", 15);
    pageBox.SetGapBefore(kGap);
    pageBox.clearOnSubmit = false;
    pageBox.value = "" + (historyPage + 1);
    pageTyping = false;
    UI::Text@ of = controls.AddText("of " + pageStarts.length(), 14);
    of.SetGapBefore(kGap);
    of.SetWidth(kNavWidth);
    AddHistoryIcon("host:pm-chev-right.png", "Next page (older)", kDoOlder, 0, historyPage + 1 < pageStarts.length());
    historyButtons[historyButtons.length() - 1].button.SetGapBefore(kGap);
    controls.NewRow();
    searchResults.resize(0);
    for (uint i = 0; i < kSearchResults; i++)
    {
        SearchResult result;
        result.fold = controls.StartFold(false);
        @result.button = controls.AddButton("");
        result.button.size = 13;
        controls.EndFold();
        searchResults.insertLast(result);
    }
    searchNoteFold = controls.StartFold(false);
    @searchNote = controls.AddText("", 13);
    searchNote.SetColor(0.6f, 0.6f, 0.6f, 1.0f);
    controls.EndFold();
    searchShown = "";
}

// The page typed in the box, once Enter is pressed or the box is left: from 1, the nearest there is. The one shown for anything else.
uint PageTyped(const string &in text, uint pages, uint now)
{
    const int page = int(parseInt(text));
    if (page < 1) return now;
    return uint(page) > pages ? pages - 1 : uint(page) - 1;
}

bool TurnToTyped()
{
    if (pageBox is null) return false;
    const bool left = pageTyping && !pageBox.focused, entered = pageBox.Submitted();
    pageTyping = pageBox.focused;
    if (!left && !entered) return false;
    const uint page = PageTyped(entered ? pageBox.text : pageBox.typed, pageStarts.length(), historyPage);
    const bool turned = page != historyPage;
    historyPage = page;
    if (!turned) pageBox.value = "" + (page + 1);
    return turned;
}

string SearchNote(uint found)
{
    if (found == 0) return "No map with a recording has that in its name.";
    return found > kSearchResults ? "And " + (found - kSearchResults) + " more: type more of the name." : "";
}

// Whether the maps found are shown instead of the cards.
bool Searching()
{
    return searchBox !is null && searchBox.typed != "";
}

void UpdateSearch()
{
    if (searchBox is null) return;
    if (searchBox.Submitted())          // Enter: the first one. It has emptied the box.
    {
        array<uint>@ found = Recording::HistoryMaps(searchBox.text);
        if (found.length() > 0)
        {
            GoToMap(found[0]);
            return;
        }
    }
    const string search = searchBox.typed;
    const string wanted = search == "" ? "" : search + "\n" + Recording::HistoryVersion();
    if (wanted != searchShown)
    {
        searchShown = wanted;
        searchFound.resize(0);
        if (search != "") searchFound = Recording::HistoryMaps(search);
        for (uint i = 0; i < searchResults.length(); i++)
        {
            const bool there = i < searchFound.length();
            controls.SetFoldOpen(searchResults[i].fold, there);
            Source source;
            if (!there || !source.Read(searchFound[i])) continue;
            const uint runs = Recording::HistoryRuns(searchFound[i]).length();
            const string daily = Recording::HistoryDaily(searchFound[i]);
            searchResults[i].button.label = Shortened(source.map, kHistoryTitleLength) + (daily == "" ? "" : ", " + DailyText(daily)) + "  (" + runs + (runs == 1 ? " run)" : " runs)");
        }
        const string note = search == "" ? "" : SearchNote(searchFound.length());
        searchNote.text = note;
        controls.SetFoldOpen(searchNoteFold, note != "");
        controls.SetFoldOpen(cardsFold, search == "");
    }
    int go = -1;
    for (uint i = 0; i < searchResults.length() && i < searchFound.length(); i++)
        if (searchResults[i].button.Clicked()) go = int(i);
    if (go >= 0) GoToMap(searchFound[go]);
}

// Shows the page with the card of the map of this run.
void GoToMap(uint run)
{
    array<uint>@ maps = Recording::HistoryMaps();
    const array<uint>@ runs = Recording::HistoryRuns(run);
    for (uint i = 0; i < maps.length(); i++)
        if (runs.find(maps[i]) >= 0) historyPage = PageOf(i);
    mapFound = run;
    ShowHistory();
}
