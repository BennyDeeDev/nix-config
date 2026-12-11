inputs@{ ... }:

let
  profiles = import ../../profiles inputs;
  host = import ./host.nix;
  blocky = import ./blocky.nix;
  cage = import ./cage.nix;
  caddy = import ./caddy.nix;
  gatus = import ./gatus.nix;
  homeAssistant = import ./home-assistant.nix;
  lovelace = import ./lovelace.nix;
  immich = import ./immich.nix;
  paperlessAi = import ./paperless-ai.nix;
  otbr = import ./otbr.nix;
  matter = import ./matter.nix;
  ntfy = import ./ntfy.nix;
  vaultwarden = import ./vaultwarden.nix;
  beszel = import ./beszel.nix;
  beszelAgentModule = import ../../modules/beszel-agent.nix;
  nasModule = import ../../modules/nas.nix;
  resticModule = import ../../modules/restic.nix;
in
{
  nixos = {
    imports = [
      profiles.nixos.nixos
      profiles.pi.nixos
      nasModule.nixos
      resticModule.nixos
      beszelAgentModule.nixos
      blocky.nixos
      cage.nixos
      caddy.nixos
      gatus.nixos
      homeAssistant.nixos
      lovelace.nixos
      immich.nixos
      paperlessAi.nixos
      otbr.nixos
      matter.nixos
      ntfy.nixos
      vaultwarden.nixos
      beszel.nixos
      host.nixos
    ];
  };
}
