\version "2.26.0"

% tezene okları tanımlamaları
u = ^\markup { \bold "↓" } % Altan tezene (yukarı yön)
n = ^\markup { \bold "↑" } % Üstten tezene (aşağı yön)

%#(define-public KOMA 1/9)
#(define-public BAKIYE 4/9)
#(define-public KUCUK 5/9)
%#(define-public BUYUKMUCENNEB 8/9)
%#(define-public TANINI 1)

turkish-pitch-names = #`(
  (do  . ,(ly:make-pitch -1 0 NATURAL))
  (re  . ,(ly:make-pitch -1 1 NATURAL))
  (mi  . ,(ly:make-pitch -1 2 NATURAL))
  (fa  . ,(ly:make-pitch -1 3 NATURAL))
  (sol . ,(ly:make-pitch -1 4 NATURAL))
  (la  . ,(ly:make-pitch -1 5 NATURAL))
  (si  . ,(ly:make-pitch -1 6 NATURAL))
  
  (fadd . ,(ly:make-pitch -1 3 BAKIYE))
  (fad  . ,(ly:make-pitch -1 3 KUCUK))

  (sibb . ,(ly:make-pitch -1 6 (- BAKIYE)))
  (sib  . ,(ly:make-pitch -1 6 (- KUCUK)))

  (rebb . ,(ly:make-pitch -1 1 (- BAKIYE)))
  (dod  . ,(ly:make-pitch -1 0 KUCUK))
)

#(set! language-pitch-names
       (append language-pitch-names
               (list `(turkish . ,turkish-pitch-names))))
\language "turkish"

fa-diyez = #`(
  (0 . ,NATURAL) (1 . ,NATURAL) (2 . ,NATURAL) (3 . ,KUCUK)
  (4 . ,NATURAL) (5 . ,NATURAL) (6 . ,NATURAL)
)

fa-diyez-iki = #`(
  (0 . ,NATURAL) (1 . ,NATURAL) (2 . ,NATURAL) (3 . ,BAKIYE)
  (4 . ,NATURAL) (5 . ,NATURAL) (6 . ,NATURAL)
)

si-bemol = #`(
  (0 . ,NATURAL) (1 . ,NATURAL) (2 . ,NATURAL) (3 . ,NATURAL)
  (4 . ,NATURAL) (5 . ,NATURAL) (6 . ,(- KUCUK))
)

si-bemol-iki = #`(
  (0 . ,NATURAL) (1 . ,NATURAL) (2 . ,NATURAL) (3 . ,NATURAL)
  (4 . ,NATURAL) (5 . ,NATURAL) (6 . ,(- BAKIYE))
)

turkish-glyphs = #`(  
  (5/9  . "accidentals.sharp")
  (4/9  . "accidentals.sharp")  
  (0    . "accidentals.natural")  
  (-4/9 . "accidentals.flat")
  (-5/9 . "accidentals.flat")  
)

\paper {
  property-defaults.alteration-glyph-name-alist = \turkish-glyphs
  system-system-spacing.basic-distance = #15
}

#(define (trt-accidental-stencil grob)
   (let ((alt (ly:grob-property grob 'alteration)))
     (cond
       ((equal? alt -4/9)
        (grob-interpret-markup grob
          #{ \markup { \combine \musicglyph "accidentals.flat"
                       \translate #'(4/9 . 14/9) \fontsize #-5 \bold "2" } #}))
       ((equal? alt 4/9)
        (grob-interpret-markup grob
          #{ \markup { \combine \musicglyph "accidentals.sharp"
                       \translate #'(5/9 . 12/9) \fontsize #-5 \bold "2" } #}))
       (else (ly:accidental-interface::print grob)))))

#(define (trt-key-stencil grob)
   (let ((alist (ly:grob-property grob 'alteration-alist)))
     (cond
       ((and (= (length alist) 1) (equal? (cdar alist) -4/9))
        (grob-interpret-markup grob
          #{ \markup { \raise #0.0 \combine \musicglyph "accidentals.flat"
                       \translate #'(4/9 . 14/9) \fontsize #-5 \bold "2" } #}))
       ((and (= (length alist) 1) (equal? (cdar alist) 4/9))
        (grob-interpret-markup grob
          #{ \markup { \raise #2.0 \combine \musicglyph "accidentals.sharp"
                       \translate #'(5/9 . 12/9) \fontsize #-5 \bold "2" } #}))
       (else (ly:key-signature-interface::print grob)))))

\layout {
  indent = 0
  \context {
    \Staff
    extraNatural = ##f
    %autoBeaming = ##f
    keyAlterationOrder = #`((6 . ,(- BAKIYE)) (3 . ,BAKIYE) (6 . ,(- KUCUK)) (3 . ,KUCUK))
  }
  \context {
    \Score
    \override Accidental.stencil = #trt-accidental-stencil
    \override KeySignature.stencil = #trt-key-stencil
  }

  \context {
    \Lyrics
    \override VerticalAxisGroup.nonstaff-relatedstaff-spacing.padding = #1
  }
}

\header {
  title = "Egzersizler"
  subtitle = "Sol  La  SiDo  Re  MiFa  Sol"
  tagline = ##f
}

\score {
    \relative sol' {
      \numericTimeSignature
      \time 4/4

      % Tüm tezene oklarının (TextScript) dizeğe/notaya uzaklığı
      \override TextScript.padding = #1.2

      % Tüm parmak numaralarının (Fingering) notaya uzaklığı
      \override Fingering.direction = #DOWN
      \override Fingering.padding = #1.2

      mi'\u-1 fa\n-2 fad\u-3 sol\n-4 \bar ":|."
    }
}

\score {
    \relative sol' {
      \numericTimeSignature
      \time 8/4

      \override Fingering.direction = #DOWN
      \override Fingering.padding = #1.2

      re'-0 sol-4 fad-3 sol-4 fa-2 sol-4 mi-1 sol-4 \bar ":|."
    }
}

\score  {
  \relative sol' {
    \time 12/4
    \key do \si-bemol-iki

    \override Fingering.direction = #DOWN
    \override Fingering.padding = #1.2

    la-1 sibb-2 do-5 re-0 mi-1 fa-2 sol-4 fa-2 mi-1 re-0 do-5 sibb-2 \bar ":|."
  }
}

\score  {
  \relative sol' {
   \numericTimeSignature
    \time 4/4

    \override Fingering.direction = #DOWN
    \override Fingering.padding = #1.2

    fad'-3 sol-4 mi-1 fa-2 |
    si,-2 do-4 la-1 sibb-2 | 
    rebb-4 re-2 dod-1 do-2 |
    si-2 do-4 la-1 sibb-2 \bar ":|."
  }
}

\score {
  \relative sol' {
    \numericTimeSignature
    \time 8/4

    \override Fingering.direction = #DOWN
    \override Fingering.padding = #1.2

    mi'-1 fa-2 mi-1 sol-4 fa-2 sol-4 mi-1 sol-4 \bar ":|."
  }
}
