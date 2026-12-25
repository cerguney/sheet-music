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

si-bemol-iki = # `(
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
                           ;; Nota basamağını (0=Do, 1=Re, 2=Mi, 3=Fa, 4=Sol, 5=La, 6=Si) al
                           (notename (if (pair? (car entry))
                                         (cdar entry)
                                         (modulo (car entry) 7)))
                           ;; Anahtara (c0) göre dizek içi konumu hesapla
                           ;; Sol anahtarında c0 = -6'dır; +7 eklenince Do=1, Re=2, Mi=3, Fa=4 (en üst çizgi) olur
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
                             ;; Standart bemol (-1/2) ve diyez (1/2)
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
  %top-margin = 3\cm
  markup-system-spacing.basic-distance = #30
  property-defaults.alteration-glyph-name-alist = \turkish-glyphs
  system-system-spacing.basic-distance = #15
}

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
  title = "Süslemeler"
  subtitle = "Mi Do Si"
  tagline = ##f
}

\score {
    \relative sol' {      
      \clef treble
      \key do \si-bemol-iki
      \numericTimeSignature
      \time 4/4

      % Tüm tezene oklarının (TextScript) dizeğe/notaya uzaklığı
      \override TextScript.padding = #1.2

      % Tüm parmak numaralarının (Fingering) notaya uzaklığı
      \override Fingering.direction = #DOWN
      \override Fingering.padding = #1.2

      mi'8\mordent mi16 re mi8\mordent mi16 re \bar ":|.:" do8\mordent re16 sibb do8\mordent re16 sibb \bar ":|.:" sibb8\mordent do16 re sibb8\mordent do16 re \bar ":|."
    }
}

\score {
    \relative sol' {      
      \clef treble
      \key do \si-bemol-iki
      \numericTimeSignature
      \time 4/4

      % Tüm tezene oklarının (TextScript) dizeğe/notaya uzaklığı
      \override TextScript.padding = #1.2

      % Tüm parmak numaralarının (Fingering) notaya uzaklığı
      \override Fingering.direction = #DOWN
      \override Fingering.padding = #1.2

      do16 re mi8\mordent do16 re mi8\mordent \bar ":|.:" re16 mi do8\mordent re16 mi do8\mordent \bar ":|.:" do16 la sibb8\mordent do16 la sibb8\mordent \bar ":|."
    }
}

\score {
    \relative sol' {      
      \clef treble
      \key do \si-bemol-iki
      \numericTimeSignature
      \time 4/4

      % Tüm tezene oklarının (TextScript) dizeğe/notaya uzaklığı
      \override TextScript.padding = #1.2

      % Tüm parmak numaralarının (Fingering) notaya uzaklığı
      \override Fingering.direction = #DOWN
      \override Fingering.padding = #1.2

      fa'16 mi8\mordent re16 fa16 mi8\mordent re16 \bar ":|.:" re16 do8\mordent sibb16 re16 do8\mordent sibb16 \bar ":|.:" do16 sibb8\mordent la16 do16 sibb8\mordent la16 \bar ":|."
    }
}