// The Debug tab: what the recorder is doing, its current error, the last warning and error, the versions and the log.
UI::Text@ debugState;
UI::Text@ debugFolder;
UI::Text@ debugError;
string debugProblem;                // what its colour shows: Recording::Problem()'s
LastLine lastWarning, lastError;
UI::Text@ debugVersions;
UI::Button@ openLog;
UI::Dropdown@ logFilter;
UI::TextArea@ logArea;
uint shownLogLines = 0;
float sinceDebug = 0;
const uint kLogLinesShown = 300;
const uint kMostLogLinesShown = 3000;       // ... once the player went to an older one
const uint kLinesBefore = 100;              // log lines looked through for some to show above the one gone to
uint shownFrom = 0xffffffff;                // the oldest line that stays in the box, once the player went to one

// What each line of the log is, by its number: whose it is and how bad. Read once, as the log grows.
const uint8 kFromRecorder = 1, kFromReencoder = 2, kWarning = 4, kError = 8;
array<uint8> logKinds;
// What the dropdown can show: lines of any of these kinds.
const array<string> kFilterNames = {"Recorder", "Re-encoder", "Both", "All problems", "Everything"};
const array<uint8> kFilterKinds = {kFromRecorder, kFromReencoder, kFromRecorder | kFromReencoder, kWarning | kError, 0xff};
const int kBothFilter = 2, kEverythingFilter = 4;
const float kDebugValueWidth = 440;

// A name and the text it returns.
UI::Text@ AddStatus(const string &in name)
{
    controls.AddText(name, 14).SetWidth(kRowLabelWidth);
    UI::Text@ value = controls.AddText("", 13);
    value.SetWidth(kDebugValueWidth);
    value.SetWrap(true);
    controls.NewRow();
    return value;
}

void BuildDebugTab()
{
    controls.AddLine();         // under the tab buttons
    controls.NewRow();
    @debugState = AddStatus("Recorder");
    @debugFolder = AddStatus("Output folder");
    @debugError = AddStatus("Current error");
    lastWarning.Create("Last warning");
    lastError.Create("Last error");
    @debugVersions = AddStatus("Versions");
    debugVersions.text = "Plugin manager " + Host::Version() + ", PB Recorder " + Plugins::InstalledVersion("pb-recorder");
    controls.AddText("Log", 14).SetWidth(kRowLabelWidth);
    @logFilter = controls.AddDropdown(kControlWidth);
    logFilter.SetGapBefore(kRowGap);
    StyleDropdown(logFilter);
    for (uint i = 0; i < kFilterNames.length(); i++) logFilter.AddOption(kFilterNames[i]);
    logFilter.selected = 0;
    @openLog = controls.AddButton("Open host.log");
    openLog.size = 13;
    controls.NewRow();
    @logArea = controls.AddTextArea(kRowLabelWidth + kRowGap + kDebugValueWidth, 280, 11);
    controls.NewRow();
    bottomRows.insertLast(BottomRow());
}

string StateText(const string &in state)
{
    if (state == "off") return "Off";
    if (state == "starting") return "Starting";
    if (state == "armed") return "Enabled, waiting for the next attempt";
    if (state == "recording") return "Recording this attempt";
    if (state == "error") return "Stopped by an error";
    return state;
}

// The latest warning or error of the recorder or re-encoder: when and what. A click goes to it in the log.
class LastLine
{
    UI::Text@ text;
    int card = -1;
    int line = -1;                  // its number in the log, -1: none yet
    string said;

    void Create(const string &in name)
    {
        card = controls.StartCard(true);
        controls.SetCardStyle(card, 0, 0, 0, 0, 0, 0);
        @text = AddStatus(name);
        controls.EndCard();
        text.text = "None";
    }

    // `logged` is the whole line: "[12:58:21.960] [warn] [recorder] message".
    void Take(int number, const string &in logged)
    {
        line = number;
        const int message = MessageAt(logged);
        said = logged.substr(1, 8) + "  " + (message < 0 ? logged : logged.substr(message));
        if (int(said.length()) > kLongestProblem) said = said.substr(0, kLongestProblem) + "...";
    }

    void Show(bool error)
    {
        if (line < 0 || text.text == said) return;
        text.text = said;
        SetProblemColor(text, error ? "error" : "warning");
    }
}
const int kLongestProblem = 180;    // about four lines; the log has the rest

void SetProblemColor(UI::Text@ text, const string &in problem)
{
    if (problem == "error") text.SetColor(kErrorR, kErrorG, kErrorB, 1);
    else if (problem == "warning") text.SetColor(kWarningR, kWarningG, kWarningB, 1);
    else text.SetColor(1, 1, 1, 1);
}

// Where a log line's message begins, after "[time] [level] [source] "; -1 when it isn't one.
int MessageAt(const string &in line)
{
    const int level = line.findFirst("] [");
    const int source = level < 0 ? -1 : line.findFirst("] [", level + 3);
    const int end = source < 0 ? -1 : line.findFirst("] ", source + 3);
    return end < 0 ? -1 : end + 2;
}

uint8 KindOf(const string &in line)
{
    const int level = line.findFirst("] [");
    const int source = level < 0 ? -1 : line.findFirst("] [", level + 3);
    const int end = source < 0 ? -1 : line.findFirst("] ", source + 3);
    if (end < 0) return 0;
    const string how = line.substr(level + 3, source - level - 3), who = line.substr(source + 3, end - source - 3);
    uint8 kind = 0;
    if (who == "re-encoder") kind = kFromReencoder;
    else if (who == "recorder" || who == "recording" || who == "pb-recorder" || line.substr(end + 2, 10) == "recording:") kind = kFromRecorder;
    if (how == "warn") kind |= kWarning;
    else if (how == "error") kind |= kError;
    return kind;
}

// Takes in what was logged since the last time. While the tab is closed too: old lines are not kept for ever.
void ReadLog()
{
    const uint count = Log::LineCount();
    for (uint i = logKinds.length(); i < count; i++)
    {
        const string line = Log::Line(i);
        const uint8 kind = KindOf(line);
        logKinds.insertLast(kind);
        if ((kind & (kFromRecorder | kFromReencoder)) == 0) continue;
        if ((kind & kError) != 0) lastError.Take(int(i), line);
        else if ((kind & kWarning) != 0) lastWarning.Take(int(i), line);
    }
}

bool ShowsLine(uint8 kind, int filter)
{
    return filter == kEverythingFilter || (kind & kFilterKinds[filter]) != 0;
}

// Fills the box with the newest lines the dropdown asks for, warnings in yellow and errors in red, and goes to the line
// with the number `target` (-1: none).
void ShowLog(int target = -1)
{
    ReadLog();
    const uint count = logKinds.length();
    array<uint> numbers;
    array<string> lines;
    for (uint i = count; i > 0; i--)
    {
        if (lines.length() >= (i - 1 >= shownFrom ? kMostLogLinesShown : kLogLinesShown)) break;
        if (!ShowsLine(logKinds[i - 1], logFilter.selected)) continue;
        const string line = Log::Line(i - 1);
        if (line == "") break;          // older lines are no longer kept
        numbers.insertLast(i - 1);
        lines.insertLast(line);
    }
    string text;
    for (uint n = lines.length(); n > 0; n--) text += lines[n - 1] + (n > 1 ? "\n" : "");
    logArea.text = text == "" ? "Nothing logged yet." : text;
    for (uint n = 0; n < lines.length(); n++)
    {
        const uint8 kind = logKinds[numbers[n]];
        const uint at = lines.length() - 1 - n;
        if ((kind & kError) != 0) logArea.SetLineColor(at, kErrorR, kErrorG, kErrorB);
        else if ((kind & kWarning) != 0) logArea.SetLineColor(at, kWarningR, kWarningG, kWarningB);
        if (target >= 0 && numbers[n] == uint(target)) logArea.ScrollToLine(at);
    }
    shownLogLines = count;
}

// Shows a line of the log in the box, whatever the dropdown was set to. One too old to be in memory is in the file.
void GoToLine(int number)
{
    if (number < 0) return;
    if (Log::Line(number) == "")
    {
        Log::OpenFile();
        return;
    }
    if (!ShowsLine(logKinds[number], logFilter.selected)) logFilter.selected = kBothFilter;
    shownFrom = uint(number) > kLinesBefore ? uint(number) - kLinesBefore : 0;
    ShowLog(number);
}

void ShowDebug()
{
    ShowTab(debugView);
    sinceDebug = 1;
}

void UpdateDebugTab(float dt)
{
    if (openLog.Clicked()) Log::OpenFile();
    const bool filtered = logFilter.Changed();
    if (filtered) shownFrom = 0xffffffff;
    if (controls.CardClicked(lastWarning.card)) GoToLine(lastWarning.line);
    if (controls.CardClicked(lastError.card)) GoToLine(lastError.line);
    sinceDebug += dt;
    if (sinceDebug < 0.5f && !filtered) return;
    sinceDebug = 0;
    debugState.text = StateText(Recording::State()) + (dirty ? " (settings change pending)" : "");
    debugFolder.text = folder;
    const string err = Recording::Error();
    debugError.text = err != "" ? err : "None";
    const string problem = err != "" ? Recording::Problem() : "";
    if (problem != debugProblem)
    {
        debugProblem = problem;
        SetProblemColor(debugError, problem);
    }
    if (filtered || Log::LineCount() != shownLogLines) ShowLog();
    lastWarning.Show(false);
    lastError.Show(true);
}
