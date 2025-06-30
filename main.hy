(import curses
        hy
        graphics [allowed? printgrid pstr pstr-char]
        blackbox [gengrid oob? laser])
(require hyrule [case])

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

(defn dwim [s pos grid n]
  (let [direction (oob? n #* pos)]
    (if direction
        (fire s pos grid n direction)
        (guess s pos grid n))))

(defn guess [s pos grid n]
  (if (= (get grid #* pos) " ")
      (pstr-char s pos grid n "O" True)
      (pstr-char s pos grid n " " True)))

(defn fire [s pos grid n direction]
  (global count)
  (let [outcome (laser grid direction #* pos :initial? True)] ; The outcome of firing is given by laser
    ;; (print outcome :file stderr)
    (case outcome
          None (pstr-char s pos grid n "H" True) ; If outcome is False, its a hit
          pos (pstr-char s pos grid n "R" True) ; If outcome is same as start, its a reflection
          else (do ; Otherwise, its a deflection, so set both positions to the id number
                 (pstr-char s outcome grid n count False)
                 (pstr-char s pos grid n count True)
                 (+= count 1)))))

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
  (global count)
  (setv count 1)
  ;; Keypress Loop
  (while True
    (setv key (s.getkey))
    (cond ;; For each direction key, do nothing if not allowed, otherwise disable hl, move pos, and enable hl in new location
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
                                  (pstr s pos grid n True))
      ;; Call the dwim function when the player interacts to either place a guess or fire a laser
      (in key (get keys :place)) (dwim s pos grid n)
      ;; TODO Call the check function when the player exits
      (in key (get keys :quit)) (break))))


(curses.wrapper main grid n keys)
