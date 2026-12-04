\version "2.26.0"

% Define 1/9 alterations.
#(define-public KOMA 1/9)
#(define-public BAKIYE 4/9)

% Define pitch names
makamPitchNames = #`(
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

% set pitch names.
#(set! language-pitch-names
       (append language-pitch-names
               (list `(turkishdoremi . ,makamPitchNames))))
\language "turkishdoremi"

turkishGlyphs = #`(       
       (4/9 . "accidentals.sharp")
       (1/9 . "accidentals.sharp.slashslash.stem")
       (0 . "accidentals.natural")
       (-1/9 . "accidentals.mirroredflat")
       (-4/9 . "accidentals.flat.slash")
)

\paper {
  property-defaults.alteration-glyph-name-alist = \turkishGlyphs
}

siBemolIki = #`(
  (0 . ,NATURAL)
  (1 . ,NATURAL)
  (2 . ,NATURAL)
  (3 . ,NATURAL)
  (4 . ,NATURAL)
  (5 . ,NATURAL)
  (6 . ,(- BAKIYE))
)


\header {
  title = "Hüseyni Saz Semaisi"
  composer = "Lavtacı Andon"
  tagline = ##f
}

\relative sol {
  \set Staff.extraNatural = ##f
  \set Staff.autoBeaming = ##f

  sol' la si sib sibb do re mi fa fad fadd sol
}

\layout {
  indent = 0
}

\midi {}
