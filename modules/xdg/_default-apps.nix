{ config, lib, pkgs }:
(lib.optionalAttrs config.programs.yazi.enable {
   "inode/directory" = "yazi.desktop";
   "inode/mount-point" = "yazi.desktop";
})
// (lib.optionalAttrs config.programs.zathura.enable {
   "application/pdf" = "org.pwmt.zathura.desktop";
})
// (lib.optionalAttrs (builtins.elem pkgs.google-chrome config.home.packages) (
   lib.genAttrs [
      "x-scheme-handler/http"
      "x-scheme-handler/https"
      "text/html"
      "application/xhtml+xml"
   ] (_: "google-chrome.desktop")
))
// (lib.optionalAttrs (builtins.elem pkgs.loupe config.home.packages) (
   lib.genAttrs [
      "image/png"
      "image/jpeg"
      "image/webp"
      "image/gif"
      "image/svg+xml"
      "image/tiff"
      "image/avif"
      "image/heic"
      "image/bmp"
   ] (_: "org.gnome.Loupe.desktop")
))
// (lib.optionalAttrs config.programs.onlyoffice.enable (
   lib.genAttrs [
      # Microsoft Word
      "application/msword"
      "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
      "application/vnd.ms-word.document.macroenabled.12"

      # Microsoft Excel
      "application/vnd.ms-excel"
      "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
      "application/vnd.ms-excel.sheet.macroenabled.12"

      # Microsoft PowerPoint
      "application/vnd.ms-powerpoint"
      "application/vnd.openxmlformats-officedocument.presentationml.presentation"
      "application/vnd.ms-powerpoint.presentation.macroenabled.12"

      # OpenDocument
      "application/vnd.oasis.opendocument.text"
      "application/vnd.oasis.opendocument.spreadsheet"
      "application/vnd.oasis.opendocument.presentation"

      # Other office formats
      "application/rtf"
      "text/rtf"
      "text/csv"
   ] (_: "onlyoffice-desktopeditors.desktop")
))
// (lib.optionalAttrs (builtins.elem pkgs.litemdview config.home.packages) (
   lib.genAttrs [
      "text/markdown"
      "text/x-markdown"
   ] (_: "litemdview-viewer.desktop")
))
