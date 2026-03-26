import XMonad
import System.IO
import System.Exit (exitWith, ExitCode(ExitSuccess))
import XMonad.Util.SpawnOnce
import XMonad.Util.Run
import XMonad.Util.EZConfig
import XMonad.Hooks.DynamicLog
import XMonad.Hooks.ManageDocks
import XMonad.Hooks.EwmhDesktops
import XMonad.Layout.Spacing
import XMonad.Layout.NoBorders
import Graphics.X11.ExtraTypes.XF86

-- CONFIG BÁSICA
myTerminal = "kitty"
myModMask  = mod4Mask 
myBorderWidth = 2
myNormalBorderColor  = "#444444"
myFocusedBorderColor = "#ff5555"
myWorkspaces = ["1","2","3","4","5","6","7","8","9"]

-- GAPS
myLayout = avoidStruts $
           spacingRaw True (Border 10 10 10 10) True (Border 10 10 10 10) True $
           tiled ||| Mirror tiled ||| Full
  where
    tiled = Tall 1 (3/100) (1/2)

-- AUTOSTART
myStartupHook = do
    spawnOnce "picom &"
    spawnOnce "setxkbmap -layout br &"
    -- Seu Wallpaper do Arch Linux
    spawnOnce "feh --bg-fill /home/vibewill/Imagens/wallpapers/arclinux.jpeg &"
    spawnOnce "nm-applet &"

-- ATALHOS
myKeys = 
    [ ((myModMask, xK_Return), spawn myTerminal)
    , ((myModMask, xK_d), spawn "dmenu_run")
    , ((myModMask, xK_q), kill) 
    , ((myModMask .|. shiftMask, xK_q), spawn "xmonad --recompile; xmonad --restart") 
    , ((myModMask .|. shiftMask, xK_e), io (exitWith ExitSuccess)) 
    , ((myModMask, xK_f), sendMessage ToggleStruts) 

    -- APPS
    , ((myModMask, xK_w),           spawn "firefox")
    , ((myModMask, xK_t),           spawn "tibia")
    , ((myModMask, xK_v),           spawn "pavucontrol")

    -- VOLUME
    , ((0, xF86XK_AudioLowerVolume), spawn "pactl set-sink-volume @DEFAULT_SINK@ -5%")
    , ((0, xF86XK_AudioRaiseVolume), spawn "pactl set-sink-volume @DEFAULT_SINK@ +5%")
    , ((0, xF86XK_AudioMute),        spawn "pactl set-sink-mute @DEFAULT_SINK@ toggle")
    , ((myModMask, xK_Up),           spawn "pactl set-sink-volume @DEFAULT_SINK@ +5%")
    , ((myModMask, xK_Down),         spawn "pactl set-sink-volume @DEFAULT_SINK@ -5%")
    ]

removedKeys = [ (myModMask .|. shiftMask, xK_q) , (myModMask, xK_q) ]

-- MAIN
main = do
    xmproc <- spawnPipe "xmobar /home/vibewill/.config/xmobar/xmobarrc"
    xmonad $ ewmh $ docks def
        { terminal           = myTerminal
        , modMask            = myModMask
        , borderWidth        = myBorderWidth
        , normalBorderColor  = myNormalBorderColor
        , focusedBorderColor = myFocusedBorderColor
        , workspaces         = myWorkspaces
        , layoutHook         = myLayout
        , manageHook         = composeAll [ className =? "Gimp" --> doFloat , manageDocks ]
        , logHook = dynamicLogWithPP xmobarPP
                        { ppOutput = hPutStrLn xmproc
                        , ppCurrent = xmobarColor "#ff5555" "" . wrap "[" "]"
                        , ppTitle = xmobarColor "#50fa7b" "" . shorten 40
                        , ppSep = " | "
                        }
        , startupHook        = myStartupHook
        }
        `removeKeys` removedKeys
        `additionalKeys` myKeys