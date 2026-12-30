// Watching a run from the History tab: the button before each file, and what is said under a run whose video was too much for the
// computer. The window itself is the plugin manager's (Recording::Play).
const int kDoPlay = 40;                 // (a HistoryButton's action)

// The button that plays `file`, a source or re-encode, or its place kept free when there is nothing to play.
void AddPlayButton(uint file, bool enabled)
{
    if (file != 0 && enabled) AddHistoryIcon("watch", "Watch", kDoPlay, file);
    else controls.AddSpace(kHistoryTrash);
}

void PlayFile(uint file)
{
    Recording::Play(file, historyError);
}

string PlaybackHint(const string &in problem)
{
    if (problem == "stutter") return "Playback of this run wasn't smooth while you played. A re-encode at a lower resolution would help.";
    if (problem == "slow") return "The game ran a little slower while this run was playing. A re-encode at a lower resolution would help.";
    return "";
}

// Under a run's files, after a run it was watched in.
void AddPlaybackHint(uint source)
{
    const string hint = PlaybackHint(Recording::PlaybackProblem(source));
    if (hint == "") return;
    UI::Text@ text = controls.AddText(hint, 13);
    text.SetWidth(kHistoryTextWidth);
    text.SetWrap(true);
    text.SetColor(0.6f, 0.6f, 0.6f, 1.0f);
    controls.NewRow();
}
uint PlaybackHintRows(uint source)
{
    return Recording::PlaybackProblem(source) == "" ? 0 : 2;
}
