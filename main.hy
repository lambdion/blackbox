(import curses
        hy
        graphics [gengraphgrid allowed? printgrid pstr pstr-char]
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
      n 6
      gamegrid (gengrid n 4)
      graphgrid (gengraphgrid n)
      keys {:quit  ["\n" "q" "^[" "/"]
            :right ["KEY_RIGHT" "l" "d"]
            :left  ["KEY_LEFT" "h" "a"]
            :up    ["KEY_UP" "k" "w"]
            :down  ["KEY_DOWN" "j" "s"]
            :place [" " "e"]})

(defn dwim [s pos gamegrid graphgrid n]
  (let [direction (oob? n #* pos)]
    (if direction
        (fire s pos gamegrid graphgrid n direction)
        (guess s pos graphgrid n))))

(defn guess [s pos graphgrid n]
  (if (= (get graphgrid #* pos) " ")
      (pstr-char s pos graphgrid n "O" True)
      (pstr-char s pos graphgrid n " " True)))

(defn finish [s gamegrid graphgrid n]
  (pstr-char s [2 2] graphgrid n "X" False)
  (for [row (range (+ n 2))]
    (for [col (range (+ n 2))]
      (case [(get gamegrid row col) (get graphgrid row col)]
            ["O" " "] (pstr-char s [row col] graphgrid n "o" False)
            [" " "O"] (pstr-char s [row col] graphgrid n "0" False))))
  (input))

(defn ppcomparegrid [gamegrid graphgrid n]
  "Print a comparison of gamegrid and graphgrid"
  (defn join [array] (.join "" (lfor x array (str x))))
  (defn cget [row col]
    "Helper function to get the character to display at gridpos row and col"
    (case [(get gamegrid row col) (get graphgrid row col)]
          ["O" " "] "o" ;; Small O for unguessed atom
          [" " "O"] "0" ;; 0 (probably crossed in font) for incorrect guess
          ["O" "O"] "O"
          else " "))
  (defn pcrange [row cola colb]
    (for [i (range cola colb)] ;; Includes cola exlcudes colb
      (print (cget row i) :end "")))
  (print "┌──────┐")
  (for [i (range 1 n)]
    (print "│" :end "")
    (pcrange i 1 (+ n 1))
    (print "│"))
  (print "└──────┘"))

(defn fire [s pos gamegrid graphgrid n direction]
  (global count)
  (let [outcome (laser gamegrid direction #* pos :initial? True)] ; The outcome of firing is given by laser
    ;; (print outcome :file stderr)
    (case outcome
          None (pstr-char s pos graphgrid n "H" True) ; If outcome is False, its a hit
          pos (pstr-char s pos graphgrid n "R" True) ; If outcome is same as start, its a reflection
          else (do ; Otherwise, its a deflection, so set both positions to the id number
                 (pstr-char s outcome graphgrid n count False)
                 (pstr-char s pos graphgrid n count True)
                 (+= count 1)))))

(defn main [s gamegrid graphgrid n keys]
  ;; Curses Preamble
  (curses.noecho)
  (curses.cbreak)
  (s.keypad True)
  (curses.curs_set 0)
  (s.clear)
  ;; Print Game Board
  (printgrid s graphgrid n)
  (setv pos [0 0]) ; Initialize pos, [row column]
  (pstr s pos graphgrid n True) ; Highlight initial location
  (global count)
  (setv count 1)
  ;; Keypress Loop
  (while True
    (setv key (s.getkey))
    (cond ;; For each direction key, do nothing if not allowed, otherwise disable hl, move pos, and enable hl in new location
      (in key (get keys :right)) (when (allowed? pos n 'right)
                                   (pstr s pos graphgrid n False)
                                   (+= (get pos 1) 1)
                                   (pstr s pos graphgrid n True))
      (in key (get keys :left)) (when (allowed? pos n 'left)
                                  (pstr s pos graphgrid n False)
                                  (-= (get pos 1) 1)
                                  (pstr s pos graphgrid n True))
      (in key (get keys :up)) (when (allowed? pos n 'up)
                                (pstr s pos graphgrid n False)
                                (-= (get pos 0) 1)
                                (pstr s pos graphgrid n True))
      (in key (get keys :down)) (when (allowed? pos n 'down)
                                  (pstr s pos graphgrid n False)
                                  (+= (get pos 0) 1)
                                  (pstr s pos graphgrid n True))
      ;; Call the dwim function when the player interacts to either place a guess or fire a laser
      (in key (get keys :place)) (dwim s pos gamegrid graphgrid n)
      ;; TODO Call the check function when the player exits
      (in key (get keys :quit)) (do
                                  (return [gamegrid graphgrid])
                                  (break)))))

;; TODO Figure out how best to exit the game. Should q and ENTER behave differently?
;; TODO Store a record more advanced than count so that repeatedly firing in a spot already used doesn't just keep increasing it
;; TODO fix what happens if you fire from corner

;; Main Game Screen, which returns the gamegrid and graphgrid to be compared externally to ncruses
(setv [gamegrid graphgrid] (curses.wrapper main gamegrid graphgrid n keys))
(ppcomparegrid gamegrid graphgrid n)
