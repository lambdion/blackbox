(import curses)
(import hy)
(import graphics)
(setv grid [[" " "H" " " " " "R" " " " " " "]
            [" " " " " " "O" " " " " " " " "]
            ["R" " " " " " " " " " " " " "R"]
            [" " "O" " " " " " " " " " " " "]
            [" " " " " " "O" " " "O" " " "H"]
            ["1" " " " " " " " " " " " " " "]
            [" " " " " " " " " " " " " " " "]
            [" " " " "1" " " " " " " " " " "]]
      n 6
      keys {:quit  ["q" "^["]
            :right ["KEY_RIGHT" "l" "d"]
            :left  ["KEY_LEFT" "h" "a"]
            :up    ["KEY_UP" "k" "w"]
            :down  ["KEY_DOWN" "j" "s"]})

(curses.wrapper graphics.main grid n keys)
