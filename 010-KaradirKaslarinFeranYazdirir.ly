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
)

#(set! language-pitch-names
       (append language-pitch-names
               (list `(turkish . ,turkish-pitch-names))))
\language "turkish"

lak = #(define-music-function (sure) (ly:duration?)
  #{ \fixed do' { <la la mi'> $sure } #})
dok = #(define-music-function (sure) (ly:duration?)
  #{ \fixed do' { <do do sol'> $sure } #})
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
  (0 . ,NATURAL) (1 . ,NATURAL) (2 . ,NATURAL) (3 . ,BAKIYE)
  (4 . ,NATURAL) (5 . ,NATURAL) (6 . ,(- BAKIYE))
)

si-bemol-iki-fa-diyez-iki = # `(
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
  %top-margin = 3\cm
  markup-system-spacing.basic-distance = #30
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
  title = "10 - Karadır Kaşların Ferman Yazdırır"
  composer = "İsmet Yeşilgül"
  arranger = "Ahmet Yamacı"
  subtitle = "Zonguldak"
  tagline = ##f
}

\score {
  \new Staff <<
    \new Voice = "ezgi" \relative sol' {
      \clef treble
      \key do \si-bemol-iki-fa-diyez-iki
      \numericTimeSignature
      \time 2/4

      % Tüm tezene oklarının (TextScript) dizeğe/notaya uzaklığı
      \override TextScript.padding = #1.2
  
      % Tüm parmak numaralarının (Fingering) notaya uzaklığı
      \override Fingering.direction = #DOWN
      \override Fingering.padding = #1.2

      \repeat volta 2 {
        la8 do16 re mi la, mi'8 |
        re16 mi re8 mi mi16 mi |
        re8 re16 mi do8 do16 re |
        sibb16 do sibb do re do re8 |
        la8 sibb16 do do sibb sibb la |
        la8 la16 sol do8 re16 sibb |
        sibb8 do16 sibb16 sibb la la8 |
        \alternative {
          { \lak 8. \lak 16~\lak 16 \lak 16 \lak 8 }
          { \lak 8. \lak 16 la16 re mi fadd }
        }
      } \break
      \repeat volta 2 {
        sol8 fadd16 sol sol fadd sol8 |
        fadd16 sol fadd sol la8 la16 la |
        sol8 sol16 la fadd8 fadd16 sol |
        mi16 fadd mi fadd sol fadd sol 8 |
        la,8 fadd'16 fadd sol fadd8 re16 |
        re8 re16 re mi mi fadd mi |
        sol fadd sol mi mi8 re16 re |
        \alternative {
          { \rek 8. \rek 16 la16 re mi fadd }
          { \rek 8. \rek 16~\rek 16 \rek 16 \rek 8 }  
        } \bar "|.|"
      }
    }

    \new Lyrics \lyricsto "ezgi" {
      \repeat unfold 30 { \skip 1 }
    }
  >>
}
