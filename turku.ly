\version "2.24.0"

%% 1. ARALIK SABİTLERİ
#(define-public KOMA 1/9)
#(define-public BAKIYE 4/9)       % Si bemol 2 (b2) için
#(define-public KUCUK 5/9)        % Fa diyez 3 (#3) için
#(define-public BUYUKMUCENNEB 8/9)
#(define-public TANINI 1)

%% 2. TÜRKÇE NOTA İSİMLERİ (do re mi)
makamPitchNames = #`(
  (do  . ,(ly:make-pitch -1 0 NATURAL))
  (re  . ,(ly:make-pitch -1 1 NATURAL))
  (mi  . ,(ly:make-pitch -1 2 NATURAL))
  (fa  . ,(ly:make-pitch -1 3 NATURAL))
  (sol . ,(ly:make-pitch -1 4 NATURAL))
  (la  . ,(ly:make-pitch -1 5 NATURAL))
  (si  . ,(ly:make-pitch -1 6 NATURAL))

  (sibk . ,(ly:make-pitch -1 6 (- KOMA)))
  (sibb . ,(ly:make-pitch -1 6 (- BAKIYE)))
  (sib  . ,(ly:make-pitch -1 6 (- KUCUK)))
  (mibb . ,(ly:make-pitch -1 2 (- BAKIYE)))
  (fadb . ,(ly:make-pitch -1 3 BAKIYE))
  (fadm . ,(ly:make-pitch -1 3 KUCUK))
  (dodm . ,(ly:make-pitch -1 0 KUCUK))
)

#(set! language-pitch-names
       (append language-pitch-names
               (list `(turkishdoremi . ,makamPitchNames))))
\language "turkishdoremi"

%% 3. TRT DONANIM TANIMLARI
trtSiBemolIki = #`(
  (0 . ,NATURAL) (1 . ,NATURAL) (2 . ,NATURAL) (3 . ,NATURAL)
  (4 . ,NATURAL) (5 . ,NATURAL) (6 . ,(- BAKIYE))
)

%% TRT RAKAMLI ARIZA ÇİZİMLERİ (Bemol 2 ve Diyez 2)
#(define (trt-accidental-stencil grob)
   (let ((alt (ly:grob-property grob 'alteration)))
     (cond
       ;; Si bemol 2 (-4/9) -> Bemol üzerine "2"
       ((equal? alt -4/9)
        (grob-interpret-markup grob
          #{ \markup { \combine \musicglyph "accidentals.flat"
                       \translate #'(4/9 . 14/9) \fontsize #-5 \bold "2" } #}))
       ;; Fa diyez 2 / Do diyez 2 (4/9) -> Diyez üzerine "2"
       ((equal? alt 4/9)
        (grob-interpret-markup grob
          #{ \markup { \combine \musicglyph "accidentals.sharp"
                       \translate #'(5/9 . 12/9) \fontsize #-5 \bold "2" } #}))
       ;; Diğer tüm arızalar standart
       (else (ly:accidental-interface::print grob)))))


%% Anahtar yanında Si bemol 2 çizimi
#(define (trt-key-stencil grob)
   (let ((alist (ly:grob-property grob 'alteration-alist)))
     (if (and (= (length alist) 1) (equal? (cdar alist) -4/9))
         (let* ((staff-pos (ly:key-signature-interface::alteration-positions
                             (car alist) (ly:grob-property grob 'c0-position) grob))
                (b2 (grob-interpret-markup grob
                      #{ \markup { \combine \musicglyph "accidentals.flat"
                                   \translate #'(4/9 . 14/9) \fontsize #-5 \bold "2" } #})))
           (ly:stencil-translate-axis b2 (* (car staff-pos) 1/2) Y))
         (ly:key-signature-interface::print grob))))

%% 5. TRT NOTASYON AYARLARI (Hece takibi ve semboller)
\layout {
  \context {
    \Staff
    extraNatural = ##f
    autoBeaming = ##f   % Türkülerde hecelere göre elle kirişleme için kapalı
  }
  \context {
    \Score
    \override Accidental.stencil = #trt-accidental-stencil
    \override KeySignature.stencil = #trt-key-stencil
  }
}

%% ================= ÖRNEK TRT TÜRKÜ YAZIMI =================
\score {
    \new Voice = "ezgi" \relative do' {
      \clef treble
      \key do \trtSiBemolIki
      \time 9/8
      %% 9/8 Aksak usul (2+2+2+3 gruplaması: köşeli parantez [] ile bağlanır)
      la8[ sibb] do8[ re] mi8[ fadm] sol8[ la sibb] |
    }
    \new Lyrics \lyricsto "ezgi" {
      Üs -- kü -- dar'a gi -- der i -- ken al -- dı da bir yağ -- mur
    }
}
