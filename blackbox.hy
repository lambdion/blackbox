(import random [randint :as rand])
(require hyrule [case])

(defn gengrid [size atoms]
  "Create a square 2d array of size size+2, with the internal space being filled with atoms amount of 'O's and all other cells with spaces"
  (let [gridsize (+ size 2) ; Actual size of array
        grid (lfor row (range gridsize) (lfor col (range gridsize) " "))] ; Create grid
    (while (> atoms 0) ; Repeat atoms number of times
      (setv occupied True) ; Initialize condition so loop runs at least once
      (while occupied ; Repeat until occupied set to False
        (setv row (rand 1 size) ; x and y to random integers between 1 and size inclusive
              col (rand 1 size))
        (when (= (get grid row col) " ") ; If grid[x, y] is empty, set variable
          (setv occupied False)
          (setv (get grid row col) "O")))
      (-= atoms 1)) ; Decrement atoms
    grid))

(defn ppgrid [grid]
  "Print grid"
  (defn join [array] (.join "" (lfor x array (str x))))
  (setv l (len grid))
  (print (+ " " (join (get grid 0))))
  ;; Technically this (and the last line) prints the corner cell shifted, but since they should always be empty that shouldn't be a problem
  (print " ┌──────┐ ")
  (for [i (range 1 (- (len grid) 1))]
    (print (+ (str (get grid i 0))
              "│"
              (join (cut (get grid i) 1 7))
              "│"
              (str (get grid i (- (len grid) 1))))))
  (print " └──────┘ ")
  (print (+ " " (join (get grid (- (len grid) 1))))))

(defn pgrid [grid]
  (for [row grid]
    (print (.join "" row))))

(defn oob [size row col]
  "Return direction symbol if the coords [x y] are out of bounds for a game of size size, otherwise False"
  ;; Out of Bounds means any of x and y are 0 or size+1
  (cond
    (= col 0) 'right
    (= col (+ size 1)) 'left
    (= row 0) 'down
    (= row (+ size 1)) 'up
    True None))

(defn fire [id grid size row col]
  "Return grid modified to show the outcome of firing laser number id from [x y] in a grid of size size"
  ;; Note that row and col must be out of bounds otherwise oob will return False and direction will be None
  (let [direction (oob size row col) ; The starting direction is given by oob
        outcome (laser grid direction row col :initial? True)] ; The outcome of firing is given by laser
    (case outcome
          None (setv (get grid row col) "H") ; If outcome is False, its a hit
          [row col] (setv (get grid row col) "R") ; If outcome is same as start, its a reflection
          else (do ; Otherwise, its a deflection, so set both positions to the id number
                 (setv orow (get outcome 0)
                       ocol (get outcome 1)
                       (get grid row col) id
                       (get grid orow ocol) id))))
  grid)

(defn laser [grid direction row col [initial? False]]
  "Return outcome of a laser beam moving in direction from [col row], either coords of exit point or False if if it hit an atom"
  (defn atom? [row col] (= (get grid row col) "O"))
  (let [ahead (case direction
                    'right [row (+ col 1)]
                    'left [row (- col 1)]
                    'down [(+ row 1) col]
                    'up [(- row 1) col])
        left (case direction
                   'right [(- row 1) (+ col 1)]
                   'left [(+ row 1) (- col 1)]
                   'down [(+ row 1) (+ col 1)]
                   'up [(- row 1) (- col 1)])
        right (case direction
                    'right [(+ row 1) (+ col 1)]
                    'left [(- row 1) (- col 1)]
                    'down [(+ row 1) (- col 1)]
                    'up [(- row 1) (+ col 1)])
        clockwise (case direction
                        'right 'down
                        'left 'up
                        'down 'left
                        'up 'right)
        anticlockwise (case direction
                            'right 'up
                            'left 'down
                            'down 'right
                            'up 'left)]
    (print "AT" row col "FACING" direction)
    (print "LOOKING AT" ahead)
    (cond (and (oob (- (len grid) 2) row col) (not initial?))
          (do (print row col "OOB EXITING") [row col])
          (atom? #* ahead)
          (do (print ahead "IS ATOM EXITING") None)
          (atom? #* left)
          (do (print left "LEFT ATOM TURNING") (laser grid clockwise row col))
          (atom? #* right)
          (do (print right "RIGHT ATOM TURNING") (laser grid anticlockwise row col))
          True
          (do (print "NOTHING MOVING") (laser grid direction #* ahead)))))

(setv g (gengrid 6 4))
(ppgrid g)
(setv i 1)
(while (> i 0)
  (let [user (input)]
    (try (setv user (int user))
         (except [ValueError]
           (setv i -1))
         (else (setv g (fire i g 6 (// user 10) (% user 10)))
               (+= i 1)
               (ppgrid g)))))
