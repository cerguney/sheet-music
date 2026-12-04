\version "2.26.0"

% define 1/9 alterations.
#(define-public KOMA 1/9)
#(define-public BAKIYE 4/9)

% define pitch names
turkish-pitch-names = #`(
  (do . ,(ly:make-pitch -1 0 NATURAL))
  (re . ,(ly:make-pitch -1 1 NATURAL))
  (mi . ,(ly:make-pitch -1 2 NATURAL))
  (fa . ,(ly:make-pitch -1 3 NATURAL))
  (sol . ,(ly:make-pitch -1 4 NATURAL))
  (la . ,(ly:make-pitch -1 5 NATURAL))
  (si . ,(ly:make-pitch -1 6 NATURAL))
  
  (fad . ,(ly:make-pitch -1 3 KOMA))    
  (fadd . ,(ly:make-pitch -1 3 BAKIYE))    

  (sib . ,(ly:make-pitch -1 6 (- KOMA)))  
  (sibb . ,(ly:make-pitch -1 6 (- BAKIYE)))  
)

% set pitch names
#(set! language-pitch-names
  (append language-pitch-names
    (list `(turkish . ,turkish-pitch-names))
  )
)

\language "turkish"

turkish-glyphs = #`(
  (4/9 . "accidentals.sharp")
  (1/9 . "accidentals.sharp")
  (0 . "accidentals.natural")
  (-1/9 . "accidentals.flat")
  (-4/9 . "accidentals.flat")
)

\paper {
  property-defaults.alteration-glyph-name-alist = \turkish-glyphs
}

si-bemol-iki-anahtarı = #`(
  (0 . ,NATURAL)
  (1 . ,NATURAL)
  (2 . ,NATURAL)
  (3 . ,NATURAL)
  (4 . ,NATURAL)
  (5 . ,NATURAL)
  (6 . ,(- BAKIYE))
)

% bemol ve diyez 2 çizim fonksiyonu
#(define (bemol-diyez-iki grob)
  (let* ((alt (ly:grob-property grob 'alteration)))
    (if (equal? alt -4/9)
      (grob-interpret-markup grob
        #{
          \markup {
            \combine
            \musicglyph "accidentals.flat"
            \translate #'(0.4 . 1.4) \fontsize #-5 \bold "2"
          }
        #}
      )
      (if (equal? alt 4/9)
        (grob-interpret-markup grob
          #{
            \markup {
              \combine
              \musicglyph "accidentals.sharp"
              \translate #'(0.8 . 1.4) \fontsize #-5 \bold "2"
            }
          #}
        )
        (ly:accidental-interface::print grob)
      )
    )
  )
)

#(define (ozel-key-stencil grob)
   (let ((alist (ly:grob-property grob 'alteration-alist)))
     (if (and (= (length alist) 1)
              (equal? (cdar alist) -4/9))
         (let* ((staff-pos (ly:key-signature-interface::alteration-positions
                             (car alist) (ly:grob-property grob 'c0-position) grob)))
           (ly:stencil-translate-axis
            (bakiye-iki-markup grob -4/9)
            (* (car staff-pos) 1/2) Y))
         (ly:key-signature-interface::print grob))))

\header {
  title = "Hüseyni Saz Semaisi"
  composer = "Lavtacı Andon"
  tagline = ##f
}

\relative sol {
  \set Staff.extraNatural = ##f
  \set Staff.autoBeaming = ##f

  \key sol \si-bemol-iki-anahtarı
  \time 2/4

  sol' la si sib sibb do re mi fa fad fadd sol
}

\layout {
  indent = 0
  \context {
    \Score
    \override Accidental.stencil = #bemol-diyez-iki
    \override KeySignature.stencil = #ly:key-signature-interface::print
  }
}

\midi {}
