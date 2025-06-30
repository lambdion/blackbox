(import curses
        hy
        graphics [allowed? printgrid pstr]
        blackbox [gengrid])

(setv testgrid [[" " "H" " " " " "R" " " " " " "]
                [" " " " " " "O" " " " " " " " "]
                ["R" " " " " " " " " " " " " "R"]
                [" " "O" " " " " " " " " " " " "]
                [" " " " " " "O" " " "O" " " "H"]
                ["1" " " " " " " " " " " " " " "]
                [" " " " " " " " " " " " " " " "]
                [" " " " "1" " " " " " " " " " "]]
      grid (gengrid 6 4)
      n 6
      keys {:quit  ["\n" "q" "^[" "/"]
            :right ["KEY_RIGHT" "l" "d"]
            :left  ["KEY_LEFT" "h" "a"]
            :up    ["KEY_UP" "k" "w"]
            :down  ["KEY_DOWN" "j" "s"]
            :place [" " "e"]})

(curses.wrapper graphics.main grid n keys)
