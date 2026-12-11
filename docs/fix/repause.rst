fix/repause
===========

.. dfhack-tool::
    :summary: Prevent the game from re-pausing right after unpausing.
    :tags: fort bugfix

Due to a bug in Dwarf Fortress, a flag on the fortress mode viewscreen that
tracks the "single-step" state is left uninitialized when a fort is loaded or
a new embark begins. If the leftover value happens to be nonzero, the game
will immediately re-pause itself the first time you unpause, as if you had
pressed the single-step key.

The bug only manifests when the "pause on load" option is enabled: without
it, the stray flag is silently consumed while the game is still loading.
Whether it triggers at all depends on memory reuse, so it can appear
inconsistent across runs and can be difficult to capture with debugging
tools.

`fix/repause` clears the flag when a fort finishes loading, eliminating the
spurious re-pause. It is enabled by default in `gui/control-panel` and only
affects new or newly-loaded forts; enabling it on an already loaded fort
clears the flag immediately.

Usage
-----

``enable fix/repause``
    Clear the flag on every fort load and clear it right now.

``disable fix/repause``
    Stop clearing the flag on fort load.

``fix/repause now``
    Clear the flag immediately without changing the enabled state.
