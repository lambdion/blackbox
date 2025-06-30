(import curses
        hy
        graphics [allowed? printgrid pstr]
        blackbox [gengrid oob? laser])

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

(defn main [s grid n keys]
  ;; Curses Preamble
  (curses.noecho)
  (curses.cbreak)
  (s.keypad True)
  (curses.curs_set 0)
  (s.clear)
  ;; Print Game Board
  (printgrid s grid n)
  (setv pos [0 0]) ; Initialize pos, [row column]
  (pstr s pos grid n True) ; Highlight initial location

  ;; Keypress Loop
  (while True
    (setv key (s.getkey))
    (cond (in key (get keys :quit)) (break)
          (in key (get keys :place)) (pass)
          ;; For each direction key, do nothing if not allowed, otherwise disable hl, move pos, and enable hl in new location
          (in key (get keys :right)) (when (allowed? pos n 'right)
                                       (pstr s pos grid n False)
                                       (+= (get pos 1) 1)
                                       (pstr s pos grid n True))
          (in key (get keys :left)) (when (allowed? pos n 'left)
                                      (pstr s pos grid n False)
                                      (-= (get pos 1) 1)
                                      (pstr s pos grid n True))
          (in key (get keys :up)) (when (allowed? pos n 'up)
                                    (pstr s pos grid n False)
                                    (-= (get pos 0) 1)
                                    (pstr s pos grid n True))
          (in key (get keys :down)) (when (allowed? pos n 'down)
                                      (pstr s pos grid n False)
                                      (+= (get pos 0) 1)
                                      (pstr s pos grid n True)))))

(curses.wrapper main grid n keys)
