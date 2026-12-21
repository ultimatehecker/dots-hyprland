//@ pragma AppId hecker-shell
//@ pragma NativeTextRendering

import Quickshell
import "bar" as BarComponents
import "window" as Windows

ShellRoot {
    id: root

    Windows.WindowHost {
        id: windowHost
    }

    BarComponents.Bar {
        windowController: windowHost
    }
}
