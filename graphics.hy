(import curses)
(import hy)
(import time [sleep])
(require hyrule [case])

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

;; grid stores an n+2 by n+2 2d array of single character strings, the current state of the game board
;; The inner n by n grid is the black box, the outer rim is is the tomographic traces
;; A pair of [row column] coordinates in grid are referred to as a gridpos
;; Because of the printed border made of box-drawing characters between the outer rim and the black box, the coordinates ncurses needs are slightly different, a graphpos (graphical postion)

(defn graphpos [gridpos n]
  "Take a position in a grid of size n and return the graphical location this corresponds to, in order to take into account the border."
  (lfor coord gridpos (case coord
                            0 0
                            (+ n 1) (+ n 3)
                            else (+ coord 1))))

(defn allowed? [gridpos n direction]
  "Return bool whether a movement in direction from gridpos in a grid of size n is valid (True) or goes out of bounds (False)"
  (case direction
        'right (< (get gridpos 1) (+ n 1))
        'left (> (get gridpos 1) 0)
        'up (> (get gridpos 0) 0)
        'down (< (get gridpos 0) (+ n 1))))

(defn main [s]
  (curses.noecho)
  (curses.cbreak)
  (s.keypad True)
  (curses.curs_set 0)
  (s.clear)
  (setv hl curses.A_STANDOUT
        pos [0 0])

  ;; Helper function to modify the grid once its printed
  (defn pstr [gridpos arr n hl?]
    "s.addstr the character at gridpos in squre arr of size n to the position decided by graphpos(gridpos, n), with highlight depending on hl?"
    (let [pos (graphpos gridpos n)
          row (get pos 0)
          col (get pos 1)
          char (get arr #* gridpos)]
      (if hl?
          (s.addstr row col char hl)
          (s.addstr row col char))))

  ;; Print Grid
  ;; Iterate through rows i
  (for [i (range (+ n 4))]
    ;; state stores a symbol indicating which kind of row is being printed
    (setv state (cond (= i 0) 'top
                      (= i 1) 'upper
                      (= i (+ n 2)) 'lower
                      (= i (+ n 3)) 'bottom
                      True 'normal))
    ;; If state == 'upper, print the upper border using box-drawing characters
    (cond (= state 'upper)
          (s.addstr i 0 (+ " ┌" (* "─" n) "┐ "))
          ;; If state == 'lower, print the lower border using box-drawing characters
          (= state 'lower)
          (s.addstr i 0 (+ " └" (* "─" n) "┘ "))
          ;; Otherwise, print the appropriate grid contents, with either a gap or a vertical line separating off the first and last cells of the grid
          True
          (let [edge (cond (or (= state 'top) (= state 'bottom))
                           " "
                           (= state 'normal)
                           "│")
                ;; Iterate through columns j
                j (cond (= state 'top) i
                        (= state 'normal) (- i 1)
                        (= state 'bottom) (- i 2))]
            (s.addstr i 0 (+ (get grid j 0)
                             edge
                             (.join "" (cut (get grid j) 1 (+ n 1)))
                             edge
                             (get grid j (+ n 1)))))))

  (pstr pos grid n True) ; Highlight initial location

  ;; Keypress Loop
  (while True
    (setv key (s.getkey))
    (cond (in key (get keys :quit)) (break)
          ;; For each direction key, do nothing if not allowed, otherwise disable hl, move pos, and enable hl in new location
          (in key (get keys :right)) (when (allowed? pos n 'right)
                                       (pstr pos grid n False)
                                       (+= (get pos 1) 1)
                                       (pstr pos grid n True))
          (in key (get keys :left)) (when (allowed? pos n 'left)
                                      (pstr pos grid n False)
                                      (-= (get pos 1) 1)
                                      (pstr pos grid n True))
          (in key (get keys :up)) (when (allowed? pos n 'up)
                                    (pstr pos grid n False)
                                    (-= (get pos 0) 1)
                                    (pstr pos grid n True))
          (in key (get keys :down)) (when (allowed? pos n 'down)
                                      (pstr pos grid n False)
                                      (+= (get pos 0) 1)
                                      (pstr pos grid n True)))))

(curses.wrapper main)
