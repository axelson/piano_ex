defmodule PianoPhx.DashboardLive do
  use PianoPhx, :live_view

  @topic Application.compile_env!(:piano_ctl, :song_topic)

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      Phoenix.PubSub.subscribe(PianoCtl.PubSub, @topic)
    end

    song = if connected?(socket), do: fetch_current_song(), else: nil

    {:ok,
     assign(socket,
       song: song,
       modal_open: false,
       stations: [],
       filter: "",
       active_tab: :by_tag
     )}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="flex flex-col items-center gap-6" phx-window-keydown="keydown">
      <div class="w-[300px] h-[300px] shrink-0">
        <img
          :if={@song && @song.cover_art_url}
          src={@song.cover_art_url}
          class="w-full h-full object-cover rounded-lg shadow-lg"
        />
        <div
          :if={!@song || !@song.cover_art_url}
          class="w-full h-full bg-base-300 rounded-lg flex items-center justify-center"
        >
          <span class="text-base-content/50 text-6xl">&#9834;</span>
        </div>
      </div>

      <div class="text-center space-y-1 min-h-[6.5rem]">
        <h2 :if={@song} class="text-2xl font-bold">{@song.title}</h2>
        <p :if={@song} class="text-lg text-base-content/70">{@song.artist}</p>
        <p :if={@song} class="text-sm text-base-content/50">{@song.album}</p>
        <p :if={!@song} class="text-base-content/50">No song playing</p>
      </div>

      <div class="flex items-center gap-4">
        <button phx-click="stop" class="btn btn-circle btn-lg" aria-label="Stop">
          <.icon name="hero-stop-solid" class="size-6" />
        </button>
        <button phx-click="play" class="btn btn-circle btn-xl btn-primary" aria-label="Play">
          <.icon name="hero-play-solid" class="size-8" />
        </button>
        <button phx-click="next" class="btn btn-circle btn-lg" aria-label="Next">
          <.icon name="hero-forward-solid" class="size-6" />
        </button>
      </div>

      <button phx-click="open_station_modal" class="btn btn-outline btn-sm">
        <.icon name="hero-radio" class="size-4" /> Change Station
      </button>

      <.station_modal
        :if={@modal_open}
        stations={@stations}
        filter={@filter}
        active_tab={@active_tab}
        current_station={current_station_name(@song)}
      />
    </div>

    <script :type={Phoenix.LiveView.ColocatedHook} name=".StationCollapseState">
      export default {
        mounted() {
          this.loadState();
          this.handleEvent("force_expand_all", () => this.forceExpandAll());
          this.handleEvent("restore_collapse_state", () => this.loadState());
          this.el.addEventListener("toggle-tag", (e) => this.toggle(e.detail.tag));
        },
        loadState() {
          const saved = localStorage.getItem("station_collapse_state");
          const state = saved ? JSON.parse(saved) : {};
          this.el.querySelectorAll("[data-tag-group]").forEach(group => {
            const tag = group.dataset.tagGroup;
            const content = group.querySelector("[data-tag-content]");
            const chevron = group.querySelector("[data-tag-chevron]");
            const count = group.querySelector("[data-tag-count]");
            const header = group.querySelector("[data-tag-header]");
            if (state[tag] === false) {
              content.classList.add("hidden");
              chevron.classList.add("-rotate-90");
              if (count) count.classList.remove("hidden");
              if (header) header.classList.add("text-base-content/40");
            } else {
              content.classList.remove("hidden");
              chevron.classList.remove("-rotate-90");
              if (count) count.classList.add("hidden");
              if (header) header.classList.remove("text-base-content/40");
            }
          });
        },
        forceExpandAll() {
          this.el.querySelectorAll("[data-tag-content]").forEach(el => el.classList.remove("hidden"));
          this.el.querySelectorAll("[data-tag-chevron]").forEach(el => el.classList.remove("-rotate-90"));
          this.el.querySelectorAll("[data-tag-count]").forEach(el => el.classList.add("hidden"));
          this.el.querySelectorAll("[data-tag-header]").forEach(el => el.classList.remove("text-base-content/40"));
        },
        toggle(tag) {
          const group = this.el.querySelector(`[data-tag-group="${tag}"]`);
          if (!group) return;
          const content = group.querySelector("[data-tag-content]");
          const chevron = group.querySelector("[data-tag-chevron]");
          const count = group.querySelector("[data-tag-count]");
          const header = group.querySelector("[data-tag-header]");
          const isHidden = content.classList.toggle("hidden");
          chevron.classList.toggle("-rotate-90", isHidden);
          if (count) count.classList.toggle("hidden", !isHidden);
          if (header) header.classList.toggle("text-base-content/40", isHidden);

          const saved = localStorage.getItem("station_collapse_state");
          const state = saved ? JSON.parse(saved) : {};
          state[tag] = !isHidden;
          localStorage.setItem("station_collapse_state", JSON.stringify(state));
        }
      }
    </script>
    """
  end

  defp station_modal(assigns) do
    station_names = MapSet.new(assigns.stations, fn {_num, name} -> name end)
    station_number_by_name = Map.new(assigns.stations, fn {num, name} -> {name, num} end)
    filter_lower = String.downcase(assigns.filter)

    {tag_groups, missing_stations} = build_tag_groups(station_names, filter_lower)
    uncategorized_all = build_uncategorized(station_names, "")
    uncategorized = build_uncategorized(station_names, filter_lower)

    missing_filtered =
      if filter_lower == "" do
        missing_stations
      else
        Enum.filter(missing_stations, fn name ->
          String.contains?(String.downcase(name), filter_lower)
        end)
      end

    az_list =
      build_az_list(assigns.stations, missing_stations, filter_lower, assigns.current_station)

    assigns =
      assigns
      |> assign(:tag_groups, tag_groups)
      |> assign(:uncategorized, uncategorized)
      |> assign(:missing_filtered, missing_filtered)
      |> assign(:missing_stations, missing_stations)
      |> assign(:has_uncategorized, uncategorized_all != [])
      |> assign(:az_list, az_list)
      |> assign(:station_number_by_name, station_number_by_name)

    ~H"""
    <div
      class="fixed inset-0 z-50 flex items-center justify-center bg-black/50"
      phx-window-keydown="close_station_modal"
      phx-key="Escape"
    >
      <div class="absolute inset-0" phx-click="close_station_modal"></div>
      <div class="bg-base-100 rounded-xl shadow-2xl w-full max-w-6xl max-h-[85vh] flex flex-col mx-4 relative z-10">
        <%!-- Header + Tabs --%>
        <div class="flex items-end px-5 pt-4 border-b border-base-content/20 relative" role="tablist">
          <h2 class="absolute left-1/2 -translate-x-1/2 top-4 text-lg font-bold">Choose Station</h2>
          <button
            phx-click="switch_tab"
            phx-value-tab="by_tag"
            role="tab"
            class={[
              "px-4 py-2 text-sm font-medium -mb-px rounded-t-lg cursor-pointer",
              if(@active_tab == :by_tag,
                do: "border border-base-content/20 border-b-base-100 bg-base-100",
                else: "text-base-content/50 hover:text-base-content"
              )
            ]}
          >
            By Tag
          </button>
          <button
            phx-click="switch_tab"
            phx-value-tab="az"
            role="tab"
            class={[
              "px-4 py-2 text-sm font-medium -mb-px rounded-t-lg cursor-pointer",
              if(@active_tab == :az,
                do: "border border-base-content/20 border-b-base-100 bg-base-100",
                else: "text-base-content/50 hover:text-base-content"
              )
            ]}
          >
            A&ndash;Z
          </button>
          <div class="flex-1"></div>
          <button phx-click="close_station_modal" class="btn btn-ghost btn-sm btn-circle mb-1">
            <.icon name="hero-x-mark" class="size-5" />
          </button>
        </div>

        <%!-- Filter --%>
        <div class="px-5 py-3">
          <input
            type="text"
            placeholder="Filter stations..."
            value={@filter}
            phx-keyup="filter_stations"
            phx-debounce="100"
            class="input input-bordered input-sm w-full focus:border-primary/50 focus:outline-none focus:ring-1 focus:ring-primary/20"
            autofocus
            id="station-filter-input"
          />
        </div>

        <%!-- Body --%>
        <div class="overflow-y-auto flex-1 px-5 pb-4">
          <div
            :if={@active_tab == :by_tag}
            id="tag-groups"
            phx-hook=".StationCollapseState"
            class="columns-2 gap-4"
          >
            <.tag_group
              :for={{tag, stations} <- @tag_groups}
              tag={tag}
              stations={stations}
              station_number_by_name={@station_number_by_name}
              current_station={@current_station}
              filter={@filter}
            />

            <.tag_group
              :if={@has_uncategorized}
              tag={:uncategorized}
              stations={@uncategorized}
              station_number_by_name={@station_number_by_name}
              current_station={@current_station}
              filter={@filter}
            />

            <div
              :if={@missing_stations != []}
              data-tag-group="missing"
              class="mb-2 break-inside-avoid"
            >
              <button
                type="button"
                class="flex items-center gap-2 w-full text-left py-1 font-semibold text-sm text-warning cursor-pointer transition-colors hover:text-primary"
                onclick="this.closest('[phx-hook]').dispatchEvent(new CustomEvent('toggle-tag', {detail: {tag: 'missing'}}))"
              >
                <span data-tag-chevron class="transition-transform">
                  <.icon name="hero-chevron-down" class="size-4" />
                </span>
                Missing
              </button>
              <div data-tag-content class="pl-6">
                <div
                  :if={@missing_filtered == [] && @filter != ""}
                  class="text-[11px] text-base-content/30 py-0.5 px-1"
                >
                  no matches
                </div>
                <div
                  :for={name <- @missing_filtered}
                  class="flex items-center gap-1 py-0.5 px-1 text-sm rounded opacity-50 bg-warning/10 cursor-not-allowed"
                >
                  {display_station_name(name)}
                </div>
              </div>
            </div>
          </div>

          <div :if={@active_tab == :az}>
            <div
              :for={entry <- @az_list}
              class={[
                "flex items-center gap-2 py-1.5 px-2 rounded",
                entry.current && "",
                entry.missing && "opacity-50 bg-warning/10 cursor-not-allowed",
                !entry.missing && "hover:bg-base-200 cursor-pointer"
              ]}
              phx-click={!entry.missing && "select_station"}
              phx-value-number={entry.number}
            >
              <span class="text-sm text-base-content/50 w-8 text-right font-mono shrink-0">
                <span :if={entry.number}>{entry.number}.</span>
              </span>
              <span class={["text-sm flex-1", entry.current && "font-semibold"]}>
                {display_station_name(entry.name)}
              </span>
              <.icon
                :if={entry.current}
                name="hero-speaker-wave-solid"
                class="size-3.5 text-primary shrink-0"
              />
              <span
                :for={tag <- entry.tags}
                class="badge badge-ghost badge-sm"
              >
                {PianoCtl.tag_display_name(tag)}
              </span>
            </div>
            <div
              :if={@az_list == [] && @filter != ""}
              class="text-sm text-base-content/40 py-4 text-center"
            >
              No matching stations
            </div>
            <div
              :if={@az_list == [] && @filter == ""}
              class="text-sm text-base-content/40 py-4 text-center"
            >
              No stations available yet
            </div>
          </div>
        </div>
      </div>
    </div>
    """
  end

  defp tag_group(assigns) do
    tag_key =
      if assigns.tag == :uncategorized, do: "uncategorized", else: Atom.to_string(assigns.tag)

    display =
      if assigns.tag == :uncategorized,
        do: "Uncategorized",
        else: PianoCtl.tag_display_name(assigns.tag)

    assigns =
      assigns
      |> assign(:tag_key, tag_key)
      |> assign(:display, display)

    ~H"""
    <div data-tag-group={@tag_key} class="mb-2 break-inside-avoid">
      <button
        type="button"
        data-tag-header
        class={[
          "flex items-center gap-2 w-full text-left py-1 font-semibold text-sm cursor-pointer transition-colors hover:text-primary",
          @tag == :uncategorized && "text-base-content/60"
        ]}
        onclick={"this.closest('[phx-hook]').dispatchEvent(new CustomEvent('toggle-tag', {detail: {tag: '#{@tag_key}'}}))"}
      >
        <span data-tag-chevron class="transition-transform">
          <.icon name="hero-chevron-down" class="size-4" />
        </span>
        {@display}
        <span data-tag-count class="text-base-content/40 font-normal text-xs ml-0.5 hidden">{length(
          @stations
        )}</span>
      </button>
      <div data-tag-content class="pl-6">
        <div class="grid grid-cols-2 gap-x-1">
          <div
            :for={name <- @stations}
            class={[
              "flex items-center gap-1 py-0.5 pr-1 text-sm rounded cursor-pointer transition-colors hover:text-primary truncate",
              name == @current_station && "font-semibold"
            ]}
            phx-click="select_station"
            phx-value-number={@station_number_by_name[name]}
            title={name}
          >
            <.icon
              :if={name == @current_station}
              name="hero-speaker-wave-solid"
              class="size-3 text-primary shrink-0"
            />
            {display_station_name(name)}
          </div>
        </div>
        <div
          :if={@stations == [] && @filter != ""}
          class="text-[11px] text-base-content/30 py-0.5 px-1"
        >
          no matches
        </div>
        <div
          :if={@stations == [] && @filter == ""}
          class="text-[11px] text-base-content/30 py-0.5 px-1"
        >
          No stations
        </div>
      </div>
    </div>
    """
  end

  defp build_tag_groups(station_names, filter_lower) do
    {groups, _all_tagged, all_missing} =
      Enum.reduce(PianoCtl.ordered_tags(), {[], MapSet.new(), []}, fn tag,
                                                                      {groups, tagged, missing} ->
        tag_stations = PianoCtl.stations_for_tag(tag)
        tagged = Enum.reduce(tag_stations, tagged, &MapSet.put(&2, &1))

        {present, absent} =
          Enum.split_with(tag_stations, fn name -> MapSet.member?(station_names, name) end)

        filtered =
          if filter_lower == "" do
            present
          else
            Enum.filter(present, fn name ->
              String.contains?(String.downcase(name), filter_lower)
            end)
          end

        {[{tag, filtered} | groups], tagged, absent ++ missing}
      end)

    {Enum.reverse(groups), Enum.uniq(Enum.sort(all_missing))}
  end

  defp build_uncategorized(station_names, filter_lower) do
    all_tagged =
      PianoCtl.ordered_tags()
      |> Enum.flat_map(&PianoCtl.stations_for_tag/1)
      |> MapSet.new()

    station_names
    |> Enum.reject(&MapSet.member?(all_tagged, &1))
    |> Enum.sort()
    |> then(fn names ->
      if filter_lower == "" do
        names
      else
        Enum.filter(names, fn name ->
          String.contains?(String.downcase(name), filter_lower)
        end)
      end
    end)
  end

  defp build_az_list(stations, missing_stations, filter_lower, current_station) do
    live_entries =
      Enum.map(stations, fn {num, name} ->
        %{
          number: num,
          name: name,
          tags: PianoCtl.tags_for_station(name),
          missing: false,
          current: name == current_station
        }
      end)

    missing_entries =
      Enum.map(missing_stations, fn name ->
        %{
          number: nil,
          name: name,
          tags: PianoCtl.tags_for_station(name),
          missing: true,
          current: false
        }
      end)

    (live_entries ++ missing_entries)
    |> Enum.sort_by(fn entry -> {entry.missing, entry.number || 0} end)
    |> then(fn entries ->
      if filter_lower == "" do
        entries
      else
        Enum.filter(entries, fn entry ->
          String.contains?(String.downcase(entry.name), filter_lower)
        end)
      end
    end)
  end

  defp current_station_name(%{station_name: name}) when is_binary(name), do: name
  defp current_station_name(_), do: nil

  defp display_station_name(name) when is_binary(name) do
    display = PianoCtl.station_display_name(name)
    if String.ends_with?(display, " Radio"), do: String.slice(display, 0..-7//1), else: display
  end

  @impl true
  def handle_event("keydown", %{"key" => "s"}, %{assigns: %{modal_open: false}} = socket) do
    handle_event("open_station_modal", %{}, socket)
  end

  def handle_event("keydown", _params, socket), do: {:noreply, socket}

  def handle_event("play", _params, socket) do
    PianoCtl.Server.cmd(:play)
    {:noreply, socket}
  end

  def handle_event("stop", _params, socket) do
    PianoCtl.Server.cmd(:stop)
    {:noreply, socket}
  end

  def handle_event("next", _params, socket) do
    PianoCtl.Server.cmd(:next)
    {:noreply, socket}
  end

  def handle_event("open_station_modal", _params, socket) do
    stations = PianoCtl.list_stations()

    {:noreply,
     assign(socket, modal_open: true, stations: stations, filter: "", active_tab: :by_tag)}
  end

  def handle_event("close_station_modal", _params, socket) do
    {:noreply, assign(socket, modal_open: false)}
  end

  def handle_event("switch_tab", %{"tab" => tab}, socket) do
    active_tab = if tab == "az", do: :az, else: :by_tag
    {:noreply, assign(socket, active_tab: active_tab)}
  end

  def handle_event("filter_stations", %{"value" => value}, socket) do
    socket = assign(socket, filter: value)

    socket =
      if value != "" do
        push_event(socket, "force_expand_all", %{})
      else
        push_event(socket, "restore_collapse_state", %{})
      end

    {:noreply, socket}
  end

  def handle_event("select_station", %{"number" => number}, socket) do
    PianoCtl.change_station(number)
    {:noreply, assign(socket, modal_open: false)}
  end

  @impl true
  def handle_info({:song_started, song}, socket) do
    {:noreply, assign(socket, song: song)}
  end

  defp fetch_current_song do
    case PianoCtl.get_current_song() do
      {:ok, song} -> song
      _ -> nil
    end
  end
end
