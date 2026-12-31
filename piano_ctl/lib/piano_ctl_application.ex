defmodule PianoCtlApplication do
  use Application

  use Boundary, deps: [PianoCtl]

  def start(_, _) do
    topologies = [
      example: [
        strategy: Cluster.Strategy.Epmd,
        config: [hosts: Application.fetch_env!(:piano_ctl, :libcluster_hosts)]
      ]
    ]

    children = [
      {Phoenix.PubSub, name: PianoCtl.PubSub},
      {Cluster.Supervisor, [topologies, [name: PianoCtl.ClusterSupervisor]]},
      # The recbuf fits one event, which holds every station's name and artwork
      # URL: about 12 KB for 93 stations. Longer messages arrive cut off.
      {BEAMNotify,
       name: "any name",
       path: "/tmp/piano_ctl_beam_notify_socket",
       recbuf: 131_072,
       dispatcher: &PianoCtl.PianoInputReader.notify/2},
      PianoCtl.Initializer,
      PianoCtl.CommandRunner,
      PianoCtl.Server,
      PianoCtl.Reconnector
    ]

    Supervisor.start_link(children, strategy: :one_for_one)
  end
end
