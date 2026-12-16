\version "2.24.0"

% tezene okları tanımlamaları
u = ^\markup { \bold "↓" } % Altan tezene (yukarı yön)
n = ^\markup { \bold "↑" } % Üstten tezene (aşağı yön)

#(define-public BAKIYE 4/9)
#(define-public KUCUK 5/9)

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
)

#(set! language-pitch-names
       (append language-pitch-names
               (list `(turkish . ,turkish-pitch-names))))
\language "turkish"

lak = #(define-music-function (sure) (ly:duration?)
  #{ \fixed do' { <la la mi'> $sure } #})
dok = #(define-music-function (sure) (ly:duration?)
  #{ \fixed do' { <do' do' sol'> $sure } #})
rek = #(define-music-function (sure) (ly:duration?)
  #{ \fixed do' { <la la re'> $sure } #})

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

si-bemol-iki-fa-diyez-iki = #`(
  (0 . ,NATURAL) (1 . ,NATURAL) (2 . ,NATURAL) (3 . ,BAKIYE)
  (4 . ,NATURAL) (5 . ,NATURAL) (6 . ,(- BAKIYE))
)

turkish-glyphs = #`(  
  (5/9  . "accidentals.sharp")
  (4/9  . "accidentals.sharp")  
  (0    . "accidentals.natural")  
  (-4/9 . "accidentals.flat")
  (-5/9 . "accidentals.flat")  
)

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
   (let* ((alist (ly:grob-property grob 'alteration-alist))
          (has-trt? (any (lambda (entry)
                           (or (equal? (cdr entry) -4/9)
                               (equal? (cdr entry) 4/9)))
                         alist)))
     (if (not has-trt?)
         (ly:key-signature-interface::print grob)
         (let* ((c0 (ly:grob-property grob 'c0-position 0))
                (stencils
                 (map
                  (lambda (entry)
                    (let* ((alt (cdr entry))
                           (notename (if (pair? (car entry))
                                         (cdar entry)
                                         (modulo (car entry) 7)))
                           (raw-pos (+ c0 notename))
                           (norm-pos (cond ((< raw-pos -2) (+ raw-pos 7))
                                           ((> raw-pos 5) (- raw-pos 7))
                                           (else raw-pos)))
                           (pos (* 0.5 norm-pos))
                           (base-stil
                            (cond
                             ((equal? alt -4/9)
                              (grob-interpret-markup grob
                                #{ \markup {
                                     \combine
                                     \musicglyph "accidentals.flat"
                                     \translate #'(4/9 . 14/9) \fontsize #-5 \bold "2"
                                   } #}))
                             ((equal? alt 4/9)
                              (grob-interpret-markup grob
                                #{ \markup {
                                     \combine
                                     \musicglyph "accidentals.sharp"
                                     \translate #'(5/9 . 12/9) \fontsize #-5 \bold "2"
                                   } #}))
                             ((equal? alt -1/2)
                              (grob-interpret-markup grob #{ \markup \musicglyph "accidentals.flat" #}))
                             ((equal? alt 1/2)
                              (grob-interpret-markup grob #{ \markup \musicglyph "accidentals.sharp" #}))
                             (else
                              (grob-interpret-markup grob #{ \markup \musicglyph "accidentals.natural" #})))))
                      (ly:stencil-translate-axis base-stil pos Y)))
                  (reverse alist))))
           (stack-stencils X RIGHT 0.25 stencils)))))

\paper {
  markup-system-spacing.basic-distance = #30
  property-defaults.alteration-glyph-name-alist = \turkish-glyphs
  system-system-spacing.basic-distance = #15
}

\layout {
  indent = 0
  \context {
    \Staff
    extraNatural = ##f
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
  title = "7 - Karahisar Kalesi Yıkılır Gelir"
  composer = "Hidayet Çalbudak"
  arranger = "Ahmet Yamacı"
  subtitle = "Afyonkarahisar"
  tagline = ##f
}

% Sadece saf notalar (Voice veya Lyrics olmadan)
ezgiNotalar = \relative sol' {
  \clef treble
  \key do \si-bemol
  \numericTimeSignature
  \time 2/4
  \tempo 4 = 70

  \override TextScript.padding = #1.2
  \override Fingering.direction = #DOWN
  \override Fingering.padding = #1.2

  \repeat volta 2 {
    la'8-3 la16-3 sol-1 sol8 sol |
    la16-3 sol-1 fa-1 sol-3 fa-2 mi-1 re8-0 |
    re16 do re mi <do do sol'>8 <do do sol'>16 <do do sol'> |
    re16 do sib la sib la16 la8 |
    <la la mi'>8. <la la mi'>16~ <la la mi'> <la la mi'> <la la mi'>8 |
  } \break
  \repeat volta 2 {
    la8-0 re16 re la'8-3 la |
    la la la4 |
    la8.-3 sol16-1 fa-2 mi-1 re8-0 |
    la'8.-3 la16~ la la la8 |
  } \break
  \repeat volta 2 {
    la8-3 la16-3 sol-1 sol8 sol |
    la16-3 sol-1 fa-1 sol-3 fa-2 mi-1 re8-0 |
    re16 do re mi <do do sol'>8 <do do sol'>16 <do do sol'> |
    re16 do sib la sib la16 la8 |
    <la la mi'>8. <la la mi'>16~ <la la mi'> <la la mi'> <la la mi'>8 |
  } \break
}

% 1. Skor: Görsel Nota ve Sözler
\score {
  \new Staff <<
    \new Voice = "ezgi" \ezgiNotalar
    \new Lyrics \lyricsto "ezgi" {
      \repeat unfold 30 { \skip 1 }
      Ka ra _ hi sar ka le si yı _ kı lır _ ge lir
    }
  >>
}

% 2. Skor: MIDI Çıktısı (Hacklily uyumlu ses katmanları)
\score {
  <<
    \new Staff \with {
      midiInstrument = "acoustic guitar (steel)"
      midiMaximumVolume = #0.85
    } { \unfoldRepeats \ezgiNotalar }

    \new Staff \with {
      midiInstrument = "harpsichord"
      midiMaximumVolume = #0.45
    } { \unfoldRepeats \ezgiNotalar }
 
  >>
  \midi { }
}
