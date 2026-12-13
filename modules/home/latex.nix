{
   config,
   lib,
   pkgs,
   ...
}:
let
   tex = pkgs.texliveBasic.withPackages (
      ps: with ps; [
         # Compilation and formatting
         latexmk
         latexindent
         xetex
         dvisvgm
         standalone

         # Presentations and graphics
         beamer
         beamertheme-metropolis
         pgf
         pgfopts
         circuitikz

         # Fonts and typography
         fontspec
         microtype
         txfonts
         newtx

         # Mathematics and scientific notation
         mdwtools
         siunitx

         # Tables and page layout
         booktabs
         multirow
         makecell
         ragged2e
         enumitem
         titlesec
         caption
         float

         # References, URLs and placeholder text
         cleveref
         xurl
         lipsum

         # Portuguese language support
         babel-portuges
         hyphen-portuguese

         # to be organized
         pgfplots
         cm-super
      ]
   );
in
{
   options.my.modules.latex.enable = lib.mkEnableOption "LaTeX environment";

   config = lib.mkIf config.my.modules.latex.enable {
      home.packages = [ tex ];
   };
}
