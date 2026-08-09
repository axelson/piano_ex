defmodule PianoCtl.StationTags do
  @station_tags %{
    "50's Music" => [:old],
    "90s Alternative Radio" => [:rock],
    "A Tribe Called Quest Radio" => [:rock],
    "Adele Radio" => [:high_energy],
    "Aloe Blacc Radio" => [:mid],
    "Altin Gün Radio" => [:niche],
    "Ana Vidovic Radio" => [:classical],
    "Antoine Bradford Radio" => [:mid],
    "Anu'na Radio" => [:mid, :niche],
    "Beastie Boys Radio" => [:old],
    "Because You Loved Me Radio" => [:mid],
    "Blow Me Away Radio" => [:high_energy, :hard],
    "Bob Marley Radio" => [:relaxing],
    "Bon Jovi Radio" => [:rock],
    "Brandi Carlile Radio" => [:mid],
    "Chicago Radio" => [:mid, :rock],
    "Christmas Radio" => [:holiday],
    "Circus Radio" => [:mid, :rock],
    "Claire De Lune Radio" => [:sad],
    "Classical" => [:classical, :mid],
    "Come Prima Radio" => [:fun, :foreign],
    "Corcovado (Quiet Nights Of Quiet Stars) Radio" => [:relaxing, :favorite],
    "Dark Lady (Live) Radio" => [:mid],
    "Deadmau5 Radio" => [:high_energy],
    "Death Cab For Cutie Radio" => [:mid, :emotional],
    "Deepak Chopra & Adam Plack Radio" => [:relaxing, :meditative],
    "Dvořák" => [:relaxing, :sad],
    "Déjame Un Rato Radio" => [],
    "Ella Fitzgerald Radio" => [:old, :emotional],
    "Explosions In The Sky Radio" => [:focus],
    "Frank Sinatra Radio" => [:old, :high_energy],
    "French Music Radio" => [:niche, :foreign, :fun],
    "Future People (Live From Capitol Studio A) Radio" => [],
    "Gotye Radio" => [:emotional, :mid],
    "Greensleeves Radio" => [:relaxing, :sad],
    "Hanuman Radio" => [:high_energy, :fun],
    "Hard Classical" => [:hard, :high_energy],
    "House Of The Rising Sun Radio" => [:emotional, :high_energy],
    "HUNTR/X, EJAE, Audrey Nuna, REI AMI & KPop Demon Hunters Cast R" => [:high_energy, :foreign],
    "I Love Paris (Live) Radio" => [:foreign, :fun],
    "Imagine Dragons Radio" => [:high_energy],
    "Inner Universe Radio" => [:high_energy, :foreign],
    "j-hope + more" => [:foreign, :high_energy],
    "Jack Johnson Radio" => [:relaxing],
    "Jamie Cullum Radio" => [:high_energy, :fun],
    "Jazz" => [:relaxing, :classical],
    "Jem Radio" => [],
    "Jesse Cook Radio" => [],
    "Johnny Cash Radio" => [:old],
    "Katie Melua Radio" => [],
    "Kings & Queens Radio" => [:high_energy, :fun],
    "Legends Never Die (feat. Against the Current) Radio" => [:high_energy, :favorite],
    "Lily Allen Radio" => [:mid, :favorite],
    "London Grammar Radio" => [:fun, :mid],
    "Metric Radio" => [:fun, :mid, :favorite],
    "Mi Gente Radio" => [:high_energy, :niche],
    "Mindfulness Radio" => [:relaxing, :favorite, :meditative],
    "Mogwai Radio" => [:favorite, :focus, :mid],
    "Oceans (Where Feet May Fail) Radio" => [:relaxing, :favorite, :emotional],
    "Peppy Jazz" => [:favorite, :mid, :classical],
    "Phish Radio" => [:niche],
    "Piano Renditions" => [:classical],
    "Pink Floyd Radio" => [:rock, :niche, :old],
    "Priscilla Ahn Radio" => [],
    "QuickMix" => [:niche],
    "Rammstein Radio" => [:rock, :high_energy, :favorite, :emotional, :hard],
    "Relaxed Techno (Joker)" => [:high_energy, :hard],
    "René Jacobs & Concerto Vocale Radio" => [],
    "Rhiannon Giddens Radio" => [],
    "Rock" => [:rock, :mid],
    "Rush Radio" => [],
    "Sampha Radio" => [],
    "Sho Baraka Radio" => [],
    "Skyrim Main Theme (feat. Lindsey Sterling) Radio" => [:mid],
    "Sleeping At Last Radio" => [:emotional],
    "Smooth Jazz" => [:favorite, :relaxing],
    "Sufjan Stevens Radio" => [:relaxing],
    "Taylor Swift Radio" => [:mid],
    "The Beatles Radio" => [:mid, :old],
    "The Brothers Cazimero Radio" => [:relaxing, :favorite],
    "The Christmas Song (Chestnuts Roasting On An Open Fire) Radio" => [:holiday],
    "The Seatbelts Radio" => [:foreign, :high_energy],
    "Thumbprint Radio" => [:niche],
    "Timbaland & Malte Marten Radio" => [:relaxing, :meditative],
    "Today's Christmas Radio" => [:holiday],
    "Today's Hip Hop and Pop Hits Radio" => [:niche],
    "Tropical House" => [:niche],
    "Underdog Radio" => [:high_energy, :favorite],
    "Utada Radio" => [:foreign, :mid],
    "Wie Ein Rubin Radio" => [:relaxing],
    "WOOSUNG Radio" => [:favorite, :foreign, :high_energy],
    "Attitude Radio" => []
  }

  @ordered_tags [
    :favorite,
    :old,
    :emotional,
    :classical,
    :focus,
    :meditative,
    :sad,
    :mid,
    :foreign,
    :rock,
    :relaxing,
    :fun,
    :hard,
    :high_energy,
    :holiday,
    :niche
  ]

  @display_names %{
    favorite: "Favorite",
    old: "Old",
    emotional: "Emotional",
    classical: "Classical",
    focus: "Focus",
    meditative: "Meditative",
    sad: "Sad",
    mid: "Mid",
    foreign: "Foreign",
    rock: "Rock",
    relaxing: "Relaxing",
    fun: "Fun",
    hard: "Hard",
    high_energy: "High Energy",
    holiday: "Holiday",
    niche: "Niche"
  }

  @station_aliases %{
    "Corcovado (Quiet Nights Of Quiet Stars) Radio" => "Corcovado",
    "Legends Never Die (feat. Against the Current) Radio" => "Legends Never Die",
    "HUNTR/X, EJAE, Audrey Nuna, REI AMI & KPop Demon Hunters Cast R" => "HUNTR/X",
    "Oceans (Where Feet May Fail) Radio" => "Oceans",
    "Deepak Chopra & Adam Plack Radio" => "Deepak Chopra",
    "I Love Paris (Live) Radio" => "I Love Paris",
    "Skyrim Main Theme (feat. Lindsey Sterling) Radio" => "Skyrim Main Theme",
    "Future People (Live From Capitol Studio A) Radio" => "Future People",
    "The Christmas Song (Chestnuts Roasting On An Open Fire) Radio" => "The Christmas Song"
  }

  def ordered_tags, do: @ordered_tags

  def all_station_names, do: Map.keys(@station_tags)

  def tags_for_station(station_name) do
    Map.get(@station_tags, station_name, [])
  end

  def stations_for_tag(tag) do
    @station_tags
    |> Enum.filter(fn {_name, tags} -> tag in tags end)
    |> Enum.map(fn {name, _tags} -> name end)
    |> Enum.sort()
  end

  def station_display_name(station_name) do
    Map.get(@station_aliases, station_name, station_name)
  end

  def display_name(tag) do
    Map.get(
      @display_names,
      tag,
      tag |> Atom.to_string() |> String.replace("_", " ") |> title_case()
    )
  end

  defp title_case(str) do
    str
    |> String.split(" ")
    |> Enum.map_join(" ", &String.capitalize/1)
  end
end
