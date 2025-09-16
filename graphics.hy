(import curses)
(import hy)
(import time [sleep])
(require hyrule [case])

;; grid stores an n+2 by n+2 2d array of single character strings, the current state of the game board
;; The inner n by n grid is the black box, the outer rim is is the tomographic traces
;; A pair of [row column] coordinates in grid are referred to as a gridpos
;; Because of the printed border made of box-drawing characters between the outer rim and the black box, the coordinates ncurses needs are slightly different, a graphpos (graphical postion)

(defn gengraphgrid [n]
  "Create a square 2d array of size n+2"
  (lfor row (range (+ n 2)) (lfor col (range (+ n 2)) " ")))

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

;; Helper functions to modify the grid once its printed
;; They call graphpos (meaning they take grid coordinates not graphical ones) and neaten up the highlighting
(defn pstr [screen grid-coords grid n hl?]
  "screen.addstr the character at grid-coords in array grid of size n, to the position decided by graphpos(grid-coords, n)"
  (let [graphical-coords (graphpos grid-coords n) ; Convert the position to a graphical one
        char (get grid #* grid-coords)] ; Get the character at that position in grid
    (if hl?
        (screen.addstr #* graphical-coords char curses.A_STANDOUT)
        (screen.addstr #* graphical-coords char))))

;; This one also modifies grid as well as printing visually
(defn pstr-char [screen grid-coords grid n char hl?]
  (let [graphical-coords (graphpos grid-coords n) ; Convert the position to a graphical one)
        row (get grid-coords 0)
        col (get grid-coords 1) ; These must be extracted because Hy doesn't allow unpacking inside (setv (get)) expressions (???)
        char (str char)]
    (if hl?
        (screen.addstr #* graphical-coords char curses.A_STANDOUT)
        (screen.addstr #* graphical-coords char))
    (setv (get grid row col) (str char)))) ;; Note that this function always has highlight turned on under the assumption it will only be called to modify the location the cursor is on

(defn printgrid [screen grid n]
  "Print the game grid of size n in the upper left corner of curses stdscr screen"
  ;; Once its printed, coordinates in grid should be located at the graphical position given by the graphpos function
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
          (screen.addstr i 0 (+ " ┌" (* "─" n) "┐ "))
          ;; If state == 'lower, print the lower border using box-drawing characters
          (= state 'lower)
          (screen.addstr i 0 (+ " └" (* "─" n) "┘ "))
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
            (screen.addstr i 0 (+ (get grid j 0)
                                  edge
                                  (.join "" (cut (get grid j) 1 (+ n 1)))
                                  edge
                                  (get grid j (+ n 1))))))))
