//@ pragma UseQApplication

import Quickshell
import "root:/Widgets/MediaPlayer"

// Root of the Noctalia shell.
// Each widget is a self-contained module mounted here.
// Roadmap: [x] MediaPlayer  ·  [ ] TopBar  ·  [ ] QuickControls  ·  [ ] Calendar  ·  [ ] Cava
ShellRoot {
    MediaPlayer {}
}
