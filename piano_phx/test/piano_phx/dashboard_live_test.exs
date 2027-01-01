defmodule PianoPhx.DashboardLiveTest do
  use PianoPhx.ConnCase, async: false

  import Phoenix.LiveViewTest

  test "renders no song playing when disconnected", %{conn: conn} do
    {:ok, _view, html} = live(conn, ~p"/")
    assert html =~ "No song playing"
  end

  test "shows a song that starts while the page is open", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/")

    PianoCtl.Visualizer.show(%PianoCtl.Models.Song{
      title: "Little Bitty Pretty One",
      artist: "Thurston Harris",
      album: "Greatest Hits",
      station_name: "50's Music"
    })

    assert render(view) =~ "Little Bitty Pretty One"
  end
end
