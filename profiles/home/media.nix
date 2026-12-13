{ config, ... }: {
   flake.modules.homeManager.profile-media.imports = with config.flake.modules.homeManager; [
      spotify
      showtime
      music-wallpaper
   ];
}
