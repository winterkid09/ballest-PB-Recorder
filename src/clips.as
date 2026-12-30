// The clip keybinding: pressed during a run, that run's recording is kept however the run ends, whatever the settings above and
// under it say. The host does the keeping (Recording::RequestClip).
UI::Button@ clipButton;
UI::Button@ clipClear;
Input::Key clipKey = Input::None;
bool clipListening = false;         // the next key pressed becomes the clip keybinding

const string kClipTip = "Press this key or controller button during a run to keep its recording. Until you reset or cross the goal, nothing "
                        "discards that run: not the Output criteria, nor anything under \"Discard the recording early when\". Its source is "
                        "never deleted automatically.\nPick a key the game doesn't use: the game sees it too.";
const float kClipClearWidth = 28;

void BuildClipRow()
{
    clipKey = Input::Key(LoadInt("clip_key", 0));
    RowStart("Clip keybinding", kClipTip);
    @clipButton = controls.AddButton(ClipKeyText());
    clipButton.size = 14;
    clipButton.SetSize(kControlWidth, kClipClearWidth);
    @clipClear = controls.AddButton("x");
    clipClear.SetSize(kClipClearWidth, kClipClearWidth);
    clipClear.SetGapBefore(kGap);
    clipClear.SetTooltip("No clip keybinding");
    clipClear.visible = clipKey != Input::None;
    controls.NewRow();
}

string ClipKeyText()
{
    return clipListening ? "Press a key..." : clipKey == Input::None ? "Not set" : Input::Name(clipKey);
}

void ShowClipKey()
{
    clipButton.label = ClipKeyText();
    clipClear.visible = clipKey != Input::None;
}

void SetClipKey(Input::Key key)
{
    clipKey = key;
    clipListening = false;
    Storage::Set("clip_key", "" + int(key));
    ShowClipKey();
}

void StopListening()
{
    if (!clipListening) return;
    clipListening = false;
    ShowClipKey();
}

// Escape and a click leave the key as it was.
bool CanBeClipKey(Input::Key key)
{
    return key != Input::None && key != Input::Escape && key != Input::MouseLeft;
}

void UpdateClipRow()
{
    if (clipListening)
    {
        const Input::Key key = Input::AnyPressed();
        if (CanBeClipKey(key)) SetClipKey(key);
        else if (key != Input::None) StopListening();
    }
    else if (clipButton.Clicked())
    {
        clipListening = true;
        ShowClipKey();
    }
    if (clipClear.Clicked()) SetClipKey(Input::None);
}

// Every frame, menu or not. The status says "saving clip" from then on.
void PollClipKey()
{
    if (clipListening || clipKey == Input::None || !Input::Pressed(clipKey) || !Race::OnTrack()) return;
    if (!Recording::RequestClip()) Log::Warn("No clip: the current run is not being recorded");
}
