// The History tab's cards: one for each map with recordings, the one raced last first. The run with the best time is open, with
// its source and re-encodes; the others are one row each, which a click opens. history-tab.as makes the rows of an open run.
const uint kMapRuns = 3;                // the runs shown under the best one before "more" is clicked
const uint kSearchResults = 12;
const float kSearchWidth = 420;
const int kDoToggleRun = 20, kDoMoreRuns = 21, kDoNewerRuns = 22, kDoFewerRuns = 23, kDoImprove = 24, kDoLock = 25, kDoSearch = 26;

// What the player did to a map's card, until the game closes. `run` is any run on the map.
class MapView
{
    uint run = 0;
    bool all = false;                   // as many runs as fit, not only kMapRuns
    array<uint> starts = {1};           // where each page of the runs under the best one up to this one starts
}
class MapSpot
{
    UI::Text@ text;
    uint run;
}
array<MapView@> mapViews;
array<uint> runsToggled;                // opened, or closed for the best run
array<MapSpot@> mapSpots;               // the places on the leaderboard on the page
uint mapFound = 0;                      // a run on the map the search jumped to: its card has a frame
bool mapStarting = false;               // the last "Improve" isn't in its map yet

UI::TextInput@ searchBox;
UI::Button@ searchBack;
UI::Text@ searchNote;
array<UI::Button@> searchButtons;
array<uint> searchFound;                // the map (one of its runs) behind each button
string searchShown = "\x01";            // what was last looked for

// A run on a map's card.
class CardRun
{
    Source source;
    array<uint>@ reencodes;
    bool open = false;
    uint rows = 1;
}

// A map's card as it is to be shown.
class MapCard
{
    array<uint>@ runs;                  // all on the map, the best first and then newest first
    array<CardRun@> shown;
    MapView@ view;                      // null: as it always starts
    uint next = 1;                      // the first run after those shown
    uint rows = 0;

    void Add(uint run, bool best)
    {
        CardRun entry;
        if (!entry.source.Read(run)) return;
        entry.open = best != (runsToggled.find(run) >= 0);
        if (entry.open)
        {
            @entry.reencodes = Recording::HistoryReencodes(run);
            entry.rows += HistoryRows(entry.source, entry.reencodes);
        }
        rows += entry.rows;
        shown.insertLast(entry);
    }

    void Read(uint map)
    {
        @runs = Recording::HistoryRuns(map);
        rows = 1;
        if (runs.length() == 0) return;
        @view = ViewOf(runs);
        Add(runs[0], true);
        uint most = kMapRuns;
        if (view !is null)
        {
            while (view.starts.length() > 1 && view.starts[view.starts.length() - 1] >= runs.length()) view.starts.removeLast();
            next = view.starts[view.starts.length() - 1];
            if (view.all) most = runs.length();
        }
        for (uint i = 0; i < most && next < runs.length() && (i == 0 || rows + 1 < kHistoryRows); i++) Add(runs[next++], false);
        if (HasMore() || HasNewer() || view !is null && view.all) rows++;
        if (rows < 3) rows = 3;         // its picture
    }

    bool HasMore()
    {
        return next < runs.length();
    }

    bool HasNewer()
    {
        return view !is null && view.starts.length() > 1;
    }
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
    const string now = SpotText(rank, players);
    if (now != spot.text.text) spot.text.text = now;
}

// (only a clip can be of a run that never finished)
string RunTimeText(Source@ source)
{
    return source.seconds <= 0 && Recording::HistoryClip(source.id) ? "Unfinished" : RunTime(source.seconds);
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

// A run: the arrow that opens or closes it, its time, the icon of what it achieved and when it was. Its files follow when open.
void AddCardRun(CardRun@ run)
{
    AddHistoryIcon(run.open ? "up" : "down", run.open ? "Hide this run's files" : "Show this run's files", kDoToggleRun, run.source.id);
    UI::Text@ time = controls.AddText(RunTimeText(run.source), 15);
    if (HasMoreDigits(run.source.seconds)) time.SetTooltip(Recording::TimeText(run.source.seconds, true));
    AddRunIcon(run.source);
    controls.AddText(DateText(run.source.recorded), 13).SetColor(0.6f, 0.6f, 0.6f, 1.0f);
    controls.AddSpace(0);
    if (!run.open) AddRunState(run.source.id);
    controls.NewRow();
    if (run.open) AddRunRows(run.source, run.reencodes);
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
    controls.AddText(Shortened(best.map, kHistoryTitleLength), 17);
    controls.AddSpace(0);
    MapSpot spot;
    @spot.text = controls.AddText("", 15);
    spot.text.SetTooltip("Your place on the leaderboard");
    spot.run = best.id;
    ShowSpot(spot);
    mapSpots.insertLast(spot);
    const bool known = Recording::CanPlayMap(best.id);
    AddHistoryButton("Improve", kDoImprove, best.id);
    UI::Button@ improve = historyButtons[historyButtons.length() - 1].button;
    improve.enabled = known;
    improve.SetTooltip(known ? "Start this map" : "It isn't known yet which map this is. Enter it once.");
    controls.NewRow();
    for (uint i = 0; i < map.shown.length(); i++) AddCardRun(map.shown[i]);
    const bool all = map.view !is null && map.view.all;
    if (map.HasMore() || map.HasNewer() || all)
    {
        if (map.HasNewer()) AddHistoryButton("Newer runs", kDoNewerRuns, best.id);
        const uint left = map.runs.length() - map.next;
        if (left > 0) AddHistoryButton(all ? "Older runs" : "" + left + " more " + (left == 1 ? "run" : "runs"), kDoMoreRuns, best.id);
        if (all) AddHistoryButton("Show fewer", kDoFewerRuns, best.id);
        controls.NewRow();
    }
    controls.EndCard();
}

// The first card of the page before the one that starts at `start`: as many as fit.
uint PageBefore(const array<uint>@ maps, uint start)
{
    uint rows = 0;
    while (start > 0)
    {
        MapCard map;
        map.Read(maps[start - 1]);
        rows += map.rows;
        if (rows > kHistoryRows && rows > map.rows) break;
        start--;
    }
    return start;
}

void ToggleRun(uint run)
{
    const int at = runsToggled.find(run);
    if (at >= 0) runsToggled.removeAt(at);
    else runsToggled.insertLast(run);
}

// The buttons under a card's runs.
void TurnRuns(uint run, int action)
{
    MapCard map;
    map.Read(run);
    if (map.view is null)
    {
        MapView view;
        view.run = run;
        mapViews.insertLast(view);
        @map.view = view;
    }
    if (action == kDoFewerRuns)
    {
        map.view.all = false;
        map.view.starts = array<uint> = {1};
    }
    else if (action == kDoNewerRuns)
    {
        if (map.view.starts.length() > 1) map.view.starts.removeLast();
    }
    else if (!map.view.all) map.view.all = true;
    else map.view.starts.insertLast(map.next);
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
    controls.ClearView(historyView);
    array<uint>@ maps = Recording::HistoryMaps();
    if (historyBack) historyStart = PageBefore(maps, historyStart < maps.length() ? historyStart : maps.length());
    historyBack = false;
    if (historyStart >= maps.length()) historyStart = PageBefore(maps, maps.length());
    historyNext = historyStart;
    uint rows = 0;
    if (maps.length() > 0)
    {
        controls.AddText("" + maps.length() + (maps.length() == 1 ? " map" : " maps"), 15);
        controls.AddSpace(0);
        AddHistoryIcon("search", "Search your maps", kDoSearch, 0);
        controls.NewRow();
    }
    if (historyError.length() > 0) AddProblem(historyError);
    if (mapStarting)
    {
        controls.AddText("Downloading the map...", 13).SetColor(kWarningR, kWarningG, kWarningB, 1);
        controls.NewRow();
    }
    while (historyNext < maps.length())
    {
        MapCard map;
        map.Read(maps[historyNext]);
        rows += map.rows;
        if (rows > kHistoryRows && historyNext > historyStart) break;
        if (map.shown.length() > 0) AddMapCard(map);
        historyNext++;
    }
    if (maps.length() == 0)
    {
        controls.AddText("Nothing recorded yet. Every map with a saved run is listed here.", 15);
        controls.NewRow();
    }
    if (historyStart > 0 || historyNext < maps.length())
    {
        if (historyStart > 0) AddHistoryButton("Newer", kDoNewer, 0);
        controls.AddSpace(0);
        controls.AddText("" + (historyStart + 1) + " to " + historyNext + " of " + maps.length(), 13);
        controls.AddSpace(0);
        if (historyNext < maps.length()) AddHistoryButton("Older", kDoOlder, 0);
        controls.NewRow();
    }
    if (historyBottom >= 0) bottomRows.removeAt(historyBottom);      // (cleared with the rest of the view)
    historyBottom = int(bottomRows.length());
    bottomRows.insertLast(BottomRow());
    ColorTab(bottomRows[historyBottom].history, true);
    AddSlideshows();
    historyVersion = version;
}

// "Improve": into the map, and the menu out of the way as soon as the game opens it. One that has to be downloaded first says so.
void Improve(uint run)
{
    mapStarting = Recording::PlayMap(run, historyError);
    // (the player is on it already: what is said there is about an earlier one)
    if (mapStarting && Tracks::OpenState().findFirst("error") == 0) EndImprove();
}

void EndImprove()
{
    mapStarting = false;
    CollapseMenu();
}

// Every frame, whatever the menu shows: a download can take a while.
void FollowImprove()
{
    if (!mapStarting) return;
    const string now = Tracks::OpenState();
    if (now == "downloading") return;
    if (now.findFirst("error: ") != 0)
    {
        EndImprove();
        return;
    }
    mapStarting = false;
    historyError = "The map could not be opened: " + now.substr(7);
    if (shownView == historyView) BuildHistory();
}

void BuildSearch()
{
    RowStart("Search your maps", "Every map in the history. Click one to go to its card.");
    @searchBox = controls.AddTextInput(kSearchWidth, "a map's name", 15);
    searchBox.clearButton = true;
    controls.NewRow();
    for (uint i = 0; i < kSearchResults; i++)
    {
        UI::Button@ button = controls.AddButton("");
        button.size = 13;
        searchButtons.insertLast(button);
        controls.NewRow();
    }
    @searchNote = controls.AddText("", 13);
    searchNote.SetColor(0.6f, 0.6f, 0.6f, 1.0f);
    controls.NewRow();
    controls.AddSpace(0);
    @searchBack = controls.AddButton("Back");
    controls.AddSpace(0);
}

void OpenSearch()
{
    searchBox.value = "";
    searchShown = "\x01";
    ShowTab(searchView);
    searchBox.Focus();
}

string SearchNote(uint found, const string &in search)
{
    if (found == 0) return search == "" ? "Nothing recorded yet." : "No map with a recording has that in its name.";
    return found > kSearchResults ? "And " + (found - kSearchResults) + " more: type more of the name." : "";
}

void UpdateSearch()
{
    if (searchBack.Clicked())
    {
        ShowHistory();
        return;
    }
    const string search = searchBox.typed;
    const string wanted = search + "\n" + Recording::HistoryVersion();
    if (wanted != searchShown)
    {
        searchShown = wanted;
        searchFound = Recording::HistoryMaps(search);
        for (uint i = 0; i < searchButtons.length(); i++)
        {
            searchButtons[i].visible = i < searchFound.length();
            Source source;
            if (i >= searchFound.length() || !source.Read(searchFound[i])) continue;
            const uint runs = Recording::HistoryRuns(searchFound[i]).length();
            searchButtons[i].label = Shortened(source.map, kHistoryTitleLength) + "  (" + runs + (runs == 1 ? " run)" : " runs)");
        }
        searchNote.text = SearchNote(searchFound.length(), search);
    }
    int go = searchBox.Submitted() && searchFound.length() > 0 ? 0 : -1;        // Enter: the first
    for (uint i = 0; i < searchButtons.length() && i < searchFound.length(); i++)
        if (searchButtons[i].Clicked()) go = int(i);
    if (go >= 0) GoToMap(searchFound[go]);
}

// Shows the page that starts with the card of the map of this run.
void GoToMap(uint run)
{
    array<uint>@ maps = Recording::HistoryMaps();
    const array<uint>@ runs = Recording::HistoryRuns(run);
    for (uint i = 0; i < maps.length(); i++)
        if (runs.find(maps[i]) >= 0) historyStart = i;
    mapFound = run;
    ShowHistory();
}
