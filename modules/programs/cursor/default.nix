{
  pkgs,
  lib,
  config,
  ...
}: let
  inherit (lib) mkIf mkEnableOption;

  pkg = "cursor";
  name = "radium_two_purple";

  aliases = {
    Arrow = ["default" "left_ptr" "arrow" "top_left_arrow" "left_arrow" "context-menu" "copy" "alias" "dnd-copy" "dnd-link" "dnd-ask" "dnd-none" "zoom-in" "zoom-out" "draft_large" "draft_small"];
    Help = ["help" "question_arrow" "whats_this" "left_ptr_help" "5c6cd98b3f3ebcb1f9c7f1c204630408" "d9ce0ab605698f320427677b458ad60b"];
    AppStarting = ["progress" "left_ptr_watch" "half-busy" "08e8e1c95fe2fc01f976f1e063a24ccd" "3ecb610c1bf2410f44200f48c40d3599"];
    Wait = ["wait" "watch"];
    Crosshair = ["crosshair" "cross" "tcross" "cross_reverse" "diamond_cross" "cell" "plus"];
    IBeam = ["text" "xterm" "ibeam" "vertical-text"];
    NWPen = ["pencil"];
    No = ["not-allowed" "no-drop" "dnd-no-drop" "circle" "crossed_circle" "forbidden" "03b6e0fcb3499374a867c041f52298f0"];
    SizeNS = ["ns-resize" "n-resize" "s-resize" "size_ver" "sb_v_double_arrow" "v_double_arrow" "double_arrow" "top_side" "bottom_side" "row-resize" "00008160000006810000408080010102"];
    SizeWE = ["ew-resize" "e-resize" "w-resize" "size_hor" "sb_h_double_arrow" "h_double_arrow" "left_side" "right_side" "col-resize" "028006030e0e7ebffc7f7070c0600140"];
    SizeNWSE = ["nwse-resize" "nw-resize" "se-resize" "size_fdiag" "top_left_corner" "bottom_right_corner" "c7088f0f3e6c8088236ef8e1e3e70000"];
    SizeNESW = ["nesw-resize" "ne-resize" "sw-resize" "size_bdiag" "top_right_corner" "bottom_left_corner" "fcf1c3c7cd4491d801f1e1c78f100000"];
    SizeAll = ["move" "all-scroll" "fleur" "size_all" "dnd-move" "4498f0e0c1937ffe01fd06f973665830" "9081237383d90e509aa00f00170e968f"];
    Hand = ["pointer" "hand" "hand1" "hand2" "pointing_hand" "grab" "grabbing" "openhand" "closedhand" "e29285e634086352946a0e7090d73106" "9d800788f1b08800ae810202380a0822"];
    UpArrow = ["up-arrow" "center_ptr" "sb_up_arrow"];
  };

  sizes = [32 40 48 60 64 72 80 96];

  theme = pkgs.runCommand "${name}-cursor-theme" {nativeBuildInputs = with pkgs; [win2xcur xcur2png xcursorgen];} ''
    dir=$out/share/icons/${name}
    mkdir -p $dir/cursors
    for size in ${toString sizes}; do
      mkdir -p raw/$size
      win2xcur --scale $(awk "BEGIN { print $size / 32 }") ${./${name}}/* -o raw/$size
    done
    for cursor in raw/32/*; do
      cursor=$(basename $cursor)
      for size in ${toString sizes}; do
        mkdir -p png/$size/$cursor
        xcur2png -q -d png/$size/$cursor -c png/$size/$cursor/conf raw/$size/$cursor > /dev/null
        grep -v '^#' png/$size/$cursor/conf | awk -v size=$size -v dir=png/$size/$cursor '{ print size, $2, $3, dir "/" $4, $5 }'
      done > $cursor.conf
      xcursorgen $cursor.conf $dir/cursors/$cursor
    done
    cd $dir/cursors
    ${lib.concatStrings (lib.mapAttrsToList (src: links:
        lib.concatMapStrings (link: "ln -s ${src} ${link}\n") links)
      aliases)}
    printf '[Icon Theme]\nName=${name}\n' > $dir/index.theme
  '';
in {
  config = mkIf config.modules.programs."${pkg}".enable {
    hjem.users."ominit" = {
      files = {
        ".icons/default/index.theme" = {
          text = "[Icon Theme]\nInherits=${name}\n";
          clobber = true;
        };
        ".local/share/icons/default/index.theme" = {
          text = "[Icon Theme]\nInherits=${name}\n";
          clobber = true;
        };
      };

      packages = [theme];
    };
  };

  options.modules.programs."${pkg}" = {
    enable = mkEnableOption "enable the radium_two_purple cursor theme";
  };
}
