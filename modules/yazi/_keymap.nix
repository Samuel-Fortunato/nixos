{ lib, kitty }:
{
   mgr.prepend_keymap = [
      {
         on = "!";
         run = ''shell "$SHELL" --block'';
         desc = "Temporary shell in current directory";
         for = "unix";
      }
   ] ++ lib.optionals (kitty != null) [
      {
         on = "<C-Enter>";
         run = ''shell 'env -u YAZI_EXPLORER_WORKSPACE ${lib.getExe' kitty "kitty"} --directory "$PWD"' --orphan'';
         desc = "Open terminal in new window";
         for = "unix";
      }
      {
         on = "q";
         run = "plugin explorer-quit";
         desc = "Quit or hide dedicated explorer";
         for = "unix";
      }
   ];
}
