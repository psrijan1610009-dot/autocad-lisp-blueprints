;;; AutoCAD 2D Engineering Drawings Builder (Pure Native AutoLISP - Core Console Safe)
;;; Drawing 1: Slotted & Dovetail Block (110 x 90 mm)
;;; Drawing 2: 3-Hole Bracket / Gusset Plate (56 x 100 mm, offset X = 190 mm)

(defun create-layer (name color ltype lweight)
  (command "._-LAYER" "_M" name "_C" (itoa color) name)
  (if (and ltype (/= ltype "Continuous"))
    (command "_L" ltype name)
  )
  (if lweight
    (command "_LW" (rtos lweight 2 2) name)
  )
  (command "")
)

(defun get-ent-area (ent)
  (command "._AREA" "_O" ent)
  (getvar "AREA")
)

(defun build-all-drawings (/ *error* old-osmode old-cmdecho old-dimassoc
                             ent1 ss2 ent2 c1 c2 c3
                             arcTop arcConv arcConc
                             ox a1 a2 ah1 ah2 ah3)
  (setq old-osmode (getvar "OSMODE"))
  (setq old-cmdecho (getvar "CMDECHO"))
  (setq old-dimassoc (getvar "DIMASSOC"))

  (defun *error* (msg)
    (if old-dimassoc (setvar "DIMASSOC" old-dimassoc))
    (if old-osmode (setvar "OSMODE" old-osmode))
    (if old-cmdecho (setvar "CMDECHO" old-cmdecho))
    (if (and msg (not (wcmatch (strcase msg) "*CANCEL*,*QUIT*,*EXIT*")))
      (princ (strcat "\nError: " msg "\n"))
    )
    (princ)
  )
  (setvar "CMDECHO" 0)
  (setvar "OSMODE" 0)
  (setvar "DIMASSOC" 1)      ; Non-associative dims so PEDIT Join preserves radial dims cleanly
  (setvar "INSUNITS" 4)      ; Millimeters
  (setvar "LTSCALE" 0.45)
  (setvar "LWDISPLAY" 1)

  ;; Load CENTER2 linetype from acadiso.lin
  (if (null (tblsearch "LTYPE" "CENTER2"))
    (command "._-LINETYPE" "_L" "CENTER2" "acadiso.lin" "")
  )

  ;; Create organized layers
  (create-layer "PROFILE" 7 "Continuous" 0.50)
  (create-layer "CENTER" 1 "CENTER2" 0.15)
  (create-layer "DIMENSIONS" 3 "Continuous" 0.15)

  ;; Configure clean metric dimension settings matching the worksheet
  (setvar "DIMSCALE" 1.0)
  (setvar "DIMTXT" 3.2)
  (setvar "DIMASZ" 2.8)
  (setvar "DIMEXE" 1.5)
  (setvar "DIMEXO" 1.2)
  (setvar "DIMGAP" 1.0)
  (setvar "DIMDEC" 0)
  (setvar "DIMZIN" 8)
  (setvar "DIMTIH" 1)        ; Horizontal text inside
  (setvar "DIMTOH" 1)        ; Horizontal text outside
  (setvar "DIMTAD" 0)        ; Centered on dim line
  (setvar "DIMTOFL" 1)
  (setvar "DIMCEN" 0)
  (setvar "DIMCLRD" 256)     ; ByLayer
  (setvar "DIMCLRE" 256)
  (setvar "DIMCLRT" 256)
  (setvar "DIMATFIT" 3)

  ;; ============================================================
  ;; DRAWING 1: SLOTTED & DOVETAIL BLOCK (Origin 0,0 -> 110,90)
  ;; ============================================================
  (setvar "CLAYER" "PROFILE")
  (command "._PLINE"
    '(0.0 0.0)
    '(20.0 0.0)
    '(20.0 10.0)
    '(60.0 10.0)
    '(60.0 0.0)
    '(110.0 0.0)
    '(110.0 30.0)
    '(80.0 30.0)
    '(80.0 45.0)
    '(110.0 45.0)
    '(110.0 65.0)
    '(80.0 90.0)
    '(60.0 90.0)
    '(70.0 75.0)
    '(20.0 75.0)
    '(30.0 90.0)
    '(0.0 90.0)
    "_C"
  )
  (setq ent1 (entlast))

  ;; Drawing 1 Dimensions
  (setvar "CLAYER" "DIMENSIONS")
  ;; Bottom horizontal dims: 20, 40, 110
  (command "._DIMLINEAR" '(0.0 0.0) '(20.0 0.0) "_H" '(10.0 -10.0))
  (command "._DIMLINEAR" '(20.0 0.0) '(60.0 0.0) "_H" '(40.0 -10.0))
  (command "._DIMLINEAR" '(0.0 0.0) '(110.0 0.0) "_H" '(55.0 -22.0))
  ;; Bottom notch height: 10
  (command "._DIMLINEAR" '(60.0 0.0) '(60.0 10.0) "_V" '(69.0 5.0))
  ;; Right slot depth: 30
  (command "._DIMLINEAR" '(80.0 30.0) '(110.0 30.0) "_H" '(95.0 19.0))
  ;; Right vertical dims: 30, 15, 20, 90
  (command "._DIMLINEAR" '(110.0 0.0) '(110.0 30.0) "_V" '(123.0 15.0))
  (command "._DIMLINEAR" '(110.0 30.0) '(110.0 45.0) "_V" '(123.0 37.5))
  (command "._DIMLINEAR" '(110.0 45.0) '(110.0 65.0) "_V" '(123.0 55.0))
  (command "._DIMLINEAR" '(110.0 0.0) '(80.0 90.0) "_V" '(137.0 45.0))
  ;; Top horizontal dims: 30, 20, 30
  (command "._DIMLINEAR" '(0.0 90.0) '(30.0 90.0) "_H" '(15.0 103.0))
  (command "._DIMLINEAR" '(60.0 90.0) '(80.0 90.0) "_H" '(70.0 103.0))
  (command "._DIMLINEAR" '(80.0 90.0) '(110.0 65.0) "_H" '(95.0 103.0))
  ;; Dovetail undercuts (10, 10) and depth (15)
  (command "._DIMLINEAR" '(20.0 75.0) '(30.0 90.0) "_H" '(25.0 65.0))
  (command "._DIMLINEAR" '(60.0 90.0) '(70.0 75.0) "_H" '(65.0 65.0))
  (command "._DIMLINEAR" '(60.0 90.0) '(70.0 75.0) "_V" '(79.0 82.5))

  ;; ============================================================
  ;; DRAWING 2: 3-HOLE BRACKET PLATE (Local origin at OX=190, 0)
  ;; ============================================================
  (setq ox 190.0)
  (setvar "CLAYER" "PROFILE")

  ;; Build exact outer boundary from lines and CCW arcs
  (setq ss2 (ssadd))

  ;; 1. Bottom horizontal edge: (14,0) -> (42,0)
  (command "._LINE" (list (+ ox 14.0) 0.0) (list (+ ox 42.0) 0.0) "")
  (ssadd (entlast) ss2)

  ;; 2. Bottom-right R14 arc CCW: center (42,14), start (42,0), end (56,14)
  (command "._ARC" "_C" (list (+ ox 42.0) 14.0) (list (+ ox 42.0) 0.0) (list (+ ox 56.0) 14.0))
  (ssadd (entlast) ss2)

  ;; 3. Lower-right vertical edge: (56,14) -> (56,28)
  (command "._LINE" (list (+ ox 56.0) 14.0) (list (+ ox 56.0) 28.0) "")
  (ssadd (entlast) ss2)

  ;; 4. Slanted edge: (56,28) -> (38,58)
  (command "._LINE" (list (+ ox 56.0) 28.0) (list (+ ox 38.0) 58.0) "")
  (ssadd (entlast) ss2)

  ;; 5. Upper-right vertical edge: (38,58) -> (38,67)
  (command "._LINE" (list (+ ox 38.0) 58.0) (list (+ ox 38.0) 67.0) "")
  (ssadd (entlast) ss2)

  ;; 6. Convex R5 arc CCW: center (33,67), start (38,67), end (33,72)
  (command "._ARC" "_C" (list (+ ox 33.0) 67.0) (list (+ ox 38.0) 67.0) (list (+ ox 33.0) 72.0))
  (setq arcConv (entlast))
  (ssadd arcConv ss2)

  ;; 7. Concave R5 arc CCW (180 deg to 270 deg): center (33,77), start (28,77), end (33,72)
  (command "._ARC" "_C" (list (+ ox 33.0) 77.0) (list (+ ox 28.0) 77.0) (list (+ ox 33.0) 72.0))
  (setq arcConc (entlast))
  (ssadd arcConc ss2)

  ;; 8. Upper vertical edge: (28,77) -> (28,86)
  (command "._LINE" (list (+ ox 28.0) 77.0) (list (+ ox 28.0) 86.0) "")
  (ssadd (entlast) ss2)

  ;; 9. Top semicircle R14 CCW: center (14,86), start (28,86), end (0,86)
  (command "._ARC" "_C" (list (+ ox 14.0) 86.0) (list (+ ox 28.0) 86.0) (list (+ ox 0.0) 86.0))
  (setq arcTop (entlast))
  (ssadd arcTop ss2)

  ;; 10. Left vertical edge: (0,86) -> (0,14)
  (command "._LINE" (list (+ ox 0.0) 86.0) (list (+ ox 0.0) 14.0) "")
  (ssadd (entlast) ss2)

  ;; 11. Bottom-left R14 arc CCW: center (14,14), start (0,14), end (14,0)
  (command "._ARC" "_C" (list (+ ox 14.0) 14.0) (list (+ ox 0.0) 14.0) (list (+ ox 14.0) 0.0))
  (ssadd (entlast) ss2)

  ;; Three circular holes: 3 x Dia 16 (Radius 8)
  (command "._CIRCLE" (list (+ ox 14.0) 86.0) 8.0)
  (setq c1 (entlast))
  (command "._CIRCLE" (list (+ ox 14.0) 14.0) 8.0)
  (setq c2 (entlast))
  (command "._CIRCLE" (list (+ ox 42.0) 14.0) 8.0)
  (setq c3 (entlast))

  ;; Zoom extents so radial/diameter pick points are on-screen
  (command "._ZOOM" "_E")

  ;; Radial and Diameter callouts directly on the ARC and CIRCLE entities BEFORE PEDIT join!
  (setvar "CLAYER" "DIMENSIONS")
  ;; 3xR14 on top arc
  (command "._DIMRADIUS" (list arcTop (list (+ ox 23.8995) 95.8995)) "_T" "3x<>" (list (+ ox 44.0) 104.0))
  ;; R5 convex
  (command "._DIMRADIUS" (list arcConv (list (+ ox 36.5355) 70.5355)) (list (+ ox 47.0) 80.0))
  ;; R5 concave (placed cleanly in open space right of the vertical centerline at x=14)
  (command "._DIMRADIUS" (list arcConc (list (+ ox 29.4645) 73.4645)) (list (+ ox 22.5) 64.5))
  ;; 3xDia16 on bottom-left circle
  (command "._DIMDIAMETER" (list c2 (list (+ ox 8.3431) 8.3431)) "_T" "3x<>" (list (- ox 12.0) -8.0))

  ;; Now join Drawing 2 outer contour into a single closed polyline!
  (setvar "CLAYER" "PROFILE")
  (command "._PEDIT" (ssname ss2 0) "_Y" "_J" ss2 "" "")
  (setq ent2 (entlast))

  ;; Centerlines for the three holes
  (setvar "CLAYER" "CENTER")
  (command "._LINE" (list (+ ox 14.0) 3.0) (list (+ ox 14.0) 97.0) "")
  (command "._LINE" (list (+ ox 3.0) 86.0) (list (+ ox 25.0) 86.0) "")
  (command "._LINE" (list (+ ox 3.0) 14.0) (list (+ ox 53.0) 14.0) "")
  (command "._LINE" (list (+ ox 42.0) 3.0) (list (+ ox 42.0) 25.0) "")

  ;; Drawing 2 Linear Dimensions
  (setvar "CLAYER" "DIMENSIONS")
  ;; Top horizontal dim: 38
  (command "._DIMLINEAR" (list (+ ox 0.0) 86.0) (list (+ ox 38.0) 67.0) "_H" (list (+ ox 19.0) 111.0))
  ;; Left vertical dim: 86
  (command "._DIMLINEAR" (list (+ ox 14.0) 0.0) (list (+ ox 14.0) 86.0) "_V" (list (- ox 15.0) 43.0))
  ;; Bottom hole spacing: 28
  (command "._DIMLINEAR" (list (+ ox 14.0) 14.0) (list (+ ox 42.0) 14.0) "_H" (list (+ ox 28.0) 29.0))
  ;; Bottom overall width: 56
  (command "._DIMLINEAR" (list (+ ox 0.0) 14.0) (list (+ ox 56.0) 14.0) "_H" (list (+ ox 28.0) -13.0))
  ;; Right stacked vertical dims: 14, 28, 58, 72
  (command "._DIMLINEAR" (list (+ ox 42.0) 0.0) (list (+ ox 42.0) 14.0) "_V" (list (+ ox 66.0) 7.0))
  (command "._DIMLINEAR" (list (+ ox 42.0) 0.0) (list (+ ox 56.0) 28.0) "_V" (list (+ ox 76.0) 14.0))
  (command "._DIMLINEAR" (list (+ ox 42.0) 0.0) (list (+ ox 38.0) 58.0) "_V" (list (+ ox 86.0) 29.0))
  (command "._DIMLINEAR" (list (+ ox 42.0) 0.0) (list (+ ox 33.0) 72.0) "_V" (list (+ ox 96.0) 36.0))

  ;; Reset active layer to PROFILE & Zoom Extents
  (setvar "CLAYER" "PROFILE")
  (command "._ZOOM" "_E")

  ;; Verification printout (exact areas via native AREA command!)
  (setq a1 (get-ent-area ent1))
  (setq a2 (get-ent-area ent2))
  (setq ah1 (get-ent-area c1))
  (setq ah2 (get-ent-area c2))
  (setq ah3 (get-ent-area c3))
  (princ (strcat "\n=== GEOMETRY VERIFICATION ===\n"))
  (princ (strcat "Drawing 1 Type:   " (cdr (assoc 0 (entget ent1))) " Closed=" (if (= 1 (logand 1 (cdr (assoc 70 (entget ent1))))) "YES" "NO") "\n"))
  (princ (strcat "Drawing 1 Area:   " (rtos a1 2 4) " mm^2 (Expected: 8075.0000)\n"))
  (princ (strcat "Drawing 2 Type:   " (cdr (assoc 0 (entget ent2))) " Closed=" (if (= 1 (logand 1 (cdr (assoc 70 (entget ent2))))) "YES" "NO") "\n"))
  (princ (strcat "Drawing 2 Outer:  " (rtos a2 2 4) " mm^2 (Expected: 4125.7522)\n"))
  (princ (strcat "Drawing 2 Holes:  " (rtos (+ ah1 ah2 ah3) 2 4) " mm^2 (Expected: 603.1858)\n"))
  (princ (strcat "Drawing 2 Net:    " (rtos (- a2 (+ ah1 ah2 ah3)) 2 4) " mm^2 (Expected: 3522.5664)\n"))
  (princ "=== BUILD COMPLETE ===\n")

  (setvar "DIMASSOC" old-dimassoc)
  (setvar "OSMODE" old-osmode)
  (setvar "CMDECHO" old-cmdecho)
  (princ)
)
