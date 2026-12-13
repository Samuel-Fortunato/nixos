{
   flake.modules.homeManager.fonts =
      {
         config,
         lib,
         pkgs,
         ...
      }:
      {
         home.packages = with pkgs; [
            maple-mono.NF
            # maple-mono.NF-unhinted
            noto-fonts
            noto-fonts-color-emoji
         ];

         fonts.fontconfig = {
            enable = true;

            defaultFonts = {
               monospace = [ "Maple Mono NF" ];
               emoji = [ "Noto Color Emoji" ];
            };
         };
      };
}
