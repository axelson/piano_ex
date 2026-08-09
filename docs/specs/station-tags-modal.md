# Station Tags & Modal Redesign

## Implementation Notes

- Added `station_name` field to `PianoCtl.Models.Song` struct and its `from_event/1` function — needed to identify the currently playing station for highlighting. This was not in the original spec but required for the current-station highlight feature.
- Used Phoenix LiveView colocated hooks (`:type={Phoenix.LiveView.ColocatedHook}`) rather than a separate JS file — matches the project's existing hook pattern.
- Collapse toggle uses custom DOM events (`toggle-tag`) dispatched to the hook element, rather than direct hook method access — more robust than reaching into LiveView internals.
- Wraps chevron icons in `<span data-tag-chevron>` instead of putting the data attribute directly on `.icon` — the component doesn't accept arbitrary HTML attributes.

## Goal

Replace the inline station dropdown with a large modal that organizes stations by user-defined tags, with an alphabetical view and filtering.

## Approach

Add a `PianoCtl.StationTags` module that maps station names to tags. Redesign the station picker in `DashboardLive` as a centered modal with two tabs ("By Tag" / "A–Z"), a filter input, collapsible tag groups, and visual treatment for the currently playing station and missing stations.

Tags are developer-maintained — a hardcoded map inside the module, updated by editing code when Pandora stations change. Stations are matched by exact name string (names are stable; pianobar-assigned numbers shift when stations are added/removed).

## Changes

### piano_ctl

**`lib/piano_ctl/station_tags.ex`** (new) — Module exposing:

- `ordered_tags/0` → `[:favorite, :old, :emotional, :classical, :focus, :meditative, :sad, :mid, :foreign, :rock, :relaxing, :fun, :hard, :high_energy, :holiday, :niche]`
- `tags_for_station/1` → takes a station name string, returns list of tag atoms (e.g. `[:high_energy, :fun]`), or `[]` if the station isn't in the mapping
- `stations_for_tag/1` → takes a tag atom, returns an alphabetically sorted list of station name strings that have that tag
- `display_name/1` → takes a tag atom, returns the title-case display string (e.g. `:high_energy` → `"High Energy"`)

The private data is a `@station_tags` module attribute — a map of `%{"Station Name" => [:tag1, :tag2]}`. The initial mapping covers ~80 stations (provided during design). Stations tagged `to_be_categorized` in the design session are stored with an empty tag list `[]` — they appear under "Uncategorized" in the UI.

**`lib/piano_ctl.ex`** — Add delegations for the new public API:

```elixir
defdelegate ordered_tags, to: PianoCtl.StationTags
defdelegate tags_for_station(name), to: PianoCtl.StationTags
defdelegate stations_for_tag(tag), to: PianoCtl.StationTags
defdelegate tag_display_name(tag), to: PianoCtl.StationTags, as: :display_name
```

### piano_phx

**`lib/piano_phx/dashboard_live.ex`** — Replace the inline station dropdown (lines 57–70) and its event handlers (lines 91–103) with a modal-based station picker:

#### Socket assigns changes

Remove: `show_stations`, `stations` (simple list)

Add:
- `modal_open` (boolean) — whether the modal is showing
- `stations` — the raw `[{number, name}]` list from pianobar (fetched on modal open)
- `filter` (string) — current filter input text
- `active_tab` (`:by_tag` | `:az`) — which tab is selected

#### Modal structure

The modal is a `max-w-2xl` centered overlay with a semi-transparent backdrop. Layout:

- Row 1: "Choose station" title + close button (X)
- Row 2: Two tabs — "By Tag" (default) / "A–Z"
- Row 3: Filter text input (auto-focused on modal open)
- Body: scrollable station list (content depends on active tab)

Dismiss via: close button click, backdrop click, `phx-window-keydown` for Escape, or selecting a station.

#### "By Tag" tab

Iterate `PianoCtl.ordered_tags()`. For each tag, cross-reference `PianoCtl.stations_for_tag(tag)` with the runtime station list from pianobar:

- Stations present in both the tag mapping and pianobar's list → rendered as clickable buttons
- Stations in the tag mapping but NOT in pianobar's list → collected into a "Missing" group
- Stations in pianobar's list but NOT in any tag mapping → collected into an "Uncategorized" group

Each tag group is a collapsible section (chevron toggle). State is persisted to `localStorage` via a `phx-hook`. All groups start expanded. While the filter input has text, all groups auto-expand; when cleared, saved collapse state is restored.

When filtering hides all stations in a tag group, show a "no matches" message in that group (don't hide the group).

"Uncategorized" appears after all named tags (only if non-empty). "Missing" appears last (only if non-empty), styled with a light yellow background as a warning, stations disabled/non-clickable.

The currently playing station gets a subtle background tint (`bg-primary/10`) and a small "now playing" indicator icon, in whichever group(s) it appears.

#### "A–Z" tab

Flat alphabetical list of all stations. Each row shows:

- The pianobar-assigned station number (e.g. `0.`, `14.`, `38.`)
- The station name
- Small muted tag badge pills (daisyUI `badge badge-ghost badge-sm`) for each tag the station has

Missing stations (in tag mapping but not in pianobar) appear with the same yellow/muted/disabled treatment as in the tag view.

The currently playing station gets the same highlight treatment.

Filter applies to station names in this view the same way.

#### Event handlers

- `"open_station_modal"` — fetch stations via `PianoCtl.list_stations()`, set `modal_open: true`, `filter: ""`, `active_tab: :by_tag`
- `"close_station_modal"` — set `modal_open: false`
- `"switch_tab"` — toggle `active_tab` between `:by_tag` and `:az`
- `"filter_stations"` — update `filter` assign from input value
- `"select_station"` — call `PianoCtl.change_station(number)`, close modal

#### JS hook: `StationCollapseState`

A LiveView JS hook that:
- On mount, reads collapse state from `localStorage` (key: `"station_collapse_state"`) and applies it to the DOM
- On toggle, updates `localStorage` with the new state
- Exposes a way for the LiveView to signal "force expand all" (during filtering) and "restore saved" (when filter cleared)
